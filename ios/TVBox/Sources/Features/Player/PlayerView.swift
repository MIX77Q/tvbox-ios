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

/// 播放页：AVPlayerLayer 自绘视频层 + 自绘控制条
/// （顶部返回/标题、中央播放暂停、进度拖动、倍速、选集、下一集、横竖屏切换、自动记录进度）。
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
    @State private var scrubValue: Double = 0
    @State private var isScrubbing = false
    @State private var speed: Double = 1.0

    @State private var controlsVisible = true
    @State private var hideTask: Task<Void, Never>?
    @State private var showEpisodes = false
    @State private var landscape = false

    @State private var timeObserver: Any?
    @State private var statusObservation: NSKeyValueObservation?
    @State private var timeControlObservation: NSKeyValueObservation?
    @State private var playToken = UUID()

    init(request: PlayRequest, queue: PlayerQueue? = nil) {
        self.queue = queue
        _request = State(initialValue: request)
        _currentIndex = State(initialValue: request.episodeIndex)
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
        ZStack {
            Color.black.ignoresSafeArea()

            PlayerLayerView(player: player)
                .ignoresSafeArea()

            if loading, errorText == nil {
                ProgressView()
                    .scaleEffect(1.4)
                    .tint(.white)
            }

            if let errorText = errorText {
                errorOverlay(errorText)
            } else {
                controlsLayer
            }
        }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .preferredColorScheme(.dark)
        .onAppear { beginIfNeeded() }
        .onDisappear { cleanup() }
        .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)) { note in
            guard let item = note.object as? AVPlayerItem, item === player.currentItem else { return }
            handleEnded()
        }
        .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemFailedToPlayToEndTime)) { note in
            guard let item = note.object as? AVPlayerItem, item === player.currentItem else { return }
            let error = note.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? NSError
            loading = false
            errorText = error?.localizedDescription ?? "播放中断"
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { note in
            guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  AVAudioSession.InterruptionType(rawValue: raw) == .began else { return }
            player.pause()
        }
        .sheet(isPresented: $showEpisodes) { episodeSheet }
    }

    // MARK: - 控制层

    @ViewBuilder
    private var controlsLayer: some View {
        ZStack {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { toggleControls() }

            if controlsVisible {
                VStack(spacing: 0) {
                    topBar
                    Spacer(minLength: 0)
                    centerButton
                    Spacer(minLength: 0)
                    bottomBar
                }
                .transition(.opacity)
            } else if isBuffering || loading {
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
                    Text(request.episodeName)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.72))
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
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
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Text(playerTimeText(isScrubbing ? scrubValue : currentTime))
                    .font(.system(size: 12, weight: .medium).monospacedDigit())
                    .foregroundColor(.white)
                    .frame(width: 50, alignment: .leading)
                Slider(value: $scrubValue, in: 0...max(duration, 0.1), onEditingChanged: { editing in
                    isScrubbing = editing
                    if editing {
                        hideTask?.cancel()
                    } else {
                        seek(to: scrubValue)
                        scheduleHideControls()
                    }
                })
                .tint(.white)
                .disabled(duration <= 0)
                Text(playerTimeText(duration))
                    .font(.system(size: 12, weight: .medium).monospacedDigit())
                    .foregroundColor(.white.opacity(0.75))
                    .frame(width: 50, alignment: .trailing)
            }

            HStack(spacing: 16) {
                Button {
                    togglePlay()
                } label: {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.plain)

                if queue != nil {
                    Button {
                        nextEpisode()
                    } label: {
                        Image(systemName: "forward.end.fill")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(canNextEpisode ? .white : .white.opacity(0.3))
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.plain)
                    .disabled(!canNextEpisode)
                }

                Spacer(minLength: 0)

                Menu {
                    ForEach([0.75, 1.0, 1.25, 1.5, 2.0], id: \.self) { value in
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
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(height: 40)
                        .padding(.horizontal, 6)
                }

                if queue != nil {
                    Button {
                        showEpisodes = true
                        hideTask?.cancel()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "list.bullet").font(.system(size: 14, weight: .semibold))
                            Text("选集").font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(height: 40)
                        .padding(.horizontal, 4)
                    }
                    .buttonStyle(.plain)
                }

                PlayerCircleButton(
                    icon: landscape ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right",
                    size: 40
                ) {
                    toggleOrientation()
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 10)
        .padding(.top, 44)
        .background(
            LinearGradient(colors: [Color.black.opacity(0.0), Color.black.opacity(0.76)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea(edges: .bottom)
        )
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
            }
            .padding(.top, 2)
        }
        .padding(22)
        .frame(maxWidth: 320)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.black.opacity(0.78)))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.white.opacity(0.12), lineWidth: 0.8))
        .padding(.horizontal, 24)
    }

    private var episodeSheet: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                if let queue = queue {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                        ForEach(Array(queue.episodes.enumerated()), id: \.offset) { entry in
                            Button {
                                showEpisodes = false
                                Task { await switchEpisode(to: entry.offset) }
                            } label: {
                                EpisodeTile(title: entry.element.name, highlighted: entry.offset == currentIndex)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            }
            .background(Color(hex: 0x0B0C0F).ignoresSafeArea())
            .navigationTitle("选集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { showEpisodes = false }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .preferredColorScheme(.dark)
    }

    // MARK: - 生命周期

    private func beginIfNeeded() {
        guard !started else { return }
        started = true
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
            let seconds = time.seconds
            if !self.isScrubbing, seconds.isFinite {
                self.currentTime = seconds
                self.scrubValue = seconds
            }
            if !self.isScrubbing, let itemDuration = self.player.currentItem?.duration.seconds, itemDuration.isFinite, itemDuration > 0 {
                self.duration = itemDuration
            }
        }
        timeControlObservation = player.observe(\.timeControlStatus, options: [.new]) { observed, _ in
            let status = observed.timeControlStatus
            DispatchQueue.main.async {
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
            request.url = cleanedURL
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
        scrubValue = 0
        isScrubbing = false
        playToken = UUID()
        let token = playToken
        Diag.stage("probe")
        Diag.log("play start: \(Diag.shortURL(cleanedURL)) headers=\(req.headers.keys.sorted().joined(separator: ",")) episode=\(req.episodeName) speed=\(speed)")

        // HLS 先不探测（分片清单探测没意义），直接交给 AVPlayer
        if MediaInspector.isHLS(url) {
            startItem(req, url: url, resumeFrom: resumeFrom)
            return
        }

        // 解码器层面探测：读容器轨信息，判定已知不可播的编码组合，同时写入诊断日志
        Task { @MainActor in
            let probe = await MediaInspector.inspect(url: url, headers: req.headers)
            guard token == playToken else { return }
            Diag.log("probe: \(probe.summary) problem=\(probe.problem ?? "none")")
            if let problem = probe.problem {
                loading = false
                Diag.stage("probe-blocked")
                Diag.log("probe blocked playback: \(problem)")
                errorText = problem + "\n\n（编码信息已写入诊断日志：设置 → 诊断日志）"
                return
            }
            startItem(req, url: url, resumeFrom: resumeFrom)
        }
    }

    @MainActor
    private func startItem(_ req: PlayRequest, url: URL, resumeFrom: Double?) {
        statusObservation?.invalidate()
        statusObservation = nil

        let asset: AVURLAsset
        if req.headers.isEmpty {
            asset = AVURLAsset(url: url)
        } else {
            // Python 蜘蛛常要求 Referer / User-Agent；AVURLAsset 通过该选项附带请求头
            asset = AVURLAsset(url: url, options: ["AVURLAssetHTTPHeaderFieldsKey": req.headers])
        }
        let item = AVPlayerItem(asset: asset)
        // 4K / 大文件：限制预缓冲时长，避免高码率视频一次缓冲过多
        item.preferredForwardBufferDuration = 8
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
            Diag.stage("ready")
            Diag.log("item ready dur=\(String(format: "%.1f", itemDuration.isFinite ? itemDuration : 0))")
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
        case .failed:
            loading = false
            errorText = error ?? "播放失败（格式不支持或地址已失效）"
            Diag.stage("failed")
            Diag.log("item FAILED: \(error ?? "unknown")")
            logErrorLogs()
        case .unknown:
            break
        @unknown default:
            break
        }
    }

    // MARK: - 播放控制

    private func togglePlay() {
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
        guard duration > 0 else { return }
        let clamped = min(max(seconds, 0), duration)
        let target = CMTime(seconds: clamped, preferredTimescale: 600)
        player.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero) { _ in }
        currentTime = clamped
        scrubValue = clamped
    }

    private func setSpeed(_ value: Double) {
        speed = value
        player.defaultRate = Float(value)
        if player.timeControlStatus == .playing {
            player.rate = Float(value)
        }
    }

    private func speedLabel(_ value: Double) -> String {
        switch value {
        case 0.75: return "0.75x"
        case 1.25: return "1.25x"
        case 1.5: return "1.5x"
        case 2.0: return "2.0x"
        default: return "1.0x"
        }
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
        if index == currentIndex, player.currentItem != nil { return }
        let episode = queue.episodes[index]
        episodeBusy = true
        // 先记录上一集的进度
        saveProgress(
            of: request,
            position: player.currentTime().seconds,
            duration: player.currentItem?.duration.seconds ?? 0
        )
        loading = true
        errorText = nil
        let resolution = await queue.resolve(episode)
        episodeBusy = false
        guard let resolution = resolution, !resolution.url.isEmpty else {
            loading = false
            errorText = "该集暂时无法解析出播放地址，请返回详情页切换线路或站点"
            return
        }
        guard PlayURL.isDirect(resolution.url) else {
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
        guard SelfTest.probePage != "player" else { return }
        guard isPlaying, errorText == nil else { return }
        hideTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 3_600_000_000)
            guard !Task.isCancelled else { return }
            if isPlaying, !isScrubbing, errorText == nil, !showEpisodes {
                controlsVisible = false
            }
        }
    }

    // MARK: - 横竖屏

    @MainActor
    private func toggleOrientation() {
        if landscape {
            landscape = false
            AppOrientation.shared.returnToPortrait()
        } else {
            landscape = true
            AppOrientation.shared.enterLandscape()
        }
        scheduleHideControls()
    }

    /// 退出播放页时把全屏横屏收回来，避免返回后的页面停在横屏。
    @MainActor
    private func restorePortraitIfNeeded() {
        guard landscape else { return }
        landscape = false
        AppOrientation.shared.returnToPortrait()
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
        restorePortraitIfNeeded()
        dismiss()
    }

    @MainActor
    private func cleanup() {
        restorePortraitIfNeeded()
        saveProgress(
            of: request,
            position: player.currentTime().seconds,
            duration: player.currentItem?.duration.seconds ?? 0
        )
        playToken = UUID()
        Diag.stage("idle")
        Diag.log("play end: position=\(String(format: "%.0f", player.currentTime().seconds.isFinite ? player.currentTime().seconds : 0))")
        hideTask?.cancel()
        hideTask = nil
        statusObservation?.invalidate()
        statusObservation = nil
        timeControlObservation?.invalidate()
        timeControlObservation = nil
        if let token = timeObserver {
            player.removeTimeObserver(token)
        }
        timeObserver = nil
        player.pause()
        player.replaceCurrentItem(with: nil)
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

    final class SurfaceView: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
        var videoLayer: AVPlayerLayer? { layer as? AVPlayerLayer }
    }

    func makeUIView(context: Context) -> SurfaceView {
        let view = SurfaceView()
        view.backgroundColor = .black
        view.videoLayer?.player = player
        view.videoLayer?.videoGravity = .resizeAspect
        return view
    }

    func updateUIView(_ uiView: SurfaceView, context: Context) {
        if uiView.videoLayer?.player !== player {
            uiView.videoLayer?.player = player
        }
    }
}

// MARK: - 小控件

private struct PlayerCircleButton: View {
    let icon: String
    var size: CGFloat = 40
    var active: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(active ? Palette.accent : .white)
                .frame(width: size, height: size)
                .background(Circle().fill(Color.white.opacity(0.14)))
                .overlay(Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 0.8))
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
