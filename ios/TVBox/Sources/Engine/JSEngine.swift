import Foundation
import JavaScriptCore

// MARK: - JSON 字符串字面量

/// 把 Swift 字符串安全转换为 JS 字符串字面量（含引号）。
func jsString(_ value: String) -> String {
    let data = (try? JSONSerialization.data(withJSONObject: [value], options: [])) ?? Data("[\"\"]".utf8)
    guard var text = String(data: data, encoding: .utf8), text.count >= 2 else { return "\"\"" }
    text.removeFirst()
    text.removeLast()
    return text
        .replacingOccurrences(of: "\u{2028}", with: "\\u2028")
        .replacingOccurrences(of: "\u{2029}", with: "\\u2029")
}

// MARK: - 极简 ESM 打包器

/// JavaScriptCore 的 `evaluateScript` 不支持 ES Module 语法。
/// 这里做一个最小化的 ESM → 普通脚本转换：把 `import`/`export` 改写为对象读写，
/// 依赖（如 drpy2.min.js 依赖的 drpy-core-lite.min.js）按拓扑顺序内联进同一个脚本。
final class JSBundler {
    private let mainCode: String
    private let mainURL: URL
    private var moduleCode: [String: String] = [:]
    private var exportBody: [String: String] = [:]
    private var order: [String] = []
    private var loaded: Set<String> = []
    private var visiting: Set<String> = []

    init(mainCode: String, mainURL: URL) {
        self.mainCode = mainCode.replacingOccurrences(of: "\u{FEFF}", with: "")
        self.mainURL = mainURL
    }

    func bundle() throws -> String {
        let mainKey = mainURL.absoluteString
        let transformedMain = transform(code: mainCode, base: mainURL, selfKey: mainKey)

        var script = "var __mods = {};\n"
        for key in order {
            guard let code = moduleCode[key], let exports = exportBody[key] else { continue }
            script += "__mods[\(jsString(key))] = (function(){\n"
            script += code
            script += "\nreturn {\(exports)};\n})();\n"
        }
        // 宿主运行时约定：把 core 模块导出的库（cheerio / pako / CryptoJS / gbkTool ...）暴露到全局，
        // drpy2 会直接引用 pako、CryptoJS、NODERSA、gbkTool、JSEncrypt 等名字而不显式 import。
        script += "(function(){ try { for (var __k in __mods) { var __m = __mods[__k]; if (!__m) { continue; } for (var __n in __m) { if (typeof globalThis[__n] === 'undefined') { try { globalThis[__n] = __m[__n]; } catch(e){} } } } if (!globalThis.__cheerio && globalThis.cheerio) { globalThis.__cheerio = globalThis.cheerio; } } catch(e){} })();\n"
        script += "var __exports = (function(){\n"
        script += transformedMain
        script += "\nreturn {\(exportBody[mainKey] ?? "")};\n})();\n"
        script += "__exports;\n"
        return script
    }

    // MARK: 模块加载

    private func loadModule(_ url: URL) -> String? {
        let key = url.absoluteString
        if loaded.contains(key) { return key }
        if visiting.contains(key) { return key }
        visiting.insert(key)
        let response = HTTP.syncFetch(urlString: key, timeout: 20)
        guard response.status == 200 || response.status == 0, !response.data.isEmpty, let raw = String(data: response.data, encoding: .utf8) else {
            visiting.remove(key)
            return nil
        }
        let code = raw.replacingOccurrences(of: "\u{FEFF}", with: "")
        let transformed = transform(code: code, base: url, selfKey: key)
        moduleCode[key] = transformed
        visiting.remove(key)
        loaded.insert(key)
        order.append(key)
        return key
    }

    private func loadDependency(spec: String, base: URL) -> String? {
        let trimmed = spec.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if trimmed.hasPrefix("data:") || trimmed.hasPrefix("node:") { return nil }
        guard let url = URL(string: trimmed, relativeTo: base)?.absoluteURL else { return nil }
        return loadModule(url)
    }

    // MARK: 语法改写

