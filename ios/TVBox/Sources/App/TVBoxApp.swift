import SwiftUI

@main
struct TVBoxApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = AppStore.shared
    @StateObject private var settings = AppSettings.shared

    init() {
        // 诊断：先归档上次崩溃现场，再安装本次的信号处理器并记一行启动信息
        Diag.handlePendingCrashIfNeeded()
        Diag.installCrashHandler()
        Diag.logLaunchInfo()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(settings)
                .preferredColorScheme(settings.appearance.colorScheme)
        }
    }
}
