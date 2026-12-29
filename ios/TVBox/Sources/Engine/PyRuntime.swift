import Foundation

/// 进程内唯一的嵌入式 CPython 运行时（Python-Apple-support 提供的 Python.xcframework）。
/// 所有 Python 调用都在并发队列上执行，靠 CPython 的 GIL 串行化；调用方用超时做保护。
final class PyRuntime: @unchecked Sendable {
    static let shared = PyRuntime()

    private let initLock = NSLock()
    private let workQueue = DispatchQueue(label: "com.tvbox.python.work", qos: .userInitiated, attributes: .concurrent)
    private var started = false
    private var startError: String?

    /// 自检模式（`-tvbox-selftest`）下把启动阶段写到 stderr，便于在 CI 日志里定位问题。
    static var verboseLogging = false

    private init() {}

    private func trace(_ message: String) {
        guard PyRuntime.verboseLogging else { return }
        FileHandle.standardError.write(Data("[PyRuntime] \(message)\n".utf8))
    }

    // MARK: - 路径

    private struct RuntimePaths {
        let home: String
        let sitePackages: String
        let dataDir: String
    }

    private func runtimePaths() -> RuntimePaths? {
        guard let resourceURL = Bundle.main.resourceURL else { return nil }
        let home = resourceURL.appendingPathComponent("python", isDirectory: true).path
        let libDir = home + "/lib"
        guard let entries = try? FileManager.default.contentsOfDirectory(atPath: libDir),
              let pythonDir = entries.first(where: { $0.hasPrefix("python3.") }) else {
            return nil
        }
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        let dataDir = support.appendingPathComponent("TVBox", isDirectory: true).appendingPathComponent("python-data", isDirectory: true).path
        return RuntimePaths(home: home, sitePackages: libDir + "/" + pythonDir + "/site-packages", dataDir: dataDir)
    }

    // MARK: - 启动

    private func ensureStarted() throws {
        initLock.lock()
        defer { initLock.unlock() }
        if started { return }
        if let error = startError { throw EngineError.message(error) }
        guard let paths = runtimePaths() else {
            startError = "未找到内置 Python 运行时（Resources/python/lib/python3.x）。请确认已执行 XcodeGen 生成的构建脚本 install_python_runtime.sh，并已下载 Vendor/Python.xcframework。"
            throw EngineError.message(startError ?? "")
        }
        trace("ensureStarted: home=\(paths.home) sitePackages=\(paths.sitePackages)")
        var errorBuffer = [CChar](repeating: 0, count: 1024)
        let code = tvbox_py_start(paths.home, paths.sitePackages, &errorBuffer, Int32(errorBuffer.count))
        trace("ensureStarted: tvbox_py_start -> \(code)")
        guard code == 0 else {
            let detail = String(cString: errorBuffer)
            startError = "Python 运行时启动失败：\(detail)"
            throw EngineError.message(startError ?? "")
        }
        try? FileManager.default.createDirectory(atPath: paths.dataDir, withIntermediateDirectories: true)
        if let pointer = tvbox_py_init(paths.dataDir) {
            trace("ensureStarted: tvbox_py_init -> \(String(cString: pointer).prefix(120))")
            tvbox_py_free(pointer)
        }
        started = true
        trace("ensureStarted: done")
    }

    // MARK: - 调用

    /// 调用 tvbox_bridge.tvbox_run，返回其中的 data 字段；桥接层报错时抛出 EngineError。
    func run(key: String, api: String, source: String, ext: String, action: String, params: String, timeout: TimeInterval = 45) async throws -> JSONValue {
        trace("run action=\(action): ensureStarted")
        try ensureStarted()
        trace("run action=\(action): dispatching to work queue")
        let raw: String = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<String, Error>) in
            let resumer = FirstResumer<String>(continuation)
            let queue = workQueue
            queue.async {
                let pointer = tvbox_py_run(key, api, source, ext, action, params)
                let text: String
                if let pointer = pointer {
                    text = String(cString: pointer)
                    tvbox_py_free(pointer)
                } else {
                    text = "{\"ok\": false, \"error\": \"Python 桥接没有返回内容\"}"
                }
                resumer.resume(.success(text))
            }
            DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + timeout) {
                resumer.resume(.failure(EngineError.message("Python 蜘蛛执行超时（\(Int(timeout)) 秒）")))
            }
        }

        trace("run action=\(action): raw reply \(raw.count) chars: \(raw.prefix(180))")
        guard let data = raw.data(using: .utf8), let value = try? JSONDecoder().decode(JSONValue.self, from: data) else {
            throw EngineError.message("Python 桥接返回的内容无法解析")
        }
        if value["ok"]?.boolValue == false {
            let message = value["error"]?.stringValue ?? "Python 蜘蛛执行失败"
            let trace = value["trace"]?.stringValue ?? ""
            #if DEBUG
            print("[PySpider] \(message)\n\(trace)")
            #endif
            throw EngineError.message(message)
        }
        return value["data"] ?? .null
    }
}

/// 让 continuation 只恢复一次：Python 调用结果与超时谁先到谁生效。
private final class FirstResumer<T>: @unchecked Sendable {
    private let lock = NSLock()
    private var continuation: CheckedContinuation<T, Error>?

    init(_ continuation: CheckedContinuation<T, Error>) {
        self.continuation = continuation
    }

    func resume(_ result: Result<T, Error>) {
        lock.lock()
        let target = continuation
        continuation = nil
        lock.unlock()
        target?.resume(with: result)
    }
}
