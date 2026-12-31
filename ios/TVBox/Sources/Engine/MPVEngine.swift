import Foundation
import SwiftUI
import UIKit
import CoreVideo
import AVKit

// MARK: - 引擎种类与决策（纯逻辑，可单测）

/// 播放内核：AVPlayer（原生，PiP / AirPlay 2）+ libmpv 硬解（VideoToolbox）+ libmpv 软解（CPU）。
/// 自动选择时按 `EnginePlanner.candidates` 的顺序依次尝试，任一环节失败自动降级到下一个内核。
enum PlayerEngineKind: String, Sendable, Equatable, CaseIterable {
    case avplayer
    case mpv
    case mpvSoft

    var label: String {
        switch self {
        case .avplayer: return "AVPlayer"
        case .mpv: return "libmpv 硬解"
        case .mpvSoft: return "libmpv 软解"
        }
    }

    /// 是否走 libmpv（硬解 / 软解都属于 libmpv 渲染链路）
    var usesMPV: Bool { self == .mpv || self == .mpvSoft }

    /// libmpv 是否开启 VideoToolbox 硬件解码
    var hardwareDecode: Bool { self == .mpv }
}

/// 用户可选的内核偏好（设置页 / 播放页菜单）；`auto` 表示交给自动选择。
enum EnginePreference: String, CaseIterable, Identifiable {
    case auto
    case avplayer
    case mpv
    case mpvSoft

    var id: String { rawValue }

    var label: String {
        switch self {
        case .auto: return "自动选择（推荐）"
        case .avplayer: return "AVPlayer"
        case .mpv: return "libmpv 硬解"
        case .mpvSoft: return "libmpv 软解"
        }
    }

    var detail: String {
        switch self {
        case .auto: return "AVPlayer 优先（保留画中画 / AirPlay 2）；不支持的封装与编码自动切到 libmpv 硬解，硬解异常再降级 libmpv 软解。"
        case .avplayer: return "只用系统原生 AVPlayer，不自动回退；不支持的格式会直接提示。"
        case .mpv: return "libmpv + VideoToolbox 零拷贝硬解（MarcoMovie 同款 GLES3 FBO + Metal 管线），适合 MKV / AV1 / Dolby Vision 等；画中画与 AirPlay 2 不可用。"
        case .mpvSoft: return "libmpv 纯软件解码，兼容性最好，适合硬解花屏 / 黑屏 / 无声；功耗略高。"
        }
    }

    /// 对应的强制内核；`auto` 返回 nil（交给 EnginePlanner 自动决策）。
    var engine: PlayerEngineKind? {
        switch self {
        case .auto: return nil
        case .avplayer: return .avplayer
        case .mpv: return .mpv
        case .mpvSoft: return .mpvSoft
        }
    }

    init(engine: PlayerEngineKind?) {
        switch engine {
        case .none: self = .auto
        case .some(.avplayer): self = .avplayer
        case .some(.mpv): self = .mpv
        case .some(.mpvSoft): self = .mpvSoft
        }
    }
}

/// libmpv 解码参数（纯函数，自检可断言）
enum MPVDecodeConfig {
    /// 真机硬解使用 `videotoolbox` 零拷贝互操作：MarcoMovie 的桥接层（libmpv 0.36 + OpenGL ES 3 上下文 +
    /// RGBA16F / 32BGRA 离屏 FBO + Metal 显示）在真机上长期验证过的路径，mpv 可直接把 VideoToolbox 解码帧
    /// 通过 IOSurface / GL 纹理零拷贝渲染，不再进入 dumb mode。
    /// 模拟器没有 VideoToolbox，恒为 `no`。
    static func hwdecValue(hardware: Bool, simulator: Bool) -> String {
        if simulator { return "no" }
        return hardware ? "videotoolbox" : "no"
    }

    static func currentHwdec(hardware: Bool) -> String {
        MPVSafety.hwdec(level: MPVSafety.currentLevel, hardware: hardware, simulator: isSimulator)
    }

    static var isSimulator: Bool {
#if targetEnvironment(simulator)
        return true
#else
        return false
#endif
    }
}

struct EngineDecision: Equatable, Sendable {
    let engine: PlayerEngineKind
    let reason: String
    /// 非空表示两个引擎都用不了（或用户强制 AVPlayer 且它明确不支持），界面应显示这段文案
    let blockedMessage: String?
}

