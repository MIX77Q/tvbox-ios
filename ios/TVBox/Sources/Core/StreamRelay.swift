import Foundation
import Network
import AVFoundation
import VideoToolbox

// MARK: - 字节补丁

/// 对远端流里固定偏移处的 4 字节做替换（例如把 MP4 里的 `hev1` 采样描述改成 `hvc1`）。
struct BytePatch: Sendable, Equatable {
    let offset: Int64
    let from: String
    let to: String
}

// MARK: - 原始容器探测结果

/// 直接读文件字节得到的容器 / 编码信息（不依赖 AVFoundation 是否能打开容器）。
struct RawStreamProbe: Sendable {
    var container = "unknown"   // mp4 / mkv / flv / ts / hls / unknown
    var brand = ""
    var videoCodec = "?"
    var width = 0
    var height = 0
    var profile = ""
    var bitDepth = 0
    var transfer = ""
    var audioCodec = "?"
    var totalSize: Int64 = 0
    var moovPosition = ""
    var dolbyVision = false
    var hevcArrays = 0
    var patches: [BytePatch] = []
    var contentType = "video/mp4"
    var problem: String? = nil

    var is4K: Bool { max(width, height) >= 3000 }
    var needsHEVCPatch: Bool { videoCodec.lowercased() == "hev1" && !patches.isEmpty }

    var summary: String {
        var parts: [String] = ["container=\(container)"]
        if !brand.isEmpty { parts.append("brand=\(brand)") }
        if videoCodec != "?" { parts.append("video=\(videoCodec)") }
        if !profile.isEmpty { parts.append("profile=\(profile)") }
        if width > 0 { parts.append("\(width)x\(height)") }
        if bitDepth > 0 { parts.append("\(bitDepth)bit") }
        if !transfer.isEmpty { parts.append("tf=\(transfer)") }
        if dolbyVision { parts.append("dv=1") }
        if videoCodec.lowercased() == "hev1" { parts.append("hvcC-arrays=\(hevcArrays)") }
        if audioCodec != "?" { parts.append("audio=\(audioCodec)") }
        if totalSize > 0 { parts.append("size=\(totalSize)") }
        if !moovPosition.isEmpty { parts.append("moov=\(moovPosition)") }
        if !patches.isEmpty { parts.append("patches=\(patches.count)") }
        parts.append("problem=\(problem ?? "none")")
        return parts.joined(separator: " ")
    }
}

// MARK: - MP4 box 解析（纯函数，可单测）

enum MP4BoxParser {
    struct Box {
        let type: String
        let start: Int
        let headerSize: Int
        let size: Int
        var payloadStart: Int { start + headerSize }
        var end: Int { start + size }
    }

    struct MoovInfo {
        var videoCodec = "?"
        var width = 0
        var height = 0
        var profile = ""
        var bitDepth = 0
        var transfer = ""
        var dolbyVision = false
        var hevcArrays = 0
        /// 视频采样描述四字节码在 moov 内的偏移（改 `hev1`→`hvc1` 用）
        var videoEntryOffset: Int? = nil
        var audioCodec = "?"
        var trackCount = 0
    }

    static func be32(_ data: Data, _ offset: Int) -> UInt32? {
        guard offset >= 0, offset + 4 <= data.count else { return nil }
        let base = data.startIndex + offset
        return (UInt32(data[base]) << 24) | (UInt32(data[base + 1]) << 16) | (UInt32(data[base + 2]) << 8) | UInt32(data[base + 3])
    }

    static func be16(_ data: Data, _ offset: Int) -> UInt16? {
        guard offset >= 0, offset + 2 <= data.count else { return nil }
        let base = data.startIndex + offset
        return (UInt16(data[base]) << 8) | UInt16(data[base + 1])
    }

    static func fourCC(_ data: Data, _ offset: Int) -> String? {
        guard offset >= 0, offset + 4 <= data.count else { return nil }
        let base = data.startIndex + offset
        let bytes = data[base..<(base + 4)]
        return String(bytes: bytes, encoding: .ascii)
    }

    static func slice(_ data: Data, _ start: Int, _ end: Int) -> Data {
        let lower = min(max(start, 0), data.count)
        let upper = min(max(end, lower), data.count)
        return Data(data[(data.startIndex + lower)..<(data.startIndex + upper)])
    }

    /// 解析 [from, to) 区间内的一层子 box。
    static func children(_ data: Data, from: Int, to: Int) -> [Box] {
        var result: [Box] = []
        var offset = from
        let limit = min(to, data.count)
        while offset + 8 <= limit {
            guard let size32 = be32(data, offset), let type = fourCC(data, offset + 4) else { break }
            var header = 8
            var size = Int(size32)
            if size32 == 1 {
                guard offset + 16 <= limit,
                      let hi = be32(data, offset + 8), let lo = be32(data, offset + 12) else { break }
                let large = (UInt64(hi) << 32) | UInt64(lo)
                guard large <= UInt64(Int.max) else { break }
                size = Int(large)
                header = 16
            } else if size32 == 0 {
                size = limit - offset
            }
            guard size >= header, offset + size <= limit else { break }
            result.append(Box(type: type, start: offset, headerSize: header, size: size))
            offset += size
        }
        return result
    }

