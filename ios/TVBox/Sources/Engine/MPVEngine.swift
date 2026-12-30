import Foundation
import SwiftUI
import UIKit
import GLKit
import AVKit
import Libmpv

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
        case .mpv: return "libmpv + VideoToolbox 硬解（copy 模式，兼容性优先），适合 MKV / AV1 / Dolby Vision 等；画中画与 AirPlay 2 不可用。"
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
    /// 真机硬解使用 `videotoolbox-copy`（仍是 VideoToolbox 硬件解码，只把解码帧拷回内存再上传纹理）：
    /// 零拷贝 `videotoolbox` 走 mpv 的 hwdec_ios_gl 互操作（CVOpenGLESTextureCache），
    /// 在 ES3 下纹理缓存会拒绝 GL_RG（-6683）导致画面发绿，且在真机新系统上会在起播阶段卡死 / 被系统强杀。
    /// 模拟器没有 VideoToolbox，恒为 `no`。
    static func hwdecValue(hardware: Bool, simulator: Bool) -> String {
        if simulator { return "no" }
        return hardware ? "videotoolbox-copy" : "no"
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

// MARK: - libmpv 播放控制器（GLKView + mpv render API）

/// 基于 libmpv 的播放控制器（OpenGL ES 3 渲染，参考 MPVKit Demo 的 vo=libmpv 方案）。
/// 仅作为 AVPlayer 的自动回退引擎：承担 MKV / FLV / TS 封装、AV1 / VP9 / VVC、Dolby Vision、
/// 无参数集 hev1、以及 AVPlayer 运行期打开/解码失败的场景。画中画 / AirPlay 2 由 AVPlayer 提供。
///
/// 渲染线程约定（libmpv render.h）：
/// - 所有 `mpv_render_*` 调用必须在同一线程、且创建 render context 时的 EAGLContext 为当前上下文；
/// - 不能在 mpv 的唤醒 / 更新回调里直接调 `mpv_render_*`；
/// - `mpv_render_context_free` 必须在 `mpv_terminate_destroy` 之前、GL 上下文为当前时调用。
/// 这里把渲染（GLKViewController 的 60fps 绘制回调）与销毁（主线程）都放在主线程，
/// mpv 事件循环只读事件、把回调派回主线程，避免跨线程使用已释放的 render context。
final class MPVPlayerController: GLKViewController {
    /// 是否开启 VideoToolbox 硬解（false = 纯软解，用于硬解失败后的最终降级）
    let hardwareDecode: Bool

    // 回调均在主线程调用
    var onTime: ((Double, Double) -> Void)?
    var onState: ((Bool, Bool) -> Void)?
    var onFileLoaded: ((Double) -> Void)?
    var onEnded: (() -> Void)?
    var onError: ((String) -> Void)?

    var isMPVAlive: Bool { mpv != nil && mpvGL != nil }

    init(hardwareDecode: Bool = true) {
        self.hardwareDecode = hardwareDecode
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.hardwareDecode = true
        super.init(coder: coder)
    }

    private var mpv: OpaquePointer?
    private var mpvGL: OpaquePointer?
    private var glContext: EAGLContext?
    private var defaultFBO: GLint = -1
    private let eventQueue = DispatchQueue(label: "com.vboxtv.mpv.events", qos: .userInteractive)
    private var pendingLoad: (url: String, headers: [String: String], startAt: Double?, paused: Bool)?
    private var lastPaused = false
    private var lastBuffering = false
    private var cachedDuration: Double = 0
    private var isShuttingDown = false
    private var firstFrameLogged = false
    private var stableReported = false

    private var isSimulator: Bool { MPVDecodeConfig.isSimulator }

    override func viewDidLoad() {
        super.viewDidLoad()
        if let glView = view as? GLKView {
            glView.backgroundColor = .black
            glView.enableSetNeedsDisplay = false
            glView.isOpaque = true
        }
        preferredFramesPerSecond = 60
        observeAppLifecycle()
        setupContext()
        setupMpv()
        if let pending = pendingLoad {
            pendingLoad = nil
            performLoad(url: pending.url, headers: pending.headers, startAt: pending.startAt, paused: pending.paused)
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        // 正常情况下 PlayerView 会调用 shutdown()（主线程异步 terminate）；这里只兜底同步释放
        if let handle = mpv {
            if let gl = mpvGL {
                mpv_render_context_set_update_callback(gl, nil, nil)
                activateGLContext()
                mpv_render_context_free(gl)
            }
            mpv_terminate_destroy(handle)
        }
    }

    // MARK: 初始化

    private func setupContext() {
        // 优先 OpenGL ES 3：支持半浮点 FBO，mpv 不会退到 dumb mode（HDR / 10bit 走完整渲染管线）
        if let context = EAGLContext(api: .openGLES3) {
            glContext = context
            Diag.log("mpv: gl context=es3")
        } else if let context = EAGLContext(api: .openGLES2) {
            glContext = context
            Diag.log("mpv: gl context=es2 (es3 unavailable)")
        } else {
            Diag.log("mpv: create EAGLContext failed")
            return
        }
        activateGLContext()
        if let context = glContext {
            (view as? GLKView)?.context = context
        }
    }

    /// 确保本控制器创建的 EAGLContext 在当前线程为 current（GL 上下文是线程局部的）
    private func activateGLContext() {
        guard let glContext else { return }
        if EAGLContext.current() !== glContext {
            _ = EAGLContext.setCurrent(glContext)
        }
    }

    private func setupMpv() {
        guard mpv == nil else { return }
        guard let handle = mpv_create() else {
            Diag.log("mpv: mpv_create failed")
            return
        }
        mpv = handle
        _ = mpv_request_log_messages(handle, "info")
        _ = mpv_set_option_string(handle, "vo", "libmpv")
        let hwdec = MPVDecodeConfig.currentHwdec(hardware: hardwareDecode)
        _ = mpv_set_option_string(handle, "hwdec", hwdec)
        Diag.log("mpv: init decode=\(hardwareDecode ? "hardware" : "software") hwdec=\(hwdec) safety=\(MPVSafety.currentLevel)")
        _ = mpv_set_option_string(handle, "subs-match-os-language", "yes")
        _ = mpv_set_option_string(handle, "subs-fallback", "yes")
        _ = mpv_set_option_string(handle, "sub-auto", "no")
        _ = mpv_set_option_string(handle, "osc", "no")
        _ = mpv_set_option_string(handle, "osd-level", "0")
        _ = mpv_set_option_string(handle, "input-default-bindings", "no")
        _ = mpv_set_option_string(handle, "input-vo-keyboard", "no")
        _ = mpv_set_option_string(handle, "terminal", "no")
        _ = mpv_set_option_string(handle, "config", "no")
        _ = mpv_set_option_string(handle, "keep-open", "yes")
        _ = mpv_set_option_string(handle, "user-agent", HTTP.defaultUA)
        // 网盘大文件（几十 GB 的 REMUX / MKV）走本机 HTTP 代理：限制预读与解码队列，避免内存暴涨被 jetsam 杀掉
        _ = mpv_set_option_string(handle, "cache", "auto")
        _ = mpv_set_option_string(handle, "cache-on-disk", "no")
        _ = mpv_set_option_string(handle, "cache-secs", "8")
        _ = mpv_set_option_string(handle, "demuxer-readahead-secs", "4")
        _ = mpv_set_option_string(handle, "demuxer-max-bytes", "50331648")
        _ = mpv_set_option_string(handle, "demuxer-max-back-bytes", "8388608")
        _ = mpv_set_option_string(handle, "vd-queue-enable", "yes")
        _ = mpv_set_option_string(handle, "vd-queue-max-bytes", "67108864")
        _ = mpv_set_option_string(handle, "vd-queue-max-samples", "4")
        _ = mpv_set_option_string(handle, "network-timeout", "15")

        let initStatus = mpv_initialize(handle)
        if initStatus < 0 {
            Diag.log("mpv: initialize failed: \(String(cString: mpv_error_string(initStatus)))")
            return
        }

        let api = UnsafeMutableRawPointer(mutating: (MPV_RENDER_API_TYPE_OPENGL as NSString).utf8String)
        var initParams = mpv_opengl_init_params(
            get_proc_address: { _, name in
                MPVPlayerController.getProcAddress(name)
            },
            get_proc_address_ctx: nil
        )
        withUnsafeMutablePointer(to: &initParams) { initParamsPointer in
            var params = [
                mpv_render_param(type: MPV_RENDER_PARAM_API_TYPE, data: api),
                mpv_render_param(type: MPV_RENDER_PARAM_OPENGL_INIT_PARAMS, data: initParamsPointer),
                mpv_render_param()
            ]
            let status = mpv_render_context_create(&mpvGL, handle, &params)
            if status < 0 {
                Diag.log("mpv: render_context_create failed: \(String(cString: mpv_error_string(status)))")
                mpvGL = nil
            } else {
                Diag.log("mpv: render context ok")
            }
        }
        if let gl = mpvGL {
            // 更新回调只作通知：真正的 mpv_render_context_update / render 在 GLKView 的绘制回调（主线程）里做，
            // 既不在回调里调 render，也不会向主队列堆积大量 display() 任务
            mpv_render_context_set_update_callback(
                gl,
                mpvRenderUpdate,
                UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
            )
        }
        mpv_observe_property(handle, 0, "time-pos", MPV_FORMAT_DOUBLE)
        mpv_observe_property(handle, 0, "duration", MPV_FORMAT_DOUBLE)
        mpv_observe_property(handle, 0, "pause", MPV_FORMAT_FLAG)
        mpv_observe_property(handle, 0, "paused-for-cache", MPV_FORMAT_FLAG)
        mpv_observe_property(handle, 0, "eof-reached", MPV_FORMAT_FLAG)
        mpv_set_wakeup_callback(handle, { ctx in
            guard let ctx else { return }
            let controller = Unmanaged<MPVPlayerController>.fromOpaque(ctx).takeUnretainedValue()
            controller.readEvents()
        }, UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque()))
    }

    private func observeAppLifecycle() {
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(appDidEnterBackground), name: UIApplication.didEnterBackgroundNotification, object: nil)
        center.addObserver(self, selector: #selector(appWillEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
    }

    @objc private func appDidEnterBackground() {
        // Apple 禁止后台执行 OpenGL ES 命令，后台时暂停绘制
        isPaused = true
    }

    @objc private func appWillEnterForeground() {
        guard !isShuttingDown else { return }
        isPaused = false
    }

    // MARK: 播放控制

    func load(url: String, headers: [String: String], startAt: Double? = nil, paused: Bool = false) {
        guard mpv != nil else {
            pendingLoad = (url, headers, startAt, paused)
            return
        }
        performLoad(url: url, headers: headers, startAt: startAt, paused: paused)
    }

    private func performLoad(url: String, headers: [String: String], startAt: Double?, paused: Bool) {
        guard let handle = mpv else { return }
        cachedDuration = 0
        firstFrameLogged = false
        stableReported = false
        let fields = headers
            .filter { !$0.key.isEmpty && !$0.value.isEmpty && $0.key.lowercased() != "range" }
            .map { "\($0.key): \($0.value)" }
            .joined(separator: ",")
        _ = mpv_set_option_string(handle, "http-header-fields", fields)
        if let start = startAt, start.isFinite, start > 0 {
            _ = mpv_set_option_string(handle, "start", String(format: "%.2f", start))
        } else {
            _ = mpv_set_option_string(handle, "start", "none")
        }
        command("loadfile", [url, "replace"])
        if paused {
            setPause(true)
        }
    }

    func setPause(_ paused: Bool) {
        guard mpv != nil else { return }
        var value: Int32 = paused ? 1 : 0
        mpv_set_property(mpv, "pause", MPV_FORMAT_FLAG, &value)
    }

    func togglePause() {
        setPause(!getFlag("pause"))
    }

    func seek(to seconds: Double) {
        guard seconds.isFinite, mpv != nil else { return }
        command("seek", [String(format: "%.2f", max(0, seconds)), "absolute", "exact"])
    }

    func setSpeed(_ speed: Double) {
        guard mpv != nil else { return }
        var value = speed
        mpv_set_property(mpv, "speed", MPV_FORMAT_DOUBLE, &value)
    }

    func getFlag(_ name: String) -> Bool {
        guard let handle = mpv else { return false }
        var value: Int32 = 0
        mpv_get_property(handle, name, MPV_FORMAT_FLAG, &value)
        return value != 0
    }

    func getDouble(_ name: String) -> Double {
        guard let handle = mpv else { return 0 }
        var value = Double()
        mpv_get_property(handle, name, MPV_FORMAT_DOUBLE, &value)
        return value
    }

    func getString(_ name: String) -> String {
        guard let handle = mpv, let cstr = mpv_get_property_string(handle, name) else { return "" }
        defer { mpv_free(cstr) }
        return String(cString: cstr)
    }

    /// 主动停止并释放 mpv 实例（可重复调用，必须在主线程调用；非主线程会自动切回主线程）。
    func shutdown() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.shutdown() }
            return
        }
        teardownOnMain()
    }

    /// 释放顺序遵循 libmpv 约定：停绘制 → 清更新回调 → 在当前 GL 上下文调用 render_context_free → terminate_destroy。
    private func teardownOnMain() {
        isShuttingDown = true
        isPaused = true
        let handle = mpv
        let gl = mpvGL
        mpv = nil
        mpvGL = nil
        pendingLoad = nil
        onTime = nil
        onState = nil
        onFileLoaded = nil
        onEnded = nil
        onError = nil
        if let gl {
            mpv_render_context_set_update_callback(gl, nil, nil)
            activateGLContext()
            mpv_render_context_free(gl)
        }
        if let handle {
            // 保证 terminate 期间 self 仍存活（唤醒回调持有 self 的 unretained 指针）
            let keepAlive = self
            eventQueue.async {
                mpv_terminate_destroy(handle)
                withExtendedLifetime(keepAlive) {}
            }
        }
    }

    // MARK: 事件循环

    fileprivate func readEvents() {
        eventQueue.async { [weak self] in
            guard let self else { return }
            while let handle = self.mpv {
                guard let event = mpv_wait_event(handle, 0) else { break }
                let eventID = event.pointee.event_id
                if eventID == MPV_EVENT_NONE { break }
                switch eventID {
                case MPV_EVENT_PROPERTY_CHANGE:
                    self.handlePropertyChange(event)
                case MPV_EVENT_FILE_LOADED:
                    let duration = self.getDouble("duration")
                    if duration.isFinite, duration > 0 { self.cachedDuration = duration }
                    let hwdecNow = self.getString("hwdec-current")
                    let videoCodec = self.getString("video-codec")
                    Diag.log("mpv: stream opened dur=\(String(format: "%.1f", duration.isFinite ? duration : 0)) hwdec-current=\(hwdecNow.isEmpty ? "?" : hwdecNow) video=\(videoCodec.isEmpty ? "?" : videoCodec) mem=\(Int(Diag.memoryFootprintMB()))MB")
                    self.dispatchMain { [weak self] in
                        guard let self else { return }
                        let dur = duration > 0 ? duration : self.cachedDuration
                        self.onFileLoaded?(dur)
                    }
                case MPV_EVENT_END_FILE:
                    if let pointer = event.pointee.data {
                        let end = UnsafePointer<mpv_event_end_file>(OpaquePointer(pointer))!.pointee
                        let reason = end.reason
                        let code = end.error
                        if reason == MPV_END_FILE_REASON_EOF || reason == MPV_END_FILE_REASON_REDIRECT {
                            if reason == MPV_END_FILE_REASON_EOF {
                                self.dispatchMain { [weak self] in self?.onEnded?() }
                            }
                        } else if reason == MPV_END_FILE_REASON_ERROR {
                            let message = code < 0 ? String(cString: mpv_error_string(code)) : "playback error"
                            Diag.log("mpv: end-file error \(message)")
                            self.dispatchMain { [weak self] in self?.onError?(message) }
                        }
                    }
                case MPV_EVENT_LOG_MESSAGE:
                    if let pointer = event.pointee.data {
                        let message = UnsafePointer<mpv_event_log_message>(OpaquePointer(pointer))!.pointee
                        let level = message.level.map { String(cString: $0) } ?? ""
                        let prefix = message.prefix.map { String(cString: $0) } ?? ""
                        let text = message.text.map { String(cString: $0) } ?? ""
                        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                        let lower = level.lowercased()
                        let isProblem = lower.contains("error") || lower.contains("fatal") || lower.contains("warn")
                        let infoPrefixes = ["cplayer", "vd", "vo", "gl", "libmpv_render", "hwdec", "lavf", "demux", "stream", "ao", "file"]
                        let isKeyInfo = lower.contains("info") && infoPrefixes.contains { prefix.contains($0) }
                        if !trimmed.isEmpty, isProblem || isKeyInfo {
                            Diag.log("mpv: [\(prefix)] \(String(trimmed.prefix(240)))")
                        }
                    }
                case MPV_EVENT_SHUTDOWN:
                    // mpv 内核自行退出：render context 必须在主线程、GL 上下文为当前时释放
                    let errorCallback = self.onError
                    self.dispatchMain { [weak self] in
                        guard let self, self.mpv != nil else { return }
                        self.teardownOnMain()
                        errorCallback?("mpv 内核已退出")
                    }
                default:
                    break
                }
            }
        }
    }

    private func handlePropertyChange(_ event: UnsafePointer<mpv_event>) {
        guard let pointer = event.pointee.data else { return }
        let property = UnsafePointer<mpv_event_property>(OpaquePointer(pointer))!.pointee
        guard let namePointer = property.name else { return }
        let name = String(cString: namePointer)
        switch name {
        case "time-pos":
            guard property.format == MPV_FORMAT_DOUBLE, let data = property.data else { return }
            let position = data.assumingMemoryBound(to: Double.self).pointee
            let duration = cachedDuration
            if !stableReported, position.isFinite, position >= MPVSessionGuard.stableSeconds {
                stableReported = true
                MPVSessionGuard.markStable()
            }
            dispatchMain { [weak self] in
                self?.onTime?(position, duration)
            }
        case "duration":
            guard property.format == MPV_FORMAT_DOUBLE, let data = property.data else { return }
            let duration = data.assumingMemoryBound(to: Double.self).pointee
            if duration.isFinite, duration > 0 { cachedDuration = duration }
            let position = getDouble("time-pos")
            dispatchMain { [weak self] in
                self?.onTime?(position, duration)
            }
        case "pause":
            guard property.format == MPV_FORMAT_FLAG, let data = property.data else { return }
            let paused = data.assumingMemoryBound(to: Int32.self).pointee != 0
            lastPaused = paused
            emitState()
        case "paused-for-cache":
            guard property.format == MPV_FORMAT_FLAG, let data = property.data else { return }
            let buffering = data.assumingMemoryBound(to: Int32.self).pointee != 0
            lastBuffering = buffering
            emitState()
        case "eof-reached":
            guard property.format == MPV_FORMAT_FLAG, let data = property.data else { return }
            let reached = data.assumingMemoryBound(to: Int32.self).pointee != 0
            if reached {
                dispatchMain { [weak self] in self?.onEnded?() }
            }
        default:
            break
        }
    }

    private func emitState() {
        let playing = !lastPaused
        let buffering = lastBuffering
        dispatchMain { [weak self] in
            self?.onState?(playing, buffering)
        }
    }

    private func dispatchMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }

    // MARK: 渲染（主线程，GLKViewController 以 60fps 调 glkView(_:drawIn:)）

    override func glkView(_ view: GLKView, drawIn rect: CGRect) {
        guard !isShuttingDown else { return }
        // 后台不执行 GL 命令（系统禁止后台 OpenGL ES，可能被直接终止）
        guard UIApplication.shared.applicationState != .background else { return }
        activateGLContext()
        guard let mpvGL, mpv != nil else { return }
        // 先询问更新状态；没有新帧时 mpv_render_context_render 会重绘上一帧（GLKView 每帧都会 present，
        // 因此不能跳过绘制，否则 present 的是未定义内容的 drawable）
        _ = mpv_render_context_update(mpvGL)
        glClearColor(0, 0, 0, 0)
        glClear(UInt32(GL_COLOR_BUFFER_BIT))
        glGetIntegerv(UInt32(GL_FRAMEBUFFER_BINDING), &defaultFBO)
        if defaultFBO < 0 { return }
        var dims: [GLint] = [0, 0, 0, 0]
        glGetIntegerv(GLenum(GL_VIEWPORT), &dims)
        guard dims[2] > 0, dims[3] > 0 else { return }
        var fbo = mpv_opengl_fbo(
            fbo: Int32(defaultFBO),
            w: Int32(dims[2]),
            h: Int32(dims[3]),
            internal_format: 0
        )
        var flip: CInt = 1
        withUnsafeMutablePointer(to: &flip) { flipPointer in
            withUnsafeMutablePointer(to: &fbo) { fboPointer in
                var params = [
                    mpv_render_param(type: MPV_RENDER_PARAM_OPENGL_FBO, data: fboPointer),
                    mpv_render_param(type: MPV_RENDER_PARAM_FLIP_Y, data: flipPointer),
                    mpv_render_param()
                ]
                mpv_render_context_render(mpvGL, &params)
            }
        }
        mpv_render_context_report_swap(mpvGL)
        if !firstFrameLogged {
            firstFrameLogged = true
            Diag.log("mpv: first frame \(dims[2])x\(dims[3]) mem=\(Int(Diag.memoryFootprintMB()))MB")
        }
    }

    // MARK: 工具

    private func command(_ name: String, _ args: [String] = []) {
        guard let handle = mpv else { return }
        var fullArgs: [String?] = [name]
        fullArgs.append(contentsOf: args.map { Optional($0) })
        fullArgs.append(nil)
        var cArgs = fullArgs.map { $0.flatMap { UnsafePointer<CChar>(strdup($0)) } }
        defer {
            for pointer in cArgs where pointer != nil {
                free(UnsafeMutablePointer(mutating: pointer!))
            }
        }
        let status = mpv_command(handle, &cArgs)
        if status < 0 {
            Diag.log("mpv: command \(name) failed: \(String(cString: mpv_error_string(status)))")
        }
    }

    private func checkError(_ label: String, _ status: Int32) {
        if status < 0 {
            Diag.log("mpv: \(label) failed: \(String(cString: mpv_error_string(status)))")
        }
    }

    private static func getProcAddress(_ name: UnsafePointer<Int8>?) -> UnsafeMutableRawPointer? {
        guard let name else { return nil }
        let symbolName = CFStringCreateWithCString(kCFAllocatorDefault, name, CFStringBuiltInEncodings.ASCII.rawValue)
        let identifier = CFBundleGetBundleWithIdentifier("com.apple.opengles" as CFString)
        return CFBundleGetFunctionPointerForName(identifier, symbolName)
    }
}

/// mpv render 更新回调（mpv 内部线程）：只作通知，不在回调里调用任何 mpv_render_* 接口。
/// 实际渲染由 GLKViewController 的 60fps 绘制回调驱动（先 mpv_render_context_update 判断是否有新帧）。
private func mpvRenderUpdate(_ ctx: UnsafeMutableRawPointer?) {
    // no-op：避免向主队列堆积大量 display() 任务
}

// MARK: - SwiftUI 承载

/// 把已创建的 `MPVPlayerController` 嵌入 SwiftUI 视图层级。
struct MPVGLHostView: UIViewControllerRepresentable {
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
