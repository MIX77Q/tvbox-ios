import SwiftUI
import UIKit

/// 全局屏幕方向锁（思路参考 MarcoMovie `CinemaPlayerViewController` 的 preferredOrientationMask 方案）。
///
/// - `AppDelegate` 统一用 `application(_:supportedInterfaceOrientationsFor:)` 声明当前允许的方向；
/// - iPhone 平时只允许竖屏，播放页点「全屏」时才临时放开横屏；
/// - 退出全屏 / 关闭播放页时收回横屏支持，并让所有相关控制器刷新支持方向 + 请求回竖屏，
///   这样从全屏播放返回后，首页 / 详情等页面不会残留横屏。
final class AppOrientation {
    static let shared = AppOrientation()

    private(set) var allowsLandscape = false

    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    /// 当前 App 级支持方向（iPad 保持全方向，和 `Info.plist` 的 iPad 项一致）。
    var supportedMask: UIInterfaceOrientationMask {
        if isPad { return .all }
        return allowsLandscape ? .landscape : .portrait
    }

    /// 播放页进入全屏：iPhone 放开横屏，并请求系统转到横屏。
    func enterLandscape() {
        if !isPad { allowsLandscape = true }
        refreshSupportedOrientations()
        requestGeometry(.landscapeRight)
    }

    /// 退出全屏 / 关闭播放页：收回横屏支持并请求转回竖屏。
    func returnToPortrait() {
        if !isPad { allowsLandscape = false }
        refreshSupportedOrientations()
        requestGeometry(.portrait)
        // 关闭全屏页的转场期间几何更新可能被系统丢弃，稍后兜底检查一次
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
            guard let self else { return }
            self.refreshSupportedOrientations()
            if let scene = self.activeScene, scene.interfaceOrientation != .portrait {
                self.requestGeometry(.portrait)
            }
        }
    }

    /// 离开播放页兜底：无论之前状态如何，收回横屏支持并确保回到竖屏（避免异常路径把横屏状态漏到其他页面）。
    func finishPlayerSession() {
        if !isPad { allowsLandscape = false }
        refreshSupportedOrientations()
        if let scene = activeScene, scene.interfaceOrientation.isLandscape {
            requestGeometry(.portrait)
        }
    }

    /// 当前前台场景的方向（日志 / 自检用）。
    var sceneOrientationRaw: Int {
        activeScene?.interfaceOrientation.rawValue ?? 0
    }

    // MARK: - 内部

    private var activeScene: UIWindowScene? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first
    }

    private func refreshSupportedOrientations() {
        for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            let keyWindow = scene.windows.first(where: { $0.isKeyWindow }) ?? scene.windows.first
            var controller = keyWindow?.rootViewController
            while let current = controller {
                current.setNeedsUpdateOfSupportedInterfaceOrientations()
                controller = current.presentedViewController
            }
        }
    }

    private func requestGeometry(_ target: UIInterfaceOrientationMask) {
        guard let scene = activeScene else { return }
        let before = scene.interfaceOrientation.rawValue
        Diag.log("orientation: request mask=\(target.rawValue) allowedLandscape=\(allowsLandscape) from=\(before)")
        if Self.matches(scene.interfaceOrientation, target) { return }
        scene.requestGeometryUpdate(.iOS(interfaceOrientations: target)) { [weak self] error in
            // 系统拒绝时（例如顶层控制器还没刷新到新方向）记录一下并刷新一次支持方向
            Diag.log("orientation: update failed: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self?.refreshSupportedOrientations()
            }
        }
    }

    private static func matches(_ orientation: UIInterfaceOrientation, _ mask: UIInterfaceOrientationMask) -> Bool {
        switch orientation {
        case .portrait: return mask.contains(.portrait)
        case .portraitUpsideDown: return mask.contains(.portraitUpsideDown)
        case .landscapeLeft: return mask.contains(.landscapeLeft)
        case .landscapeRight: return mask.contains(.landscapeRight)
        default: return false
        }
    }
}

/// App 级方向声明入口：所有页面的方向最终由这里决定。
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        AppOrientation.shared.supportedMask
    }
}

/// 自检用：`-tvbox-ui-probe=rotate` 时作为全屏页启动，验证「进入横屏 → 退出恢复竖屏」链路。
struct RotateProbeView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Text("屏幕方向自检")
                .font(.title2)
                .foregroundColor(.white)
        }
        .preferredColorScheme(.dark)
        .task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            probeLog("enter landscape")
            AppOrientation.shared.enterLandscape()
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            probeLog("after enter")
            AppOrientation.shared.returnToPortrait()
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            probeLog("after return portrait")
            dismiss()
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            probeLog("after dismiss")
        }
    }

    private func probeLog(_ label: String) {
        print("ROTATE-PROBE \(label): sceneOrientation=\(AppOrientation.shared.sceneOrientationRaw) mask=\(AppOrientation.shared.supportedMask.rawValue)")
        fflush(stdout)
    }
}