enum EnginePlanner {
    /// 给日志用的短原因（`mkv` / `av1-unsupported` / `dolby-vision` …）。
    static func shortReason(raw: RawStreamProbe, probe: MediaProbe) -> String {
        if raw.container == "mkv" { return "mkv" }
        if raw.container == "flv" { return "flv" }
        if raw.container == "ts" { return "ts" }
        let rawCodec = raw.videoCodec.lowercased()
        let probeCodec = probe.videoCodec.lowercased()
        let dolby = ["dvh1", "dvhe", "dva1", "dvav"]
        if raw.dolbyVision || dolby.contains(rawCodec) || dolby.contains(probeCodec) { return "dolby-vision" }
        if rawCodec == "av01" || probeCodec == "av01" { return "av1-unsupported" }
        if ["vp09", "vp08"].contains(rawCodec) || ["vp09", "vp08"].contains(probeCodec) { return "vp9" }
        if ["vvc1", "vvi1"].contains(rawCodec) || ["vvc1", "vvi1"].contains(probeCodec) { return "vvc" }
        if rawCodec == "hev1", raw.patches.isEmpty, raw.hevcArrays == 0 { return "hev1-no-arrays" }
        if !raw.transfer.isEmpty || !probe.transfer.isEmpty { return "hdr-unsupported" }
        return "codec-unsupported"
    }

    /// 多内核候选链（按尝试顺序）：自动模式下 AVPlayer 优先，其后是 libmpv 硬解、libmpv 软解；
    /// 容器 / 编码对 AVPlayer 不友好时直接从 libmpv 硬解开始；没有 libmpv 时只能 AVPlayer（或无法播放）。
    static func candidates(
        raw: RawStreamProbe,
        probe: MediaProbe,
        forced: PlayerEngineKind?,
        autoFallback: Bool,
        mpvAvailable: Bool
    ) -> [PlayerEngineKind] {
        if let forced = forced {
            switch forced {
            case .avplayer:
                return [.avplayer]
            case .mpv:
                return mpvAvailable ? [.mpv, .mpvSoft] : []
            case .mpvSoft:
                return mpvAvailable ? [.mpvSoft] : []
            }
        }
        let rawProblem = raw.problem ?? MP4RawInspector.evaluateRaw(
            raw,
            hdrEligible: AVPlayer.eligibleForHDRPlayback,
            av1Supported: MediaInspector.hardwareDecodeSupported("av01")
        )
        let hasProblem = (rawProblem ?? probe.problem) != nil
        if hasProblem {
            guard autoFallback, mpvAvailable else { return [] }
            return [.mpv, .mpvSoft]
        }
        return mpvAvailable ? [.avplayer, .mpv, .mpvSoft] : [.avplayer]
    }

    /// AVPlayer 优先；AVFoundation / 容器探测明确不支持时，在允许自动回退且有 libmpv 的情况下改走 libmpv。
    /// 返回候选链中的首个内核；被拦截时给出提示文案。
    static func decide(
        raw: RawStreamProbe,
        probe: MediaProbe,
        forced: PlayerEngineKind?,
        autoFallback: Bool,
        mpvAvailable: Bool
    ) -> EngineDecision {
        if let forced = forced, forced.usesMPV {
            if mpvAvailable {
                return EngineDecision(engine: forced, reason: "forced-\(forced.rawValue)", blockedMessage: nil)
            }
            return EngineDecision(engine: .avplayer, reason: "forced-\(forced.rawValue)", blockedMessage: "当前无法使用 libmpv 内核（安装包未包含，或已被本机兼容模式停用）。")
        }
        // raw.problem 可能尚未写入（纯逻辑调用 / HLS 走 probe）：这里按同一套规则补算一次，
        // 空 RawStreamProbe（container=unknown, codec=?）不会产生误判。
        let rawProblem = raw.problem ?? MP4RawInspector.evaluateRaw(
            raw,
            hdrEligible: AVPlayer.eligibleForHDRPlayback,
            av1Supported: MediaInspector.hardwareDecodeSupported("av01")
        )
        if let problem = rawProblem ?? probe.problem {
            let reason = shortReason(raw: raw, probe: probe)
            if forced == .avplayer {
                return EngineDecision(engine: .avplayer, reason: reason, blockedMessage: problem)
            }
            if autoFallback, mpvAvailable {
                return EngineDecision(engine: .mpv, reason: reason, blockedMessage: nil)
            }
            let suffix = mpvAvailable ? "" : "\n\n（libmpv 内核当前不可用）"
            return EngineDecision(engine: .avplayer, reason: reason, blockedMessage: problem + suffix)
        }
        return EngineDecision(engine: .avplayer, reason: "avplayer", blockedMessage: nil)
    }
}

