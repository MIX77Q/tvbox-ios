import Foundation

// MARK: - 配置模型

struct Site: Identifiable, Hashable, Sendable {
    let key: String
    let name: String
    let type: Int?
    let api: String?
    let ext: JSONValue?
    let searchable: Bool
    let quickSearch: Bool
    let filterable: Bool

    var id: String { key.isEmpty ? name : key }

    init?(json: JSONValue) {
        guard let obj = json.objectValue else { return nil }
        let rawName = (obj["name"]?.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let rawKey = (obj["key"]?.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rawName.isEmpty || !rawKey.isEmpty else { return nil }
        self.key = rawKey.isEmpty ? rawName : rawKey
        self.name = rawName.isEmpty ? rawKey : rawName
        self.type = obj["type"]?.intValue
        self.api = obj["api"]?.stringValue
        self.ext = obj["ext"]
        self.searchable = (obj["searchable"]?.intValue ?? 1) != 0
        self.quickSearch = (obj["quickSearch"]?.intValue ?? 1) != 0
        self.filterable = (obj["filterable"]?.intValue ?? 0) != 0
    }
}

struct Parse: Identifiable, Hashable, Sendable {
    let name: String
    let type: Int
    let url: String
    let ext: JSONValue?

    var id: String { name + "|" + url }

    init?(json: JSONValue) {
        guard let obj = json.objectValue else { return nil }
        let name = (obj["name"]?.stringValue ?? "").trimmingCharacters(in: .whitespaces)
        let url = (obj["url"]?.stringValue ?? "").trimmingCharacters(in: .whitespaces)
        if url.isEmpty && name.isEmpty { return nil }
        self.name = name.isEmpty ? "解析" : name
        self.type = obj["type"]?.intValue ?? 0
        self.url = url
        self.ext = obj["ext"]
    }
}

struct Live: Identifiable, Hashable, Sendable {
    let name: String
    let type: Int?
    let url: String
    let epg: String?
    let playerType: Int?
    let logo: String?

    var id: String { name + "|" + url }

    init?(json: JSONValue) {
        guard let obj = json.objectValue else { return nil }
        let name = (obj["name"]?.stringValue ?? "").trimmingCharacters(in: .whitespaces)
        let url = (obj["url"]?.stringValue ?? "").trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, !url.isEmpty else { return nil }
        self.name = name
        self.type = obj["type"]?.intValue
        self.url = url
        self.epg = obj["epg"]?.stringValue
        self.playerType = obj["playerType"]?.intValue
        self.logo = obj["logo"]?.stringValue
    }
}

/// 多仓配置里的一个子仓库链接（`{"urls":[{"name":"仓库A","url":"https://.../a.json"}]}`）。
struct RepoLink: Identifiable, Hashable, Sendable {
    let name: String
    let url: String

    var id: String { name + "|" + url }

    init?(json: JSONValue) {
        if let text = json.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
            self.url = text
            self.name = URL(string: text)?.host ?? text
            return
        }
        guard let obj = json.objectValue else { return nil }
        let rawURL = (obj["url"]?.stringValue ?? obj["api"]?.stringValue ?? obj["link"]?.stringValue ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rawURL.isEmpty else { return nil }
        let rawName = (obj["name"]?.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        self.url = rawURL
        self.name = rawName.isEmpty ? (URL(string: rawURL)?.host ?? rawURL) : rawName
    }
}

struct TVBoxConfig: Sendable {
    let sourceURL: URL
    let spider: String?
    let sites: [Site]
    let lives: [Live]
    let parses: [Parse]
    let flags: [String]
    /// 多仓配置（`urls` / `repos` 数组）里的子仓库列表。
    let repos: [RepoLink]

    init?(raw: String, sourceURL: URL) {
        let cleaned = JSONSanitizer.clean(raw)
        guard let data = cleaned.data(using: .utf8),
              let root = try? JSONDecoder().decode(JSONValue.self, from: data),
              root.objectValue != nil else {
            return nil
        }
        self.sourceURL = sourceURL
        self.spider = root["spider"]?.stringValue
        self.sites = (root["sites"]?.arrayValue ?? []).compactMap { Site(json: $0) }
        self.lives = (root["lives"]?.arrayValue ?? []).compactMap { Live(json: $0) }
        self.parses = (root["parses"]?.arrayValue ?? []).compactMap { Parse(json: $0) }
        self.flags = root["flags"]?.stringArray ?? []
        let repoArray = root["urls"]?.arrayValue ?? root["repos"]?.arrayValue ?? []
        self.repos = repoArray.compactMap { RepoLink(json: $0) }
    }

    /// 多仓配置：只有子仓库列表、没有自己的站点。
    var isMultiRepo: Bool { !repos.isEmpty && sites.isEmpty }

    var stats: (total: Int, playable: Int, cms: Int, js: Int, py: Int, xbpq: Int, unsupported: Int) {
        var cms = 0
        var js = 0
        var py = 0
        var xbpq = 0
        var unsupported = 0
        for site in sites {
            switch site.kind {
            case .cms: cms += 1
            case .js: js += 1
            case .py: py += 1
            case .xbpq: xbpq += 1
            case .unsupported: unsupported += 1
            }
        }
        return (sites.count, cms + js + py + xbpq, cms, js, py, xbpq, unsupported)
    }
}

// MARK: - 业务模型

struct Vod: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let pic: String
    let remarks: String
    let typeName: String
    let year: String

    static func make(from item: JSONValue) -> Vod? {
        guard let obj = item.objectValue else { return nil }
        let rawID = obj["vod_id"]?.stringValue ?? obj["id"]?.stringValue ?? ""
        let name = (obj["vod_name"]?.stringValue ?? obj["name"]?.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty || !rawID.isEmpty else { return nil }
        let pic = (obj["vod_pic"]?.stringValue ?? obj["pic"]?.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return Vod(
            id: rawID.isEmpty ? name : rawID,
            name: name.isEmpty ? rawID : name,
            pic: pic,
            remarks: obj["vod_remarks"]?.stringValue ?? obj["note"]?.stringValue ?? "",
            typeName: obj["type_name"]?.stringValue ?? obj["type"]?.stringValue ?? "",
            year: obj["vod_year"]?.stringValue ?? obj["year"]?.stringValue ?? ""
        )
    }

    /// 从列表接口的返回值中取出影片数组（兼容 `list` / `data` 包裹）。
    static func list(from root: JSONValue) -> [Vod] {
        var array = root["list"]?.arrayValue
        if array == nil { array = root["data"]?.arrayValue }
        return (array ?? []).compactMap { Vod.make(from: $0) }
    }
}

struct Episode: Identifiable, Hashable, Sendable {
    let name: String
    let url: String
    var id: String { name + "|" + url }
}

struct VodDetail: Sendable {
    let vod: Vod
    let content: String
    let actor: String
    let director: String
    let area: String
    let year: String
    let score: String
    let playFlags: [String]
    let playGroups: [[Episode]]

    static func make(from item: JSONValue) -> VodDetail? {
        guard let obj = item.objectValue else { return nil }
        guard let vod = Vod.make(from: item) else { return nil }
        let parsed = PlayListParser.parsePlayURLs(
            flags: obj["vod_play_from"]?.stringValue,
            urls: obj["vod_play_url"]?.stringValue
        )
        var content = obj["vod_content"]?.stringValue ?? obj["vod_blurb"]?.stringValue ?? obj["desc"]?.stringValue ?? ""
        content = HTMLUtils.strip(content)
        return VodDetail(
            vod: vod,
            content: content,
            actor: obj["vod_actor"]?.stringValue ?? "",
            director: obj["vod_director"]?.stringValue ?? "",
            area: obj["vod_area"]?.stringValue ?? "",
            year: obj["vod_year"]?.stringValue ?? "",
            score: obj["vod_score"]?.stringValue ?? "",
            playFlags: parsed.flags,
            playGroups: parsed.groups
        )
    }
}

/// 解析 `vod_play_from` / `vod_play_url`：
/// `from$$$from2` 对应 `url#url2$$$url#url2`，单集为 `名称$地址`。
enum PlayListParser {
    static func parsePlayURLs(flags: String?, urls: String?) -> (flags: [String], groups: [[Episode]]) {
        let urlParts = (urls ?? "").components(separatedBy: "$$$")
        let flagParts = (flags ?? "").components(separatedBy: "$$$")
        var outputFlags: [String] = []
        var groups: [[Episode]] = []

        for (index, part) in urlParts.enumerated() {
            var episodes: [Episode] = []
            for segment in part.components(separatedBy: "#") {
                let item = segment.trimmingCharacters(in: .whitespacesAndNewlines)
                if item.isEmpty { continue }
                if let dollar = item.firstIndex(of: "$") {
                    let rawName = String(item[item.startIndex..<dollar]).trimmingCharacters(in: .whitespaces)
                    let rawURL = String(item[item.index(after: dollar)...]).trimmingCharacters(in: .whitespaces)
                    if rawURL.isEmpty { continue }
                    let name = rawName.isEmpty ? "第\(episodes.count + 1)集" : rawName
                    episodes.append(Episode(name: name, url: PlayURL.cleanPlaybackURL(rawURL)))
                } else {
                    episodes.append(Episode(name: "第\(episodes.count + 1)集", url: PlayURL.cleanPlaybackURL(item)))
                }
            }
            if episodes.isEmpty { continue }
            let flag: String
            if index < flagParts.count {
                flag = flagParts[index].trimmingCharacters(in: .whitespaces)
            } else {
                flag = ""
            }
            outputFlags.append(flag.isEmpty ? "线路\(outputFlags.count + 1)" : flag)
            groups.append(episodes)
        }

        return (outputFlags, groups)
    }
}

// MARK: - 播放地址判定

enum PlayURL {
    static let mediaExts: Set<String> = ["m3u8", "mp4", "flv", "ts", "mov", "m4v", "mkv", "avi", "mpd", "mp3", "m4a", "ogg", "wmv", "rmvb", "webm"]

    /// TVBox 直播 / 点播源常把线路名直接跟在地址后面：`http://host/live.m3u8$LR•IPV4•2『线路1』`。
    /// `$` 之后是线路标注而不是地址的一部分，原样交给播放器会 404（或把 `?query` 后面搅乱）。
    /// 这里拆出干净地址与线路名；真实查询参数里也可能出现 `$`（如 `?token=a$b`），
    /// 只有标注里含非 ASCII 字符（`•`、`『』`、中文线路名等）时才当作线路标注。
    static func splitLineSuffix(_ raw: String) -> (url: String, line: String?) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let dollar = trimmed.firstIndex(of: "$") else { return (trimmed, nil) }
        let head = String(trimmed[trimmed.startIndex..<dollar]).trimmingCharacters(in: .whitespaces)
        let tail = String(trimmed[trimmed.index(after: dollar)...]).trimmingCharacters(in: .whitespaces)
        let loweredHead = head.lowercased()
        guard loweredHead.hasPrefix("http://") || loweredHead.hasPrefix("https://"), !tail.isEmpty else {
            return (trimmed, nil)
        }
        guard tail.unicodeScalars.contains(where: { $0.value > 0x7F }) else { return (trimmed, nil) }
        return (head, tail)
    }

    /// 剥掉 `$线路名` 标注后的可播放地址。
    static func cleanPlaybackURL(_ raw: String) -> String {
        splitLineSuffix(raw).url
    }

    static func isDirect(_ raw: String) -> Bool {
        let value = cleanPlaybackURL(raw).lowercased()
        guard value.hasPrefix("http://") || value.hasPrefix("https://") else { return false }
        var path = value
        if let cut = path.firstIndex(where: { $0 == "?" || $0 == "#" }) {
            path = String(path[path.startIndex..<cut])
        }
        if let dot = path.lastIndex(of: ".") {
            let ext = String(path[path.index(after: dot)...])
            if mediaExts.contains(ext) { return true }
        }
        if value.contains(".m3u8") || value.contains(".mp4") { return true }
        return false
    }

    /// 本机回环地址（127.0.0.1 / localhost / ::1）。Python 网盘蜘蛛（夸克、玩偶等）会在进程内起本地 HTTP 代理，
    /// 返回 `http://127.0.0.1:<port>/s/<sid>` 这样的流地址：没有媒体后缀，但本身就是可直接播放的流。
    static func isLoopbackProxy(_ raw: String) -> Bool {
        guard let url = URL(string: cleanPlaybackURL(raw)), let host = url.host?.lowercased() else { return false }
        return host == "127.0.0.1" || host == "localhost" || host == "::1"
    }

    /// 是否可直接交给原生播放器：媒体直链或本机回环代理流。
    static func isNativePlayable(_ raw: String) -> Bool {
        isDirect(raw) || isLoopbackProxy(raw)
    }

    /// 是否需要走解析线路 / 网页嗅探。
    /// 蜘蛛明确返回 parse=1 时尊重；本机回环代理默认按直链播放
    /// （此前被误判为需要解析 → 进网页嗅探 4K 流导致闪退）。
    static func requiresParse(_ raw: String, reportedParse: Bool) -> Bool {
        if reportedParse { return true }
        if isLoopbackProxy(raw) { return false }
        return !isDirect(raw)
    }
}
