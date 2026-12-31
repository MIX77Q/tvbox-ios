import SwiftUI

func weekdayLabel(_ day: Int) -> String {
    switch day {
    case 1: return "一"
    case 2: return "二"
    case 3: return "三"
    case 4: return "四"
    case 5: return "五"
    case 6: return "六"
    case 7: return "日"
    default: return ""
    }
}

func weekdayLabels(_ days: [Int]) -> String {
    let names = days.sorted().map { weekdayLabel($0) }.filter { !$0.isEmpty }
    if names.count == 7 { return "每天" }
    return "周" + names.joined(separator: "、")
}

/// 追剧面板（可嵌入）：按「本周 / 星期」筛选，展示更新排期与观看进度。
/// v2.0.0 起底部不再保留「追剧」页签，追剧作为「记录」页的第三个分段展示；`FollowingView` 仅作为独立探针页保留。
struct FollowingPanel: View {
    @EnvironmentObject private var store: AppStore
    var onOpenSettings: () -> Void = {}
    var navCollapsed: Binding<Bool> = .constant(false)
    var onOpen: (Route) -> Void = { _ in }

    @State private var selectedDay: Int? = nil
    @State private var editMode = false
    @State private var selected: Set<String> = []
    @State private var alertState: AlertState?

    private var dayCounts: [Int: Int] {
        var counts: [Int: Int] = [:]
        for item in store.follows {
            for day in item.updateDays {
                counts[day, default: 0] += 1
            }
        }
        return counts
    }

    private var visibleFollows: [FollowItem] {
        if let day = selectedDay {
            return store.follows
                .filter { $0.updateDays.contains(day) }
                .sorted { lhs, rhs in
                    if lhs.updateHour != rhs.updateHour { return lhs.updateHour < rhs.updateHour }
                    return lhs.addedAt > rhs.addedAt
                }
        }
        return store.follows.sorted { $0.addedAt > $1.addedAt }
    }

    var body: some View {
        VStack(spacing: 0) {
            if !store.follows.isEmpty {
                filterBar
            }
            content
        }
        .alert(item: $alertState) { item in
            if let confirmTitle = item.confirmTitle, let action = item.action {
                return Alert(
                    title: Text(item.title),
                    message: Text(item.message),
                    primaryButton: .destructive(Text(confirmTitle)) { action() },
                    secondaryButton: .cancel(Text("取消"))
                )
            }
            return Alert(title: Text(item.title), message: Text(item.message), dismissButton: .default(Text("好")))
        }
        .onChange(of: store.follows.count) { _ in
            let ids = Set(store.follows.map { $0.id })
            selected = selected.intersection(ids)
            if store.follows.isEmpty {
                editMode = false
                selectedDay = nil
            }
        }
    }

    // MARK: - 星期筛选 + 编辑 / 清空

