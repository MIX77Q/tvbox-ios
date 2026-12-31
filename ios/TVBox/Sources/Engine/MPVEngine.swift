import Foundation
import SwiftUI
import UIKit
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
    /// 真机硬解使用 `videotoolbox-copy`（仍是 VideoToolbox 硬件解码，只把解码帧拷回内存再由 mpv 软件渲染写入像素缓冲）：
    /// 零拷贝 `videotoolbox` 走 mpv 的 hwdec_ios_gl 互操作（CVOpenGLESTextureCache），
    /// 在真机新系统上会在起播阶段卡死 / 被系统强杀，因此不再使用。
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

// MARK: - libmpv 播放控制器（软件渲染到 CVPixelBuffer + Metal 显示）

/// 离屏渲染槽位：一块 Metal 兼容的 CVPixelBuffer（32BGRA，IOSurface 支撑）。
/// mpv 用软件渲染 API（MPV_RENDER_API_TYPE_SW）把当前帧（已缩放 + 色彩转换）直接写入像素缓冲，
/// 主线程再零拷贝贴到 CAMetalLayer；整条链路不再使用 OpenGL ES。
private final class MPVRenderSlot {
    static let slotCount = 3
    let pixelBuffer: CVPixelBuffer
    var inUse = false

    init(pixelBuffer: CVPixelBuffer) {
        self.pixelBuffer = pixelBuffer
    }
}