// MARK: - libmpv 可用性 / 自检

enum MPVProbe {
    static func apiVersion() -> UInt {
        UInt(mpv_client_api_version())
    }

    static var available: Bool {
        apiVersion() >= 0x20000
    }

    /// 自检：创建实例、设置 vo=libmpv、初始化、读取 mpv-version 后销毁。
    static func selfCheck() -> (ok: Bool, version: String, detail: String) {
        guard let handle = mpv_create() else {
            return (false, "", "mpv_create failed")
        }
        _ = mpv_set_option_string(handle, "vo", "libmpv")
        _ = mpv_set_option_string(handle, "audio", "no")
        _ = mpv_set_option_string(handle, "terminal", "no")
        _ = mpv_set_option_string(handle, "config", "no")
        _ = mpv_set_option_string(handle, "msg-level", "all=no")
        let initStatus = mpv_initialize(handle)
        if initStatus < 0 {
            let reason = String(cString: mpv_error_string(initStatus))
            mpv_terminate_destroy(handle)
            return (false, "", "mpv_initialize failed: \(reason)")
        }
        var version = ""
        if let cstr = mpv_get_property_string(handle, "mpv-version") {
            version = String(cString: cstr)
            mpv_free(cstr)
        }
        mpv_terminate_destroy(handle)
        let api = apiVersion()
        let detail = "api=\(api >> 16).\(api & 0xFFFF) version=\(version)"
        return (!version.isEmpty, version, detail)
    }
}

// MARK: - libmpv 播放控制器（MarcoMovie 原生桥接：GLES3 离屏 16F FBO + IOSurface 环形缓冲 + Metal 显示）

/// 基于 libmpv 0.36（Mpv.xcframework v0.6.0）的播放控制器。
/// 解码 / 渲染 / 销毁 / 前后台门控由 MarcoMovie 的 `MMMpvNativeBridge`（Objective-C++，GPL-3.0）负责：
/// - 解码：VideoToolbox 零拷贝 `videotoolbox`（真机）；模拟器或安全等级 ≥ 1 时为 `no`（软解）；
/// - 渲染：专用串行渲染队列独占 OpenGL ES 3 上下文，mpv 画进 4 槽轮转离屏 FBO
///   （IOSurface 支持的 CVPixelBuffer，ES3 下优先 RGBA16F 半浮点，失败退回 32BGRA），
///   主线程用 Metal 把同一块 IOSurface 零拷贝贴到 CAMetalLayer（`MPVMetalVideoView`）；
/// - 文本字幕不走 libass（桥接层设置 `sub-font-provider=none`），避免 CJK 字体扫描卡顿与内存峰值；
/// - 切后台前同步排空渲染队列 + `glFinish` 并关闭 GL 上下文访问，后台不执行任何 GL / Metal 命令。
/// 本类只做 Swift 侧适配：视图承载、Metal 帧展示、事件映射、日志、以及与播放页回调对接。
final class MPVPlayerController: UIViewController {
    /// 是否开启 VideoToolbox 硬解（false = 纯软解，用于硬解失败后的最终降级）
    let hardwareDecode: Bool

    // 回调均在主线程调用
    var onTime: ((Double, Double) -> Void)?
    var onState: ((Bool, Bool) -> Void)?
    var onFileLoaded: ((Double) -> Void)?
    var onEnded: (() -> Void)?
    var onError: ((String) -> Void)?

    private var bridge: MMMpvNativeBridge?
    private var isShuttingDown = false
    private var cachedDuration: Double = 0
    private var lastPaused = false
    private var lastBuffering = false
    private var lastPosLogBucket = -1
    private var stableReported = false
    private var endedReported = false
    private var firstFrameLogged = false
    private let firstFrameLock = NSLock()
    private var pendingLoad: (url: String, headers: [String: String], startAt: Double?, paused: Bool)?

    var isMPVAlive: Bool { bridge != nil && !isShuttingDown }

    init(hardwareDecode: Bool = true) {
        self.hardwareDecode = hardwareDecode
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.hardwareDecode = true
        super.init(coder: coder)
    }

