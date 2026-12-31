import Foundation
import SwiftUI
import UIKit
import OpenGLES
import CoreVideo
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

// MARK: - libmpv 播放控制器（离屏 FBO + IOSurface + Metal 显示）

/// 离屏渲染槽位：
/// - `zeroCopy == true`：IOSurface 支持的 CVPixelBuffer（OpenGLES + Metal 兼容）+ CVOpenGLESTextureCache 纹理（真机零拷贝）；
/// - `zeroCopy == false`：普通 GL 纹理 FBO + 每帧 glReadPixels 回读到 Metal 兼容的 CVPixelBuffer
///   （模拟器等不支持 OpenGLES 兼容 IOSurface 的环境，错误码 -6683）。
private final class MPVRenderSlot {
    static let slotCount = 3
    let pixelBuffer: CVPixelBuffer
    let cvTexture: CVOpenGLESTexture?
    let textureName: GLuint
    var fbo: GLuint
    var inUse = false
    let zeroCopy: Bool
    /// 半浮点 FBO（RGBA16F）：10-bit / HDR 源需要高精度 FBO，否则 mpv 会退到 dumb mode（CPU 转换，4K 下极易被系统终止）
    let halfFloat: Bool

    init(pixelBuffer: CVPixelBuffer, cvTexture: CVOpenGLESTexture?, textureName: GLuint, fbo: GLuint, zeroCopy: Bool, halfFloat: Bool) {
        self.pixelBuffer = pixelBuffer
        self.cvTexture = cvTexture
        self.textureName = textureName
        self.fbo = fbo
        self.zeroCopy = zeroCopy
        self.halfFloat = halfFloat
    }
}

/// OpenGL ES 常量（避免依赖不同 SDK 头文件是否导出 ES3 的 RGBA16F / HALF_FLOAT）
private enum MPVGLFormat {
    static let rgba16F: GLint = 0x881A
    static let halfFloat: GLenum = 0x140B
}

/// 基于 libmpv 的播放控制器（参考 MarcoMovie 的真机稳定方案）：
/// - 解码：VideoToolbox（`videotoolbox-copy`）或纯软解；
/// - 渲染：专用串行 `renderQueue` 独占 OpenGL ES 3 上下文，把 mpv 画进 3 个轮转的离屏 FBO
///   （CVPixelBuffer / IOSurface）；主线程用 Metal 把同一块 IOSurface 零拷贝贴到 CAMetalLayer（`MPVMetalVideoView`）。
/// - 线程约定（render.h）：所有 `mpv_render_*` 只在 `renderQueue` 上、且 EAGLContext 为当前时调用；
///   更新回调只做合并调度；销毁时在 `renderQueue` 上释放 render context，最后再 `mpv_terminate_destroy`。
/// - 前后台：切后台前同步排空渲染队列并 glFinish；后台期间不执行任何 GL / Metal 命令。
final class MPVPlayerController: UIViewController {
    /// 是否开启 VideoToolbox 硬解（false = 纯软解，用于硬解失败后的最终降级）
    let hardwareDecode: Bool

    // 回调均在主线程调用
    var onTime: ((Double, Double) -> Void)?
    var onState: ((Bool, Bool) -> Void)?
    var onFileLoaded: ((Double) -> Void)?
    var onEnded: (() -> Void)?
    var onError: ((String) -> Void)?

    var isMPVAlive: Bool { mpv != nil && renderContext != nil }

    init(hardwareDecode: Bool = true) {
        self.hardwareDecode = hardwareDecode
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.hardwareDecode = true
        super.init(coder: coder)
    }

    private var mpv: OpaquePointer?
    private var renderContext: OpaquePointer?
    private var glContext: EAGLContext?
    private var textureCache: CVOpenGLESTextureCache?
    private let eventQueue = DispatchQueue(label: "com.vboxtv.mpv.events", qos: .userInteractive)
    private let renderQueue = DispatchQueue(label: "com.vboxtv.mpv.render", qos: .userInteractive)
    private let renderQueueKey = DispatchSpecificKey<UInt8>()
    private let stateLock = NSLock()
    private var renderScheduled = false
    private var shuttingDown = false
    private var renderingPaused = false
    private var glAllowed = true

    // 仅 renderQueue 访问
    private var slots: [MPVRenderSlot] = []
    private var retiredSlotGroups: [[MPVRenderSlot]] = []
    private var slotWidth = 0
    private var slotHeight = 0
    private var desiredWidth = 1280
    private var desiredHeight = 720
    private var videoDisplayWidth = 0
    private var videoDisplayHeight = 0
    private var slotMode: SlotMode = .auto

    private enum SlotMode {
        case auto
        case iosurface
        case readback
    }

