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
        case .mpv: return "libmpv + VideoToolbox 硬解，适合 MKV / AV1 / Dolby Vision 等；画中画与 AirPlay 2 不可用。"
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
    static func hwdecValue(hardware: Bool, simulator: Bool) -> String {
        if simulator { return "no" }
        return hardware ? "videotoolbox" : "no"
    }

    static func currentHwdec(hardware: Bool) -> String {
#if targetEnvironment(simulator)
        return hwdecValue(hardware: hardware, simulator: true)
#else
        return hwdecValue(hardware: hardware, simulator: false)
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
            return EngineDecision(engine: .avplayer, reason: "forced-\(forced.rawValue)", blockedMessage: "当前安装包未包含 libmpv 内核，无法切换到 \(forced.label)。")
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
            let suffix = mpvAvailable ? "" : "\n\n（当前安装包未包含 libmpv 内核）"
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

/// 基于 libmpv 的播放控制器（OpenGL ES 渲染，参考 MPVKit Demo 的 vo=libmpv 方案）。
/// 仅作为 AVPlayer 的自动回退引擎：承担 MKV / FLV / TS 封装、AV1 / VP9 / VVC、Dolby Vision、
/// 无参数集 hev1、以及 AVPlayer 运行期打开/解码失败的场景。画中画 / AirPlay 2 由 AVPlayer 提供。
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
    private var defaultFBO: GLint = -1
    private let eventQueue = DispatchQueue(label: "com.vboxtv.mpv.events", qos: .userInteractive)
    private var pendingLoad: (url: String, headers: [String: String], startAt: Double?, paused: Bool)?
    private var lastPaused = false
    private var lastBuffering = false
    private var sendedShutdown = false

    private var isSimulator: Bool {
#if targetEnvironment(simulator)
        return true
#else
        return false
#endif
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        (view as? GLKView)?.backgroundColor = .black
        setupContext()
        setupMpv()
        if let pending = pendingLoad {
            pendingLoad = nil
            performLoad(url: pending.url, headers: pending.headers, startAt: pending.startAt, paused: pending.paused)
        }
    }

    // MARK: 初始化

    private func setupContext() {
        guard let context = EAGLContext(api: .openGLES2) else {
            Diag.log("mpv: create EAGLContext failed")
            return
        }
        if !EAGLContext.setCurrent(context) {
            Diag.log("mpv: EAGLContext.setCurrent failed")
        }
        (view as? GLKView)?.context = context
    }

    private func setupMpv() {
        guard mpv == nil else { return }
        guard let handle = mpv_create() else {
            Diag.log("mpv: mpv_create failed")
            return
        }
        mpv = handle
        _ = mpv_request_log_messages(handle, "warn")
        _ = mpv_set_option_string(handle, "vo", "libmpv")
        let hwdec = MPVDecodeConfig.currentHwdec(hardware: hardwareDecode)
        _ = mpv_set_option_string(handle, "hwdec", hwdec)
        Diag.log("mpv: init decode=\(hardwareDecode ? "hardware" : "software") hwdec=\(hwdec)")
        _ = mpv_set_option_string(handle, "subs-match-os-language", "yes")
        _ = mpv_set_option_string(handle, "subs-fallback", "yes")
        _ = mpv_set_option_string(handle, "osc", "no")
        _ = mpv_set_option_string(handle, "osd-level", "0")
        _ = mpv_set_option_string(handle, "input-default-bindings", "no")
        _ = mpv_set_option_string(handle, "input-vo-keyboard", "no")
        _ = mpv_set_option_string(handle, "terminal", "no")
        _ = mpv_set_option_string(handle, "config", "no")
        _ = mpv_set_option_string(handle, "keep-open", "yes")
        _ = mpv_set_option_string(handle, "user-agent", HTTP.defaultUA)

        checkError("initialize", mpv_initialize(handle))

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
            }
        }
        if let gl = mpvGL {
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

    /// 主动停止并释放 mpv 实例（可重复调用）。
    func shutdown() {
        let handle = mpv
        let gl = mpvGL
        mpv = nil
        mpvGL = nil
        pendingLoad = nil
        if let gl {
            mpv_render_context_set_update_callback(gl, nil, nil)
        }
        eventQueue.async {
            if let gl {
                mpv_render_context_free(gl)
            }
            if let handle {
                mpv_terminate_destroy(handle)
            }
        }
    }

    deinit {
        if let handle = mpv {
            if let gl = mpvGL {
                mpv_render_context_free(gl)
            }
            mpv_terminate_destroy(handle)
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
                    self.dispatchMain { [weak self] in
                        guard let self else { return }
                        let dur = duration > 0 ? duration : self.getDouble("duration")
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
                        if !trimmed.isEmpty, level.contains("error") || level.contains("fatal") || level.contains("warn") {
                            Diag.log("mpv: [\(prefix)] \(trimmed.prefix(220))")
                        }
                    }
                case MPV_EVENT_SHUTDOWN:
                    if self.mpv != nil, let gl = self.mpvGL {
                        self.mpvGL = nil
                        mpv_render_context_free(gl)
                    }
                    self.mpv = nil
                    self.dispatchMain { [weak self] in self?.onError?("mpv 内核已退出") }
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
            let duration = getDouble("duration")
            dispatchMain { [weak self] in
                self?.onTime?(position, duration)
            }
        case "duration":
            guard property.format == MPV_FORMAT_DOUBLE, let data = property.data else { return }
            let duration = data.assumingMemoryBound(to: Double.self).pointee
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

    // MARK: 渲染

    override func glkView(_ view: GLKView, drawIn rect: CGRect) {
        guard let mpvGL, mpv != nil else { return }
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

/// mpv render 更新回调：通知主线程重绘 GLKView。
private func mpvRenderUpdate(_ ctx: UnsafeMutableRawPointer?) {
    guard let ctx else { return }
    let controller = Unmanaged<MPVPlayerController>.fromOpaque(ctx).takeUnretainedValue()
    DispatchQueue.main.async {
        guard controller.isMPVAlive, let glView = controller.view as? GLKView else { return }
        glView.display()
    }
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
