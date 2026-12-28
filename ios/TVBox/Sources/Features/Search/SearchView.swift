import SwiftUI

struct SearchSection: Identifiable {
    let id: String
    let siteName: String
    let configID: UUID
    let site: Site
    let items: [Vod]
}

/// 聚合搜索页：既作为底栏搜索按钮的全屏页，也可带初始关键词进入（详情页「换源」）。
struct SearchView: View {
    @EnvironmentObject private var store: AppStore
    var initialQuery: String = ""
    var onClose: (() -> Void)? = nil

    @State private var keyword: String
    @State private var results: [SearchSection] = []
    @State private var searching = false
    @State private var searched = false
    @State private var doneCount = 0
    @State private var totalCount = 0
    @State private var message: String?
    @State private var didAutoSearch = false

    init(initialQuery: String = "", onClose: (() -> Void)? = nil) {
        self.initialQuery = initialQuery
        self.onClose = onClose
        _keyword = State(initialValue: initialQuery)
    }

    private var canSearch: Bool {
        !searching && !keyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Palette.bg.ignoresSafeArea()
                VStack(spacing: 0) {
                    topArea
                    content
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .task {
                if !didAutoSearch, !initialQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    didAutoSearch = true
                    await search()
                }
            }
        }
    }

    // MARK: - 顶栏

    private var topArea: some View {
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
                        Task { await search() }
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
            .background(Capsule().fill(Palette.card))
            .overlay(Capsule().strokeBorder(Palette.stroke.opacity(0.6), lineWidth: 0.8))

            Button("搜索") {
                Task { await search() }
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(canSearch ? Palette.accent : Palette.tertiary)
            .disabled(!canSearch)
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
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
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if results.isEmpty {
            NoteView(
                icon: "magnifyingglass",
                title: searched ? "没有找到结果" : "聚合搜索",
                message: searched ? (message ?? "换个关键词试试，或切换到其他配置源") : "将在当前配置中所有可用且支持搜索的站点里同时查找"
            )
        } else {
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 20) {
                    if searching {
                        HStack(spacing: 8) {
                            ProgressView().scaleEffect(0.8).tint(Palette.accent)
                            Text("正在搜索 \(doneCount)/\(totalCount) 个站点…")
                                .font(.caption)
                                .foregroundColor(Palette.secondary)
                        }
                        .padding(.horizontal, 16)
                    }
                    ForEach(results) { section in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 6) {
                                Text(section.siteName)
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundColor(Palette.text)
                                    .lineLimit(1)
                                Text("\(section.items.count) 条")
                                    .font(.system(size: 12))
                                    .foregroundColor(Palette.tertiary)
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

    // MARK: - 搜索

    @MainActor
    private func search() async {
        let query = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        guard let entry = store.activeEntry, let config = store.config(entry.id), let configURL = HTTP.makeURL(entry.url) else {
            message = "请先在设置中添加并激活一个配置源"
            searched = true
            results = []
            return
        }
        let targets = config.sites.filter { $0.isPlayable && $0.searchable }
        results = []
        searched = true
        message = nil
        guard !targets.isEmpty else {
            message = "当前配置没有可搜索的站点（站点可能全部依赖 Java 插件）"
            return
        }

        searching = true
        doneCount = 0
        totalCount = targets.count

        await withTaskGroup(of: (Site, [Vod]).self) { group in
            var iterator = targets.makeIterator()
            let limit = min(6, targets.count)
            for _ in 0..<limit {
                if let site = iterator.next() {
                    group.addTask {
                        (site, await SearchView.searchOne(site: site, config: config, configURL: configURL, keyword: query))
                    }
                }
            }
            while let (site, items) = await group.next() {
                doneCount += 1
                if !items.isEmpty {
                    let section = SearchSection(id: site.key, siteName: site.name, configID: entry.id, site: site, items: items)
                    results.append(section)
                }
                if let next = iterator.next() {
                    group.addTask {
                        (next, await SearchView.searchOne(site: next, config: config, configURL: configURL, keyword: query))
                    }
                }
            }
        }

        searching = false
        if results.isEmpty {
            message = "所有站点均未返回结果（可尝试更短的关键词，或切换其他配置源）"
        }
    }

    nonisolated private static func searchOne(site: Site, config: TVBoxConfig, configURL: URL, keyword: String) async -> [Vod] {
        guard let engine = Engines.engine(for: site) else { return [] }
        let context = EngineContext(site: site, config: config, configURL: configURL)
        do {
            let result = try await engine.search(context, keyword: keyword, page: 1)
            return Array(result.items.prefix(30))
        } catch {
            return []
        }
    }
}
