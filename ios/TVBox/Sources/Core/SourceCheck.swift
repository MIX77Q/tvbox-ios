import Foundation

/// 单个源 / 子仓的检查结果。
struct SourceCheckResult: Identifiable, Sendable {
    enum Status: String, Sendable {
        case ok
        case warn
        case fail

        var label: String {
            switch self {
            case .ok: return "正常"
            case .warn: return "异常"
            case .fail: return "失败"
            }
        }
    }

    let id: String
    let name: String
    let url: String
    let status: Status
    let latencyMs: Int
    let message: String
    let isChild: Bool
}

/// 源检查：并发检测每个配置源 / 多仓子源的连通性、响应耗时、JSON 形态与可用站点数量。
enum SourceChecker {
    struct Target: Identifiable, Sendable {
        let id: String
        let name: String
        let url: String
        let isChild: Bool
        let order: Int

        init(id: String? = nil, name: String, url: String, isChild: Bool = false, order: Int = 0) {
            self.id = id ?? "\(name)|\(url)|\(isChild)"
            self.name = name
            self.url = url
            self.isChild = isChild
            self.order = order
        }
    }

    static func check(_ target: Target, timeout: TimeInterval = 12) async -> SourceCheckResult {
        let start = Date()
        guard let parsed = HTTP.makeURL(target.url) else {
            return SourceCheckResult(
                id: target.id, name: target.name, url: target.url, status: .fail,
                latencyMs: 0, message: "地址无效（需要 http/https 开头）", isChild: target.isChild
            )
        }
        do {
            let (data, http) = try await HTTP.fetch(target.url, timeout: timeout)
            let ms = Int(Date().timeIntervalSince(start) * 1000)
            guard (200..<400).contains(http.statusCode) else {
                return SourceCheckResult(
                    id: target.id, name: target.name, url: target.url, status: .fail,
                    latencyMs: ms, message: "HTTP \(http.statusCode)", isChild: target.isChild
                )
            }
            guard !data.isEmpty else {
                return SourceCheckResult(
                    id: target.id, name: target.name, url: target.url, status: .warn,
                    latencyMs: ms, message: "服务器返回空内容", isChild: target.isChild
                )
            }
            let text = HTTP.decode(data)
            guard let config = TVBoxConfig(raw: text, sourceURL: parsed) else {
                let lower = text.lowercased()
                let message: String
                if lower.contains("<html") || lower.contains("<!doctype") {
                    message = "返回 HTML 页面，可能被拦截或地址已失效"
                } else {
                    message = "不是有效的 TVBox JSON（\(formatBytes(data.count))）"
                }
                return SourceCheckResult(
                    id: target.id, name: target.name, url: target.url, status: .warn,
                    latencyMs: ms, message: message, isChild: target.isChild
                )
            }
            if config.isMultiRepo {
                return SourceCheckResult(
                    id: target.id, name: target.name, url: target.url, status: .ok,
                    latencyMs: ms, message: "多仓 · \(config.repos.count) 个仓库", isChild: target.isChild
                )
            }
            let stats = config.stats
            if stats.total == 0 {
                let message: String
                if !config.lives.isEmpty {
                    message = "无点播站点 · 直播 \(config.lives.count)"
                } else if !config.repos.isEmpty {
                    message = "多仓 · \(config.repos.count) 个仓库（同时有 \(config.repos.count) 个子源）"
                } else {
                    message = "JSON 有效但没有站点 / 直播 / 多仓字段"
                }
                return SourceCheckResult(
                    id: target.id, name: target.name, url: target.url, status: .warn,
                    latencyMs: ms, message: message, isChild: target.isChild
                )
            }
            if stats.playable == 0 {
                return SourceCheckResult(
                    id: target.id, name: target.name, url: target.url, status: .warn,
                    latencyMs: ms, message: "站点 \(stats.total) 个，可用 0（全部依赖未支持的 Java 插件）", isChild: target.isChild
                )
            }
            return SourceCheckResult(
                id: target.id, name: target.name, url: target.url, status: .ok,
                latencyMs: ms, message: "站点 \(stats.total)（可用 \(stats.playable)）· 直播 \(config.lives.count) · 解析 \(config.parses.count)",
                isChild: target.isChild
            )
        } catch {
            let ms = Int(Date().timeIntervalSince(start) * 1000)
            return SourceCheckResult(
                id: target.id, name: target.name, url: target.url, status: .fail,
                latencyMs: ms, message: describe(error), isChild: target.isChild
            )
        }
    }

    /// 并发检查全部目标，结果按 `order` 排序（主源在前、子仓紧跟其后）。
    static func checkAll(_ targets: [Target]) async -> [SourceCheckResult] {
        guard !targets.isEmpty else { return [] }
        let results = await withTaskGroup(of: (Int, SourceCheckResult).self) { group in
            for (index, target) in targets.enumerated() {
                group.addTask {
                    (index, await check(target))
                }
            }
            var collected: [SourceCheckResult] = []
            for await (_, result) in group {
                collected.append(result)
            }
            return collected
        }
        var orderMap: [String: Int] = [:]
        for (index, target) in targets.enumerated() {
            orderMap[target.id] = index
        }
        return results.sorted { (orderMap[$0.id] ?? 0) < (orderMap[$1.id] ?? 0) }
    }

    /// 汇总文本（分享 / 复制用）。
    static func summaryText(results: [SourceCheckResult]) -> String {
        guard !results.isEmpty else { return "尚未检查任何配置源" }
        let ok = results.filter { $0.status == .ok }.count
        let warn = results.filter { $0.status == .warn }.count
        let fail = results.filter { $0.status == .fail }.count
        var lines = ["源检查结果：正常 \(ok) · 异常 \(warn) · 失败 \(fail)"]
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        lines.append("检查时间：\(formatter.string(from: Date()))")
        for result in results {
            let indent = result.isChild ? "  └ " : ""
            lines.append("\(indent)\(result.name) [\(result.status.label) · \(result.latencyMs)ms] \(result.message)")
            lines.append("\(indent)  \(result.url)")
        }
        return lines.joined(separator: "\n")
    }

    private static func formatBytes(_ bytes: Int) -> String {
        if bytes >= 1_048_576 { return String(format: "%.1fMB", Double(bytes) / 1_048_576.0) }
        if bytes >= 1024 { return String(format: "%.1fKB", Double(bytes) / 1024.0) }
        return "\(bytes)B"
    }

    private static func describe(_ error: Error) -> String {
        if let urlError = error as? URLError {
            switch urlError.code {
            case .timedOut: return "请求超时"
            case .cannotConnectToHost: return "无法连接服务器"
            case .notConnectedToInternet: return "设备未联网"
            case .cannotFindHost: return "域名解析失败"
            case .dnsLookupFailed: return "DNS 解析失败"
            case .secureConnectionFailed, .serverCertificateUntrusted, .serverCertificateHasBadDate, .serverCertificateUntrusted:
                return "TLS / 证书错误"
            default: return urlError.localizedDescription
            }
        }
        return error.localizedDescription
    }
}
