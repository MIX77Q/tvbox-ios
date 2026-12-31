import SwiftUI
import UIKit
import ImageIO

// MARK: - 调色板（浅色 / 深色自适应，深色模式使用更深的底色与更克制的玻璃高光）

enum Palette {
    /// 半透明底色：让根容器的 `AppBackdrop` 渐变光斑透上来，页面整体呈现玻璃质感
    static let bg = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: 0x06080D).withAlphaComponent(0.24)
            : UIColor(hex: 0xF3F5FA).withAlphaComponent(0.32)
    })
    /// 卡片 / 胶囊的玻璃填充色（半透明，叠加在材质或背景上）
    static let card = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: 0x1A1F2A).withAlphaComponent(0.44)
            : UIColor(hex: 0xFFFFFF).withAlphaComponent(0.36)
    })
    static let cardHi = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: 0x2A3140).withAlphaComponent(0.58)
            : UIColor(hex: 0xE8EBF1).withAlphaComponent(0.50)
    })
    static let text = Color.adaptive(light: 0x14161B, dark: 0xF4F5F8)
    static let secondary = Color.adaptive(light: 0x6B7280, dark: 0xA2AABA)
    static let tertiary = Color.adaptive(light: 0x9CA3AF, dark: 0x75808F)
    static let danger = Color.adaptive(light: 0xE5484D, dark: 0xFF6B70)
    static var accent: Color { Color(hex: AppSettings.storedAccentHex) }
    static let stroke = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: 0xFFFFFF).withAlphaComponent(0.12)
            : UIColor(hex: 0xFFFFFF).withAlphaComponent(0.55)
    })
}

/// 玻璃组件的深浅色语义参数：集中管理高光 / 描边 / 阴影，避免深色模式下白色描边过亮、发灰。
struct GlassTones {
    let sheenTop: Double
    let sheenBottom: Double
    let strokeTop: Double
    let strokeBottom: Double
    let shadow: Double
    let cardHighlightTop: Double
    let cardHighlightBottom: Double
    let accentGlow: Double

    init(_ scheme: ColorScheme) {
        if scheme == .dark {
            sheenTop = 0.18
            sheenBottom = 0.0
            strokeTop = 0.42
            strokeBottom = 0.07
            shadow = 0.56
            cardHighlightTop = 0.12
            cardHighlightBottom = 0.02
            accentGlow = 0.22
        } else {
            sheenTop = 0.46
            sheenBottom = 0.0
            strokeTop = 0.96
            strokeBottom = 0.30
            shadow = 0.20
            cardHighlightTop = 0.34
            cardHighlightBottom = 0.04
            accentGlow = 0.16
        }
    }
}

/// 全 App 背景：柔和渐变 + 低开销的径向光斑（用 RadialGradient 代替大面积 blur，滚动与切页更跟手）。
/// 光斑颜色更饱满，让上层液态玻璃材质透出流动的色彩。
struct AppBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            LinearGradient(
                colors: colorScheme == .dark
                    ? [Color(hex: 0x04060B), Color(hex: 0x0A0F1E), Color(hex: 0x050609)]
                    : [Color(hex: 0xE8EFFC), Color(hex: 0xF7F0FB), Color(hex: 0xEAF6F4)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            GeometryReader { proxy in
                let w = proxy.size.width
                let h = proxy.size.height
                let dark = colorScheme == .dark
                ZStack {
                    RadialGradient(
                        colors: [Color(hex: 0x4F86FF).opacity(dark ? 0.42 : 0.48), Color(hex: 0x4F86FF).opacity(0)],
                        center: .center, startRadius: 0, endRadius: 300
                    )
                    .frame(width: 640, height: 640)
                    .position(x: w * 0.08, y: h * 0.10)

                    RadialGradient(
                        colors: [Color(hex: 0xA46BFF).opacity(dark ? 0.34 : 0.42), Color(hex: 0xA46BFF).opacity(0)],
                        center: .center, startRadius: 0, endRadius: 290
                    )
                    .frame(width: 620, height: 620)
                    .position(x: w * 0.95, y: h * 0.42)

                    RadialGradient(
                        colors: [Color(hex: 0x2FD6C0).opacity(dark ? 0.26 : 0.36), Color(hex: 0x2FD6C0).opacity(0)],
                        center: .center, startRadius: 0, endRadius: 260
                    )
                    .frame(width: 560, height: 560)
                    .position(x: w * 0.22, y: h * 0.96)

                    RadialGradient(
                        colors: [Color(hex: 0xFF6FA8).opacity(dark ? 0.18 : 0.26), Color(hex: 0xFF6FA8).opacity(0)],
                        center: .center, startRadius: 0, endRadius: 230
                    )
                    .frame(width: 500, height: 500)
                    .position(x: w * 0.86, y: h * 0.80)
                }
                .frame(width: w, height: h)
            }
            if colorScheme == .dark {
                LinearGradient(
                    colors: [Color.clear, Color.black.opacity(0.26)],
                    startPoint: .center,
                    endPoint: .bottom
                )
            }
        }
        .ignoresSafeArea()
    }
}