    private var filterBar: some View {
        HStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button {
                        selectedDay = nil
                        Haptics.select()
                    } label: {
                        dayChip(title: "本周", active: selectedDay == nil, count: nil)
                    }
                    .buttonStyle(PressScaleButtonStyle(scale: 0.94))
                    ForEach(1...7, id: \.self) { day in
                        Button {
                            selectedDay = (selectedDay == day) ? nil : day
                            Haptics.select()
                        } label: {
                            dayChip(title: "周\(weekdayLabel(day))", active: selectedDay == day, count: dayCounts[day] ?? 0)
                        }
                        .buttonStyle(PressScaleButtonStyle(scale: 0.94))
                    }
                }
                .padding(.vertical, 4)
            }
            GlassCircleButton(systemName: editMode ? "checkmark" : "pencil", size: 36) {
                editMode.toggle()
                if !editMode { selected = [] }
            }
            GlassCircleButton(systemName: "trash", size: 36) {
                requestDelete()
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 2)
    }

    private func dayChip(title: String, active: Bool, count: Int?) -> some View {
        HStack(spacing: 4) {
            Text(title)
                .font(.system(size: 14, weight: active ? .semibold : .regular))
            if let count = count, count > 0 {
                Text("\(count)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(active ? .white : Palette.accent)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .background(Capsule().fill(active ? Color.white.opacity(0.25) : Palette.accent.opacity(0.14)))
            }
        }
        .foregroundColor(active ? .white : Palette.text)
        .padding(.horizontal, 12)
        .frame(height: 34)
        .background(Capsule().fill(active ? Palette.accent : Palette.card))
        .overlay(Capsule().strokeBorder(active ? Color.clear : Palette.stroke.opacity(0.6), lineWidth: 0.8))
    }

    // MARK: - 内容

    @ViewBuilder
    private var content: some View {
        if store.follows.isEmpty {
            let noConfig = store.activeEntry == nil
            let actionTitle: String? = noConfig ? "去设置" : nil
            let action: (() -> Void)? = noConfig ? { onOpenSettings() } : nil
            NoteView(
                icon: "calendar.badge.clock",
                title: "还没有追剧",
                message: "在影片详情页点「追剧」，设置更新星期与时间，这里会按排期整理你的追剧清单",
                actionTitle: actionTitle,
                action: action
            )
        } else if visibleFollows.isEmpty {
            NoteView(
                icon: "calendar",
                title: "这一天没有更新",
                message: "换个星期看看，或回到「本周」查看全部追剧",
                actionTitle: "回到本周",
                action: { selectedDay = nil }
            )
        } else {
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 12) {
                    Text(sectionText)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Palette.secondary)
                        .padding(.horizontal, 4)
                    ForEach(visibleFollows) { item in
                        followCard(item)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .tracksNavCollapse(navCollapsed)
        }
    }

    private var sectionText: String {
        if let day = selectedDay {
            return "周\(weekdayLabel(day))更新 · \(visibleFollows.count) 部"
        }
        return "全部追剧 · \(visibleFollows.count) 部"
    }

    private func followCard(_ item: FollowItem) -> some View {
        let isSelected = selected.contains(item.id)
        let history = store.historyItem(configID: item.configID, siteKey: item.siteKey, vodID: item.vodID)
        let pct = history.map { progressPercent(position: $0.position, duration: $0.duration) } ?? 0
        return HStack(spacing: 12) {
            Color.clear
                .frame(width: 62, height: 88)
                .overlay(RemoteImage(url: item.pic))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            if editMode {
                Button {
                    toggleSelection(item.id)
                } label: {
                    HStack {
                        followInfo(item, history: history, pct: pct)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(isSelected ? Palette.accent : Palette.tertiary)
            } else {
                Button {
                    openDetail(item)
                } label: {
                    HStack {
                        followInfo(item, history: history, pct: pct)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Palette.tertiary)
            }
        }
        .padding(12)
        .cardStyle(radius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(editMode && isSelected ? Palette.accent : Color.clear, lineWidth: 2)
        )
    }

    private func followInfo(_ item: FollowItem, history: HistoryItem?, pct: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(item.name)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Palette.text)
                .lineLimit(1)
            Text(scheduleText(item))
                .font(.system(size: 13))
                .foregroundColor(Palette.secondary)
                .lineLimit(1)
            if let history = history {
                HStack(spacing: 8) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Palette.cardHi)
                            Capsule()
                                .fill(Palette.accent)
                                .frame(width: max(4, geo.size.width * CGFloat(max(pct, 3)) / 100))
                        }
                    }
                    .frame(height: 5)
                    Text(pct > 0 ? "\(pct)%" : "已看")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Palette.accent)
                }
                Text("看到\(history.episodeName.isEmpty ? "上次位置" : history.episodeName) · \(relativeTimeText(history.date))")
                    .font(.system(size: 12))
                    .foregroundColor(Palette.tertiary)
                    .lineLimit(1)
            } else {
                Text("还没开始看 · \(item.siteName)")
                    .font(.system(size: 12))
                    .foregroundColor(Palette.tertiary)
                    .lineLimit(1)
            }
        }
    }

    private func scheduleText(_ item: FollowItem) -> String {
        let time = String(format: "%02d:00", item.updateHour)
        if item.updateDays.isEmpty { return "未设置更新排期" }
        return "\(weekdayLabels(item.updateDays)) \(time) 更新"
    }

    // MARK: - 操作

    @MainActor
    private func toggleSelection(_ id: String) {
        if selected.contains(id) {
            selected.remove(id)
        } else {
            selected.insert(id)
        }
    }

    @MainActor
    private func requestDelete() {
        if editMode {
            guard !selected.isEmpty else {
                alertState = AlertState(title: "提示", message: "请先选择要移除的追剧")
                return
            }
            let ids = selected
            alertState = AlertState(
                title: "移除所选追剧",
                message: "将把选中的 \(ids.count) 部从追剧清单里移除，不影响观看记录与收藏。",
                confirmTitle: "移除",
                action: {
                    store.removeFollows(ids: ids)
                    selected = []
                    if store.follows.isEmpty { editMode = false }
                }
            )
        } else {
            alertState = AlertState(
                title: "清空追剧",
                message: "将清空全部 \(store.follows.count) 部追剧，操作不可撤销。",
                confirmTitle: "清空",
                action: {
                    store.clearFollows()
                    editMode = false
                    selected = []
                }
            )
        }
    }

    @MainActor
    private func openDetail(_ item: FollowItem) {
        guard store.config(item.configID) != nil,
              let site = store.site(configID: item.configID, key: item.siteKey),
              site.isPlayable else {
            alertState = AlertState(title: "提示", message: "该追剧所属的配置或站点已不存在，请先到设置里恢复配置源。")
            return
        }
        onOpen(.detail(item.configID, item.siteKey, item.vodID))
    }
}

