import SwiftUI

enum SettingsRoute: Hashable {
    case sources
    case appearance
    case playback
    case preference
    case data
    case diagnostics
    case sourceCheck
    case about
}

private enum SettingsTarget: Hashable {
    case route(SettingsRoute)
    case action(String)
}

private struct SettingEntry: Identifiable {
    let id: String
    let icon: String
    let tint: Color
    let title: String
    let subtitle: String
    let target: SettingsTarget
}

private struct SettingsPage<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        ZStack {
            PageBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    content
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 30)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

private struct GroupLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .bold))
            .foregroundColor(Palette.secondary)
            .padding(.horizontal, 4)
            .padding(.top, 4)
    }
}

private struct InfoCard: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundColor(Palette.secondary)
            .lineSpacing(3)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.card))
    }
}

// MARK: - 设置首页

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var settings: AppSettings
    var onOpenLive: () -> Void = {}
    var onSelectTab: (AppTab) -> Void = { _ in }
    var onSearch: (String) -> Void = { _ in }

    @State private var query = ""
    @State private var cacheText = ""
    @State private var alertState: AlertState?

    private var appVersion: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.2.0"
    }

    private var entries: [SettingEntry] {
        [
            SettingEntry(id: "sources", icon: "play.circle.fill", tint: .blue, title: "点播", subtitle: "配置源、站点列表与引擎覆盖", target: .route(.sources)),
            SettingEntry(id: "live", icon: "play.tv.fill", tint: .green, title: "直播", subtitle: "直播源与频道", target: .action("live")),
            SettingEntry(id: "appearance", icon: "paintpalette.fill", tint: .orange, title: "外观设置", subtitle: "外观模式、主题色、收藏列数", target: .route(.appearance)),
            SettingEntry(id: "playback", icon: "puzzlepiece.fill", tint: .blue, title: "播放设置", subtitle: "默认解析线路与多内核选择", target: .route(.playback)),
            SettingEntry(id: "preference", icon: "slider.horizontal.3", tint: .teal, title: "偏好设置", subtitle: "默认启动页", target: .route(.preference)),
            SettingEntry(id: "data", icon: "internaldrive.fill", tint: .purple, title: "数据管理", subtitle: "观看历史、收藏、追剧与缓存", target: .route(.data)),
            SettingEntry(id: "cache", icon: "trash.fill", tint: .gray, title: "清除缓存", subtitle: "清理图片与网络请求缓存", target: .action("cache")),
            SettingEntry(id: "diagnostics", icon: "stethoscope", tint: .red, title: "诊断日志", subtitle: "解码器探测、播放与崩溃日志", target: .route(.diagnostics)),
            SettingEntry(id: "sourceCheck", icon: "waveform.path.ecg", tint: .teal, title: "源检查", subtitle: "配置源 / 多仓子源连通性与解析诊断", target: .route(.sourceCheck)),
            SettingEntry(id: "about", icon: "info.circle.fill", tint: .indigo, title: "关于", subtitle: "版本与说明", target: .route(.about)),
        ]
    }

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var mainEntries: [SettingEntry] {
        Array(entries.prefix(5))
    }

    private var moreEntries: [SettingEntry] {
        Array(entries.dropFirst(5))
    }

    private var filteredEntries: [SettingEntry] {
        guard !trimmedQuery.isEmpty else { return [] }
        let keyword = trimmedQuery.lowercased()
        return entries.filter { $0.title.lowercased().contains(keyword) || $0.subtitle.lowercased().contains(keyword) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PageBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("设置")
                            .font(.system(size: 34, weight: .heavy, design: .rounded))
                            .foregroundColor(Palette.text)
                            .padding(.horizontal, 4)
                            .padding(.top, 6)

                        searchField

                        if trimmedQuery.isEmpty {
                            appCard
                            rowsCard(mainEntries)
                            rowsCard(moreEntries)
                        } else if filteredEntries.isEmpty {
                            NoteView(icon: "magnifyingglass", title: "没有匹配的设置项", message: "换个关键词试试")
                        } else {
                            rowsCard(filteredEntries)
                        }
                        Color.clear.frame(height: 16)
                    }
                    .padding(.horizontal, 16)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                FloatingNavBar(current: .settings, onSelect: onSelectTab, onLive: onOpenLive)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 4)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SettingsRoute.self) { route in
                switch route {
                case .sources: SourcesSettingsView()
                case .appearance: AppearanceSettingsView()
                case .playback: PlaybackSettingsView()
                case .preference: PreferenceSettingsView()
                case .data: DataSettingsView()
                case .diagnostics: DiagnosticsSettingsView()
                case .sourceCheck: SourceCheckSettingsView()
                case .about: AboutSettingsView()
                }
            }
            .alert(item: $alertState) { item in
                Alert(title: Text(item.title), message: Text(item.message), dismissButton: .default(Text("好")))
            }
            .onAppear { refreshCacheText() }
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundColor(Palette.secondary)
            TextField("搜索设置项", text: $query)
                .foregroundColor(Palette.text)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill").foregroundColor(Palette.tertiary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 46)
        .background(Capsule().fill(Palette.card))
        .overlay(Capsule().strokeBorder(Palette.stroke.opacity(0.6), lineWidth: 0.8))
    }

    private var appCard: some View {
        NavigationLink(value: SettingsRoute.about) {
            HStack(spacing: 14) {
                Image("AppLogo")
                    .resizable()
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: Color.black.opacity(0.12), radius: 6, y: 2)
                VStack(alignment: .leading, spacing: 3) {
                    Text("VBoxTV")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(Palette.text)
                    Text("版本 \(appVersion)")
                        .font(.system(size: 13))
                        .foregroundColor(Palette.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Palette.tertiary)
            }
            .padding(14)
            .cardStyle(radius: 22)
        }
        .buttonStyle(.plain)
    }

    private func rowsCard(_ list: [SettingEntry]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(list.enumerated()), id: \.element.id) { entry in
                rowView(entry.element)
                if entry.offset < list.count - 1 {
                    Divider().padding(.leading, 60)
                }
            }
        }
        .cardStyle(radius: 20)
    }

    @ViewBuilder
    private func rowView(_ entry: SettingEntry) -> some View {
        switch entry.target {
        case .route(let route):
            NavigationLink(value: route) {
                rowContent(entry)
            }
            .buttonStyle(.plain)
        case .action(let name):
            Button {
                handleAction(name)
            } label: {
                rowContent(entry)
            }
            .buttonStyle(.plain)
        }
    }

    private func rowContent(_ entry: SettingEntry) -> some View {
        HStack(spacing: 12) {
            Image(systemName: entry.icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(entry.tint)
                .frame(width: 34, height: 34)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(entry.tint.opacity(0.14)))
            VStack(alignment: .leading, spacing: 1) {
                Text(entry.title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Palette.text)
                Text(entry.subtitle)
                    .font(.system(size: 11))
                    .foregroundColor(Palette.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            if entry.id == "cache", !cacheText.isEmpty {
                Text(cacheText)
                    .font(.system(size: 13))
                    .foregroundColor(Palette.secondary)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Palette.tertiary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    @MainActor
    private func handleAction(_ name: String) {
        if name == "live" {
            onOpenLive()
        } else if name == "cache" {
            URLCache.shared.removeAllCachedResponses()
            refreshCacheText()
            alertState = AlertState(title: "已清除缓存", message: "已清理图片与网络请求缓存，配置源缓存、观看历史、收藏与追剧不受影响。")
        }
    }

    @MainActor
    private func refreshCacheText() {
        let bytes = URLCache.shared.currentDiskUsage + URLCache.shared.currentMemoryUsage
        cacheText = formatBytes(bytes)
    }

    private func formatBytes(_ bytes: Int) -> String {
        if bytes >= 1024 * 1024 { return String(format: "%.1fMB", Double(bytes) / 1048576.0) }
        if bytes >= 1024 { return String(format: "%.0fKB", Double(bytes) / 1024.0) }
        return "\(bytes)B"
    }
}

// MARK: - 点播 / 配置源管理

private struct SourcesSettingsView: View {
    @EnvironmentObject private var store: AppStore

    @State private var showAdd = false
    @State private var newURL = ""
    @State private var adding = false
    @State private var addError: String?
    @State private var alertState: AlertState?

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd HH:mm"
        return formatter
    }()

    var body: some View {
        SettingsPage("点播") {
            GroupLabel(text: "配置源")
            VStack(spacing: 0) {
                ForEach(Array(store.entries.enumerated()), id: \.element.id) { entry in
                    configRow(entry.element)
                    if entry.offset < store.entries.count - 1 {
                        Divider().padding(.leading, 44)
                    }
                }
                Divider().padding(.leading, 44)
                Button {
                    newURL = ""
                    addError = nil
                    showAdd = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "plus.circle.fill").foregroundColor(Palette.accent)
                        Text("添加配置源")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Palette.accent)
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .cardStyle(radius: 20)

            InfoCard(text: "支持 TVBox 标准 JSON（sites / lives / parses / spider）。点按圆形按钮切换当前配置；右侧箭头刷新，垃圾桶删除；相对路径（./js/…、./lib/…）会按配置地址自动补全。")

            if let entry = store.activeEntry, let config = store.config(entry.id) {
                if config.isMultiRepo {
                    multiRepoCard(entry: entry, config: config)
                } else {
                    coverageCard(entry: entry, config: config)
                }
            }
        }
        .sheet(isPresented: $showAdd) { addSheet }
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
    }

    private func configRow(_ entry: ConfigEntry) -> some View {
        HStack(spacing: 6) {
            Button {
                store.setActive(entry.id)
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: entry.id == store.activeEntry?.id ? "largecircle.fill.circle" : "circle")
                        .foregroundColor(entry.id == store.activeEntry?.id ? Palette.accent : Palette.tertiary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.name)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Palette.text)
                            .lineLimit(1)
                        Text(entry.url)
                            .font(.system(size: 11))
                            .foregroundColor(Palette.tertiary)
                            .lineLimit(1)
                        Text(statusLine(entry))
                            .font(.system(size: 11))
                            .foregroundColor(Palette.secondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if store.refreshingIDs.contains(entry.id) {
                ProgressView().scaleEffect(0.7)
            } else {
                Button {
                    Task { await store.refresh(entry.id) }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Palette.accent)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)
            }

            Button {
                alertState = AlertState(
                    title: "删除配置源",
                    message: "将删除「\(entry.name)」以及它名下的收藏、观看记录与追剧，操作不可撤销。",
                    confirmTitle: "删除",
                    action: { store.remove(entry.id) }
                )
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Palette.tertiary)
                    .frame(width: 30, height: 32)
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, 14)
        .padding(.trailing, 8)
        .padding(.vertical, 10)
    }

    private func statusLine(_ entry: ConfigEntry) -> String {
        var parts: [String] = []
        if let config = store.config(entry.id) {
            if config.isMultiRepo {
                parts.append("多仓 · \(config.repos.count) 个仓库")
            } else {
                let stats = config.stats
                parts.append("站点 \(stats.total)（可用 \(stats.playable)）")
                parts.append("直播 \(config.lives.count)")
                parts.append("解析 \(config.parses.count)")
            }
        } else if store.refreshingIDs.contains(entry.id) {
            parts.append("刷新中…")
        } else {
            parts.append("尚未加载")
        }
        if let updated = entry.updatedAt {
            parts.append("更新于 \(SourcesSettingsView.dateFormatter.string(from: updated))")
        }
        return parts.joined(separator: " · ")
    }

    private func multiRepoCard(entry: ConfigEntry, config: TVBoxConfig) -> some View {
        let base = HTTP.makeURL(entry.url) ?? config.sourceURL
        return VStack(alignment: .leading, spacing: 12) {
            GroupLabel(text: "多仓子仓库（\(config.repos.count)）")
            VStack(spacing: 0) {
                ForEach(Array(config.repos.enumerated()), id: \.element.id) { item in
                    let resolved = resolveURLString(item.element.url, base: base)
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.element.name)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Palette.text)
                                .lineLimit(1)
                            Text(resolved)
                                .font(.system(size: 10))
                                .foregroundColor(Palette.tertiary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                        Spacer(minLength: 0)
                        if store.importingRepos.contains(resolved) {
                            ProgressView().scaleEffect(0.7)
                        } else if store.entries.contains(where: { $0.url == resolved }) {
                            Text("已添加")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.green)
                        } else {
                            Button("导入并切换") {
                                Task {
                                    if let error = await store.importRepo(item.element, from: entry) {
                                        alertState = AlertState(title: "导入仓库失败", message: error)
                                    }
                                }
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Palette.accent)
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    if item.offset < config.repos.count - 1 {
                        Divider().padding(.leading, 14)
                    }
                }
            }
            .cardStyle(radius: 18)
            Text("多仓源本身不包含站点，点「导入并切换」会把对应子仓库加入配置源并设为当前源。也可以在首页多仓选择页直接挑选。")
                .font(.system(size: 11))
                .foregroundColor(Palette.tertiary)
        }
    }

    private func coverageCard(entry: ConfigEntry, config: TVBoxConfig) -> some View {
        let stats = config.stats
        return VStack(alignment: .leading, spacing: 12) {
            GroupLabel(text: "引擎覆盖 · \(entry.name)")
            VStack(spacing: 10) {
                HStack(spacing: 6) {
                    StatBox(value: "\(stats.cms)", label: "采集", color: .green)
                    StatBox(value: "\(stats.js)", label: "JS", color: .blue)
                    StatBox(value: "\(stats.py)", label: "Python", color: .purple)
                    StatBox(value: "\(stats.xbpq)", label: "XBPQ", color: .teal)
                    StatBox(value: "\(stats.unsupported)", label: "需插件", color: .orange)
                }
                Text("「采集」是苹果 CMS 风格的 JSON 接口（type 0/1/4）；「JS」通过内置 JavaScriptCore 运行 drpy / ESM 蜘蛛；「Python」通过内嵌 CPython 3.13 运行 tvbox-py 契约的 .py 蜘蛛；「XBPQ」是原生 Swift 实现的 csp_XBPQ 规则引擎；其余 Java jar（csp_AppV7、csp_Bili 等）没有对应运行时，会置灰。")
                    .font(.system(size: 12))
                    .foregroundColor(Palette.secondary)
                    .lineSpacing(3)
                if let spider = config.spider, !spider.isEmpty {
                    Text("spider：\(spider)")
                        .font(.system(size: 11))
                        .foregroundColor(Palette.tertiary)
                        .lineLimit(1)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle(radius: 20)
        }
        .padding(.top, 6)
    }

    private var addSheet: some View {
        NavigationStack {
            ZStack {
                PageBackground()
                VStack(alignment: .leading, spacing: 14) {
                    Text("配置地址")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Palette.secondary)
                        .padding(.horizontal, 4)
                    TextField("https://example.com/tvbox.json", text: $newURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                        .foregroundColor(Palette.text)
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Palette.card))

                    if let addError = addError {
                        Text(addError)
                            .font(.system(size: 13))
                            .foregroundColor(Palette.danger)
                            .padding(.horizontal, 4)
                    }

                    Button {
                        Task { await submitAdd() }
                    } label: {
                        HStack {
                            if adding {
                                ProgressView().tint(.white)
                            } else {
                                Text("拉取并添加").font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Capsule().fill(newURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Palette.tertiary : Palette.accent))
                    }
                    .buttonStyle(.plain)
                    .disabled(adding || newURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    InfoCard(text: "添加后会立即拉取并校验 JSON 结构；相对路径（如 ./js/xxx.json、./lib/iptv.m3u）会按配置地址自动补全。")
                    Spacer(minLength: 0)
                }
                .padding(16)
            }
            .navigationTitle("添加配置源")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { showAdd = false }
                }
            }
        }
    }

    @MainActor
    private func submitAdd() async {
        adding = true
        addError = nil
        let error = await store.addConfig(urlString: newURL)
        adding = false
        if let error = error {
            addError = error
        } else {
            showAdd = false
            newURL = ""
        }
    }
}

// MARK: - 外观设置

private struct AppearanceSettingsView: View {
    @EnvironmentObject private var settings: AppSettings

    private var appearanceIndex: Binding<Int> {
        Binding(
            get: { AppSettings.Appearance.allCases.firstIndex(of: settings.appearance) ?? 0 },
            set: { index in
                let all = AppSettings.Appearance.allCases
                let safe = min(max(index, 0), all.count - 1)
                settings.appearance = all[safe]
            }
        )
    }

    private var columnIndex: Binding<Int> {
        Binding(
            get: { settings.collectColumns == 2 ? 0 : 1 },
            set: { settings.collectColumns = $0 == 0 ? 2 : 3 }
        )
    }

    private let swatches: [AppSettings.AccentChoice] = AppSettings.AccentChoice.allCases

    var body: some View {
        SettingsPage("外观设置") {
            VStack(alignment: .leading, spacing: 10) {
                GroupLabel(text: "外观模式")
                SegmentedPill(items: AppSettings.Appearance.allCases.map { $0.label }, selection: appearanceIndex)
            }
            .padding(.top, 4)

            VStack(alignment: .leading, spacing: 12) {
                GroupLabel(text: "主题色")
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                    ForEach(swatches) { choice in
                        Button {
                            settings.accent = choice
                        } label: {
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: choice.hex))
                                        .frame(width: 46, height: 46)
                                    if settings.accent == choice {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                                .padding(4)
                                .overlay(Circle().strokeBorder(settings.accent == choice ? Color(hex: choice.hex) : Color.clear, lineWidth: 2))
                                Text(choice.label)
                                    .font(.system(size: 12, weight: settings.accent == choice ? .semibold : .regular))
                                    .foregroundColor(settings.accent == choice ? Palette.text : Palette.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.card))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                GroupLabel(text: "收藏页海报列数")
                SegmentedPill(items: ["2 列", "3 列"], selection: columnIndex)
            }

            InfoCard(text: "「外观模式」控制整体深浅色；深色模式使用更深的底色与更克制的玻璃高光 / 描边，避免夜间发灰与刺眼。主题色会应用到按钮、进度条与选中态。")
        }
    }
}

// MARK: - 播放设置

private struct PlaybackSettingsView: View {
    @EnvironmentObject private var store: AppStore
    @AppStorage("preferredParse") private var preferredParse = ""
    @AppStorage("player.autoFallbackMPV") private var autoFallbackMPV = true
    @AppStorage("player.engine") private var enginePreference = "auto"
    @AppStorage("player.preferMPV") private var preferMPVLegacy = false
    @AppStorage("mpv.safety.level") private var mpvSafetyLevel = 0

    private var currentEnginePreference: EnginePreference {
        if let pref = EnginePreference(rawValue: enginePreference) { return pref }
        return preferMPVLegacy ? .mpv : .auto
    }

    var body: some View {
        SettingsPage("播放设置") {
            GroupLabel(text: "默认解析线路")
            if let config = store.activeConfig, !config.parses.isEmpty {
                VStack(spacing: 0) {
                    parseRow(name: "", title: "不指定", subtitle: "每次都手动选择解析方式")
                    ForEach(Array(config.parses.enumerated()), id: \.element.id) { entry in
                        Divider().padding(.leading, 44)
                        parseRow(name: entry.element.name, title: entry.element.name, subtitle: parseTypeLabel(entry.element.type))
                    }
                }
                .cardStyle(radius: 20)
            } else {
                InfoCard(text: "当前配置未提供解析线路，非直链播放时将直接进入网页嗅探。")
            }

            InfoCard(text: "播放地址不是 m3u8 / mp4 等直链时会弹出解析选择：可选用配置里的解析线路（type 1 的 JSON 解析会先尝试直接取直链，其余在网页中嗅探），或直接网页嗅探。默认解析线路会在列表里标出「默认」。")

            GroupLabel(text: "播放内核（多内核自动选择）")
            VStack(spacing: 0) {
                ForEach(Array(EnginePreference.allCases.enumerated()), id: \.element.id) { entry in
                    engineRow(entry.element)
                    if entry.offset < EnginePreference.allCases.count - 1 {
                        Divider().padding(.leading, 44)
                    }
                }

                Divider().padding(.leading, 14)

                Toggle(isOn: $autoFallbackMPV) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("失败自动回退")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Palette.text)
                        Text("自动选择时：AVPlayer 不支持的封装 / 编码（MKV、FLV、TS、AV1/VP9/VVC、Dolby Vision、无参数集 hev1 等），或 AVPlayer 打开失败、25 秒起播超时就切到 libmpv；libmpv 硬解启动失败 / 出错 / 18 秒未出画时再降级到 libmpv 软解。")
                            .font(.system(size: 11))
                            .foregroundColor(Palette.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .tint(Palette.accent)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
            }
            .cardStyle(radius: 20)

            InfoCard(text: "自动选择（推荐）：AVPlayer 优先（保留画中画与 AirPlay 2），探测发现不支持时直接用 libmpv 硬解，硬解异常再降级 libmpv 软解。手动指定内核后不再自动切换，适合排障或固定偏好。\n\n4K / HDR 不做清晰度限制，按原始最高画质播放；MP4 直链会先解析容器盒（编码 / 位深 / HDR / 参数集），hev1 通过本机中继改写为 hvc1 后再交给 AVPlayer。")

            GroupLabel(text: "libmpv 兼容状态")
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: mpvSafetyLevel == 0 ? "checkmark.shield" : "exclamationmark.shield")
                        .foregroundColor(mpvSafetyLevel == 0 ? Palette.secondary : Palette.accent)
                        .padding(.top, 1)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(mpvSafetyLevel == 0 ? "正常" : (mpvSafetyLevel == 1 ? "已降级为仅软解" : "已停用 libmpv"))
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Palette.text)
                        Text(MPVSafety.label(level: mpvSafetyLevel))
                            .font(.system(size: 11))
                            .foregroundColor(Palette.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)

                if mpvSafetyLevel > 0 {
                    Divider().padding(.leading, 14)
                    Button {
                        Haptics.tap()
                        MPVSafety.reset()
                        mpvSafetyLevel = 0
                        Diag.log("mpv: safety level reset by user")
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.counterclockwise")
                                .foregroundColor(Palette.accent)
                            Text("重置 libmpv 兼容状态")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Palette.accent)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .cardStyle(radius: 20)

            InfoCard(text: "真机硬解使用 VideoToolbox copy 模式（仍是硬件解码，避开零拷贝互操作的兼容问题），渲染上下文优先 OpenGL ES 3。若某次 libmpv 在起播 / 早播阶段被系统强杀，下次启动会自动降级：标准硬解 → 仅软解 → 停用 libmpv（只走 AVPlayer），避免反复闪退；确认问题已解决后可点上方按钮恢复。libmpv 播放切到后台会自动暂停（系统不允许后台执行 OpenGL）。")

            InfoCard(text: "若播放异常，请到「设置 → 诊断日志」分享日志：日志里会记录 `box probe:`、`engine:`（内核选择 / 回退原因，如 fallback:mpv-error、fallback:hw-timeout）与 `mpv:` 事件。")
        }
    }

    private func engineRow(_ pref: EnginePreference) -> some View {
        let selected = currentEnginePreference == pref
        return Button {
            Haptics.select()
            enginePreference = pref.rawValue
            if pref != .auto || preferMPVLegacy { preferMPVLegacy = false }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                    .foregroundColor(selected ? Palette.accent : Palette.tertiary)
                    .padding(.top, 1)
                VStack(alignment: .leading, spacing: 3) {
                    Text(pref.label)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Palette.text)
                    Text(pref.detail)
                        .font(.system(size: 11))
                        .foregroundColor(Palette.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func parseRow(name: String, title: String, subtitle: String) -> some View {
        Button {
            preferredParse = name
        } label: {
            HStack(spacing: 10) {
                Image(systemName: preferredParse == name ? "largecircle.fill.circle" : "circle")
                    .foregroundColor(preferredParse == name ? Palette.accent : Palette.tertiary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Palette.text)
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(Palette.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
}

// MARK: - 偏好设置

private struct PreferenceSettingsView: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        SettingsPage("偏好设置") {
            GroupLabel(text: "默认启动页")
            VStack(spacing: 0) {
                ForEach(Array(AppSettings.StartTab.allCases.enumerated()), id: \.element.id) { entry in
                    Button {
                        settings.startTab = entry.element
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: settings.startTab == entry.element ? "largecircle.fill.circle" : "circle")
                                .foregroundColor(settings.startTab == entry.element ? Palette.accent : Palette.tertiary)
                            Text(entry.element.label)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Palette.text)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 13)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if entry.offset < AppSettings.StartTab.allCases.count - 1 {
                        Divider().padding(.leading, 44)
                    }
                }
            }
            .cardStyle(radius: 20)

            InfoCard(text: "「默认启动页」决定每次打开 App 时先进入哪个页面：首页、记录或设置。追剧已并入「记录 → 追剧」分段。")
        }
    }
}

// MARK: - 数据管理

private struct DataSettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var alertState: AlertState?
    @State private var cacheText = "0B"

    var body: some View {
        SettingsPage("数据管理") {
            GroupLabel(text: "本机数据")
            VStack(spacing: 0) {
                dataRow(icon: "clock.arrow.circlepath", tint: .blue, title: "清空观看历史", trailing: "\(store.history.count) 条") {
                    alertState = AlertState(
                        title: "清空观看历史",
                        message: "将清空全部 \(store.history.count) 条观看记录与续播进度，操作不可撤销。",
                        confirmTitle: "清空",
                        action: { store.clearHistory() }
                    )
                }
                Divider().padding(.leading, 56)
                dataRow(icon: "heart", tint: .pink, title: "清空收藏", trailing: "\(store.favorites.count) 条") {
                    alertState = AlertState(
                        title: "清空收藏",
                        message: "将清空全部 \(store.favorites.count) 条收藏，操作不可撤销。",
                        confirmTitle: "清空",
                        action: { store.clearFavorites() }
                    )
                }
                Divider().padding(.leading, 56)
                dataRow(icon: "calendar.badge.clock", tint: .orange, title: "清空追剧", trailing: "\(store.follows.count) 部") {
                    alertState = AlertState(
                        title: "清空追剧",
                        message: "将清空全部 \(store.follows.count) 部追剧清单，操作不可撤销。",
                        confirmTitle: "清空",
                        action: { store.clearFollows() }
                    )
                }
                Divider().padding(.leading, 56)
                dataRow(icon: "trash", tint: .gray, title: "清除缓存", trailing: cacheText) {
                    URLCache.shared.removeAllCachedResponses()
                    refreshCache()
                    alertState = AlertState(title: "已清除缓存", message: "已清理图片与网络请求缓存，配置源缓存与观看数据不受影响。")
                }
            }
            .cardStyle(radius: 20)

            InfoCard(text: "配置缓存、观看历史、收藏与追剧数据仅保存在本机 Application Support 目录，不会上传到任何服务器；卸载 App 即会一并清除。")
        }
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
        .onAppear { refreshCache() }
    }

    private func dataRow(icon: String, tint: Color, title: String, trailing: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(tint)
                    .frame(width: 32, height: 32)
                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(tint.opacity(0.14)))
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Palette.text)
                Spacer(minLength: 0)
                Text(trailing)
                    .font(.system(size: 13))
                    .foregroundColor(Palette.secondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @MainActor
    private func refreshCache() {
        let bytes = URLCache.shared.currentDiskUsage + URLCache.shared.currentMemoryUsage
        cacheText = formatBytes(bytes)
    }

    private func formatBytes(_ bytes: Int) -> String {
        if bytes >= 1024 * 1024 { return String(format: "%.1fMB", Double(bytes) / 1048576.0) }
        if bytes >= 1024 { return String(format: "%.0fKB", Double(bytes) / 1024.0) }
        return "\(bytes)B"
    }
}

// MARK: - 源检查

private struct SourceCheckSettingsView: View {
    @EnvironmentObject private var store: AppStore

    @State private var results: [SourceCheckResult] = []
    @State private var checking = false
    @State private var checkedAt: Date?

    private var okCount: Int { results.filter { $0.status == .ok }.count }
    private var warnCount: Int { results.filter { $0.status == .warn }.count }
    private var failCount: Int { results.filter { $0.status == .fail }.count }

    var body: some View {
        SettingsPage("源检查") {
            summaryCard
            GroupLabel(text: "检查明细（\(results.count)）")
            if results.isEmpty {
                InfoCard(text: checking ? "正在检查配置源连通性…" : "还没有检查结果，点上方「重新检查」开始。")
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(results.enumerated()), id: \.element.id) { entry in
                        resultRow(entry.element)
                        if entry.offset < results.count - 1 {
                            Divider().padding(.leading, 40)
                        }
                    }
                }
                .cardStyle(radius: 20)
            }
            InfoCard(text: "检查内容：URL 可访问性与 HTTP 状态、响应耗时、返回内容是否为有效 TVBox JSON、可解析站点数量（采集 / JS / Python / XBPQ 可用数）、直播与解析线路数量；多仓源会同时检查每个子仓库。异常会给出具体原因，便于判断是源失效、网络不通还是配置格式问题。")
        }
        .task { await runCheck() }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                StatBox(value: "\(okCount)", label: "正常", color: .green)
                StatBox(value: "\(warnCount)", label: "异常", color: .orange)
                StatBox(value: "\(failCount)", label: "失败", color: .red)
            }
            if let checkedAt = checkedAt {
                Text("最近检查：\(Self.timeFormatter.string(from: checkedAt))")
                    .font(.system(size: 11))
                    .foregroundColor(Palette.secondary)
            }
            HStack(spacing: 10) {
                Button {
                    Task { await runCheck() }
                } label: {
                    HStack(spacing: 6) {
                        if checking { ProgressView().scaleEffect(0.7).tint(.white) }
                        Text(checking ? "检查中…" : "重新检查")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Capsule().fill(Palette.accent))
                }
                .buttonStyle(.plain)
                .disabled(checking)

                if !results.isEmpty {
                    ShareLink(item: SourceChecker.summaryText(results: results)) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Palette.accent)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(Palette.card))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .cardStyle(radius: 20)
    }

    private func resultRow(_ result: SourceCheckResult) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: iconName(result.status))
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color(result.status))
                .frame(width: 20, height: 20)
                .padding(.top, 1)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(result.isChild ? "└ \(result.name)" : result.name)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Palette.text)
                        .lineLimit(2)
                    Spacer(minLength: 0)
                    Text("\(result.latencyMs)ms")
                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                        .foregroundColor(Palette.secondary)
                }
                Text(result.message)
                    .font(.system(size: 12))
                    .foregroundColor(result.status == .ok ? Palette.secondary : color(result.status))
                    .fixedSize(horizontal: false, vertical: true)
                Text(result.url)
                    .font(.system(size: 10))
                    .foregroundColor(Palette.tertiary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private func iconName(_ status: SourceCheckResult.Status) -> String {
        switch status {
        case .ok: return "checkmark.circle.fill"
        case .warn: return "exclamationmark.triangle.fill"
        case .fail: return "xmark.octagon.fill"
        }
    }

    private func color(_ status: SourceCheckResult.Status) -> Color {
        switch status {
        case .ok: return .green
        case .warn: return .orange
        case .fail: return .red
        }
    }

    @MainActor
    private func makeTargets() -> [SourceChecker.Target] {
        var targets: [SourceChecker.Target] = []
        var order = 0
        for entry in store.entries {
            targets.append(SourceChecker.Target(id: "cfg-\(entry.id.uuidString)", name: entry.name, url: entry.url, isChild: false, order: order))
            order += 1
            guard let config = store.config(entry.id), !config.repos.isEmpty, let base = HTTP.makeURL(entry.url) else { continue }
            for (index, repo) in config.repos.enumerated() {
                let resolved = resolveURLString(repo.url, base: base)
                targets.append(SourceChecker.Target(
                    id: "cfg-\(entry.id.uuidString)-repo-\(index)", name: repo.name, url: resolved, isChild: true, order: order
                ))
                order += 1
            }
        }
        return targets
    }

    @MainActor
    private func runCheck() async {
        guard !checking else { return }
        let targets = makeTargets()
        guard !targets.isEmpty else {
            results = []
            checkedAt = Date()
            return
        }
        checking = true
        let checked = await SourceChecker.checkAll(targets)
        results = checked
        checkedAt = Date()
        checking = false
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd HH:mm:ss"
        return formatter
    }()
}