/// 页面统一背景（AppBackdrop + 半透明底色）：用于根页面与 sheet / 全屏页，保证玻璃材质下始终有透光层次。
struct PageBackground: View {
    var body: some View {
        ZStack {
            AppBackdrop()
            Palette.bg
        }
        .ignoresSafeArea()
    }
}

/// 轻触感反馈（页签切换 / 分段选择 / 关键操作）
enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func rigid() { UIImpactFeedbackGenerator(style: .rigid).impactOccurred() }
    static func select() { UISelectionFeedbackGenerator().selectionChanged() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

/// 按压反馈按钮样式：轻微缩放 + 透明度变化，提升整体「跟手」感。
struct PressScaleButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.96
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(configuration.isPressed ? 0.86 : 1)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

extension View {
    func pressable(scale: CGFloat = 0.96) -> some View {
        buttonStyle(PressScaleButtonStyle(scale: scale))
    }
}

struct AlertMessage: Identifiable {
    let id = UUID()
    let text: String
}

// MARK: - 小工具

/// 把 remarks 里形如 `8.6` / `9` 的评分取出来，用于海报角标。
func ratingOf(_ remarks: String) -> String? {
    let value = remarks.trimmingCharacters(in: .whitespaces)
    guard !value.isEmpty, value.count <= 4, Double(value) != nil else { return nil }
    return value
}

func progressPercent(position: Double, duration: Double) -> Int {
    guard duration > 1, position > 0 else { return 0 }
    return min(100, max(1, Int((position / duration * 100).rounded())))
}

func relativeTimeText(_ date: Date) -> String {
    let seconds = Date().timeIntervalSince(date)
    if seconds < 60 { return "刚刚" }
    if seconds < 3600 { return "\(Int(seconds / 60)) 分钟前" }
    if seconds < 86400 { return "\(Int(seconds / 3600)) 小时前" }
    if seconds < 172800 { return "昨天" }
    let formatter = DateFormatter()
    formatter.dateFormat = "M月d日"
    return formatter.string(from: date)
}

// MARK: - 基础组件

/// 液态玻璃表面：材质模糊 + 顶部镜面高光带 + 对角折射描边 + 强调色柔光与双层落影。
/// 卡片（圆角矩形）与胶囊（Capsule）共用，深浅色分别调参；只作为背景使用，不拦截点击。
struct LiquidGlassSurface<S: InsettableShape>: View {
    let shape: S
    var strong: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let dark = colorScheme == .dark
        let tones = GlassTones(colorScheme)
        shape
            .fill(.ultraThinMaterial)
            .overlay(
                shape.fill(
                    LinearGradient(
                        colors: dark
                            ? [Color.white.opacity(strong ? 0.13 : 0.08), Color.white.opacity(0.02), Color.white.opacity(0.05)]
                            : [Color.white.opacity(strong ? 0.46 : 0.34), Color.white.opacity(0.12), Color.white.opacity(strong ? 0.32 : 0.22)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            )
            .overlay(
                shape.fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color.white.opacity(dark ? (strong ? 0.22 : 0.14) : 0.60), location: 0.0),
                            .init(color: Color.white.opacity(0.0), location: 0.44)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            )
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        stops: [
                            .init(color: Color.white.opacity(tones.strokeTop), location: 0.0),
                            .init(color: Color.white.opacity(tones.strokeBottom), location: 0.40),
                            .init(color: Color.white.opacity((tones.strokeTop + tones.strokeBottom) * 0.5), location: 0.72),
                            .init(color: Color.white.opacity(tones.strokeTop * 0.8), location: 1.0)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: strong ? 1.2 : 1.0
                )
            )
            .shadow(color: Color.black.opacity(tones.shadow), radius: strong ? 16 : 18, y: strong ? 7 : 9)
            .shadow(color: Palette.accent.opacity(tones.accentGlow), radius: 22, y: 6)
            .allowsHitTesting(false)
    }
}

/// 玻璃质感卡片修饰器（液态玻璃：材质 + 镜面高光 + 折射描边 + 柔影）
struct GlassCardModifier: ViewModifier {
    var radius: CGFloat = 22
    var strong: Bool = false

    func body(content: Content) -> some View {
        content.background {
            LiquidGlassSurface(shape: RoundedRectangle(cornerRadius: radius, style: .continuous), strong: strong)
        }
    }
}

/// 玻璃胶囊修饰器（随深浅色自适应高光与描边）
struct GlassPillModifier: ViewModifier {
    var strong: Bool = false

    func body(content: Content) -> some View {
        content.background {
            LiquidGlassSurface(shape: Capsule(), strong: strong)
        }
    }
}

/// 浅色 / 深色玻璃胶囊 / 卡片样式
extension View {
    func glassCapsule(strong: Bool = false) -> some View {
        modifier(GlassPillModifier(strong: strong))
    }

    func cardStyle(radius: CGFloat = 22) -> some View {
        modifier(GlassCardModifier(radius: radius))
    }
}

struct GlassCircleButton: View {
    let systemName: String
    var size: CGFloat = 44
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Palette.text)
                .frame(width: size, height: size)
                .glassCapsule()
                .contentShape(Circle())
        }
        .buttonStyle(PressScaleButtonStyle(scale: 0.92))
    }
}

