import SwiftUI
import AVKit
import Combine
import UIKit

struct PlayRequest: Identifiable {
    let id = UUID()
    let url: String
    let title: String
    let episodeName: String
    let configID: UUID
    let siteKey: String
    let siteName: String
    let vodID: String
    let vodName: String
    let pic: String
    let sourceIndex: Int
    let episodeIndex: Int
    var resumeFrom: Double? = nil
    var saveHistory: Bool = true
    var headers: [String: String] = [:]
}

struct WebRequest: Identifiable {
    let id = UUID()
    let url: String
    let title: String
}

/// 播放页里的选集队列：当前线路的全部剧集 + 解析闭包（由详情页注入，用同一引擎/线路解析指定集）。
struct PlayerQueue {
    let episodes: [Episode]
    let startIndex: Int
    let resolve: (Episode) async -> PlayResolution?
}

/// 播放页当前使用的内核。
enum PlayerBackend: String {
    case avplayer
    case mpv
}

/// 播放页 HUD：手势调节 / 快进提示。
enum PlayerHUD: Equatable {
    case text(icon: String, text: String)
    case volume(Double)
    case brightness(Double)
}

/// 播放页：AVPlayerLayer 自绘视频层 + 自绘控制条 + 手势。
/// - 单击显隐控制条、双击左右快进快退 10 秒；
/// - 横向拖动进度、左半屏上下滑亮度、右半屏上下滑音量、长按 2x 倍速；
/// - 顶部返回 / 标题 / 锁定；底部进度条（含缓冲）/ 播放暂停 / 下一集 / 倍速 / 选集 / 更多（画面比例、画中画、音轨、字幕）/ 横竖屏；
/// - 自动记录进度、切集与自动下一集、屏幕常亮、后台音频与画中画。
struct PlayerView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    private let queue: PlayerQueue?

    @State private var player = AVPlayer()
    @State private var request: PlayRequest
    @State private var currentIndex: Int

    @State private var started = false
    @State private var loading = true
    @State private var errorText: String?
    @State private var isPlaying = false
    @State private var isBuffering = false
    @State private var episodeBusy = false

    @State private var currentTime: Double = 0
    @State private var duration: Double = 0
    @State private var bufferedTime: Double = 0
    @State private var scrubValue: Double = 0
    @State private var isScrubbing = false
    @State private var speed: Double = 1.0

    @State private var controlsVisible = true
    @State private var hideTask: Task<Void, Never>?
    @State private var showEpisodes = false
    @State private var landscape = false

    // 多内核：AVPlayer 主引擎（画中画 / AirPlay 2）+ libmpv 硬解 + libmpv 软解，自动回退链
    @State private var backend: PlayerBackend = .avplayer
    @State private var mpvController: MPVPlayerController?
    @State private var activeMPVKind: PlayerEngineKind = .mpv
    @State private var forcedEngine: PlayerEngineKind? = nil
    @State private var avFallbackTried = false
    @State private var mpvSoftTried = false
    @State private var currentPlayURL: URL?
    @State private var currentHeaders: [String: String] = [:]
    @State private var fallbackTask: Task<Void, Never>?
    @AppStorage("player.autoFallbackMPV") private var autoFallbackMPV = true
    @AppStorage("player.engine") private var enginePreference = "auto"
    @AppStorage("player.preferMPV") private var preferMPVLegacy = false
    /// libmpv 兼容降级等级（0 标准硬解 copy / 1 仅软解 / 2 停用 libmpv），由启动时的异常会话检测自动升级
    @AppStorage("mpv.safety.level") private var mpvSafetyLevel = 0
    @State private var resumeAfterBackground = false
    @Environment(\.scenePhase) private var scenePhase

    // 交互增强
    @State private var controlsLocked = false
    @State private var fillVideo = false
    @State private var boostActive = false
    @State private var hud: PlayerHUD?
    @State private var hudTask: Task<Void, Never>?
    @State private var gestureMode: PlayerGestureMode = .none
    @State private var gestureStartValue: Double = 0
    @State private var gesturePreview: Double = 0
    @State private var originalBrightness: CGFloat = 0.5
    /// 竖屏时的顶部（灵动岛/刘海）与底部（Home 指示条）安全区，伪横屏时映射成左右内边距
    @State private var notchTop: CGFloat = 0
    @State private var notchBottom: CGFloat = 0
    @StateObject private var volumeBox = PlayerVolumeBox()
    @StateObject private var layerBox = PlayerLayerBox()

    // 画中画 / 音轨字幕
    @State private var pipController: AVPictureInPictureController?
    @State private var pipActive = false
    @State private var audioGroup: AVMediaSelectionGroup?
    @State private var subtitleGroup: AVMediaSelectionGroup?
    @State private var selectedAudio: AVMediaSelectionOption?
    @State private var selectedSubtitle: AVMediaSelectionOption?

    @State private var timeObserver: Any?
    @State private var statusObservation: NSKeyValueObservation?
    @State private var timeControlObservation: NSKeyValueObservation?
    @State private var playToken = UUID()

    private let speedOptions: [Double] = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0]

    init(request: PlayRequest, queue: PlayerQueue? = nil, initialLandscape: Bool = false, initialBackend: PlayerEngineKind? = nil) {
        self.queue = queue
        _request = State(initialValue: request)
        _currentIndex = State(initialValue: request.episodeIndex)
        _landscape = State(initialValue: initialLandscape)
        _forcedEngine = State(initialValue: initialBackend)
        if let initialBackend = initialBackend, initialBackend.usesMPV {
            _backend = State(initialValue: .mpv)
            _activeMPVKind = State(initialValue: initialBackend)
        }
    }

    /// 当前是否允许使用 libmpv：安装包带 libmpv 且未被兼容模式停用
    private var mpvAllowed: Bool { MPVProbe.available && MPVSafety.allowsMPV(level: mpvSafetyLevel) }

    /// 安装包带 libmpv，但上次会话异常退出后被兼容模式自动停用
    private var mpvDisabledBySafety: Bool { MPVProbe.available && !MPVSafety.allowsMPV(level: mpvSafetyLevel) }

    /// 设置页保存的内核偏好（兼容旧版 `player.preferMPV` 开关）
    private var preferredEngine: PlayerEngineKind? {
        if let pref = EnginePreference(rawValue: enginePreference) {
            if pref == .auto, preferMPVLegacy { return .mpv }
            return pref.engine
        }
        return preferMPVLegacy ? .mpv : nil
    }

    /// 播放页菜单里显示的当前内核偏好（手动切换优先于设置页偏好）
    private var currentPreference: EnginePreference {
        if let forced = forcedEngine { return EnginePreference(engine: forced) }
        return EnginePreference(engine: preferredEngine)
    }

    private var canNextEpisode: Bool {
        guard let queue = queue else { return false }
        return currentIndex + 1 < queue.episodes.count
    }

    private var episodeTitle: String {
        if !request.episodeName.isEmpty { return request.episodeName }
        return request.title
    }

    // MARK: - Body

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black

                if backend == .mpv, let mpvController = mpvController {
                    MPVGLHostView(controller: mpvController)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .ignoresSafeArea()
                } else {
                    PlayerLayerView(player: player, fill: fillVideo) { layer in
                        DispatchQueue.main.async {
                            handleLayerReady(layer)
                        }
                    }
                    .ignoresSafeArea()
                }

            if errorText == nil {
                PlayerGestureOverlay(
                    isEnabled: !controlsLocked,
                    onTap: { toggleControls() },
                    onDoubleTap: { rightSide in handleDoubleTap(rightSide: rightSide) },
                    onPanBegan: { location, size in handlePanBegan(location, size) },
                    onPanChanged: { translation, location, size in handlePanChanged(translation, location, size) },
                    onPanEnded: { translation, location, size in handlePanEnded(translation, location, size) },
                    onLongPress: { began in handleLongPress(began) }
                )
                .ignoresSafeArea()
            }

            if loading, errorText == nil {
                ProgressView()
                    .scaleEffect(1.4)
                    .tint(.white)
            }

            if let errorText = errorText {
                errorOverlay(errorText)
            } else if controlsLocked {
                unlockOverlay
            } else {
                controlsLayer
            }

            if let hud = hud {
                PlayerHUDView(hud: hud)
                    .allowsHitTesting(false)
                    .transition(.opacity)
            }

            if showEpisodes, errorText == nil {
                episodePanel
                    .zIndex(10)
            }

                HiddenVolumeView(box: volumeBox)
                    .frame(width: 80, height: 24)
                    .opacity(0.01)
                    .allowsHitTesting(false)
            }
            // 伪横屏：内容按屏幕宽高互换后旋转 90°，铺满竖屏窗口；App 窗口本身始终是竖屏，
            // 退出全屏 / 返回时不会再有旋转转场导致的页面缩放或横屏残留。
            .frame(
                width: landscape ? proxy.size.height : proxy.size.width,
                height: landscape ? proxy.size.width : proxy.size.height
            )
            .rotationEffect(.degrees(landscape ? 90 : 0))
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .ignoresSafeArea()
        .background(Color.black.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.16), value: hud)
        .animation(.easeOut(duration: 0.2), value: showEpisodes)
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .preferredColorScheme(.dark)
        .onAppear {
            measureSafeInsets()
            beginIfNeeded()
        }
        .onDisappear { cleanup() }
        .onChange(of: landscape) { _ in
            // 进入 / 退出全屏后重新测量安全区（灵动岛 / 底部指示条映射到左右内边距）
            DispatchQueue.main.async { measureSafeInsets() }
        }
        .onChange(of: scenePhase) { phase in
            switch phase {
            case .active:
                measureSafeInsets()
                if resumeAfterBackground, backend == .mpv, mpvController != nil {
                    mpvController?.setPause(false)
                }
                resumeAfterBackground = false
            case .background:
                // libmpv 走 OpenGL 渲染，系统禁止后台执行 GL 命令：切后台先暂停并清除会话标记，回前台再继续
                if backend == .mpv {
                    resumeAfterBackground = isPlaying
                    if isPlaying {
                        mpvController?.setPause(true)
                        isPlaying = false
                    }
                    MPVSessionGuard.finish()
                }
            default:
                break
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)) { note in
            guard let item = note.object as? AVPlayerItem, item === player.currentItem else { return }
            handleEnded()
        }
        .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemFailedToPlayToEndTime)) { note in
            guard let item = note.object as? AVPlayerItem, item === player.currentItem else { return }
            let error = note.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? NSError
            loading = false
            Diag.log("item failed to play to end: \(error?.localizedDescription ?? "unknown")")
            if tryFallbackToMPV(reason: "failed-to-end") { return }
            errorText = error?.localizedDescription ?? "播放中断"
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { note in
            guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  AVAudioSession.InterruptionType(rawValue: raw) == .began else { return }
            player.pause()
        }
    }

    // MARK: - 控制层

    @ViewBuilder
    private var controlsLayer: some View {
        ZStack {
            if controlsVisible {
                VStack(spacing: 0) {
                    topBar
                    Spacer(minLength: 0)
                    centerButton
                    Spacer(minLength: 0)
                    bottomBar
                }
                .transition(.opacity)
            }
            if (isBuffering || loading), errorText == nil {
                ProgressView().tint(.white).scaleEffect(1.1)
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            PlayerCircleButton(icon: "chevron.left") { closePlayer() }
            VStack(alignment: .leading, spacing: 2) {
                Text(request.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                if !request.episodeName.isEmpty {
                    Text(backend == .mpv ? "\(request.episodeName) · \(activeMPVKind.label)" : request.episodeName)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.72))
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            if backend == .avplayer {
                ZStack {
                    Circle().fill(.ultraThinMaterial)
                    AirPlayRoutePicker()
                        .frame(width: 34, height: 34)
                }
                .frame(width: 38, height: 38)
                .overlay(
                    Circle().strokeBorder(
                        LinearGradient(colors: [Color.white.opacity(0.60), Color.white.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 0.9
                    )
                )
                .shadow(color: Color.black.opacity(0.28), radius: 8, y: 3)
            }
            PlayerCircleButton(icon: "lock.open", size: 38) { lockControls() }
        }
        // 伪横屏是顺时针旋转 90°：原屏幕顶部（灵动岛 / 刘海）落到右侧，底部（Home 指示条）落到左侧
        .padding(.leading, 14 + (landscape ? notchBottom : 0))
        .padding(.trailing, 14 + (landscape ? notchTop : 0))
        .padding(.top, 8 + (landscape ? 0 : notchTop))
        .padding(.bottom, 34)
        .background(
            LinearGradient(colors: [Color.black.opacity(0.72), Color.black.opacity(0.0)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea(edges: .top)
        )
    }

    private var centerButton: some View {
        Button {
            togglePlay()
        } label: {
            ZStack {
                Circle()
                    .fill(Color.black.opacity(0.42))
                    .frame(width: 70, height: 70)
                if isBuffering && isPlaying {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 27, weight: .semibold))
                        .foregroundColor(.white)
                        .offset(x: isPlaying ? 0 : 2)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var bottomBar: some View {
        // 横屏时物理宽度只有竖屏高度（约 390pt），去掉左右安全区后可用宽度更窄：
        // 改用紧凑尺寸（图标 34pt / 间距 6pt / 选集只留图标），避免按钮被挤压或溢出。
        let compact = landscape
        let btnSize: CGFloat = compact ? 34 : 40
        let gap: CGFloat = compact ? 6 : 10
        return VStack(spacing: compact ? 4 : 6) {
            HStack(spacing: 8) {
                Text(playerTimeText(isScrubbing ? scrubValue : currentTime))
                    .font(.system(size: 12, weight: .medium).monospacedDigit())
                    .foregroundColor(.white)
                    .frame(width: compact ? 42 : 48, alignment: .leading)
                PlayerProgressBar(
                    value: isScrubbing ? scrubValue : currentTime,
                    duration: duration,
                    buffered: bufferedTime,
                    onScrubStart: {
                        isScrubbing = true
                        hideTask?.cancel()
                    },
                    onScrub: { value in
                        scrubValue = value
                    },
                    onScrubEnd: {
                        isScrubbing = false
                        seek(to: scrubValue)
                        scheduleHideControls()
                    }
                )
                Text(playerTimeText(duration))
                    .font(.system(size: 12, weight: .medium).monospacedDigit())
                    .foregroundColor(.white.opacity(0.75))
                    .frame(width: compact ? 42 : 48, alignment: .trailing)
            }

            HStack(spacing: gap) {
                barButton(icon: isPlaying ? "pause.fill" : "play.fill", size: btnSize) {
                    togglePlay()
                }

                if queue != nil {
                    barButton(icon: "forward.end.fill", size: btnSize, enabled: canNextEpisode) {
                        nextEpisode()
                    }
                }

                Spacer(minLength: 0)

                speedMenu(compact: compact)

                if queue != nil {
                    episodeButton(compact: compact)
                }

                moreMenu(compact: compact)

                PlayerCircleButton(
                    icon: landscape ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right",
                    size: compact ? 34 : 38
                ) {
                    toggleOrientation()
                }
            }
        }
        .padding(.leading, 14 + (landscape ? notchBottom : 0))
        .padding(.trailing, 14 + (landscape ? notchTop : 0))
        .padding(.bottom, 10 + (landscape ? 0 : notchBottom))
        .padding(.top, compact ? 28 : 40)
        .background(
            LinearGradient(colors: [Color.black.opacity(0.0), Color.black.opacity(0.76)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private func barButton(icon: String, size: CGFloat = 40, enabled: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size > 38 ? 17 : 15, weight: .semibold))
                .foregroundColor(enabled ? .white : .white.opacity(0.3))
                .frame(width: size, height: size)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressScaleButtonStyle(scale: 0.9))
        .disabled(!enabled)
    }

    private func episodeButton(compact: Bool) -> some View {
        Button {
            openEpisodePanel()
        } label: {
            if compact {
                PlayerCircleIcon(icon: "list.bullet", size: 34)
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "list.bullet").font(.system(size: 13, weight: .semibold))
                    Text("选集").font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(height: 38)
                .padding(.horizontal, 9)
                .background(Capsule().fill(Color.white.opacity(0.14)))
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.14), lineWidth: 0.8))
            }
        }
        .buttonStyle(PressScaleButtonStyle(scale: 0.92))
    }

    private func speedMenu(compact: Bool = false) -> some View {
        Menu {
            ForEach(speedOptions, id: \.self) { value in
                Button {
                    setSpeed(value)
                } label: {
                    if abs(value - speed) < 0.01 {
                        Label(speedLabel(value), systemImage: "checkmark")
                    } else {
                        Text(speedLabel(value))
                    }
                }
            }
        } label: {
            Text(speedLabel(speed))
                .font(.system(size: compact ? 13 : 14, weight: .semibold).monospacedDigit())
                .foregroundColor(.white)
                .frame(height: compact ? 34 : 38)
                .padding(.horizontal, compact ? 7 : 9)
                .background(Capsule().fill(Color.white.opacity(0.14)))
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.14), lineWidth: 0.8))
        }
    }

    private func moreMenu(compact: Bool = false) -> some View {
        Menu {
            Button {
                fillVideo.toggle()
                showHUD(.text(icon: "aspectratio", text: fillVideo ? "画面：填充屏幕" : "画面：适应屏幕"))
            } label: {
                Label(fillVideo ? "画面：适应屏幕" : "画面：填充屏幕", systemImage: "aspectratio")
            }

            if backend == .avplayer, AVPictureInPictureController.isPictureInPictureSupported() {
                Button {
                    togglePiP()
                } label: {
                    Label(pipActive ? "退出画中画" : "画中画", systemImage: "pip")
                }
            }

            if let group = audioGroup, group.options.count > 1 {
                Menu("音轨") {
                    ForEach(Array(group.options.enumerated()), id: \.offset) { entry in
                        Button {
                            selectAudio(entry.element)
                        } label: {
                            if let selected = selectedAudio, selected === entry.element {
                                Label(entry.element.displayName, systemImage: "checkmark")
                            } else {
                                Text(entry.element.displayName)
                            }
                        }
                    }
                }
            }

            if let group = subtitleGroup, !group.options.isEmpty {
                Menu("字幕") {
                    Button {
                        selectSubtitle(nil)
                    } label: {
                        if selectedSubtitle == nil {
                            Label("关闭", systemImage: "checkmark")
                        } else {
                            Text("关闭")
                        }
                    }
                    ForEach(Array(group.options.enumerated()), id: \.offset) { entry in
                        Button {
                            selectSubtitle(entry.element)
                        } label: {
                            if let selected = selectedSubtitle, selected === entry.element {
                                Label(entry.element.displayName, systemImage: "checkmark")
                            } else {
                                Text(entry.element.displayName)
                            }
                        }
                    }
                }
            }

            Divider()

            Menu {
                ForEach(EnginePreference.allCases) { pref in
                    Button {
                        switchEngine(to: pref.engine)
                    } label: {
                        if pref == currentPreference {
                            Label(pref.label, systemImage: "checkmark")
                        } else {
                            Text(pref.label)
                        }
                    }
                }
            } label: {
                Label("播放内核：\(currentPreference.label)", systemImage: "cpu")
            }

            if backend == .avplayer {
                Button {
                    switchEngine(to: .mpv)
                } label: {
                    Label("改用 libmpv 硬解重播", systemImage: "bolt.fill")
                }
                Button {
                    switchEngine(to: .mpvSoft)
                } label: {
                    Label("改用 libmpv 软解重播", systemImage: "ladybug")
                }
            }
        } label: {
            PlayerCircleIcon(icon: "ellipsis", size: compact ? 34 : 38)
        }
    }

    private var unlockOverlay: some View {
        HStack {
            Button {
                controlsLocked = false
                showControls()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "lock.fill").font(.system(size: 12, weight: .semibold))
                    Text("点击解锁").font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(Capsule().fill(Color.black.opacity(0.55)))
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.22), lineWidth: 0.8))
            }
            .buttonStyle(.plain)
            Spacer(minLength: 0)
        }
        .padding(.leading, 14)
        .frame(maxHeight: .infinity, alignment: .center)
    }

    private func errorOverlay(_ text: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 34))
                .foregroundColor(.orange)
            Text("无法播放")
                .font(.headline)
                .foregroundColor(.white)
            Text(text)
                .font(.footnote)
                .foregroundColor(.white.opacity(0.72))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 10)
            HStack(spacing: 12) {
                Button("重试") {
                    errorText = nil
                    loadAndPlay(request, resumeFrom: nil)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.accent)
                Button("关闭") { closePlayer() }
                    .buttonStyle(.bordered)
                    .tint(.white)
                if backend == .avplayer, mpvAllowed {
                    Button("用 libmpv 播放") {
                        switchEngine(to: .mpv)
                    }
                    .buttonStyle(.bordered)
                    .tint(.white)
                }
            }
            .padding(.top, 2)
        }
        .padding(22)
        .frame(maxWidth: 320)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.black.opacity(0.78)))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.white.opacity(0.12), lineWidth: 0.8))
        .padding(.horizontal, 24)
    }

    // MARK: - 选集面板（播放页内嵌，横竖屏都随画面旋转，不再用 portrait sheet）

    private var episodePanel: some View {
        ZStack(alignment: landscape ? .trailing : .bottom) {
            Color.black.opacity(0.42)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { closeEpisodePanel() }

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("选集")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)
                        Text("共 \(queue?.episodes.count ?? 0) 集 · 当前第 \(currentIndex + 1) 集")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.62))
                    }
                    Spacer(minLength: 0)
                    Button {
                        closeEpisodePanel()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.white.opacity(0.12)))
                    }
                    .buttonStyle(PressScaleButtonStyle(scale: 0.9))
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)

                ScrollView(showsIndicators: false) {
                    if let queue = queue {
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                            ForEach(Array(queue.episodes.enumerated()), id: \.offset) { entry in
                                Button {
                                    closeEpisodePanel()
                                    Task { await switchEpisode(to: entry.offset) }
                                } label: {
                                    EpisodeTile(title: entry.element.name, highlighted: entry.offset == currentIndex)
                                }
                                .buttonStyle(PressScaleButtonStyle(scale: 0.95))
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.top, 4)
                        .padding(.bottom, 16)
                    }
                }
            }
            .frame(width: landscape ? 420 : nil, height: landscape ? nil : 440)
            .frame(maxWidth: landscape ? 420 : .infinity, maxHeight: landscape ? .infinity : 440, alignment: .top)
            .background {
                let shape = RoundedRectangle(cornerRadius: 26, style: .continuous)
                shape
                    .fill(.ultraThinMaterial)
                    .overlay(shape.fill(Color(hex: 0x0B0E15).opacity(0.72)))
                    .overlay(shape.strokeBorder(Color.white.opacity(0.14), lineWidth: 0.9))
                    .shadow(color: Color.black.opacity(0.45), radius: 24, y: 8)
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .padding(landscape ? 14 : 12)
            .transition(.move(edge: landscape ? .trailing : .bottom))
        }
        .ignoresSafeArea()
    }

    private func openEpisodePanel() {
        hideTask?.cancel()
        withAnimation(.easeOut(duration: 0.2)) {
            showEpisodes = true
        }
    }

    private func closeEpisodePanel() {
        withAnimation(.easeOut(duration: 0.18)) {
            showEpisodes = false
        }
        scheduleHideControls()
    }

    // MARK: - 生命周期

    private func beginIfNeeded() {
        guard !started else { return }
        started = true
        originalBrightness = UIScreen.main.brightness
        UIApplication.shared.isIdleTimerDisabled = true
        configureAudioSession()
        installPlayerObservers()
        loadAndPlay(request, resumeFrom: request.resumeFrom)
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .moviePlayback, options: [])
        try? session.setActive(true)
    }

    private func installPlayerObservers() {
        if let token = timeObserver {
            player.removeTimeObserver(token)
        }
        timeObserver = player.addPeriodicTimeObserver(forInterval: CMTime(seconds: 0.4, preferredTimescale: 600), queue: .main) { time in
            guard self.backend == .avplayer else { return }
            let seconds = time.seconds
            if !self.isScrubbing, seconds.isFinite {
                self.currentTime = seconds
                self.scrubValue = seconds
            }
            if !self.isScrubbing, let itemDuration = self.player.currentItem?.duration.seconds, itemDuration.isFinite, itemDuration > 0 {
                self.duration = itemDuration
            }
            if let range = self.player.currentItem?.loadedTimeRanges.first?.timeRangeValue {
                let end = range.start.seconds + range.duration.seconds
                if end.isFinite, end >= 0 {
                    self.bufferedTime = end
                }
            }
            self.pipActive = self.pipController?.isPictureInPictureActive ?? false
        }
        timeControlObservation = player.observe(\.timeControlStatus, options: [.new]) { observed, _ in
            let status = observed.timeControlStatus
            DispatchQueue.main.async {
                guard self.backend == .avplayer else { return }
                self.isPlaying = status == .playing
                self.isBuffering = status == .waitingToPlayAtSpecifiedRate
                if self.isPlaying {
                    self.scheduleHideControls()
                }
            }
        }
    }

    private func loadAndPlay(_ req: PlayRequest, resumeFrom: Double?) {
        // TVBox 直播/点播地址常带 `$线路名` 标注（如 `.../live.m3u8$LR•IPV4•2『线路1』`），
        // 这并不是地址的一部分，直接请求会 404；播放入口统一剥掉。
        let cleanedURL = PlayURL.cleanPlaybackURL(req.url)
        if cleanedURL != req.url {
            Diag.log("url: stripped line suffix -> \(Diag.shortURL(cleanedURL))")
        }
        guard let url = HTTP.makeURL(cleanedURL) else {
            loading = false
            errorText = "无效的播放地址"
            return
        }
        loading = true
        errorText = nil
        currentTime = 0
        duration = 0
        bufferedTime = 0
        scrubValue = 0
        isScrubbing = false
        audioGroup = nil
        subtitleGroup = nil
        selectedAudio = nil
        selectedSubtitle = nil
        boostActive = false
        fallbackTask?.cancel()
        fallbackTask = nil
        avFallbackTried = false
        mpvSoftTried = false
        currentPlayURL = url
        currentHeaders = req.headers
        playToken = UUID()
        let token = playToken
        let forced: PlayerEngineKind? = forcedEngine ?? preferredEngine
        Diag.stage("probe")
        Diag.log("play start: \(Diag.shortURL(cleanedURL)) headers=\(req.headers.keys.sorted().joined(separator: ",")) episode=\(req.episodeName) speed=\(speed) forced=\(forced?.rawValue ?? "auto")")

        // 强制 libmpv（设置偏好 / 手动切换 / 自检探针）：不经 AVFoundation 探测，直接交给 mpv（硬解或软解）
        if let forced = forced, forced.usesMPV, mpvAllowed {
            Diag.log("engine: forced \(forced.rawValue) safety=\(mpvSafetyLevel)")
            startMPV(url: url, headers: req.headers, resumeFrom: resumeFrom, kind: forced, reason: "forced-\(forced.rawValue)", isFallback: false)
            return
        }
        if let forced = forced, forced.usesMPV, mpvDisabledBySafety {
            loading = false
            Diag.stage("probe-blocked")
            Diag.log("engine: mpv disabled by safety level \(mpvSafetyLevel), forced=\(forced.rawValue)")
            teardownMPVIfNeeded()
            errorText = "libmpv 内核已在本机自动停用（此前播放时异常退出，为避免反复闪退）。\n\n可到「设置 → 播放设置 → 重置 libmpv 兼容状态」重新启用，或改用 AVPlayer 线路。\n\n（诊断信息已写入日志：设置 → 诊断日志）"
            return
        }

        // HLS：抓主清单判断最高变体的编码 / 分辨率 / HDR；AVPlayer 不支持时按引擎决策回退 libmpv
        if MediaInspector.isHLS(url) {
            Task { @MainActor in
                let hlsProbe = await MediaInspector.inspectHLS(url: url, headers: req.headers)
                guard token == playToken else { return }
                if let probe = hlsProbe {
                    Diag.log("hls probe: \(probe.summary) problem=\(probe.problem ?? "none")")
                    let decision = EnginePlanner.decide(raw: RawStreamProbe(), probe: probe, forced: forced, autoFallback: autoFallbackMPV, mpvAvailable: mpvAllowed)
                    if let blocked = decision.blockedMessage {
                        loading = false
                        Diag.stage("probe-blocked")
                        Diag.log("hls probe blocked playback: \(blocked)")
                        teardownMPVIfNeeded()
                        errorText = blocked + (mpvDisabledBySafety ? "\n\nlibmpv 内核因之前异常退出已被自动停用，可在「设置 → 播放设置」重置兼容状态。" : "") + "\n\n（探测信息已写入诊断日志：设置 → 诊断日志）"
                        return
                    }
                    if decision.engine.usesMPV {
                        Diag.log("engine: hls -> \(decision.engine.rawValue) reason=\(decision.reason)")
                        startMPV(url: url, headers: req.headers, resumeFrom: resumeFrom, kind: decision.engine, reason: decision.reason, isFallback: true)
                        return
                    }
                    startItem(req, url: url, resumeFrom: resumeFrom, is4K: probe.is4K, headers: req.headers)
                } else {
                    startItem(req, url: url, resumeFrom: resumeFrom, is4K: false, headers: req.headers)
                }
            }
            return
        }

        // 非 HLS：容器盒探测 -> （如 AVPlayer 可用且需要）hev1 中继 -> 引擎决策 -> AVFoundation 探测
        Task { @MainActor in
            let raw = await MP4RawInspector.inspect(url: url, headers: req.headers)
            guard token == playToken else { return }
            Diag.log("box probe: \(raw.summary)")
            var playURL = url
            var assetHeaders = req.headers
            let preDecision = EnginePlanner.decide(raw: raw, probe: MediaProbe(), forced: forced, autoFallback: autoFallbackMPV, mpvAvailable: mpvAllowed)
            if preDecision.blockedMessage == nil, preDecision.engine == .avplayer, raw.needsHEVCPatch {
                if let relayed = StreamRelay.shared.register(
                    url: url,
                    headers: req.headers,
                    patches: raw.patches,
                    contentType: raw.contentType,
                    totalSize: raw.totalSize
                ) {
                    playURL = relayed
                    assetHeaders = [:]
                    Diag.log("box patch: hev1 -> hvc1 via relay (\(raw.patches.count)) url=\(relayed.absoluteString)")
                } else {
                    Diag.log("box patch: relay unavailable, fallback to direct url")
                }
            }
            var probe = MediaProbe()
            if preDecision.blockedMessage == nil, preDecision.engine == .avplayer {
                let probeURL = playURL
                let probeHeaders = assetHeaders
                probe = await withTimeoutSeconds(12) { await MediaInspector.inspect(url: probeURL, headers: probeHeaders) } ?? MediaProbe()
                guard token == playToken else { return }
                Diag.log("probe: \(probe.summary) problem=\(probe.problem ?? "none")")
            }
            let decision = EnginePlanner.decide(raw: raw, probe: probe, forced: forced, autoFallback: autoFallbackMPV, mpvAvailable: mpvAllowed)
            if let blocked = decision.blockedMessage {
                loading = false
                Diag.stage("probe-blocked")
                Diag.log("probe blocked playback: \(blocked)")
                teardownMPVIfNeeded()
                errorText = blocked + (mpvDisabledBySafety ? "\n\nlibmpv 内核因之前异常退出已被自动停用，可在「设置 → 播放设置」重置兼容状态。" : "") + "\n\n（编码信息已写入诊断日志：设置 → 诊断日志）"
                return
            }
            if decision.engine.usesMPV {
                Diag.log("engine: box/probe -> \(decision.engine.rawValue) reason=\(decision.reason)")
                startMPV(url: url, headers: req.headers, resumeFrom: resumeFrom, kind: decision.engine, reason: decision.reason, isFallback: true)
                return
            }
            Diag.log("engine: avplayer reason=\(decision.reason) 4k=\(raw.is4K || probe.is4K) mem=\(Int(Diag.memoryFootprintMB()))MB")
            startItem(req, url: playURL, resumeFrom: resumeFrom, is4K: raw.is4K || probe.is4K, headers: assetHeaders)
        }
    }

    @MainActor
    private func startItem(_ req: PlayRequest, url: URL, resumeFrom: Double?, is4K: Bool, headers: [String: String]) {
        teardownMPVIfNeeded()
        fallbackTask?.cancel()
        fallbackTask = nil
        statusObservation?.invalidate()
        statusObservation = nil

        var options: [String: Any] = [:]
        let sanitizedHeaders = headers.reduce(into: [String: String]()) { result, pair in
            let key = pair.key.trimmingCharacters(in: .whitespacesAndNewlines)
            let value = pair.value.trimmingCharacters(in: .whitespacesAndNewlines)
            if !key.isEmpty, !value.isEmpty { result[key] = value }
        }
        if !sanitizedHeaders.isEmpty {
            // Python 蜘蛛常要求 Referer / User-Agent；AVURLAsset 通过该选项附带请求头
            options["AVURLAssetHTTPHeaderFieldsKey"] = sanitizedHeaders
        }
        let asset = options.isEmpty ? AVURLAsset(url: url) : AVURLAsset(url: url, options: options)
        let item = AVPlayerItem(asset: asset)
        // 4K / 大文件：缩短预缓冲时长，降低高码率视频的内存占用（不做分辨率限制，4K 原样播放）
        item.preferredForwardBufferDuration = is4K ? 4 : 8
        statusObservation = item.observe(\.status, options: [.new]) { observed, _ in
            let status = observed.status
            let errorDescription = observed.error?.localizedDescription
            let itemDuration = observed.duration.seconds
            DispatchQueue.main.async {
                self.handleItemStatus(status, itemDuration: itemDuration, error: errorDescription, resumeFrom: resumeFrom)
            }
        }
        player.automaticallyWaitsToMinimizeStalling = true
        player.replaceCurrentItem(with: item)
        player.defaultRate = Float(speed)
        Diag.stage("starting")
        player.play()
        scheduleHideControls()
        startFallbackWatchdog(token: playToken, episode: req.episodeName)
    }

    // MARK: - 多内核：libmpv 硬解 / 软解回退与手动切换

    @MainActor
    private func startMPV(url: URL, headers: [String: String], resumeFrom: Double?, kind: PlayerEngineKind, reason: String, isFallback: Bool) {
        fallbackTask?.cancel()
        fallbackTask = nil
        statusObservation?.invalidate()
        statusObservation = nil
        if backend == .avplayer {
            player.pause()
            player.replaceCurrentItem(with: nil)
            pipController?.stopPictureInPicture()
            pipActive = false
        }
        audioGroup = nil
        subtitleGroup = nil
        selectedAudio = nil
        selectedSubtitle = nil
        // 兼容降级：等级 ≥ 1 时硬解统一按软解运行（日志里注明）
        let effective = MPVSafety.effectiveKind(requested: kind, level: mpvSafetyLevel)
        if effective != kind {
            Diag.log("mpv: safety level \(mpvSafetyLevel) downgrades \(kind.rawValue) -> \(effective.rawValue)")
        }
        backend = .mpv
        activeMPVKind = effective
        // 硬解 / 软解切换或旧实例已退出时，按对应 hwdec 重新创建实例
        if let existing = mpvController, existing.hardwareDecode != effective.hardwareDecode || !existing.isMPVAlive {
            existing.shutdown()
            mpvController = nil
            MPVSessionGuard.finish()
        }
        if mpvController == nil {
            let controller = MPVPlayerController(hardwareDecode: effective.hardwareDecode)
            bindMPVCallbacks(controller)
            mpvController = controller
        }
        loading = true
        errorText = nil
        isBuffering = true
        isPlaying = false
        bufferedTime = 0
        let hwdec = MPVDecodeConfig.currentHwdec(hardware: effective.hardwareDecode)
        Diag.stage("mpv-start")
        Diag.log("engine: mpv start \(Diag.shortURL(url.absoluteString)) kind=\(effective.rawValue) hwdec=\(hwdec) safety=\(mpvSafetyLevel) reason=\(reason) startAt=\(resumeFrom.map { String(format: "%.1f", $0) } ?? "-") headers=\(headers.keys.sorted().joined(separator: ",")) fallback=\(isFallback) mem=\(Int(Diag.memoryFootprintMB()))MB")
        // 记录进行中的会话：若进程在起播 / 早播阶段被系统直接杀掉，下次启动会自动降低兼容等级
        MPVSessionGuard.begin(kind: effective.rawValue, hwdec: hwdec)
        mpvController?.load(url: url.absoluteString, headers: headers, startAt: resumeFrom, paused: false)
        scheduleHideControls()
        startMPVWatchdog(token: playToken, kind: effective)
    }

    @MainActor
    private func bindMPVCallbacks(_ controller: MPVPlayerController) {
        // 闭包里校验 controller 身份，避免切换内核 / 重播后旧实例的延迟事件串进来
        controller.onTime = { [weak controller] position, duration in
            guard self.backend == .mpv, let controller = controller, self.mpvController === controller else { return }
            if !self.isScrubbing, position.isFinite {
                let value = max(0, position)
                self.currentTime = value
                self.scrubValue = value
                self.bufferedTime = max(self.bufferedTime, value)
            }
            if duration.isFinite, duration > 0 {
                self.duration = duration
            }
        }
        controller.onState = { [weak controller] playing, buffering in
            guard self.backend == .mpv, let controller = controller, self.mpvController === controller else { return }
            self.isPlaying = playing
            self.isBuffering = buffering
            if playing, !buffering {
                self.loading = false
                self.scheduleHideControls()
            }
        }
        controller.onFileLoaded = { [weak controller] duration in
            guard self.backend == .mpv, let controller = controller, self.mpvController === controller else { return }
            self.fallbackTask?.cancel()
            self.fallbackTask = nil
            self.loading = false
            self.isBuffering = false
            if duration.isFinite, duration > 0 { self.duration = duration }
            controller.setSpeed(self.speed)
            MPVSessionGuard.markLoaded()
            Diag.log("mpv: file loaded kind=\(self.activeMPVKind.rawValue) dur=\(String(format: "%.1f", duration.isFinite ? duration : 0)) mem=\(Int(Diag.memoryFootprintMB()))MB")
            self.scheduleHideControls()
        }
        controller.onEnded = { [weak controller] in
            guard self.backend == .mpv, let controller = controller, self.mpvController === controller else { return }
            MPVSessionGuard.finish()
            self.handleEnded()
        }
        controller.onError = { [weak controller] message in
            guard self.backend == .mpv, let controller = controller, self.mpvController === controller else { return }
            self.loading = false
            self.isBuffering = false
            MPVSessionGuard.finish()
            Diag.log("mpv: error kind=\(self.activeMPVKind.rawValue) \(message)")
            if self.tryFallbackToMPVSoft(reason: "mpv-error") { return }
            self.errorText = "\(self.activeMPVKind.label) 无法播放：\(message)"
        }
    }

    /// 释放 mpv 实例与 GL 视图（切回 AVPlayer / 手动更换内核时调用）。
    @MainActor
    private func teardownMPVIfNeeded() {
        guard mpvController != nil || backend == .mpv else { return }
        fallbackTask?.cancel()
        fallbackTask = nil
        MPVSessionGuard.finish()
        mpvController?.shutdown()
        mpvController = nil
        backend = .avplayer
        activeMPVKind = .mpv
        isBuffering = false
        isPlaying = false
    }

    /// AVPlayer 运行期失败 / 起播超时：在开启自动回退时切到 libmpv（硬解优先）并尽量从当前位置续播。
    @MainActor
    @discardableResult
    private func tryFallbackToMPV(reason: String) -> Bool {
        guard backend == .avplayer, autoFallbackMPV, mpvAllowed, !avFallbackTried,
              forcedEngine != .avplayer, let url = currentPlayURL else { return false }
        avFallbackTried = true
        mpvSoftTried = false
        fallbackTask?.cancel()
        fallbackTask = nil
        let position = currentTime > 1 ? currentTime : (request.resumeFrom ?? 0)
        Diag.log("engine: fallback avplayer -> mpv-hw reason=\(reason) pos=\(Int(position)) mem=\(Int(Diag.memoryFootprintMB()))MB")
        showHUD(.text(icon: "arrow.triangle.2.circlepath", text: "AVPlayer 无法播放，改用 libmpv 硬解"), autoHide: 2.4)
        startMPV(url: url, headers: currentHeaders, resumeFrom: position > 1 ? position : nil, kind: .mpv, reason: "fallback:\(reason)", isFallback: true)
        return true
    }

    /// libmpv 硬解出错 / 起播超时：自动降级到 libmpv 纯软解，尽量从当前位置续播。
    @MainActor
    @discardableResult
    private func tryFallbackToMPVSoft(reason: String) -> Bool {
        guard backend == .mpv, activeMPVKind == .mpv, autoFallbackMPV, mpvAllowed, !mpvSoftTried,
              forcedEngine != .mpvSoft, let url = currentPlayURL else { return false }
        mpvSoftTried = true
        fallbackTask?.cancel()
        fallbackTask = nil
        let position = currentTime > 1 ? currentTime : (request.resumeFrom ?? 0)
        Diag.log("engine: fallback mpv-hw -> mpv-soft reason=\(reason) pos=\(Int(position)) mem=\(Int(Diag.memoryFootprintMB()))MB")
        showHUD(.text(icon: "cpu", text: "硬解异常，改用 libmpv 软解"), autoHide: 2.4)
        startMPV(url: url, headers: currentHeaders, resumeFrom: position > 1 ? position : nil, kind: .mpvSoft, reason: "fallback:\(reason)", isFallback: true)
        return true
    }

    @MainActor
    private func startFallbackWatchdog(token: UUID, episode: String) {
        fallbackTask?.cancel()
        guard autoFallbackMPV, forcedEngine != .avplayer else { return }
        fallbackTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 25_000_000_000)
            guard !Task.isCancelled, token == playToken, backend == .avplayer, loading else { return }
            let status = player.currentItem?.status.rawValue ?? -1
            Diag.log("engine: avplayer start timeout (episode=\(episode) itemStatus=\(status) tcs=\(player.timeControlStatus.rawValue))")
            _ = tryFallbackToMPV(reason: "start-timeout")
        }
    }

    @MainActor
    private func startMPVWatchdog(token: UUID, kind: PlayerEngineKind) {
        fallbackTask?.cancel()
        guard autoFallbackMPV, kind == .mpv else { return }
        fallbackTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 18_000_000_000)
            guard !Task.isCancelled, token == playToken, backend == .mpv, loading else { return }
            Diag.log("engine: mpv hw start timeout (t=\(String(format: "%.1f", currentTime)) episode=\(request.episodeName))")
            _ = tryFallbackToMPVSoft(reason: "hw-timeout")
        }
    }

    /// 手动切换内核：`nil` = 自动选择；`.avplayer` / `.mpv` 硬解 / `.mpvSoft` 软解。
    @MainActor
    private func switchEngine(to target: PlayerEngineKind?) {
        let position = currentTime > 1 ? currentTime : (request.resumeFrom ?? 0)
        forcedEngine = target
        avFallbackTried = false
        mpvSoftTried = false
        Diag.log("engine: manual switch -> \(target?.rawValue ?? "auto") pos=\(Int(position)) mem=\(Int(Diag.memoryFootprintMB()))MB")
        if target?.usesMPV != true || backend == .mpv {
            teardownMPVIfNeeded()
        }
        showHUD(.text(icon: "cpu", text: "已切换到 \(target?.label ?? "自动选择")"), autoHide: 1.4)
        loadAndPlay(request, resumeFrom: position > 1 ? position : nil)
    }

    private func logErrorLogs() {
        // 只有 AVPlayerItem 有 errorLog()，记录 CoreMedia 层的 HTTP 状态 / errorDomain / errorComment
        if let events = player.currentItem?.errorLog()?.events, !events.isEmpty {
            for event in events.prefix(6) {
                Diag.log("itemErrorLog status=\(event.errorStatusCode) domain=\(event.errorDomain) comment=\(event.errorComment ?? "") uri=\(Diag.shortURL(event.uri ?? ""))")
            }
        }
    }

    private func handleItemStatus(_ status: AVPlayerItem.Status, itemDuration: Double, error: String?, resumeFrom: Double?) {
        switch status {
        case .readyToPlay:
            fallbackTask?.cancel()
            fallbackTask = nil
            Diag.stage("ready")
            Diag.log("item ready dur=\(String(format: "%.1f", itemDuration.isFinite ? itemDuration : 0)) mem=\(Int(Diag.memoryFootprintMB()))MB")
            if itemDuration.isFinite, itemDuration > 0 { duration = itemDuration }
            if let resume = resumeFrom, resume > 5, itemDuration.isFinite, resume < itemDuration - 10 {
                let target = CMTime(seconds: resume, preferredTimescale: 600)
                player.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero) { _ in }
                currentTime = resume
                scrubValue = resume
            }
            loading = false
            player.defaultRate = Float(speed)
            player.play()
            loadMediaGroups()
        case .failed:
            loading = false
            Diag.stage("failed")
            Diag.log("item FAILED: \(error ?? "unknown") mem=\(Int(Diag.memoryFootprintMB()))MB")
            logErrorLogs()
            if tryFallbackToMPV(reason: "avplayer-failed") { return }
            errorText = error ?? "播放失败（格式不支持或地址已失效）"
        case .unknown:
            break
        @unknown default:
            break
        }
    }

    // MARK: - 音轨 / 字幕 / 画中画

    private func handleLayerReady(_ layer: AVPlayerLayer) {
        layerBox.layer = layer
        preparePiPIfNeeded()
    }

    private func preparePiPIfNeeded() {
        guard pipController == nil,
              AVPictureInPictureController.isPictureInPictureSupported(),
              let layer = layerBox.layer else { return }
        let source = AVPictureInPictureController.ContentSource(playerLayer: layer)
        pipController = AVPictureInPictureController(contentSource: source)
    }

    private func togglePiP() {
        if backend == .mpv {
            showHUD(.text(icon: "pip", text: "libmpv 内核不支持画中画，可切回 AVPlayer"))
            return
        }
        guard AVPictureInPictureController.isPictureInPictureSupported() else {
            showHUD(.text(icon: "pip", text: "当前设备不支持画中画"))
            return
        }
        preparePiPIfNeeded()
        guard let controller = pipController else { return }
        if controller.isPictureInPictureActive {
            controller.stopPictureInPicture()
        } else if controller.isPictureInPicturePossible {
            controller.startPictureInPicture()
            showHUD(.text(icon: "pip", text: "已进入画中画"))
        } else {
            showHUD(.text(icon: "pip", text: "暂时无法进入画中画"))
        }
    }

    private func loadMediaGroups() {
        guard let item = player.currentItem else { return }
        let asset = item.asset
        Task { @MainActor in
            let audio = try? await asset.loadMediaSelectionGroup(for: .audible)
            let subtitles = try? await asset.loadMediaSelectionGroup(for: .legible)
            guard item === player.currentItem else { return }
            audioGroup = audio
            subtitleGroup = subtitles
            if let audio = audio {
                selectedAudio = item.currentMediaSelection.selectedMediaOption(in: audio) ?? audio.defaultOption
            }
            if let subtitles = subtitles {
                selectedSubtitle = item.currentMediaSelection.selectedMediaOption(in: subtitles)
            }
        }
    }

    private func selectAudio(_ option: AVMediaSelectionOption) {
        guard let item = player.currentItem, let group = audioGroup else { return }
        item.select(option, in: group)
        selectedAudio = option
        showHUD(.text(icon: "hifispeaker", text: "音轨：\(option.displayName)"))
    }

    private func selectSubtitle(_ option: AVMediaSelectionOption?) {
        guard let item = player.currentItem, let group = subtitleGroup else { return }
        item.select(option, in: group)
        selectedSubtitle = option
        showHUD(.text(icon: "captions.bubble", text: option.map { "字幕：\($0.displayName)" } ?? "字幕已关闭"))
    }

    // MARK: - 播放控制

    private func togglePlay() {
        if backend == .mpv {
            if isPlaying {
                mpvController?.togglePause()
                showControls()
            } else {
                mpvController?.togglePause()
                scheduleHideControls()
            }
            return
        }
        if player.timeControlStatus == .playing {
            player.pause()
            showControls()
        } else {
            if duration > 0, currentTime >= duration - 0.6 {
                seek(to: 0)
            }
            player.defaultRate = Float(speed)
            player.play()
            scheduleHideControls()
        }
    }

    private func seek(to seconds: Double) {
        guard duration > 0, seconds.isFinite else { return }
        let clamped = min(max(seconds, 0), duration)
        if backend == .mpv {
            mpvController?.seek(to: clamped)
            currentTime = clamped
            scrubValue = clamped
            return
        }
        let target = CMTime(seconds: clamped, preferredTimescale: 600)
        player.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero) { _ in }
        currentTime = clamped
        scrubValue = clamped
    }

    private func setSpeed(_ value: Double) {
        speed = value
        if backend == .mpv {
            mpvController?.setSpeed(value)
        } else {
            player.defaultRate = Float(value)
            if player.timeControlStatus == .playing {
                player.rate = Float(value)
            }
        }
        showHUD(.text(icon: "speedometer", text: "倍速 \(speedLabel(value))"))
    }

    private func speedLabel(_ value: Double) -> String {
        let hundredths = (value * 100).rounded() / 100
        if abs(value - hundredths) < 0.001, abs(value * 10 - (value * 10).rounded()) > 0.0001 {
            return String(format: "%.2fx", value)
        }
        return String(format: "%.1fx", value)
    }

    private func nextEpisode() {
        guard canNextEpisode else { return }
        Task { await switchEpisode(to: currentIndex + 1) }
    }

    private func handleEnded() {
        if canNextEpisode {
            nextEpisode()
        } else {
            isPlaying = false
            currentTime = duration
            scrubValue = duration
            controlsVisible = true
            hideTask?.cancel()
        }
    }

    @MainActor
    private func switchEpisode(to index: Int) async {
        guard let queue = queue, index >= 0, index < queue.episodes.count, !episodeBusy else { return }
        if index == currentIndex, player.currentItem != nil || (backend == .mpv && mpvController != nil) { return }
        let episode = queue.episodes[index]
        episodeBusy = true
        // 先记录上一集的进度
        let savedPosition = backend == .mpv ? currentTime : player.currentTime().seconds
        let savedDuration = backend == .mpv ? duration : (player.currentItem?.duration.seconds ?? 0)
        saveProgress(of: request, position: savedPosition, duration: savedDuration)
        loading = true
        errorText = nil
        let resolution = await queue.resolve(episode)
        episodeBusy = false
        guard let resolution = resolution, !resolution.url.isEmpty else {
            loading = false
            errorText = "该集暂时无法解析出播放地址，请返回详情页切换线路或站点"
            return
        }
        guard PlayURL.isNativePlayable(resolution.url) else {
            loading = false
            errorText = "该集需要通过解析线路播放，请返回详情页选择解析方式后再播"
            return
        }
        let next = PlayRequest(
            url: resolution.url,
            title: request.title,
            episodeName: episode.name,
            configID: request.configID,
            siteKey: request.siteKey,
            siteName: request.siteName,
            vodID: request.vodID,
            vodName: request.vodName,
            pic: request.pic,
            sourceIndex: request.sourceIndex,
            episodeIndex: index,
            resumeFrom: nil,
            saveHistory: request.saveHistory,
            headers: resolution.headers
        )
        request = next
        currentIndex = index
        loadAndPlay(next, resumeFrom: nil)
    }

    // MARK: - 手势交互

    private func handleDoubleTap(rightSide: Bool) {
        guard duration > 0 else {
            showHUD(.text(icon: "dot.radiowaves.left.and.right", text: "直播不支持快进快退"))
            return
        }
        let target = min(max(currentTime + (rightSide ? 10 : -10), 0), duration)
        seek(to: target)
        showHUD(.text(icon: rightSide ? "goforward.10" : "gobackward.10", text: rightSide ? "快进 10 秒" : "快退 10 秒"))
        if !controlsVisible { return }
        scheduleHideControls()
    }

    private func handlePanBegan(_ location: CGPoint, _ size: CGSize) {
        gestureMode = .none
        gestureStartValue = 0
        gesturePreview = currentTime
        hideTask?.cancel()
    }

    private func handlePanChanged(_ translation: CGPoint, _ location: CGPoint, _ size: CGSize) {
        guard size.width > 1, size.height > 1 else { return }
        if gestureMode == .none {
            let dx = abs(translation.x)
            let dy = abs(translation.y)
            guard max(dx, dy) > 12 else { return }
            if dx > dy {
                if duration > 0 {
                    gestureMode = .seek
                    gestureStartValue = currentTime
                    gesturePreview = currentTime
                } else {
                    return
                }
            } else if location.x < size.width / 2 {
                gestureMode = .brightness
                gestureStartValue = Double(UIScreen.main.brightness)
            } else {
                gestureMode = .volume
                gestureStartValue = Double(volumeBox.current)
            }
            controlsVisible = false
            hudTask?.cancel()
        }

        switch gestureMode {
        case .seek:
            let span = PlayerGestureMath.seekSpan(duration: duration)
            let target = PlayerGestureMath.seekTarget(
                start: gestureStartValue,
                translationX: translation.x,
                width: size.width,
                duration: duration,
                span: span
            )
            gesturePreview = target
            scrubValue = target
            showHUD(.text(icon: "timeline.selection", text: "\(playerTimeText(target)) / \(playerTimeText(duration))"), autoHide: nil)
        case .brightness:
            let value = PlayerGestureMath.verticalValue(start: gestureStartValue, translationY: translation.y, height: size.height)
            UIScreen.main.brightness = CGFloat(value)
            showHUD(.brightness(value), autoHide: nil)
        case .volume:
            let value = PlayerGestureMath.verticalValue(start: gestureStartValue, translationY: translation.y, height: size.height)
            volumeBox.set(Float(value))
            showHUD(.volume(value), autoHide: nil)
        case .none:
            break
        }
    }

    private func handlePanEnded(_ translation: CGPoint, _ location: CGPoint, _ size: CGSize) {
        switch gestureMode {
        case .seek:
            let target = gesturePreview
            gestureMode = .none
            seek(to: target)
            setHUD(nil, autoHide: nil)
            scheduleHideControls()
        case .brightness, .volume:
            gestureMode = .none
            setHUD(hud, autoHide: 0.6)
        case .none:
            break
        }
    }

    private func handleLongPress(_ began: Bool) {
        if began {
            guard isPlaying || (backend == .avplayer && player.timeControlStatus == .playing) else { return }
            boostActive = true
            if backend == .mpv {
                mpvController?.setSpeed(2.0)
            } else {
                player.rate = 2.0
            }
            showHUD(.text(icon: "forward.fill", text: "2x 快进中"), autoHide: nil)
            return
        }
        guard boostActive else { return }
        boostActive = false
        if backend == .mpv {
            mpvController?.setSpeed(speed)
        } else {
            player.defaultRate = Float(speed)
            player.rate = Float(speed)
        }
        showHUD(.text(icon: "speedometer", text: "恢复 \(speedLabel(speed))"), autoHide: 0.7)
    }

    private func lockControls() {
        controlsLocked = true
        controlsVisible = false
        hideTask?.cancel()
    }

    // MARK: - HUD

    private func showHUD(_ value: PlayerHUD, autoHide: Double? = 1.0) {
        setHUD(value, autoHide: autoHide)
    }

    private func setHUD(_ value: PlayerHUD?, autoHide: Double?) {
        hud = value
        hudTask?.cancel()
        hudTask = nil
        guard value != nil, let delay = autoHide else { return }
        hudTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            guard !Task.isCancelled else { return }
            hud = nil
        }
    }

    // MARK: - 控制条显示 / 隐藏

    private func toggleControls() {
        if controlsVisible {
            controlsVisible = false
            hideTask?.cancel()
        } else {
            showControls()
        }
    }

    private func showControls() {
        controlsVisible = true
        scheduleHideControls()
    }

    private func scheduleHideControls() {
        hideTask?.cancel()
        // UI 自检模式：保持控制条可见，方便截图检查
        guard !(SelfTest.probePage?.hasPrefix("player") ?? false) else { return }
        guard isPlaying, errorText == nil else { return }
        hideTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 3_600_000_000)
            guard !Task.isCancelled else { return }
            if isPlaying, !isScrubbing, errorText == nil, !showEpisodes, !controlsLocked, gestureMode == .none, !boostActive {
                controlsVisible = false
            }
        }
    }

    // MARK: - 横竖屏

    @MainActor
    private func toggleOrientation() {
        // 伪横屏：不旋转 App 窗口，只旋转播放页内容；彻底避免退全屏/返回后底层页面被缩放或残留横屏。
        let target = !landscape
        withAnimation(.easeInOut(duration: 0.22)) {
            landscape = target
        }
        showHUD(
            .text(
                icon: target ? "arrow.up.left.and.arrow.down.right" : "arrow.down.right.and.arrow.up.left",
                text: target ? "全屏横屏" : "竖屏播放"
            ),
            autoHide: 1.0
        )
        DispatchQueue.main.async { measureSafeInsets() }
        scheduleHideControls()
    }

    @MainActor
    private func measureSafeInsets() {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let window = scenes.flatMap { $0.windows }.first(where: { $0.isKeyWindow }) ?? scenes.first?.windows.first
        let insets = window?.safeAreaInsets ?? .zero
        if abs(notchTop - insets.top) > 0.5 { notchTop = insets.top }
        if abs(notchBottom - insets.bottom) > 0.5 { notchBottom = insets.bottom }
    }

    // MARK: - 关闭与进度保存

    @MainActor
    private func closePlayer() {
        saveProgress(
            of: request,
            position: player.currentTime().seconds,
            duration: player.currentItem?.duration.seconds ?? 0
        )
        request.saveHistory = false
        landscape = false
        dismiss()
    }

    @MainActor
    private func cleanup() {
        fallbackTask?.cancel()
        fallbackTask = nil
        MPVSessionGuard.finish()
        let wasMPV = backend == .mpv
        let finalEngine = wasMPV ? activeMPVKind.rawValue : "avplayer"
        let finalPosition = wasMPV ? currentTime : player.currentTime().seconds
        let finalDuration = wasMPV ? duration : (player.currentItem?.duration.seconds ?? 0)
        mpvController?.shutdown()
        mpvController = nil
        backend = .avplayer
        saveProgress(of: request, position: finalPosition, duration: finalDuration)
        playToken = UUID()
        Diag.stage("idle")
        Diag.log("play end: position=\(String(format: "%.0f", finalPosition.isFinite ? finalPosition : 0)) engine=\(finalEngine) mem=\(Int(Diag.memoryFootprintMB()))MB")
        hideTask?.cancel()
        hideTask = nil
        hudTask?.cancel()
        hudTask = nil
        hud = nil
        statusObservation?.invalidate()
        statusObservation = nil
        timeControlObservation?.invalidate()
        timeControlObservation = nil
        if let token = timeObserver {
            player.removeTimeObserver(token)
        }
        timeObserver = nil
        pipController?.stopPictureInPicture()
        pipController = nil
        pipActive = false
        player.pause()
        player.replaceCurrentItem(with: nil)
        UIApplication.shared.isIdleTimerDisabled = false
        UIScreen.main.brightness = originalBrightness
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    @MainActor
    private func saveProgress(of req: PlayRequest, position: Double, duration rawDuration: Double) {
        guard req.saveHistory, position.isFinite, position > 0 else { return }
        let item = HistoryItem(
            id: store.favoriteID(configID: req.configID, siteKey: req.siteKey, vodID: req.vodID),
            configID: req.configID,
            siteKey: req.siteKey,
            siteName: req.siteName,
            vodID: req.vodID,
            name: req.vodName,
            pic: req.pic,
            episodeName: req.episodeName,
            sourceIndex: req.sourceIndex,
            episodeIndex: req.episodeIndex,
            url: PlayURL.cleanPlaybackURL(req.url),
            position: position,
            duration: rawDuration.isFinite && rawDuration > 0 ? rawDuration : 0,
            date: Date()
        )
        store.recordHistory(item)
    }
}

