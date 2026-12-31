import Foundation
import AVFoundation

/// 启动自检：只有带 `-tvbox-selftest` 启动参数时才运行（正常启动完全不受影响）。
/// - 跑一遍内嵌 Python 运行时（home / category / detail / play）
/// - 跑一遍纯逻辑断言（解析器、URL 工具、XBPQ DSL、LiveParser、解码器探测判定、日志脱敏等）
/// - `-tvbox-ui-probe=<page>` 时用假数据盖上对应页面，供 CI 截图检查 UI
enum SelfTest {
    static var isRequested: Bool {
        ProcessInfo.processInfo.arguments.contains("-tvbox-selftest")
    }

    /// `-tvbox-ui-probe=<page>`（home / detail / player / player-land / player-mpv / player-mpv-soft / settings / records / following / search / live / rotate）；旧参数 `-tvbox-ui-probe` 等价 detail。
    static var probePage: String? {
        let args = ProcessInfo.processInfo.arguments
        if let raw = args.first(where: { $0.hasPrefix("-tvbox-ui-probe=") }) {
            return String(raw.dropFirst("-tvbox-ui-probe=".count))
        }
        return args.contains("-tvbox-ui-probe") ? "detail" : nil
    }

    static var showUIProbe: Bool { probePage != nil }

    // MARK: - 预览/自检用假数据

    static let demoSite: Site? = Site(json: .object([
        "key": .string("demo-pan"),
        "name": .string("[网盘]多多免登录夸克"),
        "type": .number(3),
        "api": .string("xbpq://demo.json"),
    ]))

    static let demoDetail: VodDetail = {
        let vod = Vod(id: "demo", name: "家在澳门", pic: "", remarks: "4K", typeName: "剧集", year: "2025")
        var episodes: [Episode] = []
        let names = [
            "01 | 4K · 1.3G · MP4", "02~4K · 1.1G · MP4", "03~4K · 1.0G · MP4",
            "04~4K · 996M · MP4", "05~4K · 1.2G · MP4", "06~4K · 1.1G · MP4",
            "07~4K · 1.2G · MP4", "08~4K · 1.0G · MP4", "09~4K · 1.1G · MP4",
            "10~4K · 1.2G · MP4", "11~4K · 1.3G · MP4",
        ]
        for (index, name) in names.enumerated() {
            episodes.append(Episode(name: name, url: "http://example.com/demo/\(index + 1).mp4"))
        }
        return VodDetail(
            vod: vod,
            content: "故事围绕澳门一家百年茶楼展开，三代人在时代变迁中守护家业，也在亲情与理想之间做出选择。",
            actor: "陈展鹏、黄翠如、李司棋",
            director: "林志华",
            area: "中国澳门",
            year: "2025",
            score: "8.6",
            playFlags: ["[网盘]多多免登录夸克"],
            playGroups: [episodes]
        )
    }()

    /// 播放页自检用的请求：优先用 CI 放进 bundle 的 probe.mp4，没有则用一个必然失败的地址（展示错误浮层）。
    static var demoPlayRequest: PlayRequest {
        let url = Bundle.main.url(forResource: "probe", withExtension: "mp4")?.absoluteString
            ?? "http://127.0.0.1:9/probe.mp4"
        return PlayRequest(
            url: url,
            title: "家在澳门",
            episodeName: "第 1 集 · 4K",
            configID: UUID(),
            siteKey: "demo",
            siteName: "[网盘]多多免登录夸克",
            vodID: "demo",
            vodName: "家在澳门",
            pic: "",
            sourceIndex: 0,
            episodeIndex: 0,
            saveHistory: false
        )
    }

    // MARK: - 输出

    private static func emit(_ line: String) {
        print(line)
        fflush(stdout)
    }

    private static func encode(_ value: JSONValue) -> String {
        guard let data = try? JSONEncoder().encode(value) else { return "<encode failed>" }
        return String(data: data, encoding: .utf8) ?? "<not utf8>"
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

    // MARK: - 入口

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
        emit("SELFTEST pythonSummary = \(pythonOK ? "ok" : "failed")")

        // 2) 纯逻辑断言
        let logicFailed = runLogicChecks()
        emit("SELFTEST logicSummary = \(logicFailed == 0 ? "ok" : "failed(\(logicFailed))")")

        // 3) 诊断日志自检
        Diag.log("selftest: probe=\(probePage ?? "-") logicFailed=\(logicFailed) python=\(pythonOK)")
        emit("SELFTEST diag log bytes = \(Diag.totalBytes)")

        emit("SELFTEST end")
    }

    // MARK: - 逻辑断言

    private static func check(_ name: String, _ condition: Bool, _ detail: String = "") -> Bool {
        emit("CHECK \(condition ? "PASS" : "FAIL") \(name)\(detail.isEmpty ? "" : " :: \(detail)")")
        return condition
    }

