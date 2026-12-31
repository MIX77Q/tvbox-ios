import SwiftUI

struct SiteView: View {
    @EnvironmentObject private var store: AppStore
    let configID: UUID
    let site: Site

    @State private var categories: [Category] = []
    @State private var filtersMap: [String: [FilterGroup]] = [:]
    @State private var selectedCategory = ""
    @State private var selectedFilters: [String: String] = [:]
    @State private var items: [Vod] = []
    @State private var page = 1
    @State private var hasMore = false
    @State private var loading = false
    @State private var loadingMore = false
    @State private var errorText: String?
    @State private var didLoad = false

    private var context: EngineContext? {
        guard let config = store.config(configID) else { return nil }
        return EngineContext(site: site, config: config, configURL: config.sourceURL)
    }

    private var engine: (any SpiderEngine)? {
        Engines.engine(for: site)
    }

    private var activeFilters: [FilterGroup] {
        filtersMap[selectedCategory] ?? []
    }

    var body: some View {
        VStack(spacing: 0) {
            if !categories.isEmpty { categoryBar }
            if !activeFilters.isEmpty { filterBar }
            content
        }
        .background(PageBackground())
        .navigationTitle(site.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .task {
            if !didLoad {
                didLoad = true
                await loadHome()
            }
        }
    }

    // MARK: - 分类与筛选

    private var categoryBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories) { category in
                    Button {
                        selectCategory(category.id)
                    } label: {
                        Chip(title: category.name, selected: category.id == selectedCategory)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(activeFilters) { group in
                    Menu {
                        ForEach(group.options, id: \.self) { option in
                            Button {
                                selectedFilters[group.key] = option.value
                                Task { await reload() }
                            } label: {
                                if selectedValue(for: group) == option.value {
                                    Label(option.name, systemImage: "checkmark")
                                } else {
                                    Text(option.name)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(selectedName(for: group)).font(.footnote).lineLimit(1)
                            Image(systemName: "chevron.down").font(.system(size: 9, weight: .bold))
                        }
                        .foregroundColor(Palette.text)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background { LiquidGlassSurface(shape: Capsule(), strong: false) }
                        .overlay(Capsule().strokeBorder(Palette.stroke.opacity(0.7), lineWidth: 0.8))
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 8)
        }
    }

    private func selectedValue(for group: FilterGroup) -> String {
        selectedFilters[group.key] ?? ""
    }

    private func selectedName(for group: FilterGroup) -> String {
        let value = selectedValue(for: group)
        if let match = group.options.first(where: { $0.value == value }), !match.name.isEmpty {
            return match.name
        }
        return group.name
    }

    // MARK: - 列表

    @ViewBuilder
    private var content: some View {
        if loading && items.isEmpty {
            ProgressView("加载中…")
                .tint(Palette.accent)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let errorText = errorText, items.isEmpty {
            VStack(spacing: 14) {
                NoteView(icon: "wifi.exclamationmark", title: "加载失败", message: errorText)
                Button("重试") { Task { await loadHome() } }
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.accent)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if items.isEmpty {
            NoteView(icon: "film", title: "暂无内容", message: "这个分类下没有找到影片，换个分类或筛选条件试试")
        } else {
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 16) {
                    ForEach(items) { vod in
                        NavigationLink(value: Route.detail(configID, site.key, vod.id)) {
                            PosterCard(vod: vod)
                        }
                        .buttonStyle(.plain)
                        .onAppear {
                            if vod.id == items.last?.id {
                                Task { await loadMore() }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)

                if loadingMore {
                    ProgressView().tint(Palette.accent).padding(.vertical, 18)
                } else if !hasMore {
                    Text("没有更多了")
                        .font(.caption)
                        .foregroundColor(Palette.tertiary)
                        .padding(.vertical, 18)
                }
            }
            .refreshable { await reload() }
        }
    }

    // MARK: - 数据加载

    @MainActor
    private func loadHome() async {
        guard let context = context, let engine = engine else {
            errorText = site.unsupportedReason ?? "当前站点暂不支持"
            return
        }
        loading = true
        errorText = nil
        do {
            let home = try await engine.home(context)
            categories = home.categories
            filtersMap = home.filters
            selectedCategory = categories.first?.id ?? ""
            selectedFilters = [:]
            loading = false
            await reload()
        } catch {
            loading = false
            errorText = error.localizedDescription
        }
    }

    @MainActor
    private func reload() async {
        guard let context = context, let engine = engine else { return }
        loading = true
        errorText = nil
        page = 1
        hasMore = false
        do {
            let result = try await engine.category(context, tid: selectedCategory, page: 1, filters: selectedFilters)
            items = result.items
            page = 1
            hasMore = result.hasMore
            loading = false
        } catch {
            items = []
            loading = false
            errorText = error.localizedDescription
        }
    }

    @MainActor
    private func loadMore() async {
        guard !loadingMore, hasMore, !loading, let context = context, let engine = engine else { return }
        loadingMore = true
        let nextPage = page + 1
        do {
            let result = try await engine.category(context, tid: selectedCategory, page: nextPage, filters: selectedFilters)
            let existing = Set(items.map { $0.id })
            items.append(contentsOf: result.items.filter { !existing.contains($0.id) })
            page = nextPage
            hasMore = result.hasMore && !result.items.isEmpty
        } catch {
            hasMore = false
        }
        loadingMore = false
    }

    @MainActor
    private func selectCategory(_ id: String) {
        guard id != selectedCategory else { return }
        selectedCategory = id
        selectedFilters = [:]
        Task { await reload() }
    }
}