/// 基于 libmpv 的播放控制器：
/// - 解码：VideoToolbox（`videotoolbox-copy`）或纯软解；
/// - 渲染：libmpv 软件渲染 API（`MPV_RENDER_API_TYPE_SW`）在专用串行 `renderQueue` 上把画面缩放并写入
///   3 个轮转的 CVPixelBuffer（IOSurface），主线程用 Metal 贴到 CAMetalLayer（`MPVMetalVideoView`）。
///   不使用 OpenGL ES：真机新系统上 OpenGL ES 渲染上下文 / IOSurface 互操作不稳定，进程会被系统直接终止；
///   软件渲染没有 GL 线程 / 上下文 / 半浮点 FBO 问题，10-bit / HDR 源也不会进入 dumb mode。
/// - 线程约定（render.h）：所有 `mpv_render_*` 只在 `renderQueue` 上调用；更新回调只做合并调度；
///   销毁时先在 `renderQueue` 上释放 render context，最后再 `mpv_terminate_destroy`。
/// - 前后台：切后台后不再渲染（不执行任何绘制命令），回前台恢复。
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
    private let eventQueue = DispatchQueue(label: "com.vboxtv.mpv.events", qos: .userInteractive)
    private let renderQueue = DispatchQueue(label: "com.vboxtv.mpv.render", qos: .userInteractive)
    private let renderQueueKey = DispatchSpecificKey<UInt8>()
    private let stateLock = NSLock()
    private var renderScheduled = false
    private var shuttingDown = false
    private var renderingPaused = false
    private var renderFailureLogged = false

    // 仅 renderQueue 访问
    private var slots: [MPVRenderSlot] = []
    private var retiredSlotGroups: [[MPVRenderSlot]] = []
    private var slotWidth = 0
    private var slotHeight = 0
    private var desiredWidth = 1280
    private var desiredHeight = 720
    private var videoDisplayWidth = 0
    private var videoDisplayHeight = 0

    private var pendingLoad: (url: String, headers: [String: String], startAt: Double?, paused: Bool)?
    private var lastPaused = false
    private var lastBuffering = false
    private var cachedDuration: Double = 0
    private var firstFrameLogged = false
    private var stableReported = false
    private var lastPosLogBucket = -1
    private var aspectRefreshed = false

    private var displayView: MPVMetalVideoView? { view as? MPVMetalVideoView }

    override func loadView() {
        view = MPVMetalVideoView(frame: UIScreen.main.bounds)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        renderQueue.setSpecific(key: renderQueueKey, value: 1)
        observeAppLifecycle()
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
                if let rc = renderContext {
                    mpv_render_context_set_update_callback(rc, nil, nil)
                    mpv_render_context_free(rc)
                }
                renderContext = nil
                slots.removeAll()
                retiredSlotGroups.removeAll()
            }
            mpv_terminate_destroy(handle)
        }
    }

    // MARK: 初始化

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
        Diag.log("mpv: init decode=\(hardwareDecode ? "hardware" : "software") hwdec=\(hwdec) safety=\(MPVSafety.currentLevel) renderer=sw")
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
        _ = mpv_set_option_string(handle, "cache-secs", "6")
        _ = mpv_set_option_string(handle, "demuxer-readahead-secs", "3")
        _ = mpv_set_option_string(handle, "demuxer-max-bytes", "33554432")
        _ = mpv_set_option_string(handle, "demuxer-max-back-bytes", "8388608")
        _ = mpv_set_option_string(handle, "vd-queue-enable", "yes")
        _ = mpv_set_option_string(handle, "vd-queue-max-bytes", "67108864")
        _ = mpv_set_option_string(handle, "vd-queue-max-samples", "4")
        _ = mpv_set_option_string(handle, "hwdec-extra-frames", "2")
        _ = mpv_set_option_string(handle, "network-timeout", "15")
        // 音频：手机扬声器 / 耳机统一立体声输出，避开 iOS AudioUnit 在 DDP5.1 / Atmos 等多声道布局上的兼容问题
        _ = mpv_set_option_string(handle, "ao", "audiounit")
        _ = mpv_set_option_string(handle, "audio-channels", "stereo")
        // HDR / 10-bit 4K：固定 SDR 输出（Metal 层为 bgra8Unorm）并关闭逐帧峰值直方图，降低 CPU / GPU 压力
        _ = mpv_set_option_string(handle, "tone-mapping", "bt.2390")
        _ = mpv_set_option_string(handle, "hdr-compute-peak", "no")
        _ = mpv_set_option_string(handle, "target-trc", "srgb")

        let initStatus = mpv_initialize(handle)
        if initStatus < 0 {
            Diag.log("mpv: initialize failed: \(String(cString: mpv_error_string(initStatus)))")
            return
        }

        // 软件渲染上下文：不需要 GL 上下文 / 纹理缓存 / FBO，任何线程创建都可以；这里仍放在 renderQueue 上保持线程归属一致
        var rcStatus: Int32 = -1
        renderQueue.sync {
            let api = UnsafeMutableRawPointer(mutating: (MPV_RENDER_API_TYPE_SW as NSString).utf8String)
            var params = [
                mpv_render_param(type: MPV_RENDER_PARAM_API_TYPE, data: api),
                mpv_render_param()
            ]
            rcStatus = mpv_render_context_create(&renderContext, handle, &params)
            if rcStatus >= 0, let rc = renderContext {
                mpv_render_context_set_update_callback(
                    rc,
                    mpvRenderUpdate,
                    UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
                )
            } else {
                renderContext = nil
            }
        }
        if rcStatus < 0 {
            Diag.log("mpv: render_context_create(sw) failed: \(String(cString: mpv_error_string(rcStatus)))")
        } else {
            Diag.log("mpv: render context ok renderer=sw target=\(desiredWidth)x\(desiredHeight) mem=\(Int(Diag.memoryFootprintMB()))MB")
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

    // MARK: 离屏目标槽位（仅 renderQueue 调用）

    private func allocateSlotsOnQueue(width: Int, height: Int) -> Bool {
        guard width >= 64, height >= 64 else { return false }
        let attrs: [CFString: Any] = [
            kCVPixelBufferMetalCompatibilityKey: true,
            kCVPixelBufferIOSurfacePropertiesKey: [String: Any]()
        ]
        var created: [MPVRenderSlot] = []
        for _ in 0..<MPVRenderSlot.slotCount {
            var pixelBufferOut: CVPixelBuffer?
            let status = CVPixelBufferCreate(
                kCFAllocatorDefault, width, height, kCVPixelFormatType_32BGRA, attrs as CFDictionary, &pixelBufferOut
            )
            guard status == kCVReturnSuccess, let pixelBuffer = pixelBufferOut else {
                Diag.log("mpv: sw target alloc failed: CVPixelBufferCreate status=\(status)")
                return false
            }
            created.append(MPVRenderSlot(pixelBuffer: pixelBuffer))
        }
        // 旧槽位可能仍有 Metal 正在采样：移入待回收组，等其完成回调后再释放
        retireCurrentSlotsOnQueue()
        slots = created
        slotWidth = width
        slotHeight = height
        Diag.log("mpv: sw target allocated \(width)x\(height) slots=\(created.count) mem=\(Int(Diag.memoryFootprintMB()))MB")
        return true
    }

    private func retireCurrentSlotsOnQueue() {
        let old = slots
        slots.removeAll()
        guard !old.isEmpty else { return }
        if old.allSatisfy({ !$0.inUse }) {
            return
        }
        retiredSlotGroups.append(old)
    }

    private func cleanupRetiredSlotsOnQueue() {
        guard !retiredSlotGroups.isEmpty else { return }
        retiredSlotGroups = retiredSlotGroups.filter { !$0.allSatisfy({ !$0.inUse }) }
    }

    /// 离屏目标尺寸：mpv 会把画面缩放铺满整个目标，因此目标按「视频显示宽高比（dwidth×dheight）在 drawable 内等比缩放」分配，
    /// 余下的黑边由 Metal 只绘制目标对应大小的四边形实现。
    private func fittedTargetSize() -> (width: Int, height: Int) {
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
        let target = fittedTargetSize()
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
            Diag.log("mpv: target desired \(width)x\(height)")
            self.reallocateSlotsIfNeededOnQueue()
            if !self.isBlocked(), self.renderContext != nil {
                self.scheduleRender()
            }
        }
    }

    // MARK: 前后台（后台不渲染）

    private func observeAppLifecycle() {
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(appWillResignActive), name: UIApplication.willResignActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(appDidEnterBackground), name: UIApplication.didEnterBackgroundNotification, object: nil)
        center.addObserver(self, selector: #selector(appDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    @objc private func appWillResignActive() {
        stateLock.lock()
        renderingPaused = true
        stateLock.unlock()
    }

    @objc private func appDidEnterBackground() {
        stateLock.lock()
        renderingPaused = true
        stateLock.unlock()
    }

    @objc private func appDidBecomeActive() {
        stateLock.lock()
        renderingPaused = false
        stateLock.unlock()
        scheduleRender()
    }

    private func isBlocked() -> Bool {
        stateLock.lock()
        defer { stateLock.unlock() }
        return shuttingDown || renderingPaused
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
        renderFailureLogged = false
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

    /// 释放顺序遵循 libmpv 约定：停绘制 → 清更新回调 → 在渲染队列释放 render context → 最后在事件队列 `mpv_terminate_destroy`。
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
        let rc = renderContext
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
            if let rc {
                mpv_render_context_set_update_callback(rc, nil, nil)
                mpv_render_context_free(rc)
            }
            self.slots.removeAll()
            self.retiredSlotGroups.removeAll()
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
                        let infoPrefixes = ["cplayer", "vd", "vo", "gl", "libmpv_render", "hwdec", "lavf", "demux", "stream", "ao", "file", "sws", "zimg"]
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
                    self.scheduleRender()
                }
            }
        default:
            break
        }
    }

    /// 在事件线程读取视频显示尺寸（dwidth/dheight，含宽高比修正；取不到时退回 width/height），
    /// 交给渲染队列按「视频宽高比在 drawable 内等比缩放」重新分配离屏目标。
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
            let target = self.fittedTargetSize()
            Diag.log("mpv: video display \(vw)x\(vh) -> target \(target.width)x\(target.height)")
            if !self.isBlocked(), self.renderContext != nil {
                self.reallocateSlotsIfNeededOnQueue()
                self.scheduleRender()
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

    // MARK: 渲染（专用串行 renderQueue，调用 libmpv 软件渲染 API）

    /// mpv 更新回调（mpv 内部线程）：合并调度到渲染队列，不在回调里直接调用任何 mpv_render_* 接口。
    fileprivate func scheduleRender() {
        stateLock.lock()
        if shuttingDown || renderingPaused {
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
        guard let rc = renderContext, mpv != nil else { return }
        reallocateSlotsIfNeededOnQueue()
        guard !slots.isEmpty else { return }
        _ = mpv_render_context_update(rc)
        // 3 个槽位都被 Metal 占用：跳过本帧（不阻塞 mpv 的节拍），槽位释放后会重新调度补上最新帧
        guard let slot = slots.first(where: { !$0.inUse }) else { return }
        let width = slotWidth
        let height = slotHeight
        guard width > 0, height > 0 else { return }
        CVPixelBufferLockBaseAddress(slot.pixelBuffer, [])
        guard let base = CVPixelBufferGetBaseAddress(slot.pixelBuffer) else {
            CVPixelBufferUnlockBaseAddress(slot.pixelBuffer, [])
            return
        }
        var size: [Int32] = [Int32(width), Int32(height)]
        var lineSize = CVPixelBufferGetBytesPerRow(slot.pixelBuffer)
        let format = UnsafeMutableRawPointer(mutating: ("bgr0" as NSString).utf8String)
        var renderStatus: Int32 = 0
        size.withUnsafeMutableBytes { sizePointer in
            withUnsafeMutablePointer(to: &lineSize) { stridePointer in
                var params = [
                    mpv_render_param(type: MPV_RENDER_PARAM_SW_SIZE, data: sizePointer.baseAddress),
                    mpv_render_param(type: MPV_RENDER_PARAM_SW_FORMAT, data: format),
                    mpv_render_param(type: MPV_RENDER_PARAM_SW_STRIDE, data: stridePointer),
                    mpv_render_param(type: MPV_RENDER_PARAM_SW_POINTER, data: base),
                    mpv_render_param()
                ]
                renderStatus = mpv_render_context_render(rc, &params)
            }
        }
        CVPixelBufferUnlockBaseAddress(slot.pixelBuffer, [])
        guard renderStatus >= 0 else {
            if !renderFailureLogged {
                renderFailureLogged = true
                Diag.log("mpv: sw render failed: \(String(cString: mpv_error_string(renderStatus)))")
            }
            return
        }
        mpv_render_context_report_swap(rc)
        slot.inUse = true
        let pixelBuffer = slot.pixelBuffer
        let slotRef = slot
        let scaleX = Float(slotWidth) / Float(max(desiredWidth, 1))
        let scaleY = Float(slotHeight) / Float(max(desiredHeight, 1))
        if !firstFrameLogged {
            firstFrameLogged = true
            Diag.stage("mpv-first-frame")
            Diag.log("mpv: first frame target=\(slotWidth)x\(slotHeight) drawable=\(desiredWidth)x\(desiredHeight) renderer=sw-metal slots=\(slots.count) mem=\(Int(Diag.memoryFootprintMB()))MB")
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

    /// Metal 完成一帧后释放槽位，并重新调度渲染（若期间有被跳过的帧 / 尺寸变化）。
    private func releaseSlotAsync(_ slot: MPVRenderSlot) {
        renderQueue.async { [weak self] in
            guard let self else { return }
            slot.inUse = false
            self.cleanupRetiredSlotsOnQueue()
            self.reallocateSlotsIfNeededOnQueue()
            if !self.isBlocked(), self.renderContext != nil {
                self.scheduleRender()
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
}

/// mpv render 更新回调（mpv 内部线程）：只做合并调度，不在回调里调用任何 mpv_render_* 接口。
private func mpvRenderUpdate(_ ctx: UnsafeMutableRawPointer?) {
    guard let ctx else { return }
    let controller = Unmanaged<MPVPlayerController>.fromOpaque(ctx).takeUnretainedValue()
    controller.scheduleRender()
}

// MARK: - SwiftUI 承载

/// 把已创建的 `MPVPlayerController`（libmpv 软件渲染 + Metal 显示）嵌入 SwiftUI 视图层级。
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
