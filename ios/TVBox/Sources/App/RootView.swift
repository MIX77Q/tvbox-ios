import SwiftUI

/// 根容器：四个页签（首页 / 记录 / 追剧 / 设置）+ 直播与搜索的全屏页。
/// 底部悬浮导航由各页签自己持有（safeAreaInset），这样进入详情等二级页时自然不显示。
struct RootView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var settings: AppSettings

    @State private var tab: AppTab = .home
    @State private var showSearch = false
    @State private var showLive = false
    @State private var searchSeed = ""

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            switch tab {
            case .home:
                HomeView(
                    onSearch: { query in openSearch(query) },
                    onOpenSettings: { tab = .settings },
                    onSelectTab: { select($0) },
                    onLive: { showLive = true }
                )
            case .records:
                RecordsView(
                    onOpenSettings: { tab = .settings },
                    onSelectTab: { select($0) },
                    onLive: { showLive = true },
                    onSearch: { query in openSearch(query) }
                )
            case .following:
                FollowingView(
                    onGoHome: { tab = .home },
                    onOpenSettings: { tab = .settings },
                    onSelectTab: { select($0) },
                    onLive: { showLive = true },
                    onSearch: { query in openSearch(query) }
                )
            case .settings:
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
        .overlay {
            if SelfTest.showUIProbe, let site = SelfTest.demoSite {
                DetailView(configID: UUID(), site: site, vodID: "demo", presetDetail: SelfTest.demoDetail)
            }
        }
        .task {
            if SelfTest.isRequested { await SelfTest.run() }
            await store.refreshActiveIfNeeded()
            applyStartTabIfNeeded()
        }
    }

    private func select(_ target: AppTab) {
        withAnimation(.easeInOut(duration: 0.18)) {
            tab = target
        }
    }

    private func openSearch(_ query: String) {
        searchSeed = query
        showSearch = true
    }

    @MainActor
    private func applyStartTabIfNeeded() {
        switch settings.startTab {
        case .home: tab = .home
        case .records: tab = .records
        case .following: tab = .following
        case .settings: tab = .settings
        }
    }
}