// MARK: - 视频层

struct PlayerLayerView: UIViewRepresentable {
    let player: AVPlayer
    var fill: Bool = false
    var onLayer: ((AVPlayerLayer) -> Void)? = nil

    final class SurfaceView: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
        var videoLayer: AVPlayerLayer? { layer as? AVPlayerLayer }
    }

    func makeUIView(context: Context) -> SurfaceView {
        let view = SurfaceView()
        view.backgroundColor = .black
        view.videoLayer?.player = player
        view.videoLayer?.videoGravity = fill ? .resizeAspectFill : .resizeAspect
        if let layer = view.videoLayer {
            onLayer?(layer)
        }
        return view
    }

    func updateUIView(_ uiView: SurfaceView, context: Context) {
        if uiView.videoLayer?.player !== player {
            uiView.videoLayer?.player = player
        }
        let gravity: AVLayerVideoGravity = fill ? .resizeAspectFill : .resizeAspect
        if uiView.videoLayer?.videoGravity != gravity {
            uiView.videoLayer?.videoGravity = gravity
        }
    }
}

// MARK: - 进度条 / HUD

private struct PlayerProgressBar: View {
    let value: Double
    let duration: Double
    let buffered: Double
    let onScrubStart: () -> Void
    let onScrub: (Double) -> Void
    let onScrubEnd: () -> Void

