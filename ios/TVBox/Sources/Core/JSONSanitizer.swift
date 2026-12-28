import Foundation

/// 清洗 TVBox 配置文本：去 BOM、去 `//` 与 `/* */` 注释、去尾随逗号。
/// 不少第三方配置不是严格 JSON，直接交给 JSONDecoder 会解析失败。
enum JSONSanitizer {
    static func clean(_ input: String) -> String {
        let text = input.replacingOccurrences(of: "\u{FEFF}", with: "")
        let chars = Array(text)
        var output = String()
        output.reserveCapacity(chars.count)

        var inString = false
        var escaped = false
        var inLineComment = false
        var inBlockComment = false
        var index = 0

        while index < chars.count {
            let ch = chars[index]

            if inLineComment {
                if ch == "\n" || ch == "\r" {
                    inLineComment = false
                    output.append(ch)
                }
                index += 1
                continue
            }

            if inBlockComment {
                if ch == "*", index + 1 < chars.count, chars[index + 1] == "/" {
                    inBlockComment = false
                    index += 2
                } else {
                    index += 1
                }
                continue
            }

            if inString {
                output.append(ch)
                if escaped {
                    escaped = false
                } else if ch == "\\" {
                    escaped = true
                } else if ch == "\"" {
                    inString = false
                }
                index += 1
                continue
            }

            if ch == "\"" {
                inString = true
                output.append(ch)
                index += 1
                continue
            }

            if ch == "/", index + 1 < chars.count {
                let next = chars[index + 1]
                if next == "/" {
                    inLineComment = true
                    index += 2
                    continue
                }
                if next == "*" {
                    inBlockComment = true
                    index += 2
                    continue
                }
            }

            output.append(ch)
            index += 1
        }

        return removingTrailingCommas(output)
    }

    private static func removingTrailingCommas(_ text: String) -> String {
        let chars = Array(text)
        var output = String()
        output.reserveCapacity(chars.count)

        var inString = false
        var escaped = false
        var index = 0

        while index < chars.count {
            let ch = chars[index]

            if inString {
                output.append(ch)
                if escaped {
                    escaped = false
                } else if ch == "\\" {
                    escaped = true
                } else if ch == "\"" {
                    inString = false
                }
                index += 1
                continue
            }

            if ch == "\"" {
                inString = true
                output.append(ch)
                index += 1
                continue
            }

            if ch == "," {
                var probe = index + 1
                while probe < chars.count, chars[probe] == " " || chars[probe] == "\t" || chars[probe] == "\n" || chars[probe] == "\r" {
                    probe += 1
                }
                if probe < chars.count, chars[probe] == "}" || chars[probe] == "]" {
                    index += 1
                    continue
                }
            }

            output.append(ch)
            index += 1
        }

        return output
    }
}

/// 把字符串拼到基础地址上：支持 http(s)、`//`、`/`、`./`、`../` 与相对路径。
func resolveURLString(_ raw: String, base: URL) -> String {
    let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if value.isEmpty { return value }
    let lower = value.lowercased()
    if lower.hasPrefix("http://") || lower.hasPrefix("https://") { return value }
    if value.hasPrefix("//") { return "https:" + value }
    if let url = URL(string: value, relativeTo: base)?.absoluteURL {
        return url.absoluteString
    }
    return value
}

/// 仅当字符串确实像 URL 时才按相对地址解析，避免把内联 JSON / 文本改写坏。
func normalizeExtString(_ raw: String?, base: URL) -> String? {
    guard let raw = raw else { return nil }
    let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if value.isEmpty { return nil }
    let lower = value.lowercased()
    if lower.hasPrefix("http://") || lower.hasPrefix("https://") || value.hasPrefix("//") {
        return resolveURLString(value, base: base)
    }
    if value.hasPrefix("./") || value.hasPrefix("../") || value.hasPrefix("/") {
        return resolveURLString(value, base: base)
    }
    return value
}

/// HTML 文本工具：去掉标签与常见实体。
enum HTMLUtils {
    static func strip(_ input: String) -> String {
        var text = input
        text = text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        let entities: [(String, String)] = [
            ("&nbsp;", " "), ("&amp;", "&"), ("&lt;", "<"), ("&gt;", ">"),
            ("&quot;", "\""), ("&#39;", "'"), ("&apos;", "'"), ("&#34;", "\""),
            ("&#x27;", "'"), ("\r\n", "\n")
        ]
        for (key, value) in entities {
            text = text.replacingOccurrences(of: key, with: value)
        }
        text = text.replacingOccurrences(of: "[ \\t]+", with: " ", options: .regularExpression)
        text = text.replacingOccurrences(of: "\\n{3,}", with: "\n\n", options: .regularExpression)
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