    private var pendingLoad: (url: String, headers: [String: String], startAt: Double?, paused: Bool)?
    private var lastPaused = false
    private var lastBuffering = false
    private var cachedDuration: Double = 0
    private var firstFrameLogged = false
    private var stableReported = false
    private var lastPosLogBucket = -1
    private var aspectRefreshed = false

    private var isSimulator: Bool { MPVDecodeConfig.isSimulator }

    private var displayView: MPVMetalVideoView? { view as? MPVMetalVideoView }

    override func loadView() {
        view = MPVMetalVideoView(frame: UIScreen.main.bounds)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        renderQueue.setSpecific(key: renderQueueKey, value: 1)
        observeAppLifecycle()
        setupContext()
        setupMpv()
        updateRequestedDrawableSize()
        if let pending = pendingLoad {
            pendingLoad = nil
            performLoad(url: pending.url, headers: pending.headers, startAt: pending.startAt, paused: pending.paused)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateRequestedDrawableSize()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        // 正常情况下 PlayerView 会调用 shutdown()（主线程释放）；这里只兜底同步释放
        if let handle = mpv {
            onRenderQueueSync {
                if let gl = renderContext {
                    mpv_render_context_set_update_callback(gl, nil, nil)
                    if canUseGLNow() {
                        activateGLContext()
                        mpv_render_context_free(gl)
                    }
                }
                renderContext = nil
                if canUseGLNow() {
                    activateGLContext()
                    releaseSlotsOnQueue()
                    if let cache = textureCache {
                        CVOpenGLESTextureCacheFlush(cache, 0)
                        textureCache = nil
                    }
                    EAGLContext.setCurrent(nil)
                } else {
                    slots.removeAll()
                    textureCache = nil
                }
            }
            mpv_terminate_destroy(handle)
        }
    }

    // MARK: 初始化

    private func setupContext() {
        // 优先 OpenGL ES 3：支持半浮点 FBO，mpv 不会退到 dumb mode
        if let context = EAGLContext(api: .openGLES3) {
            glContext = context
            Diag.log("mpv: gl context=es3")
        } else if let context = EAGLContext(api: .openGLES2) {
            glContext = context
            Diag.log("mpv: gl context=es2 (es3 unavailable)")
        } else {
            Diag.log("mpv: create EAGLContext failed")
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
        // HDR / 10-bit 4K：固定 SDR 输出（Metal 层为 bgra8Unorm）并关闭逐帧峰值直方图，降低 GPU 压力
        _ = mpv_set_option_string(handle, "tone-mapping", "bt.2390")
        _ = mpv_set_option_string(handle, "hdr-compute-peak", "no")
        _ = mpv_set_option_string(handle, "target-trc", "srgb")

        let initStatus = mpv_initialize(handle)
        if initStatus < 0 {
            Diag.log("mpv: initialize failed: \(String(cString: mpv_error_string(initStatus)))")
            return
        }

        // 在专用渲染队列上创建纹理缓存 / 离屏 FBO / render context（GL 上下文只在该队列上设为 current）
        var rcStatus: Int32 = -1
        var createdSlots = 0
        renderQueue.sync {
            guard let context = glContext else { return }
            guard EAGLContext.setCurrent(context) else { return }
            var cache: CVOpenGLESTextureCache?
            let cvStatus = CVOpenGLESTextureCacheCreate(kCFAllocatorDefault, nil, context, nil, &cache)
            if cvStatus == kCVReturnSuccess, let cache {
                textureCache = cache
            }
            Diag.log("mpv: texture cache status=\(cvStatus) ok=\(textureCache != nil)")
            _ = allocateSlotsOnQueue(width: desiredWidth, height: desiredHeight)
            createdSlots = slots.count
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
                rcStatus = mpv_render_context_create(&renderContext, handle, &params)
            }
            if rcStatus >= 0, let gl = renderContext {
                mpv_render_context_set_update_callback(
                    gl,
                    mpvRenderUpdate,
                    UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
                )
            } else {
                renderContext = nil
            }
            EAGLContext.setCurrent(nil)
        }
        if rcStatus < 0 {
            Diag.log("mpv: render_context_create failed: \(String(cString: mpv_error_string(rcStatus)))")
        } else {
            Diag.log("mpv: render context ok fbo=offscreen bgra8 slots=\(createdSlots)")
        }
        mpv_observe_property(handle, 0, "time-pos", MPV_FORMAT_DOUBLE)
        mpv_observe_property(handle, 0, "duration", MPV_FORMAT_DOUBLE)
        mpv_observe_property(handle, 0, "pause", MPV_FORMAT_FLAG)
        mpv_observe_property(handle, 0, "paused-for-cache", MPV_FORMAT_FLAG)
        mpv_observe_property(handle, 0, "eof-reached", MPV_FORMAT_FLAG)
        mpv_observe_property(handle, 0, "dwidth", MPV_FORMAT_INT64)
        mpv_observe_property(handle, 0, "dheight", MPV_FORMAT_INT64)
        mpv_set_wakeup_callback(handle, { ctx in
            guard let ctx else { return }
            let controller = Unmanaged<MPVPlayerController>.fromOpaque(ctx).takeUnretainedValue()
            controller.readEvents()
        }, UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque()))
    }

