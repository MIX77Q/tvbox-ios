import Foundation
import CryptoKit

/// XBPQ（csp_XBPQ）规则引擎的原生 Swift 实现。
///
/// 规则来自站点配置里的 `ext`：可以是一个 JSON 对象，也可以是一个 JSON 文件地址
/// （如 clun.top 的 `./js/s/飞快.json`）。规则 DSL 为「前缀&&后缀」字符串截取：
///   - `+` 拼接多段：字面量、`前缀&&后缀`、`/regex/`、`Base64(...)` / `urlDecode(...)` / `md5(...)`
///   - `*` 匹配 `[^>]*?`，`**` 匹配 `[\s\S]*?`，其余字符按正则字面量转义
///   - `[替换:a>>b#c>>d]` `[包含:]` `[不包含:]` `[排序:]` `[含序号:]` `[不含序号:]` 为集合修饰
///   - `\+` `\(` `\)` `\[` `\]` `\*` `\&` `\#` 表示字面字符
///
/// 实现参考了 XBPQ 规则的公开说明、反编译得到的执行语义以及真实规则文件，并在
/// `research/xbpq/xbpq_engine_proto.py` 原型上对真实站点验证过主流程（列表 / 详情 / 选集 / 播放）。
actor XBPQEngine: SpiderEngine {

    /// 进程内共享实例（规则缓存跨调用复用）。
    static let shared = XBPQEngine()

    fileprivate static let uaMobile = "Mozilla/5.0 (Linux; Android 12; Pixel 6) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
    fileprivate static let uaPC = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
    fileprivate static let uaIOS = "Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1"

    private var ruleCache: [String: XBPRule] = [:]

    // MARK: - 规则加载

    private func loadRule(_ ctx: EngineContext) async throws -> XBPRule {
        let cacheKey = ctx.site.key + "|" + (ctx.resolvedExt ?? "") + "|" + ctx.resolvedAPI
        if let cached = ruleCache[cacheKey] { return cached }

        var jsonText: String?
        if let ext = ctx.site.ext {
            if let object = ext.objectValue, !object.isEmpty {
                if let data = try? JSONEncoder().encode(ext), let text = String(data: data, encoding: .utf8) {
                    jsonText = text
                }
            } else if let text = ctx.resolvedExt, !text.isEmpty {
                if text.hasPrefix("{") {
                    jsonText = text
                } else if text.lowercased().hasPrefix("http") {
                    let raw = try await HTTP.fetchText(text, timeout: 20)
                    jsonText = raw
                }
            }
        }
        // ext 直接写站点根地址的情况（少数规则）：按空规则处理会没有意义，直接报错提示
        guard let text = jsonText else {
            throw XBPQError("XBPQ 规则为空或不是 JSON（ext 需为规则对象、JSON 字符串或 JSON 地址）")
        }
        let cleaned = JSONSanitizer.clean(text)
        guard let data = cleaned.data(using: .utf8),
              let value = try? JSONDecoder().decode(JSONValue.self, from: data),
              let object = value.objectValue else {
            throw XBPQError("XBPQ 规则解析失败：不是合法的 JSON")
        }
        let rule = XBPRule(raw: object)
        ruleCache[cacheKey] = rule
        return rule
    }

    // MARK: - SpiderEngine

    func home(_ ctx: EngineContext) async throws -> HomeResult {
        let rule = try await loadRule(ctx)
        var categories: [Category] = []
        for pair in XBPRule.parsePairs(rule.get("分类", "分类名称")) {
            if !pair.value.isEmpty {
                categories.append(Category(id: pair.value, name: pair.name))
            }
        }
        let filters = XBPRule.parseFilters(rule: rule, categories: categories)
        return HomeResult(categories: categories, filters: filters)
    }

    func category(_ ctx: EngineContext, tid: String, page: Int, filters: [String: String]) async throws -> VodListResult {
        let rule = try await loadRule(ctx)
        let url = rule.fillTemplate(rule.classURL, cateId: tid, page: page, ext: filters)
        guard !url.isEmpty else { throw XBPQError("规则缺少「分类url」") }
        let html = try await fetchPage(url, headers: rule.headers, encoding: rule.encoding)
        return parseList(rule: rule, page: html, pageNumber: page)
    }

    func detail(_ ctx: EngineContext, id: String) async throws -> VodDetail {
        let rule = try await loadRule(ctx)
        let html = try await fetchPage(rule.resolve(id), headers: rule.headers, encoding: rule.encoding)
        return parseDetail(rule: rule, page: html, vodURL: id)
    }

    func search(_ ctx: EngineContext, keyword: String, page: Int) async throws -> VodListResult {
        let rule = try await loadRule(ctx)
        guard !rule.searchURL.isEmpty else {
            return VodListResult(items: [], page: page, pageCount: 1, hasMore: false)
        }
        var target = rule.searchURL
        var method = "GET"
        var body: String?
        if let range = target.range(of: ";post") {
            let base = String(target[..<range.lowerBound])
            var rest = String(target[range.upperBound...])
            if rest.hasPrefix(";") { rest.removeFirst() }
            method = "POST"
            body = rule.fillVars(rest, page: page, keyword: keyword)
            target = rule.fillTemplate(base, page: page, keyword: keyword)
        } else {
            target = rule.fillTemplate(target, page: page, keyword: keyword)
        }
        let html = try await fetchPage(target, headers: rule.searchHeaders, encoding: rule.encoding, method: method, body: body)
        let content = rule.secondExtract(html, field: "搜索二次截取")
        let arrayRule = rule.get("搜索数组").nonEmpty ?? rule.get("数组").nonEmpty ?? "/voddetail&&</a>"
        let items = XBPDsl.subExtractAll(content, rule: arrayRule)
        var vods: [Vod] = []
        for item in items where !item.isEmpty && item != "不要" {
            let title = XBPDsl.evalField(rule.get("搜索标题").nonEmpty ?? rule.get("标题", default: "title=\"&&\""), content: item, page: html).trimmed
            let pic = XBPDsl.evalField(rule.get("搜索图片").nonEmpty ?? rule.get("图片", default: "data-original=\"&&\""), content: item, page: html).trimmed
            let remarks = XBPDsl.evalField(rule.get("搜索副标题").nonEmpty ?? rule.get("副标题"), content: item, page: html).trimmed
            let link = XBPDsl.evalField(rule.get("搜索链接").nonEmpty ?? rule.get("链接", default: "href=\"&&\""), content: item, page: html).trimmed
            if title.isEmpty && link.isEmpty { continue }
            let detailURL = rule.resolve(link)
            vods.append(Vod(id: detailURL.isEmpty ? link : detailURL, name: title, pic: pic, remarks: remarks, typeName: "", year: ""))
        }
        let pageCount = vods.isEmpty ? 1 : 999
        return VodListResult(items: vods, page: page, pageCount: pageCount, hasMore: !vods.isEmpty)
    }

    func play(_ ctx: EngineContext, flag: String, id: String) async throws -> PlayResolution {
        let rule = try await loadRule(ctx)
        let jumpRule = rule.get("跳转播放链接")
        if !jumpRule.isEmpty {
            let page = try await fetchPage(rule.resolve(id), headers: rule.headers, encoding: rule.encoding)
            let url = XBPDsl.evalField(jumpRule, content: page, page: page).trimmed
            if !url.isEmpty {
                let finalURL = rule.resolve(url)
                return PlayResolution(url: finalURL, parse: PlayURL.requiresParse(finalURL, reportedParse: false), headers: rule.headers)
            }
        }
        let finalURL = rule.resolve(id)
        return PlayResolution(url: finalURL, parse: PlayURL.requiresParse(finalURL, reportedParse: false), headers: rule.headers)
    }

    // MARK: - 列表解析

    private func parseList(rule: XBPRule, page: String, pageNumber: Int) -> VodListResult {
        let content = rule.secondExtract(page, field: "二次截取")
        let arrayRule = rule.get("数组").nonEmpty ?? "/voddetail&&</a>"
        let items = XBPDsl.subExtractAll(content, rule: arrayRule)
        var vods: [Vod] = []
        for item in items where !item.isEmpty && item != "不要" {
            var title = XBPDsl.evalField(rule.get("标题", default: "title=\"&&\""), content: item, page: page).trimmed
            if title.isEmpty {
                title = XBPDsl.evalField("alt=\"&&\"", content: item, page: page).trimmed
            }
            var pic = XBPDsl.evalField(rule.get("图片", default: "data-original=\"&&\""), content: item, page: page).trimmed
            if pic.isEmpty {
                pic = XBPDsl.evalField("data-src=\"&&\"", content: item, page: page).trimmed
            }
            if pic.isEmpty {
                pic = XBPDsl.evalField("src=\"&&\"", content: item, page: page).trimmed
            }
            let remarks = XBPDsl.evalField(rule.get("副标题"), content: item, page: page).trimmed
            let link = XBPDsl.evalField(rule.get("链接", default: "href=\"&&\""), content: item, page: page).trimmed
            if title.isEmpty && link.isEmpty { continue }
            let rawLink = (rule.get("链接前缀") + link + rule.get("链接后缀")).trimmed
            let detailURL = rawLink.isEmpty ? "" : rule.resolve(rawLink)
            vods.append(Vod(id: detailURL.isEmpty ? link : detailURL, name: title, pic: pic, remarks: remarks, typeName: "", year: ""))
        }
        let pageCount = vods.isEmpty ? 1 : 999
        return VodListResult(items: vods, page: pageNumber, pageCount: pageCount, hasMore: !vods.isEmpty)
    }

    // MARK: - 详情解析

    private func parseDetail(rule: XBPRule, page: String, vodURL: String) -> VodDetail {
        func field(_ keys: String..., default fallback: String = "") -> String {
            let value = XBPDsl.evalField(rule.getAny(keys, default: fallback), content: page, page: page)
            return value.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression).trimmed
        }
        let vod = Vod(
            id: vodURL,
            name: field("标题", default: "<h1&&</h1>").nonEmpty ?? XBPRule.titleTag(page),
            pic: field("图片", default: "data-original=\"&&\"").nonEmpty ?? field(default: "data-src=\"&&\"").nonEmpty ?? field(default: "src=\"&&\""),
            remarks: "",
            typeName: field("影片类型", "类型"),
            year: field("影片年代", "年份")
        )
        let rawContent = XBPDsl.evalField(rule.get("简介"), content: page, page: page)
        let content = HTMLUtils.strip(rawContent)
        let lines = extractLines(rule: rule, page: page)
        return VodDetail(
            vod: vod,
            content: content,
            actor: field("主演", "演员"),
            director: field("导演"),
            area: field("影片地区", "地区"),
            year: vod.year,
            score: "",
            playFlags: lines.map { $0.title },
            playGroups: lines.map { $0.episodes }
        )
    }

    private func extractLines(rule: XBPRule, page: String) -> [(title: String, episodes: [Episode])] {
        let lineScope: String
        let lineSecond = rule.get("线路二次截取")
        if !lineSecond.isEmpty {
            lineScope = XBPDsl.subExtractAll(page, rule: lineSecond).first ?? page
        } else {
            lineScope = page
        }
        let lineRule = rule.get("线路数组")
        var lineBlocks: [String]
        if !lineRule.isEmpty {
            lineBlocks = XBPDsl.subExtractAll(lineScope, rule: lineRule).filter { !$0.isEmpty && $0 != "不要" }
        } else {
            lineBlocks = [lineScope]
        }
        if lineBlocks.isEmpty && !lineRule.isEmpty {
            lineBlocks = [lineScope]
        }

        let playSecond = rule.get("播放二次截取")
        let arrayRule = rule.get("播放数组")
        let listRule = rule.get("播放列表").nonEmpty ?? "<a&&/a>"
        let titleRule = rule.get("播放标题", default: ">&&<")
        let linkRule = rule.get("播放链接", default: "href=\"&&\"")
        let lineTitleRule = rule.get("线路标题")
        let reverseAll = rule.reverseEpisodes

        func containers(of scope: String) -> [String] {
            if !arrayRule.isEmpty {
                let found = XBPDsl.subExtractAll(scope, rule: arrayRule).filter { !$0.isEmpty && $0 != "不要" }
                return found.isEmpty ? [scope] : found
            }
            return [scope]
        }

        let pageScope: String
        if !playSecond.isEmpty {
            pageScope = XBPDsl.subExtractAll(page, rule: playSecond).first ?? page
        } else {
            pageScope = page
        }
        let pageContainers = containers(of: pageScope)

        func episodes(of containers: [String]) -> [Episode] {
            var result: [Episode] = []
            for container in containers {
                for ep in XBPDsl.subExtractAll(container, rule: listRule) where !ep.isEmpty && ep != "不要" {
                    let name = XBPDsl.evalField(titleRule, content: ep, page: page).trimmed
                    let link = XBPDsl.evalField(linkRule, content: ep, page: page).trimmed
                    if link.isEmpty { continue }
                    let cleanName = (name.isEmpty ? "第\(result.count + 1)集" : name)
                        .replacingOccurrences(of: "$", with: " ")
                        .replacingOccurrences(of: "#", with: " ")
                    result.append(Episode(name: cleanName, url: link))
                }
            }
            return result
        }

        var lines: [(title: String, episodes: [Episode])] = []
        for (index, block) in lineBlocks.enumerated() {
            var lineTitle = lineTitleRule.isEmpty ? "" : XBPDsl.evalField(lineTitleRule, content: block, page: page).trimmed
            if lineTitle.isEmpty, !lineRule.isEmpty {
                lineTitle = HTMLUtils.strip(block).trimmed
                if lineTitle.count > 20 { lineTitle = String(lineTitle.prefix(20)) }
            }
            var scope = block
            if !playSecond.isEmpty {
                scope = XBPDsl.subExtractAll(block, rule: playSecond).first ?? block
            }
            var eps = episodes(of: containers(of: scope))
            if eps.isEmpty {
                // 线路数组只取到了线路名（如 <span>蓝光1</span>），剧集在整页的播放数组容器里：
                // 只保留真正含剧集的容器，再按线路序号对应
                let epContainers = pageContainers.filter { !episodes(of: [$0]).isEmpty }
                if epContainers.count == lineBlocks.count {
                    eps = episodes(of: [epContainers[index]])
                } else if lineBlocks.count == 1, !epContainers.isEmpty {
                    eps = episodes(of: epContainers)
                }
            }
            if eps.isEmpty { continue }
            if reverseAll { eps.reverse() }
            var finalEps: [Episode] = []
            for ep in eps {
                let url = rule.resolve(ep.url)
                finalEps.append(Episode(name: ep.name, url: url.isEmpty ? ep.url : url))
            }
            let title = (lineTitle.isEmpty ? "线路\(lines.count + 1)" : lineTitle)
                .replacingOccurrences(of: "$", with: " ")
                .replacingOccurrences(of: "#", with: " ")
            lines.append((title, finalEps))
        }
        return lines
    }

    // MARK: - 网络

    private func fetchPage(_ url: String, headers: [String: String], encoding: String, method: String = "GET", body: String? = nil) async throws -> String {
        guard let link = HTTP.makeURL(url) else { throw XBPQError("无效的地址：\(url)") }
        let (data, http) = try await HTTP.fetch(link.absoluteString, headers: headers, timeout: 15, method: method, body: body?.data(using: .utf8))
        guard (200..<400).contains(http.statusCode) else {
            throw XBPQError("站点返回 HTTP \(http.statusCode)")
        }
        let enc = encoding.lowercased()
        if enc.hasPrefix("gb") {
            let gbRaw = CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue))
            if let text = String(data: data, encoding: String.Encoding(rawValue: gbRaw)) { return text }
        }
        if let text = String(data: data, encoding: .utf8) { return text }
        return HTTP.decode(data)
    }
}