    static func parseHvcC(_ p: Data) -> (profile: String, bitDepth: Int, arrays: Int) {
        guard p.count >= 23 else { return ("", 0, 0) }
        let b1 = p[p.startIndex + 1]
        let idc = b1 & 0x1F
        let tier = (b1 & 0x20) != 0 ? "H" : "L"
        let level = Double(p[p.startIndex + 12]) / 30.0
        let chroma = Int(p[p.startIndex + 16] & 0x03)
        let luma = Int(p[p.startIndex + 17] & 0x07) + 8
        let arrays = Int(p[p.startIndex + 22])
        let names: [UInt8: String] = [1: "Main", 2: "Main10", 3: "MainStill", 4: "RExt"]
        let name = names[idc] ?? "p\(idc)"
        let chromaText = chroma == 1 ? "4:2:0" : chroma == 2 ? "4:2:2" : chroma == 3 ? "4:4:4" : "mono"
        return ("\(name)@\(tier)\(String(format: "%.1f", level)) \(chromaText)", luma, arrays)
    }

    static func parseColr(_ p: Data) -> String {
        guard p.count >= 10, let kind = fourCC(p, 0) else { return "" }
        guard kind == "nclx" || kind == "nclc", let transfer = be16(p, 6) else { return "" }
        switch transfer {
        case 16: return "PQ"
        case 18: return "HLG"
        case 1, 6, 13, 14, 15: return ""
        default: return "t\(transfer)"
        }
    }

    /// 解析 moov：找到视频轨 stsd 采样描述（编码四字节码、宽高、hvcC / colr / dvcC）与音频轨编码。
    static func parseMoov(_ moov: Data) -> MoovInfo {
        var info = MoovInfo()
        let top = children(moov, from: 0, to: moov.count)
        // 传进来的可能是整个 moov box（含 8 字节头），也可能只是 moov 的负载：两种都兼容
        let trakParent = top.first(where: { $0.type == "moov" }) ?? top.first
        let traks: [Box]
        if let parent = trakParent, parent.type == "moov" {
            traks = children(moov, from: parent.payloadStart, to: parent.end).filter { $0.type == "trak" }
        } else {
            traks = top.filter { $0.type == "trak" }
        }
        info.trackCount = traks.count
        for trak in traks {
            let trakChildren = children(moov, from: trak.payloadStart, to: trak.end)
            guard let mdia = trakChildren.first(where: { $0.type == "mdia" }) else { continue }
            let mdiaChildren = children(moov, from: mdia.payloadStart, to: mdia.end)
            guard let hdlr = mdiaChildren.first(where: { $0.type == "hdlr" }),
                  let handler = fourCC(moov, hdlr.payloadStart + 8) else { continue }
            guard let minf = mdiaChildren.first(where: { $0.type == "minf" }),
                  let stbl = children(moov, from: minf.payloadStart, to: minf.end).first(where: { $0.type == "stbl" }),
                  let stsd = children(moov, from: stbl.payloadStart, to: stbl.end).first(where: { $0.type == "stsd" }) else { continue }
            let entriesStart = stsd.payloadStart + 8
            guard entriesStart + 8 <= stsd.end,
                  let entrySize32 = be32(moov, entriesStart),
                  let entryType = fourCC(moov, entriesStart + 4) else { continue }
            let entryEnd = min(stsd.end, entriesStart + max(Int(entrySize32), 8))
            if handler == "vide", info.videoCodec == "?" {
                info.videoCodec = entryType
                info.videoEntryOffset = entriesStart + 4
                info.width = Int(be16(moov, entriesStart + 32) ?? 0)
                info.height = Int(be16(moov, entriesStart + 34) ?? 0)
                let childStart = entriesStart + 86
                if childStart < entryEnd {
                    for box in children(moov, from: childStart, to: entryEnd) {
                        let payload = slice(moov, box.payloadStart, box.end)
                        switch box.type {
                        case "hvcC":
                            let parsed = parseHvcC(payload)
                            info.profile = parsed.profile
                            info.bitDepth = parsed.bitDepth
                            info.hevcArrays = parsed.arrays
                        case "colr":
                            info.transfer = parseColr(payload)
                        case "dvcC", "dvvC":
                            info.dolbyVision = true
                        default:
                            break
                        }
                    }
                }
            } else if handler == "soun", info.audioCodec == "?" {
                info.audioCodec = entryType
            }
        }
        return info
    }