    // MARK: 离屏 FBO 槽位（仅 renderQueue 调用，GL 上下文为 current）

    private func allocateSlotsOnQueue(width: Int, height: Int) -> Bool {
        guard width >= 64, height >= 64 else { return false }
        activateGLContext()
        guard let created = makeSlotsOnQueue(width: width, height: height) else { return false }
        // 旧槽位可能仍有 Metal 正在采样：移入待回收组，等其完成回调后（cleanupRetiredSlotsOnQueue）再删 GL 资源
        retireCurrentSlotsOnQueue()
        slots = created
        slotWidth = width
        slotHeight = height
        let modeName = (slotMode == .iosurface ? "iosurface" : "readback") + ((created.first?.halfFloat ?? false) ? "-f16" : "-bgra")
        Diag.log("mpv: fbo allocated \(width)x\(height) slots=\(created.count) mode=\(modeName) mem=\(Int(Diag.memoryFootprintMB()))MB")
        return true
    }

    private func makeSlotsOnQueue(width: Int, height: Int) -> [MPVRenderSlot]? {
        if slotMode == .auto, let cache = textureCache {
            if let created = allocateZeroCopySlotsOnQueue(cache: cache, width: width, height: height) {
                slotMode = .iosurface
                return created
            }
            // 模拟器等环境不支持 OpenGLES 兼容 IOSurface（-6683）：退回普通 GL 纹理 FBO + glReadPixels 回读
            Diag.log("mpv: iosurface fbo unavailable, fallback to readback")
            slotMode = .readback
        }
        return allocateReadbackSlotsOnQueue(width: width, height: height)
    }

    private func retireCurrentSlotsOnQueue() {
        let old = slots
        slots.removeAll()
        guard !old.isEmpty else { return }
        if old.allSatisfy({ !$0.inUse }) {
            discardSlots(old)
        } else {
            retiredSlotGroups.append(old)
        }
    }

    private func cleanupRetiredSlotsOnQueue() {
        guard !retiredSlotGroups.isEmpty else { return }
        activateGLContext()
        var remaining: [[MPVRenderSlot]] = []
        for group in retiredSlotGroups {
            if group.allSatisfy({ !$0.inUse }) {
                discardSlots(group)
            } else {
                remaining.append(group)
            }
        }
        retiredSlotGroups = remaining
    }

    /// 零拷贝路径（真机）：CVPixelBuffer（IOSurface，OpenGLES + Metal 兼容）+ CVOpenGLESTextureCache 纹理 + FBO。
    /// ES3 下优先 RGBA16F 半浮点 FBO（10-bit / HDR 4K 必需）；失败再退回 32BGRA。
    private func allocateZeroCopySlotsOnQueue(cache: CVOpenGLESTextureCache, width: Int, height: Int) -> [MPVRenderSlot]? {
        let supportsHalfFloat = glContext?.api == .openGLES3
        if supportsHalfFloat,
           let created = allocateZeroCopySlotsOnQueue(cache: cache, width: width, height: height, halfFloat: true) {
            return created
        }
        if supportsHalfFloat {
            Diag.log("mpv: zero-copy 16F fbo unavailable, fallback to bgra8")
        }
        return allocateZeroCopySlotsOnQueue(cache: cache, width: width, height: height, halfFloat: false)
    }