    private func transform(code: String, base: URL, selfKey: String) -> String {
        var text = code

        // import A, { b as c } from "x";
        text = replaceMatches("import\\s+([A-Za-z_$][\\w$]*)\\s*,\\s*\\{([^}]*)\\}\\s*from\\s*[\"']([^\"']+)[\"']\\s*;?", in: text) { [self] match, ns in
            let def = ns.substring(with: match.range(at: 1))
            let named = JSBundler.bindingList(ns.substring(with: match.range(at: 2)))
            guard let key = loadDependency(spec: ns.substring(with: match.range(at: 3)), base: base) else { return "" }
            let ref = "__mods[\(jsString(key))]"
            return "const \(def) = \(ref).default; const { \(named) } = \(ref);"
        }

        // import * as ns from "x";
        text = replaceMatches("import\\s*\\*\\s*as\\s+([A-Za-z_$][\\w$]*)\\s+from\\s*[\"']([^\"']+)[\"']\\s*;?", in: text) { [self] match, ns in
            let name = ns.substring(with: match.range(at: 1))
            guard let key = loadDependency(spec: ns.substring(with: match.range(at: 2)), base: base) else { return "" }
            return "const \(name) = __mods[\(jsString(key))];"
        }

        // import { a as b } from "x";
        text = replaceMatches("import\\s*\\{([^}]*)\\}\\s*from\\s*[\"']([^\"']+)[\"']\\s*;?", in: text) { [self] match, ns in
            let named = JSBundler.bindingList(ns.substring(with: match.range(at: 1)))
            guard let key = loadDependency(spec: ns.substring(with: match.range(at: 2)), base: base) else { return "" }
            return "const { \(named) } = __mods[\(jsString(key))];"
        }

        // import def from "x";
        text = replaceMatches("import\\s+([A-Za-z_$][\\w$]*)\\s+from\\s*[\"']([^\"']+)[\"']\\s*;?", in: text) { [self] match, ns in
            let name = ns.substring(with: match.range(at: 1))
            guard let key = loadDependency(spec: ns.substring(with: match.range(at: 2)), base: base) else { return "" }
            return "const \(name) = __mods[\(jsString(key))].default;"
        }

        // import "x";
        text = replaceMatches("import\\s*[\"']([^\"']+)[\"']\\s*;?", in: text) { [self] match, ns in
            _ = loadDependency(spec: ns.substring(with: match.range(at: 1)), base: base)
            return ""
        }

        // import.meta
        let baseLiteral = jsString(base.absoluteString)
        text = replaceMatches("import\\.meta\\.url", in: text) { _, _ in baseLiteral }
        text = replaceMatches("import\\.meta(?![\\w$.])", in: text) { _, _ in "({ url: \(baseLiteral) })" }

        // exports
        var mapping: [(exported: String, local: String)] = []
        var hasDefault = false

        text = replaceMatches("export\\s+default\\s+", in: text) { _, _ in
            hasDefault = true
            return "var __default = "
        }

        // export { a, b as c } from "x";  —— 不追踪再导出，直接移除语句
        text = replaceMatches("export\\s*\\{[^}]*\\}\\s*from\\s*[\"'][^\"']+[\"']\\s*;?", in: text) { _, _ in "" }

        // export { a, b as c };
        text = replaceMatches("export\\s*\\{([^}]*)\\}\\s*;?", in: text) { match, ns in
            let body = ns.substring(with: match.range(at: 1))
            for rawItem in body.split(separator: ",") {
                let tokens = rawItem.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" || $0 == "\r" }).map(String.init)
                guard let local = tokens.first else { continue }
                if tokens.count >= 3, tokens[1] == "as" {
                    mapping.append((tokens[2], local))
                } else {
                    mapping.append((local, local))
                }
            }
            return ""
        }

        // export function / class / const / let / var
        text = replaceMatches("export\\s+(async\\s+function|function|class|const|let|var)\\s+([A-Za-z_$][\\w$]*)", in: text) { match, ns in
            let kind = ns.substring(with: match.range(at: 1))
            let name = ns.substring(with: match.range(at: 2))
            mapping.append((name, name))
            return "\(kind) \(name)"
        }

        var entries = mapping.map { "\"\($0.exported)\": \($0.local)" }
        if hasDefault { entries.append("\"default\": __default") }
        exportBody[selfKey] = entries.joined(separator: ", ")
        return text
    }

    private static func bindingList(_ raw: String) -> String {
        raw.split(separator: ",").compactMap { part -> String? in
            let tokens = part.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" || $0 == "\r" }).map(String.init)
            guard let first = tokens.first else { return nil }
            if tokens.count >= 3, tokens[1] == "as" {
                return "\(first): \(tokens[2])"
            }
            return first
        }.joined(separator: ", ")
    }

