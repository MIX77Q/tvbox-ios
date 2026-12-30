import SwiftUI

/// 根容器：三个页签（首页 / 记录 / 设置）+ 直播与搜索的全屏页；「追剧」并入记录页。
/// 首次访问过的页签会保留在视图树中（仅切换透明度与可点击性），切回时滚动位置与已加载数据不丢失，切换更顺滑。
/// 底部悬浮导航由各页签自己持有（safeAreaInset），这样进入详情等二级页时自然不显示。
struct RootView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var settings: AppSettings

    @State private var tab: AppTab = .home
    @State private var visitedTabs: Set<AppTab> = [.home]
    @State private var showSearch = false
    @State private var showLive = false
    @State private var showRotateProbe = false
    @State private var searchSeed = ""

    var body: some View {
        ZStack {
            AppBackdrop()
            tabLayer(.home) {
                HomeView(
                    onSearch: { query in openSearch(query) },
                    onOpenSettings: { select(.settings) },
                    onSelectTab: { select($0) },
                    onLive: { showLive = true }
                )
            }
            tabLayer(.records) {
                RecordsView(
                    onOpenSettings: { select(.settings) },
                    onSelectTab: { select($0) },
                    onLive: { showLive = true },
                    onSearch: { query in openSearch(query) }
                )
            }
            tabLayer(.settings) {
                SettingsView(
                    onOpenLive: { showLive = true },
                    onSelectTab: { select($0) },
                    onSearch: { query in openSearch(query) }
                )
            }
        }
        .fullScreenCover(isPresented: $showSearch) {
            SearchView(initialQuery: searchSeed, onClose: { showSearch = false })
                .environmentObject(store)
                .environmentObject(settings)
        }
        .fullScreenCover(isPresented: $showLive) {
            LiveView(onClose: { showLive = false })
                .environmentObject(store)
                .environmentObject(settings)
        }
        .fullScreenCover(isPresented: $showRotateProbe) {
            RotateProbeView()
        }
        .overlay {
            probeOverlay
        }
        .task {
            if SelfTest.isRequested { await SelfTest.run() }
            if SelfTest.probePage == "records" || SelfTest.probePage == "following" {
                store.seedProbeDataIfNeeded()
            }
            if SelfTest.probePage == "rotate" {
                showRotateProbe = true
            }
            await store.refreshActiveIfNeeded()
            applyStartTabIfNeeded()
        }
    }

    /// 页签层：按首次访问懒加载；隐藏页签保留状态但不参与命中测试与无障碍焦点。
    @ViewBuilder
    private func tabLayer<Content: View>(_ target: AppTab, @ViewBuilder content: () -> Content) -> some View {
        if visitedTabs.contains(target) {
            content()
                .opacity(tab == target ? 1 : 0)
                .allowsHitTesting(tab == target)
                .accessibilityHidden(tab != target)
                .zIndex(tab == target ? 1 : 0)
        }
    }

    /// UI 自检盖层：`-tvbox-ui-probe=<page>` 用假数据渲染对应页面，供 CI 截图检查。
    @ViewBuilder
    private var probeOverlay: some View {
        if let page = SelfTest.probePage {
            switch page {
            case "detail":
                if let site = SelfTest.demoSite {
                    DetailView(configID: UUID(), site: site, vodID: "demo", presetDetail: SelfTest.demoDetail)
                }
            case "player":
                PlayerView(request: SelfTest.demoPlayRequest)
            case "player-land":
                PlayerView(request: SelfTest.demoPlayRequest, initialLandscape: true)
            case "player-mpv":
                PlayerView(request: SelfTest.demoPlayRequest, initialBackend: .mpv)
            case "player-mpv-soft":
                PlayerView(request: SelfTest.demoPlayRequest, initialBackend: .mpvSoft)
            case "settings":
                SettingsView()
            case "records":
                RecordsView()
            case "following":
                FollowingView()
            case "search":
                SearchView(initialQuery: "庆余年")
            case "live":
                LiveView()
            default:
                EmptyView()
            }
        }
    }

    private func select(_ target: AppTab) {
        guard target != tab else { return }
        visitedTabs.insert(target)
        withAnimation(.easeOut(duration: 0.16)) {
            tab = target
        }
    }

    private func openSearch(_ query: String) {
        searchSeed = query
        showSearch = true
    }

    @MainActor
    private func applyStartTabIfNeeded() {
        let target: AppTab
        switch settings.startTab {
        case .home: target = .home
        case .records: target = .records
        case .settings: target = .settings
        }
        visitedTabs.insert(target)
        tab = target
    }
}