    private func allocateZeroCopySlotsOnQueue(cache: CVOpenGLESTextureCache, width: Int, height: Int, halfFloat: Bool) -> [MPVRenderSlot]? {
        let attrs: [CFString: Any] = [
            kCVPixelBufferMetalCompatibilityKey: true,
            kCVPixelBufferOpenGLESCompatibilityKey: true,
            kCVPixelBufferIOSurfacePropertiesKey: [String: Any]()
        ]
        let pixelFormat = halfFloat ? kCVPixelFormatType_64RGBAHalf : kCVPixelFormatType_32BGRA
        let internalFormat: GLint = halfFloat ? MPVGLFormat.rgba16F : GL_RGBA
        let textureFormat: GLenum = halfFloat ? GLenum(GL_RGBA) : GLenum(GL_BGRA)
        let textureType: GLenum = halfFloat ? MPVGLFormat.halfFloat : GLenum(GL_UNSIGNED_BYTE)
        var created: [MPVRenderSlot] = []
        for _ in 0..<MPVRenderSlot.slotCount {
            var pixelBufferOut: CVPixelBuffer?
            let pbStatus = CVPixelBufferCreate(
                kCFAllocatorDefault, width, height, pixelFormat, attrs as CFDictionary, &pixelBufferOut
            )
            guard pbStatus == kCVReturnSuccess, let pixelBuffer = pixelBufferOut else {
                Diag.log("mpv: zero-copy fbo failed: CVPixelBufferCreate status=\(pbStatus) halfFloat=\(halfFloat)")
                discardSlots(created)
                return nil
            }
            var cvTextureOut: CVOpenGLESTexture?
            let texStatus = CVOpenGLESTextureCacheCreateTextureFromImage(
                kCFAllocatorDefault, cache, pixelBuffer, nil,
                GLenum(GL_TEXTURE_2D), internalFormat,
                GLsizei(width), GLsizei(height),
                textureFormat, textureType,
                0, &cvTextureOut
            )
            guard texStatus == kCVReturnSuccess, let cvTexture = cvTextureOut else {
                Diag.log("mpv: zero-copy fbo failed: CreateTextureFromImage status=\(texStatus) halfFloat=\(halfFloat)")
                discardSlots(created)
                return nil
            }
            let textureName = CVOpenGLESTextureGetName(cvTexture)
            guard let fbo = makeFramebufferOnQueue(textureName: textureName) else {
                discardSlots(created)
                return nil
            }
            created.append(MPVRenderSlot(pixelBuffer: pixelBuffer, cvTexture: cvTexture, textureName: textureName, fbo: fbo, zeroCopy: true, halfFloat: halfFloat))
        }
        return created
    }

    /// 回读路径（模拟器 / 无 OpenGLES 兼容 IOSurface 的环境）：普通 GL 纹理 FBO + Metal 兼容 CVPixelBuffer。
    /// ES3 下同样优先 RGBA16F + 64RGBAHalf，失败退回 32BGRA。
    private func allocateReadbackSlotsOnQueue(width: Int, height: Int) -> [MPVRenderSlot]? {
        let supportsHalfFloat = glContext?.api == .openGLES3
        if supportsHalfFloat,
           let created = allocateReadbackSlotsOnQueue(width: width, height: height, halfFloat: true) {
            return created
        }
        if supportsHalfFloat {
            Diag.log("mpv: readback 16F fbo unavailable, fallback to bgra8")
        }
        return allocateReadbackSlotsOnQueue(width: width, height: height, halfFloat: false)
    }

