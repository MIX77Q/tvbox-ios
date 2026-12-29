import SwiftUI

struct PendingPlay {
    let ep: Episode
    let src: Int
    let idx: Int
}

struct ParseTarget: Identifiable {
    let id = UUID()
    let url: String
    let flag: String
    let episodeName: String
    let sourceIndex: Int
    let episodeIndex: Int
}

/// 详情页：深色底 + 模糊海报背景；海报 + 线路标签 + 片名；白色「立即播放」胶囊 + 圆形操作；
/// 「✦ 选集 共 N 集」+「全部选集」；三列剧集方块；简介与演职员。
struct DetailView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("preferredParse") private var preferredParse = ""

    let configID: UUID
    let site: Site
    let vodID: String
    var preset: Vod? = nil
    /// 从「记录」页点播放进入时，加载完成后自动续播
    var autoResume: Bool = false
    /// 预览/自检用：直接给定详情数据，跳过网络加载
    var presetDetail: VodDetail? = nil

    init(configID: UUID, site: Site, vodID: String, preset: Vod? = nil, autoResume: Bool = false, presetDetail: VodDetail? = nil) {
        self.configID = configID
        self.site = site
        self.vodID = vodID
        self.preset = preset
        self.autoResume = autoResume
        self.presetDetail = presetDetail
        _detail = State(initialValue: presetDetail)
    }

    private enum ActiveSheet: Identifiable {
        case parse(ParseTarget)
        case follow
        case episodes

        var id: String {
            switch self {
            case .parse(let target): return "parse-\(target.id.uuidString)"
            case .follow: return "follow"
            case .episodes: return "episodes"
            }
        }
    }

    private enum Dark {
        static let bg = Color(hex: 0x0A0B0E)
        static let sub = Color.white.opacity(0.58)
        static let faint = Color.white.opacity(0.40)
        static let tagBg = Color(hex: 0x232F1A)
        static let tagText = Color(hex: 0xBFE585)
        static let star = Color(hex: 0xE8D48A)
        static let heart = Color(hex: 0xFF5C7A)
    }

    @State private var detail: VodDetail?
    @State private var loading = true
    @State private var errorText: String?
    @State private var sourceIndex = 0
    @State private var expanded = false
    @State private var busy = false
    @State private var playerRequest: PlayRequest?
    @State private var playerQueue: PlayerQueue?
    @State private var webRequest: WebRequest?
    @State private var sheet: ActiveSheet?
    @State private var pending: PendingPlay?
    @State private var pendingResume: Double?
    @State private var alert: AlertMessage?
    @State private var reversedOrder = false
    @State private var showSearch = false
    @State private var didAutoResume = false

    private var config: TVBoxConfig? {
        store.config(configID)
    }

    private var context: EngineContext? {
        guard let config = config else { return nil }
        return EngineContext(site: site, config: config, configURL: config.sourceURL)
    }

    private var engine: (any SpiderEngine)? {
        Engines.engine(for: site)
    }

    private var shownVod: Vod {
        detail?.vod ?? preset ?? Vod(id: vodID, name: "加载中…", pic: "", remarks: "", typeName: "", year: "")
    }

    private var isFavorite: Bool {
        store.isFavorite(configID: configID, siteKey: site.key, vodID: vodID)
    }

    private var followItem: FollowItem? {
        store.followItem(configID: configID, siteKey: site.key, vodID: vodID)
    }

    private var followed: Bool { followItem != nil }

    private var history: HistoryItem? {
        store.historyItem(configID: configID, siteKey: site.key, vodID: vodID)
    }

    // MARK: - 派生文本

    private var safeSourceIndex: Int {
        guard let detail = detail, !detail.playGroups.isEmpty else { return 0 }
        return min(max(sourceIndex, 0), detail.playGroups.count - 1)
    }

    private var flagTitles: [String] {
        detail?.playFlags ?? []
    }

    private var currentFlagTitle: String {
        let flags = flagTitles
        let index = safeSourceIndex
        if index < flags.count, !flags[index].isEmpty { return flags[index] }
        return site.name
    }

    private var currentEpisodeCount: Int {
        guard let detail = detail, !detail.playGroups.isEmpty else { return 0 }
        return detail.playGroups[safeSourceIndex].count
    }

    private var subtitleText: String {
        var parts: [String] = []
        if currentEpisodeCount > 0 { parts.append("共 \(currentEpisodeCount) 集") }
        if !shownVod.remarks.isEmpty, ratingOf(shownVod.remarks) == nil { parts.append(shownVod.remarks) }
        if let detail = detail {
            if !detail.year.isEmpty, detail.year != "0" { parts.append(detail.year) }
            if !detail.area.isEmpty { parts.append(detail.area) }
        }
        if parts.isEmpty { parts.append(site.name) }
        return parts.joined(separator: " · ")
    }

    private var canPlay: Bool {
        guard let detail = detail else { return false }
        return !detail.playGroups.isEmpty
    }

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .top) {
            Dark.bg.ignoresSafeArea()
            backdrop

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    headerBlock
                    actionRow
                    statusSection
                    episodesSection
                    infoSection
                    Color.clear.frame(height: 44)
                }
            }

            topBar
        }
        .toolbar(.hidden, for: .navigationBar)
        .preferredColorScheme(.dark)
        .task {
            if detail == nil { await loadDetail() }
        }
        .sheet(item: $sheet) { item in
            switch item {
            case .parse(let target): parseSheet(target)
            case .follow: followSheet
            case .episodes: episodeSheet
            }
        }
        .fullScreenCover(isPresented: $showSearch) {
            SearchView(initialQuery: shownVod.name, onClose: { showSearch = false })
        }
        .fullScreenCover(item: $webRequest) { request in
            WebPlayerView(
                request: request,
                onFound: { found in handleSniffed(found) },
                onClose: { webRequest = nil }
            )
        }
        .fullScreenCover(item: $playerRequest) { request in
            PlayerView(request: request, queue: playerQueue)
        }
        .overlay {
            if busy {
                ZStack {
                    Color.black.opacity(0.45).ignoresSafeArea()
                    ProgressView().tint(.white).scaleEffect(1.2)
                }
            }
        }
        .alert(item: $alert) { item in
            Alert(title: Text("提示"), message: Text(item.text), dismissButton: .default(Text("好")))
        }
    }

    // MARK: - 背景与顶栏

    private var backdrop: some View {
        Group {
            if shownVod.pic.lowercased().hasPrefix("http"), let link = HTTP.makeURL(shownVod.pic) {
                AsyncImage(url: link) { phase in
                    if case .success(let image) = phase {
                        image.resizable().scaledToFill()
                    } else {
                        LinearGradient(colors: [Color(hex: 0x1B2233), Dark.bg], startPoint: .top, endPoint: .bottom)
                    }
                }
            } else {
                LinearGradient(colors: [Color(hex: 0x1B2233), Dark.bg], startPoint: .top, endPoint: .bottom)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 400)
        .clipped()
        .blur(radius: 46)
        .opacity(0.55)
        .mask(
            LinearGradient(
                colors: [Color.black, Color.black.opacity(0.45), Color.clear],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .ignoresSafeArea(edges: .top)
        .allowsHitTesting(false)
    }

    private var topBar: some View {
        HStack {
            DetailTopButton(icon: "chevron.left") { dismiss() }
            Spacer()
            DetailTopButton(icon: "arrow.left.arrow.right") { showSearch = true }
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
    }

    // MARK: - 头部：海报 + 信息

    private var headerBlock: some View {
        HStack(alignment: .top, spacing: 14) {
            posterView
            VStack(alignment: .leading, spacing: 9) {
                lineBadge
                Text(shownVod.name)
                    .font(.system(size: 25, weight: .heavy))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitleText)
                    .font(.system(size: 13))
                    .foregroundColor(Dark.sub)
                    .lineLimit(2)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.top, 52)
    }

    private var posterView: some View {
        Color.clear
            .frame(width: 112, height: 158)
            .overlay(RemoteImage(url: shownVod.pic))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.white.opacity(0.10), lineWidth: 0.8))
            .shadow(color: Color.black.opacity(0.55), radius: 14, y: 8)
    }

    @ViewBuilder
    private var lineBadge: some View {
        if flagTitles.count > 1 {
            Menu {
                ForEach(Array(flagTitles.enumerated()), id: \.offset) { entry in
                    Button {
                        sourceIndex = entry.offset
                        reversedOrder = false
                    } label: {
                        if entry.offset == safeSourceIndex {
                            Label(entry.element, systemImage: "checkmark")
                        } else {
                            Text(entry.element)
                        }
                    }
                }
            } label: {
                badgeLabel(text: currentFlagTitle, interactive: true)
            }
        } else {
            badgeLabel(text: currentFlagTitle, interactive: false)
        }
    }

    private func badgeLabel(text: String, interactive: Bool) -> some View {
        HStack(spacing: 5) {
            Circle().fill(Dark.tagText).frame(width: 6, height: 6)
            Text(text)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Dark.tagText)
                .lineLimit(1)
            if interactive {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Dark.tagText)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(Dark.tagBg))
        .overlay(Capsule().strokeBorder(Dark.tagText.opacity(0.22), lineWidth: 0.8))
    }

    // MARK: - 播放 / 收藏 / 追剧 / 刷新

    private var actionRow: some View {
        HStack(spacing: 10) {
            Button {
                primaryPlay()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "play.fill").font(.system(size: 15, weight: .bold))
                    Text(history == nil ? "立即播放" : "继续播放").font(.system(size: 17, weight: .semibold))
                }
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(Capsule().fill(Color.white))
            }
            .buttonStyle(.plain)
            .disabled(!canPlay)
            .opacity(canPlay ? 1 : 0.5)

            DetailCircleButton(icon: isFavorite ? "heart.fill" : "heart", active: isFavorite, activeColor: Dark.heart) {
                toggleFavorite()
            }
            DetailCircleButton(
                icon: followed ? "calendar.badge.checkmark" : "calendar.badge.plus",
                active: followed,
                activeColor: Dark.tagText
            ) {
                sheet = .follow
            }
            DetailCircleButton(icon: "arrow.clockwise") {
                Task { await loadDetail() }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 22)
    }

    // MARK: - 加载 / 错误状态

    @ViewBuilder
    private var statusSection: some View {
        if detail == nil {
            if let errorText = errorText {
                VStack(spacing: 12) {
                    Text(errorText)
                        .font(.system(size: 13))
                        .foregroundColor(.orange.opacity(0.95))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    Button {
                        Task { await loadDetail() }
                    } label: {
                        Text("重试")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 26)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(Color.white))
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 56)
            } else {
                VStack(spacing: 10) {
                    ProgressView().tint(.white)
                    Text(loading ? "加载详情…" : "暂无内容")
                        .font(.system(size: 13))
                        .foregroundColor(Dark.sub)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 64)
            }
        }
    }

    // MARK: - 选集

    @ViewBuilder
    private var episodesSection: some View {
        if let detail = detail {
            if detail.playGroups.isEmpty {
                Text("暂无播放地址（该站点可能需要网页端解析或登录后观看）")
                    .font(.system(size: 13))
                    .foregroundColor(Dark.sub)
                    .padding(.horizontal, 16)
                    .padding(.top, 28)
            } else {
                let episodes = orderedEpisodes(detail.playGroups[safeSourceIndex])
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Dark.star)
                        Text("选集")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        Text("共 \(episodes.count) 集")
                            .font(.system(size: 13))
                            .foregroundColor(Dark.sub)
                        Spacer(minLength: 6)

                        Button {
                            reversedOrder.toggle()
                        } label: {
                            Image(systemName: "arrow.up.arrow.down")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(reversedOrder ? Dark.tagText : .white.opacity(0.75))
                                .frame(width: 32, height: 32)
                                .background(Circle().fill(Color.white.opacity(0.08)))
                        }
                        .buttonStyle(.plain)

                        Button {
                            sheet = .episodes
                        } label: {
                            HStack(spacing: 4) {
                                Text("全部选集").font(.system(size: 13, weight: .semibold))
                                Image(systemName: "chevron.right").font(.system(size: 10, weight: .bold))
                            }
                            .foregroundColor(Dark.tagText)
                            .padding(.horizontal, 12)
                            .frame(height: 32)
                            .background(Capsule().fill(Dark.tagBg))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                        ForEach(Array(episodes.enumerated()), id: \.offset) { entry in
                            Button {
                                let index = self.actualEpisodeIndex(entry.offset, count: episodes.count)
                                self.playEpisode(
                                    entry.element,
                                    source: self.safeSourceIndex,
                                    index: index,
                                    resumeFrom: self.resumeFrom(for: entry.element, source: self.safeSourceIndex, index: index)
                                )
                            } label: {
                                EpisodeTile(
                                    title: entry.element.name,
                                    highlighted: self.currentEpisodeIndex(episodes.count, source: self.safeSourceIndex) == self.actualEpisodeIndex(entry.offset, count: episodes.count)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.top, 26)
            }
        }
    }

    // MARK: - 简介 / 演职员

    @ViewBuilder
    private var infoSection: some View {
        if let detail = detail {
            VStack(alignment: .leading, spacing: 16) {
                if !detail.director.isEmpty || !detail.actor.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        if !detail.director.isEmpty {
                            metaRow("导演", detail.director)
                        }
                        if !detail.actor.isEmpty {
                            metaRow("主演", detail.actor)
                        }
                    }
                }
                if !detail.content.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("简介")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                        Text(detail.content)
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.72))
                            .lineLimit(expanded ? nil : 4)
                            .lineSpacing(3)
                        if detail.content.count > 90 {
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
                            } label: {
                                Text(expanded ? "收起" : "展开全部")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Dark.tagText)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 28)
        }
    }

    private func metaRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(Dark.faint)
            Text(value)
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.72))
                .lineLimit(2)
        }
    }

    // MARK: - 选集辅助

    private func orderedEpisodes(_ list: [Episode]) -> [Episode] {
        reversedOrder ? Array(list.reversed()) : list
    }

    /// 页面显示顺序里的第 position 个，在原始播放列表里的下标（倒序时换算回来）。
    private func actualEpisodeIndex(_ position: Int, count: Int) -> Int {
        reversedOrder ? max(0, count - 1 - position) : position
    }

    private func currentEpisodeIndex(_ count: Int, source: Int) -> Int {
        guard let h = history, h.sourceIndex == source, !reversedOrder else { return -1 }
        return (h.episodeIndex >= 0 && h.episodeIndex < count) ? h.episodeIndex : -1
    }

    private func resumeFrom(for episode: Episode, source: Int, index: Int) -> Double? {
        guard let h = history, h.sourceIndex == source else { return nil }
        let same = h.episodeName == episode.name || h.episodeIndex == index
        guard same, h.position > 5 else { return nil }
        return h.position
    }

    @MainActor
    private func primaryPlay() {
        guard let detail = detail, !detail.playGroups.isEmpty else { return }
        if let history = history {
            resume(history)
            return
        }
        let source = safeSourceIndex
        let episodes = detail.playGroups[source]
        guard let first = episodes.first else { return }
        playEpisode(first, source: source, index: 0, resumeFrom: nil)
    }

    // MARK: - 追剧面板

    private var followSheet: some View {
        FollowEditorSheet(
            name: shownVod.name,
            initialDays: followItem?.updateDays ?? [defaultWeekday()],
            initialHour: followItem?.updateHour ?? 21,
            followed: followed,
            onCancel: { sheet = nil },
            onRemove: {
                if let item = followItem { store.removeFollow(id: item.id) }
                sheet = nil
            },
            onSave: { days, hour in
                let vod = Vod(
                    id: vodID,
                    name: shownVod.name,
                    pic: shownVod.pic,
                    remarks: shownVod.remarks,
                    typeName: shownVod.typeName,
                    year: shownVod.year
                )
                store.saveFollow(configID: configID, site: site, vod: vod, days: days, hour: hour)
                sheet = nil
            }
        )
        .presentationDetents([.height(420)])
        .presentationDragIndicator(.visible)
    }

    private func defaultWeekday() -> Int {
        let weekday = Calendar.current.component(.weekday, from: Date())
        return weekday == 1 ? 7 : weekday - 1
    }

    // MARK: - 全部选集面板

    private var episodeSheet: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                if let detail = detail {
                    let episodes = orderedEpisodes(detail.playGroups[safeSourceIndex])
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                        ForEach(Array(episodes.enumerated()), id: \.offset) { entry in
                            Button {
                                sheet = nil
                                let source = safeSourceIndex
                                let episode = entry.element
                                let index = actualEpisodeIndex(entry.offset, count: episodes.count)
                                let resume = resumeFrom(for: episode, source: source, index: index)
                                Task { @MainActor in
                                    try? await Task.sleep(nanoseconds: 300_000_000)
                                    self.playEpisode(episode, source: source, index: index, resumeFrom: resume)
                                }
                            } label: {
                                EpisodeTile(
                                    title: entry.element.name,
                                    highlighted: currentEpisodeIndex(episodes.count, source: safeSourceIndex) == actualEpisodeIndex(entry.offset, count: episodes.count)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            }
            .background(Dark.bg.ignoresSafeArea())
            .navigationTitle("全部选集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { sheet = nil }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .preferredColorScheme(.dark)
    }

    // MARK: - 收藏 / 历史

    @MainActor
    private func toggleFavorite() {
        let vod = Vod(id: vodID, name: shownVod.name, pic: shownVod.pic, remarks: shownVod.remarks, typeName: shownVod.typeName, year: shownVod.year)
        store.toggleFavorite(configID: configID, siteKey: site.key, vod: vod)
    }

    @MainActor
    private func resume(_ item: HistoryItem) {
        guard let detail = detail, !detail.playGroups.isEmpty else { return }
        let source = min(max(item.sourceIndex, 0), detail.playGroups.count - 1)
        let episodes = detail.playGroups[source]
        let index = episodes.firstIndex(where: { $0.name == item.episodeName }) ?? min(max(item.episodeIndex, 0), episodes.count - 1)
        sourceIndex = source
        reversedOrder = false
        playEpisode(episodes[index], source: source, index: index, resumeFrom: item.position > 5 ? item.position : nil)
    }

    // MARK: - 播放流程

    @MainActor
    private func playEpisode(_ episode: Episode, source: Int, index: Int, resumeFrom: Double?) {
        guard let detail = detail,
              let context = context,
              let engine = engine,
              source < detail.playGroups.count,
              source < detail.playFlags.count else {
            alert = AlertMessage(text: "该站点暂不支持直接播放")
            return
        }
        let flag = detail.playFlags[source]
        pending = PendingPlay(ep: episode, src: source, idx: index)
        pendingResume = resumeFrom
        busy = true
        Diag.stage("resolve")
        Diag.log("resolve start: site=\(site.key) flag=\(flag) ep=\(episode.name) mem=\(Int(Diag.memoryFootprintMB()))MB")
        Task { @MainActor in
            defer { busy = false }
            do {
                let result = try await engine.play(context, flag: flag, id: episode.url)
                Diag.stage("resolve-done")
                Diag.log("resolve done: url=\(result.url.isEmpty ? "empty" : Diag.shortURL(result.url)) parse=\(result.parse) headers=\(result.headers.count) mem=\(Int(Diag.memoryFootprintMB()))MB")
                if result.url.isEmpty {
                    alert = AlertMessage(text: "该线路暂时无法解析出播放地址，请切换其他线路或站点")
                    return
                }
                // 本机回环代理（Python 网盘蜘蛛返回的 127.0.0.1 流）按直链直接播放，不进解析 / 网页嗅探
                let needsParse = result.parse || (!PlayURL.isDirect(result.url) && !PlayURL.isLoopbackProxy(result.url))
                if needsParse {
                    if let parses = config?.parses, !parses.isEmpty {
                        sheet = .parse(ParseTarget(url: result.url, flag: flag, episodeName: episode.name, sourceIndex: source, episodeIndex: index))
                    } else {
                        openWeb(url: result.url)
                    }
                } else {
                    startPlayer(url: result.url, ep: episode, src: source, idx: index, resumeFrom: resumeFrom, headers: result.headers)
                }
            } catch {
                Diag.stage("resolve-failed")
                Diag.log("resolve failed: \(error.localizedDescription)")
                alert = AlertMessage(text: "播放失败：\(error.localizedDescription)")
            }
        }
    }

    @MainActor
    private func startPlayer(url: String, ep: Episode, src: Int, idx: Int, resumeFrom: Double?, headers: [String: String] = [:]) {
        let vod = shownVod
        playerQueue = makeQueue(source: src, start: idx)
        playerRequest = PlayRequest(
            url: url,
            title: vod.name,
            episodeName: ep.name,
            configID: configID,
            siteKey: site.key,
            siteName: site.name,
            vodID: vodID,
            vodName: vod.name,
            pic: vod.pic,
            sourceIndex: src,
            episodeIndex: idx,
            resumeFrom: resumeFrom,
            headers: headers
        )
    }

    /// 给播放器准备「当前线路的全部剧集 + 解析闭包」，让播放页里可以直接切集 / 自动下一集。
    private func makeQueue(source: Int, start: Int) -> PlayerQueue? {
        guard let detail = detail, let context = context, let engine = engine,
              source < detail.playGroups.count, source < detail.playFlags.count else { return nil }
        let flag = detail.playFlags[source]
        let list = detail.playGroups[source]
        return PlayerQueue(episodes: list, startIndex: start, resolve: { episode in
            try? await engine.play(context, flag: flag, id: episode.url)
        })
    }

    @MainActor
    private func openWeb(url: String) {
        // 本机回环代理流（Python 网盘蜘蛛的 127.0.0.1 代理）直接交给原生播放器，
        // 绝不进 WKWebView：4K 流在网页里解码会吃光内存被系统杀掉（表现为无崩溃日志的闪退）
        if PlayURL.isLoopbackProxy(url), let pending = pending {
            startPlayer(url: url, ep: pending.ep, src: pending.src, idx: pending.idx, resumeFrom: pendingResume)
            return
        }
        let title = shownVod.name
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 350_000_000)
            self.webRequest = WebRequest(url: url, title: title)
        }
    }

    @MainActor
    private func handleSniffed(_ found: String) {
        guard let pending = pending else { return }
        webRequest = nil
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            self.startPlayer(url: found, ep: pending.ep, src: pending.src, idx: pending.idx, resumeFrom: self.pendingResume)
        }
    }

    // MARK: - 解析选择

    private func parseSheet(_ target: ParseTarget) -> some View {
        let parses = config?.parses ?? []
        return NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("通用")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Palette.secondary)
                        .padding(.horizontal, 4)

                    Button {
                        sheet = nil
                        openWeb(url: target.url)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "safari").foregroundColor(Palette.accent)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("网页嗅探播放").font(.system(size: 15, weight: .medium)).foregroundColor(Palette.text)
                                Text("直接打开原始页面，自动捕获 m3u8 / mp4 地址").font(.system(size: 11)).foregroundColor(Palette.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundColor(Palette.tertiary)
                        }
                        .padding(14)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .cardStyle(radius: 18)

                    if !parses.isEmpty {
                        Text("解析线路（\(parses.count)）")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Palette.secondary)
                            .padding(.horizontal, 4)
                            .padding(.top, 4)

                        VStack(spacing: 0) {
                            ForEach(Array(parses.enumerated()), id: \.element.id) { entry in
                                Button {
                                    sheet = nil
                                    pickParse(entry.element, target: target)
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: "link").foregroundColor(Palette.accent)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(entry.element.name).font(.system(size: 15, weight: .medium)).foregroundColor(Palette.text)
                                            Text(parseTypeLabel(entry.element.type)).font(.system(size: 11)).foregroundColor(Palette.secondary)
                                        }
                                        Spacer()
                                        if !preferredParse.isEmpty, entry.element.name == preferredParse {
                                            Text("默认").font(.system(size: 11, weight: .semibold)).foregroundColor(Palette.accent)
                                        }
                                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundColor(Palette.tertiary)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 12)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                if entry.offset < parses.count - 1 {
                                    Divider().padding(.leading, 44)
                                }
                            }
                        }
                        .cardStyle(radius: 18)

                        Text("解析线路来自当前配置。线路可用性会随时变化，一个不行就换一个；type 1 接口会先尝试直接取直链，失败则回退到网页嗅探。")
                            .font(.system(size: 11))
                            .foregroundColor(Palette.tertiary)
                            .padding(.horizontal, 4)
                    }
                }
                .padding(16)
            }
            .background(Palette.bg.ignoresSafeArea())
            .navigationTitle("选择解析方式")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { sheet = nil }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .preferredColorScheme(.dark)
    }

    private func parseTypeLabel(_ type: Int) -> String {
        switch type {
        case 0: return "网页解析 · type 0"
        case 1: return "JSON 接口解析 · type 1"
        case 2: return "type 2"
        case 4: return "网页嗅探 · type 4"
        default: return "type \(type)"
        }
    }

    @MainActor
    private func pickParse(_ parse: Parse, target: ParseTarget) {
        preferredParse = parse.name
        guard let pending = pending else { return }
        if parse.type == 1 {
            busy = true
            Task { @MainActor in
                let resolved = await ParseResolver.resolveJSONParse(parse: parse, target: target.url)
                busy = false
                if let resolved = resolved {
                    startPlayer(url: resolved, ep: pending.ep, src: pending.src, idx: pending.idx, resumeFrom: pendingResume)
                } else {
                    openWeb(url: ParseResolver.parseURL(parse: parse, target: target.url))
                }
            }
        } else {
            openWeb(url: ParseResolver.parseURL(parse: parse, target: target.url))
        }
    }

    // MARK: - 详情加载

    @MainActor
    private func loadDetail() async {
        guard let context = context, let engine = engine else {
            loading = false
            errorText = site.unsupportedReason ?? "配置尚未加载完成，请返回首页重试"
            return
        }
        loading = true
        errorText = nil
        do {
            let loaded = try await engine.detail(context, id: vodID)
            if Task.isCancelled { return }
            detail = loaded
            if sourceIndex >= loaded.playGroups.count { sourceIndex = 0 }
            loading = false
            if autoResume, !didAutoResume {
                didAutoResume = true
                if let history = history {
                    resume(history)
                }
            }
        } catch {
            if Task.isCancelled { return }
            loading = false
            errorText = error.localizedDescription
        }
    }
}

// MARK: - 详情页小控件

private struct DetailTopButton: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(
                    Circle().strokeBorder(
                        LinearGradient(colors: [Color.white.opacity(0.55), Color.white.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 0.9
                    )
                )
                .shadow(color: Color.black.opacity(0.25), radius: 8, y: 3)
        }
        .buttonStyle(.plain)
    }
}

private struct DetailCircleButton: View {
    let icon: String
    var active: Bool = false
    var activeColor: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(active ? activeColor : .white)
                .frame(width: 54, height: 54)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(
                    Circle().strokeBorder(
                        LinearGradient(colors: [Color.white.opacity(0.45), Color.white.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 0.9
                    )
                )
                .shadow(color: Color.black.opacity(0.22), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
    }
}