    private var displayView: MPVMetalVideoView? { view as? MPVMetalVideoView }

    override func loadView() {
        view = MPVMetalVideoView(frame: UIScreen.main.bounds)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        observeAppLifecycle()
        setupBridge()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let displayView, let bridge, !isShuttingDown else { return }
        let size = displayView.drawablePixelSize
        if size.width >= 2, size.height >= 2 {
            bridge.resizeDrawable(size)
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        if let bridge {
            bridge.setOnFrameReady(nil)
            bridge.setOnEvent(nil)
            bridge.destroy()
        }
    }

    // MARK: 桥接初始化与配置

    private func setupBridge() {
        guard let displayView else { return }
        var size = displayView.drawablePixelSize
        if size.width < 2 || size.height < 2 {
            size = CGSize(width: 1280, height: 720)
        }
        guard let created = MMMpvNativeBridge(renderSize: size) else {
            Diag.log("mpv: bridge create failed (renderer unavailable)")
            DispatchQueue.main.async { [weak self] in
                self?.onError?("libmpv 渲染器初始化失败")
            }
            return
        }
        bridge = created
        Diag.log("mpv: bridge ready renderer=gles-fbo-metal halfFloat=\(created.isHalfFloatFboActive) size=\(Int(size.width))x\(Int(size.height)) mem=\(Int(Diag.memoryFootprintMB()))MB")
        configureOptions(created)

        created.setOnFrameReady { [weak self, weak created] pixelBuffer in
            guard let self, let active = created else { return }
            active.setPixelBuffer(pixelBuffer, metalInUse: true)
            self.firstFrameLock.lock()
            let isFirst = !self.firstFrameLogged
            if isFirst { self.firstFrameLogged = true }
            self.firstFrameLock.unlock()
            if isFirst {
                Diag.stage("mpv-first-frame")
                Diag.log("mpv: first frame target=\(CVPixelBufferGetWidth(pixelBuffer))x\(CVPixelBufferGetHeight(pixelBuffer)) renderer=gl-metal halfFloat=\(active.isHalfFloatFboActive) mem=\(Int(Diag.memoryFootprintMB()))MB")
            }
            DispatchQueue.main.async { [weak self] in
                guard let self, let view = self.displayView, !self.isShuttingDown,
                      UIApplication.shared.applicationState != .background else {
                    active.setPixelBuffer(pixelBuffer, metalInUse: false)
                    return
                }
                view.display(pixelBuffer: pixelBuffer, scaleX: 1, scaleY: 1) {
                    active.setPixelBuffer(pixelBuffer, metalInUse: false)
                }
            }
        }
        created.setOnEvent { [weak self] name, payload in
            self?.handleEvent(name, payload)
        }
        if let pending = pendingLoad {
            pendingLoad = nil
            performLoad(url: pending.url, headers: pending.headers, startAt: pending.startAt, paused: pending.paused)
        }
    }

    private func configureOptions(_ bridge: MMMpvNativeBridge) {
        let hwdec = MPVDecodeConfig.currentHwdec(hardware: hardwareDecode)
        // 解码：真机 VideoToolbox 零拷贝 videotoolbox；安全等级 ≥ 1 或模拟器为 no（软解）
        bridge.setPropertyString("hwdec", value: hwdec)
        bridge.setPropertyString("hwdec-image-format", value: "auto")
        bridge.setPropertyString("vd-lavc-threads", value: "auto")
        // 网络 / 播放节流（与 MarcoMovie 的真机稳定参数一致）
        bridge.setPropertyString("tls-verify", value: "no")
        bridge.setPropertyString("network-timeout", value: "12")
        bridge.setPropertyString("cache-pause-initial", value: "no")
        bridge.setPropertyString("cache-pause-wait", value: "0.25")
        bridge.setPropertyString("demuxer-readahead-secs", value: "30")
        bridge.setPropertyString("user-agent", value: HTTP.defaultUA)
        // 画面按视频宽高比在 FBO 内留黑边（Metal 侧整屏 1:1 贴图）
        bridge.setPropertyString("keepaspect", value: "yes")
        bridge.setPropertyString("video-aspect-override", value: "-1")
        // 按物理内存分级的 demuxer 缓存（与 MarcoMovie 相同策略），避免几十 GB 网盘文件把内存顶爆
        let memGiB = Double(ProcessInfo.processInfo.physicalMemory) / (1024 * 1024 * 1024)
        let maxBytes: String
        let maxBackBytes: String
        if memGiB <= 3.2 {
            maxBytes = "48MiB"
            maxBackBytes = "16MiB"
        } else if memGiB <= 4.5 {
            maxBytes = "64MiB"
            maxBackBytes = "32MiB"
        } else if memGiB <= 6.5 {
            maxBytes = "160MiB"
            maxBackBytes = "48MiB"
        } else {
            maxBytes = "256MiB"
            maxBackBytes = "64MiB"
        }
        bridge.setPropertyString("demuxer-max-bytes", value: maxBytes)
        bridge.setPropertyString("demuxer-max-back-bytes", value: maxBackBytes)
        Diag.log("mpv: init decode=\(hardwareDecode ? "hardware" : "software") hwdec=\(hwdec) safety=\(MPVSafety.currentLevel) renderer=gles-fbo-metal cache=\(maxBytes)")
    }

    // MARK: 前后台（后台零 GL / 零 Metal）

    private func observeAppLifecycle() {
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(appWillResignActive), name: UIApplication.willResignActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(appDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    @objc private func appWillResignActive() {
        guard let bridge, !isShuttingDown else { return }
        bridge.setRenderingPaused(true)
        bridge.setBackgroundSoftwarePiPMode(false, allowGLContextAccess: false)
    }

    @objc private func appDidBecomeActive() {
        guard let bridge, !isShuttingDown else { return }
        bridge.setBackgroundSoftwarePiPMode(false, allowGLContextAccess: true)
        bridge.setRenderingPaused(false)
    }

    // MARK: 播放控制

    func load(url: String, headers: [String: String], startAt: Double? = nil, paused: Bool = false) {
        guard bridge != nil, !isShuttingDown else {
            pendingLoad = (url, headers, startAt, paused)
            return
        }
        performLoad(url: url, headers: headers, startAt: startAt, paused: paused)
    }

    private func performLoad(url: String, headers: [String: String], startAt: Double?, paused: Bool) {
        guard let bridge, !isShuttingDown else { return }
        cachedDuration = 0
        lastPosLogBucket = -1
        stableReported = false
        endedReported = false
        firstFrameLock.lock()
        firstFrameLogged = false
        firstFrameLock.unlock()
        let fields = headers
            .filter { !$0.key.isEmpty && !$0.value.isEmpty && $0.key.lowercased() != "range" }
            .map { "\($0.key): \($0.value)" }
        bridge.setHttpHeaderFields(fields)
        if let start = startAt, start.isFinite, start > 0 {
            bridge.setPropertyString("start", value: String(format: "%.2f", start))
        } else {
            bridge.setPropertyString("start", value: "none")
        }
        bridge.command(["loadfile", url, "replace"])
        if paused {
            setPause(true)
        }
    }

    func setPause(_ paused: Bool) {
        bridge?.setPropertyString("pause", value: paused ? "yes" : "no")
    }

    func togglePause() {
        setPause(!getFlag("pause"))
    }

    func seek(to seconds: Double) {
        guard seconds.isFinite else { return }
        bridge?.command(["seek", String(format: "%.2f", max(0, seconds)), "absolute"])
    }

    func setSpeed(_ speed: Double) {
        guard speed.isFinite else { return }
        bridge?.setPropertyString("speed", value: String(format: "%.2f", speed))
    }

    func getFlag(_ name: String) -> Bool {
        bridge?.getPropertyFlag(name, defaultValue: false) ?? false
    }

    /// 主动停止并释放 mpv 实例（可重复调用，必须在主线程调用；非主线程会自动切回主线程）。
    func shutdown() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.shutdown() }
            return
        }
        guard !isShuttingDown else { return }
        isShuttingDown = true
        let current = bridge
        bridge = nil
        pendingLoad = nil
        onTime = nil
        onState = nil
        onFileLoaded = nil
        onEnded = nil
        onError = nil
        if let current {
            current.setOnFrameReady(nil)
            current.setOnEvent(nil)
            current.destroy()
        }
    }