    private func replaceMatches(_ pattern: String, in text: String, _ body: (NSTextCheckingResult, NSString) -> String) -> String {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return text }
        let ns = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        if matches.isEmpty { return text }
        var result = text
        for match in matches.reversed() {
            let replacement = body(match, ns)
            if let range = Range(match.range, in: result) {
                result.replaceSubrange(range, with: replacement)
            }
        }
        return result
    }
}

// MARK: - JS 宿主环境

private enum JSBootstrap {
    /// 宿主桥接脚本以资源文件形式打包（Resources/bootstrap.js），
    /// 与 Node 测试脚本共用同一份代码，避免 Swift 字符串转义造成差异。
    static let source: String = {
        guard let url = Bundle.main.url(forResource: "bootstrap", withExtension: "js"),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            return ""
        }
        return text
    }()

    static let wrapperPrefix = "(function(){ try { var __r = "
    // drpy2 的 home/category/detail/search 返回的是 JSON 字符串，这里统一归一化成对象后再序列化回 Swift
    static let wrapperSuffix = "; if (typeof __r === 'string') { var __t = __r.trim(); if (__t.charAt(0) === '{' || __t.charAt(0) === '[') { try { __r = JSON.parse(__t); } catch(e) {} } } return JSON.stringify(__r === undefined ? null : __r); } catch(e) { return JSON.stringify({ __jsError: String(e && e.stack ? e.stack : e) }); } })()"
}

// MARK: - 单个 JS 会话（固定线程）

final class JSSession: @unchecked Sendable {
    private let queue = DispatchQueue(label: "com.tvbox.js.session", qos: .userInitiated)
    private let apiURL: String
    private let ext: String?
    private let storageKey: String

    private var ctx: JSContext?
    private var mode = "unknown"
    private let stateLock = NSLock()
    private var _initialized = false
    private var initError: String?

    var isInitialized: Bool {
        stateLock.lock()
        defer { stateLock.unlock() }
        return _initialized
    }

    init(apiURL: String, ext: String?, storageKey: String) {
        self.apiURL = apiURL
        self.ext = ext
        self.storageKey = storageKey
    }

