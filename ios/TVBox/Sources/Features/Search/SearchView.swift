import SwiftUI

/// 搜索相关纯函数（便于逻辑自检）。
enum SearchKit {
    static let historyKey = "search.history"
    static let historyLimit = 12

    static func normalizeKeyword(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 同一站点内按 vod id 去重（保持原有顺序）。
    static func dedupe(_ items: [Vod]) -> [Vod] {
        var seen = Set<String>()
        var output: [Vod] = []
        for item in items where seen.insert(item.id).inserted {
            output.append(item)
        }
        return output
    }

    /// 把关键词写到搜索历史最前（去重、限量）。
    static func historyAfterAppending(_ query: String, to history: [String], limit: Int = historyLimit) -> [String] {
        let keyword = normalizeKeyword(query)
        guard !keyword.isEmpty else { return history }
        var list = history.filter { $0 != keyword }
        list.insert(keyword, at: 0)
        return Array(list.prefix(limit))
    }
}

/// 搜索范围：当前站点（首页选中站点） / 当前配置（当前配置下全部可搜索站点） / 全部配置。
enum SearchScope: String, CaseIterable, Identifiable {
    case site, config, all

    var id: String { rawValue }

    var title: String {
        switch self {
        case .site: return "当前站点"
        case .config: return "当前配置"
        case .all: return "全部配置"
        }
    }

    /// 解析持久化的范围值；新键为空时兼容旧版 `search.scopeAll` 开关。
    static func resolve(raw: String, legacyAll: Bool) -> SearchScope {
        if let scope = SearchScope(rawValue: raw) { return scope }
        return legacyAll ? .all : .config
    }
}

struct SearchSection: Identifiable {
    let id: String
    let siteName: String
    let configID: UUID
    let site: Site
    let items: [Vod]
}

/// 跨站点聚合搜索的单个目标（当前配置的某个站点，或全部配置的某个站点）。
private struct SearchTarget: Sendable {
    let configID: UUID
    let site: Site
    let config: TVBoxConfig
    let configURL: URL
}

/// 聚合搜索页：支持「当前站点 / 当前配置 / 全部配置」范围切换、搜索历史、站点筛选、进度与停止、结果统计。
struct SearchView: View {
    @EnvironmentObject private var store: AppStore
    var initialQuery: String = ""
    var onClose: (() -> Void)? = nil
    @AppStorage("search.scope") private var scopeRaw = ""

    @State private var keyword: String
    @State private var results: [SearchSection] = []
    @State private var searching = false
    @State private var searched = false
    @State private var doneCount = 0
    @State private var failedCount = 0
    @State private var totalCount = 0
    @State private var message: String?
    @State private var didAutoSearch = false
    @State private var history: [String] = []
    @State private var selectedSiteKey: String?
    @State private var elapsed: Double = 0
    @State private var searchTask: Task<Void, Never>?
    @State private var searchToken = UUID()

    init(initialQuery: String = "", onClose: (() -> Void)? = nil) {
        self.initialQuery = initialQuery
        self.onClose = onClose
        _keyword = State(initialValue: initialQuery)
    }

    private var canSearch: Bool {
        !searching && !SearchKit.normalizeKeyword(keyword).isEmpty
    }

    private var scope: SearchScope {
        SearchScope.resolve(raw: scopeRaw, legacyAll: UserDefaults.standard.bool(forKey: "search.scopeAll"))
    }

    private var currentSite: Site? {
        store.resolvedHomeSite()
    }

    private var totalResultCount: Int {
        results.reduce(0) { $0 + $1.items.count }
    }