// MARK: - 关于

private struct AboutSettingsView: View {
    private var appVersion: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.0"
    }

    private var buildNumber: String {
        (Bundle.main.infoDictionary?["CFBundleVersion"] as? String) ?? "1"
    }

    var body: some View {
        SettingsPage("关于") {
            VStack(spacing: 12) {
                Image("AppLogo")
                    .resizable()
                    .frame(width: 88, height: 88)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .shadow(color: Color.black.opacity(0.18), radius: 10, y: 4)
                Text("VBoxTV").font(.system(size: 22, weight: .bold)).foregroundColor(Palette.text)
                Text("版本 \(appVersion)（\(buildNumber)）").font(.system(size: 13)).foregroundColor(Palette.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)

            InfoCard(text: "VBoxTV 是一个 SwiftUI 原生播放器客户端：解析 TVBox JSON 配置与多仓源，内置 CMS 采集接口引擎、drpy（JavaScriptCore）JS 蜘蛛引擎、内嵌 CPython 3.13 的 Python 蜘蛛引擎、原生 XBPQ 规则引擎、网页嗅探解析与直播源播放，支持 4K / HDR 原画播放。")
            InfoCard(text: "本 App 不内置任何影视内容，所有片源均来自你自行添加的配置地址；解析、嗅探与脚本执行能力与通用浏览器 / 运行时类似，请仅用于你有权访问的内容，并遵守所在地法律法规。")
        }
    }
}