// MARK: - 图片缓存（内存缓存 + 下采样，避免列表滚动时重复解码）

/// 轻量图片加载器：NSCache 内存缓存 + URLCache 磁盘缓存 + ImageIO 下采样（降到 720px，显著降低滚动内存与解码耗时）。
final class ImageCache {
    static let shared = ImageCache()

    private let cache = NSCache<NSString, UIImage>()
    private let session: URLSession

    private init() {
        cache.countLimit = 260
        cache.totalCostLimit = 96 * 1024 * 1024
        let config = URLSessionConfiguration.default
        config.requestCachePolicy = .returnCacheDataElseLoad
        config.urlCache = URLCache(memoryCapacity: 24 * 1024 * 1024, diskCapacity: 192 * 1024 * 1024, diskPath: "tvbox-images")
        session = URLSession(configuration: config)
    }

    func cached(_ url: String) -> UIImage? {
        cache.object(forKey: url as NSString)
    }

    func load(_ url: String) async -> UIImage? {
        if let hit = cached(url) { return hit }
        guard let link = HTTP.makeURL(url) else { return nil }
        do {
            let (data, response) = try await session.data(from: link)
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) { return nil }
            guard let image = ImageCache.downsample(data: data, maxPixel: 720) else { return nil }
            let cost = Int(image.size.width * image.scale * image.size.height * image.scale * 4)
            cache.setObject(image, forKey: url as NSString, cost: cost)
            return image
        } catch {
            return nil
        }
    }

    /// 用 ImageIO 直接生成缩略图，避免整张原图解码进内存。
    static func downsample(data: Data, maxPixel: CGFloat) -> UIImage? {
        let sourceOptions: [CFString: Any] = [kCGImageSourceShouldCache: false]
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions as CFDictionary) else {
            return UIImage(data: data)
        }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel
        ]
        if let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) {
            return UIImage(cgImage: cgImage)
        }
        return UIImage(data: data)
    }

    func removeAll() {
        cache.removeAllObjects()
    }
}

