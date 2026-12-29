import Foundation

/// 启动自检：只有带 `-tvbox-selftest` 启动参数时才运行（正常启动完全不受影响）。
/// 作用是把「内嵌 Python 运行时」这条平时很难在 CI 里触发的路径真正跑一遍，
/// 并把关键信息打到标准输出，供 CI 的模拟器冒烟步骤捕获。
enum SelfTest {
    static var isRequested: Bool {
        ProcessInfo.processInfo.arguments.contains("-tvbox-selftest")
    }

    private static let tinySpider = [
        "from base.spider import Spider",
        "",
        "class Spider(Spider):",
        "    def getName(self):",
        "        return '自检站点'",
        "",
        "    def homeContent(self, filter):",
        "        return {'class': [{'type_id': '1', 'type_name': '电影'}]}",
        "",
        "    def homeVideoContent(self):",
        "        return {'list': []}",
        "",
        "    def categoryContent(self, tid, pg, filter, extend):",
        "        return {'list': [{'vod_id': 'v1', 'vod_name': '自检影片', 'vod_pic': '', 'vod_remarks': 'HD'}]}",
        "",
        "    def detailContent(self, ids):",
        "        return {'list': [{'vod_id': 'v1', 'vod_name': '自检影片', 'vod_play_from': '线路1', 'vod_play_url': '第1集$http://example.com/a.m3u8'}]}",
        "",
        "    def searchContent(self, key, quick, pg='1'):",
        "        return {'list': []}",
        "",
        "    def playerContent(self, flag, id, vipFlags=None):",
        "        return {'parse': 1, 'url': id}",
    ].joined(separator: "\n")

    private static func emit(_ line: String) {
        print(line)
        fflush(stdout)
    }

    private static func encode(_ value: JSONValue) -> String {
        guard let data = try? JSONEncoder().encode(value) else { return "<encode failed>" }
        return String(data: data, encoding: .utf8) ?? "<not utf8>"
    }

    static func run() async {
        PyRuntime.verboseLogging = true
        emit("SELFTEST begin")
        let fm = FileManager.default
        let res = Bundle.main.resourceURL?.path ?? ""
        emit("SELFTEST bundle=\(res)")
        for rel in [
            "bootstrap.js",
            "Frameworks/Python.framework/Python",
            "python/lib/python3.13/site-packages/tvbox_bridge.py",
            "python/lib/python3.13/site-packages/base/spider.py",
            "python/lib/python3.13/site-packages/Crypto/Cipher/AES.py",
            "python/lib/python3.13/site-packages/lxml/etree.py",
        ] {
            emit("SELFTEST file \(rel) = \(fm.fileExists(atPath: res + "/" + rel))")
        }

        // 1) 内嵌 CPython：启动 + 跑一个内联蜘蛛的 home / category / detail / play
        let cases: [(String, String)] = [
            ("home", "{\"filter\":false}"),
            ("category", "{\"tid\":\"1\",\"pg\":1,\"filter\":false,\"extend\":{}}"),
            ("detail", "{\"ids\":[\"v1\"]}"),
            ("play", "{\"flag\":\"\",\"id\":\"http://example.com/a.m3u8\",\"vip_flags\":[]}"),
        ]
        var pythonOK = false
        for (action, params) in cases {
            do {
                let data = try await PyRuntime.shared.run(
                    key: "selftest",
                    api: "selftest.py",
                    source: tinySpider,
                    ext: "",
                    action: action,
                    params: params,
                    timeout: 40
                )
                if action == "home" { pythonOK = true }
                emit("SELFTEST python \(action) OK = \(encode(data).prefix(220))")
            } catch {
                emit("SELFTEST python \(action) FAILED = \(error.localizedDescription)")
            }
        }
        emit("SELFTEST python version = \(String(cString: tvbox_py_version()))")

        // 2) JS 引擎（不使用网络，只验证脚本打包与上下文执行）
        emit("SELFTEST pythonSummary = \(pythonOK ? "ok" : "failed")")
        emit("SELFTEST end")
    }
}