    private static func runLogicChecks() -> Int {
        var failed = 0
        func verify(_ name: String, _ condition: Bool, _ detail: String = "") {
            if !check(name, condition, detail) { failed += 1 }
        }

        // 1. JSONSanitizer：注释 + 尾随逗号
        do {
            let raw = "{\n  // 注释\n  \"a\": 1,\n  \"b\": [1, 2,],\n  /* 块注释 */ \"c\": \"x // not comment\",\n}"
            let cleaned = JSONSanitizer.clean(raw)
            if let data = cleaned.data(using: .utf8), let value = try? JSONDecoder().decode(JSONValue.self, from: data) {
                verify("sanitizer.comment+trailing-comma", value["a"]?.intValue == 1 && value["b"]?.arrayValue?.count == 2 && value["c"]?.stringValue == "x // not comment", String(cleaned.prefix(80)))
            } else {
                verify("sanitizer.comment+trailing-comma", false, "cleaned=\(cleaned.prefix(120))")
            }
        }

        // 2. JSONValue 访问器
        do {
            let json = "{\"s\":\"12\",\"n\":3.5,\"b\":true,\"arr\":[1,\"x\"],\"o\":{\"k\":null}}"
            if let data = json.data(using: .utf8), let value = try? JSONDecoder().decode(JSONValue.self, from: data) {
                verify("JSONValue.stringValue", value["s"]?.stringValue == "12")
                verify("JSONValue.intValue", value["s"]?.intValue == 12 && value["n"]?.intValue == 3)
                verify("JSONValue.boolValue", value["b"]?.boolValue == true && value["o"]?.boolValue == nil)
                verify("JSONValue.arrayValue", value["arr"]?.arrayValue?.count == 2)
                verify("JSONValue.objectValue", value["o"]?.objectValue?["k"]?.isNull == true)
                verify("JSONValue.missing-key", value["nonexistent"] == nil)
                if let encoded = try? JSONEncoder().encode(value),
                   let decoded = try? JSONDecoder().decode(JSONValue.self, from: encoded) {
                    verify("JSONValue.encode-roundtrip", decoded["s"]?.stringValue == "12" && decoded["arr"]?.arrayValue?.count == 2)
                } else {
                    verify("JSONValue.encode-roundtrip", false, "encode/decode failed")
                }
            } else {
                verify("JSONValue.accessors", false, "decode failed")
            }
        }

        // 3. 播放列表解析
        do {
            let parsed = PlayListParser.parsePlayURLs(
                flags: "线路A$$$线路B",
                urls: "第1集$http://a/1.m3u8#第2集$http://a/2.m3u8$$$http://b/only.mp4"
            )
            verify("PlayListParser.flag-count", parsed.flags.count == 2 && parsed.groups.count == 2)
            verify("PlayListParser.flag-names", parsed.flags.first == "线路A" && parsed.flags.last == "线路B")
            verify("PlayListParser.episode-count", parsed.groups.first?.count == 2 && parsed.groups.last?.count == 1)
            verify("PlayListParser.episode-url", parsed.groups.first?.first?.url == "http://a/1.m3u8" && parsed.groups.first?.first?.name == "第1集")
            verify("PlayListParser.no-dollar-naming", parsed.groups.last?.first?.name == "第1集")
            let empty = PlayListParser.parsePlayURLs(flags: nil, urls: nil)
            verify("PlayListParser.empty", empty.flags.isEmpty && empty.groups.isEmpty)
            let fallback = PlayListParser.parsePlayURLs(flags: "", urls: "http://c/1.mp4")
            verify("PlayListParser.default-flag", fallback.flags.first == "线路1")
            let suffixedPlay = PlayListParser.parsePlayURLs(flags: "线路1", urls: "正片$http://a/video.m3u8$LR•IPV4『线路1』")
            verify("PlayListParser.episode-line-suffix", suffixedPlay.groups.first?.first?.url == "http://a/video.m3u8", suffixedPlay.groups.first?.first?.url ?? "nil")
        }

        // 4. 直链判定
        verify("PlayURL.m3u8", PlayURL.isDirect("https://a.com/x/index.m3u8"))
        verify("PlayURL.mp4-with-query", PlayURL.isDirect("https://a.com/x.mp4?token=abc"))
        verify("PlayURL.page-not-direct", !PlayURL.isDirect("https://a.com/play?id=1"))
        verify("PlayURL.ftp-not-direct", !PlayURL.isDirect("ftp://a.com/x.mp4"))
        verify("PlayURL.m3u8-in-query", PlayURL.isDirect("https://a.com/play?url=https://b/x.m3u8"))

        // 4.1 TVBox 线路标注 `url$线路名` 剥离
        let suffix = PlayURL.splitLineSuffix("https://bp-resource-dfl.bestv.cn/148/3/video.m3u8$LR•IPV4•2『线路1』")
        verify("PlayURL.line-suffix.url", suffix.url == "https://bp-resource-dfl.bestv.cn/148/3/video.m3u8", suffix.url)
        verify("PlayURL.line-suffix.line", suffix.line == "LR•IPV4•2『线路1』", suffix.line ?? "nil")
        let querySuffix = PlayURL.splitLineSuffix("http://101.66.198.154:9901/tsfile/live/0001_1.m3u8?key=txiptv&playlive=0&authid=0$LR•IPV4•7『线路1』")
        verify("PlayURL.line-suffix.query", querySuffix.url == "http://101.66.198.154:9901/tsfile/live/0001_1.m3u8?key=txiptv&playlive=0&authid=0", querySuffix.url)
        let dollarQuery = PlayURL.splitLineSuffix("https://a.com/live.m3u8?token=a$b")
        verify("PlayURL.line-suffix.keep-query-dollar", dollarQuery.url == "https://a.com/live.m3u8?token=a$b" && dollarQuery.line == nil, dollarQuery.url)
        verify("PlayURL.line-suffix.direct", PlayURL.isDirect("https://a.com/x.m3u8$LR•IPV4"))
        // 本机回环代理流（夸克等网盘蜘蛛的 127.0.0.1 本地代理）：按可直接播放处理，不走解析 / 网页嗅探
        verify("PlayURL.loopback", PlayURL.isLoopbackProxy("http://127.0.0.1:53211/s/9e3779b1") && PlayURL.isLoopbackProxy("http://localhost:8080/x") && !PlayURL.isLoopbackProxy("http://example.com/s/1"))
        verify("PlayURL.loopback-direct", PlayURL.isNativePlayable("http://127.0.0.1:53211/s/9e3779b1") && !PlayURL.requiresParse("http://127.0.0.1:53211/s/9e3779b1", reportedParse: false))
        verify("PlayURL.parse-respected", PlayURL.requiresParse("http://127.0.0.1:1/x", reportedParse: true) && PlayURL.requiresParse("https://a.com/play?id=1", reportedParse: false))
        verify("PlayURL.non-http-not-native", !PlayURL.isNativePlayable("magnet:?xt=urn:btih:abc"))

        // 5. 相对地址补全
        let base = URL(string: "https://example.com/cfg/tv.json")!
        verify("resolve.relative-dot", resolveURLString("./js/a.js", base: base) == "https://example.com/cfg/js/a.js", resolveURLString("./js/a.js", base: base))
        verify("resolve.protocol-relative", resolveURLString("//cdn.example.com/a.js", base: base) == "https://cdn.example.com/a.js")
        verify("resolve.absolute-unchanged", resolveURLString("https://other.com/a.js", base: base) == "https://other.com/a.js")
        verify("normalizeExt.inline-json-kept", normalizeExtString("{\"a\":1}", base: base) == "{\"a\":1}")
        verify("normalizeExt.relative", normalizeExtString("./py/x.py", base: base) == "https://example.com/cfg/py/x.py")
        verify("normalizeExt.nil", normalizeExtString(nil, base: base) == nil && normalizeExtString("  ", base: base) == nil)

        // 6. HTML 文本清理
        verify("HTMLUtils.strip", HTMLUtils.strip("<p>Hello&nbsp;<b>World</b> &amp; more</p>") == "Hello World & more", HTMLUtils.strip("<p>Hello&nbsp;<b>World</b> &amp; more</p>"))

        // 7. 通用小工具
        verify("playerTimeText.0", playerTimeText(0) == "0:00")
        verify("playerTimeText.65", playerTimeText(65) == "1:05")
        verify("playerTimeText.3725", playerTimeText(3725) == "1:02:05")
        verify("playerTimeText.nan", playerTimeText(.nan) == "0:00")
        verify("progressPercent.50", progressPercent(position: 50, duration: 100) == 50)
        verify("progressPercent.zero-duration", progressPercent(position: 50, duration: 0) == 0)
        verify("ratingOf.score", ratingOf("8.6") == "8.6" && ratingOf("9") == "9")
        verify("ratingOf.non-score", ratingOf("HD中字") == nil && ratingOf("更新至3集") == nil)

        // 8. 直播源解析
        do {
            let m3u = "#EXTM3U\n#EXTINF:-1 tvg-logo=\"http://l/1.png\" group-title=\"央视\",CCTV-1\nhttp://tv/1.m3u8\n#EXTINF:-1 group-title=\"卫视\",浙江卫视\nhttp://tv/2.m3u8\n"
            let channels = LiveParser.parse(m3u)
            verify("LiveParser.m3u-count", channels.count == 2, "\(channels.count)")
            verify("LiveParser.m3u-fields", channels.first?.name == "CCTV-1" && channels.first?.group == "央视" && channels.first?.logo == "http://l/1.png" && channels.last?.group == "卫视")
            let txt = "央视,#genre#\nCCTV-1,http://tv/1.m3u8\nCCTV-2,http://tv/2.m3u8\n"
            let txtChannels = LiveParser.parse(txt)
            verify("LiveParser.txt", txtChannels.count == 2 && txtChannels.first?.group == "央视" && txtChannels.first?.name == "CCTV-1")
            // 直播源里的 `$线路名` 后缀不能带进播放地址（实测会导致 404 / CoreMedia 'fmt?' 错误）
            let suffixM3U = "#EXTM3U\n#EXTINF:-1 group-title=\"4K\",东方卫视4K\nhttps://bp-resource-dfl.bestv.cn/148/3/video.m3u8$LR•IPV4•2『线路1』\n"
            let suffixChannels = LiveParser.parse(suffixM3U)
            verify("LiveParser.line-suffix.url", suffixChannels.first?.url == "https://bp-resource-dfl.bestv.cn/148/3/video.m3u8", suffixChannels.first?.url ?? "nil")
            verify("LiveParser.line-suffix.line", suffixChannels.first?.line == "LR•IPV4•2『线路1』", suffixChannels.first?.line ?? "nil")
            let suffixTXT = "央视,#genre#\nCCTV-8K,http://192.151.150.154/live/cctv8k.m3u8$LR•IPV4•2『线路1』\n"
            let suffixTXTChannels = LiveParser.parse(suffixTXT)
            verify("LiveParser.txt-line-suffix", suffixTXTChannels.first?.url == "http://192.151.150.154/live/cctv8k.m3u8" && suffixTXTChannels.first?.line == "LR•IPV4•2『线路1』", suffixTXTChannels.first?.url ?? "nil")
        }

        // 9. 站点类型分类 + 配置解析
        do {
            let json = """
            {"sites":[
              {"key":"c1","name":"采集站","type":1,"api":"http://example.com/api.php/provide/vod/"},
              {"key":"j1","name":"JS站","type":3,"api":"./js/x.js"},
              {"key":"p1","name":"Py站","type":3,"api":"./py/x.py"},
              {"key":"x1","name":"XBPQ站","type":3,"api":"csp_XBPQ","ext":"./rule.json"},
              {"key":"b1","name":"Java站","type":3,"api":"csp_Bili"},
              {"key":"g1","name":"分组"}
            ],"lives":[{"name":"央视","url":"http://example.com/tv.m3u8"}],"parses":[{"name":"解析A","type":1,"url":"https://p.example.com/?url="}],"flags":["youku","qq"]}
            """
            if let config = TVBoxConfig(raw: json, sourceURL: base) {
                let stats = config.stats
                verify("config.stats", stats.total == 6 && stats.cms == 1 && stats.js == 1 && stats.py == 1 && stats.xbpq == 1 && stats.unsupported == 2 && stats.playable == 4, "total=\(stats.total) playable=\(stats.playable) unsupported=\(stats.unsupported)")
                verify("config.kinds", config.sites.first { $0.key == "c1" }?.kind == .cms && config.sites.first { $0.key == "j1" }?.kind == .js && config.sites.first { $0.key == "p1" }?.kind == .py && config.sites.first { $0.key == "x1" }?.kind == .xbpq)
                verify("config.unsupported-reason", config.sites.first { $0.key == "b1" }?.unsupportedReason?.contains("csp_Bili") == true)
                verify("config.lives+parses+flags", config.lives.count == 1 && config.parses.count == 1 && config.parses.first?.type == 1 && config.flags == ["youku", "qq"])
                if let jsSite = config.sites.first(where: { $0.key == "j1" }) {
                    let ctx = EngineContext(site: jsSite, config: config, configURL: base)
                    verify("EngineContext.resolvedAPI", ctx.resolvedAPI == "https://example.com/cfg/js/x.js", ctx.resolvedAPI)
                }
                if let xbpqSite = config.sites.first(where: { $0.key == "x1" }) {
                    let ctx = EngineContext(site: xbpqSite, config: config, configURL: base)
                    verify("EngineContext.resolvedExt", ctx.resolvedExt == "https://example.com/cfg/rule.json", ctx.resolvedExt ?? "nil")
                }
            } else {
                verify("config.parse", false, "TVBoxConfig(raw:) returned nil")
            }
            verify("config.invalid", TVBoxConfig(raw: "not json", sourceURL: base) == nil)
            // 多仓配置（urls / repos 数组）
            let multiRaw = """
            {"urls":[{"name":"仓库A","url":"http://example.com/a.json"},{"url":"https://b.example.com/b.json"},"https://c.example.com/c.json"]}
            """
            if let multi = TVBoxConfig(raw: multiRaw, sourceURL: base) {
                verify("config.multi-repo", multi.repos.count == 3 && multi.isMultiRepo && multi.repos.first?.name == "仓库A" && multi.repos.first?.url == "http://example.com/a.json" && multi.repos.last?.name == "c.example.com", "\(multi.repos.count)")
            } else {
                verify("config.multi-repo", false, "multi repo parse nil")
            }
            let reposRaw = "{\"repos\":[{\"name\":\"仓B\",\"url\":\"https://d.example.com/d.json\"}]}"
            let reposConfig = TVBoxConfig(raw: reposRaw, sourceURL: base)
            verify("config.repos-key", reposConfig?.repos.count == 1 && reposConfig?.isMultiRepo == true && reposConfig?.repos.first?.name == "仓B")
            verify("config.not-multi-repo", TVBoxConfig(raw: "{\"sites\":[{\"key\":\"s1\",\"name\":\"站\",\"type\":1,\"api\":\"http://e.com/api\"}]}", sourceURL: base)?.isMultiRepo == false)
        }

        // 10. XBPQ DSL
        do {
            let title = XBPDsl.evalField("title=\"&&\"", content: "<a title=\"家在澳门\" href=\"/v/1\">", page: nil)
            verify("XBPDsl.evalField-attr", title == "家在澳门", title)
            let text = XBPDsl.evalField(">&&<", content: "<span>第1集</span>", page: nil)
            verify("XBPDsl.evalField-text", text == "第1集", text)
            verify("XBPDsl.md5Hex", XBPDsl.md5Hex("abc") == "900150983cd24fb0d6963f7d28e17f72", XBPDsl.md5Hex("abc"))
            verify("XBPDsl.base64Decode", XBPDsl.base64Decode("aGVsbG8=") == "hello", XBPDsl.base64Decode("aGVsbG8="))
            verify("XBPDsl.splitTop", XBPDsl.splitTop("a+b+c", separators: ["+"]) == ["a", "b", "c"])
            let items = XBPDsl.subExtractAll("<li><a href=\"/1\">A</a></li><li><a href=\"/2\">B</a></li>", rule: "<li&&</li>")
            verify("XBPDsl.subExtractAll", items.count == 2, "count=\(items.count)")
        }

        // 11. 解码器探测判定
        verify("MediaInspector.fourCC", MediaInspector.fourCC(0x68766331) == "hvc1" && MediaInspector.fourCC(0x61763031) == "av01")
        // hev1 不再直接拦截：播放链路会把采样描述改写成 hvc1 后再交给 AVPlayer
        verify("MediaProbe.evaluate.hev1-patchable", MediaInspector.evaluate(MediaProbe(videoCodec: "hev1", width: 3840, height: 2160, bitDepth: 10)) == nil)
        verify("MediaProbe.evaluate.av01", MediaInspector.evaluate(MediaProbe(videoCodec: "av01", width: 1920, height: 1080)) != nil)
        verify("MediaProbe.evaluate.h264", MediaInspector.evaluate(MediaProbe(videoCodec: "avc1", width: 1920, height: 1080, bitDepth: 8)) == nil)
        verify("MediaProbe.evaluate.hvc1-sdr", MediaInspector.evaluate(MediaProbe(videoCodec: "hvc1", width: 3840, height: 2160, bitDepth: 10)) == nil)
        verify("MediaInspector.isHLS", MediaInspector.isHLS(URL(string: "https://a.com/x/index.m3u8?t=1")!) && !MediaInspector.isHLS(URL(string: "https://a.com/x.mp4")!))
        verify("MediaProbe.evaluate.dolby", MediaInspector.evaluate(MediaProbe(videoCodec: "dvh1", width: 3840, height: 2160, bitDepth: 10)) != nil)
        verify("MediaProbe.evaluate.vvc", MediaInspector.evaluate(MediaProbe(videoCodec: "vvc1", width: 3840, height: 2160)) != nil)
        let hlsMaster = """
        #EXTM3U
        #EXT-X-STREAM-INF:BANDWIDTH=800000,RESOLUTION=1280x720,CODECS="avc1.640028,mp4a.40.2"
        720.m3u8
        #EXT-X-STREAM-INF:BANDWIDTH=18000000,RESOLUTION=3840x2160,FRAME-RATE=25.000,CODECS="hvc1.2.4.L153.B0,ec-3",VIDEO-RANGE=PQ
        4k.m3u8
        """
        let variants = MediaInspector.parseHLSMaster(hlsMaster)
        verify("HLS.variants", variants.count == 2 && variants.first?.width == 1280, "\(variants.count)")
        verify("HLS.attributes", variants.last?.codecs.count == 2 && variants.last?.height == 2160 && variants.last?.videoRange == "PQ" && variants.last?.frameRate == 25, variants.last?.codecs.joined(separator: "+") ?? "nil")
        let hlsProbe = MediaInspector.probeFromHLSVariants(variants)
        verify("HLS.probe.top4k-hdr", hlsProbe.videoCodec == "hvc1" && hlsProbe.is4K && hlsProbe.transfer == "PQ", hlsProbe.summary)
        let sdrMaster = "#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=12000000,RESOLUTION=3840x2160,CODECS=\"hvc1.2.4.L153.B0,ec-3\"\n4k.m3u8\n"
        let sdrProbe = MediaInspector.probeFromHLSVariants(MediaInspector.parseHLSMaster(sdrMaster))
        verify("HLS.probe.4k-sdr-ok", sdrProbe.videoCodec == "hvc1" && sdrProbe.is4K && sdrProbe.transfer.isEmpty && sdrProbe.problem == nil, sdrProbe.summary)
        let dvMaster = "#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=20000000,RESOLUTION=3840x2160,CODECS=\"dvh1.05.06,ec-3\",VIDEO-RANGE=PQ\n4k.m3u8\n"
        let dvProbe = MediaInspector.probeFromHLSVariants(MediaInspector.parseHLSMaster(dvMaster))
        verify("HLS.probe.dolby-blocked", dvProbe.problem != nil, dvProbe.problem ?? "nil")
        verify("HLS.media-playlist-empty", MediaInspector.parseHLSMaster("#EXTM3U\n#EXTINF:6,\nseg1.ts\n#EXT-X-ENDLIST\n").isEmpty)

        // 11.1 MP4 box 原始解析（hev1 -> hvc1 改写、HDR、moov 在文件尾）
        do {
            func box(_ type: String, _ payload: Data) -> Data {
                var out = Data()
                var size = UInt32(8 + payload.count).bigEndian
                withUnsafeBytes(of: &size) { out.append(contentsOf: $0) }
                out.append(Data(type.utf8))
                out.append(payload)
                return out
            }
            func makeMoov(codec: String, transfer: UInt16, arrays: UInt8) -> Data {
                var hvcc = Data(count: 23)
                hvcc[0] = 1
                hvcc[1] = 0x02          // Main10
                hvcc[12] = 153          // level 5.1
                hvcc[16] = 1            // 4:2:0
                hvcc[17] = 2            // 10bit
                hvcc[22] = arrays
                var colr = Data("nclx".utf8)
                colr.append(contentsOf: [0, 9])            // primaries BT.2020
                colr.append(contentsOf: [UInt8(transfer >> 8), UInt8(transfer & 0xFF)])
                colr.append(contentsOf: [0, 9, 0])
                var entry = Data()
                entry.append(contentsOf: [0, 0, 0, 0])
                entry.append(Data(codec.utf8))
                var body = Data(count: 78)
                body[24] = 0x0F; body[25] = 0x00          // 3840
                body[26] = 0x08; body[27] = 0x70          // 2160
                entry.append(body)
                entry.append(box("hvcC", hvcc))
                entry.append(box("colr", colr))
                let entrySize = UInt32(entry.count).bigEndian
                var sized = Data()
                withUnsafeBytes(of: entrySize) { sized.append(contentsOf: $0) }
                sized.append(entry.dropFirst(4))
                var stsdPayload = Data(count: 4)
                stsdPayload.append(contentsOf: [0, 0, 0, 1])
                stsdPayload.append(sized)
                let stsd = box("stsd", stsdPayload)
                let stbl = box("stbl", stsd)
                let minf = box("minf", stbl)
                var hdlrPayload = Data(count: 8)
                hdlrPayload.append(Data("vide".utf8))
                hdlrPayload.append(Data(count: 12))
                let hdlr = box("hdlr", hdlrPayload)
                let mdia = box("mdia", hdlr + minf)
                let trak = box("trak", mdia)
                return box("moov", trak)
            }
            let hev1Moov = makeMoov(codec: "hev1", transfer: 16, arrays: 1)
            let parsed = MP4BoxParser.parseMoov(hev1Moov)
            verify("MP4Box.parse-codec", parsed.videoCodec == "hev1" && parsed.width == 3840 && parsed.height == 2160, "\(parsed.videoCodec) \(parsed.width)x\(parsed.height)")
            verify("MP4Box.parse-hvcc", parsed.bitDepth == 10 && parsed.hevcArrays == 1 && parsed.profile.contains("Main10") && parsed.profile.contains("4:2:0"), parsed.profile)
            verify("MP4Box.parse-colr", parsed.transfer == "PQ", parsed.transfer)
            if let entryOffset = parsed.videoEntryOffset {
                verify("MP4Box.entry-offset", MP4BoxParser.fourCC(hev1Moov, entryOffset) == "hev1")
            } else {
                verify("MP4Box.entry-offset", false, "nil offset")
            }
            var raw = RawStreamProbe()
            raw.container = "mp4"
            raw.totalSize = Int64(hev1Moov.count + 1000)
            MP4RawInspector.finalize(&raw, moov: hev1Moov, moovOffset: 1000)
            raw.problem = MP4RawInspector.evaluateRaw(raw, hdrEligible: true, av1Supported: false)
            verify("RawProbe.hev1-patch", raw.needsHEVCPatch && raw.patches.count == 1 && raw.patches.first?.to == "hvc1" && raw.patches.first?.offset == 1000 + Int64(parsed.videoEntryOffset ?? -1), "\(raw.patches)")
            verify("RawProbe.hev1-allowed", raw.problem == nil, raw.problem ?? "nil")
            if let patch = raw.patches.first {
                let head = Data(count: 512)
                let patched = StreamRelay.applyPatches(head, chunkStart: patch.offset - 2, patches: [patch])
                let at = Data(patched[patched.startIndex + 2..<patched.startIndex + 6])
                verify("StreamRelay.applyPatches", String(data: at, encoding: .ascii) == "hvc1", String(data: at, encoding: .ascii) ?? "?")
                let outside = StreamRelay.applyPatches(Data(count: 16), chunkStart: patch.offset + 100, patches: [patch])
                verify("StreamRelay.applyPatches-outside", outside == Data(count: 16))
            }
            let hvc1Moov = makeMoov(codec: "hvc1", transfer: 16, arrays: 1)
            var hvc1Raw = RawStreamProbe()
            hvc1Raw.container = "mp4"
            MP4RawInspector.finalize(&hvc1Raw, moov: hvc1Moov, moovOffset: 0)
            verify("RawProbe.hvc1-no-patch", hvc1Raw.videoCodec == "hvc1" && !hvc1Raw.needsHEVCPatch && hvc1Raw.patches.isEmpty && hvc1Raw.is4K)

            // moov 在文件尾（非 faststart）
            var file = Data()
            file.append(box("ftyp", Data("isom".utf8) + Data(count: 4) + Data("isomhvc1".utf8)))
            file.append(box("mdat", Data(count: 4096)))
            let tailMoov = makeMoov(codec: "hev1", transfer: 16, arrays: 1)
            let moovStart = Int64(file.count)
            file.append(tailMoov)
            if let found = MP4BoxParser.findMoovInTail(file, baseOffset: 0, total: Int64(file.count)) {
                verify("MP4Box.moov-in-tail", found.offset == moovStart && found.size == Int64(tailMoov.count), "\(found.offset)/\(found.size)")
            } else {
                verify("MP4Box.moov-in-tail", false, "not found")
            }

            // 容器 / 编码拦截判定
            var mkv = RawStreamProbe()
            mkv.container = "mkv"
            verify("RawProbe.mkv-blocked", MP4RawInspector.evaluateRaw(mkv, hdrEligible: true, av1Supported: true) != nil)
            var noArrays = RawStreamProbe()
            noArrays.container = "mp4"
            noArrays.videoCodec = "hev1"
            noArrays.hevcArrays = 0
            verify("RawProbe.hev1-no-arrays-blocked", MP4RawInspector.evaluateRaw(noArrays, hdrEligible: true, av1Supported: true) != nil)
            verify("RawProbe.hdr-needs-device", MP4RawInspector.evaluateRaw(hvc1Raw, hdrEligible: false, av1Supported: true) != nil && MP4RawInspector.evaluateRaw(hvc1Raw, hdrEligible: true, av1Supported: true) == nil)
            var av1 = RawStreamProbe()
            av1.container = "mp4"
            av1.videoCodec = "av01"
            verify("RawProbe.av1-device-dependent", MP4RawInspector.evaluateRaw(av1, hdrEligible: true, av1Supported: false) != nil && MP4RawInspector.evaluateRaw(av1, hdrEligible: true, av1Supported: true) == nil)

            var mkvMagic = RawStreamProbe()
            let isMKV = MP4RawInspector.identifyContainer(&mkvMagic, head: Data([0x1A, 0x45, 0xDF, 0xA3, 0x01, 0x02, 0x03, 0x04]))
            verify("RawProbe.detect-mkv", isMKV && mkvMagic.container == "mkv")
            var mp4Magic = RawStreamProbe()
            let isMP4 = MP4RawInspector.identifyContainer(&mp4Magic, head: file.prefix(64))
            verify("RawProbe.detect-mp4", isMP4 && mp4Magic.container == "mp4" && mp4Magic.brand == "isom", mp4Magic.brand)
        }

        // 12. 诊断日志脱敏
        do {
            let short = Diag.shortURL("https://a.com/x/y.mp4?token=secret123&sig=abc")
            verify("Diag.shortURL.redact", short.contains("https://a.com/x/y.mp4") && short.contains("?<") && !short.contains("secret123"), short)
        }

        // 13. 播放页手势计算
        verify("PlayerGestureMath.clamp", PlayerGestureMath.clamp(1.5, 0, 1) == 1 && PlayerGestureMath.clamp(-0.2, 0, 1) == 0)
        verify("PlayerGestureMath.seekSpan", PlayerGestureMath.seekSpan(duration: 40) == 30 && PlayerGestureMath.seekSpan(duration: 400) == 100 && PlayerGestureMath.seekSpan(duration: 4000) == 180 && PlayerGestureMath.seekSpan(duration: 0) == 30)
        verify("PlayerGestureMath.seekTarget", abs(PlayerGestureMath.seekTarget(start: 50, translationX: 100, width: 400, duration: 600, span: 60) - 65) < 0.001)
        verify("PlayerGestureMath.seekTarget.clamp", PlayerGestureMath.seekTarget(start: 5, translationX: -100, width: 400, duration: 600, span: 60) == 0 && PlayerGestureMath.seekTarget(start: 590, translationX: 200, width: 400, duration: 600, span: 60) == 600)
        verify("PlayerGestureMath.vertical", abs(PlayerGestureMath.verticalValue(start: 0.5, translationY: -100, height: 400) - 0.8) < 0.001 && PlayerGestureMath.verticalValue(start: 0.5, translationY: 1000, height: 400) == 0)

        // 14. 搜索工具（历史 / 去重 / 关键词清洗）
        verify("SearchKit.normalize", SearchKit.normalizeKeyword("  庆余年 \n") == "庆余年" && SearchKit.normalizeKeyword("   ") == "")
        let deduped = SearchKit.dedupe([
            Vod(id: "1", name: "A", pic: "", remarks: "", typeName: "", year: ""),
            Vod(id: "2", name: "B", pic: "", remarks: "", typeName: "", year: ""),
            Vod(id: "1", name: "A", pic: "", remarks: "", typeName: "", year: "")
        ])
        verify("SearchKit.dedupe", deduped.count == 2 && deduped.map(\.id) == ["1", "2"])
        var searchHistory = SearchKit.historyAfterAppending("庆余年", to: [])
        searchHistory = SearchKit.historyAfterAppending("狂飙", to: searchHistory)
        searchHistory = SearchKit.historyAfterAppending(" 庆余年 ", to: searchHistory)
        verify("SearchKit.history", searchHistory == ["庆余年", "狂飙"] && SearchKit.historyAfterAppending("  ", to: searchHistory) == searchHistory)
        let manyHistory = (1...20).reduce([String]()) { SearchKit.historyAfterAppending("词\($1)", to: $0) }
        verify("SearchKit.history-limit", manyHistory.count == SearchKit.historyLimit && manyHistory.first == "词20")

        // 15. 源检查汇总
        let sampleResults: [SourceCheckResult] = [
            SourceCheckResult(id: "a", name: "源A", url: "http://a", status: .ok, latencyMs: 120, message: "站点 10（可用 8）", isChild: false),
            SourceCheckResult(id: "b", name: "子仓", url: "http://b", status: .warn, latencyMs: 300, message: "无点播站点", isChild: true),
            SourceCheckResult(id: "c", name: "源C", url: "http://c", status: .fail, latencyMs: 12000, message: "请求超时", isChild: false)
        ]
        let summary = SourceChecker.summaryText(results: sampleResults)
        verify("SourceChecker.summary", summary.contains("正常 1") && summary.contains("异常 1") && summary.contains("失败 1") && summary.contains("└ 子仓") && summary.contains("120ms"), summary)
        verify("SourceChecker.empty-summary", SourceChecker.summaryText(results: []).contains("尚未检查"))

        // 16. 双内核决策（AVPlayer 主引擎 + libmpv 自动回退）与 libmpv 自检
        do {
            let cleanRaw = RawStreamProbe(container: "mp4", videoCodec: "hvc1")
            let cleanProbe = MediaProbe(videoCodec: "hvc1", width: 3840, height: 2160, bitDepth: 10)
            let autoAV = EnginePlanner.decide(raw: cleanRaw, probe: cleanProbe, forced: nil, autoFallback: true, mpvAvailable: true)
            verify("EnginePlanner.avplayer-first", autoAV.engine == .avplayer && autoAV.blockedMessage == nil && autoAV.reason == "avplayer", autoAV.reason)
            var mkv = RawStreamProbe()
            mkv.container = "mkv"
            let autoMPV = EnginePlanner.decide(raw: mkv, probe: MediaProbe(), forced: nil, autoFallback: true, mpvAvailable: true)
            verify("EnginePlanner.mkv-fallback", autoMPV.engine == .mpv && autoMPV.blockedMessage == nil && autoMPV.reason == "mkv", autoMPV.reason)
            let noFallback = EnginePlanner.decide(raw: mkv, probe: MediaProbe(), forced: nil, autoFallback: false, mpvAvailable: true)
            verify("EnginePlanner.no-fallback-blocked", noFallback.blockedMessage != nil && noFallback.engine == .avplayer)
            let noMPV = EnginePlanner.decide(raw: mkv, probe: MediaProbe(), forced: nil, autoFallback: true, mpvAvailable: false)
            verify("EnginePlanner.no-mpv-blocked", noMPV.blockedMessage != nil && noMPV.engine == .avplayer)
            let forcedAV = EnginePlanner.decide(raw: mkv, probe: MediaProbe(), forced: .avplayer, autoFallback: true, mpvAvailable: true)
            verify("EnginePlanner.forced-avplayer-blocked", forcedAV.blockedMessage != nil)
            let forcedMPV = EnginePlanner.decide(raw: cleanRaw, probe: cleanProbe, forced: .mpv, autoFallback: false, mpvAvailable: true)
            verify("EnginePlanner.forced-mpv", forcedMPV.engine == .mpv && forcedMPV.blockedMessage == nil)
            var noArrays = RawStreamProbe()
            noArrays.container = "mp4"
            noArrays.videoCodec = "hev1"
            noArrays.hevcArrays = 0
            let hev1MPV = EnginePlanner.decide(raw: noArrays, probe: MediaProbe(), forced: nil, autoFallback: true, mpvAvailable: true)
            verify("EnginePlanner.hev1-no-arrays-mpv", hev1MPV.engine == .mpv && hev1MPV.reason == "hev1-no-arrays", hev1MPV.reason)
            var dolbyRaw = RawStreamProbe()
            dolbyRaw.container = "mp4"
            dolbyRaw.videoCodec = "hvc1"
            dolbyRaw.dolbyVision = true
            dolbyRaw.problem = "dolby"
            let dvMPV = EnginePlanner.decide(raw: dolbyRaw, probe: MediaProbe(), forced: nil, autoFallback: true, mpvAvailable: true)
            verify("EnginePlanner.dolby-mpv", dvMPV.engine == .mpv && dvMPV.reason == "dolby-vision", dvMPV.reason)
            let hlsProbe = MediaProbe(videoCodec: "dvh1", width: 3840, height: 2160, transfer: "PQ", problem: "dolby")
            let hlsMPV = EnginePlanner.decide(raw: RawStreamProbe(), probe: hlsProbe, forced: nil, autoFallback: true, mpvAvailable: true)
            verify("EnginePlanner.hls-probe-mpv", hlsMPV.engine == .mpv && hlsMPV.reason == "dolby-vision", hlsMPV.reason)

            // 16.1 多内核自动选择：AVPlayer -> libmpv 硬解 -> libmpv 软解 候选链
            let chainAV = EnginePlanner.candidates(raw: cleanRaw, probe: cleanProbe, forced: nil, autoFallback: true, mpvAvailable: true)
            verify("EnginePlanner.chain-avplayer", chainAV == [.avplayer, .mpv, .mpvSoft], chainAV.map(\.rawValue).joined(separator: ","))
            let chainMKV = EnginePlanner.candidates(raw: mkv, probe: MediaProbe(), forced: nil, autoFallback: true, mpvAvailable: true)
            verify("EnginePlanner.chain-mkv", chainMKV == [.mpv, .mpvSoft], chainMKV.map(\.rawValue).joined(separator: ","))
            let chainNoMPV = EnginePlanner.candidates(raw: mkv, probe: MediaProbe(), forced: nil, autoFallback: true, mpvAvailable: false)
            verify("EnginePlanner.chain-no-mpv", chainNoMPV.isEmpty, chainNoMPV.map(\.rawValue).joined(separator: ","))
            let chainNoFallback = EnginePlanner.candidates(raw: mkv, probe: MediaProbe(), forced: nil, autoFallback: false, mpvAvailable: true)
            verify("EnginePlanner.chain-no-fallback", chainNoFallback.isEmpty)
            let chainForcedAV = EnginePlanner.candidates(raw: mkv, probe: MediaProbe(), forced: .avplayer, autoFallback: true, mpvAvailable: true)
            verify("EnginePlanner.chain-forced-avplayer", chainForcedAV == [.avplayer], chainForcedAV.map(\.rawValue).joined(separator: ","))
            let chainForcedMPV = EnginePlanner.candidates(raw: cleanRaw, probe: cleanProbe, forced: .mpv, autoFallback: true, mpvAvailable: true)
            verify("EnginePlanner.chain-forced-mpv", chainForcedMPV == [.mpv, .mpvSoft], chainForcedMPV.map(\.rawValue).joined(separator: ","))
            let chainForcedSoft = EnginePlanner.candidates(raw: cleanRaw, probe: cleanProbe, forced: .mpvSoft, autoFallback: true, mpvAvailable: true)
            verify("EnginePlanner.chain-forced-soft", chainForcedSoft == [.mpvSoft], chainForcedSoft.map(\.rawValue).joined(separator: ","))
            let softDecision = EnginePlanner.decide(raw: cleanRaw, probe: cleanProbe, forced: .mpvSoft, autoFallback: false, mpvAvailable: true)
            verify("EnginePlanner.forced-mpv-soft", softDecision.engine == .mpvSoft && softDecision.blockedMessage == nil, softDecision.reason)
            let noMPVSoft = EnginePlanner.candidates(raw: cleanRaw, probe: cleanProbe, forced: .mpvSoft, autoFallback: true, mpvAvailable: false)
            verify("EnginePlanner.chain-forced-soft-unavailable", noMPVSoft.isEmpty)
            verify("EnginePreference.map", EnginePreference.auto.engine == nil && EnginePreference.avplayer.engine == .avplayer && EnginePreference.mpv.engine == .mpv && EnginePreference.mpvSoft.engine == .mpvSoft && EnginePreference(engine: nil) == .auto && EnginePreference(engine: .mpvSoft) == .mpvSoft)
            verify("MPVDecodeConfig.hwdec", MPVDecodeConfig.hwdecValue(hardware: true, simulator: false) == "videotoolbox-copy" && MPVDecodeConfig.hwdecValue(hardware: false, simulator: false) == "no" && MPVDecodeConfig.hwdecValue(hardware: true, simulator: true) == "no" && MPVDecodeConfig.hwdecValue(hardware: false, simulator: true) == "no")
            verify("PlayerEngineKind.usesMPV", !PlayerEngineKind.avplayer.usesMPV && PlayerEngineKind.mpv.usesMPV && PlayerEngineKind.mpvSoft.usesMPV && PlayerEngineKind.mpv.hardwareDecode && !PlayerEngineKind.mpvSoft.hardwareDecode)
            verify("MPVSafety.levels", MPVSafety.normalize(-1) == 0 && MPVSafety.normalize(9) == 2 && MPVSafety.nextLevel(after: 0) == 1 && MPVSafety.nextLevel(after: 1) == 2 && MPVSafety.nextLevel(after: 2) == 2 && MPVSafety.allowsMPV(level: 0) && MPVSafety.allowsMPV(level: 1) && !MPVSafety.allowsMPV(level: 2))
            verify("MPVSafety.hwdec", MPVSafety.hwdec(level: 0, hardware: true, simulator: false) == "videotoolbox-copy" && MPVSafety.hwdec(level: 0, hardware: false, simulator: false) == "no" && MPVSafety.hwdec(level: 1, hardware: true, simulator: false) == "no" && MPVSafety.hwdec(level: 2, hardware: true, simulator: false) == "no" && MPVSafety.hwdec(level: 0, hardware: true, simulator: true) == "no")
            verify("MPVSafety.effectiveKind", MPVSafety.effectiveKind(requested: .mpv, level: 0) == .mpv && MPVSafety.effectiveKind(requested: .mpv, level: 1) == .mpvSoft && MPVSafety.effectiveKind(requested: .mpvSoft, level: 1) == .mpvSoft && MPVSafety.effectiveKind(requested: .mpv, level: 2) == .mpvSoft && MPVSafety.effectiveKind(requested: .avplayer, level: 1) == .avplayer)

            // 16.2 底部页签（追剧已并入记录页；直播移至首页「全部站点」）
            verify("AppTab.three-tabs", AppTab.allCases.map(\.rawValue) == ["home", "records", "settings"], AppTab.allCases.map(\.rawValue).joined(separator: ","))
            verify("AppTab.no-following", !AppTab.allCases.map(\.title).contains("追剧"))
            verify("AppTab.no-live", AppTab.allCases.count == 3 && !AppTab.allCases.map(\.title).contains("直播"))
            verify("StartTab.no-following", AppSettings.StartTab.allCases.map(\.rawValue) == ["home", "records", "settings"])

            // 16.3 搜索范围（当前站点 / 当前配置 / 全部配置）与首页当前站点解析
            verify("SearchScope.titles", SearchScope.allCases.map(\.rawValue) == ["site", "config", "all"] && SearchScope.allCases.map(\.title) == ["当前站点", "当前配置", "全部配置"], SearchScope.allCases.map(\.title).joined(separator: ","))
            verify("SearchScope.resolve", SearchScope.resolve(raw: "site", legacyAll: false) == .site && SearchScope.resolve(raw: "all", legacyAll: false) == .all && SearchScope.resolve(raw: "", legacyAll: false) == .config && SearchScope.resolve(raw: "", legacyAll: true) == .all && SearchScope.resolve(raw: "bogus", legacyAll: true) == .all && SearchScope.resolve(raw: "site", legacyAll: true) == .site)
            let resolverSites: [Site] = [
                Site(json: .object(["key": .string("js1"), "name": .string("JS 源"), "type": .number(1), "api": .string("./a.js")])),
                Site(json: .object(["key": .string("cms1"), "name": .string("采集源"), "type": .number(1), "api": .string("http://example.com/api")])),
                Site(json: .object(["key": .string("bad"), "name": .string("需插件"), "type": .number(3), "api": .string("csp_Bili")])),
            ].compactMap { $0 }
            let badOnly: [Site] = [
                Site(json: .object(["key": .string("bad"), "name": .string("需插件"), "type": .number(3), "api": .string("csp_Bili")])),
            ].compactMap { $0 }
            verify("HomeSiteResolver.pick", resolverSites.count == 3 && HomeSiteResolver.pick(from: resolverSites, savedKey: nil)?.key == "cms1" && HomeSiteResolver.pick(from: resolverSites, savedKey: "js1")?.key == "js1" && HomeSiteResolver.pick(from: resolverSites, savedKey: "bad")?.key == "cms1" && HomeSiteResolver.pick(from: badOnly, savedKey: nil) == nil, HomeSiteResolver.pick(from: resolverSites, savedKey: nil)?.key ?? "nil")
        }
        let mpvCheck = MPVProbe.selfCheck()
        emit("SELFTEST mpv = \(mpvCheck.detail)")
        verify("MPV.linked-and-init", MPVProbe.available && mpvCheck.ok, mpvCheck.detail)
        verify("MPV.api-version", MPVProbe.apiVersion() >= 0x20000, "\(MPVProbe.apiVersion() >> 16).\(MPVProbe.apiVersion() & 0xFFFF)")

        return failed
    }
}
