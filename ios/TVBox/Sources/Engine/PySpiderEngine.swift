import Foundation

/// Python 蜘蛛引擎：把 tvbox-py 风格的 `.py` 站点交给嵌入式 CPython 运行。
///
/// Swift 侧负责：下载并缓存蜘蛛源码、序列化调用参数、把返回值映射成统一业务模型；
/// Python 侧（Resources/python/tvbox_bridge.py + base/spider.py + 纯 Python 依赖）负责执行。
actor PySpiderEngine: SpiderEngine {
    static let shared = PySpiderEngine()

    private var sources: [String: String] = [:]
    private var loading: [String: Task<String, Error>] = [:]

    // MARK: - 源码缓存

    private func source(for api: String) async throws -> String {
        if let cached = sources[api] { return cached }
        if let existing = loading[api] { return try await existing.value }
        let task = Task { try await HTTP.fetchText(api, timeout: 25) }
        loading[api] = task
        defer { loading[api] = nil }
        do {
            let text = try await task.value
            sources[api] = text
            return text
        } catch {
            throw EngineError.message("无法下载 Python 蜘蛛：\(error.localizedDescription)")
        }
    }

    private func extText(for ctx: EngineContext) -> String {
        if let text = ctx.resolvedExt, !text.isEmpty { return text }
        if let ext = ctx.site.ext, ext.objectValue != nil,
           let data = try? JSONEncoder().encode(ext), let text = String(data: data, encoding: .utf8) {
            return text
        }
        return ""
    }

    private func call(_ ctx: EngineContext, action: String, params: [String: JSONValue], timeout: TimeInterval = 45) async throws -> JSONValue {
        let api = ctx.resolvedAPI
        guard !api.isEmpty else { throw EngineError.message("Python 蜘蛛地址为空") }
        let code = try await source(for: api)
        let paramsJSON: String
        if let data = try? JSONEncoder().encode(params), let text = String(data: data, encoding: .utf8) {
            paramsJSON = text
        } else {
            paramsJSON = "{}"
        }
        return try await PyRuntime.shared.run(
            key: ctx.site.key,
            api: api,
            source: code,
            ext: extText(for: ctx),
            action: action,
            params: paramsJSON,
            timeout: timeout
        )
    }

    // MARK: - SpiderEngine

    func home(_ ctx: EngineContext) async throws -> HomeResult {
        let data = try await call(ctx, action: "home", params: ["filter": .bool(false)])
        return JSMap.home(data)
    }

    func category(_ ctx: EngineContext, tid: String, page: Int, filters: [String: String]) async throws -> VodListResult {
        let params: [String: JSONValue] = [
            "tid": .string(tid),
            "pg": .number(Double(max(1, page))),
            "filter": .bool(!filters.isEmpty),
            "extend": .object(filters.mapValues { JSONValue.string($0) }),
        ]
        let data = try await call(ctx, action: "category", params: params)
        return JSMap.list(data, page: page)
    }

    func detail(_ ctx: EngineContext, id: String) async throws -> VodDetail {
        let data = try await call(ctx, action: "detail", params: ["ids": .array([.string(id)])])
        return try JSMap.detail(data)
    }

    func search(_ ctx: EngineContext, keyword: String, page: Int) async throws -> VodListResult {
        let params: [String: JSONValue] = [
            "key": .string(keyword),
            "quick": .bool(false),
            "pg": .string(String(max(1, page))),
        ]
        let data = try await call(ctx, action: "search", params: params)
        return JSMap.list(data, page: page)
    }

    func play(_ ctx: EngineContext, flag: String, id: String) async throws -> PlayResolution {
        let params: [String: JSONValue] = [
            "flag": .string(flag),
            "id": .string(id),
            "vip_flags": .array([]),
        ]
        let data = try await call(ctx, action: "play", params: params, timeout: 60)
        let url = data["url"]?.stringValue ?? ""
        let parse = (data["parse"]?.intValue ?? 0) != 0
        var headers: [String: String] = [:]
        if let headerText = data["header"]?.stringValue, !headerText.isEmpty,
           let headerData = headerText.data(using: .utf8),
           let parsed = try? JSONDecoder().decode(JSONValue.self, from: headerData),
           let object = parsed.objectValue {
            for (key, value) in object {
                if let text = value.stringValue, !text.isEmpty { headers[key] = text }
            }
        } else if let object = data["header"]?.objectValue {
            for (key, value) in object {
                if let text = value.stringValue, !text.isEmpty { headers[key] = text }
            }
        }
        return PlayResolution(url: url, parse: PlayURL.requiresParse(url, reportedParse: parse), headers: headers)
    }
}