    private func allocateReadbackSlotsOnQueue(width: Int, height: Int, halfFloat: Bool) -> [MPVRenderSlot]? {
        let attrs: [CFString: Any] = [
            kCVPixelBufferMetalCompatibilityKey: true,
            kCVPixelBufferIOSurfacePropertiesKey: [String: Any]()
        ]
        let pixelFormat = halfFloat ? kCVPixelFormatType_64RGBAHalf : kCVPixelFormatType_32BGRA
        var created: [MPVRenderSlot] = []
        for _ in 0..<MPVRenderSlot.slotCount {
            var pixelBufferOut: CVPixelBuffer?
            var pbStatus = CVPixelBufferCreate(
                kCFAllocatorDefault, width, height, pixelFormat, attrs as CFDictionary, &pixelBufferOut
            )
            if pbStatus != kCVReturnSuccess || pixelBufferOut == nil {
                pbStatus = CVPixelBufferCreate(kCFAllocatorDefault, width, height, pixelFormat, nil, &pixelBufferOut)
            }
            guard pbStatus == kCVReturnSuccess, let pixelBuffer = pixelBufferOut else {
                Diag.log("mpv: readback fbo failed: CVPixelBufferCreate status=\(pbStatus) halfFloat=\(halfFloat)")
                discardSlots(created)
                return nil
            }
            var texture: GLuint = 0
            glGenTextures(1, &texture)
            glBindTexture(GLenum(GL_TEXTURE_2D), texture)
            glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_MIN_FILTER), GL_LINEAR)
            glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_MAG_FILTER), GL_LINEAR)
            glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_WRAP_S), GL_CLAMP_TO_EDGE)
            glTexParameteri(GLenum(GL_TEXTURE_2D), GLenum(GL_TEXTURE_WRAP_T), GL_CLAMP_TO_EDGE)
            if halfFloat {
                glTexImage2D(
                    GLenum(GL_TEXTURE_2D), 0, MPVGLFormat.rgba16F, GLsizei(width), GLsizei(height), 0,
                    GLenum(GL_RGBA), MPVGLFormat.halfFloat, nil
                )
            } else {
                glTexImage2D(
                    GLenum(GL_TEXTURE_2D), 0, GL_RGBA, GLsizei(width), GLsizei(height), 0,
                    GLenum(GL_RGBA), GLenum(GL_UNSIGNED_BYTE), nil
                )
            }
            glBindTexture(GLenum(GL_TEXTURE_2D), 0)
            guard texture != 0, let fbo = makeFramebufferOnQueue(textureName: texture) else {
                if texture != 0 {
                    var tex = texture
                    glDeleteTextures(1, &tex)
                }
                discardSlots(created)
                return nil
            }
            created.append(MPVRenderSlot(pixelBuffer: pixelBuffer, cvTexture: nil, textureName: texture, fbo: fbo, zeroCopy: false, halfFloat: halfFloat))
        }
        return created
    }

    private func makeFramebufferOnQueue(textureName: GLuint) -> GLuint? {
        var fbo: GLuint = 0
        glGenFramebuffers(1, &fbo)
        glBindFramebuffer(GLenum(GL_FRAMEBUFFER), fbo)
        glFramebufferTexture2D(GLenum(GL_FRAMEBUFFER), GLenum(GL_COLOR_ATTACHMENT0), GLenum(GL_TEXTURE_2D), textureName, 0)
        let status = glCheckFramebufferStatus(GLenum(GL_FRAMEBUFFER))
        glBindFramebuffer(GLenum(GL_FRAMEBUFFER), 0)
        guard status == GLenum(GL_FRAMEBUFFER_COMPLETE) else {
            Diag.log("mpv: fbo incomplete status=0x\(String(status, radix: 16)) tex=\(textureName)")
            var failed = fbo
            glDeleteFramebuffers(1, &failed)
            return nil
        }
        return fbo
    }

    private func discardSlots(_ list: [MPVRenderSlot]) {
        for slot in list {
            if slot.fbo != 0 {
                glDeleteFramebuffers(1, &slot.fbo)
                slot.fbo = 0
            }
            if !slot.zeroCopy, slot.textureName != 0 {
                var tex = slot.textureName
                glDeleteTextures(1, &tex)
            }
        }
    }

    private func releaseSlotsOnQueue() {
        activateGLContext()
        discardSlots(slots)
        slots.removeAll()
        for group in retiredSlotGroups {
            discardSlots(group)
        }
        retiredSlotGroups.removeAll()
        slotWidth = 0
        slotHeight = 0
        if let cache = textureCache {
            CVOpenGLESTextureCacheFlush(cache, 0)
        }
    }

    /// 离屏 FBO 尺寸：mpv 会把画面铺满整个 FBO，因此 FBO 按「视频显示宽高比（dwidth×dheight）在 drawable 内等比缩放」分配，
    /// 余下的黑边由 Metal 只绘制 FBO 对应大小的四边形实现。
    private func fittedFBOSize() -> (width: Int, height: Int) {
        let maxW = max(64, desiredWidth)
        let maxH = max(64, desiredHeight)
        let vw = videoDisplayWidth
        let vh = videoDisplayHeight
        guard vw > 0, vh > 0 else { return (maxW, maxH) }
        let scale = min(Double(maxW) / Double(vw), Double(maxH) / Double(vh))
        let width = min(maxW, max(2, Int((Double(vw) * scale).rounded())))
        let height = min(maxH, max(2, Int((Double(vh) * scale).rounded())))
        return (width, height)
    }

    private func reallocateSlotsIfNeededOnQueue() {
        let target = fittedFBOSize()
        if !slots.isEmpty, slotWidth == target.width, slotHeight == target.height { return }
        _ = allocateSlotsOnQueue(width: target.width, height: target.height)
    }

    private func updateRequestedDrawableSize() {
        guard let displayView else { return }
        let size = displayView.drawablePixelSize
        let width = min(3840, max(64, Int(size.width.rounded())))
        let height = min(3840, max(64, Int(size.height.rounded())))
        renderQueue.async { [weak self] in
            guard let self else { return }
            guard self.desiredWidth != width || self.desiredHeight != height else { return }
            self.desiredWidth = width
            self.desiredHeight = height
            Diag.log("mpv: fbo desired \(width)x\(height)")
            self.reallocateSlotsIfNeededOnQueue()
        }
    }

    // MARK: 前后台（后台禁止 GL / Metal 命令）

    private func observeAppLifecycle() {
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(appWillResignActive), name: UIApplication.willResignActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(appDidEnterBackground), name: UIApplication.didEnterBackgroundNotification, object: nil)
        center.addObserver(self, selector: #selector(appWillEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
        center.addObserver(self, selector: #selector(appDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    @objc private func appWillResignActive() {
        stateLock.lock()
        renderingPaused = true
        stateLock.unlock()
        // 同步排空渲染队列；允许访问 GL 时 glFinish + 清理纹理缓存并释放当前上下文
        onRenderQueueSync { [weak self] in
            guard let self else { return }
            if self.canUseGLNow() {
                self.activateGLContext()
                glFinish()
                if let cache = self.textureCache {
                    CVOpenGLESTextureCacheFlush(cache, 0)
                }
                EAGLContext.setCurrent(nil)
            }
        }
    }

    @objc private func appDidEnterBackground() {
        stateLock.lock()
        renderingPaused = true
        glAllowed = false
        stateLock.unlock()
    }

    @objc private func appWillEnterForeground() {
        // 保持门关闭，直到 didBecomeActive（部分场景切换此时仍报告 .background）
    }

    @objc private func appDidBecomeActive() {
        stateLock.lock()
        glAllowed = true
        renderingPaused = false
        stateLock.unlock()
        scheduleRender()
    }

    private func canUseGLNow() -> Bool {
        stateLock.lock()
        let allowed = glAllowed
        stateLock.unlock()
        return allowed && glContext != nil && UIApplication.shared.applicationState != .background
    }

    private func isBlocked() -> Bool {
        stateLock.lock()
        defer { stateLock.unlock() }
        return shuttingDown || renderingPaused || !glAllowed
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
        lastPosLogBucket = -1
        aspectRefreshed = false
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

    /// 释放顺序遵循 libmpv 约定：停绘制 → 清更新回调 → 在渲染队列（GL 上下文为当前）释放 render context
    /// → 释放离屏槽位 → 最后在事件队列 `mpv_terminate_destroy`。
    private func teardownOnMain() {
        stateLock.lock()
        if shuttingDown {
            stateLock.unlock()
            return
        }
        shuttingDown = true
        renderingPaused = true
        stateLock.unlock()
        let handle = mpv
        let gl = renderContext
        mpv = nil
        renderContext = nil
        pendingLoad = nil
        onTime = nil
        onState = nil
        onFileLoaded = nil
        onEnded = nil
        onError = nil
        onRenderQueueSync { [weak self] in
            guard let self else { return }
            if let gl {
                mpv_render_context_set_update_callback(gl, nil, nil)
                if self.canUseGLNow() {
                    self.activateGLContext()
                    mpv_render_context_free(gl)
                }
            }
            if self.canUseGLNow() {
                self.activateGLContext()
                self.releaseSlotsOnQueue()
                if let cache = self.textureCache {
                    CVOpenGLESTextureCacheFlush(cache, 0)
                    self.textureCache = nil
                }
                EAGLContext.setCurrent(nil)
            } else {
                self.slots.removeAll()
                self.retiredSlotGroups.removeAll()
                self.textureCache = nil
            }
            self.glContext = nil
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
                    self.refreshVideoAspectFromEventThread()
                    let hwdecNow = self.getString("hwdec-current")
                    let videoCodec = self.getString("video-codec")
                    let pixelFormat = self.getString("video-params/pixelformat")
                    let primaries = self.getString("video-params/primaries")
                    Diag.stage("mpv-loaded")
                    Diag.log("mpv: stream opened dur=\(String(format: "%.1f", duration.isFinite ? duration : 0)) hwdec-current=\(hwdecNow.isEmpty ? "?" : hwdecNow) video=\(videoCodec.isEmpty ? "?" : videoCodec) pix=\(pixelFormat.isEmpty ? "?" : pixelFormat) primaries=\(primaries.isEmpty ? "?" : primaries) mem=\(Int(Diag.memoryFootprintMB()))MB")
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
                    // mpv 内核自行退出：render context 必须在主线程 / 渲染队列上释放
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
            if !aspectRefreshed, position.isFinite, position >= 0 {
                aspectRefreshed = refreshVideoAspectFromEventThread()
            }
            if position.isFinite, position >= 1 {
                let bucket = Int(position) / 5
                if bucket != lastPosLogBucket {
                    lastPosLogBucket = bucket
                    Diag.log("mpv: pos=\(Int(position))s mem=\(Int(Diag.memoryFootprintMB()))MB")
                }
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
        case "dwidth", "dheight":
            guard property.format == MPV_FORMAT_INT64, let data = property.data else { return }
            let value = Int(data.assumingMemoryBound(to: Int64.self).pointee)
            renderQueue.async { [weak self] in
                guard let self else { return }
                if name == "dwidth" {
                    if self.videoDisplayWidth == value { return }
                    self.videoDisplayWidth = value
                } else {
                    if self.videoDisplayHeight == value { return }
                    self.videoDisplayHeight = value
                }
                if !self.isBlocked(), self.renderContext != nil {
                    self.reallocateSlotsIfNeededOnQueue()
                    self.renderOnQueue()
                }
            }
        default:
            break
        }
    }

    /// 在事件线程读取视频显示尺寸（dwidth/dheight，含宽高比修正；取不到时退回 width/height），
    /// 交给渲染队列按「视频宽高比在 drawable 内等比缩放」重新分配离屏 FBO。
    @discardableResult
    private func refreshVideoAspectFromEventThread() -> Bool {
        guard let handle = mpv else { return false }
        var dw: Int64 = 0
        var dh: Int64 = 0
        mpv_get_property(handle, "dwidth", MPV_FORMAT_INT64, &dw)
        mpv_get_property(handle, "dheight", MPV_FORMAT_INT64, &dh)
        if dw <= 0 || dh <= 0 {
            var w: Int64 = 0
            var h: Int64 = 0
            mpv_get_property(handle, "width", MPV_FORMAT_INT64, &w)
            mpv_get_property(handle, "height", MPV_FORMAT_INT64, &h)
            if dw <= 0 { dw = w }
            if dh <= 0 { dh = h }
        }
        let vw = Int(dw)
        let vh = Int(dh)
        guard vw > 0, vh > 0 else { return false }
        renderQueue.async { [weak self] in
            guard let self else { return }
            if self.videoDisplayWidth == vw, self.videoDisplayHeight == vh { return }
            self.videoDisplayWidth = vw
            self.videoDisplayHeight = vh
            Diag.log("mpv: video display \(vw)x\(vh) -> fbo \(self.fittedFBOSize().width)x\(self.fittedFBOSize().height)")
            if !self.isBlocked(), self.renderContext != nil {
                self.reallocateSlotsIfNeededOnQueue()
                self.renderOnQueue()
            }
        }
        return true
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

    // MARK: 渲染（专用串行 renderQueue，独占 EAGLContext）

    /// mpv 更新回调（mpv 内部线程）：合并调度到渲染队列，不在回调里直接调用任何 mpv_render_* 接口。
    fileprivate func scheduleRender() {
        stateLock.lock()
        if shuttingDown || renderingPaused || !glAllowed {
            stateLock.unlock()
            return
        }
        if renderScheduled {
            stateLock.unlock()
            return
        }
        renderScheduled = true
        stateLock.unlock()
        renderQueue.async { [weak self] in
            guard let self else { return }
            self.stateLock.lock()
            self.renderScheduled = false
            self.stateLock.unlock()
            self.renderOnQueue()
        }
    }

    private func onRenderQueueSync(_ block: () -> Void) {
        if DispatchQueue.getSpecific(key: renderQueueKey) != nil {
            block()
        } else {
            renderQueue.sync(execute: block)
        }
    }

    private func renderOnQueue() {
        guard !isBlocked() else { return }
        guard let gl = renderContext, mpv != nil else { return }
        reallocateSlotsIfNeededOnQueue()
        guard !slots.isEmpty else { return }
        activateGLContext()
        _ = mpv_render_context_update(gl)
        guard let slot = slots.first(where: { !$0.inUse }) else {
            // 3 个槽位都被 Metal 占用：跳过本帧（不阻塞 mpv 的渲染节拍），等槽位释放后由下一次更新回调补上
            skipFrameOnQueue(gl)
            return
        }
        var fbo = mpv_opengl_fbo(fbo: Int32(slot.fbo), w: Int32(slotWidth), h: Int32(slotHeight), internal_format: slot.halfFloat ? MPVGLFormat.rgba16F : 0)
        var flip: CInt = 0
        var renderStatus: Int32 = 0
        withUnsafeMutablePointer(to: &fbo) { fboPointer in
            withUnsafeMutablePointer(to: &flip) { flipPointer in
                var params = [
                    mpv_render_param(type: MPV_RENDER_PARAM_OPENGL_FBO, data: fboPointer),
                    mpv_render_param(type: MPV_RENDER_PARAM_FLIP_Y, data: flipPointer),
                    mpv_render_param()
                ]
                renderStatus = mpv_render_context_render(gl, &params)
            }
        }
        glFlush()
        mpv_render_context_report_swap(gl)
        guard renderStatus >= 0 else { return }
        if !slot.zeroCopy {
            readBackSlotOnQueue(slot)
        }
        slot.inUse = true
        let pixelBuffer = slot.pixelBuffer
        let slotRef = slot
        let scaleX = Float(slotWidth) / Float(max(desiredWidth, 1))
        let scaleY = Float(slotHeight) / Float(max(desiredHeight, 1))
        if !firstFrameLogged {
            firstFrameLogged = true
            Diag.stage("mpv-first-frame")
            Diag.log("mpv: first frame fbo=\(slotWidth)x\(slotHeight) drawable=\(desiredWidth)x\(desiredHeight) renderer=metal slots=\(slots.count) mem=\(Int(Diag.memoryFootprintMB()))MB")
        }
        if isBlocked() {
            slotRef.inUse = false
            return
        }
        DispatchQueue.main.async { [weak self] in
            guard let self, let displayView = self.displayView,
                  UIApplication.shared.applicationState != .background else {
                self?.releaseSlotAsync(slotRef)
                return
            }
            displayView.display(pixelBuffer: pixelBuffer, scaleX: scaleX, scaleY: scaleY) { [weak self] in
                self?.releaseSlotAsync(slotRef)
            }
        }
    }

    /// 回读模式（模拟器等无 OpenGLES 兼容 IOSurface 的环境）：把 FBO 颜色读回 CVPixelBuffer 供 Metal 显示。
    private func readBackSlotOnQueue(_ slot: MPVRenderSlot) {
        let width = slotWidth
        let height = slotHeight
        guard width > 0, height > 0, slot.fbo != 0 else { return }
        let halfFloat = slot.halfFloat
        let tightRow = width * (halfFloat ? 8 : 4)
        let bytesPerRow = CVPixelBufferGetBytesPerRow(slot.pixelBuffer)
        CVPixelBufferLockBaseAddress(slot.pixelBuffer, [])
        defer { CVPixelBufferUnlockBaseAddress(slot.pixelBuffer, []) }
        guard let base = CVPixelBufferGetBaseAddress(slot.pixelBuffer) else { return }
        let readFormat: GLenum = halfFloat ? GLenum(GL_RGBA) : GLenum(GL_BGRA)
        let readType: GLenum = halfFloat ? MPVGLFormat.halfFloat : GLenum(GL_UNSIGNED_BYTE)
        glBindFramebuffer(GLenum(GL_FRAMEBUFFER), slot.fbo)
        glPixelStorei(GLenum(GL_PACK_ALIGNMENT), 4)
        if bytesPerRow == tightRow {
            glReadPixels(0, 0, GLsizei(width), GLsizei(height), readFormat, readType, base)
        } else {
            let scratch = UnsafeMutableRawPointer.allocate(byteCount: tightRow * height, alignment: 16)
            defer { scratch.deallocate() }
            glReadPixels(0, 0, GLsizei(width), GLsizei(height), readFormat, readType, scratch)
            let source = scratch.assumingMemoryBound(to: UInt8.self)
            let destination = base.assumingMemoryBound(to: UInt8.self)
            for row in 0..<height {
                memcpy(destination + row * bytesPerRow, source + row * tightRow, tightRow)
            }
        }
        glBindFramebuffer(GLenum(GL_FRAMEBUFFER), 0)
    }

    private func skipFrameOnQueue(_ gl: OpaquePointer) {        var skip: CInt = 1
        var blockForTarget: CInt = 0
        withUnsafeMutablePointer(to: &skip) { skipPointer in
            withUnsafeMutablePointer(to: &blockForTarget) { blockPointer in
                var params = [
                    mpv_render_param(type: MPV_RENDER_PARAM_SKIP_RENDERING, data: skipPointer),
                    mpv_render_param(type: MPV_RENDER_PARAM_BLOCK_FOR_TARGET_TIME, data: blockPointer),
                    mpv_render_param()
                ]
                _ = mpv_render_context_render(gl, &params)
            }
        }
        mpv_render_context_report_swap(gl)
    }

    /// Metal 完成一帧后释放槽位；若期间视图尺寸或视频宽高比变化，重新分配槽位并补渲染一帧。
    private func releaseSlotAsync(_ slot: MPVRenderSlot) {
        renderQueue.async { [weak self] in
            guard let self else { return }
            slot.inUse = false
            self.cleanupRetiredSlotsOnQueue()
            let target = self.fittedFBOSize()
            if self.slotWidth != target.width || self.slotHeight != target.height {
                self.reallocateSlotsIfNeededOnQueue()
                if !self.isBlocked(), self.renderContext != nil {
                    self.renderOnQueue()
                }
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

    private static func getProcAddress(_ name: UnsafePointer<Int8>?) -> UnsafeMutableRawPointer? {
        guard let name else { return nil }
        if let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), name) {
            return symbol
        }
        guard let symbolName = CFStringCreateWithCString(kCFAllocatorDefault, name, CFStringBuiltInEncodings.ASCII.rawValue) else {
            return nil
        }
        let identifier = CFBundleGetBundleWithIdentifier("com.apple.opengles" as CFString)
        return CFBundleGetFunctionPointerForName(identifier, symbolName)
    }
}

/// mpv render 更新回调（mpv 内部线程）：只做合并调度，不在回调里调用任何 mpv_render_* 接口。
private func mpvRenderUpdate(_ ctx: UnsafeMutableRawPointer?) {
    guard let ctx else { return }
    let controller = Unmanaged<MPVPlayerController>.fromOpaque(ctx).takeUnretainedValue()
    controller.scheduleRender()
}

// MARK: - SwiftUI 承载

/// 把已创建的 `MPVPlayerController`（离屏 FBO + Metal 显示）嵌入 SwiftUI 视图层级。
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