    /// 在数据块里找一个结束位置正好落在文件尾附近的 `moov` box（非 faststart 的 MP4 会把 moov 放在末尾）。
    static func findMoovInTail(_ data: Data, baseOffset: Int64, total: Int64) -> (offset: Int64, size: Int64)? {
        let bytes = [UInt8](data)
        guard bytes.count >= 16 else { return nil }
        var found: (offset: Int64, size: Int64)? = nil
        var i = 4
        while i + 4 <= bytes.count {
            if bytes[i] == 0x6D, bytes[i + 1] == 0x6F, bytes[i + 2] == 0x6F, bytes[i + 3] == 0x76 {
                let p = i - 4
                let size = (Int64(bytes[p]) << 24) | (Int64(bytes[p + 1]) << 16) | (Int64(bytes[p + 2]) << 8) | Int64(bytes[p + 3])
                let absStart = baseOffset + Int64(p)
                if size >= 16, size <= 16 * 1024 * 1024, absStart + size <= total, absStart + size >= total - 16 {
                    found = (absStart, size)
                }
            }
            i += 1
        }
        return found
    }
}

// MARK: - Range 请求读取（只取前 N 字节，服务器忽略 Range 也不会拉整个大文件）

struct RangeFetchResult: Sendable {
    var data = Data()
    var status = 0
    var totalSize: Int64? = nil
    var contentType = ""
    var error: String? = nil
}

private final class RangeCollector: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    private let maxBytes: Int
    private let requestedStart: Int64
    private let lock = NSLock()
    private var buffer = Data()
    private var result = RangeFetchResult()
    private var continuation: CheckedContinuation<RangeFetchResult, Never>?
    private var finished = false
    var session: URLSession?

    init(maxBytes: Int, requestedStart: Int64) {
        self.maxBytes = max(1, maxBytes)
        self.requestedStart = requestedStart
    }

    func attach(_ continuation: CheckedContinuation<RangeFetchResult, Never>) {
        lock.lock()
        if finished {
            let value = result
            lock.unlock()
            continuation.resume(returning: value)
            return
        }
        self.continuation = continuation
        lock.unlock()
    }

    private static func totalSize(from contentRange: String) -> Int64? {
        guard let slash = contentRange.lastIndex(of: "/") else { return nil }
        let raw = contentRange[contentRange.index(after: slash)...].trimmingCharacters(in: .whitespaces)
        if raw == "*" { return nil }
        return Int64(raw)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        guard let http = response as? HTTPURLResponse else {
            completionHandler(.allow)
            return
        }
        lock.lock()
        result.status = http.statusCode
        result.contentType = (http.value(forHTTPHeaderField: "Content-Type") ?? "").lowercased()
        if let contentRange = http.value(forHTTPHeaderField: "Content-Range") {
            result.totalSize = RangeCollector.totalSize(from: contentRange)
        } else if http.statusCode == 200, http.expectedContentLength > 0 {
            result.totalSize = http.expectedContentLength
        }
        let ignoreRange = requestedStart > 0 && http.statusCode == 200
        if ignoreRange { result.error = "range-unsupported" }
        lock.unlock()
        if ignoreRange {
            completionHandler(.cancel)
            finish()
            return
        }
        completionHandler(.allow)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        lock.lock()
        let remaining = maxBytes - buffer.count
        if remaining > 0 {
            buffer.append(data.prefix(remaining))
        }
        let full = buffer.count >= maxBytes
        lock.unlock()
        if full {
            dataTask.cancel()
            finish()
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let error {
            lock.lock()
            if result.error == nil { result.error = error.localizedDescription }
            lock.unlock()
        }
        finish()
    }

    func finish() {
        lock.lock()
        if finished {
            lock.unlock()
            return
        }
        finished = true
        result.data = buffer
        let continuation = self.continuation
        self.continuation = nil
        let value = result
        lock.unlock()
        session?.invalidateAndCancel()
        session = nil
        continuation?.resume(returning: value)
    }
}

enum RangeHTTP {
    static func fetch(url: URL, headers: [String: String] = [:], start: Int64 = 0, maxBytes: Int, timeout: TimeInterval = 15) async -> RangeFetchResult {
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.httpMethod = "GET"
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue(HTTP.defaultUA, forHTTPHeaderField: "User-Agent")
        for (key, value) in headers where !key.isEmpty && !value.isEmpty {
            request.setValue(value, forHTTPHeaderField: key)
        }
        request.setValue("identity", forHTTPHeaderField: "Accept-Encoding")
        request.setValue("bytes=\(start)-\(start + Int64(maxBytes) - 1)", forHTTPHeaderField: "Range")

        let collector = RangeCollector(maxBytes: maxBytes, requestedStart: start)
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = timeout
        config.timeoutIntervalForResource = timeout + 5
        let session = URLSession(configuration: config, delegate: collector, delegateQueue: nil)
        collector.session = session
        let task = session.dataTask(with: request)
        return await withTaskCancellationHandler {
            await withCheckedContinuation { (continuation: CheckedContinuation<RangeFetchResult, Never>) in
                collector.attach(continuation)
                task.resume()
            }
        } onCancel: {
            task.cancel()
            collector.finish()
        }
    }
}

// MARK: - 原始容器探测

