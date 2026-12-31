import SwiftUI

/// 记录页：历史（带进度）/ 收藏 / 追剧 三个分段；历史与收藏支持编辑多选删除，追剧由 `FollowingPanel` 自带筛选与编辑。
/// v2.0.0 起底部导航不再保留「追剧」页签，追剧并入本页第三段。
struct RecordsView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var settings: AppSettings
    var onOpenSettings: () -> Void = {}
    var onSelectTab: (AppTab) -> Void = { _ in }
    var onSearch: (String) -> Void = { _ in }

    @State private var path: [Route] = []
    @State private var segment = 0
    @State private var editMode = false
    @State private var selectedHistory: Set<String> = []
    @State private var selectedFavorites: Set<String> = []
    @State private var alertState: AlertState?
    @State private var navCollapsed = false

    private var favoriteColumns: [GridItem] {
        let count = max(2, min(3, settings.collectColumns))
        return Array(repeating: GridItem(.flexible(), spacing: 12), count: count)
    }

    private var isEmpty: Bool {
        switch segment {
        case 0: return store.history.isEmpty
        case 1: return store.favorites.isEmpty
        default: return store.follows.isEmpty
        }
    }

    private var segmentTitles: [String] {
        ["历史", "收藏", "追剧"]
    }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                PageBackground()
                VStack(spacing: 0) {
                    header
                    SegmentedPill(items: segmentTitles, selection: $segment)
                        .padding(.horizontal, 16)
                        .padding(.top, 2)
                        .padding(.bottom, 6)
                        .onChange(of: segment) { _ in
                            exitEditMode()
                        }
                    content
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                FloatingNavBar(current: .records, collapsed: navCollapsed, onExpand: { navCollapsed = false }, onSelect: onSelectTab)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 4)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { RouteDestinationView(route: $0) }
            .alert(item: $alertState) { item in
                if let confirmTitle = item.confirmTitle, let action = item.action {
                    return Alert(
                        title: Text(item.title),
                        message: Text(item.message),
                        primaryButton: .destructive(Text(confirmTitle)) { action() },
                        secondaryButton: .cancel(Text("取消"))
                    )
                }
                return Alert(title: Text(item.title), message: Text(item.message), dismissButton: .default(Text("好")))
            }
            .onChange(of: store.history.count) { _ in
                let ids = Set(store.history.map { $0.id })
                selectedHistory = selectedHistory.intersection(ids)
                if editMode, segment == 0, store.history.isEmpty { editMode = false }
            }
            .onChange(of: store.favorites.count) { _ in
                let ids = Set(store.favorites.map { $0.id })
                selectedFavorites = selectedFavorites.intersection(ids)
                if editMode, segment == 1, store.favorites.isEmpty { editMode = false }
            }
        }
    }

    // MARK: - 顶栏

    private var header: some View {
        HStack(alignment: .center, spacing: 8) {
            Text("记录")
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .foregroundColor(Palette.text)
            Spacer()
            // 追剧分段的筛选与编辑按钮在 FollowingPanel 内自带，这里只服务历史 / 收藏
            if segment != 2, !isEmpty {
                GlassCircleButton(systemName: editMode ? "checkmark" : "pencil") {
                    toggleEditMode()
                }
                GlassCircleButton(systemName: "trash") {
                    requestDelete()
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 8)
    }

    // MARK: - 内容

    @ViewBuilder
    private var content: some View {
        switch segment {
        case 0:
            historyContent
        case 1:
            favoritesContent
        default:
            FollowingPanel(onOpenSettings: onOpenSettings, navCollapsed: $navCollapsed, onOpen: { route in
                path.append(route)
            })
        }
    }

    @ViewBuilder
    private var historyContent: some View {
        if store.history.isEmpty {
            let noConfig = store.activeEntry == nil
            let actionTitle: String? = noConfig ? "去设置" : nil
            let action: (() -> Void)? = noConfig ? { onOpenSettings() } : nil
            NoteView(
                icon: "clock.arrow.circlepath",
                title: "还没有观看记录",
                message: "播放过的内容会出现在这里，点播放按钮可继续上次的进度",
                actionTitle: actionTitle,
                action: action
            )
        } else {
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 12) {
                    ForEach(store.history) { item in
                        historyCard(item)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .tracksNavCollapse($navCollapsed)
        }
    }

    private func historyCard(_ item: HistoryItem) -> some View {
        let selected = selectedHistory.contains(item.id)
        let pct = progressPercent(position: item.position, duration: item.duration)
        return HStack(spacing: 12) {
            Color.clear
                .frame(width: 68, height: 96)
                .overlay(RemoteImage(url: item.pic))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            if editMode {
                Button {
                    toggleHistorySelection(item.id)
                } label: {
                    HStack {
                        historyInfo(item, pct: pct)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(selected ? Palette.accent : Palette.tertiary)
            } else {
                Button {
                    openHistory(item, resume: false)
                } label: {
                    HStack {
                        historyInfo(item, pct: pct)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Button {
                    openHistory(item, resume: true)
                } label: {
                    Image(systemName: "play.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(Palette.accent))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .cardStyle(radius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(editMode && selected ? Palette.accent : Color.clear, lineWidth: 2)
        )
    }

    private func historyInfo(_ item: HistoryItem, pct: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(item.name)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(Palette.text)
                .lineLimit(1)
            Text(subtitleText(item, pct: pct))
                .font(.system(size: 13))
                .foregroundColor(Palette.secondary)
                .lineLimit(1)
            if item.duration > 0 {
                HStack(spacing: 8) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Palette.cardHi)
                            Capsule()
                                .fill(Palette.accent)
                                .frame(width: max(4, geo.size.width * CGFloat(pct) / 100))
                        }
                    }
                    .frame(height: 5)
                    Text("\(pct)%")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Palette.accent)
                }
            }
            Text("\(relativeTimeText(item.date)) · \(item.siteName)")
                .font(.system(size: 12))
                .foregroundColor(Palette.tertiary)
                .lineLimit(1)
        }
    }

    private func subtitleText(_ item: HistoryItem, pct: Int) -> String {
        if item.duration > 0 {
            let name = item.episodeName.isEmpty ? "上次看到" : item.episodeName
            return "\(name) · 看到 \(pct)%"
        }
        return item.episodeName.isEmpty ? "上次观看" : item.episodeName
    }

    @ViewBuilder
    private var favoritesContent: some View {
        if store.favorites.isEmpty {
            NoteView(
                icon: "heart",
                title: "还没有收藏",
                message: "在影片详情页点「收藏」，之后可以在这里快速找到"
            )
        } else {
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: favoriteColumns, spacing: 18) {
                    ForEach(store.favorites) { item in
                        favoriteCell(item)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 16)
            }
            .tracksNavCollapse($navCollapsed)
        }
    }

    private func favoriteCell(_ item: FavoriteItem) -> some View {
        let selected = selectedFavorites.contains(item.id)
        let vod = Vod(id: item.vodID, name: item.name, pic: item.pic, remarks: item.remarks, typeName: "", year: "")
        return Button {
            if editMode {
                toggleFavoriteSelection(item.id)
            } else {
                openFavorite(item)
            }
        } label: {
            PosterCard(vod: vod)
                .overlay(alignment: .topTrailing) {
                    if editMode {
                        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 22))
                            .foregroundColor(selected ? Palette.accent : .white)
                            .shadow(color: Color.black.opacity(0.45), radius: 3)
                            .padding(6)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    // MARK: - 编辑与删除

    @MainActor
    private func toggleEditMode() {
        editMode.toggle()
        if !editMode {
            selectedHistory = []
            selectedFavorites = []
        }
    }

    @MainActor
    private func exitEditMode() {
        editMode = false
        selectedHistory = []
        selectedFavorites = []
    }

    @MainActor
    private func toggleHistorySelection(_ id: String) {
        if selectedHistory.contains(id) {
            selectedHistory.remove(id)
        } else {
            selectedHistory.insert(id)
        }
    }

    @MainActor
    private func toggleFavoriteSelection(_ id: String) {
        if selectedFavorites.contains(id) {
            selectedFavorites.remove(id)
        } else {
            selectedFavorites.insert(id)
        }
    }

    @MainActor
    private func requestDelete() {
        if segment == 0 {
            if editMode {
                guard !selectedHistory.isEmpty else {
                    alertState = AlertState(title: "提示", message: "请先选择要删除的记录")
                    return
                }
                let ids = selectedHistory
                alertState = AlertState(
                    title: "删除所选记录",
                    message: "将删除选中的 \(ids.count) 条观看记录，操作不可撤销。",
                    confirmTitle: "删除",
                    action: {
                        ids.forEach { store.removeHistory($0) }
                        selectedHistory = []
                        if store.history.isEmpty { editMode = false }
                    }
                )
            } else {
                alertState = AlertState(
                    title: "清空观看历史",
                    message: "将清空全部 \(store.history.count) 条观看记录，操作不可撤销。",
                    confirmTitle: "清空",
                    action: {
                        store.clearHistory()
                        exitEditMode()
                    }
                )
            }
        } else {
            if editMode {
                guard !selectedFavorites.isEmpty else {
                    alertState = AlertState(title: "提示", message: "请先选择要删除的收藏")
                    return
                }
                let ids = selectedFavorites
                alertState = AlertState(
                    title: "删除所选收藏",
                    message: "将删除选中的 \(ids.count) 条收藏，操作不可撤销。",
                    confirmTitle: "删除",
                    action: {
                        store.removeFavorites(ids: ids)
                        selectedFavorites = []
                        if store.favorites.isEmpty { editMode = false }
                    }
                )
            } else {
                alertState = AlertState(
                    title: "清空收藏",
                    message: "将清空全部 \(store.favorites.count) 条收藏，操作不可撤销。",
                    confirmTitle: "清空",
                    action: {
                        store.clearFavorites()
                        exitEditMode()
                    }
                )
            }
        }
    }

    // MARK: - 打开条目

    @MainActor
    private func openHistory(_ item: HistoryItem, resume: Bool) {
        guard store.config(item.configID) != nil,
              let site = store.site(configID: item.configID, key: item.siteKey),
              site.isPlayable else {
            alertState = AlertState(title: "提示", message: "该记录所属的配置或站点已不存在，请先到设置里恢复配置源。")
            return
        }
        if resume {
            path.append(.resume(item.configID, item.siteKey, item.vodID))
        } else {
            path.append(.detail(item.configID, item.siteKey, item.vodID))
        }
    }

    @MainActor
    private func openFavorite(_ item: FavoriteItem) {
        guard store.config(item.configID) != nil,
              let site = store.site(configID: item.configID, key: item.siteKey),
              site.isPlayable else {
            alertState = AlertState(title: "提示", message: "该收藏所属的配置或站点已不存在，请先到设置里恢复配置源。")
            return
        }
        path.append(.detail(item.configID, item.siteKey, item.vodID))
    }
}

/// 记录 / 追剧页共用的提示与确认弹窗状态。
struct AlertState: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    var confirmTitle: String? = nil
    var action: (() -> Void)? = nil
}
