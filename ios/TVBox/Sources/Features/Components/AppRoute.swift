import SwiftUI

/// 导航路由（首页 / 记录页共用的 NavigationStack 目的地）。
enum Route: Hashable {
    case site(UUID, String)
    case detail(UUID, String, String)
    /// 打开详情页并自动续播最近一次观看进度
    case resume(UUID, String, String)
}

struct RouteDestinationView: View {
    @EnvironmentObject private var store: AppStore
    let route: Route

    var body: some View {
        switch route {
        case .site(let configID, let key):
            if let config = store.config(configID), let site = config.sites.first(where: { $0.key == key }) {
                SiteView(configID: configID, site: site)
            } else {
                missingView
            }
        case .detail(let configID, let key, let vodID):
            detailView(configID: configID, key: key, vodID: vodID, autoResume: false)
        case .resume(let configID, let key, let vodID):
            detailView(configID: configID, key: key, vodID: vodID, autoResume: true)
        }
    }

    @ViewBuilder
    private func detailView(configID: UUID, key: String, vodID: String, autoResume: Bool) -> some View {
        if let config = store.config(configID), let site = config.sites.first(where: { $0.key == key }) {
            DetailView(configID: configID, site: site, vodID: vodID, autoResume: autoResume)
        } else {
            missingView
        }
    }

    private var missingView: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            NoteView(icon: "questionmark.folder", title: "内容不存在", message: "配置源可能已被删除或刷新，请返回重试")
        }
    }
}