enum MP4RawInspector {
    static func identifyContainer(_ probe: inout RawStreamProbe, head: Data) -> Bool {
        guard !head.isEmpty else { return false }
        if probe.contentType.contains("matroska") || head.starts(with: [0x1A, 0x45, 0xDF, 0xA3]) {
            probe.container = "mkv"
            probe.contentType = "video/x-matroska"
            return true
        }
        if head.count >= 3 {
            let a = head[head.startIndex], b = head[head.startIndex + 1], c = head[head.startIndex + 2]
            if a == 0x46, b == 0x4C, c == 0x56 {   // "FLV"
                probe.container = "flv"
                return true
            }
        }
        if head.count > 376 {
            let base = head.startIndex
            if head[base] == 0x47, head[base + 188] == 0x47, head[base + 376] == 0x47 {
                probe.container = "ts"
                return true
            }
        }
        if let text = String(data: Data(head.prefix(64)), encoding: .utf8), text.hasPrefix("#EXTM3U") {
            probe.container = "hls"
            return true
        }
        if head.count >= 12, MP4BoxParser.fourCC(head, 4) == "ftyp" {
            probe.container = "mp4"
            probe.brand = MP4BoxParser.fourCC(head, 8) ?? ""
            probe.contentType = "video/mp4"
            return true
        }
        if probe.contentType.contains("mp4") || probe.contentType.contains("quicktime") {
            probe.container = "mp4"
            return true
        }
        probe.container = "unknown"
        return false
    }

    static func finalize(_ probe: inout RawStreamProbe, moov: Data, moovOffset: Int64) {
        let info = MP4BoxParser.parseMoov(moov)
        if info.videoCodec != "?" { probe.videoCodec = info.videoCodec }
        probe.width = info.width
        probe.height = info.height
        probe.profile = info.profile
        probe.bitDepth = info.bitDepth
        probe.transfer = info.transfer
        probe.dolbyVision = info.dolbyVision
        probe.hevcArrays = info.hevcArrays
        if info.audioCodec != "?" { probe.audioCodec = info.audioCodec }
        if info.videoCodec.lowercased() == "hev1", let entryOffset = info.videoEntryOffset, info.hevcArrays > 0 {
            probe.patches = [BytePatch(offset: moovOffset + Int64(entryOffset), from: "hev1", to: "hvc1")]
        }
    }

    static func evaluateRaw(_ probe: RawStreamProbe, hdrEligible: Bool, av1Supported: Bool) -> String? {
        switch probe.container {
        case "mkv":
            return "该视频是 MKV 封装，iOS 原生播放器无法播放 MKV 容器。请换 MP4 线路或其他清晰度。"
        case "flv":
            return "该视频是 FLV 封装，iOS 原生播放器不支持。请换其他线路或清晰度。"
        case "ts":
            return "该视频是 MPEG-TS 单文件流，iOS 原生播放器不支持直接播放。请换 HLS（m3u8）或其他线路。"
        default:
            break
        }
        let codec = probe.videoCodec.lowercased()
        if probe.dolbyVision || ["dvh1", "dvhe", "dva1", "dvav"].contains(codec) {
            return "该视频是 Dolby Vision（\(codec == "?" ? "DV" : codec.uppercased())），iOS 原生播放器无法稳定解码，已拦截。请换 SDR / 普通 HEVC 线路或清晰度。"
        }
        if codec == "av01", !av1Supported {
            return "该视频编码为 AV01（AV1），当前设备没有 AV1 硬件解码器，无法原生播放。请换其他线路或清晰度。"
        }
        if codec == "vp09" || codec == "vp08" {
            return "该视频编码为 \(codec.uppercased())（VP9），iOS 原生播放器不支持，无法播放。请换其他线路或清晰度。"
        }
        if ["mp4v", "mpg4", "mjpa", "mjpb", "ap4h", "apch", "vvc1", "vvi1"].contains(codec) {
            return "该视频编码为 \(codec.uppercased())，iOS 原生播放器不支持，无法播放。请换其他线路或清晰度。"
        }
        if codec == "hev1", probe.container == "mp4", probe.patches.isEmpty, probe.hevcArrays == 0 {
            return "该 MP4 的 HEVC 流标记为 hev1 且 hvcC 内没有 VPS/SPS/PPS 参数集，无法改写为 hvc1，iOS 原生播放器无法播放。请换其他线路或清晰度。"
        }
        if !probe.transfer.isEmpty, !hdrEligible {
            return "该视频是 HDR（\(probe.transfer)）内容，当前设备不支持 HDR 播放。请换 SDR 清晰度或其他线路。"
        }
        return nil
    }

    static func inspect(url: URL, headers: [String: String]) async -> RawStreamProbe {
        if url.isFileURL { return inspectFile(url) }
        return await inspectRemote(url: url, headers: headers)
    }

    // MARK: 本地文件

