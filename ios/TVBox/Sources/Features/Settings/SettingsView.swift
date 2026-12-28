import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @AppStorage("preferredParse") private var preferredParse = ""

    @State private var showAdd = false
    @State private var newURL = ""
    @State private var adding = false
    @State private var addError: String?
    @State private var alert: AlertMessage?

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd HH:mm"
        return formatter
    }()

    var body: some View {
        NavigationStack {
            List {
                configSection
                coverageSection
                playSection
                dataSection
                aboutSection
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Palette.bg.ignoresSafeArea())
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showAdd) { addSheet }
            .alert(item: $alert) { item in
                Alert(title: Text("提示"), message: Text(item.text), dismissButton: .default(Text("好")))
            }
        }
    }

    // MARK: - 配置源

    private var configSection: some View {
        Section {
            ForEach(store.entries) { entry in
                HStack(spacing: 10) {
                    Button {
                        store.setActive(entry.id)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: entry.id == store.activeEntry?.id ? "largecircle.fill.circle" : "circle")
                                .foregroundColor(entry.id == store.activeEntry?.id ? Palette.accent : Palette.secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.name)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                Text(entry.url)
                                    .font(.caption2)
                                    .foregroundColor(Palette.secondary)
                                    .lineLimit(1)
                                Text(statusLine(entry))
                                    .font(.caption2)
                                    .foregroundColor(Palette.tertiary)
                                    .lineLimit(2)
                            }
                            Spacer(minLength: 0)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if store.refreshingIDs.contains(entry.id) {
                        ProgressView().scaleEffect(0.8)
                    } else {
                        Button {
                            Task { await store.refresh(entry.id) }
                        } label: {
                            Image(systemName: "arrow.clockwise").foregroundColor(Palette.accent)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
                .listRowBackground(Palette.card)
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        store.remove(entry.id)
                    } label: {
                        Label("删除", systemImage: "trash")
                    }
                }
            }

            Button {
                newURL = ""
                addError = nil
                showAdd = true
            } label: {
                Label("添加配置源", systemImage: "plus.circle.fill")
                    .foregroundColor(Palette.accent)
            }
            .listRowBackground(Palette.card)
        } header: {
            Text("配置源")
        } footer: {
            Text("支持 TVBox 标准 JSON（sites / lives / parses / spider）。点按圆形按钮切换当前配置；左滑删除；右侧箭头刷新。")
                .font(.caption2)
        }
    }

    private func statusLine(_ entry: ConfigEntry) -> String {
        var parts: [String] = []
        if store.config(entry.id) != nil {
            let stats = store.config(entry.id)?.stats
            parts.append("站点 \(stats?.total ?? 0)（可用 \(stats?.playable ?? 0)）")
            if let config = store.config(entry.id) {
                parts.append("直播 \(config.lives.count)")
                parts.append("解析 \(config.parses.count)")
            }
        } else if store.refreshingIDs.contains(entry.id) {
            parts.append("刷新中…")
        } else {
            parts.append("尚未加载")
        }
        if let updated = entry.updatedAt {
            parts.append("更新于 \(SettingsView.dateFormatter.string(from: updated))")
        }
        return parts.joined(separator: " · ")
    }

    // MARK: - 引擎覆盖

    @ViewBuilder
    private var coverageSection: some View {
        if let entry = store.activeEntry, let config = store.config(entry.id) {
            let stats = config.stats
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Text("当前配置：\(entry.name)")
                        .font(.subheadline)
                        .foregroundColor(.white)
                    HStack(spacing: 4) {
                        StatBox(value: "\(stats.cms)", label: "采集", color: .green)
                        StatBox(value: "\(stats.js)", label: "JS", color: .blue)
                        StatBox(value: "\(stats.py)", label: "Python", color: .purple)
                        StatBox(value: "\(stats.xbpq)", label: "XBPQ", color: .teal)
                        StatBox(value: "\(stats.unsupported)", label: "需插件", color: .orange)
                    }
                    Text("「采集」是苹果 CMS 风格的 JSON 接口（type 0/1/4）；「JS」通过内置 JavaScriptCore 运行 drpy / ESM 蜘蛛；「Python」通过内嵌 CPython 3.13 运行 tvbox-py 契约的 .py 蜘蛛；「XBPQ」是原生 Swift 实现的 csp_XBPQ 规则引擎；其余 Java jar（csp_AppV7、csp_Bili 等）没有对应运行时，会置灰。")
                        .font(.caption2)
                        .foregroundColor(Palette.secondary)
                        .lineSpacing(2)
                    if let spider = config.spider, !spider.isEmpty {
                        Text("spider：\(spider)")
                            .font(.caption2)
                            .foregroundColor(Palette.tertiary)
                            .lineLimit(1)
                    }
                }
                .padding(.vertical, 4)
                .listRowBackground(Palette.card)
            } header: {
                Text("引擎覆盖")
            } footer: {
                Text("每条配置的站点构成不同：tvbox-py 配置以 .py 蜘蛛为主，由内嵌 Python 运行；clun.top 的 csp_XBPQ 站点由原生引擎运行；牛虎配置里仍有大量 Java csp_* 蜘蛛（csp_AppV7、csp_Bili 等），当前版本会置灰。")
                    .font(.caption2)
            }
        }
    }

    // MARK: - 播放与解析

    private var playSection: some View {
        Section {
            if let config = store.activeConfig, !config.parses.isEmpty {
                Picker("默认解析线路", selection: $preferredParse) {
                    Text("不指定").tag("")
                    ForEach(config.parses) { parse in
                        Text("\(parse.name)（type \(parse.type)）").tag(parse.name)
                    }
                }
                .foregroundColor(.white)
            } else {
                Text("当前配置未提供解析线路，非直链播放时将直接网页嗅探")
                    .font(.caption)
                    .foregroundColor(Palette.secondary)
            }
        } header: {
            Text("播放与解析")
        } footer: {
            Text("播放地址不是 m3u8 / mp4 等直链时会弹出解析选择：可选用配置里的解析线路（type 1 的 JSON 解析会直接取直链，其余在网页中嗅探），或直接网页嗅探。默认解析线路只用于列表里做标记。")
                .font(.caption2)
        }
    }

    // MARK: - 数据

    private var dataSection: some View {
        Section {
            Button("清空观看历史（\(store.history.count)）") {
                store.clearHistory()
            }
            .foregroundColor(.orange)
            .listRowBackground(Palette.card)

            Button("清空收藏（\(store.favorites.count)）") {
                store.clearFavorites()
            }
            .foregroundColor(.orange)
            .listRowBackground(Palette.card)
        } header: {
            Text("本机数据")
        } footer: {
            Text("配置缓存、收藏与观看进度仅保存在本机 Application Support 目录，不会上传。")
                .font(.caption2)
        }
    }

    // MARK: - 关于

    private var aboutSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "play.tv.fill").foregroundColor(Palette.accent)
                    Text("TVBox iOS").font(.subheadline.weight(.semibold)).foregroundColor(.white)
                    Spacer()
                    Text("v1.0.0").font(.caption).foregroundColor(Palette.secondary)
                }
                Text("一个 SwiftUI 原生播放器客户端：解析 TVBox JSON 配置，内置 CMS 采集接口引擎、drpy（JavaScriptCore）JS 蜘蛛引擎、网页嗅探解析与直播源播放。")
                    .font(.caption)
                    .foregroundColor(Palette.secondary)
                    .lineSpacing(2)
                Text("本 App 不内置任何影视内容，所有片源均来自你自行添加的配置地址；请确保所使用的内容来源合法合规，并遵守所在地法律法规。")
                    .font(.caption2)
                    .foregroundColor(Palette.tertiary)
                    .lineSpacing(2)
            }
            .padding(.vertical, 4)
            .listRowBackground(Palette.card)
        } header: {
            Text("关于")
        }
    }

    // MARK: - 添加配置

    private var addSheet: some View {
        NavigationStack {
            List {
                Section {
                    TextField("https://example.com/tvbox.json", text: $newURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                        .foregroundColor(.white)
                        .listRowBackground(Palette.card)
                } header: {
                    Text("配置地址")
                } footer: {
                    Text("添加后会立即拉取并校验 JSON 结构；相对路径（如 ./js/xxx.json、./lib/iptv.m3u）会按配置地址自动补全。")
                        .font(.caption2)
                }

                if let addError = addError {
                    Section {
                        Text(addError)
                            .font(.footnote)
                            .foregroundColor(Palette.danger)
                            .listRowBackground(Palette.card)
                    }
                }

                Section {
                    Button {
                        Task { await submitAdd() }
                    } label: {
                        HStack {
                            Spacer()
                            if adding {
                                ProgressView().tint(.black)
                            } else {
                                Text("拉取并添加").fontWeight(.semibold)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }
                    .disabled(adding || newURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .listRowBackground(Palette.accent)
                    .foregroundColor(.black)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.bg.ignoresSafeArea())
            .navigationTitle("添加配置源")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { showAdd = false }
                }
            }
        }
        .preferredColorScheme(.dark)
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
