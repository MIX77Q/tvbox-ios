import Foundation

enum EngineError: LocalizedError {
    case message(String)

    var errorDescription: String? {
        switch self {
        case .message(let text): return text
        }
    }
}

// MARK: - 引擎输入输出

struct Category: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
}

struct FilterOption: Hashable, Sendable {
    let name: String
    let value: String
}

struct FilterGroup: Identifiable, Hashable, Sendable {
    let key: String
    let name: String
    let options: [FilterOption]
    var id: String { key }
}

struct HomeResult: Sendable {
    let categories: [Category]
    let filters: [String: [FilterGroup]]
}

struct VodListResult: Sendable {
    let items: [Vod]
    let page: Int
    let pageCount: Int
    let hasMore: Bool
}

struct PlayResolution: Sendable {
    let url: String
    let parse: Bool
    var headers: [String: String] = [:]
}

struct EngineContext: Sendable {
    let site: Site
    let config: TVBoxConfig
    let configURL: URL

    var resolvedAPI: String {
        resolveURLString(site.api ?? "", base: configURL)
    }

    /// 字符串形式的 ext 统一成「URL 则补全相对地址，其余原样保留」。
    var resolvedExt: String? {
        normalizeExtString(site.ext?.stringValue, base: configURL)
    }
}

protocol SpiderEngine {
    func home(_ ctx: EngineContext) async throws -> HomeResult
    func category(_ ctx: EngineContext, tid: String, page: Int, filters: [String: String]) async throws -> VodListResult
    func detail(_ ctx: EngineContext, id: String) async throws -> VodDetail
    func search(_ ctx: EngineContext, keyword: String, page: Int) async throws -> VodListResult
    func play(_ ctx: EngineContext, flag: String, id: String) async throws -> PlayResolution
}

// MARK: - 站点分类

enum SiteKind: Equatable, Sendable {
    case cms
    case js
    case py
    case xbpq
    case unsupported(String)
}

extension Site {
    var kind: SiteKind {
        guard let type = type, let api = api?.trimmingCharacters(in: .whitespacesAndNewlines), !api.isEmpty else {
            return .unsupported("分组 / 占位条目")
        }
        let lower = api.lowercased()
        let isHTTP = lower.hasPrefix("http://") || lower.hasPrefix("https://")
        switch type {
        case 0, 1, 4:
            if isHTTP { return .cms }
            if lower.hasSuffix(".js") || lower.contains(".js?") { return .js }
            return .unsupported("未知接口类型")
        case 3:
            if lower.hasSuffix(".js") || lower.contains(".js?") { return .js }
            if lower.hasSuffix(".py") || lower.contains(".py?") { return .py }
            if api == "csp_XBPQ" { return .xbpq }
            if lower.hasPrefix("csp_") {
                return .unsupported("需 Java 插件（\(api)）")
            }
            return .unsupported("需外部插件")
        case 2:
            return .unsupported("旧版远程接口（type 2）")
        default:
            return .unsupported("不支持的站点类型 \(type)")
        }
    }

    var isPlayable: Bool {
        switch kind {
        case .cms, .js, .py, .xbpq: return true
        case .unsupported: return false
        }
    }

    var unsupportedReason: String? {
        if case .unsupported(let reason) = kind { return reason }
        return nil
    }
}

enum Engines {
    static func engine(for site: Site) -> (any SpiderEngine)? {
        switch site.kind {
        case .cms: return CMSEngine()
        case .js: return JSEngine.shared
        case .py: return PySpiderEngine.shared
        case .xbpq: return XBPQEngine.shared
        case .unsupported: return nil
        }
    }
}

// MARK: - 解析线路（parses）

enum ParseResolver {
    /// 把目标播放地址拼到解析线路上：
    /// type 0/4 的网页解析通常直接拼接原始地址；type 1 的 JSON 接口对地址做百分号编码。
    static func parseURL(parse: Parse, target: String) -> String {
        let base = parse.url.trimmingCharacters(in: .whitespacesAndNewlines)
        if base.isEmpty { return target }
        if parse.type == 1 {
            let encoded = target.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? target
            if base.contains("url=") { return base + encoded }
            return base + (base.contains("?") ? "&url=" : "?url=") + encoded
        }
        return base + target
    }

    /// type 1（JSON 接口解析）：请求 `解析地址 + url`，从返回内容里找直链。
    static func resolveJSONParse(parse: Parse, target: String) async -> String? {
        let full = parseURL(parse: parse, target: target)
        guard let (data, http) = try? await HTTP.fetch(full, timeout: 12), (200..<400).contains(http.statusCode) else {
            return nil
        }
        if let json = try? JSONDecoder().decode(JSONValue.self, from: data), let found = firstMediaURL(in: json) {
            return found
        }
        let text = HTTP.decode(data).replacingOccurrences(of: "\\/", with: "/")
        if let regex = try? NSRegularExpression(pattern: "https?://[^\\s\"'<>\\\\]+") {
            let ns = text as NSString
            let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
            for match in matches {
                let candidate = ns.substring(with: match.range)
                if PlayURL.isDirect(candidate) { return candidate }
            }
        }
        return nil
    }

    static func firstMediaURL(in json: JSONValue) -> String? {
        if let text = json.stringValue {
            let value = text.replacingOccurrences(of: "\\/", with: "/")
            if PlayURL.isDirect(value) { return value }
            return nil
        }
        if let obj = json.objectValue {
            for key in ["url", "playUrl", "play_url", "video", "src", "data"] {
                if let value = obj[key], let found = firstMediaURL(in: value) { return found }
            }
            for (_, value) in obj {
                if let found = firstMediaURL(in: value) { return found }
            }
        }
        if let arr = json.arrayValue {
            for value in arr {
                if let found = firstMediaURL(in: value) { return found }
            }
        }
        return nil
    }
}