    private static func inspectFile(_ url: URL) -> RawStreamProbe {
        var probe = RawStreamProbe()
        let fm = FileManager.default
        guard let attrs = try? fm.attributesOfItem(atPath: url.path),
              let size = (attrs[.size] as? NSNumber)?.int64Value, size > 8,
              let handle = try? FileHandle(forReadingFrom: url) else {
            return probe
        }
        defer { try? handle.close() }
        probe.totalSize = size
        let head = (try? handle.read(upToCount: 65536)) ?? Data()
        guard identifyContainer(&probe, head: head) else { return probe }
        guard probe.container == "mp4" else {
            probe.problem = evaluateRaw(probe, hdrEligible: AVPlayer.eligibleForHDRPlayback, av1Supported: MediaInspector.hardwareDecodeSupported("av01"))
            return probe
        }
        var offset: Int64 = 0
        var moovRange: Range<Int64>? = nil
        while offset + 8 <= size {
            try? handle.seek(toOffset: UInt64(offset))
            guard let header = try? handle.read(upToCount: 16), header.count >= 8,
                  let size32 = MP4BoxParser.be32(header, 0),
                  let type = MP4BoxParser.fourCC(header, 4) else { break }
            var boxSize = Int64(size32)
            var headerLen: Int64 = 8
            if size32 == 1 {
                guard header.count >= 16,
                      let hi = MP4BoxParser.be32(header, 8),
                      let lo = MP4BoxParser.be32(header, 12) else { break }
                boxSize = Int64((UInt64(hi) << 32) | UInt64(lo))
                headerLen = 16
            } else if size32 == 0 {
                boxSize = size - offset
            }
            guard boxSize >= headerLen else { break }
            if type == "moov" {
                moovRange = offset..<(offset + min(boxSize, size - offset))
                probe.moovPosition = "head"
                break
            }
            offset += boxSize
        }
        if moovRange == nil, size > 65536 {
            let tailLen = min(Int64(768 * 1024), size)
            let tailStart = size - tailLen
            try? handle.seek(toOffset: UInt64(tailStart))
            if let tail = try? handle.read(upToCount: Int(tailLen)),
               let found = MP4BoxParser.findMoovInTail(tail, baseOffset: tailStart, total: size) {
                moovRange = found.offset..<(found.offset + found.size)
                probe.moovPosition = "tail"
            }
        }
        if let range = moovRange, range.count <= 16 * 1024 * 1024 {
            try? handle.seek(toOffset: UInt64(range.lowerBound))
            if let moov = try? handle.read(upToCount: Int(range.count)), moov.count >= 8 {
                finalize(&probe, moov: moov, moovOffset: range.lowerBound)
            }
        }
        probe.problem = evaluateRaw(probe, hdrEligible: AVPlayer.eligibleForHDRPlayback, av1Supported: MediaInspector.hardwareDecodeSupported("av01"))
        return probe
    }

    // MARK: 远端（Range 读取）

    private static func inspectRemote(url: URL, headers: [String: String]) async -> RawStreamProbe {
        var probe = RawStreamProbe()
        let lower = url.absoluteString.lowercased()
        if lower.contains(".m3u8") {
            probe.container = "hls"
            probe.contentType = "application/vnd.apple.mpegurl"
            return probe
        }
        let headResult = await RangeHTTP.fetch(url: url, headers: headers, start: 0, maxBytes: 65536, timeout: 20)
        let head = headResult.data
        probe.contentType = headResult.contentType
        probe.totalSize = headResult.totalSize ?? 0
        guard !head.isEmpty, identifyContainer(&probe, head: head) else {
            probe.problem = nil
            return probe
        }
        guard probe.container == "mp4" else {
            probe.problem = evaluateRaw(probe, hdrEligible: AVPlayer.eligibleForHDRPlayback, av1Supported: MediaInspector.hardwareDecodeSupported("av01"))
            return probe
        }

        var moovData: Data? = nil
        var moovOffset: Int64 = 0

        // 1) 头部顶层 box 遍历（faststart 的 moov 在前）
        var offset: Int64 = 0
        let headEnd = Int64(head.count)
        while offset + 8 <= headEnd {
            guard let size32 = MP4BoxParser.be32(head, Int(offset)),
                  let type = MP4BoxParser.fourCC(head, Int(offset) + 4) else { break }
            var boxSize = Int64(size32)
            var headerLen: Int64 = 8
            if size32 == 1 {
                guard offset + 16 <= headEnd,
                      let hi = MP4BoxParser.be32(head, Int(offset) + 8),
                      let lo = MP4BoxParser.be32(head, Int(offset) + 12) else { break }
                boxSize = Int64((UInt64(hi) << 32) | UInt64(lo))
                headerLen = 16
            } else if size32 == 0 {
                guard probe.totalSize > offset else { break }
                boxSize = probe.totalSize - offset
            }
            guard boxSize >= headerLen else { break }
            if type == "moov" {
                if offset + boxSize <= headEnd {
                    moovData = MP4BoxParser.slice(head, Int(offset), Int(offset + boxSize))
                    moovOffset = offset
                    probe.moovPosition = "head"
                } else if boxSize <= 16 * 1024 * 1024 {
                    let result = await RangeHTTP.fetch(url: url, headers: headers, start: offset, maxBytes: Int(boxSize), timeout: 25)
                    if Int64(result.data.count) >= boxSize {
                        moovData = result.data
                        moovOffset = offset
                        probe.moovPosition = "head-ext"
                    }
                }
                break
            }
            offset += boxSize
        }

        // 2) moov 在文件尾（非 faststart）
        if moovData == nil, probe.totalSize > headEnd {
            let tailLen = min(Int64(768 * 1024), probe.totalSize)
            let tailStart = probe.totalSize - tailLen
            let tailResult = await RangeHTTP.fetch(url: url, headers: headers, start: tailStart, maxBytes: Int(tailLen), timeout: 20)
            let tail = tailResult.data
            if tail.count >= 16,
               let found = MP4BoxParser.findMoovInTail(tail, baseOffset: tailStart, total: probe.totalSize) {
                if found.size <= 16 * 1024 * 1024 {
                    if found.offset >= tailStart, found.offset - tailStart + found.size <= Int64(tail.count) {
                        moovData = MP4BoxParser.slice(tail, Int(found.offset - tailStart), Int(found.offset - tailStart + found.size))
                        moovOffset = found.offset
                        probe.moovPosition = "tail"
                    } else {
                        let result = await RangeHTTP.fetch(url: url, headers: headers, start: found.offset, maxBytes: Int(found.size), timeout: 25)
                        if Int64(result.data.count) >= found.size {
                            moovData = result.data
                            moovOffset = found.offset
                            probe.moovPosition = "tail"
                        }
                    }
                }
            }
        }

        if let moov = moovData, moov.count >= 8 {
            finalize(&probe, moov: moov, moovOffset: moovOffset)
        }
        probe.problem = evaluateRaw(probe, hdrEligible: AVPlayer.eligibleForHDRPlayback, av1Supported: MediaInspector.hardwareDecodeSupported("av01"))
        return probe
    }
}