struct XBPQError: LocalizedError {
    let message: String
    init(_ message: String) { self.message = message }
    var errorDescription: String? { message }
}

// MARK: - 规则模型

struct XBPRule {
    let raw: [String: JSONValue]
    let homeURL: String
    let classURL: String
    let firstPageURL: String
    let flags: String
    let searchURL: String
    let encoding: String
    let headers: [String: String]
    let searchHeaders: [String: String]
    let startPage: Int
    let reverseEpisodes: Bool

    init(raw: [String: JSONValue]) {
        self.raw = raw
        func first(_ keys: String..., default fallback: String = "") -> String {
            for key in keys {
                if let value = raw[key] {
                    if let text = value.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty, text != "空" {
                        return text
                    }
                    if case .number = value, let text = value.stringValue { return text }
                }
            }
            return fallback
        }

        var home = first("主页url", "首页推荐链接", "网站地址", "url", "homeUrl")
        if home.isEmpty, let classRaw = raw["分类url"]?.stringValue, let range = classRaw.range(of: "^https?://[^/]+", options: .regularExpression) {
            home = String(classRaw[range]) + "/"
        }
        if !home.isEmpty, !home.lowercased().hasPrefix("http") { home = "" }
        self.homeURL = home

        var classValue = first("分类url", "分类链接", "分类页", "class_url", "cateUrl")
        var flagText = ""
        if let range = classValue.range(of: ";;") {
            flagText = String(classValue[range.upperBound...])
            classValue = String(classValue[..<range.lowerBound])
        }
        var pageOne = ""
        // 第一页单独的地址模板：[http://...]
        if classValue.hasSuffix("]"), let bracket = classValue.range(of: "[", options: .backwards) {
            let candidate = String(classValue[bracket.upperBound...].dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
            if candidate.lowercased().hasPrefix("http") {
                pageOne = candidate
                classValue = String(classValue[..<bracket.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        self.classURL = classValue.trimmingCharacters(in: .whitespacesAndNewlines)
        self.firstPageURL = pageOne
        self.flags = flagText

        self.searchURL = first("搜索url", "搜索链接")

        let enc = first("编码", default: "utf-8")
        self.encoding = enc
        self.startPage = Int(first("起始页", default: "1")) ?? 1
        let reverse = first("倒序", "倒序播放", "是否反转选集序列", "epi_reverse", "0")
        self.reverseEpisodes = (reverse == "1" || reverse == "是" || reverse.lowercased() == "true") || (flagText.contains("d") && !flagText.contains("d0"))

        let baseHeaders = XBPRule.parseHeaders(first("请求头"), home: home)
        let searchSpec = first("搜索请求头").nonEmpty ?? first("请求头")
        let baseSearch = XBPRule.parseHeaders(searchSpec, home: home)
        self.headers = baseHeaders
        self.searchHeaders = searchSpec.isEmpty ? baseHeaders : baseSearch
    }

    func get(_ keys: String..., default fallback: String = "") -> String {
        getAny(keys, default: fallback)
    }

    func getAny(_ keys: [String], default fallback: String = "") -> String {
        for key in keys {
            if let value = raw[key] {
                if let text = value.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty, text != "空" {
                    return text
                }
            }
        }
        return fallback
    }

    // MARK: 请求头

    static func parseHeaders(_ spec: String, home: String) -> [String: String] {
        var headers: [String: String] = ["User-Agent": XBPQEngine.uaMobile]
        if !home.isEmpty { headers["Referer"] = home.hasSuffix("/") ? home : home + "/" }
        let value = spec.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.isEmpty { return headers }
        for rawToken in value.components(separatedBy: "#") {
            let token = rawToken.trimmingCharacters(in: .whitespaces)
            if token.isEmpty { continue }
            if !token.contains("$") {
                if ["手机", "电脑", "MOBILE_UA", "PC_UA", "IOS_UA"].contains(token) {
                    headers["User-Agent"] = userAgent(token)
                }
                continue
            }
            let parts = token.components(separatedBy: "$")
            let key = parts[0].trimmingCharacters(in: .whitespaces)
            let val = parts.dropFirst().joined(separator: "$").trimmingCharacters(in: .whitespaces)
            if key.lowercased() == "user-agent" {
                headers["User-Agent"] = userAgent(val)
            } else if !key.isEmpty {
                headers[key] = val
            }
        }
        return headers
    }

    private static func userAgent(_ value: String) -> String {
        switch value.trimmingCharacters(in: .whitespaces) {
        case "MOBILE_UA", "手机", "移动": return XBPQEngine.uaMobile
        case "PC_UA", "电脑": return XBPQEngine.uaPC
        case "IOS_UA": return XBPQEngine.uaIOS
        default: return value.isEmpty ? XBPQEngine.uaMobile : value
        }
    }

    // MARK: URL 模板

    func resolve(_ path: String) -> String {
        let value = path.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.isEmpty { return "" }
        let lower = value.lowercased()
        if lower.hasPrefix("http://") || lower.hasPrefix("https://") { return value }
        if value.hasPrefix("//") { return "https:" + value }
        var base = homeURL
        if base.isEmpty { base = "https://localhost/" }
        if let schemeRange = base.range(of: "://") {
            let afterScheme = base[schemeRange.upperBound...]
            if !afterScheme.contains("/") { base += "/" }
        }
        if let url = URL(string: value, relativeTo: URL(string: base))?.absoluteURL {
            return url.absoluteString
        }
        return value
    }

    func fillVars(_ template: String, cateId: String = "", page: Int = 1, ext: [String: String] = [:], keyword: String? = nil) -> String {
        let realPage = page + startPage - 1
        var result = template
        let replacements: [String: String] = [
            "{cateId}": cateId,
            "{catePg}": String(realPage),
            "{pg}": String(realPage),
            "{area}": ext["area"] ?? "",
            "{by}": ext["by"] ?? "",
            "{class}": ext["class"] ?? "",
            "{lang}": ext["lang"] ?? "",
            "{letter}": ext["letter"] ?? "",
            "{year}": ext["year"] ?? "",
            "{wd}": keyword.map { XBPDsl.percentEncode($0) } ?? "",
        ]
        for (key, value) in replacements {
            result = result.replacingOccurrences(of: key, with: value)
        }
        return result
    }

    func fillTemplate(_ template: String, cateId: String = "", page: Int = 1, ext: [String: String] = [:], keyword: String? = nil) -> String {
        var useTemplate = template
        if page == 1, !firstPageURL.isEmpty, !cateId.isEmpty {
            useTemplate = firstPageURL
        }
        return resolve(fillVars(useTemplate, cateId: cateId, page: page, ext: ext, keyword: keyword))
    }

    func secondExtract(_ page: String, field: String) -> String {
        let ruleText = get(field)
        if ruleText.isEmpty { return page }
        return XBPDsl.subExtractAll(page, rule: ruleText).first ?? page
    }

    static func titleTag(_ page: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: "<title>([^<]*)</title>", options: [.caseInsensitive]) else { return "" }
        let ns = page as NSString
        if let match = regex.firstMatch(in: page, range: NSRange(location: 0, length: ns.length)) {
            return ns.substring(with: match.range(at: 1)).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return ""
    }

    // MARK: 分类与筛选

    static func parsePairs(_ raw: String) -> [(name: String, value: String)] {
        var out: [(name: String, value: String)] = []
        for part in raw.components(separatedBy: "#") {
            let item = part.trimmingCharacters(in: .whitespacesAndNewlines)
            if item.isEmpty { continue }
            if let dollar = item.firstIndex(of: "$") {
                let name = String(item[..<dollar]).trimmingCharacters(in: .whitespaces)
                let value = String(item[item.index(after: dollar)...]).trimmingCharacters(in: .whitespaces)
                out.append((name, value))
            }
        }
        return out
    }

    static func parseFilters(rule: XBPRule, categories: [Category]) -> [String: [FilterGroup]] {
        // 1) 结构化「筛选」对象：{ "typeId": [ { key, name, value: [ {n, v} ] } ] }
        if let object = rule.raw["筛选"]?.objectValue, !object.isEmpty {
            let parsed = CMSEngine.parseFilters(JSONValue.object(object))
            if !parsed.isEmpty { return parsed }
        }
        // 2) 旧版字段：类型/地区/语言/年份/字母/排序 + 对应“值”，用 || 按分类顺序分组，& 分隔选项
        let groups: [(key: String, name: String, valuesKey: String)] = [
            ("class", "类型", "类型值"), ("area", "地区", "地区值"), ("lang", "语言", "语言值"),
            ("year", "年份", "年份值"), ("letter", "字母", "字母值"), ("by", "排序", "排序值"),
        ]
        var result: [String: [FilterGroup]] = [:]
        for (index, category) in categories.enumerated() {
            var out: [FilterGroup] = []
            for group in groups {
                let rawValue = rule.get(group.name)
                if rawValue.isEmpty { continue }
                let segments = rawValue.components(separatedBy: "||")
                let segment = segments.count > index ? segments[index] : (segments.first ?? "")
                let rawValues = rule.get(group.valuesKey)
                let valueSegments = rawValues.components(separatedBy: "||")
                let valueSegment = valueSegments.count > index ? valueSegments[index] : (valueSegments.first ?? "*")
                let options = expandOptions(name: group.name, segment: segment, valueSegment: valueSegment)
                if !options.isEmpty {
                    out.append(FilterGroup(key: group.key, name: group.name, options: options))
                }
            }
            if !out.isEmpty { result[category.id] = out }
        }
        return result
    }

    private static func expandOptions(name: String, segment: String, valueSegment: String) -> [FilterOption] {
        var names = segment.components(separatedBy: "&").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        var values = (valueSegment.isEmpty ? "*" : valueSegment).components(separatedBy: "&").map { $0.trimmingCharacters(in: .whitespaces) }
        if name == "年份", names.count == 1, values.count <= 1, values.first == "*" || values.first == "" {
            let parts = names[0].components(separatedBy: "-")
            if parts.count == 2, let start = Int(parts[0]), let end = Int(parts[1]), end >= start, end - start < 80 {
                names = (start...end).map { String($0) }
                values = Array(repeating: "*", count: names.count)
            }
        }
        var out: [FilterOption] = [FilterOption(name: "全部", value: "")]
        for (index, optionName) in names.enumerated() {
            var value = index < values.count ? values[index] : "*"
            if value == "*" || value.isEmpty { value = optionName }
            out.append(FilterOption(name: optionName, value: value))
        }
        return out
    }
}

// MARK: - 规则 DSL

enum XBPDsl {
    private static let placeholders: [(String, String)] = [
        ("\\+", "\u{E001}"), ("\\(", "\u{E002}"), ("\\)", "\u{E003}"), ("\\[", "\u{E004}"),
        ("\\]", "\u{E005}"), ("\\*", "\u{E006}"), ("\\&", "\u{E007}"), ("\\#", "\u{E008}"),
    ]

    static func protect(_ text: String) -> String {
        var out = text
        for (raw, token) in placeholders { out = out.replacingOccurrences(of: raw, with: token) }
        return out
    }

    static func restore(_ text: String) -> String {
        var out = text
        for (raw, token) in placeholders { out = out.replacingOccurrences(of: token, with: String(raw.dropFirst())) }
        return out
    }

    /// 按顶层分隔符切分，忽略 [] 与 () 内部的分隔符。
    static func splitTop(_ text: String, separators: [String]) -> [String] {
        var parts: [String] = []
        var buffer = ""
        var bracket = 0
        var paren = 0
        let chars = Array(text)
        var index = 0
        while index < chars.count {
            let ch = chars[index]
            if ch == "[" { bracket += 1 }
            else if ch == "]" { bracket = max(0, bracket - 1) }
            else if ch == "(" { paren += 1 }
            else if ch == ")" { paren = max(0, paren - 1) }
            if bracket == 0, paren == 0 {
                var matched: String?
                for separator in separators where index + separator.count <= chars.count {
                    if String(chars[index..<(index + separator.count)]) == separator {
                        matched = separator
                        break
                    }
                }
                if let separator = matched {
                    parts.append(buffer)
                    buffer = ""
                    index += separator.count
                    continue
                }
            }
            buffer.append(ch)
            index += 1
        }
        parts.append(buffer)
        return parts
    }

    static func percentEncode(_ text: String) -> String {
        text.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? text
    }

    static func urlDecode(_ text: String) -> String {
        text.removingPercentEncoding ?? text
    }

    static func base64Decode(_ text: String) -> String {
        var value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return "" }
        value = value.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        while value.count % 4 != 0 { value += "=" }
        guard let data = Data(base64Encoded: value, options: [.ignoreUnknownCharacters]) else { return "" }
        if let string = String(data: data, encoding: .utf8) { return string }
        let gbRaw = CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue))
        if let string = String(data: data, encoding: String.Encoding(rawValue: gbRaw)) { return string }
        return String(data: data, encoding: .isoLatin1) ?? ""
    }

    static func md5Hex(_ text: String) -> String {
        let digest = Insecure.MD5.hash(data: Data(text.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private static func regexEscape(_ text: String) -> String {
        let specials: Set<Character> = ["\\", "^", "$", ".", "*", "+", "?", "(", ")", "[", "]", "{", "}", "|", "/"]
        var out = ""
        for ch in text {
            if specials.contains(ch) { out.append("\\") }
            out.append(ch)
        }
        return out
    }

    /// `**` → `[\s\S]*?`，`*` → `[^>]*?`，其余正则字面量。
    static func patternToRegex(_ pattern: String) -> String {
        var out = ""
        let chars = Array(pattern)
        var index = 0
        while index < chars.count {
            if chars[index] == "*", index + 1 < chars.count, chars[index + 1] == "*" {
                out += "[\\s\\S]*?"
                index += 2
                continue
            }
            if chars[index] == "*" {
                out += "[^>]*?"
                index += 1
                continue
            }
            out += regexEscape(String(chars[index]))
            index += 1
        }
        return out
    }

    struct Modifier {
        let name: String
        let argument: String
    }

    static func takeModifiers(_ text: String) -> (String, [Modifier]) {
        guard let regex = try? NSRegularExpression(pattern: "\\[(替换|包含|不包含|排序|含序号|不含序号)[:：]([^\\]]*)\\]", options: []) else {
            return (text, [])
        }
        let ns = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        if matches.isEmpty { return (text, []) }
        var mods: [Modifier] = []
        for match in matches {
            mods.append(Modifier(name: ns.substring(with: match.range(at: 1)), argument: ns.substring(with: match.range(at: 2))))
        }
        let cleaned = regex.stringByReplacingMatches(in: text, range: NSRange(location: 0, length: ns.length), withTemplate: "")
        return (cleaned, mods)
    }

    private static func applyReplacements(_ text: String, spec: String) -> String {
        var out = text
        for segment in spec.components(separatedBy: "#") {
            let pair = segment.components(separatedBy: ">>")
            if pair.count >= 2, !pair[0].isEmpty {
                out = out.replacingOccurrences(of: pair[0], with: pair[1])
            }
        }
        return out
    }

    private static func sequenceFilter(_ items: [String], spec: String, keep: Bool) -> [String] {
        var wanted = Set<Int>()
        for part in spec.components(separatedBy: "#") {
            let token = part.trimmingCharacters(in: .whitespaces)
            if token.isEmpty { continue }
            if token.contains("-") {
                let bounds = token.components(separatedBy: "-")
                if bounds.count == 2, let start = Int(bounds[0]), let end = Int(bounds[1]), end >= start {
                    for value in start...end { wanted.insert(value) }
                }
            } else if let value = Int(token) {
                wanted.insert(value)
            }
        }
        var out: [String] = []
        for (index, item) in items.enumerated() {
            if wanted.contains(index + 1) == keep { out.append(item) }
        }
        return out
    }

    static func applyModifiers(_ items: [String], _ mods: [Modifier]) -> [String] {
        var result = items
        for mod in mods {
            switch mod.name {
            case "替换":
                result = result.map { applyReplacements($0, spec: mod.argument) }
            case "包含":
                let keys = mod.argument.components(separatedBy: "#").filter { !$0.isEmpty }
                result = result.filter { item in keys.contains { item.contains($0) } }
            case "不包含":
                let keys = mod.argument.components(separatedBy: "#").filter { !$0.isEmpty }
                result = result.filter { item in !keys.contains { item.contains($0) } }
            case "排序":
                let order = mod.argument.components(separatedBy: CharacterSet(charactersIn: ">#")).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                result = result.enumerated().sorted { lhs, rhs in
                    func rank(_ item: String) -> Int { order.firstIndex { item.contains($0) } ?? order.count }
                    let l = rank(lhs.element), r = rank(rhs.element)
                    return l == r ? lhs.offset < rhs.offset : l < r
                }.map { $0.element }
            case "含序号":
                result = sequenceFilter(result, spec: mod.argument, keep: true)
            case "不含序号":
                result = sequenceFilter(result, spec: mod.argument, keep: false)
            default:
                break
            }
        }
        return result
    }

    /// 集合级截取：返回所有匹配项。
    static func subExtractAll(_ content: String, rule rawRule: String) -> [String] {
        let trimmed = rawRule.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return [content] }
        if trimmed == "空$$空" || trimmed == "空" { return [] }
        if trimmed == "整页" { return [content] }
        var rule = protect(trimmed)
        rule = rule.replacingOccurrences(of: "$$", with: "&&")
        if !rule.contains("&&") && !rule.contains("[") {
            return [restore(rule)]
        }
        let (cleaned, mods) = takeModifiers(rule)
        if !cleaned.contains("&&") {
            var items = cleaned.isEmpty ? [content] : [cleaned]
            items = applyModifiers(items, mods)
            return items.map { restore($0) }
        }
        var left = cleaned
        var right = ""
        if let range = cleaned.range(of: "&&") {
            left = String(cleaned[..<range.lowerBound])
            right = String(cleaned[range.upperBound...])
        }
        if left == "整页" { left = "" }
        var end = right
        var toEnd = false
        if end == "整页" { toEnd = true; end = "" }
        if end.hasPrefix("[") { toEnd = true; end = "" }

        // 数值区间截取：1&&20 / -5&&-1
        if let a = Int(left), let b = Int(end), String(a) == left, String(b) == end {
            let ns = content as NSString
            let length = ns.length
            let start = a < 0 ? length - abs(a) : a - 1
            let stop = b < 0 ? length - abs(b) + 1 : b
            let clampedStart = max(0, min(length, start))
            let clampedEnd = max(clampedStart, min(length, stop))
            if clampedStart <= clampedEnd {
                return [restore(ns.substring(with: NSRange(location: clampedStart, length: clampedEnd - clampedStart)))]
            }
            return []
        }

        let leftRegex = patternToRegex(left)
        let pattern = leftRegex + "([\\s\\S]*?)" + (toEnd ? "" : patternToRegex(end))
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return [] }
        // 前缀里的 `*` 通配也会生成捕获组，它们排在我们真正要取的内容组之前
        let contentGroup = leftRegex.filter { $0 == "(" }.count + 1
        let ns = content as NSString
        let matches = regex.matches(in: content, range: NSRange(location: 0, length: ns.length))
        var items: [String] = []
        for match in matches {
            if contentGroup < match.numberOfRanges {
                items.append(ns.substring(with: match.range(at: contentGroup)))
            }
        }
        items = applyModifiers(items, mods)
        return items.map { restore($0) }
    }

    static func extractOne(_ content: String, rule rawRule: String) -> String {
        let rule = protect(rawRule.trimmingCharacters(in: .whitespacesAndNewlines))
        if rule.isEmpty { return "" }
        if !rule.contains("&&") && !rule.contains("$$") {
            if let regex = try? NSRegularExpression(pattern: "^([A-Za-z]+)\\((.*)\\)$", options: [.dotMatchesLineSeparators]),
               let match = regex.firstMatch(in: rule, range: NSRange(location: 0, length: (rule as NSString).length)) {
                let ns = rule as NSString
                let name = ns.substring(with: match.range(at: 1))
                let inner = ns.substring(with: match.range(at: 2))
                if ["urlDecode", "URLDecode", "Base64", "base64", "md5", "MD5"].contains(name) {
                    let value = extractOne(content, rule: inner)
                    switch name {
                    case "urlDecode", "URLDecode": return urlDecode(value)
                    case "Base64", "base64": return base64Decode(value)
                    case "md5", "MD5": return md5Hex(value)
                    default: return value
                    }
                }
            }
            if rule == "Base64" { return base64Decode(content) }
            if rule == "时间戳" {
                return String(Int64(Date().timeIntervalSince1970 * 1000))
            }
        }
        return subExtractAll(content, rule: rule).first ?? ""
    }

    /// 按 `+` 拼接求值一条字段规则。
    /// - Parameter page: 当前列表/详情页完整 HTML；`/regex/` 片段先在内容里找，找不到再到整页里找，
    ///   这样 `"链接": "/detail/+/&&\""` 可以复用「数组」截取掉的路径前缀。
    static func evalField(_ rule: String, content: String, page: String? = nil) -> String {
        let trimmed = rule.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "" }
        if content.isEmpty && !trimmed.contains("&&") && !trimmed.contains("$$") { return "" }
        let protected = protect(trimmed)
        let parts = splitTop(protected, separators: ["+"])
        var out = ""
        for rawPart in parts {
            let part = rawPart.trimmingCharacters(in: .whitespacesAndNewlines)
            if part.isEmpty { continue }
            if part.hasPrefix("url:") { continue }

            // `/regex/` 片段：去掉开头的 `/`，匹配结果自带结尾的 `/`
            if part.hasPrefix("/"), part.hasSuffix("/"), part.count > 2, !part.contains("&&") {
                let expr = String(part.dropFirst())
                let context = page ?? ""
                if let regex = try? NSRegularExpression(pattern: expr, options: []) {
                    let ns = content as NSString
                    var match = regex.firstMatch(in: content, range: NSRange(location: 0, length: ns.length))
                    var source = ns
                    if match == nil, !context.isEmpty {
                        let ctxNS = context as NSString
                        match = regex.firstMatch(in: context, range: NSRange(location: 0, length: ctxNS.length))
                        source = ctxNS
                    }
                    if let found = match {
                        if found.numberOfRanges > 1 {
                            out += source.substring(with: found.range(at: 1))
                        } else {
                            out += source.substring(with: found.range(at: 0))
                        }
                    }
                }
                continue
            }

            if part.contains("&&") || part.contains("$$") || part.hasPrefix("var ") || isTransform(part) {
                let value = part.hasPrefix("var ") ? String(part.dropFirst(4)) : part
                out += extractOne(content, rule: value)
            } else {
                out += restore(part)
            }
        }
        return restore(out)
    }

    private static func isTransform(_ part: String) -> Bool {
        guard part.hasSuffix(")"), let paren = part.firstIndex(of: "(") else { return false }
        let name = String(part[..<paren])
        return ["urlDecode", "URLDecode", "Base64", "base64", "md5", "MD5"].contains(name)
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var nonEmpty: String? { isEmpty ? nil : self }
}
