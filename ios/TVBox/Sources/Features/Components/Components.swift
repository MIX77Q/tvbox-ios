import SwiftUI
import UIKit

// MARK: - 调色板（浅色为主、随系统深浅色自适应）

enum Palette {
    /// 半透明底色：让根容器的 `AppBackdrop` 渐变光斑透上来，页面整体呈现玻璃质感
    static let bg = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: 0x0B0D14).withAlphaComponent(0.62)
            : UIColor(hex: 0xF3F5FA).withAlphaComponent(0.58)
    })
    /// 卡片 / 胶囊的玻璃填充色（半透明，叠加在材质或背景上）
    static let card = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: 0x1B1E25).withAlphaComponent(0.55)
            : UIColor(hex: 0xFFFFFF).withAlphaComponent(0.58)
    })
    static let cardHi = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: 0x272B33).withAlphaComponent(0.72)
            : UIColor(hex: 0xE8EBF1).withAlphaComponent(0.62)
    })
    static let text = Color.adaptive(light: 0x14161B, dark: 0xF3F4F6)
    static let secondary = Color.adaptive(light: 0x6B7280, dark: 0x9BA3AF)
    static let tertiary = Color.adaptive(light: 0x9CA3AF, dark: 0x6B7280)
    static let danger = Color.adaptive(light: 0xE5484D, dark: 0xFF6369)
    static var accent: Color { Color(hex: AppSettings.storedAccentHex) }
    static let stroke = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: 0xFFFFFF).withAlphaComponent(0.14)
            : UIColor(hex: 0xFFFFFF).withAlphaComponent(0.55)
    })
}

/// 全 App 背景：柔和渐变 + 几团模糊光斑，给 `.ultraThinMaterial` 玻璃卡片提供可感知的透光层次。
struct AppBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            LinearGradient(
                colors: colorScheme == .dark
                    ? [Color(hex: 0x080A12), Color(hex: 0x10131F), Color(hex: 0x0A0C14)]
                    : [Color(hex: 0xEDF2FC), Color(hex: 0xF7F3FB), Color(hex: 0xEEF7F6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color(hex: 0x5B8CFF).opacity(colorScheme == .dark ? 0.34 : 0.42))
                .frame(width: 360, height: 360)
                .blur(radius: 70)
                .offset(x: -130, y: -280)
            Circle()
                .fill(Color(hex: 0xA472FF).opacity(colorScheme == .dark ? 0.30 : 0.36))
                .frame(width: 330, height: 330)
                .blur(radius: 80)
                .offset(x: 150, y: 30)
            Circle()
                .fill(Color(hex: 0x3ED6C4).opacity(colorScheme == .dark ? 0.22 : 0.30))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: -70, y: 340)
        }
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

/// 玻璃质感卡片修饰器：材质模糊 + 高光渐变 + 细描边 + 柔和投影
struct GlassCardModifier: ViewModifier {
    var radius: CGFloat = 20
    var strong: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .background {
                shape
                    .fill(.ultraThinMaterial)
                    .overlay(
                        shape.fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(colorScheme == .dark ? 0.10 : (strong ? 0.42 : 0.34)),
                                    Color.white.opacity(colorScheme == .dark ? 0.02 : 0.06)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    )
                    .overlay(
                        shape.strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(colorScheme == .dark ? 0.30 : 0.85),
                                    Color.white.opacity(colorScheme == .dark ? 0.06 : 0.18)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                    )
                    .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.34 : 0.10), radius: 14, y: 6)
            }
    }
}

/// 浅色玻璃胶囊 / 卡片样式
extension View {
    func glassCapsule() -> some View {
        self
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(
                Capsule().strokeBorder(
                    LinearGradient(colors: [Color.white.opacity(0.75), Color.white.opacity(0.20)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 0.9
                )
            )
            .shadow(color: Color.black.opacity(0.12), radius: 12, y: 4)
    }

    func cardStyle(radius: CGFloat = 20) -> some View {
        modifier(GlassCardModifier(radius: radius))
    }
}

struct GlassCircleButton: View {
    let systemName: String
    var size: CGFloat = 44
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Palette.text)
                .frame(width: size, height: size)
                .glassCapsule()
        }
        .buttonStyle(.plain)
    }
}

struct RemoteImage: View {
    let url: String

    var body: some View {
        if !url.isEmpty, url.lowercased().hasPrefix("http"), let link = HTTP.makeURL(url) {
            AsyncImage(url: link) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure:
                    placeholder
                default:
                    placeholder
                }
            }
        } else {
            placeholder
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
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Palette.card))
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
                    withAnimation(.easeInOut(duration: 0.2)) { selection = entry.offset }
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
        .background(Capsule().fill(Palette.cardHi))
    }

    @ViewBuilder
    private func segmentBackground(_ index: Int) -> some View {
        if selection == index {
            Capsule().fill(Palette.card).shadow(color: Color.black.opacity(0.08), radius: 4, y: 1)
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
                    .background(Circle().fill(Palette.card))
                    .overlay(Circle().strokeBorder(Palette.stroke.opacity(0.7), lineWidth: 0.8))
                    .shadow(color: Color.black.opacity(0.06), radius: 6, y: 2)
                Text(title)
                    .font(.system(size: 11))
                    .foregroundColor(active ? Palette.accent : Palette.secondary)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 底部悬浮导航

enum AppTab: String, CaseIterable, Identifiable {
    case home, records, following, settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "首页"
        case .records: return "记录"
        case .following: return "追剧"
        case .settings: return "设置"
        }
    }

    func icon(selected: Bool) -> String {
        switch self {
        case .home: return selected ? "house.fill" : "house"
        case .records: return selected ? "bookmark.fill" : "bookmark"
        case .following: return "calendar.badge.clock"
        case .settings: return selected ? "gearshape.fill" : "gearshape"
        }
    }
}

struct FloatingNavBar: View {
    let current: AppTab
    var liveActive: Bool = false
    let onSelect: (AppTab) -> Void
    let onLive: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                tabButton(tab)
                if tab == .records {
                    liveButton
                }
            }
        }
        .padding(.horizontal, 6)
        .frame(height: 64)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(
            Capsule().strokeBorder(
                LinearGradient(colors: [Color.white.opacity(0.85), Color.white.opacity(0.20), Color.white.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing),
                lineWidth: 1
            )
        )
        .overlay(
            Capsule()
                .fill(LinearGradient(colors: [Color.white.opacity(0.16), Color.clear], startPoint: .top, endPoint: .center))
                .allowsHitTesting(false)
        )
        .shadow(color: Color.black.opacity(0.16), radius: 18, y: 8)
        .shadow(color: Palette.accent.opacity(0.10), radius: 22, y: 4)
    }

    private func tabButton(_ tab: AppTab) -> some View {
        Button {
            onSelect(tab)
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.icon(selected: current == tab))
                    .font(.system(size: 19, weight: .medium))
                Text(tab.title)
                    .font(.system(size: 10, weight: current == tab ? .semibold : .regular))
            }
            .foregroundColor(current == tab ? Palette.accent : Palette.secondary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var liveButton: some View {
        Button(action: onLive) {
            VStack(spacing: 4) {
                Image(systemName: "play.tv")
                    .font(.system(size: 19, weight: .medium))
                Text("直播")
                    .font(.system(size: 10))
            }
            .foregroundColor(liveActive ? Palette.accent : Palette.secondary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