    @State private var dragging = false

    var body: some View {
        GeometryReader { geo in
            let width = max(geo.size.width, 1)
            let progress = duration > 0 ? CGFloat(min(max(value / duration, 0), 1)) : 0
            let bufferRatio = duration > 0 ? CGFloat(min(max(buffered / duration, 0), 1)) : 0
            let knob: CGFloat = dragging ? 16 : 12
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.22))
                    .frame(height: 4)
                Capsule()
                    .fill(Color.white.opacity(0.40))
                    .frame(width: width * bufferRatio, height: 4)
                Capsule()
                    .fill(Color.white)
                    .frame(width: width * progress, height: 4)
                Circle()
                    .fill(Color.white)
                    .frame(width: knob, height: knob)
                    .offset(x: max(0, min(width * progress - knob / 2, width - knob)))
                    .shadow(color: Color.black.opacity(0.35), radius: 2, y: 1)
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        guard duration > 0 else { return }
                        if !dragging {
                            dragging = true
                            onScrubStart()
                        }
                        let ratio = min(max(gesture.location.x / width, 0), 1)
                        onScrub(Double(ratio) * duration)
                    }
                    .onEnded { _ in
                        dragging = false
                        onScrubEnd()
                    }
            )
        }
        .frame(height: 24)
    }
}