struct RemoteImage: View {
    let url: String
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder
            }
        }
        .task(id: url) { await loadImage() }
    }

    @MainActor
    private func loadImage() async {
        guard !url.isEmpty, url.lowercased().hasPrefix("http"), HTTP.makeURL(url) != nil else {
            image = nil
            return
        }
        if let hit = ImageCache.shared.cached(url) {
            image = hit
            return
        }
        let loaded = await ImageCache.shared.load(url)
        if Task.isCancelled { return }
        if let loaded = loaded {
            withAnimation(.easeOut(duration: 0.18)) { image = loaded }
        }
    }

    private var placeholder: some View {
        ZStack {
            Palette.cardHi
            Image(systemName: "film").font(.title3).foregroundColor(Palette.tertiary)
        }
    }
}

struct PosterCard: View {
    let vod: Vod

    var body: some View {
        VStack(alignment: .center, spacing: 6) {
            Color.clear
                .aspectRatio(2.0 / 3.0, contentMode: .fit)
                .overlay(RemoteImage(url: vod.pic))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(alignment: .topLeading) {
                    if let rating = ratingOf(vod.remarks) {
                        Text(rating)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.white.opacity(0.92)))
                            .padding(6)
                    }
                }
                .overlay(alignment: .bottomLeading) {
                    if ratingOf(vod.remarks) == nil, !vod.remarks.isEmpty {
                        Text(vod.remarks)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.black.opacity(0.55)))
                            .padding(6)
                    }
                }
            Text(vod.name)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Palette.text)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
    }
}

struct Chip: View {
    let title: String
    var selected: Bool = false

    var body: some View {
        Text(title)
            .font(.system(size: 14, weight: selected ? .semibold : .regular))
            .lineLimit(1)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .foregroundColor(selected ? .white : Palette.text)
            .background(Capsule().fill(selected ? Palette.accent : Palette.card))
            .overlay(Capsule().strokeBorder(selected ? Color.clear : Palette.stroke.opacity(0.7), lineWidth: 0.8))
    }
}

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 20, weight: .bold))
            .foregroundColor(Palette.text)
    }
}

typealias SectionTitle = SectionHeader

struct NoteView: View {
    let icon: String
    let title: String
    var message: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().fill(Palette.cardHi).frame(width: 72, height: 72)
                Image(systemName: icon)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundColor(Palette.secondary)
            }
            Text(title)
                .font(.headline)
                .foregroundColor(Palette.text)
            if let message = message, !message.isEmpty {
                Text(message)
                    .font(.footnote)
                    .foregroundColor(Palette.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Palette.accent))
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 28)
    }
}

struct SiteTile: View {
    let site: Site

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Circle()
                    .fill(site.isPlayable ? Palette.accent : Palette.tertiary.opacity(0.6))
                    .frame(width: 6, height: 6)
                Text(site.name)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(site.isPlayable ? Palette.text : Palette.secondary)
                    .lineLimit(1)
            }
            Text(subtitle)
                .font(.system(size: 10))
                .foregroundColor(Palette.tertiary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background { LiquidGlassSurface(shape: RoundedRectangle(cornerRadius: 14, style: .continuous), strong: false) }
    }

    private var subtitle: String {
        switch site.kind {
        case .cms:
            return "采集接口"
        case .js:
            return "JS 引擎"
        case .py:
            return "Python 蜘蛛"
        case .xbpq:
            return "XBPQ 规则"
        case .unsupported(let reason):
            return reason
        }
    }
}