    // MARK: 事件映射（桥接层已切到主线程回调）

    private func handleEvent(_ name: String, _ payload: [String: Any]) {
        guard !isShuttingDown else { return }
        switch name {
        case "file-loaded":
            let flagged = bridge?.getPropertyDouble("duration", defaultValue: 0) ?? 0
            if flagged.isFinite, flagged > 0 { cachedDuration = flagged }
            let hwdecNow = bridge?.getPropertyString("hwdec-current") ?? ""
            let videoCodec = bridge?.getPropertyString("video-codec") ?? ""
            let pixelFormat = bridge?.getPropertyString("video-params/pixelformat") ?? ""
            let primaries = bridge?.getPropertyString("video-params/primaries") ?? ""
            Diag.stage("mpv-loaded")
            Diag.log("mpv: stream opened dur=\(String(format: "%.1f", flagged.isFinite ? flagged : 0)) hwdec-current=\(hwdecNow.isEmpty ? "?" : hwdecNow) video=\(videoCodec.isEmpty ? "?" : videoCodec) pix=\(pixelFormat.isEmpty ? "?" : pixelFormat) primaries=\(primaries.isEmpty ? "?" : primaries) halfFloat=\(bridge?.isHalfFloatFboActive ?? false) mem=\(Int(Diag.memoryFootprintMB()))MB")
            onFileLoaded?(flagged)
        case "property-change":
            guard let prop = payload["name"] as? String else { return }
            switch prop {
            case "time-pos":
                guard let position = payload["value"] as? Double, position.isFinite, position >= 0 else { return }
                if !stableReported, position >= MPVSessionGuard.stableSeconds {
                    stableReported = true
                    MPVSessionGuard.markStable()
                }
                if position >= 1 {
                    let bucket = Int(position) / 5
                    if bucket != lastPosLogBucket {
                        lastPosLogBucket = bucket
                        Diag.log("mpv: pos=\(Int(position))s mem=\(Int(Diag.memoryFootprintMB()))MB")
                    }
                }
                onTime?(position, cachedDuration)
            case "duration":
                if let duration = payload["value"] as? Double, duration.isFinite, duration > 0 {
                    cachedDuration = duration
                }
            case "pause":
                lastPaused = (payload["value"] as? Bool) ?? false
                emitState()
            case "paused-for-cache":
                lastBuffering = (payload["value"] as? Bool) ?? false
                emitState()
            case "eof-reached":
                if (payload["value"] as? Bool) == true {
                    reportEndedOnce()
                }
            default:
                break
            }
        case "end-file":
            let reason = (payload["reason"] as? Int) ?? -1
            if reason == 0 {
                reportEndedOnce()
            } else if reason == 4 {
                let message = (payload["errorString"] as? String) ?? "playback error"
                Diag.log("mpv: end-file error \(message)")
                onError?(message)
            }
        case "log-message":
            let prefix = (payload["prefix"] as? String) ?? ""
            let level = ((payload["level"] as? String) ?? "").lowercased()
            let text = ((payload["text"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let isProblem = level.contains("error") || level.contains("fatal") || level.contains("warn")
            let infoPrefixes = ["cplayer", "vd", "vo", "gl", "libmpv_render", "hwdec", "lavf", "demux", "stream", "ao", "file", "sws", "zimg"]
            let isKeyInfo = level.contains("info") && infoPrefixes.contains { prefix.contains($0) }
            if !text.isEmpty, isProblem || isKeyInfo {
                Diag.log("mpv: [\(prefix)] \(String(text.prefix(240)))")
            }
        case "shutdown":
            if !isShuttingDown {
                onError?("mpv 内核已退出")
            }
        default:
            break
        }
    }

    private func emitState() {
        onState?(!lastPaused, lastBuffering)
    }

    private func reportEndedOnce() {
        guard !endedReported else { return }
        endedReported = true
        onEnded?()
    }
}

// MARK: - SwiftUI 承载

/// 把已创建的 `MPVPlayerController`（MarcoMovie 桥接：GLES3 FBO + Metal 显示）嵌入 SwiftUI 视图层级。
struct MPVHostView: UIViewControllerRepresentable {
    let controller: MPVPlayerController

    func makeUIViewController(context: Context) -> MPVPlayerController {
        controller
    }

    func updateUIViewController(_ uiViewController: MPVPlayerController, context: Context) {}
}

/// 系统 AirPlay 2 路由选择按钮（仅 AVPlayer 内核可用）。
struct AirPlayRoutePicker: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView()
        picker.backgroundColor = .clear
        picker.tintColor = .white
        picker.activeTintColor = .white
        picker.prioritizesVideoDevices = true
        return picker
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {
        uiView.tintColor = .white
    }
}
