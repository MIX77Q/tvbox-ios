import SwiftUI

enum Route: Hashable {
    case site(UUID, String)
    case detail(UUID, String, String)
}

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var path: [Route] = []
    @State private var siteFilter = ""
    @State private var alert: AlertMessage?

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    configBar
                    if let entry = store.activeEntry, let config = store.config(entry.id) {
                        if !store.history.isEmpty { historyRail }
                        if !store.favorites.isEmpty { favoritesRail }
                        siteSection(config: config, configID: entry.id)
                    } else if store.activeEntry == nil {
                        NoteView(icon: "tray", title: "还没有配置源", message: "请到「设置」里添加 TVBox JSON 配置地址")
                            .padding(.top, 80)
                    } else {
                        loadingState
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Palette.bg.ignoresSafeArea())
            .navigationTitle("TVBox")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task {
                            if let id = store.activeEntry?.id { await store.refresh(id) }
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise").foregroundColor(Palette.accent)
                    }
                }
            }
            .navigationDestination(for: Route.self) { route in
                destination(for: route)
            }
            .alert(item: $alert) { item in
                Alert(title: Text("提示"), message: Text(item.text), dismissButton: .default(Text("好")))
            }
        }
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .site(let configID, let key):
            if let config = store.config(configID), let site = config.sites.first(where: { $0.key == key }) {
                SiteView(configID: configID, site: site)
            } else {
                missingView
            }
        case .detail(let configID, let key, let vodID):
            if let config = store.config(configID), let site = config.sites.first(where: { $0.key == key }) {
                DetailView(configID: configID, site: site, vodID: vodID)
            } else {
                missingView
            }
        }
    }

    private var missingView: some View {
        NoteView(icon: "questionmark.folder", title: "内容不存在", message: "配置源可能已被删除或刷新，请返回重试")
            .background(Palette.bg.ignoresSafeArea())
    }

    // MARK: - 顶部配置栏

    private var configBar: some View {
        HStack(spacing: 10) {
            Menu {
                ForEach(store.entries) { entry in
                    Button {
                        store.setActive(entry.id)
                    } label: {
                        Label(entry.name, systemImage: entry.id == store.activeEntry?.id ? "checkmark.circle.fill" : "circle")
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "square.stack.3d.up.fill").foregroundColor(Palette.accent)
                    Text(store.activeEntry?.name ?? "选择配置")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Image(systemName: "chevron.down").font(.caption2).foregroundColor(Palette.secondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Palette.card)
                .clipShape(Capsule())
            }
            Spacer(minLength: 0)
            if let entry = store.activeEntry, let config = store.config(entry.id) {
                let stats = config.stats
                Text("可用 \(stats.playable)/\(stats.total)")
                    .font(.caption)
                    .foregroundColor(stats.playable > 0 ? Palette.secondary : Palette.accent)
            }
        }
    }

    private var loadingState: some View {
        let entryID = store.activeEntry?.id ?? UUID()
        let isRefreshing = store.refreshingIDs.contains(entryID)
        let hasRaw = (store.activeEntry?.raw?.isEmpty == false)
        let showSpinner = isRefreshing || (!hasRaw && store.lastError == nil)
        return VStack(spacing: 14) {
            if showSpinner {
                ProgressView("正在加载配置…").tint(Palette.accent).padding(.top, 90)
            } else {
                NoteView(icon: "exclamationmark.triangle", title: "配置加载失败", message: store.lastError ?? "请检查网络后重试")
                    .padding(.top, 50)
                Button("重新加载") {
                    if let id = store.activeEntry?.id { Task { await store.refresh(id) } }
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.accent)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - 继续观看

    private var historyRail: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "继续观看")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(store.history.prefix(12))) { item in
                        Button {
                            openFromHistory(item)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Color.clear
                                    .aspectRatio(16.0 / 9.0, contentMode: .fit)
                                    .frame(width: 150)
                                    .overlay(RemoteImage(url: item.pic))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(alignment: .bottom) {
                                        if item.duration > 0 {
                                            GeometryReader { geo in
                                                ZStack(alignment: .leading) {
                                                    Capsule().fill(Color.white.opacity(0.25))
                                                    Capsule().fill(Palette.accent)
                                                        .frame(width: geo.size.width * CGFloat(min(max(item.position / item.duration, 0), 1)))
                                                }
                                            }
                                            .frame(height: 3)
                                            .padding(.horizontal, 6)
                                            .padding(.bottom, 5)
                                        }
                                    }
                                Text(item.name)
                                    .font(.footnote)
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                    .frame(width: 150, alignment: .leading)
                                Text("看到 \(item.episodeName)")
                                    .font(.caption2)
                                    .foregroundColor(Palette.secondary)
                                    .lineLimit(1)
                                    .frame(width: 150, alignment: .leading)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func openFromHistory(_ item: HistoryItem) {
        guard store.config(item.configID) != nil,
              let site = store.site(configID: item.configID, key: item.siteKey),
              site.isPlayable else {
            alert = AlertMessage(text: "该记录所属的配置或站点已不存在，请先在设置中恢复配置源")
            return
        }
        path.append(.detail(item.configID, item.siteKey, item.vodID))
    }

    // MARK: - 收藏

    private var favoritesRail: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "我的收藏")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(Array(store.favorites.prefix(15))) { item in
                        Button {
                            openFavorite(item)
                        } label: {
                            PosterCard(vod: Vod(id: item.vodID, name: item.name, pic: item.pic, remarks: item.remarks, typeName: "", year: ""))
                                .frame(width: 96)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func openFavorite(_ item: FavoriteItem) {
        guard store.config(item.configID) != nil,
              let site = store.site(configID: item.configID, key: item.siteKey),
              site.isPlayable else {
            alert = AlertMessage(text: "该收藏所属的配置或站点已不存在")
            return
        }
        path.append(.detail(item.configID, item.siteKey, item.vodID))
    }

    // MARK: - 站点列表

    private func siteSection(config: TVBoxConfig, configID: UUID) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionHeader(title: "站点")
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "line.3.horizontal.decrease").font(.caption).foregroundColor(Palette.secondary)
                    TextField("筛选站点", text: $siteFilter)
                        .font(.footnote)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .frame(width: 120)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Palette.card)
                .clipShape(Capsule())
            }

            let sites = filteredSites(config)
            if sites.isEmpty {
                Text("没有匹配的站点").font(.footnote).foregroundColor(Palette.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 106), spacing: 8)], spacing: 8) {
                    ForEach(sites) { site in
                        Button {
                            tapSite(site, configID: configID)
                        } label: {
                            SiteTile(site: site)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if config.stats.playable == 0 {
                Text("该配置的站点全部依赖 Java 蜘蛛（csp_*）等尚未内置的运行时，当前版本无法直接播放。可以切换到其他配置源，或把配置里的采集接口、JS / Python / XBPQ 站点单独整理成新配置。")
                    .font(.caption)
                    .foregroundColor(Palette.secondary)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.card.opacity(0.7))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            } else if config.stats.unsupported > 0 {
                Text("彩色站点由内置引擎运行（采集接口 / JS / Python / XBPQ 规则）；灰色站点需要其他 Java 插件（csp_* 等），点按可查看原因。")
                    .font(.caption2)
                    .foregroundColor(Palette.tertiary)
            }
        }
    }

    private func filteredSites(_ config: TVBoxConfig) -> [Site] {
        let keyword = siteFilter.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if keyword.isEmpty { return config.sites }
        return config.sites.filter { $0.name.lowercased().contains(keyword) || $0.key.lowercased().contains(keyword) }
    }

    private func tapSite(_ site: Site, configID: UUID) {
        if site.isPlayable {
            path.append(.site(configID, site.key))
        } else {
            alert = AlertMessage(text: "「\(site.name)」暂不支持：\(site.unsupportedReason ?? "需要外部插件")。\n\niOS 端没有内置 JVM，csp_* 等 Java 蜘蛛无法直接运行。")
        }
    }
}