struct StatBox: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(Palette.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Palette.cardHi.opacity(0.7)))
    }
}

struct SegmentedPill: View {
    let items: [String]
    @Binding var selection: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(items.enumerated()), id: \.offset) { entry in
                Button {
                    guard selection != entry.offset else { return }
                    Haptics.select()
                    withAnimation(.easeOut(duration: 0.18)) { selection = entry.offset }
                } label: {
                    Text(entry.element)
                        .font(.system(size: 15, weight: selection == entry.offset ? .semibold : .regular))
                        .foregroundColor(selection == entry.offset ? Palette.text : Palette.secondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(segmentBackground(entry.offset))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background { LiquidGlassSurface(shape: Capsule(), strong: false) }
    }

    @ViewBuilder
    private func segmentBackground(_ index: Int) -> some View {
        if selection == index {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.92), Color.white.opacity(0.62)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    Capsule().strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.95), Color.white.opacity(0.30)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.9
                    )
                )
                .shadow(color: Color.black.opacity(0.16), radius: 6, y: 2)
        } else {
            Color.clear
        }
    }
}

/// 详情页的圆形图标操作按钮（图标 + 文字）
struct CircleActionButton: View {
    let icon: String
    let title: String
    var active: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(active ? Palette.accent : Palette.text)
                    .frame(width: 44, height: 44)
                    .background { LiquidGlassSurface(shape: Circle(), strong: false) }
                    .overlay(Circle().strokeBorder(Palette.stroke.opacity(0.7), lineWidth: 0.8))
                    .shadow(color: Color.black.opacity(0.06), radius: 6, y: 2)
                Text(title)
                    .font(.system(size: 11))
                    .foregroundColor(active ? Palette.accent : Palette.secondary)
            }
        }
        .buttonStyle(PressScaleButtonStyle(scale: 0.92))
    }
}

// MARK: - 底部悬浮导航（iOS 液态玻璃胶囊：首页 / 记录 / 设置；直播入口在首页顶栏圆形按钮）

enum AppTab: String, CaseIterable, Identifiable {
    case home, records, settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "首页"
        case .records: return "记录"
        case .settings: return "设置"
        }
    }

    func icon(selected: Bool) -> String {
        switch self {
        case .home: return selected ? "house.fill" : "house"
        case .records: return selected ? "bookmark.fill" : "bookmark"
        case .settings: return selected ? "gearshape.fill" : "gearshape"
        }
    }
}

/// iOS 液态玻璃风格底部页签栏（参照 iOS 26 文件 App 的底部栏）：
/// 半透明深色 / 浅色胶囊 + 细描边；选中页签是一枚浮起的玻璃「透镜」胶囊（深色下为更深的暗底、浅色下为白色玻璃片），
/// 图标与文字使用强调色；长按任意页签时胶囊会以液态动画滑到该页签并放大图标 + 震动反馈，松手即切换到该页签。
/// 滚动联动：向下滚动收起底部导航为小胶囊，向上滚回或回到顶部时展开（参考 X / iOS 26 悬浮收缩底部栏）。
private struct NavCollapseOnScrollModifier: ViewModifier {
    @Binding var collapsed: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top
            } action: { oldValue, newValue in
                handle(old: oldValue, new: newValue)
            }
        } else {
            content
        }
    }

    private func handle(old: CGFloat, new: CGFloat) {
        let delta = new - old
        if new <= 24 {
            set(false)
            return
        }
        if delta > 6, new > 48 {
            set(true)
        } else if delta < -6 {
            set(false)
        }
    }

    private func set(_ value: Bool) {
        guard collapsed != value else { return }
        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
            collapsed = value
        }
    }
}

