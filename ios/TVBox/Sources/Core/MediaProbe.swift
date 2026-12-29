import Foundation
import AVFoundation
import CoreMedia
import VideoToolbox

/// 播放前的媒体探测结果（解码器层面）。
struct MediaProbe: Sendable {
    var videoCodec: String = "?"
    var width: Int = 0
    var height: Int = 0
    var bitDepth: Int = 0
    var transfer: String = ""
    var fps: Double = 0
    var audioCodec: String = "?"
    var duration: Double = 0
    /// 非空表示已知无法 / 极易导致原生播放器出问题，应当在交给 AVPlayer 之前拦下
    var problem: String? = nil

    var is4K: Bool { max(width, height) >= 3000 }

    var summary: String {
        var text = "\(videoCodec) \(width)x\(height)"
        if bitDepth > 0 { text += " \(bitDepth)bit" }
        if !transfer.isEmpty { text += " tf=\(transfer)" }
        if fps > 0 { text += String(format: " %.1ffps", fps) }
        text += " audio=\(audioCodec)"
        if duration > 0 { text += " dur=\(Int(duration))s" }
        if is4K { text += " [4K]" }
        return text
    }
}

/// HLS 主清单里的一个清晰度变体（`#EXT-X-STREAM-INF`）。
struct HLSVariant: Sendable, Equatable {
    var bandwidth: Int = 0
    var width: Int = 0
    var height: Int = 0
    var codecs: [String] = []
    var frameRate: Double = 0
    var videoRange: String = ""
}

/// 播放前的解码器层面探测：读容器里的视频/音频轨信息（编码 fourcc、分辨率、位深、色彩传递函数/HDR、帧率），
/// 判定 iOS 原生播放器是否可能不支持（AV1 / VP9 / hev1 标记的 HEVC / 杜比视界 / 设备不支持 HDR 等）。
enum MediaInspector {
    static func fourCC(_ code: FourCharCode) -> String {
        let bytes: [UInt8] = [
            UInt8((code >> 24) & 0xff),
            UInt8((code >> 16) & 0xff),
            UInt8((code >> 8) & 0xff),
            UInt8(code & 0xff),
        ]
        return String(bytes: bytes, encoding: .ascii) ?? "????"
    }

    static func isHLS(_ url: URL) -> Bool {
        let ext = url.pathExtension.lowercased()
        if ext == "m3u8" { return true }
        return url.absoluteString.lowercased().contains(".m3u8")
    }

    static func inspect(url: URL, headers: [String: String]) async -> MediaProbe {
        var probe = MediaProbe()
        let asset: AVURLAsset
        if headers.isEmpty {
            asset = AVURLAsset(url: url)
        } else {
            asset = AVURLAsset(url: url, options: ["AVURLAssetHTTPHeaderFieldsKey": headers])
        }
        do {
            let tracks = try await asset.load(.tracks)
            let assetDuration = try await asset.load(.duration)
            let seconds = assetDuration.seconds
            if seconds.isFinite { probe.duration = seconds }

            for track in tracks {
                if track.mediaType == .video, probe.width == 0 {
                    if let descriptions = try? await track.load(.formatDescriptions), let description = descriptions.first {
                        let subtype = CMFormatDescriptionGetMediaSubType(description)
                        probe.videoCodec = fourCC(subtype)
                        let dimensions = CMVideoFormatDescriptionGetDimensions(description)
                        probe.width = Int(dimensions.width)
                        probe.height = Int(dimensions.height)
                        if let extensions = CMFormatDescriptionGetExtensions(description) as? [String: Any] {
                            let bitsKey = kCMFormatDescriptionExtension_BitsPerComponent as String
                            if let bits = extensions[bitsKey] as? NSNumber {
                                probe.bitDepth = bits.intValue
                            } else if let bits = extensions[bitsKey] as? Int {
                                probe.bitDepth = bits
                            }
                            let transferKey = kCMFormatDescriptionExtension_TransferFunction as String
                            if let transfer = extensions[transferKey] as? String {
                                probe.transfer = shortTransfer(transfer)
                            }
                        }
                        if let rate = try? await track.load(.nominalFrameRate) {
                            probe.fps = Double(rate)
                        }
                    }
                } else if track.mediaType == .audio, probe.audioCodec == "?" {
                    if let descriptions = try? await track.load(.formatDescriptions), let description = descriptions.first {
                        probe.audioCodec = fourCC(CMFormatDescriptionGetMediaSubType(description))
                    }
                }
            }
        } catch {
            // 探测失败（网络/容器异常）不拦截，交给 AVPlayer 自己尝试并报错
        }
        probe.problem = evaluate(probe)
        return probe
    }

    private static func shortTransfer(_ value: String) -> String {
        let lower = value.lowercased()
        if lower.contains("2084") { return "PQ" }
        if lower.contains("hlg") || lower.contains("2100") { return "HLG" }
        if lower.contains("709") { return "" }
        return value
    }

    // MARK: - HLS 主清单探测

