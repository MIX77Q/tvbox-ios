import SwiftUI
import UIKit

/// 外观与偏好设置（UserDefaults 持久化）。
@MainActor
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    enum Appearance: String, CaseIterable, Identifiable {
        case system, light, dark
        var id: String { rawValue }
        var label: String {
            switch self {
            case .system: return "跟随系统"
            case .light: return "浅色"
            case .dark: return "深色"
            }
        }
        var colorScheme: ColorScheme? {
            switch self {
            case .system: return nil
            case .light: return .light
            case .dark: return .dark
            }
        }
    }

    enum AccentChoice: String, CaseIterable, Identifiable {
        case blue, orange, green, purple, teal, pink
        var id: String { rawValue }
        var label: String {
            switch self {
            case .blue: return "晴空蓝"
            case .orange: return "暖阳橙"
            case .green: return "松石绿"
            case .purple: return "暮山紫"
            case .teal: return "湖水青"
            case .pink: return "樱粉"
            }
        }
        var hex: UInt32 {
            switch self {
            case .blue: return 0x0A84FF
            case .orange: return 0xF08A24
            case .green: return 0x2BA36B
            case .purple: return 0x7C5CFF
            case .teal: return 0x0FA5B5
            case .pink: return 0xE8598B
            }
        }
    }

    enum StartTab: String, CaseIterable, Identifiable {
        case home, records, settings
        var id: String { rawValue }
        var label: String {
            switch self {
            case .home: return "首页"
            case .records: return "记录"
            case .settings: return "设置"
            }
        }
    }

    @Published var appearance: Appearance {
        didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) }
    }
    @Published var accent: AccentChoice {
        didSet { defaults.set(accent.rawValue, forKey: Keys.accent) }
    }
    @Published var startTab: StartTab {
        didSet { defaults.set(startTab.rawValue, forKey: Keys.startTab) }
    }
    @Published var collectColumns: Int {
        didSet { defaults.set(collectColumns, forKey: Keys.collectColumns) }
    }

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let appearance = "ui.appearance"
        static let accent = "ui.accent"
        static let startTab = "ui.startTab"
        static let collectColumns = "ui.collectColumns"
    }

    private init() {
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        accent = AccentChoice(rawValue: defaults.string(forKey: Keys.accent) ?? "") ?? .blue
        let savedTab = defaults.string(forKey: Keys.startTab) ?? ""
        // 旧版本把「追剧」作为底部页签，v2.0.0 起追剧并入记录页，旧的 following 迁移到 records
        startTab = savedTab == "following" ? .records : (StartTab(rawValue: savedTab) ?? .home)
        let cols = defaults.integer(forKey: Keys.collectColumns)
        collectColumns = (cols == 2 || cols == 3) ? cols : 3
    }

    /// 供静态调色板读取当前主题色（不观察变化，由 RootView 的 id 刷新兜底）。
    /// 标成 nonisolated：`Palette.accent` 是全局静态属性，在非主线程上下文也会被求值。
    nonisolated static var storedAccentHex: UInt32 {
        switch UserDefaults.standard.string(forKey: "ui.accent") ?? "" {
        case "orange": return 0xF08A24
        case "green": return 0x2BA36B
        case "purple": return 0x7C5CFF
        case "teal": return 0x0FA5B5
        case "pink": return 0xE8598B
        default: return 0x0A84FF
        }
    }
}

// MARK: - 颜色工具

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255.0,
            green: CGFloat((hex >> 8) & 0xFF) / 255.0,
            blue: CGFloat(hex & 0xFF) / 255.0,
            alpha: 1.0
        )
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }

    /// 随系统深浅色自动切换的颜色。
    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}
