import Foundation
import AVFoundation
import CoreMedia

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

/// 播放前的解码器层面探测：读容器里的视频/音频轨信息（编码 fourcc、分辨率、位深、色彩传递函数/HDR、帧率），
/// 判定 iOS 原生播放器是否可能不支持（AV1 / VP9 / hev1 标记的 HEVC / HDR 且设备不支持等）。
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

    /// 判定已知的不可播组合。宁可在这里给出明确文案，也不要让 AVPlayer 去解一个它注定处理不了的流。
    static func evaluate(_ probe: MediaProbe) -> String? {
        let codec = probe.videoCodec.lowercased()
        let unsupported = ["av01", "vp09", "vp08", "mp4v", "mpg4", "mjpa", "mjpb", "ap4h", "apch"]
        if unsupported.contains(codec) {
            return "该视频编码为 \(codec.uppercased())，iOS 原生播放器不支持，无法播放。请换其他线路或清晰度。"
        }
        if codec == "hev1" {
            return "该 MP4 的 HEVC 流标记为 hev1（Apple 播放器只支持 hvc1），无法直接播放。请换其他线路或清晰度。"
        }
        if !probe.transfer.isEmpty, !AVPlayer.eligibleForHDRPlayback {
            return "该视频是 HDR（\(probe.transfer)）内容，当前设备不支持 HDR 播放。请换其他线路或 SDR 清晰度。"
        }
        return nil
    }
}