/// 独立追剧页（仅用于 UI 探针截图 / 兼容旧入口；正常使用时追剧在「记录」页的分段中）。
struct FollowingView: View {
    @EnvironmentObject private var store: AppStore
    var onOpenSettings: () -> Void = {}
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                PageBackground()
                VStack(spacing: 0) {
                    HStack {
                        Text("追剧")
                            .font(.system(size: 34, weight: .heavy, design: .rounded))
                            .foregroundColor(Palette.text)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
                    .padding(.bottom, 4)
                    FollowingPanel(onOpenSettings: onOpenSettings, onOpen: { path.append($0) })
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { RouteDestinationView(route: $0) }
        }
    }
}

// MARK: - 追剧提醒编辑面板

struct FollowEditorSheet: View {
    let name: String
    let followed: Bool
    let onCancel: () -> Void
    let onRemove: () -> Void
    let onSave: ([Int], Int) -> Void

    @State private var days: Set<Int>
    @State private var hour: Int

    private let hours = Array(0...23)

    init(
        name: String,
        initialDays: [Int],
        initialHour: Int,
        followed: Bool,
        onCancel: @escaping () -> Void,
        onRemove: @escaping () -> Void,
        onSave: @escaping ([Int], Int) -> Void
    ) {
        self.name = name
        self.followed = followed
        self.onCancel = onCancel
        self.onRemove = onRemove
        self.onSave = onSave
        _days = State(initialValue: Set(initialDays.filter { $0 >= 1 && $0 <= 7 }))
        _hour = State(initialValue: min(23, max(0, initialHour)))
    }

    var body: some View {
        ZStack {
            PageBackground()
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 10) {
                    Text("追剧 · \(name)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Palette.text)
                        .lineLimit(1)
                    Spacer()
                    Button("取消", action: onCancel)
                        .font(.system(size: 15))
                        .foregroundColor(Palette.secondary)
                        .buttonStyle(.plain)
                }
                .padding(.top, 18)

                VStack(alignment: .leading, spacing: 10) {
                    Text("更新星期")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Palette.secondary)
                    HStack(spacing: 6) {
                        ForEach(1...7, id: \.self) { day in
                            Button {
                                if days.contains(day) {
                                    days.remove(day)
                                } else {
                                    days.insert(day)
                                }
                            } label: {
                                Text(weekdayLabel(day))
                                    .font(.system(size: 14, weight: days.contains(day) ? .bold : .regular))
                                    .foregroundColor(days.contains(day) ? .white : Palette.text)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 40)
                                    .background(Circle().fill(days.contains(day) ? Palette.accent : Palette.card))
                                    .overlay(Circle().strokeBorder(days.contains(day) ? Color.clear : Palette.stroke.opacity(0.6), lineWidth: 0.8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("更新时间")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Palette.secondary)
                    HStack {
                        Text(hourText)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Palette.text)
                        Spacer()
                        Picker("更新时间", selection: $hour) {
                            ForEach(hours, id: \.self) { value in
                                Text(String(format: "%02d:00", value)).tag(value)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(Palette.accent)
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background { LiquidGlassSurface(shape: RoundedRectangle(cornerRadius: 14, style: .continuous), strong: false) }
                }

                HStack(spacing: 10) {
                    if followed {
                        Button(role: .destructive, action: onRemove) {
                            Text("取消追剧")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Palette.danger)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background { LiquidGlassSurface(shape: RoundedRectangle(cornerRadius: 16, style: .continuous), strong: false) }
                        }
                        .buttonStyle(.plain)
                    }
                    Button {
                        onSave(Array(days).sorted(), hour)
                    } label: {
                        Text(followed ? "保存修改" : "加入追剧")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(days.isEmpty ? Palette.tertiary : Palette.accent))
                    }
                    .buttonStyle(.plain)
                    .disabled(days.isEmpty)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
    }

    private var hourText: String {
        if days.isEmpty {
            return "请至少选择一天"
        }
        return "\(weekdayLabels(Array(days))) \(String(format: "%02d:00", hour))"
    }
}
