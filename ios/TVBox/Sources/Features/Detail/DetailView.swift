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
    @AppStorage("preferredParse") private var preferredParse = ""

    let configID: UUID
    let site: Site
    let vodID: String
    var preset: Vod? = nil

    @State private var detail: VodDetail?
    @State private var loading = true
    @State private var errorText: String?
    @State private var sourceIndex = 0
    @State private var expanded = false
    @State private var busy = false
    @State private var playerRequest: PlayRequest?
    @State private var webRequest: WebRequest?
    @State private var parseTarget: ParseTarget?
    @State private var pending: PendingPlay?
    @State private var pendingResume: Double?
    @State private var alert: AlertMessage?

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

    private var history: HistoryItem? {
        store.historyItem(configID: configID, siteKey: site.key, vodID: vodID)
    }

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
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
                            Button("重试") { Task { await loadDetail() } }
                                .buttonStyle(.borderedProminent)
                                .tint(Palette.accent)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    }
                    if let detail = detail {
                        if !detail.content.isEmpty { contentBlock(detail.content) }
                        episodesBlock(detail)
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle(shownVod.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if detail == nil { await loadDetail() }
        }
        .sheet(item: $parseTarget) { target in
            parseSheet(target)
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
                    Color.black.opacity(0.45).ignoresSafeArea()
                    ProgressView().tint(.white).scaleEffect(1.2)
                }
            }
        }
        .alert(item: $alert) { item in
            Alert(title: Text("提示"), message: Text(item.text), dismissButton: .default(Text("好")))
        }
    }

    // MARK: - 头部

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            Color.clear
                .aspectRatio(2.0 / 3.0, contentMode: .fit)
                .frame(width: 112)
                .overlay(RemoteImage(url: shownVod.pic))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 6) {
                Text(shownVod.name)
                    .font(.title3.bold())
                    .foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true)

                if let detail = detail {
                    let meta = metaLine(detail)
                    if !meta.isEmpty {
                        Text(meta)
                            .font(.caption)
                            .foregroundColor(Palette.secondary)
                            .lineLimit(2)
                    }
                    if !detail.director.isEmpty {
                        Text("导演：\(detail.director)")
                            .font(.caption)
                            .foregroundColor(Palette.secondary)
                            .lineLimit(1)
                    }
                    if !detail.actor.isEmpty {
                        Text("主演：\(detail.actor)")
                            .font(.caption)
                            .foregroundColor(Palette.secondary)
                            .lineLimit(2)
                    }
                }

                HStack(spacing: 8) {
                    Button {
                        toggleFavorite()
                    } label: {
                        Label(isFavorite ? "已收藏" : "收藏", systemImage: isFavorite ? "heart.fill" : "heart")
                            .font(.footnote)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Palette.card)
                            .foregroundColor(isFavorite ? Palette.accent : .white)
                            .clipShape(Capsule())
                    }
                    if let history = history {
                        Button {
                            resume(history)
                        } label: {
                            Label("继续 \(history.episodeName)", systemImage: "play.fill")
                                .font(.footnote)
                                .lineLimit(1)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Palette.accent)
                                .foregroundColor(.black)
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.top, 2)

                Text("站点：\(site.name)")
                    .font(.caption2)
                    .foregroundColor(Palette.tertiary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
    }

    private func metaLine(_ detail: VodDetail) -> String {
        var parts: [String] = []
        if !shownVod.remarks.isEmpty { parts.append(shownVod.remarks) }
        if !detail.year.isEmpty, detail.year != "0" { parts.append(detail.year) }
        if !detail.area.isEmpty { parts.append(detail.area) }
        if !detail.vod.typeName.isEmpty { parts.append(detail.vod.typeName) }
        if !detail.score.isEmpty, detail.score != "0", detail.score != "0.0" { parts.append("评分 \(detail.score)") }
        return parts.joined(separator: " · ")
    }

    // MARK: - 简介与剧集

    private func contentBlock(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionHeader(title: "简介")
            Text(text)
                .font(.footnote)
                .foregroundColor(.white.opacity(0.85))
                .lineLimit(expanded ? nil : 4)
                .lineSpacing(3)
            if text.count > 90 {
                Button(expanded ? "收起" : "展开全部") {
                    expanded.toggle()
                }
                .font(.caption)
                .foregroundColor(Palette.accent)
            }
        }
    }

    @ViewBuilder
    private func episodesBlock(_ detail: VodDetail) -> some View {
        if detail.playGroups.isEmpty {
            Text("暂无播放地址（该站点可能需要网页端解析或登录后观看）")
                .font(.footnote)
                .foregroundColor(Palette.secondary)
                .padding(.top, 4)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "选集")
                if detail.playFlags.count > 1 {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(detail.playFlags.enumerated()), id: \.offset) { entry in
                                Button {
                                    sourceIndex = entry.offset
                                } label: {
                                    Chip(title: entry.element, selected: entry.offset == sourceIndex)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                let safeSource = sourceIndex < detail.playGroups.count ? sourceIndex : 0
                let episodes = detail.playGroups[safeSource]
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 8)], spacing: 8) {
                    ForEach(Array(episodes.enumerated()), id: \.offset) { entry in
                        Button {
                            playEpisode(entry.element, source: safeSource, index: entry.offset, resumeFrom: nil)
                        } label: {
                            Text(entry.element.name)
                                .font(.footnote)
                                .lineLimit(1)
                                .padding(.vertical, 9)
                                .padding(.horizontal, 6)
                                .frame(maxWidth: .infinity)
                                .background(Palette.card)
                                .foregroundColor(.white.opacity(0.92))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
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
                        parseTarget = ParseTarget(url: result.url, flag: flag, episodeName: episode.name, sourceIndex: source, episodeIndex: index)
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
        parseTarget = nil
        webRequest = nil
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
        parseTarget = nil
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
            List {
                Section {
                    Button {
                        openWeb(url: target.url)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "safari").foregroundColor(Palette.accent)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("网页嗅探播放").foregroundColor(.white)
                                Text("直接打开原始页面，自动捕获 m3u8 / mp4 地址")
                                    .font(.caption2)
                                    .foregroundColor(Palette.secondary)
                            }
                        }
                    }
                    .listRowBackground(Palette.card)
                } header: {
                    Text("通用")
                }

                if !parses.isEmpty {
                    Section {
                        ForEach(parses) { parse in
                            Button {
                                pickParse(parse, target: target)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(parse.name).foregroundColor(.white)
                                        Text(parseTypeLabel(parse.type))
                                            .font(.caption2)
                                            .foregroundColor(Palette.secondary)
                                    }
                                    Spacer()
                                    if !preferredParse.isEmpty, parse.name == preferredParse {
                                        Text("默认").font(.caption2).foregroundColor(Palette.accent)
                                    }
                                }
                            }
                            .listRowBackground(Palette.card)
                        }
                    } header: {
                        Text("解析线路（\(parses.count)）")
                    } footer: {
                        Text("解析线路来自当前配置。线路可用性会随时变化，一个不行就换一个；type 1 接口会先尝试直接取直链，失败则回退到网页嗅探。")
                            .font(.caption2)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.bg.ignoresSafeArea())
            .navigationTitle("选择解析方式")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { parseTarget = nil }
                }
            }
        }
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
            detail = loaded
            if sourceIndex >= loaded.playGroups.count { sourceIndex = 0 }
            loading = false
        } catch {
            loading = false
            errorText = error.localizedDescription
        }
    }
}
