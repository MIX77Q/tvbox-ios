import SwiftUI

struct LiveView: View {
    @EnvironmentObject private var store: AppStore
    var onClose: (() -> Void)? = nil
    @State private var liveIndex = 0
    @State private var channels: [LiveChannel] = []
    @State private var loading = false
    @State private var errorText: String?
    @State private var playerRequest: PlayRequest?

    private var lives: [Live] {
        store.activeConfig?.lives ?? []
    }

    private var loadKey: String {
        let entryID = store.activeEntry?.id.uuidString ?? "none"
        return "\(entryID)-\(liveIndex)-\(lives.count)"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PageBackground()
                Group {
                    if lives.isEmpty {
                        NoteView(icon: "tv", title: "当前配置没有直播源", message: "可在首页「全部站点」里切换配置源，或到「设置 → 配置源与检查」刷新配置后重试", actionTitle: onClose == nil ? nil : "返回", action: onClose)
                    } else {
                        VStack(spacing: 0) {
                            sourceBar
                            content
                        }
                    }
                }
            }
            .navigationTitle("直播")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if let onClose = onClose {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(action: onClose) {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text("返回")
                            }
                            .foregroundColor(Palette.text)
                        }
                    }
                }
            }
            .task(id: loadKey) {
                await loadPlaylist()
            }
            .fullScreenCover(item: $playerRequest) { request in
                PlayerView(request: request)
            }
        }
    }

    // MARK: - 直播源切换

    private var sourceBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(lives.enumerated()), id: \.offset) { entry in
                    Button {
                        liveIndex = entry.offset
                    } label: {
                        Chip(title: entry.element.name, selected: entry.offset == liveIndex)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
    }

    @ViewBuilder
    private var content: some View {
        if loading {
            VStack(spacing: 10) {
                ProgressView().tint(Palette.accent)
                Text("正在加载直播源…").font(.footnote).foregroundColor(Palette.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let errorText = errorText {
            VStack(spacing: 14) {
                NoteView(icon: "antenna.radiowaves.left.and.right.slash", title: "直播源加载失败", message: errorText)
                Button("重试") { Task { await loadPlaylist() } }
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.accent)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if channels.isEmpty {
            NoteView(icon: "tv", title: "没有可播放的频道")
        } else {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    ForEach(Array(grouped.enumerated()), id: \.offset) { entry in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(entry.element.group)
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(Palette.text)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], spacing: 8) {
                                ForEach(entry.element.items) { channel in
                                    Button {
                                        play(channel)
                                    } label: {
                                        Text(channel.name)
                                            .font(.footnote)
                                            .lineLimit(1)
                                            .padding(.vertical, 9)
                                            .padding(.horizontal, 6)
                                            .frame(maxWidth: .infinity)
                                            .background { LiquidGlassSurface(shape: RoundedRectangle(cornerRadius: 12, style: .continuous), strong: false) }
                                            .foregroundColor(Palette.text)
                                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Palette.stroke.opacity(0.6), lineWidth: 0.8))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 4)
                .padding(.bottom, 30)
            }
        }
    }

    private var grouped: [(group: String, items: [LiveChannel])] {
        var order: [String] = []
        var map: [String: [LiveChannel]] = [:]
        for channel in channels {
            if map[channel.group] == nil {
                order.append(channel.group)
                map[channel.group] = []
            }
            map[channel.group, default: []].append(channel)
        }
        return order.map { ($0, map[$0] ?? []) }
    }

    // MARK: - 加载与播放

    @MainActor
    private func loadPlaylist() async {
        guard !lives.isEmpty, let entry = store.activeEntry, let config = store.config(entry.id) else {
            channels = []
            errorText = nil
            return
        }
        if liveIndex >= lives.count || liveIndex < 0 {
            liveIndex = 0
            return
        }
        let live = lives[liveIndex]
        let urlString = resolveURLString(live.url, base: config.sourceURL)
        loading = true
        errorText = nil
        channels = []
        do {
            let text = try await HTTP.fetchText(urlString, timeout: 20)
            channels = LiveParser.parse(text)
            if channels.isEmpty { errorText = "直播源内容为空或格式无法识别（支持 M3U 与 TVBox 文本格式）" }
        } catch {
            errorText = error.localizedDescription
        }
        loading = false
    }

    @MainActor
    private func play(_ channel: LiveChannel) {
        guard let entry = store.activeEntry else { return }
        let liveName = liveIndex < lives.count ? lives[liveIndex].name : "直播"
        playerRequest = PlayRequest(
            url: channel.url,
            title: channel.name,
            episodeName: liveName,
            configID: entry.id,
            siteKey: "live:\(liveName)",
            siteName: "直播",
            vodID: "live:\(liveName):\(channel.name)",
            vodName: channel.name,
            pic: channel.logo,
            sourceIndex: 0,
            episodeIndex: 0,
            resumeFrom: nil,
            saveHistory: false
        )
    }
}
