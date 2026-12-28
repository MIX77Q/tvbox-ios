import Foundation

enum HTTPError: LocalizedError {
    case invalidURL(String)
    case status(Int)
    case empty

    var errorDescription: String? {
        switch self {
        case .invalidURL(let value): return "无效的地址：\(value)"
        case .status(let code): return "服务器返回 HTTP \(code)"
        case .empty: return "服务器没有返回内容"
        }
    }
}

/// 极简 HTTP 层：async/await 供界面与引擎调用，另有同步阻塞版本供 JavaScriptCore 宿主函数使用。
enum HTTP {
    static let defaultUA = "Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1"

    static func makeURL(_ raw: String) -> URL? {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.isEmpty { return nil }
        if let url = URL(string: value) { return url }
        if let encoded = value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           let url = URL(string: encoded) {
            return url
        }
        return nil
    }

    static func fetch(_ raw: String, headers: [String: String] = [:], timeout: TimeInterval = 15, method: String = "GET", body: Data? = nil) async throws -> (Data, HTTPURLResponse) {
        guard let url = makeURL(raw) else { throw HTTPError.invalidURL(raw) }
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.httpMethod = method
        request.httpBody = body
        request.setValue(defaultUA, forHTTPHeaderField: "User-Agent")
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw HTTPError.empty }
        return (data, http)
    }

    static func fetchText(_ raw: String, headers: [String: String] = [:], timeout: TimeInterval = 15) async throws -> String {
        let (data, http) = try await fetch(raw, headers: headers, timeout: timeout)
        guard (200..<400).contains(http.statusCode) else { throw HTTPError.status(http.statusCode) }
        let text = decode(data)
        if text.isEmpty { throw HTTPError.empty }
        return text
    }

    /// 优先 UTF-8，失败后回退 GB18030（大量采集站仍使用 GBK 页面）。
    static func decode(_ data: Data) -> String {
        if let text = String(data: data, encoding: .utf8) { return text }
        let gbRaw = CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue))
        if let text = String(data: data, encoding: String.Encoding(rawValue: gbRaw)) { return text }
        if let text = String(data: data, encoding: .utf16) { return text }
        return String(data: data, encoding: .isoLatin1) ?? ""
    }

    /// 同步请求：在后台队列里阻塞等待 URLSession 完成，供 JS 引擎的 `req()` 使用。
    static func syncFetch(urlString: String, method: String = "GET", headers: [String: String] = [:], body: Data? = nil, timeout: TimeInterval = 15) -> SyncResponse {
        guard let url = makeURL(urlString) else { return SyncResponse() }
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.httpMethod = method
        request.httpBody = body
        request.setValue(defaultUA, forHTTPHeaderField: "User-Agent")
        request.setValue("*/*", forHTTPHeaderField: "Accept")
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        let box = SyncBox()
        let semaphore = DispatchSemaphore(value: 0)
        let task = URLSession.shared.dataTask(with: request) { data, response, _ in
            box.data = data ?? Data()
            if let http = response as? HTTPURLResponse {
                box.status = http.statusCode
                var collected: [String: String] = [:]
                for (key, value) in http.allHeaderFields {
                    collected["\(key)"] = "\(value)"
                }
                box.headers = collected
            }
            semaphore.signal()
        }
        task.resume()
        if semaphore.wait(timeout: .now() + timeout + 2) == .timedOut {
            task.cancel()
            return SyncResponse()
        }
        return SyncResponse(data: box.data, status: box.status, headers: box.headers)
    }
}

struct SyncResponse: Sendable {
    var data = Data()
    var status = 0
    var headers: [String: String] = [:]
}

private final class SyncBox: @unchecked Sendable {
    var data = Data()
    var status = 0
    var headers: [String: String] = [:]
}