// MARK: - 超时辅助

func withTimeoutSeconds<T: Sendable>(_ seconds: Double, _ operation: @escaping @Sendable () async -> T) async -> T? {
    await withTaskGroup(of: T?.self) { group in
        group.addTask { await operation() }
        group.addTask {
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            return nil
        }
        let first = await group.next() ?? nil
        group.cancelAll()
        return first
    }
}

// MARK: - 本地流转发（hev1 -> hvc1 补丁）

/// 进程内 127.0.0.1 HTTP 转发：把 AVPlayer 的 Range 请求转给上游（Python 网盘代理 / CDN 直链），
/// 顺带在指定偏移把 `hev1` 改写成 `hvc1`，让 AVFoundation 能解码这类 HEVC 流。
final class StreamRelay: NSObject, @unchecked Sendable {
    static let shared = StreamRelay()

    private struct Source {
        let url: URL
        let headers: [String: String]
        let patches: [BytePatch]
        let contentType: String
        let totalSize: Int64
    }

    private final class Job {
        let conn: NWConnection
        let source: Source
        let method: String
        let start: Int64
        let end: Int64
        var responseStart: Int64 = 0
        var bytesSeen: Int64 = 0
        var sentBytes: Int64 = 0
        var finished = false

        init(conn: NWConnection, source: Source, method: String, start: Int64, end: Int64) {
            self.conn = conn
            self.source = source
            self.method = method
            self.start = start
            self.end = end
        }

        var totalLength: Int64 { end - start + 1 }
    }

    private let queue = DispatchQueue(label: "com.vboxtv.streamrelay")
    private var listener: NWListener?
    private var ready = false
    private var port: UInt16 = 0
    private var sources: [String: Source] = [:]
    private var order: [String] = []
    private var seq = 0
    private var bindAttempt = 0
    private var session: URLSession!
    private var jobs: [Int: Job] = [:]

    private override init() {
        super.init()
        let opQueue = OperationQueue()
        opQueue.underlyingQueue = queue
        opQueue.maxConcurrentOperationCount = 1
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 300
        config.httpMaximumConnectionsPerHost = 4
        session = URLSession(configuration: config, delegate: self, delegateQueue: opQueue)
    }

    /// 注册一个上游流，返回给 AVPlayer 播放的本机地址；监听未就绪或参数字段不完整时返回 nil（调用方回退直连）。
    func register(url: URL, headers: [String: String], patches: [BytePatch], contentType: String, totalSize: Int64) -> URL? {
        guard totalSize > 0, !patches.isEmpty else { return nil }
        queue.sync {
            if listener == nil { startListenerLocked() }
        }
        let deadline = Date().addingTimeInterval(2.5)
        while Date() < deadline {
            var ok = false
            var dead = false
            queue.sync {
                ok = ready && port != 0
                dead = listener == nil && bindAttempt >= 6
            }
            if ok || dead { break }
            Thread.sleep(forTimeInterval: 0.02)
        }
        var result: URL? = nil
        queue.sync {
            guard ready, port != 0 else { return }
            seq += 1
            let id = String(seq)
            sources[id] = Source(url: url, headers: headers, patches: patches, contentType: contentType.isEmpty ? "video/mp4" : contentType, totalSize: totalSize)
            order.append(id)
            while order.count > 12 {
                let old = order.removeFirst()
                sources.removeValue(forKey: old)
            }
            result = URL(string: "http://127.0.0.1:\(port)/relay/\(id)")
        }
        return result
    }

