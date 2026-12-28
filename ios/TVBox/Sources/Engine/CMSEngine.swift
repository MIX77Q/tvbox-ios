import Foundation

/// 苹果 CMS（MacCMS）采集接口：`?ac=list / ac=videolist / ac=detail`。
/// 覆盖 type 0 / 1 / 4 且 api 为 http 地址的站点（三条示例配置里共有 50+ 个）。
struct CMSEngine: SpiderEngine {

    // MARK: - 请求

    private func request(_ ctx: EngineContext, _ params: [String: String]) async throws -> JSONValue {
        guard let url = cmsURL(ctx.resolvedAPI, params: params) else {
            throw EngineError.message("无效的采集接口地址")
        }
        let (data, http) = try await HTTP.fetch(url.absoluteString, timeout: 15)
        guard (200..<400).contains(http.statusCode) else {
            throw EngineError.message("接口返回 HTTP \(http.statusCode)")
        }
        guard let json = try? JSONDecoder().decode(JSONValue.self, from: data) else {
            throw EngineError.message("接口返回的不是 JSON")
        }
        return json
    }

    private func cmsURL(_ api: String, params: [String: String]) -> URL? {
        guard var components = URLComponents(string: api) else { return HTTP.makeURL(api) }
        let dropped: Set<String> = ["ac", "pg", "wd", "t", "ids", "h", "from", "ac=list"]
        var items = (components.queryItems ?? []).filter { !dropped.contains($0.name) }
        for (key, value) in params.sorted(by: { $0.key < $1.key }) {
            items.append(URLQueryItem(name: key, value: value))
        }
        components.queryItems = items
        return components.url ?? HTTP.makeURL(api)
    }

    // MARK: - SpiderEngine

    func home(_ ctx: EngineContext) async throws -> HomeResult {
        let json = try await request(ctx, ["ac": "list"])
        var categories: [Category] = []
        if let array = json["class"]?.arrayValue {
            for item in array {
                if let obj = item.objectValue {
                    let tid = obj["type_id"]?.stringValue ?? ""
                    let name = obj["type_name"]?.stringValue ?? ""
                    if !tid.isEmpty, !name.isEmpty {
                        categories.append(Category(id: tid, name: name))
                    }
                } else if let text = item.stringValue, !text.isEmpty {
                    categories.append(Category(id: text, name: text))
                }
            }
        }
        return HomeResult(categories: categories, filters: Self.parseFilters(json["filters"]))
    }

    func category(_ ctx: EngineContext, tid: String, page: Int, filters: [String: String]) async throws -> VodListResult {
        var params: [String: String] = ["ac": "videolist", "t": tid, "pg": String(max(1, page))]
        for (key, value) in filters where !value.isEmpty {
            params[key] = value
        }
        var json = try await request(ctx, params)
        var list = json["list"]?.arrayValue ?? []

        // 少数采集站不支持 videolist 分页，退回 list → detail(ids) 两步取数。
        if list.isEmpty, page == 1, filters.isEmpty {
            if let alt = try? await request(ctx, ["ac": "list", "t": tid, "pg": "1"]),
               let altList = alt["list"]?.arrayValue, !altList.isEmpty {
                let ids = altList.compactMap { $0["vod_id"]?.stringValue }.prefix(20).joined(separator: ",")
                if !ids.isEmpty,
                   let detail = try? await request(ctx, ["ac": "detail", "ids": ids]),
                   let detailList = detail["list"]?.arrayValue, !detailList.isEmpty {
                    json = detail
                    list = detailList
                } else {
                    json = alt
                    list = altList
                }
            }
        }

        let items = list.compactMap { Vod.make(from: $0) }
        let pageCount = json["pagecount"]?.intValue ?? 0
        let limit = max(json["limit"]?.intValue ?? 20, 1)
        let hasMore: Bool
        if pageCount > 0 {
            hasMore = page < pageCount
        } else {
            hasMore = items.count >= limit && !items.isEmpty
        }
        return VodListResult(items: items, page: page, pageCount: pageCount, hasMore: hasMore)
    }

    func detail(_ ctx: EngineContext, id: String) async throws -> VodDetail {
        var json = try await request(ctx, ["ac": "detail", "ids": id])
        var list = json["list"]?.arrayValue ?? []
        if list.isEmpty {
            json = try await request(ctx, ["ac": "videolist", "ids": id])
            list = json["list"]?.arrayValue ?? []
        }
        if list.isEmpty {
            json = try await request(ctx, ["ac": "videolist", "wd": id])
            list = json["list"]?.arrayValue ?? []
        }
        guard let first = list.first, let detail = VodDetail.make(from: first) else {
            throw EngineError.message("未找到影片详情")
        }
        return detail
    }

    func search(_ ctx: EngineContext, keyword: String, page: Int) async throws -> VodListResult {
        let json = try await request(ctx, ["ac": "videolist", "wd": keyword, "pg": String(max(1, page))])
        let items = (json["list"]?.arrayValue ?? []).compactMap { Vod.make(from: $0) }
        let pageCount = json["pagecount"]?.intValue ?? 0
        let hasMore = pageCount > 0 ? page < pageCount : items.count >= 20
        return VodListResult(items: items, page: page, pageCount: pageCount, hasMore: hasMore)
    }

    func play(_ ctx: EngineContext, flag: String, id: String) async throws -> PlayResolution {
        // 采集接口给出的播放地址本身就是最终地址，是否需要解析由地址形态决定。
        PlayResolution(url: id, parse: !PlayURL.isDirect(id))
    }

    // MARK: - 筛选器

    /// 解析 MacCMS 的 `filters`：
    /// `{ "type_id": [ { "key": "area", "name": "地区", "value": [ {"n":"全部","v":""}, ... ] } ] }`
    static func parseFilters(_ value: JSONValue?) -> [String: [FilterGroup]] {
        guard let obj = value?.objectValue else { return [:] }
        var result: [String: [FilterGroup]] = [:]
        for (tid, groupsValue) in obj {
            var groups: [FilterGroup] = []
            for item in groupsValue.arrayValue ?? [] {
                guard let groupObj = item.objectValue else { continue }
                let key = groupObj["key"]?.stringValue ?? ""
                let name = groupObj["name"]?.stringValue ?? key
                var options: [FilterOption] = []
                for optionValue in groupObj["value"]?.arrayValue ?? [] {
                    if let optionObj = optionValue.objectValue {
                        let optionName = optionObj["n"]?.stringValue ?? optionObj["name"]?.stringValue ?? ""
                        let optionValue = optionObj["v"]?.stringValue ?? optionObj["value"]?.stringValue ?? optionName
                        options.append(FilterOption(name: optionName.isEmpty ? optionValue : optionName, value: optionValue))
                    } else if let text = optionValue.stringValue {
                        options.append(FilterOption(name: text, value: text))
                    }
                }
                if !key.isEmpty {
                    groups.append(FilterGroup(key: key, name: name, options: options))
                }
            }
            if !groups.isEmpty { result[tid] = groups }
        }
        return result
    }
}
