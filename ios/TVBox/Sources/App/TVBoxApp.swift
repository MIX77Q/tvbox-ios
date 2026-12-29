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
