import Foundation

/// libmpv 兼容性降级等级（真机崩溃自愈）。
///
/// 真机上 libmpv（VideoToolbox 解码 + 渲染）遇到异常时通常是被系统直接强杀（jetsam / watchdog），
/// 进程内来不及做任何补救。因此把「正在进行的 mpv 会话」持久化：若下次启动发现上次会话没有正常结束
/// （不是切后台、不是正常停止，而是进程在起播 / 早播阶段消失），自动把兼容等级降一级：
///   0 → 标准：VideoToolbox 零拷贝硬解（videotoolbox）+ GLES3 离屏 16F FBO + Metal 显示（MarcoMovie 桥接）
///   1 → 兼容：仅软件解码（hwdec=no）
///   2 → 停用 libmpv：只用 AVPlayer，MKV 等给出明确提示
/// 用户可在「设置 → 播放设置 → 重置 libmpv 兼容状态」手动恢复，App 版本变化时也会自动复位。
enum MPVSafety {
    static let levelKey = "mpv.safety.level"
    static let versionKey = "mpv.safety.version"
    static let sessionKey = "mpv.session.active"
    static let maxLevel = 2

    static func normalize(_ level: Int) -> Int { max(0, min(level, maxLevel)) }

    static func nextLevel(after level: Int) -> Int { min(normalize(level) + 1, maxLevel) }

    /// 是否允许使用 libmpv 内核（等级 2 时停用）
    static func allowsMPV(level: Int) -> Bool { normalize(level) < 2 }

    /// 某兼容等级下实际使用的 hwdec 值（等级 ≥ 1 时强制软解）
    static func hwdec(level: Int, hardware: Bool, simulator: Bool) -> String {
        if normalize(level) >= 1 { return "no" }
        return MPVDecodeConfig.hwdecValue(hardware: hardware, simulator: simulator)
    }

    /// 启用 libmpv 时实际使用的内核：等级 ≥ 1 时硬解统一改为软解
    static func effectiveKind(requested: PlayerEngineKind, level: Int) -> PlayerEngineKind {
        guard requested.usesMPV else { return requested }
        if normalize(level) >= 1 { return .mpvSoft }
        return requested
    }

    static func label(level: Int) -> String {
        switch normalize(level) {
        case 0: return "标准：VideoToolbox 零拷贝硬解 + GLES3 离屏 FBO + Metal 显示"
        case 1: return "兼容模式：仅软件解码（hwdec=no）"
        default: return "已停用 libmpv（仅 AVPlayer）"
        }
    }

    static var currentLevel: Int {
        get { normalize(UserDefaults.standard.integer(forKey: levelKey)) }
        set { UserDefaults.standard.set(normalize(newValue), forKey: levelKey) }
    }

    static func reset() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: levelKey)
        defaults.removeObject(forKey: sessionKey)
    }
}

/// 记录进行中的 libmpv 会话，用于识别「起播 / 早播阶段被系统强杀」并在下次启动自动降级。
///
/// 会话生命周期：
/// - `begin`：`startMPV` 发起播放时写入（stage=starting）
/// - `markLoaded`：mpv 报 `file loaded`（stage=loaded）
/// - `markStable` / `finish`：播放满 15 秒、正常停止 / 切集 / 切后台 / 出错 / 播完时清除
/// 若进程在这之前消失（下次启动仍能读到会话键），视为异常退出。
enum MPVSessionGuard {
    /// UI 探针由 CI 主动强杀，不参与降级判断
    private static var disabledForProbe: Bool { SelfTest.probePage != nil }

    static let stableSeconds: Double = 15

    struct Snapshot: Equatable {
        let kind: String
        let hwdec: String
        let stage: String
    }

    static func begin(kind: String, hwdec: String, now: Date = Date()) {
        guard !disabledForProbe else { return }
        let dict: [String: Any] = [
            "kind": kind,
            "hwdec": hwdec,
            "stage": "starting",
            "startedAt": now.timeIntervalSince1970,
        ]
        UserDefaults.standard.set(dict, forKey: MPVSafety.sessionKey)
    }

    static func markLoaded() {
        guard !disabledForProbe else { return }
        guard var dict = UserDefaults.standard.dictionary(forKey: MPVSafety.sessionKey) else { return }
        dict["stage"] = "loaded"
        UserDefaults.standard.set(dict, forKey: MPVSafety.sessionKey)
    }

    static func snapshot() -> Snapshot? {
        guard let dict = UserDefaults.standard.dictionary(forKey: MPVSafety.sessionKey) else { return nil }
        return Snapshot(
            kind: dict["kind"] as? String ?? "?",
            hwdec: dict["hwdec"] as? String ?? "?",
            stage: dict["stage"] as? String ?? "?"
        )
    }

    /// 清除会话标记（正常结束 / 切后台 / 出错 / 播完 / 已稳定播放）
    static func finish() {
        guard !disabledForProbe else { return }
        if UserDefaults.standard.object(forKey: MPVSafety.sessionKey) != nil {
            UserDefaults.standard.removeObject(forKey: MPVSafety.sessionKey)
        }
    }

    static func markStable() { finish() }

    /// 启动时调用：版本变化先复位；若上次 mpv 会话未正常结束 → 兼容等级 +1。
    /// 返回 (旧等级, 新等级, 上次会话快照)；没有需要处理的异常会话时返回 nil。
    static func reconcileOnLaunch(bundleVersion: String? = (Bundle.main.infoDictionary?["CFBundleVersion"] as? String)) -> (from: Int, to: Int, snapshot: Snapshot)? {
        guard !disabledForProbe else { return nil }
        let defaults = UserDefaults.standard
        let version = bundleVersion ?? "0"
        if defaults.string(forKey: MPVSafety.versionKey) != version {
            defaults.set(version, forKey: MPVSafety.versionKey)
            MPVSafety.reset()
            return nil
        }
        guard let snap = snapshot() else { return nil }
        finish()
        let from = MPVSafety.currentLevel
        let to = MPVSafety.nextLevel(after: from)
        if to != from { MPVSafety.currentLevel = to }
        return (from, to, snap)
    }
}
