import SwiftUI

/// 首页：Hero 大图 + 分类 + 三列海报，顶部玻璃胶囊切换源/站点。
struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    var onSearch: (String) -> Void = { _ in }
    var onOpenSettings: () -> Void = {}
    var onSelectTab: (AppTab) -> Void = { _ in }
    var onLive: () -> Void = {}

    @State private var path: [Route] = []
    @State private var showSourceSheet = false
    @State private var showSiteSheet = false
    @State private var openLiveAfterSiteSheet = false
    @State private var siteFilter = ""
    @State private var alert: AlertMessage?

    @State private var homeSiteKey: String?
    @State private var categories: [Category] = []
    @State private var selectedCategory = ""
    @State private var heroItems: [Vod] = []
    @State private var items: [Vod] = []
    @State private var loading = false
    @State private var gridLoading = false
    @State private var errorText: String?
    @State private var heroIndex = 0
    @State private var reloadTick = 0

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    // MARK: - 派生状态

    private var configID: UUID? { store.activeEntry?.id }

    private var playableSites: [Site] {
        (store.activeConfig?.sites ?? []).filter { $0.isPlayable }
    }

    private var homeSite: Site? {
        guard let key = homeSiteKey else { return nil }
        return playableSites.first { $0.key == key }
    }

    private var configSignature: String {
        let entry = store.activeEntry
        return "\(entry?.id.uuidString ?? "none")|\(entry?.raw?.count ?? 0)"
    }

    private var taskKey: String { "\(configSignature)|\(reloadTick)" }

    /// Hero 轮播的循环任务标识：剧集数量/首条变化时重启轮播
    private var heroLoopKey: String { "\(heroItems.count)|\(heroItems.first?.id ?? "")" }

    private var hero: Vod? {
        guard !heroItems.isEmpty else { return nil }
        return heroItems[heroIndex % heroItems.count]
    }

    private var sheetSites: [Site] {
        let all = store.activeConfig?.sites ?? []
        let keyword = siteFilter.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if keyword.isEmpty { return all }
        return all.filter { $0.name.lowercased().contains(keyword) || $0.key.lowercased().contains(keyword) }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .top) {
                PageBackground()
                pageContent
                topBar
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                FloatingNavBar(current: .home, onSelect: onSelectTab)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 4)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { RouteDestinationView(route: $0) }
            .alert(item: $alert) { item in
                Alert(title: Text("提示"), message: Text(item.text), dismissButton: .default(Text("好")))
            }
            .sheet(isPresented: $showSourceSheet) { sourceSheet }
            .sheet(isPresented: $showSiteSheet, onDismiss: {
                // 「全部站点」里点直播：先收起 sheet，再打开直播全屏页，避免同时呈现冲突
                guard openLiveAfterSiteSheet else { return }
                openLiveAfterSiteSheet = false
                onLive()
            }) { siteSheet }
            .task(id: taskKey) { await prepareAndLoad() }
            .task(id: heroLoopKey) {
                guard heroItems.count > 1 else { return }
                while !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: 4_500_000_000)
                    if Task.isCancelled { return }
                    await MainActor.run {
                        withAnimation(.easeInOut(duration: 0.6)) {
                            heroIndex = (heroIndex + 1) % max(heroItems.count, 1)
                        }
                    }
                }
            }
        }
    }

    // MARK: - 页面主体

    @ViewBuilder
    private var pageContent: some View {
        if store.entries.isEmpty || store.activeEntry == nil {
            NoteView(
                icon: "tray",
                title: "还没有配置源",
                message: "到「设置 → 配置源与检查」里添加 TVBox JSON 配置地址",
                actionTitle: "去设置",
                action: onOpenSettings
            )
        } else if let entry = store.activeEntry, let config = store.config(entry.id), config.isMultiRepo {
            multiRepoPicker(entry: entry, config: config)
        } else {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    heroSection
                    if loading, items.isEmpty {
                        ProgressView("正在加载首页…")
                            .tint(Palette.accent)
                            .padding(.top, 36)
                    } else if let errorText = errorText, items.isEmpty {
                        NoteView(
                            icon: "wifi.exclamationmark",
                            title: "首页加载失败",
                            message: errorText,
                            actionTitle: "重试",
                            action: { reloadTick += 1 }
                        )
                        .padding(.top, 12)
                    } else if hero == nil, items.isEmpty {
                        NoteView(
                            icon: "sparkles.tv",
                            title: "这个站点没有推荐内容",
                            message: "可以在左上角切换站点，或到「设置 → 配置源与检查」管理配置源",
                            actionTitle: "选择站点",
                            action: { showSourceSheet = true }
                        )
                        .padding(.top, 12)
                    } else {
                        contentBelowHero
                    }
                    Color.clear.frame(height: 16)
                }
            }
            .ignoresSafeArea(edges: .top)
            .refreshable { await refreshAll() }
        }
    }

    private var heroSection: some View {
        ZStack(alignment: .bottom) {
            Group {
                if let hero = hero {
                    RemoteImage(url: hero.pic)
                        .frame(maxWidth: .infinity)
                        .frame(height: 440)
                        .clipped()
                } else {
                    LinearGradient(
                        colors: [Palette.cardHi, Palette.bg],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 440)
                }
            }
            LinearGradient(
                stops: [
                    .init(color: Color.black.opacity(0.32), location: 0.0),
                    .init(color: Color.black.opacity(0.0), location: 0.34),
                    .init(color: Palette.bg.opacity(0.0), location: 0.54),
                    .init(color: Palette.bg.opacity(0.94), location: 0.87),
                    .init(color: Palette.bg, location: 1.0),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 440)

            VStack(spacing: 10) {
                if let hero = hero {
                    Text(hero.name)
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, 28)
                        .shadow(color: Color.black.opacity(0.45), radius: 12, y: 4)
                    heroDots
                }
            }
            .padding(.bottom, 18)
        }
        .frame(height: 440)
        .contentShape(Rectangle())
        .onTapGesture {
            if let hero = hero { openDetail(hero) }
        }
    }

    private var heroDots: some View {
        HStack(spacing: 6) {
            ForEach(0..<max(heroItems.count, 1), id: \.self) { index in
                Capsule()
                    .fill(index == heroIndex % max(heroItems.count, 1) ? Color.white.opacity(0.95) : Color.white.opacity(0.45))
                    .frame(width: index == heroIndex % max(heroItems.count, 1) ? 18 : 6, height: 6)
            }
        }
    }

    private var contentBelowHero: some View {
        VStack(alignment: .leading, spacing: 14) {
            if categories.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(categories) { category in
                            Button {
                                Haptics.select()
                                Task { await selectCategory(category.id) }
                            } label: {
                                Chip(title: category.name, selected: category.id == selectedCategory)
                            }
                            .buttonStyle(PressScaleButtonStyle(scale: 0.94))
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.top, -4)
            }

            HStack(alignment: .firstTextBaseline) {
                Text(sectionTitleText)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Palette.text)
                Spacer()
                if gridLoading {
                    ProgressView().scaleEffect(0.7)
                }
            }
            .padding(.horizontal, 16)

            LazyVGrid(columns: columns, spacing: 18) {
                ForEach(items) { vod in
                    Button {
                        openDetail(vod)
                    } label: {
                        PosterCard(vod: vod)
                    }
                    .buttonStyle(PressScaleButtonStyle(scale: 0.97))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 2)
        }
    }

    private var sectionTitleText: String {
        if let match = categories.first(where: { $0.id == selectedCategory }), !match.name.isEmpty {
            return "推荐 · \(match.name)"
        }
        return "推荐"
    }

    // MARK: - 顶栏

    @ViewBuilder
    private var topBar: some View {
        if let entry = store.activeEntry {
            HStack(spacing: 8) {
                Button {
                    showSourceSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "dot.radiowaves.left.and.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Palette.accent)
                        Text("\(homeSite?.name ?? entry.name) · 首页")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Palette.text)
                            .lineLimit(1)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(Palette.secondary)
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 44)
                    .glassCapsule()
                }
                .buttonStyle(PressScaleButtonStyle(scale: 0.96))

                Spacer(minLength: 4)

                GlassCircleButton(systemName: "square.grid.2x2.fill") { showSiteSheet = true }
                GlassCircleButton(systemName: "magnifyingglass") { onSearch("") }
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
        }
    }

    // MARK: - 源 / 站点切换面板

    private var sourceSheet: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("配置源")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Palette.secondary)
                        .padding(.horizontal, 4)
                    VStack(spacing: 0) {
                        ForEach(Array(store.entries.enumerated()), id: \.element.id) { entry in
                            configRow(entry.element)
                            if entry.offset < store.entries.count - 1 {
                                Divider().padding(.leading, 44)
                            }
                        }
                    }
                    .cardStyle(radius: 18)

                    if !playableSites.isEmpty {
                        Text("首页站点（共 \(playableSites.count) 个可用）")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Palette.secondary)
                            .padding(.horizontal, 4)
                            .padding(.top, 4)
                        LazyVStack(spacing: 0) {
                            ForEach(Array(playableSites.enumerated()), id: \.element.id) { entry in
                                Button {
                                    switchHomeSite(entry.element)
                                } label: {
                                    sitePickRow(entry.element)
                                }
                                .buttonStyle(PressScaleButtonStyle(scale: 0.98))
                                if entry.offset < playableSites.count - 1 {
                                    Divider().padding(.leading, 44)
                                }
                            }
                        }
                        .cardStyle(radius: 18)
                    }
                }
                .padding(16)
            }
            .background(PageBackground())
            .navigationTitle("切换源")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { showSourceSheet = false }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func configRow(_ entry: ConfigEntry) -> some View {
        Button {
            switchConfig(entry)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: entry.id == store.activeEntry?.id ? "largecircle.fill.circle" : "circle")
                    .foregroundColor(entry.id == store.activeEntry?.id ? Palette.accent : Palette.tertiary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.name)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Palette.text)
                        .lineLimit(1)
                    Text(statusLine(entry))
                        .font(.system(size: 11))
                        .foregroundColor(Palette.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func statusLine(_ entry: ConfigEntry) -> String {
        if let config = store.config(entry.id) {
            if config.isMultiRepo { return "多仓 · \(config.repos.count) 个仓库" }
            let stats = config.stats
            return "站点 \(stats.total) · 可用 \(stats.playable) · 直播 \(config.lives.count)"
        }
        if store.refreshingIDs.contains(entry.id) {
            return "正在加载…"
        }
        return entry.url
    }

    /// 多仓配置：列出子仓库，点选后导入为独立配置源并切换过去。
    private func multiRepoPicker(entry: ConfigEntry, config: TVBoxConfig) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("多仓源")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Palette.text)
                    Text("「\(entry.name)」包含 \(config.repos.count) 个仓库，选择一个导入并切换为当前配置源。")
                        .font(.system(size: 12))
                        .foregroundColor(Palette.secondary)
                }
                VStack(spacing: 0) {
                    ForEach(Array(config.repos.enumerated()), id: \.element.id) { item in
                        let resolved = resolveURLString(item.element.url, base: config.sourceURL)
                        Button {
                            Task {
                                if let error = await store.importRepo(item.element, from: entry) {
                                    alert = AlertMessage(text: error)
                                }
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "shippingbox.fill").foregroundColor(Palette.accent)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.element.name)
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundColor(Palette.text)
                                        .lineLimit(1)
                                    Text(resolved)
                                        .font(.system(size: 11))
                                        .foregroundColor(Palette.secondary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                }
                                Spacer(minLength: 0)
                                if store.importingRepos.contains(resolved) {
                                    ProgressView().scaleEffect(0.7)
                                } else if store.entries.contains(where: { $0.url == resolved }) {
                                    Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                } else {
                                    Image(systemName: "arrow.down.circle").foregroundColor(Palette.accent)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(store.importingRepos.contains(resolved))
                        if item.offset < config.repos.count - 1 {
                            Divider().padding(.leading, 44)
                        }
                    }
                }
                .cardStyle(radius: 18)
            }
            .padding(.horizontal, 16)
            .padding(.top, 84)
            .padding(.bottom, 30)
        }
        .ignoresSafeArea(edges: .top)
    }

    private func sitePickRow(_ site: Site) -> some View {
        HStack(spacing: 10) {
            Image(systemName: site.key == homeSiteKey ? "checkmark.circle.fill" : "circle")
                .foregroundColor(site.key == homeSiteKey ? Palette.accent : Palette.tertiary)
            VStack(alignment: .leading, spacing: 2) {
                Text(site.name)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Palette.text)
                    .lineLimit(1)
                Text(kindLabel(site))
                    .font(.system(size: 11))
                    .foregroundColor(Palette.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    private func kindLabel(_ site: Site) -> String {
        switch site.kind {
        case .cms: return "采集接口"
        case .js: return "JS 引擎"
        case .py: return "Python 蜘蛛"
        case .xbpq: return "XBPQ 规则"
        case .unsupported(let reason): return reason
        }
    }

    /// 「全部站点」面板顶部的直播入口（原底部页签与设置里的直播入口合并到这里）。
    private var liveEntryRow: some View {
        let count = store.activeConfig?.lives.count ?? 0
        return Button {
            Haptics.tap()
            openLiveAfterSiteSheet = true
            showSiteSheet = false
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "play.tv.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 34, height: 34)
                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.accent))
                VStack(alignment: .leading, spacing: 2) {
                    Text("直播")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Palette.text)
                    Text(count > 0 ? "\(count) 个直播源 · 进入频道列表" : "当前配置暂无直播源")
                        .font(.system(size: 11))
                        .foregroundColor(Palette.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Palette.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressScaleButtonStyle(scale: 0.98))
        .cardStyle(radius: 18)
    }

    private var siteSheet: some View {
        NavigationStack {
            VStack(spacing: 0) {
                liveEntryRow
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 4)
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundColor(Palette.secondary)
                    TextField("筛选站点", text: $siteFilter)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .foregroundColor(Palette.text)
                    if !siteFilter.isEmpty {
                        Button {
                            siteFilter = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill").foregroundColor(Palette.tertiary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 44)
                .background(Capsule().fill(Palette.card))
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 10)

                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 108), spacing: 8)], spacing: 8) {
                        ForEach(sheetSites) { site in
                            Button {
                                tapSite(site)
                            } label: {
                                SiteTile(site: site)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
            .background(PageBackground())
            .navigationTitle("全部站点")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { showSiteSheet = false }
                }
            }
        }
    }

    // MARK: - 数据加载

    private func resolveHomeSite() -> Site? {
        if let key = homeSiteKey, let match = playableSites.first(where: { $0.key == key }) {
            return match
        }
        return store.resolvedHomeSite()
    }

    @MainActor
    private func prepareAndLoad() async {
        guard let entry = store.activeEntry else {
            homeSiteKey = nil
            categories = []
            items = []
            heroItems = []
            loading = false
            errorText = nil
            return
        }
        if store.config(entry.id) == nil, entry.raw == nil, !store.refreshingIDs.contains(entry.id) {
            await store.refresh(entry.id)
        }
        guard let site = resolveHomeSite(), let config = store.config(entry.id) else {
            if store.refreshingIDs.contains(entry.id) || store.config(entry.id) == nil {
                loading = true
                errorText = nil
            } else {
                loading = false
                errorText = "当前配置没有可用的站点"
            }
            categories = []
            items = []
            heroItems = []
            return
        }
        homeSiteKey = site.key
        store.rememberHomeSite(site)
        await load(site: site, configID: entry.id, config: config, resetCategory: true)
    }

    @MainActor
    private func load(site: Site, configID: UUID, config: TVBoxConfig, resetCategory: Bool) async {
        guard let engine = Engines.engine(for: site) else {
            loading = false
            errorText = site.unsupportedReason ?? "该站点暂不支持"
            return
        }
        let context = EngineContext(site: site, config: config, configURL: config.sourceURL)
        loading = true
        errorText = nil
        do {
            let home = try await engine.home(context)
            if Task.isCancelled { return }
            categories = home.categories
            var tid = selectedCategory
            if resetCategory || !categories.contains(where: { $0.id == tid }) {
                tid = categories.first?.id ?? ""
            }
            selectedCategory = tid
            let list = try await engine.category(context, tid: tid, page: 1, filters: [:])
            if Task.isCancelled { return }
            applyList(list.items, resetHero: resetCategory)
            loading = false
        } catch {
            if Task.isCancelled { return }
            loading = false
            if items.isEmpty {
                errorText = error.localizedDescription
            }
        }
    }

    @MainActor
    private func applyList(_ list: [Vod], resetHero: Bool) {
        items = list
        if resetHero || heroItems.isEmpty {
            heroItems = Array(list.prefix(5))
            heroIndex = 0
        }
    }

    @MainActor
    private func selectCategory(_ id: String) async {
        guard id != selectedCategory,
              let entry = store.activeEntry,
              let site = homeSite,
              let config = store.config(entry.id),
              let engine = Engines.engine(for: site) else { return }
        selectedCategory = id
        gridLoading = true
        let context = EngineContext(site: site, config: config, configURL: config.sourceURL)
        do {
            let list = try await engine.category(context, tid: id, page: 1, filters: [:])
            if Task.isCancelled { return }
            applyList(list.items, resetHero: false)
        } catch {
            if !Task.isCancelled {
                alert = AlertMessage(text: "加载分类失败：\(error.localizedDescription)")
            }
        }
        gridLoading = false
    }

    @MainActor
    private func refreshAll() async {
        guard let id = configID else { return }
        await store.refresh(id)
        reloadTick += 1
    }

    @MainActor
    private func switchHomeSite(_ site: Site) {
        guard let id = configID else { return }
        showSourceSheet = false
        guard site.key != homeSiteKey else { return }
        homeSiteKey = site.key
        store.rememberHomeSite(site)
        categories = []
        selectedCategory = ""
        heroItems = []
        items = []
        heroIndex = 0
        guard let config = store.config(id) else { return }
        Task { await load(site: site, configID: id, config: config, resetCategory: true) }
    }

    @MainActor
    private func switchConfig(_ entry: ConfigEntry) {
        showSourceSheet = false
        guard entry.id != store.activeID else { return }
        store.setActive(entry.id)
        homeSiteKey = nil
        categories = []
        selectedCategory = ""
        heroItems = []
        items = []
        errorText = nil
        if store.config(entry.id) == nil, entry.raw == nil {
            Task {
                await store.refresh(entry.id)
                reloadTick += 1
            }
        }
    }

    // MARK: - 导航

    private func openDetail(_ vod: Vod) {
        guard let id = configID, let site = homeSite else { return }
        path.append(.detail(id, site.key, vod.id))
    }

    private func tapSite(_ site: Site) {
        showSiteSheet = false
        if site.isPlayable {
            if let id = configID { path.append(.site(id, site.key)) }
        } else {
            alert = AlertMessage(text: "「\(site.name)」暂不支持：\(site.unsupportedReason ?? "需要外部插件")。\n\niOS 端没有内置 JVM，csp_* 等 Java 蜘蛛无法直接运行。")
        }
    }
}