    // MARK: 监听

    private func startListenerLocked() {
        let chosen = UInt16.random(in: 41000...59000)
        let params = NWParameters.tcp
        params.allowLocalEndpointReuse = true
        let endpointPort: NWEndpoint.Port = NWEndpoint.Port(rawValue: chosen) ?? .any
        params.requiredLocalEndpoint = NWEndpoint.hostPort(host: NWEndpoint.Host("127.0.0.1"), port: endpointPort)
        do {
            let listener = try NWListener(using: params)
            listener.newConnectionHandler = { [weak self] conn in
                self?.accept(conn)
            }
            listener.stateUpdateHandler = { [weak self] state in
                guard let self else { return }
                switch state {
                case .ready:
                    self.port = listener.port?.rawValue ?? chosen
                    self.ready = self.port != 0
                case .failed:
                    listener.cancel()
                    self.listener = nil
                    self.ready = false
                    self.bindAttempt += 1
                    if self.bindAttempt < 6 {
                        self.startListenerLocked()
                    }
                default:
                    break
                }
            }
            listener.start(queue: queue)
            self.listener = listener
        } catch {
            ready = false
        }
    }

    // MARK: 连接与请求解析

    private func accept(_ conn: NWConnection) {
        conn.start(queue: queue)
        receive(conn, buffer: Data())
    }

    private func receive(_ conn: NWConnection, buffer: Data) {
        conn.receive(minimumIncompleteLength: 1, maximumLength: 32768) { [weak self] data, _, isComplete, error in
            guard let self else { conn.cancel(); return }
            var buf = buffer
            if let data { buf.append(data) }
            if let end = buf.range(of: Data("\r\n\r\n".utf8)) {
                let head = Data(buf[buf.startIndex..<end.lowerBound])
                self.handleRequest(head, conn: conn)
                return
            }
            if isComplete || error != nil || buf.count > 65536 {
                conn.cancel()
                return
            }
            self.receive(conn, buffer: buf)
        }
    }

    private func sendStatus(_ conn: NWConnection, _ code: Int) {
        let reason = code == 404 ? "Not Found" : code == 416 ? "Range Not Satisfiable" : "Bad Gateway"
        let text = "HTTP/1.1 \(code) \(reason)\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
        conn.send(content: Data(text.utf8), completion: .contentProcessed { _ in conn.cancel() })
    }

    private func handleRequest(_ head: Data, conn: NWConnection) {
        let text = String(data: head, encoding: .utf8) ?? ""
        let lines = text.components(separatedBy: "\r\n")
        guard let first = lines.first else { sendStatus(conn, 404); return }
        let parts = first.split(separator: " ")
        guard parts.count >= 2 else { sendStatus(conn, 404); return }
        let method = String(parts[0]).uppercased()
        let comps = parts[1].split(separator: "/", omittingEmptySubsequences: true)
        guard comps.count >= 2, comps[0] == "relay", let source = sources[String(comps[1])] else {
            sendStatus(conn, 404)
            return
        }
        var rangeHeader = ""
        for line in lines.dropFirst() {
            guard let colon = line.firstIndex(of: ":") else { continue }
            let name = line[..<colon].trimmingCharacters(in: .whitespaces).lowercased()
            if name == "range" {
                rangeHeader = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            }
        }
        let total = source.totalSize
        var start: Int64 = 0
        var end: Int64 = total - 1
        if !rangeHeader.isEmpty {
            guard let parsed = parseRange(rangeHeader, total: total) else {
                sendStatus(conn, 416)
                return
            }
            start = parsed.start
            end = parsed.end
        }
        // 单次响应限制在 8MB 内（未指定结束位置时），边下边发，内存有界
        let maxChunk: Int64 = 8 * 1024 * 1024
        if end - start + 1 > maxChunk { end = start + maxChunk - 1 }
        guard end >= start else { sendStatus(conn, 416); return }

        var request = URLRequest(url: source.url, timeoutInterval: 30)
        request.httpMethod = method == "HEAD" ? "HEAD" : "GET"
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue(HTTP.defaultUA, forHTTPHeaderField: "User-Agent")
        for (key, value) in source.headers where !key.isEmpty && !value.isEmpty {
            request.setValue(value, forHTTPHeaderField: key)
        }
        request.setValue("identity", forHTTPHeaderField: "Accept-Encoding")
        if method != "HEAD" {
            request.setValue("bytes=\(start)-\(end)", forHTTPHeaderField: "Range")
        }
        let task = session.dataTask(with: request)
        let job = Job(conn: conn, source: source, method: method, start: start, end: end)
        jobs[task.taskIdentifier] = job
        task.resume()
    }

