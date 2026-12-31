import Foundation
import SwiftUI

struct ConfigEntry: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var url: String
    var name: String
    var raw: String?
    var updatedAt: Date?
}

struct FavoriteItem: Codable, Identifiable, Hashable {
    var id: String
    var configID: UUID
    var siteKey: String
    var vodID: String
    var name: String
    var pic: String
    var remarks: String
    var date: Date
}

struct HistoryItem: Codable, Identifiable, Hashable {
    var id: String
    var configID: UUID
    var siteKey: String
    var siteName: String
    var vodID: String
    var name: String
    var pic: String
    var episodeName: String
    var sourceIndex: Int
    var episodeIndex: Int
    var url: String
    var position: Double
    var duration: Double
    var date: Date
}

/// 追剧条目：记录更新排期（星期 1=周一…7=周日，小时 0-23）。
struct FollowItem: Codable, Identifiable, Hashable {
    var id: String
    var configID: UUID
    var siteKey: String
    var siteName: String
    var vodID: String
    var name: String
    var pic: String
    var remarks: String
    var updateDays: [Int]
    var updateHour: Int
    var addedAt: Date
}

private struct PersistedState: Codable {
    var entries: [ConfigEntry] = []
    var activeID: UUID?
    var favorites: [FavoriteItem] = []
    var history: [HistoryItem] = []
    /// 旧版本存档没有这个字段，用可选类型兼容
    var follows: [FollowItem]? = nil
}

@MainActor
final class AppStore: ObservableObject {
    static let shared = AppStore()

    /// 预置的三个示例配置源，可在「设置」里删除或替换。
    static let defaultSources: [(name: String, url: String)] = [
        ("tvbox-py (zc1230)", "https://cdn.jsdelivr.net/gh/zc1230/tvbox-py@main/tvbox.json"),
        ("牛虎 TVBox (niubihu1)", "https://gh-proxy.org/https://raw.githubusercontent.com/niubihu1/tvbox/main/1.json"),
        ("clun.top", "https://clun.top/box.json"),
    ]

    @Published var entries: [ConfigEntry] = []
    @Published var activeID: UUID?
    @Published var favorites: [FavoriteItem] = []
    @Published var history: [HistoryItem] = []
    @Published var follows: [FollowItem] = []
    @Published var refreshingIDs: Set<UUID> = []
    /// 正在导入的多仓子仓库地址（用于 UI 显示加载状态）。
    @Published var importingRepos: Set<String> = []
    @Published var lastError: String?

    private var configs: [UUID: TVBoxConfig] = [:]