    /// 所有 JS 调用都排到同一个串行队列，保证 JSContext 只在单线程使用。
    func run(_ body: @escaping (JSSession) throws -> JSONValue) async throws -> JSONValue {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<JSONValue, Error>) in
            queue.async {
                do {
                    try self.prepare()
                    let value = try body(self)
                    continuation.resume(returning: value)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    // MARK: 准备

    private func prepare() throws {
        if isInitialized { return }
        if let error = initError { throw EngineError.message(error) }

        let download = HTTP.syncFetch(urlString: apiURL, timeout: 20)
        guard !download.data.isEmpty, let mainCode = String(data: download.data, encoding: .utf8) else {
            throw EngineError.message("无法下载 JS 脚本（HTTP \(download.status)）")
        }
        let base = URL(string: apiURL) ?? URL(string: "https://localhost/")!
        let script = try JSBundler(mainCode: mainCode, mainURL: base).bundle()

        let bootstrap = JSBootstrap.source
        guard !bootstrap.isEmpty else {
            setInitError("缺少 bootstrap.js 资源")
            throw EngineError.message(initError ?? "")
        }
        guard let context = JSContext() else {
            setInitError("无法创建 JavaScriptCore 上下文")
            throw EngineError.message(initError ?? "")
        }
        installHost(on: context)
        context.evaluateScript(bootstrap)
        context.evaluateScript(script)
        if let exception = context.exception {
            context.exception = nil
            setInitError("JS 加载异常：\(exception.toString() ?? "unknown")")
            throw EngineError.message(initError ?? "")
        }
        guard let exports = context.objectForKeyedSubscript("__exports"), !exports.isUndefined, !exports.isNull else {
            setInitError("JS 模块没有导出内容")
            throw EngineError.message(initError ?? "")
        }

        var target: JSValue = exports
        if let candidate = exports.forProperty("default"), !candidate.isUndefined, !candidate.isNull {
            target = candidate
        }
        ctx = context

        var hasHome = false
        if let fn = target.forProperty("home"), !fn.isUndefined, !fn.isNull { hasHome = true }
        var hasHomeContent = false
        if let fn = target.forProperty("homeContent"), !fn.isUndefined, !fn.isNull { hasHomeContent = true }
        if hasHome {
            mode = "drpy"
        } else if hasHomeContent {
            mode = "catvod"
        } else {
            ctx = nil
            setInitError("未知的 JS 蜘蛛格式（未导出 home / homeContent）")
            throw EngineError.message(initError ?? "")
        }
        context.setObject(target, forKeyedSubscript: "__api" as NSString)

        let extArgument: String
        if let ext = ext?.trimmingCharacters(in: .whitespacesAndNewlines), !ext.isEmpty {
            if ext.hasPrefix("{") || ext.hasPrefix("[") {
                extArgument = "JSON.parse(\(jsString(ext)))"
            } else {
                extArgument = jsString(ext)
            }
        } else {
            extArgument = "''"
        }

        let initScript: String
        if mode == "drpy" {
            initScript = "try { __api.init(\(extArgument)); '' } catch(e) { 'INIT_ERR:' + String(e && e.stack ? e.stack : e) }"
        } else {
            initScript = "try { if (typeof __api.init === 'function') { __api.init(\(extArgument)); } '' } catch(e) { 'INIT_ERR:' + String(e && e.stack ? e.stack : e) }"
        }
        let initResult = context.evaluateScript(initScript)?.toString() ?? ""
        if initResult.hasPrefix("INIT_ERR:") {
            ctx = nil
            setInitError("JS 初始化失败：\(String(initResult.prefix(260)))")
            throw EngineError.message(initError ?? "")
        }

        stateLock.lock()
        _initialized = true
        stateLock.unlock()
    }

    private func setInitError(_ message: String) {
        stateLock.lock()
        initError = message
        stateLock.unlock()
    }

    // MARK: 宿主函数

    private func installHost(on ctx: JSContext) {
        let key = storageKey

        let reqBlock: @convention(block) (String, JSValue) -> String = { url, opt in
            JSSession.hostRequest(url: url, opt: opt).text
        }
        ctx.setObject(unsafeBitCast(reqBlock, to: AnyObject.self), forKeyedSubscript: "__host_req" as NSString)

        let reqMetaBlock: @convention(block) (String, JSValue) -> String = { url, opt in
            let result = JSSession.hostRequest(url: url, opt: opt)
            let payload: [String: Any] = ["content": result.text, "headers": result.headers]
            if let data = try? JSONSerialization.data(withJSONObject: payload), let json = String(data: data, encoding: .utf8) {
                return json
            }
            return "{\"content\":\"\",\"headers\":{}}"
        }
        ctx.setObject(unsafeBitCast(reqMetaBlock, to: AnyObject.self), forKeyedSubscript: "__host_req_meta" as NSString)

        let logBlock: @convention(block) (String) -> Void = { message in
            #if DEBUG
            print("[JS:\(key)] \(message)")
            #endif
        }
        ctx.setObject(unsafeBitCast(logBlock, to: AnyObject.self), forKeyedSubscript: "__host_log" as NSString)

        let sleepBlock: @convention(block) (Double) -> Void = { ms in
            let capped = min(max(ms, 0), 3000)
            if capped > 0 { Thread.sleep(forTimeInterval: capped / 1000.0) }
        }
        ctx.setObject(unsafeBitCast(sleepBlock, to: AnyObject.self), forKeyedSubscript: "__host_sleep" as NSString)

        let getBlock: @convention(block) (String) -> String = { storageKey in
            UserDefaults.standard.string(forKey: "jskv.\(key).\(storageKey)") ?? ""
        }
        ctx.setObject(unsafeBitCast(getBlock, to: AnyObject.self), forKeyedSubscript: "__host_get" as NSString)

        let setBlock: @convention(block) (String, String) -> Void = { storageKey, value in
            UserDefaults.standard.set(value, forKey: "jskv.\(key).\(storageKey)")
        }
        ctx.setObject(unsafeBitCast(setBlock, to: AnyObject.self), forKeyedSubscript: "__host_set" as NSString)

        let delBlock: @convention(block) (String) -> Void = { storageKey in
            UserDefaults.standard.removeObject(forKey: "jskv.\(key).\(storageKey)")
        }
        ctx.setObject(unsafeBitCast(delBlock, to: AnyObject.self), forKeyedSubscript: "__host_del" as NSString)
    }

    static func hostRequest(url: String, opt: JSValue) -> (text: String, headers: [String: String]) {
        var method = "GET"
        var headers: [String: String] = [:]
        var body: Data?
        var timeout: TimeInterval = 15

        if opt.isNumber {
            let raw = opt.toDouble()
            if raw > 0 { timeout = min(raw > 1000 ? raw / 1000 : raw, 30) }
        } else if opt.isObject {
            if let methodValue = opt.forProperty("method")?.toString(), methodValue.uppercased() == "POST" {
                method = "POST"
            }
            if let headerValue = opt.forProperty("headers"), headerValue.isObject, let dict = headerValue.toDictionary() {
                for (headerKey, headerVal) in dict {
                    headers["\(headerKey)"] = "\(headerVal)"
                }
            }
            if let bodyValue = opt.forProperty("body"), !bodyValue.isUndefined, !bodyValue.isNull {
                if let text = bodyValue.toString() { body = text.data(using: .utf8) }
            }
            if body == nil, let dataValue = opt.forProperty("data"), !dataValue.isUndefined, !dataValue.isNull {
                if let text = dataValue.toString() { body = text.data(using: .utf8) }
            }
            if let timeoutValue = opt.forProperty("timeout"), timeoutValue.isNumber {
                let raw = timeoutValue.toDouble()
                if raw > 0 { timeout = min(raw > 1000 ? raw / 1000 : raw, 30) }
            }
            if method == "GET", body != nil { method = "POST" }
        }

        let target = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !target.isEmpty else { return ("", [:]) }
        let response = HTTP.syncFetch(urlString: target, method: method, headers: headers, body: body, timeout: timeout)
        if response.status == 0 && response.data.isEmpty { return ("", [:]) }
        return (HTTP.decode(response.data), response.headers)
    }

    // MARK: JS 调用

    private func call(_ expression: String) throws -> JSONValue {
        guard let ctx = ctx else { throw EngineError.message("JS 引擎未初始化") }
        let script = JSBootstrap.wrapperPrefix + expression + JSBootstrap.wrapperSuffix
        let raw = ctx.evaluateScript(script)?.toString() ?? "null"
        guard let data = raw.data(using: .utf8), let value = try? JSONDecoder().decode(JSONValue.self, from: data) else {
            throw EngineError.message("JS 返回值无法解析")
        }
        if let error = value["__jsError"]?.stringValue {
            throw EngineError.message("JS 执行出错：\(String(error.prefix(240)))")
        }
        return value
    }

    func home() throws -> JSONValue {
        try call(mode == "catvod" ? "__api.homeContent(false)" : "__api.home(false)")
    }

    func category(tid: String, page: Int, filters: [String: String]) throws -> JSONValue {
        let filterJSON: String
        if filters.isEmpty {
            filterJSON = "{}"
        } else if let data = try? JSONSerialization.data(withJSONObject: filters, options: []), let text = String(data: data, encoding: .utf8) {
            filterJSON = text
        } else {
            filterJSON = "{}"
        }
        let expression: String
        if mode == "catvod" {
            expression = "__api.categoryContent(\(jsString(tid)), \(page), false, JSON.parse(\(jsString(filterJSON))))"
        } else {
            expression = "__api.category(\(jsString(tid)), \(page), false, JSON.parse(\(jsString(filterJSON))))"
        }
        return try call(expression)
    }

    func detail(id: String) throws -> JSONValue {
        let expression = mode == "catvod"
            ? "__api.detailContent([\(jsString(id))])"
            : "__api.detail(\(jsString(id)))"
        return try call(expression)
    }

    func search(keyword: String, page: Int) throws -> JSONValue {
        let expression: String
        if mode == "catvod" {
            expression = "__api.searchContent(\(jsString(keyword)), false, \(page))"
        } else {
            expression = "__api.search(\(jsString(keyword)), false, \(page))"
        }
        return try call(expression)
    }

    func play(flag: String, id: String) throws -> JSONValue {
        let expression = mode == "catvod"
            ? "__api.playerContent(\(jsString(flag)), \(jsString(id)), [])"
            : "__api.play(\(jsString(flag)), \(jsString(id)), [])"
        return try call(expression)
    }
}

// MARK: - drpy 返回值 → 业务模型

enum JSMap {
    static func home(_ json: JSONValue) -> HomeResult {
        var categories: [Category] = []
        for item in json["class"]?.arrayValue ?? [] {
            if let obj = item.objectValue {
                let id = obj["type_id"]?.stringValue ?? obj["id"]?.stringValue ?? ""
                let name = obj["type_name"]?.stringValue ?? obj["name"]?.stringValue ?? ""
                if !id.isEmpty { categories.append(Category(id: id, name: name.isEmpty ? id : name)) }
            } else if let text = item.stringValue, !text.isEmpty {
                categories.append(Category(id: text, name: text))
            }
        }
        return HomeResult(categories: categories, filters: CMSEngine.parseFilters(json["filters"]))
    }

    static func list(_ json: JSONValue, page: Int) -> VodListResult {
        let items = Vod.list(from: json)
        let pageCount = json["pagecount"]?.intValue ?? 0
        let hasMore: Bool
        if pageCount > 0 {
            hasMore = page < pageCount
        } else {
            hasMore = items.count >= 20
        }
        return VodListResult(items: items, page: page, pageCount: pageCount, hasMore: hasMore)
    }

    static func detail(_ json: JSONValue) throws -> VodDetail {
        guard let first = json["list"]?.arrayValue?.first, let detail = VodDetail.make(from: first) else {
            throw EngineError.message("JS 详情返回为空")
        }
        return detail
    }

    static func play(_ json: JSONValue) -> PlayResolution {
        let url = json["url"]?.stringValue ?? ""
        let parse = (json["parse"]?.intValue ?? 0) != 0
        return PlayResolution(url: url, parse: PlayURL.requiresParse(url, reportedParse: parse))
    }
}

// MARK: - JS 引擎（drpy / catvod JS 蜘蛛）

actor JSEngine: SpiderEngine {
    static let shared = JSEngine()

    private var sessions: [String: JSSession] = [:]
    private var sessionOrder: [String] = []
    private let maxSessions = 3

    private func sessionKey(_ ctx: EngineContext) -> String {
        "\(ctx.site.key)|\(ctx.resolvedAPI)|\(ctx.resolvedExt ?? "")"
    }

    private func session(for ctx: EngineContext) -> JSSession {
        let key = sessionKey(ctx)
        if let existing = sessions[key] { return existing }
        let created = JSSession(apiURL: ctx.resolvedAPI, ext: ctx.resolvedExt, storageKey: ctx.site.key)
        sessions[key] = created
        sessionOrder.append(key)
        while sessionOrder.count > maxSessions {
            let evicted = sessionOrder.removeFirst()
            sessions[evicted] = nil
        }
        return created
    }

    private func withSession(_ ctx: EngineContext, _ body: @escaping @Sendable (JSSession) throws -> JSONValue) async throws -> JSONValue {
        let key = sessionKey(ctx)
        let current = session(for: ctx)
        do {
            return try await current.run(body)
        } catch {
            // 初始化失败不缓存会话，让下一次调用可以重新下载 / 重试
            if !current.isInitialized {
                sessions[key] = nil
                sessionOrder.removeAll { $0 == key }
            }
            throw error
        }
    }

    func home(_ ctx: EngineContext) async throws -> HomeResult {
        let json = try await withSession(ctx) { session in try session.home() }
        return JSMap.home(json)
    }

    func category(_ ctx: EngineContext, tid: String, page: Int, filters: [String: String]) async throws -> VodListResult {
        let json = try await withSession(ctx) { session in try session.category(tid: tid, page: page, filters: filters) }
        return JSMap.list(json, page: page)
    }

    func detail(_ ctx: EngineContext, id: String) async throws -> VodDetail {
        let json = try await withSession(ctx) { session in try session.detail(id: id) }
        return try JSMap.detail(json)
    }

    func search(_ ctx: EngineContext, keyword: String, page: Int) async throws -> VodListResult {
        let json = try await withSession(ctx) { session in try session.search(keyword: keyword, page: page) }
        return JSMap.list(json, page: page)
    }

    func play(_ ctx: EngineContext, flag: String, id: String) async throws -> PlayResolution {
        let json = try await withSession(ctx) { session in try session.play(flag: flag, id: id) }
        return JSMap.play(json)
    }
}