private struct PlayerHUDView: View {
    let hud: PlayerHUD

    var body: some View {
        Group {
            switch hud {
            case .text(let icon, let text):
                HStack(spacing: 8) {
                    Image(systemName: icon).font(.system(size: 16, weight: .semibold))
                    Text(text).font(.system(size: 14, weight: .semibold).monospacedDigit())
                }
            case .volume(let value):
                levelRow(icon: value <= 0.001 ? "speaker.slash.fill" : (value < 0.4 ? "speaker.fill" : "speaker.wave.2.fill"), value: value)
            case .brightness(let value):
                levelRow(icon: "sun.max.fill", value: value)
            }
        }
        .foregroundColor(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(
                    LinearGradient(colors: [Color.white.opacity(0.55), Color.white.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 0.9
                )
        )
        .shadow(color: Color.black.opacity(0.30), radius: 12, y: 4)
    }

    private func levelRow(icon: String, value: Double) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 22)
            ProgressView(value: value)
                .progressViewStyle(.linear)
                .tint(.white)
                .frame(width: 110)
            Text("\(Int((value * 100).rounded()))%")
                .font(.system(size: 12, weight: .medium).monospacedDigit())
                .frame(width: 38, alignment: .trailing)
        }
    }
}

// MARK: - 小控件

private struct PlayerCircleIcon: View {
    let icon: String
    var size: CGFloat = 40
    var active: Bool = false

    var body: some View {
        Image(systemName: icon)
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(active ? Palette.accent : .white)
            .frame(width: size, height: size)
            .background(.ultraThinMaterial, in: Circle())
            .overlay(
                Circle().strokeBorder(
                    LinearGradient(colors: [Color.white.opacity(0.60), Color.white.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 0.9
                )
            )
            .shadow(color: Color.black.opacity(0.28), radius: 8, y: 3)
    }
}

private struct PlayerCircleButton: View {
    let icon: String
    var size: CGFloat = 40
    var active: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            PlayerCircleIcon(icon: icon, size: size, active: active)
        }
        .buttonStyle(.plain)
    }
}

/// 把秒数格式化成 `0:00` / `1:02:03`。
func playerTimeText(_ seconds: Double) -> String {
    guard seconds.isFinite, seconds > 0 else { return "0:00" }
    let total = Int(seconds.rounded())
    let hours = total / 3600
    let minutes = (total % 3600) / 60
    let secs = total % 60
    if hours > 0 {
        return String(format: "%d:%02d:%02d", hours, minutes, secs)
    }
    return String(format: "%d:%02d", minutes, secs)
}