    /// 解析 HLS 主清单里的所有 `#EXT-X-STREAM-INF` 变体（媒体清单 / 非法文本返回空数组）。
    static func parseHLSMaster(_ text: String) -> [HLSVariant] {
        guard text.contains("#EXT-X-STREAM-INF") else { return [] }
        var variants: [HLSVariant] = []
        var pending: [String: String]?
        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.hasPrefix("#EXT-X-STREAM-INF:") {
                pending = parseHLSAttributes(String(line.dropFirst("#EXT-X-STREAM-INF:".count)))
            } else if line.hasPrefix("#") || line.isEmpty {
                continue
            } else if let attrs = pending {
                pending = nil
                var variant = HLSVariant()
                variant.bandwidth = Int(attrs["BANDWIDTH"] ?? "") ?? 0
                if let resolution = attrs["RESOLUTION"] {
                    let parts = resolution.lowercased().split(separator: "x")
                    if parts.count == 2 {
                        variant.width = Int(parts[0]) ?? 0
                        variant.height = Int(parts[1]) ?? 0
                    }
                }
                if let codecs = attrs["CODECS"] {
                    variant.codecs = codecs.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                }
                variant.frameRate = Double(attrs["FRAME-RATE"] ?? "") ?? 0
                variant.videoRange = attrs["VIDEO-RANGE"] ?? ""
                variants.append(variant)
            }
        }
        return variants
    }

    /// 解析 `KEY=VALUE,KEY="a,b"` 形式的 HLS 属性列表（引号内逗号不切分）。
    static func parseHLSAttributes(_ text: String) -> [String: String] {
        var result: [String: String] = [:]
        var key = ""
        var value = ""
        var inQuotes = false
        var readingKey = true
        func commit() {
            let name = key.trimmingCharacters(in: .whitespaces).uppercased()
            if !name.isEmpty { result[name] = value.trimmingCharacters(in: .whitespaces) }
            key = ""
            value = ""
            readingKey = true
        }
        for ch in text {
            if inQuotes {
                if ch == "\"" { inQuotes = false } else { value.append(ch) }
                continue
            }
            if ch == "\"" {
                inQuotes = true
                continue
            }
            if ch == "=" && readingKey {
                readingKey = false
                continue
            }
            if ch == "," && !readingKey {
                commit()
                continue
            }
            if readingKey { key.append(ch) } else { value.append(ch) }
        }
        commit()
        return result
    }

    /// 从 HLS 主清单变体推导 MediaProbe（取分辨率最高的变体）。
    static func probeFromHLSVariants(_ variants: [HLSVariant]) -> MediaProbe {
        var probe = MediaProbe()
        guard let top = variants.max(by: { lhs, rhs in
            let l = max(lhs.width, lhs.height)
            let r = max(rhs.width, rhs.height)
            if l != r { return l < r }
            return lhs.bandwidth < rhs.bandwidth
        }) else { return probe }
        probe.width = top.width
        probe.height = top.height
        probe.fps = top.frameRate
        for codec in top.codecs {
            let lower = codec.lowercased()
            for prefix in ["dvh1", "dvhe", "dva1", "dvav", "av01", "vp09", "vp08", "hev1", "hvc1", "avc1", "mp4v", "vvc1", "vvi1"] {
                if lower.hasPrefix(prefix) {
                    probe.videoCodec = prefix
                    break
                }
            }
            if probe.videoCodec != "?" { break }
        }
        let range = top.videoRange.uppercased()
        if range.contains("PQ") || range.contains("HDR10") {
            probe.transfer = "PQ"
        } else if range.contains("HLG") {
            probe.transfer = "HLG"
        }
        probe.problem = evaluate(probe)
        return probe
    }

    /// 抓取并解析 HLS 主清单；媒体清单 / 请求失败返回 nil（不拦截，直接交给 AVPlayer）。
    static func inspectHLS(url: URL, headers: [String: String]) async -> MediaProbe? {
        guard let text = try? await HTTP.fetchText(url.absoluteString, headers: headers, timeout: 5) else { return nil }
        let variants = parseHLSMaster(text)
        guard !variants.isEmpty else { return nil }
        return probeFromHLSVariants(variants)
    }

    /// 设备是否有该编码的硬件解码器（AV1 只在 A17 Pro 及之后的芯片上支持）。
    static func hardwareDecodeSupported(_ codec: String) -> Bool {
        let map: [String: FourCharCode] = [
            "av01": 0x61763031,
            "vp09": 0x76703039,
            "hvc1": 0x68766331,
            "hev1": 0x68766331,
            "avc1": 0x61766331
        ]
        guard let code = map[codec.lowercased()] else { return false }
        return VTIsHardwareDecodeSupported(CMVideoCodecType(code))
    }

    /// 判定已知的不可播组合。宁可在这里给出明确文案，也不要让 AVPlayer 去解一个它注定处理不了的流。
    /// 注意：`hev1` 不再在此拦截 —— 播放链路会通过本地中继把它改写成 `hvc1`（见 StreamRelay / MP4RawInspector）。
    static func evaluate(_ probe: MediaProbe) -> String? {
        let codec = probe.videoCodec.lowercased()
        let dolby = ["dvh1", "dvhe", "dva1", "dvav"]
        if dolby.contains(codec) {
            return "该视频是 Dolby Vision（\(codec)），iOS 原生播放器无法稳定解码，已拦截。请换 SDR / 普通 HEVC 线路或清晰度。"
        }
        if ["av01", "vp09", "vp08"].contains(codec) {
            if codec == "av01", hardwareDecodeSupported("av01") { return nil }
            return "该视频编码为 \(codec.uppercased())，当前设备没有对应的原生硬件解码器，无法播放。请换其他线路或清晰度。"
        }
        let unsupported = ["mp4v", "mpg4", "mjpa", "mjpb", "ap4h", "apch", "vvc1", "vvi1"]
        if unsupported.contains(codec) {
            return "该视频编码为 \(codec.uppercased())，iOS 原生播放器不支持，无法播放。请换其他线路或清晰度。"
        }
        if !probe.transfer.isEmpty, !AVPlayer.eligibleForHDRPlayback {
            return "该视频是 HDR（\(probe.transfer)）内容，当前设备不支持 HDR 播放。请换其他线路或 SDR 清晰度。"
        }
        return nil
    }
}