    private func parseRange(_ header: String, total: Int64) -> (start: Int64, end: Int64)? {
        guard let marker = header.range(of: "bytes=") else { return nil }
        let spec = header[marker.upperBound...].split(separator: ",").first.map(String.init) ?? ""
        let parts = spec.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 2 else { return nil }
        let startText = parts[0].trimmingCharacters(in: .whitespaces)
        let endText = parts[1].trimmingCharacters(in: .whitespaces)
        if startText.isEmpty {
            guard let suffix = Int64(endText), suffix > 0 else { return nil }
            return (max(0, total - suffix), total - 1)
        }
        guard let start = Int64(startText), start >= 0, start < total else { return nil }
        var end = total - 1
        if let value = Int64(endText), value >= start {
            end = min(value, total - 1)
        }
        return (start, end)
    }

    private static func parseContentRangeStart(_ header: String) -> Int64? {
        guard let marker = header.range(of: "bytes ") else { return nil }
        let rest = header[marker.upperBound...]
        guard let dash = rest.firstIndex(of: "-") else { return nil }
        return Int64(rest[..<dash].trimmingCharacters(in: .whitespaces))
    }

    /// 纯函数：把补丁应用到从 `chunkStart` 开始的一段数据上（供中继与自检共用）。
    static func applyPatches(_ data: Data, chunkStart: Int64, patches: [BytePatch]) -> Data {
        guard !patches.isEmpty else { return data }
        var out = data
        let base = out.startIndex
        for patch in patches {
            let local = patch.offset - chunkStart
            guard local >= 0, local + 4 <= Int64(out.count) else { continue }
            let start = base + Int(local)
            out.replaceSubrange(start..<(start + 4), with: Data(patch.to.utf8.prefix(4)))
        }
        return out
    }
}

extension StreamRelay: URLSessionDataDelegate {
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        guard let job = jobs[dataTask.taskIdentifier] else {
            completionHandler(.cancel)
            return
        }
        let http = response as? HTTPURLResponse
        let status = http?.statusCode ?? 0
        guard status == 206 || status == 200 else {
            job.finished = true
            jobs.removeValue(forKey: dataTask.taskIdentifier)
            sendStatus(job.conn, status == 416 ? 416 : 502)
            completionHandler(.cancel)
            return
        }
        var responseStart: Int64 = 0
        if status == 206, let contentRange = http?.value(forHTTPHeaderField: "Content-Range"),
           let parsed = StreamRelay.parseContentRangeStart(contentRange) {
            responseStart = parsed
        } else if status == 200, job.start > 0 {
            // 上游忽略了 Range：不能把从 0 开始的数据当成 job.start 处的字节返回
            job.finished = true
            jobs.removeValue(forKey: dataTask.taskIdentifier)
            sendStatus(job.conn, 502)
            completionHandler(.cancel)
            return
        }
        job.responseStart = responseStart
        job.bytesSeen = responseStart
        var contentType = job.source.contentType
        if let upstreamType = http?.value(forHTTPHeaderField: "Content-Type"), !upstreamType.isEmpty {
            let lowered = upstreamType.lowercased()
            if !lowered.contains("octet-stream") && !lowered.contains("text/html") {
                contentType = upstreamType
            }
        }
        var header = "HTTP/1.1 206 Partial Content\r\n"
        header += "Content-Type: \(contentType)\r\n"
        header += "Content-Length: \(job.totalLength)\r\n"
        header += "Content-Range: bytes \(job.start)-\(job.end)/\(job.source.totalSize)\r\n"
        header += "Accept-Ranges: bytes\r\n"
        header += "Connection: close\r\n\r\n"
        job.conn.send(content: Data(header.utf8), completion: .contentProcessed { _ in })
        if job.method == "HEAD" {
            job.finished = true
            jobs.removeValue(forKey: dataTask.taskIdentifier)
            job.conn.send(content: nil, contentContext: .defaultMessage, isComplete: true, completion: .contentProcessed { _ in job.conn.cancel() })
            completionHandler(.cancel)
            return
        }
        completionHandler(.allow)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        guard let job = jobs[dataTask.taskIdentifier], !job.finished, job.method != "HEAD" else { return }
        let remaining = job.totalLength - job.sentBytes
        guard remaining > 0 else {
            dataTask.cancel()
            return
        }
        var chunk = data
        if Int64(chunk.count) > remaining {
            chunk = Data(chunk.prefix(Int(remaining)))
        }
        let patched = StreamRelay.applyPatches(chunk, chunkStart: job.bytesSeen, patches: job.source.patches)
        job.bytesSeen += Int64(data.count)
        job.sentBytes += Int64(patched.count)
        job.conn.send(content: patched, completion: .contentProcessed { _ in })
        if job.sentBytes >= job.totalLength {
            job.finished = true
            jobs.removeValue(forKey: dataTask.taskIdentifier)
            dataTask.cancel()
            job.conn.send(content: nil, contentContext: .defaultMessage, isComplete: true, completion: .contentProcessed { _ in job.conn.cancel() })
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let job = jobs[task.taskIdentifier] else { return }
        jobs.removeValue(forKey: task.taskIdentifier)
        if !job.finished {
            job.finished = true
            job.conn.send(content: nil, contentContext: .defaultMessage, isComplete: true, completion: .contentProcessed { _ in job.conn.cancel() })
            _ = error
        }
    }
}
