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

    @State private var detail: VodDetail?
    @State private var loading = true
    @State private var errorText: String?
    @State private var sourceIndex = 0
    @State private var expanded = false
    @State private var busy = false
    @State private var playerRequest: PlayRequest?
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

    private var scoreText: String {
        guard let score = detail?.score.trimmingCharacters(in: .whitespaces), !score.isEmpty, score != "0", score != "0.0" else { return "" }
        return score
    }

    private var metaLineText: String {
        var parts: [String] = []
        if !shownVod.remarks.isEmpty, ratingOf(shownVod.remarks) == nil { parts.append(shownVod.remarks) }
        if let detail = detail {
            if !detail.year.isEmpty, detail.year != "0" { parts.append(detail.year) }
            if !detail.area.isEmpty { parts.append(detail.area) }
        }
        return parts.joined(separator: " · ")
    }

    private var genreText: String {
        let type = detail?.vod.typeName ?? shownVod.typeName
        return type
    }

    private var canPlay: Bool {
        guard let detail = detail else { return false }
        return !detail.playGroups.isEmpty
    }

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .top) {
            Palette.bg.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    heroSection
                    bodySection
                    Color.clear.frame(height: 36)
                }
            }
            .ignoresSafeArea(edges: .top)
            topButtons
        }
        .toolbar(.hidden, for: .navigationBar)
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
            PlayerView(request: request)
        }
        .overlay {
            if busy {
                ZStack {
                    Color.black.opacity(0.35).ignoresSafeArea()
                    ProgressView().tint(.white).scaleEffect(1.2)
                }
            }
        }
        .alert(item: $alert) { item in
            Alert(title: Text("提示"), message: Text(item.text), dismissButton: .default(Text("好")))
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        ZStack(alignment: .bottom) {
            Group {
                if !shownVod.pic.isEmpty {
                    RemoteImage(url: shownVod.pic)
                        .frame(maxWidth: .infinity)
                        .frame(height: 470)
                        .clipped()
                } else {
                    LinearGradient(colors: [Palette.cardHi, Palette.bg], startPoint: .top, endPoint: .bottom)
                        .frame(height: 470)
                }
            }
            LinearGradient(
                stops: [
                    .init(color: Color.black.opacity(0.38), location: 0.0),
                    .init(color: Color.black.opacity(0.0), location: 0.32),
                    .init(color: Palette.bg.opacity(0.0), location: 0.52),
                    .init(color: Palette.bg.opacity(0.94), location: 0.86),
                    .init(color: Palette.bg, location: 1.0),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 470)

            VStack(spacing: 7) {
                if !scoreText.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill").font(.system(size: 12)).foregroundColor(.yellow)
                        Text(scoreText).font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                    }
                    .shadow(color: Color.black.opacity(0.45), radius: 6, y: 2)
                }
                Text(shownVod.name)
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 24)
                    .shadow(color: Color.black.opacity(0.45), radius: 12, y: 4)
                if !metaLineText.isEmpty {
                    Text(metaLineText)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(1)
                        .padding(.horizontal, 24)
                        .shadow(color: Color.black.opacity(0.45), radius: 6, y: 2)
                }
                if !genreText.isEmpty {
                    Text(genreText)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.82))
                        .lineLimit(1)
                        .padding(.horizontal, 24)
                        .shadow(color: Color.black.opacity(0.4), radius: 6, y: 2)
                }
                playButton
                    .padding(.top, 8)
                actionRow
                    .padding(.top, 8)
            }
            .padding(.bottom, 12)
        }
        .frame(height: 470, alignment: .bottom)
    }

    private var playButton: some View {
        Button {
            primaryPlay()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "play.fill").font(.system(size: 13, weight: .bold))
                Text(history == nil ? "播放" : "继续播放").font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(.black)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Capsule().fill(Color.white))
            .shadow(color: Color.black.opacity(0.18), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 30)
        .disabled(!canPlay)
        .opacity(canPlay ? 1 : 0.55)
    }

    private var actionRow: some View {
        HStack(spacing: 26) {
            CircleActionButton(
                icon: followed ? "calendar.badge.checkmark" : "calendar.badge.plus",
                title: followed ? "已追剧" : "追剧",
                active: followed
            ) { sheet = .follow }
            CircleActionButton(
                icon: isFavorite ? "heart.fill" : "heart",
                title: isFavorite ? "已收藏" : "收藏",
                active: isFavorite
            ) { toggleFavorite() }
            CircleActionButton(icon: "arrow.left.arrow.right", title: "换源") { showSearch = true }
            CircleActionButton(icon: "arrow.clockwise", title: "刷新") { Task { await loadDetail() } }
        }
    }

    private var topButtons: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Palette.text)
                    .frame(width: 44, height: 44)
                    .glassCapsule()
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                showSearch = true
            } label: {
                HStack(spacing: 5) {
                    Text("换源").font(.system(size: 15, weight: .semibold)).foregroundColor(Palette.text)
                    Image(systemName: "chevron.down").font(.system(size: 11, weight: .semibold)).foregroundColor(Palette.secondary)
                }
                .padding(.horizontal, 16)
                .frame(height: 44)
                .glassCapsule()
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
    }

    // MARK: - 内容区

    @ViewBuilder
    private var bodySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if loading, detail == nil {
                HStack {
                    Spacer()
                    ProgressView("加载详情…").tint(Palette.accent)
                    Spacer()
                }
                .padding(.vertical, 18)
            }
            if let errorText = errorText, detail == nil {
                VStack(spacing: 10) {
                    Text(errorText)
                        .font(.footnote)
                        .foregroundColor(Palette.danger)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    Button {
                        Task { await loadDetail() }
                    } label: {
                        Text("重试")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(Palette.accent))
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            }
            if let detail = detail {
                if !detail.director.isEmpty || !detail.actor.isEmpty {
                    infoBlock(detail)
                }
                if !detail.content.isEmpty {
                    contentBlock(detail.content)
                }
                episodesBlock(detail)
            }
        }
        .padding(.top, 8)
    }

    private func infoBlock(_ detail: VodDetail) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            if !detail.director.isEmpty {
                HStack(alignment: .top, spacing: 8) {
                    Text("导演").font(.system(size: 13)).foregroundColor(Palette.tertiary)
                    Text(detail.director).font(.system(size: 13)).foregroundColor(Palette.secondary).lineLimit(2)
                }
            }
            if !detail.actor.isEmpty {
                HStack(alignment: .top, spacing: 8) {
                    Text("主演").font(.system(size: 13)).foregroundColor(Palette.tertiary)
                    Text(detail.actor).font(.system(size: 13)).foregroundColor(Palette.secondary).lineLimit(2)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private func contentBlock(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(Palette.text.opacity(0.86))
                .lineLimit(expanded ? nil : 3)
                .lineSpacing(3)
            if text.count > 70 {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
                } label: {
                    Text(expanded ? "收起" : "展开全部")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Palette.accent)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private func episodesBlock(_ detail: VodDetail) -> some View {
        if detail.playGroups.isEmpty {
            Text("暂无播放地址（该站点可能需要网页端解析或登录后观看）")
                .font(.footnote)
                .foregroundColor(Palette.secondary)
                .padding(.horizontal, 16)
        } else {
            let safeSource = sourceIndex < detail.playGroups.count ? sourceIndex : 0
            let episodes = orderedEpisodes(detail.playGroups[safeSource])
            VStack(alignment: .leading, spacing: 14) {
                episodeHeader(detail, safeSource: safeSource)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(episodes.enumerated()), id: \.offset) { entry in
                            Button {
                                playEpisode(entry.element, source: safeSource, index: entry.offset, resumeFrom: resumeFrom(for: entry.element, source: safeSource, index: entry.offset))
                            } label: {
                                episodeCircle(entry.offset, count: episodes.count, source: safeSource)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 14) {
                    ForEach(Array(episodes.enumerated()), id: \.offset) { entry in
                        Button {
                            playEpisode(entry.element, source: safeSource, index: entry.offset, resumeFrom: resumeFrom(for: entry.element, source: safeSource, index: entry.offset))
                        } label: {
                            EpisodeCard(
                                vodPic: shownVod.pic,
                                index: entry.offset + 1,
                                name: entry.element.name,
                                highlight: currentEpisodeIndex(episodes.count, source: safeSource) == entry.offset
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func episodeHeader(_ detail: VodDetail, safeSource: Int) -> some View {
        HStack(spacing: 14) {
            Menu {
                ForEach(Array(detail.playFlags.enumerated()), id: \.offset) { entry in
                    Button {
                        sourceIndex = entry.offset
                        reversedOrder = false
                    } label: {
                        if entry.offset == safeSource {
                            Label(entry.element, systemImage: "checkmark")
                        } else {
                            Text(entry.element)
                        }
                    }
                }
            } label: {
                HStack(spacing: 5) {
                    Text(currentFlag(detail, safeSource))
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(Palette.text)
                        .lineLimit(1)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Palette.secondary)
                }
            }

            Spacer(minLength: 4)

            Button {
                reversedOrder.toggle()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: reversedOrder ? "arrow.up" : "arrow.down").font(.system(size: 11, weight: .semibold))
                    Text(reversedOrder ? "正序" : "倒序").font(.system(size: 13))
                }
                .foregroundColor(Palette.secondary)
            }
            .buttonStyle(.plain)

            Button {
                sheet = .episodes
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "square.grid.2x2").font(.system(size: 11, weight: .semibold))
                    Text("全部").font(.system(size: 13))
                }
                .foregroundColor(Palette.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
    }

    private func episodeCircle(_ index: Int, count: Int, source: Int) -> some View {
        let active = currentEpisodeIndex(count, source: source) == index
        return Text("\(index + 1)")
            .font(.system(size: 15, weight: active ? .bold : .medium))
            .foregroundColor(active ? .white : Palette.text)
            .frame(width: 38, height: 38)
            .background(Circle().fill(active ? Palette.accent : Palette.card))
            .overlay(Circle().strokeBorder(active ? Color.clear : Palette.stroke.opacity(0.7), lineWidth: 0.8))
    }

    // MARK: - 选集辅助

    private func orderedEpisodes(_ list: [Episode]) -> [Episode] {
        reversedOrder ? Array(list.reversed()) : list
    }

    private func currentFlag(_ detail: VodDetail, _ index: Int) -> String {
        index < detail.playFlags.count ? detail.playFlags[index] : "线路 \(index + 1)"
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
        let safeSource = min(max(sourceIndex, 0), detail.playGroups.count - 1)
        let episodes = detail.playGroups[safeSource]
        guard let first = episodes.first else { return }
        playEpisode(first, source: safeSource, index: 0, resumeFrom: nil)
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
                    let safeSource = sourceIndex < detail.playGroups.count ? sourceIndex : 0
                    let episodes = orderedEpisodes(detail.playGroups[safeSource])
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 8)], spacing: 8) {
                        ForEach(Array(episodes.enumerated()), id: \.offset) { entry in
                            Button {
                                sheet = nil
                                let source = safeSource
                                let episode = entry.element
                                let index = entry.offset
                                let resume = resumeFrom(for: episode, source: source, index: index)
                                Task { @MainActor in
                                    try? await Task.sleep(nanoseconds: 300_000_000)
                                    self.playEpisode(episode, source: source, index: index, resumeFrom: resume)
                                }
                            } label: {
                                Text(entry.element.name)
                                    .font(.system(size: 13, weight: .medium))
                                    .lineLimit(1)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 6)
                                    .frame(maxWidth: .infinity)
                                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.card))
                                    .foregroundColor(Palette.text)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            }
            .background(Palette.bg.ignoresSafeArea())
            .navigationTitle("全部选集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { sheet = nil }
                }
            }
        }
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
        Task { @MainActor in
            defer { busy = false }
            do {
                let result = try await engine.play(context, flag: flag, id: episode.url)
                if result.url.isEmpty {
                    alert = AlertMessage(text: "该线路暂时无法解析出播放地址，请切换其他线路或站点")
                    return
                }
                if result.parse || !PlayURL.isDirect(result.url) {
                    if let parses = config?.parses, !parses.isEmpty {
                        sheet = .parse(ParseTarget(url: result.url, flag: flag, episodeName: episode.name, sourceIndex: source, episodeIndex: index))
                    } else {
                        openWeb(url: result.url)
                    }
                } else {
                    startPlayer(url: result.url, ep: episode, src: source, idx: index, resumeFrom: resumeFrom, headers: result.headers)
                }
            } catch {
                alert = AlertMessage(text: "播放失败：\(error.localizedDescription)")
            }
        }
    }

    @MainActor
    private func startPlayer(url: String, ep: Episode, src: Int, idx: Int, resumeFrom: Double?, headers: [String: String] = [:]) {
        let vod = shownVod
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

    @MainActor
    private func openWeb(url: String) {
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
                                let parse = entry.element
                                Button {
                                    sheet = nil
                                    pickParse(parse, target: target)
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: "link").foregroundColor(Palette.accent)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(parse.name).font(.system(size: 15, weight: .medium)).foregroundColor(Palette.text)
                                            Text(parseTypeLabel(parse.type)).font(.system(size: 11)).foregroundColor(Palette.secondary)
                                        }
                                        Spacer()
                                        if !preferredParse.isEmpty, parse.name == preferredParse {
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

// MARK: - 剧集卡片

struct EpisodeCard: View {
    let vodPic: String
    let index: Int
    let name: String
    var highlight: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            ZStack(alignment: .bottomLeading) {
                Color.clear
                    .aspectRatio(16.0 / 9.0, contentMode: .fit)
                    .overlay(RemoteImage(url: vodPic))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                LinearGradient(
                    colors: [Color.black.opacity(0.0), Color.black.opacity(0.55)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                HStack(spacing: 4) {
                    Image(systemName: "play.circle.fill").font(.system(size: 14))
                    Text(String(format: "E%02d", index)).font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(8)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(highlight ? Palette.accent : Color.clear, lineWidth: 2)
            )
            Text(name)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(highlight ? Palette.accent : Palette.text)
                .lineLimit(1)
            Text("第 \(index) 集 · 点击播放")
                .font(.system(size: 11))
                .foregroundColor(Palette.tertiary)
                .lineLimit(1)
        }
    }
}