    private var storeURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return base.appendingPathComponent("TVBox", isDirectory: true).appendingPathComponent("state.json")
    }

    private init() {
        load()
    }

    // MARK: - 持久化

    private func load() {
        let fileExists = FileManager.default.fileExists(atPath: storeURL.path)
        if let data = try? Data(contentsOf: storeURL),
           let state = try? JSONDecoder().decode(PersistedState.self, from: data) {
            entries = state.entries
            activeID = state.activeID ?? state.entries.first?.id
            favorites = state.favorites
            history = state.history
            follows = state.follows ?? []
            for entry in entries {
                if let raw = entry.raw, let url = URL(string: entry.url) {
                    configs[entry.id] = TVBoxConfig(raw: raw, sourceURL: url)
                }
            }
        } else {
            // 没有存档，或存档损坏 / 来自不兼容的旧版本：把旧文件备份后重置为预置配置源
            if fileExists {
                let backup = storeURL.deletingLastPathComponent().appendingPathComponent("state.json.bak")
                try? FileManager.default.removeItem(at: backup)
                try? FileManager.default.copyItem(at: storeURL, to: backup)
            }
            entries = AppStore.defaultSources.map { ConfigEntry(url: $0.url, name: $0.name) }
            activeID = entries.first?.id
            save()
        }
    }

    private func save() {
        let state = PersistedState(entries: entries, activeID: activeID, favorites: favorites, history: history, follows: follows)
        do {
            try FileManager.default.createDirectory(at: storeURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(state)
            try data.write(to: storeURL, options: .atomic)
        } catch {
            print("[AppStore] save failed: \(error)")
        }
    }

    // MARK: - 配置源

    var activeEntry: ConfigEntry? {
        if let id = activeID, let match = entries.first(where: { $0.id == id }) { return match }
        return entries.first
    }

    var activeConfig: TVBoxConfig? {
        guard let entry = activeEntry else { return nil }
        return configs[entry.id]
    }

    func entry(_ id: UUID) -> ConfigEntry? {
        entries.first { $0.id == id }
    }

    func config(_ id: UUID) -> TVBoxConfig? {
        configs[id]
    }

    func site(configID: UUID, key: String) -> Site? {
        configs[configID]?.sites.first { $0.key == key }
    }

    func setActive(_ id: UUID) {
        activeID = id
        save()
    }

    @discardableResult
    func addConfig(urlString: String, name: String? = nil) async -> String? {
        let url = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard url.lowercased().hasPrefix("http"), let parsedURL = HTTP.makeURL(url) else {
            return "请输入以 http(s) 开头的配置地址"
        }
        if entries.contains(where: { $0.url == url }) {
            return "该配置源已存在"
        }
        do {
            let raw = try await HTTP.fetchText(url, timeout: 25)
            guard let config = TVBoxConfig(raw: raw, sourceURL: parsedURL) else {
                return "配置解析失败：不是有效的 TVBox JSON"
            }
            let preferredName = name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            var entry = ConfigEntry(url: url, name: preferredName.isEmpty ? (parsedURL.host ?? "自定义配置") : preferredName)
            entry.raw = raw
            entry.updatedAt = Date()
            entries.append(entry)
            configs[entry.id] = config
            if activeID == nil { activeID = entry.id }
            save()
            return nil
        } catch {
            return "拉取失败：\(error.localizedDescription)"
        }
    }

    /// 从多仓配置导入一个子仓库为独立配置源（已存在则直接切换为当前源）。
    /// 返回 nil 表示成功，否则返回错误文案。
    @MainActor
    @discardableResult
    func importRepo(_ repo: RepoLink, from parent: ConfigEntry) async -> String? {
        guard let base = HTTP.makeURL(parent.url) else { return "父配置地址无效：\(parent.url)" }
        let resolved = resolveURLString(repo.url, base: base).trimmingCharacters(in: .whitespacesAndNewlines)
        guard resolved.lowercased().hasPrefix("http") else {
            return "仓库地址无效：\(repo.url)"
        }
        if let existing = entries.first(where: { $0.url == resolved }) {
            setActive(existing.id)
            return nil
        }
        guard !importingRepos.contains(resolved) else { return nil }
        importingRepos.insert(resolved)
        defer { importingRepos.remove(resolved) }
        let failure = await addConfig(urlString: resolved, name: repo.name)
        if let failure = failure { return failure }
        if let added = entries.first(where: { $0.url == resolved }) {
            setActive(added.id)
        }
        return nil
    }

    func refresh(_ id: UUID) async {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        guard !refreshingIDs.contains(id) else { return }
        refreshingIDs.insert(id)
        defer { refreshingIDs.remove(id) }
        do {
            let raw = try await HTTP.fetchText(entries[index].url, timeout: 25)
            guard let url = HTTP.makeURL(entries[index].url), let config = TVBoxConfig(raw: raw, sourceURL: url) else {
                lastError = "配置解析失败：\(entries[index].name)"
                return
            }
            entries[index].raw = raw
            entries[index].updatedAt = Date()
            configs[id] = config
            lastError = nil
            save()
        } catch {
            lastError = "拉取失败：\(entries[index].name) — \(error.localizedDescription)"
        }
    }

    func refreshActiveIfNeeded() async {
        guard let entry = activeEntry else { return }
        if entry.raw == nil || entry.updatedAt == nil {
            await refresh(entry.id)
        }
    }

    func remove(_ id: UUID) {
        entries.removeAll { $0.id == id }
        configs[id] = nil
        favorites.removeAll { $0.configID == id }
        history.removeAll { $0.configID == id }
        follows.removeAll { $0.configID == id }
        if activeID == id { activeID = entries.first?.id }
        save()
    }

    // MARK: - 收藏

    func favoriteID(configID: UUID, siteKey: String, vodID: String) -> String {
        "\(configID.uuidString)|\(siteKey)|\(vodID)"
    }

    func isFavorite(configID: UUID, siteKey: String, vodID: String) -> Bool {
        let fid = favoriteID(configID: configID, siteKey: siteKey, vodID: vodID)
        return favorites.contains { $0.id == fid }
    }

    func toggleFavorite(configID: UUID, siteKey: String, vod: Vod) {
        let fid = favoriteID(configID: configID, siteKey: siteKey, vodID: vod.id)
        if let index = favorites.firstIndex(where: { $0.id == fid }) {
            favorites.remove(at: index)
        } else {
            let item = FavoriteItem(id: fid, configID: configID, siteKey: siteKey, vodID: vod.id, name: vod.name, pic: vod.pic, remarks: vod.remarks, date: Date())
            favorites.insert(item, at: 0)
        }
        save()
    }

    func removeFavorites(ids: Set<String>) {
        favorites.removeAll { ids.contains($0.id) }
        save()
    }

    func clearFavorites() {
        favorites.removeAll()
        save()
    }

    // MARK: - 历史

    func historyItem(configID: UUID, siteKey: String, vodID: String) -> HistoryItem? {
        let fid = favoriteID(configID: configID, siteKey: siteKey, vodID: vodID)
        return history.first { $0.id == fid }
    }

    func recordHistory(_ item: HistoryItem) {
        history.removeAll { $0.id == item.id }
        history.insert(item, at: 0)
        if history.count > 100 { history = Array(history.prefix(100)) }
        save()
    }

    func removeHistory(_ id: String) {
        history.removeAll { $0.id == id }
        save()
    }

    func clearHistory() {
        history.removeAll()
        save()
    }

    // MARK: - 追剧

    func followID(configID: UUID, siteKey: String, vodID: String) -> String {
        "\(configID.uuidString)|\(siteKey)|\(vodID)"
    }

    func followItem(configID: UUID, siteKey: String, vodID: String) -> FollowItem? {
        let fid = followID(configID: configID, siteKey: siteKey, vodID: vodID)
        return follows.first { $0.id == fid }
    }

    func saveFollow(configID: UUID, site: Site, vod: Vod, days: [Int], hour: Int) {
        let fid = followID(configID: configID, siteKey: site.key, vodID: vod.id)
        follows.removeAll { $0.id == fid }
        let cleanDays = Array(Set(days.filter { $0 >= 1 && $0 <= 7 })).sorted()
        let item = FollowItem(
            id: fid,
            configID: configID,
            siteKey: site.key,
            siteName: site.name,
            vodID: vod.id,
            name: vod.name,
            pic: vod.pic,
            remarks: vod.remarks,
            updateDays: cleanDays,
            updateHour: min(23, max(0, hour)),
            addedAt: Date()
        )
        follows.insert(item, at: 0)
        save()
    }

    func removeFollow(id: String) {
        follows.removeAll { $0.id == id }
        save()
    }

    func removeFollows(ids: Set<String>) {
        follows.removeAll { ids.contains($0.id) }
        save()
    }

    func clearFollows() {
        follows.removeAll()
        save()
    }

    // MARK: - 仅用于启动 UI 自检的演示数据（正常流程不会调用）

    func seedProbeDataIfNeeded() {
        guard history.isEmpty, favorites.isEmpty, follows.isEmpty else { return }
        let configID = activeID ?? UUID()
        let siteKey = activeConfig?.sites.first?.key ?? "demo"
        let siteName = activeConfig?.sites.first?.name ?? "演示站点"
        let demos: [(name: String, episode: String, position: Double, duration: Double)] = [
            ("家在澳门", "第 3 集", 1320, 2700),
            ("长安十二时辰", "第 12 集", 2400, 3900),
        ]
        for (index, demo) in demos.enumerated() {
            let vodID = "probe-\(index)"
            let record = HistoryItem(
                id: favoriteID(configID: configID, siteKey: siteKey, vodID: vodID),
                configID: configID,
                siteKey: siteKey,
                siteName: siteName,
                vodID: vodID,
                name: demo.name,
                pic: "",
                episodeName: demo.episode,
                sourceIndex: 0,
                episodeIndex: 2,
                url: "",
                position: demo.position,
                duration: demo.duration,
                date: Date().addingTimeInterval(Double(-index) * 3600)
            )
            history.append(record)
        }
        for (index, name) in ["家在澳门", "长安十二时辰", "误杀 3"].enumerated() {
            let vodID = "fav-\(index)"
            favorites.append(FavoriteItem(
                id: favoriteID(configID: configID, siteKey: siteKey, vodID: vodID),
                configID: configID,
                siteKey: siteKey,
                vodID: vodID,
                name: name,
                pic: "",
                remarks: "4K",
                date: Date()
            ))
        }
        if let site = Site(json: .object([
            "key": .string(siteKey),
            "name": .string(siteName),
            "type": .number(1),
            "api": .string("http://example.com/api.php/provide/vod/"),
        ])) {
            saveFollow(
                configID: configID,
                site: site,
                vod: Vod(id: "probe-0", name: "家在澳门", pic: "", remarks: "更新至 11 集", typeName: "剧集", year: "2025"),
                days: [1, 4],
                hour: 21
            )
        }
    }
}

