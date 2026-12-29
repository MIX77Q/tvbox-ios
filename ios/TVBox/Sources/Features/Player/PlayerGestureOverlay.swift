import SwiftUI
import UIKit
import MediaPlayer
import AVFoundation
import Combine

/// 播放页手势模式。
enum PlayerGestureMode: Equatable {
    case none
    case seek
    case brightness
    case volume
}

/// 手势计算（纯函数，便于逻辑自检）。
enum PlayerGestureMath {
    static func clamp(_ value: Double, _ lower: Double, _ upper: Double) -> Double {
        min(max(value, lower), upper)
    }

    /// 横向拖满全屏对应的时间跨度（秒）：视频时长的 25%，限制在 30~180 秒。
    static func seekSpan(duration: Double) -> Double {
        guard duration.isFinite, duration > 0 else { return 30 }
        return clamp(duration * 0.25, 30, 180)
    }

    /// 横向拖动 translationX 后的目标播放时间。
    static func seekTarget(start: Double, translationX: CGFloat, width: CGFloat, duration: Double, span: Double) -> Double {
        guard width > 1, duration.isFinite, duration > 0 else { return start }
        let delta = Double(translationX / width) * span
        return clamp(start + delta, 0, duration)
    }

    /// 竖向拖动调节亮度/音量：全屏高度对应 1.2 倍量程（向上增大）。
    static func verticalValue(start: Double, translationY: CGFloat, height: CGFloat) -> Double {
        guard height > 1 else { return start }
        let delta = Double(translationY / height) * 1.2
        return clamp(start - delta, 0, 1)
    }
}

/// 播放页全屏手势层：
/// 单击显隐控制条 / 双击左右快进快退 10 秒 / 横向拖动进度 /
/// 左半屏上下滑亮度 / 右半屏上下滑音量 / 长按 2x 倍速。
struct PlayerGestureOverlay: UIViewRepresentable {
    var isEnabled: Bool = true
    var onTap: () -> Void
    var onDoubleTap: (Bool) -> Void
    var onPanBegan: (CGPoint, CGSize) -> Void
    var onPanChanged: (CGPoint, CGPoint, CGSize) -> Void
    var onPanEnded: (CGPoint, CGPoint, CGSize) -> Void
    var onLongPress: (Bool) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> GestureView {
        let view = GestureView()
        view.backgroundColor = .clear
        view.isMultipleTouchEnabled = false
        let coordinator = context.coordinator

        let doubleTap = UITapGestureRecognizer(target: coordinator, action: #selector(Coordinator.handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        let singleTap = UITapGestureRecognizer(target: coordinator, action: #selector(Coordinator.handleTap(_:)))
        singleTap.require(toFail: doubleTap)

        let pan = UIPanGestureRecognizer(target: coordinator, action: #selector(Coordinator.handlePan(_:)))
        pan.maximumNumberOfTouches = 1

        let press = UILongPressGestureRecognizer(target: coordinator, action: #selector(Coordinator.handleLongPress(_:)))
        press.minimumPressDuration = 0.35
        press.allowableMovement = 16

        view.addGestureRecognizer(doubleTap)
        view.addGestureRecognizer(singleTap)
        view.addGestureRecognizer(pan)
        view.addGestureRecognizer(press)
        coordinator.view = view
        return view
    }

    func updateUIView(_ uiView: GestureView, context: Context) {
        context.coordinator.parent = self
        uiView.isUserInteractionEnabled = isEnabled
    }

    final class GestureView: UIView {}

    final class Coordinator: NSObject {
        var parent: PlayerGestureOverlay
        weak var view: UIView?
        private var longPressActive = false

        init(_ parent: PlayerGestureOverlay) {
            self.parent = parent
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard gesture.state == .ended, !longPressActive else { return }
            parent.onTap()
        }

        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = view else { return }
            let location = gesture.location(in: view)
            parent.onDoubleTap(location.x >= view.bounds.width / 2)
        }

        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard let view = view else { return }
            let location = gesture.location(in: view)
            let translation = gesture.translation(in: view)
            switch gesture.state {
            case .began:
                parent.onPanBegan(location, view.bounds.size)
            case .changed:
                parent.onPanChanged(CGPoint(x: translation.x, y: translation.y), location, view.bounds.size)
            case .ended, .cancelled, .failed:
                parent.onPanEnded(CGPoint(x: translation.x, y: translation.y), location, view.bounds.size)
            default:
                break
            }
        }

        @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
            switch gesture.state {
            case .began:
                longPressActive = true
                parent.onLongPress(true)
            case .ended, .cancelled, .failed:
                parent.onLongPress(false)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
                    self?.longPressActive = false
                }
            default:
                break
            }
        }
    }
}

/// 保存 AVPlayerLayer 引用（供画中画使用）。
final class PlayerLayerBox: ObservableObject {
    weak var layer: AVPlayerLayer?
}

/// 保存系统音量滑块引用（供右半屏上下滑手势调节音量）。
final class PlayerVolumeBox: ObservableObject {
    weak var slider: UISlider?

    var current: Float { slider?.value ?? 0 }

    func set(_ value: Float) {
        let clamped = min(max(value, 0), 1)
        guard let slider = slider else { return }
        if Thread.isMainThread {
            slider.value = clamped
        } else {
            DispatchQueue.main.async { slider.value = clamped }
        }
    }
}

/// 隐藏的 MPVolumeView 宿主：只用来拿系统音量滑块，不显示任何 UI。
struct HiddenVolumeView: UIViewRepresentable {
    let box: PlayerVolumeBox

    func makeUIView(context: Context) -> VolumeHostView {
        let host = VolumeHostView()
        host.backgroundColor = .clear
        host.box = box
        let volumeView = MPVolumeView(frame: host.bounds)
        volumeView.showsRouteButton = false
        volumeView.showsVolumeSlider = true
        host.addSubview(volumeView)
        host.volumeView = volumeView
        return host
    }

    func updateUIView(_ uiView: VolumeHostView, context: Context) {
        uiView.box = box
        uiView.refreshSlider()
    }

    final class VolumeHostView: UIView {
        weak var box: PlayerVolumeBox?
        weak var volumeView: MPVolumeView?

        override func layoutSubviews() {
            super.layoutSubviews()
            volumeView?.frame = bounds
            refreshSlider()
        }

        func refreshSlider() {
            guard let volumeView = volumeView else { return }
            if let slider = Self.findSlider(in: volumeView) {
                box?.slider = slider
            }
        }

        private static func findSlider(in view: UIView) -> UISlider? {
            if let slider = view as? UISlider { return slider }
            for subview in view.subviews {
                if let found = findSlider(in: subview) { return found }
            }
            return nil
        }
    }
}
