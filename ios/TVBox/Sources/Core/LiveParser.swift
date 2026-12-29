import Foundation

struct LiveChannel: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let url: String
    let group: String
    let logo: String
    /// 线路标注（如 `LR•IPV4•2『线路1』`），来自源里 `url$标注` 的 `$` 后半段。
    let line: String

    init(id: String, name: String, url: String, group: String, logo: String, line: String = "") {
        self.id = id
        self.name = name
        self.url = url
        self.group = group
        self.logo = logo
        self.line = line
    }
}

/// 直播源解析：同时支持 M3U（`#EXTINF`）与 TVBox 文本格式（`频道名,#genre#` + `频道名,地址`）。
enum LiveParser {
    static func parse(_ text: String) -> [LiveChannel] {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return [] }
        if trimmed.contains("#EXTINF") || trimmed.hasPrefix("#EXTM3U") {
            return parseM3U(trimmed)
        }
        return parseTXT(trimmed)
    }

    private static func parseM3U(_ text: String) -> [LiveChannel] {
        var channels: [LiveChannel] = []
        var pendingName = ""
        var pendingGroup = ""
        var pendingLogo = ""

        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty { continue }
            if line.hasPrefix("#EXTINF") {
                pendingLogo = attribute(line, "tvg-logo")
                pendingGroup = attribute(line, "group-title")
                if let comma = line.range(of: ",", options: .backwards) {
                    pendingName = String(line[comma.upperBound...]).trimmingCharacters(in: .whitespaces)
                } else {
                    pendingName = ""
                }
                continue
            }
            if line.hasPrefix("#") { continue }
            guard line.lowercased().hasPrefix("http") else {
                pendingName = ""; pendingGroup = ""; pendingLogo = ""
                continue
            }
            let name = pendingName.isEmpty ? "频道\(channels.count + 1)" : pendingName
            let parts = PlayURL.splitLineSuffix(line)
            channels.append(LiveChannel(
                id: "\(channels.count)|\(name)|\(parts.url)",
                name: name,
                url: parts.url,
                group: pendingGroup.isEmpty ? "默认" : pendingGroup,
                logo: pendingLogo,
                line: parts.line ?? ""
            ))
            pendingName = ""; pendingGroup = ""; pendingLogo = ""
        }
        return channels
    }

    private static func parseTXT(_ text: String) -> [LiveChannel] {
        var channels: [LiveChannel] = []
        var group = "默认"
        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty || line.hasPrefix("#") { continue }
            if line.contains(",#genre#") {
                let name = line.components(separatedBy: ",").first?.trimmingCharacters(in: .whitespaces) ?? ""
                group = name.isEmpty ? "默认" : name
                continue
            }
            guard let comma = line.firstIndex(of: ",") else { continue }
            let name = String(line[line.startIndex..<comma]).trimmingCharacters(in: .whitespaces)
            let address = String(line[line.index(after: comma)...]).trimmingCharacters(in: .whitespaces)
            guard !name.isEmpty, address.lowercased().hasPrefix("http") else { continue }
            let parts = PlayURL.splitLineSuffix(address)
            channels.append(LiveChannel(
                id: "\(channels.count)|\(name)|\(parts.url)",
                name: name,
                url: parts.url,
                group: group,
                logo: "",
                line: parts.line ?? ""
            ))
        }
        return channels
    }

    private static func attribute(_ line: String, _ key: String) -> String {
        guard let start = line.range(of: "\(key)=\"") else { return "" }
        let rest = line[start.upperBound...]
        guard let end = rest.firstIndex(of: "\"") else { return "" }
        return String(rest[..<end])
    }
}