// MARK: - 首页当前站点（首页与搜索页共用）

/// 首页当前站点解析：优先用户最近一次选定的站点，否则按引擎优先级挑选（采集 → XBPQ → JS → 首个可用）。
enum HomeSiteResolver {
    static func pick(from sites: [Site], savedKey: String?) -> Site? {
        let playable = sites.filter { $0.isPlayable }
        guard !playable.isEmpty else { return nil }
        if let key = savedKey, let match = playable.first(where: { $0.key == key }) {
            return match
        }
        return playable.first(where: { $0.kind == .cms })
            ?? playable.first(where: { $0.kind == .xbpq })
            ?? playable.first(where: { $0.kind == .js })
            ?? playable.first
    }
}

extension AppStore {
    /// 首页当前站点（按「当前配置 + 已保存站点」解析），供首页顶栏与搜索页「当前站点」范围共用。
    func resolvedHomeSite() -> Site? {
        guard let entry = activeEntry, let config = config(entry.id) else { return nil }
        let saved = UserDefaults.standard.string(forKey: homeSiteStorageKey(entry.id))
        return HomeSiteResolver.pick(from: config.sites, savedKey: saved)
    }

    /// 记住首页当前站点，供搜索页「当前站点」与下次启动复用。
    func rememberHomeSite(_ site: Site) {
        guard let id = activeEntry?.id else { return }
        UserDefaults.standard.set(site.key, forKey: homeSiteStorageKey(id))
    }

    private func homeSiteStorageKey(_ id: UUID) -> String {
        "home.site.\(id.uuidString)"
    }
}
