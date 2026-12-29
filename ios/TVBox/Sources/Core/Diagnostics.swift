import Foundation
import UIKit
import AVFoundation
import Darwin

/// 轻量诊断日志。
///
/// 写入 `Documents/TVBoxLogs/`（已开启「文件」App 可见）：
/// - `playback.log`：每次播放的地址（去掉 query）、探测到的编码/分辨率/位深/HDR/音频编码、状态变化、错误日志
/// - `crash-pending.txt` / `crash-<时间>.txt`：崩溃信号 + 当时阶段 + 调用栈
///
/// 目的：4K 播放等问题的解码器层面排查。
enum Diag {
    static let directory: URL = {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        let dir = base.appendingPathComponent("TVBoxLogs", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    static let playbackURL: URL = directory.appendingPathComponent("playback.log")
    static let crashPendingURL: URL = directory.appendingPathComponent("crash-pending.txt")
    static let sessionURL: URL = directory.appendingPathComponent("session.alive")

    private static var currentStageName = "idle"
    private static var sessionActive = false

    private static let queue = DispatchQueue(label: "com.tvbox.diag")
    private static let stampFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd HH:mm:ss"
        return formatter
    }()

    private static func stamp() -> String {
        stampFormatter.string(from: Date())
    }

    // MARK: - 写日志

    static func log(_ message: String) {
        let line = "[\(stamp())] \(message)\n"
        queue.sync {
            append(line, to: playbackURL, limit: 400_000)
        }
    }

    /// 设置崩溃阶段标记（同时写一行日志）。
    static func stage(_ name: String) {
        currentStageName = name
        name.withCString { pointer in
            tvbox_crash_set_stage(pointer)
        }
        log("stage: \(name)")
        writeSessionMarker()
    }

    // MARK: - 内存 / 异常退出检测

    /// 当前进程物理内存占用（MB），用于判断是否是内存水位过高被 jetsam 杀掉。
    static func memoryFootprintMB() -> Double {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size)
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { pointer in
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), pointer, &count)
            }
        }
        guard result == KERN_SUCCESS else { return 0 }
        return Double(info.phys_footprint) / 1_048_576.0
    }

    /// App 进入前台：写入会话标记（最后阶段 + 内存占用），若进程被系统直接杀掉下次启动即可识别。
    static func markSessionActive() {
        sessionActive = true
        writeSessionMarker()
    }

    /// App 退到后台：视为正常结束，删除会话标记。
    static func markSessionClean() {
        sessionActive = false
        try? FileManager.default.removeItem(at: sessionURL)
    }

    private static func writeSessionMarker() {
        guard sessionActive else { return }
        let text = "stage=\(currentStageName) mem=\(Int(memoryFootprintMB()))MB ts=\(stamp())\n"
        try? text.write(to: sessionURL, atomically: true, encoding: .utf8)
    }

    /// 启动时检查上一次前台会话是否「没有崩溃信号、也没有正常退到后台」就结束了：
    /// 这通常是 jetsam 内存被杀或 watchdog 强杀，把最后阶段与内存占用写进日志方便定位。
    static func reportAbnormalSessionIfNeeded(archivedCrash: Bool) {
        defer { try? FileManager.default.removeItem(at: sessionURL) }
        guard let data = try? String(contentsOf: sessionURL, encoding: .utf8), !data.isEmpty else { return }
        guard !archivedCrash else { return }
        let last = data.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !last.hasPrefix("stage=idle") else { return }
        log("previous run ended without clean backgrounding (无崩溃信号；正常强退可忽略，否则可能是 jetsam/watchdog): \(last)")
    }

    private static func append(_ text: String, to url: URL, limit: Int) {
        guard let data = text.data(using: .utf8) else { return }
        let fm = FileManager.default
        if let attributes = try? fm.attributesOfItem(atPath: url.path),
           let size = attributes[.size] as? Int,
           size > limit {
            let old = url.deletingLastPathComponent().appendingPathComponent(url.lastPathComponent + ".1")
            try? fm.removeItem(at: old)
            try? fm.moveItem(at: url, to: old)
        }
        if let handle = try? FileHandle(forWritingTo: url) {
            defer { try? handle.close() }
            _ = try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? data.write(to: url, options: .atomic)
        }
    }

    // MARK: - 崩溃处理

    /// 启动时调用：安装信号处理器 + NSException 处理器。
    static func installCrashHandler() {
        tvbox_install_crash_handler(directory.path)
        // 必须传顶层函数引用：@convention(c) 闭包里引用静态成员会被判为「捕获上下文」而编译失败
        NSSetUncaughtExceptionHandler(tvboxUncaughtExceptionHandler)
    }

    /// 若上次运行留下了崩溃现场，把它归档为 `crash-<时间>.txt`，并在 playback.log 里记一行。
    /// 返回是否归档了崩溃现场（用于区分「有信号崩溃」与「无信号被系统杀掉」）。
    @discardableResult
    static func handlePendingCrashIfNeeded() -> Bool {
        var archived = false
        queue.sync {
            let fm = FileManager.default
            guard let attributes = try? fm.attributesOfItem(atPath: crashPendingURL.path),
                  let size = attributes[.size] as? Int, size > 0 else { return }
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyyMMdd-HHmmss"
            let dest = directory.appendingPathComponent("crash-\(formatter.string(from: Date())).txt")
            let body = (try? String(contentsOf: crashPendingURL, encoding: .utf8)) ?? ""
            let head = "以下为上次运行崩溃时记录的致命信号、所处阶段与调用栈（进程随后退出）\n"
            try? (head + body).write(to: dest, atomically: true, encoding: .utf8)
            try? fm.removeItem(at: crashPendingURL)
            pruneCrashLogs()
            append("[\(stamp())] previous run crashed -> archived to \(dest.lastPathComponent)\n", to: playbackURL, limit: 400_000)
            archived = true
        }
        return archived
    }

    private static func pruneCrashLogs() {
        let fm = FileManager.default
        guard let items = try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else { return }
        let crashes = items.filter { $0.lastPathComponent.hasPrefix("crash-") }.sorted { $0.lastPathComponent > $1.lastPathComponent }
        for old in crashes.dropFirst(3) {
            try? fm.removeItem(at: old)
        }
    }

    /// 启动时写一行版本/设备信息。
    static func logLaunchInfo() {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        let system = ProcessInfo.processInfo.operatingSystemVersionString
        var uts = utsname()
        uname(&uts)
        // 先拷到局部变量：直接 &uts.machine 会与读取 uts.machine 触发独占访问冲突
        var machineBuffer = uts.machine
        let machineCapacity = MemoryLayout.size(ofValue: machineBuffer)
        let machine = withUnsafePointer(to: &machineBuffer) {
            $0.withMemoryRebound(to: CChar.self, capacity: machineCapacity) { String(cString: $0) }
        }
        log("===== launch v\(version)(\(build)) machine=\(machine) iOS=\(system) hdrEligible=\(AVPlayerHDR.isEligible) =====")
    }

    /// 日志里用的短地址：保留 scheme/host/path，query 只记长度（避免把 token 写进日志）。
    static func shortURL(_ raw: String) -> String {
        guard let components = URLComponents(string: raw) else { return String(raw.prefix(120)) }
        var text = "\(components.scheme ?? "")://\(components.host ?? "")\(components.path)"
        if let query = components.query, !query.isEmpty {
            text += "?<\(query.count) chars>"
        }
        return String(text.prefix(200))
    }

    // MARK: - 给设置页 / 分享用

    static var latestCrashText: String? {
        let fm = FileManager.default
        guard let items = try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else { return nil }
        let crashes = items.filter { $0.lastPathComponent.hasPrefix("crash-") }.sorted { $0.lastPathComponent > $1.lastPathComponent }
        guard let newest = crashes.first else { return nil }
        return (try? String(contentsOf: newest, encoding: .utf8))
    }

    static func reportText() -> String {
        var parts: [String] = []
        if let crash = latestCrashText {
            parts.append("【最近一次崩溃记录（crash-*.txt）】\n" + crash.suffix(4000))
        }
        if let text = try? String(contentsOf: playbackURL, encoding: .utf8), !text.isEmpty {
            parts.append("【播放诊断日志 playback.log 末尾】\n" + text.suffix(12000))
        }
        if parts.isEmpty {
            parts.append("暂无诊断日志。播放任意视频后再回来看。")
        }
        return parts.joined(separator: "\n\n")
    }

    /// 日志总占用（字节）。
    static var totalBytes: Int {
        let fm = FileManager.default
        guard let items = try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.fileSizeKey]) else { return 0 }
        var total = 0
        for item in items {
            if let size = (try? item.resourceValues(forKeys: [.fileSizeKey]))?.fileSize {
                total += size
            }
        }
        return total
    }
}

/// 设备是否支持 HDR 播放（AVPlayer 提供的能力查询）。
enum AVPlayerHDR {
    static var isEligible: Bool {
        AVPlayer.eligibleForHDRPlayback
    }
}

/// 未捕获 NSException 的处理器（顶层函数才能作为 C 函数指针传给 NSSetUncaughtExceptionHandler）。
private func tvboxUncaughtExceptionHandler(_ exception: NSException) {
    let symbols = exception.callStackSymbols.joined(separator: "\n")
    let text = "\n=== NSException \(exception.name.rawValue): \(exception.reason ?? "") ===\n\(symbols)\n"
    guard let data = text.data(using: .utf8), let handle = try? FileHandle(forWritingTo: Diag.crashPendingURL) else { return }
    defer { try? handle.close() }
    _ = try? handle.seekToEnd()
    try? handle.write(contentsOf: data)
}