// MARK: - 诊断日志

private struct DiagnosticsSettingsView: View {
    @State private var report = ""

    var body: some View {
        SettingsPage("诊断日志") {
            GroupLabel(text: "说明")
            InfoCard(text: "记录每次播放前的解码器探测结果（视频编码 / 分辨率 / 位深 / HDR / 音频编码）、AVPlayer 状态与错误日志，以及崩溃时的信号、阶段与调用栈。日志存放在 Documents/TVBoxLogs，也能在「文件」App → 我的 iPhone → VBoxTV → TVBoxLogs 里找到。播放某个视频闪退或报错时，把这里的日志分享出来即可定位。")

            GroupLabel(text: "最近日志（含最近一次崩溃）")
            VStack(alignment: .leading, spacing: 12) {
                ShareLink(item: report) {
                    HStack(spacing: 6) {
                        Image(systemName: "square.and.arrow.up")
                        Text("分享诊断日志")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Capsule().fill(Palette.accent))
                }
                .buttonStyle(.plain)

                Text(report)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(Palette.secondary)
                    .lineSpacing(2)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
            .cardStyle(radius: 18)

            GroupLabel(text: "操作")
            Button {
                Diag.log("---- manual marker ----")
                report = Diag.reportText()
            } label: {
                Text("刷新日志")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Palette.accent)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Palette.card))
            }
            .buttonStyle(.plain)
        }
        .onAppear { report = Diag.reportText() }
    }
}
