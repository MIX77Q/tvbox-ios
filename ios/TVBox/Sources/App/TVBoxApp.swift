import SwiftUI

@main
struct TVBoxApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = AppStore.shared
    @StateObject private var settings = AppSettings.shared
    @Environment(\.scenePhase) private var scenePhase

    init() {
        // 诊断：先归档上次崩溃现场，再安装本次的信号处理器并记一行启动信息
        let archivedCrash = Diag.handlePendingCrashIfNeeded()
        Diag.installCrashHandler()
        Diag.logLaunchInfo()
        // 没有崩溃信号、也没正常退到后台就消失的会话 → 很可能是 jetsam 内存被杀
        Diag.reportAbnormalSessionIfNeeded(archivedCrash: archivedCrash)
        // libmpv 会话异常中断（起播 / 早播阶段被系统强杀）→ 自动降低兼容等级，避免反复闪退
        if let change = MPVSessionGuard.reconcileOnLaunch() {
            Diag.log("mpv: previous session ended abnormally (stage=\(change.snapshot.stage) kind=\(change.snapshot.kind) hwdec=\(change.snapshot.hwdec)) -> safety level \(change.from)->\(change.to)")
        }
        Diag.markSessionActive()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(settings)
                .preferredColorScheme(settings.appearance.colorScheme)
        }
        .onChange(of: scenePhase) { phase in
            switch phase {
            case .active:
                Diag.markSessionActive()
            case .background:
                Diag.markSessionClean()
            default:
                break
            }
        }
    }
}