    private var filteredSections: [SearchSection] {
        guard let key = selectedSiteKey else { return results }
        return results.filter { $0.id == key }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PageBackground()
                VStack(spacing: 0) {
                    topArea
                    content
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .task {
            await prepareOnAppear()
        }
        .onDisappear {
            searchTask?.cancel()
            searchTask = nil
        }
    }

    // MARK: - 顶栏

    private var topArea: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                if let onClose = onClose {
                    Button {
                        onClose()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Palette.text)
                            .frame(width: 42, height: 42)
                            .glassCapsule()
                    }
                    .buttonStyle(.plain)
                }

                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundColor(Palette.secondary)
                    TextField("输入片名，跨站点聚合搜索", text: $keyword)
                        .foregroundColor(Palette.text)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .submitLabel(.search)
                        .onSubmit {
                            startSearch()
                        }
                    if !keyword.isEmpty {
                        Button {
                            keyword = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill").foregroundColor(Palette.tertiary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 44)
                .background { LiquidGlassSurface(shape: Capsule(), strong: false) }
                .overlay(Capsule().strokeBorder(Palette.stroke.opacity(0.6), lineWidth: 0.8))

                if searching {
                    Button("停止") {
                        cancelSearch()
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Palette.danger)
                    .buttonStyle(.plain)
                } else {
                    Button("搜索") {
                        startSearch()
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(canSearch ? Palette.accent : Palette.tertiary)
                    .disabled(!canSearch)
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)

            HStack(spacing: 8) {
                filterChip(title: SearchScope.site.title, selected: scope == .site) {
                    scopeRaw = SearchScope.site.rawValue
                }
                filterChip(title: SearchScope.config.title, selected: scope == .config) {
                    scopeRaw = SearchScope.config.rawValue
                }
                filterChip(title: "全部配置（\(store.entries.count)）", selected: scope == .all) {
                    scopeRaw = SearchScope.all.rawValue
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)

            if scope == .site {
                HStack(spacing: 5) {
                    Image(systemName: "dot.radiowaves.left.and.right")
                    Text(currentSite.map { "仅搜索首页当前站点：\($0.name)" } ?? "当前还没有可用站点")
                        .lineLimit(1)
                }
                .font(.system(size: 11))
                .foregroundColor(Palette.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
            }
        }
        .padding(.bottom, 8)
    }

    // MARK: - 内容

    @ViewBuilder
    private var content: some View {
        if searching, results.isEmpty {
            VStack(spacing: 12) {
                ProgressView().tint(Palette.accent)
                Text("正在搜索 \(doneCount)/\(totalCount) 个站点…")
                    .font(.footnote)
                    .foregroundColor(Palette.secondary)
                Button("停止搜索") { cancelSearch() }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Palette.danger)
                    .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if results.isEmpty {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    if searched {
                        NoteView(
                            icon: "magnifyingglass",
                            title: "没有找到结果",
                            message: message ?? "换个关键词试试，或切换搜索范围（当前站点 / 当前配置 / 全部配置）"
                        )
                        .padding(.top, 18)
                    } else {
                        NoteView(
                            icon: "magnifyingglass",
                            title: "聚合搜索",
                            message: "将在所选范围内的站点里同时查找，可切换「当前站点 / 当前配置 / 全部配置」"
                        )
                        .padding(.top, 18)
                    }
                    historySection
                }
            }
            .scrollDismissesKeyboard(.immediately)
        } else {
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 18) {
                    resultsHeader
                    ForEach(filteredSections) { section in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 6) {
                                Text(section.siteName)
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundColor(Palette.text)
                                    .lineLimit(1)
                                Text("\(section.items.count) 条")
                                    .font(.system(size: 12))
                                    .foregroundColor(Palette.tertiary)
                                if scope == .all, let entryName = store.entry(section.configID)?.name {
                                    Text(entryName)
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundColor(Palette.secondary)
                                        .lineLimit(1)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background { LiquidGlassSurface(shape: Capsule(), strong: false) }
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 16)

                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 16) {
                                ForEach(section.items) { vod in
                                    NavigationLink {
                                        DetailView(configID: section.configID, site: section.site, vodID: vod.id, preset: vod)
                                    } label: {
                                        PosterCard(vod: vod)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 30)
            }
            .scrollDismissesKeyboard(.immediately)
        }
    }

    private var resultsHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                if searching {
                    ProgressView().scaleEffect(0.8).tint(Palette.accent)
                }
                Text(searching
                     ? "搜索中 \(doneCount)/\(totalCount) 个站点… 已找到 \(totalResultCount) 条"
                     : "已搜索 \(doneCount)/\(totalCount) 个站点 · 找到 \(totalResultCount) 条 · \(String(format: "%.1f", elapsed))s")
                    .font(.caption)
                    .foregroundColor(Palette.secondary)
                Spacer(minLength: 0)
            }
            if failedCount > 0, !searching {
                Text("其中 \(failedCount) 个站点请求失败或超时")
                    .font(.system(size: 11))
                    .foregroundColor(Palette.tertiary)
            }
            if results.count > 1 || selectedSiteKey != nil {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        filterChip(title: "全部 \(totalResultCount)", selected: selectedSiteKey == nil) {
                            selectedSiteKey = nil
                        }
                        ForEach(results) { section in
                            filterChip(title: "\(section.siteName) \(section.items.count)", selected: selectedSiteKey == section.id) {
                                selectedSiteKey = section.id
                            }
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("最近搜索")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Palette.secondary)
                Spacer()
                if !history.isEmpty {
                    Button("清空") {
                        history = []
                        UserDefaults.standard.removeObject(forKey: SearchKit.historyKey)
                    }
                    .font(.system(size: 12))
                    .foregroundColor(Palette.secondary)
                    .buttonStyle(.plain)
                }
            }
            if history.isEmpty {
                Text("搜索记录会保存在本机，点历史词即可再次搜索。")
                    .font(.system(size: 12))
                    .foregroundColor(Palette.secondary)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 8)], alignment: .leading, spacing: 8) {
                    ForEach(history, id: \.self) { word in
                        Button {
                            keyword = word
                            startSearch(word)
                        } label: {
                            Text(word)
                                .font(.system(size: 13))
                                .foregroundColor(Palette.text)
                                .lineLimit(1)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity)
                                .background { LiquidGlassSurface(shape: Capsule(), strong: false) }
                                .overlay(Capsule().strokeBorder(Palette.stroke.opacity(0.6), lineWidth: 0.8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 18)
        .padding(.bottom, 24)
    }

    private func filterChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: selected ? .semibold : .regular))
                .foregroundColor(selected ? Palette.accent : Palette.secondary)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(selected ? Palette.accent.opacity(0.14) : Palette.card))
                .overlay(Capsule().strokeBorder(selected ? Palette.accent.opacity(0.5) : Palette.stroke.opacity(0.6), lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 搜索

    @MainActor
    private func prepareOnAppear() async {
        if history.isEmpty, let saved = UserDefaults.standard.stringArray(forKey: SearchKit.historyKey) {
            history = saved
        }
        if !didAutoSearch, !SearchKit.normalizeKeyword(initialQuery).isEmpty {
            didAutoSearch = true
            startSearch(initialQuery)
        }
    }

    @MainActor
    private func startSearch(_ raw: String? = nil) {
        let query = SearchKit.normalizeKeyword(raw ?? keyword)
        guard !query.isEmpty else { return }
        keyword = query
        history = SearchKit.historyAfterAppending(query, to: history)
        UserDefaults.standard.set(history, forKey: SearchKit.historyKey)
        searchTask?.cancel()
        searchTask = Task { @MainActor in
            await performSearch(query: query)
        }
    }

    @MainActor
    private func cancelSearch() {
        searchTask?.cancel()
        searchTask = nil
        searchToken = UUID()
        searching = false
        if results.isEmpty {
            message = "已停止搜索"
        }
    }

    @MainActor
    private func makeTargets() -> (targets: [SearchTarget], error: String?) {
        switch scope {
        case .site:
            guard let entry = store.activeEntry, let config = store.config(entry.id), let configURL = HTTP.makeURL(entry.url) else {
                return ([], "请先在「设置 → 配置源与检查」中添加并激活一个配置源")
            }
            guard let site = currentSite else {
                return ([], "当前配置没有可用站点，请先在首页选择站点")
            }
            guard site.isPlayable, site.searchable else {
                return ([], "当前站点「\(site.name)」不支持搜索，可切换到「当前配置」或「全部配置」")
            }
            return ([SearchTarget(configID: entry.id, site: site, config: config, configURL: configURL)], nil)
        case .config:
            guard let entry = store.activeEntry, let config = store.config(entry.id), let configURL = HTTP.makeURL(entry.url) else {
                return ([], "请先在「设置 → 配置源与检查」中添加并激活一个配置源")
            }
            let sites = config.sites.filter { $0.isPlayable && $0.searchable }
            guard !sites.isEmpty else {
                return ([], "当前配置没有可搜索的站点（站点可能全部依赖 Java 插件），可切换到「全部配置」")
            }
            return (sites.map { SearchTarget(configID: entry.id, site: $0, config: config, configURL: configURL) }, nil)
        case .all:
            var list: [SearchTarget] = []
            for entry in store.entries {
                guard let config = store.config(entry.id), let configURL = HTTP.makeURL(entry.url) else { continue }
                for site in config.sites where site.isPlayable && site.searchable {
                    list.append(SearchTarget(configID: entry.id, site: site, config: config, configURL: configURL))
                }
            }
            if list.isEmpty {
                return ([], "还没有已加载的配置源，请先在「设置 → 配置源与检查」中刷新配置后再试")
            }
            return (list, nil)
        }
    }

    @MainActor
    private func performSearch(query: String) async {
        let built = makeTargets()
        results = []
        searched = true
        message = built.error
        selectedSiteKey = nil
        elapsed = 0
        doneCount = 0
        failedCount = 0
        totalCount = built.targets.count
        guard let error = built.error else {
            let targets = built.targets
            let token = UUID()
            searchToken = token
            searching = true
            let start = Date()
            await withTaskGroup(of: (SearchTarget, [Vod]?, Bool).self) { group in
                var iterator = targets.makeIterator()
                let limit = min(6, targets.count)
                for _ in 0..<limit {
                    if let target = iterator.next() {
                        add(target: target, query: query, to: &group)
                    }
                }
                while let (target, items, failed) = await group.next() {
                    if Task.isCancelled || token != searchToken {
                        group.cancelAll()
                        return
                    }
                    doneCount += 1
                    if failed { failedCount += 1 }
                    if let items = items, !items.isEmpty {
                        results.append(SearchSection(
                            id: "\(target.configID.uuidString)|\(target.site.key)",
                            siteName: target.site.name,
                            configID: target.configID,
                            site: target.site,
                            items: items
                        ))
                    }
                    if let next = iterator.next() {
                        add(target: next, query: query, to: &group)
                    }
                }
            }
            guard !Task.isCancelled, token == searchToken else { return }
            elapsed = Date().timeIntervalSince(start)
            searching = false
            if results.isEmpty {
                message = failedCount > 0
                    ? "未找到结果（\(failedCount) 个站点请求失败，可稍后重试或切换范围）"
                    : "所有站点均未返回结果（可尝试更短的关键词，或放宽搜索范围）"
            }
            return
        }
        searching = false
        message = error
    }

    private func add(target: SearchTarget, query: String, to group: inout TaskGroup<(SearchTarget, [Vod]?, Bool)>) {
        group.addTask {
            let outcome = await SearchView.searchOne(site: target.site, config: target.config, configURL: target.configURL, keyword: query)
            return (target, outcome.items, outcome.failed)
        }
    }

    nonisolated private static func searchOne(site: Site, config: TVBoxConfig, configURL: URL, keyword: String) async -> (items: [Vod]?, failed: Bool) {
        guard let engine = Engines.engine(for: site) else { return (nil, true) }
        let context = EngineContext(site: site, config: config, configURL: configURL)
        do {
            let result = try await engine.search(context, keyword: keyword, page: 1)
            return (Array(SearchKit.dedupe(result.items).prefix(30)), false)
        } catch {
            return (nil, true)
        }
    }
}