extension View {
    /// 纵向 ScrollView 挂上后，向下滚动自动收起底部液态导航，向上滚动 / 回到顶部自动展开。
    func tracksNavCollapse(_ collapsed: Binding<Bool>) -> some View {
        modifier(NavCollapseOnScrollModifier(collapsed: collapsed))
    }
}

struct FloatingNavBar: View {
    let current: AppTab
    /// 收起态：只保留当前页签图标的小胶囊（点击或向上滚动时展开）
    var collapsed: Bool = false
    var onExpand: (() -> Void)? = nil
    let onSelect: (AppTab) -> Void
    @Environment(\.colorScheme) private var colorScheme
    @Namespace private var selectionNamespace
    @State private var pressedTab: AppTab?
    @State private var longPressedTab: AppTab?
    @State private var sweepPhase: CGFloat = -0.3

    /// 液态玻璃选中胶囊所在页签：长按另一页签时胶囊先滑过去，松开再真正切换
    private var pillTab: AppTab { longPressedTab ?? current }

    var body: some View {
        let dark = colorScheme == .dark
        ZStack {
            expandedBar(dark: dark)
                .opacity(collapsed ? 0 : 1)
                .scaleEffect(collapsed ? 0.86 : 1)
                .allowsHitTesting(!collapsed)
            collapsedPill()
                .opacity(collapsed ? 1 : 0)
                .scaleEffect(collapsed ? 1 : 0.55)
                .allowsHitTesting(collapsed)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 64)
        .animation(.spring(response: 0.36, dampingFraction: 0.80), value: collapsed)
    }

    private func expandedBar(dark: Bool) -> some View {
        glassShell {
            HStack(spacing: 0) {
                ForEach(AppTab.allCases) { tab in
                    tabItem(tab, dark: dark)
                }
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 6)
            .frame(height: 64)
        }
        .overlay {
            // 液态高光扫光：切换 / 长按页签时从左到右掠过一条镜面反光
            GeometryReader { proxy in
                LinearGradient(
                    colors: [
                        Color.clear,
                        Color.white.opacity(dark ? 0.18 : 0.55),
                        Color.white.opacity(dark ? 0.06 : 0.25),
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: 150)
                .blur(radius: 4)
                .offset(x: sweepPhase * (proxy.size.width + 150) - 150)
                .allowsHitTesting(false)
            }
            .clipShape(Capsule())
            .allowsHitTesting(false)
        }
    }

    private func collapsedPill() -> some View {
        let tab = pillTab
        return glassShell {
            Button {
                Haptics.tap()
                onExpand?()
            } label: {
                Image(systemName: tab.icon(selected: true))
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Palette.accent)
                    .frame(width: 58, height: 56)
                    .contentShape(Capsule())
            }
            .buttonStyle(PressScaleButtonStyle(scale: 0.92))
            .accessibilityLabel("\(tab.title)，展开底部导航")
        }
    }

    private func glassShell<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        let dark = colorScheme == .dark
        return content()
            .background {
                LiquidGlassSurface(shape: Capsule(), strong: true)
            }
            .overlay(
                // 液态折射内圈：上缘冷白高光 + 下缘微弱反光
                Capsule()
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(dark ? 0.30 : 0.85),
                                Color.clear,
                                Color.white.opacity(dark ? 0.10 : 0.40)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.9
                    )
                    .allowsHitTesting(false)
            )
    }

    private func tabItem(_ tab: AppTab, dark: Bool) -> some View {
        let selected = current == tab
        let pressed = pressedTab == tab
        let longPress = longPressedTab == tab
        let pillHere = pillTab == tab
        let tint: Color = pillHere
            ? Palette.accent
            : (dark ? Color.white.opacity(0.88) : Palette.secondary)
        return VStack(spacing: 3) {
            Image(systemName: tab.icon(selected: pillHere))
                .font(.system(size: 19, weight: selected ? .semibold : .medium))
                .frame(height: 22)
                .scaleEffect(longPress ? 1.24 : (pressed ? 1.10 : (selected ? 1.04 : 1.0)))
            Text(tab.title)
                .font(.system(size: 10, weight: selected ? .semibold : .medium))
        }
        .foregroundColor(tint)
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .background {
            if pillHere {
                // 液态玻璃「透镜」选中胶囊：透明玻璃底 + 强调色透光 + 镜面反光 + 强描边
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Capsule().fill(
                            LinearGradient(
                                colors: dark
                                    ? [Palette.accent.opacity(0.38), Palette.accent.opacity(0.16)]
                                    : [Palette.accent.opacity(0.20), Palette.accent.opacity(0.08)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    )
                    .overlay(
                        Capsule().fill(
                            LinearGradient(
                                stops: [
                                    .init(color: Color.white.opacity(dark ? 0.26 : 0.70), location: 0.0),
                                    .init(color: Color.white.opacity(0.0), location: 0.50)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    )
                    .overlay(
                        Capsule().strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(dark ? 0.62 : 0.98),
                                    Palette.accent.opacity(dark ? 0.55 : 0.40),
                                    Color.white.opacity(dark ? 0.22 : 0.65)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.1
                        )
                    )
                    .shadow(color: Color.black.opacity(dark ? 0.40 : 0.14), radius: 7, y: 3)
                    .shadow(color: Palette.accent.opacity(dark ? 0.45 : 0.28), radius: 14, y: 2)
                    .matchedGeometryEffect(id: "liquidTabPill", in: selectionNamespace)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
            }
        }
        .scaleEffect(longPress ? 1.07 : (pressed ? 0.95 : 1.0))
        .animation(.spring(response: 0.30, dampingFraction: 0.72), value: longPress)
        .animation(.easeOut(duration: 0.12), value: pressed)
        .contentShape(Rectangle())
        .onTapGesture {
            select(tab)
        }
        .onLongPressGesture(minimumDuration: 0.28, maximumDistance: 28) {
            if longPressedTab != tab {
                Haptics.rigid()
                withAnimation(.spring(response: 0.30, dampingFraction: 0.70)) {
                    longPressedTab = tab
                }
                triggerSweep()
            }
        } onPressingChanged: { pressing in
            if pressing {
                pressedTab = tab
            } else {
                let wasLong = longPressedTab == tab
                withAnimation(.spring(response: 0.32, dampingFraction: 0.76)) {
                    pressedTab = nil
                    longPressedTab = nil
                }
                if wasLong {
                    select(tab)
                }
            }
        }
        .accessibilityLabel(tab.title)
    }

    private func select(_ tab: AppTab) {
        guard tab != current else { return }
        Haptics.select()
        onSelect(tab)
        triggerSweep()
    }

    private func triggerSweep() {
        sweepPhase = -0.35
        withAnimation(.easeInOut(duration: 0.55)) {
            sweepPhase = 1.15
        }
    }
}

// MARK: - 深色页面通用组件（详情页 / 播放器）

/// 深色详情页、播放器选集共用的剧集方块（两行文字居中，暗色半透明底）。
struct EpisodeTile: View {
    let title: String
    var highlighted: Bool = false

    var body: some View {
        Text(title)
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(highlighted ? .white : Color.white.opacity(0.92))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.78)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background {
                let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
                shape
                    .fill(.ultraThinMaterial)
                    .overlay(
                        shape.fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(highlighted ? 0.18 : 0.07),
                                    Color.white.opacity(highlighted ? 0.05 : 0.015)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    )
                    .overlay(
                        shape.strokeBorder(
                            highlighted ? AnyShapeStyle(Palette.accent) : AnyShapeStyle(
                                LinearGradient(colors: [Color.white.opacity(0.38), Color.white.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            ),
                            lineWidth: highlighted ? 1.4 : 0.9
                        )
                    )
            }
    }
}
