import SwiftUI
import AVKit

struct PlayRequest: Identifiable {
    let id = UUID()
    let url: String
    let title: String
    let episodeName: String
    let configID: UUID
    let siteKey: String
    let siteName: String
    let vodID: String
    let vodName: String
    let pic: String
    let sourceIndex: Int
    let episodeIndex: Int
    var resumeFrom: Double? = nil
    var saveHistory: Bool = true
    var headers: [String: String] = [:]
}

struct WebRequest: Identifiable {
    let id = UUID()
    let url: String
    let title: String
}

struct PlayerView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let request: PlayRequest

    @State private var player = AVPlayer()
    @State private var loading = true
    @State private var errorText: String?
    @State private var started = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VideoPlayer(player: player)
                .ignoresSafeArea()

            if loading, errorText == nil {
                ProgressView()
                    .scaleEffect(1.4)
                    .tint(.white)
            }

            if let errorText = errorText {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 38))
                        .foregroundColor(.orange)
                    Text("无法播放")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(errorText)
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.72))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                    Button("关闭") { dismiss() }
                        .buttonStyle(.borderedProminent)
                        .tint(Palette.accent)
                }
            }
        }
        .overlay(alignment: .topLeading) {
            HStack(spacing: 8) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Color.black.opacity(0.55))
                        .clipShape(Circle())
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(request.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(request.episodeName)
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.75))
                        .lineLimit(1)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.45))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
        }
        .statusBarHidden()
        .preferredColorScheme(.dark)
        .onAppear {
            if !started {
                started = true
                startPlayback()
            }
        }
        .onDisappear {
            finishPlayback()
        }
    }

    @MainActor
    private func startPlayback() {
        guard let url = HTTP.makeURL(request.url) else {
            errorText = "无效的播放地址"
            loading = false
            return
        }
        let asset: AVURLAsset
        if request.headers.isEmpty {
            asset = AVURLAsset(url: url)
        } else {
            // Python 蜘蛛常要求 Referer / User-Agent；AVURLAsset 通过该选项附带请求头
            asset = AVURLAsset(url: url, options: ["AVURLAssetHTTPHeaderFieldsKey": request.headers])
        }
        let item = AVPlayerItem(asset: asset)
        player.replaceCurrentItem(with: item)
        player.play()

        Task { @MainActor in
            for _ in 0..<80 {
                if Task.isCancelled { return }
                if item.status == .readyToPlay {
                    loading = false
                    if let resume = request.resumeFrom, resume > 5 {
                        let duration = item.duration.seconds
                        if duration.isFinite, resume < duration - 10 {
                            await player.seek(to: CMTime(seconds: resume, preferredTimescale: 600))
                        }
                    }
                    return
                }
                if item.status == .failed {
                    loading = false
                    errorText = item.error?.localizedDescription ?? "播放失败（格式不支持或地址已失效）"
                    return
                }
                try? await Task.sleep(nanoseconds: 250_000_000)
            }
            if item.status != .readyToPlay {
                loading = false
                errorText = "加载超时，地址可能已失效或格式不受支持"
            }
        }
    }

    @MainActor
    private func finishPlayback() {
        let position = player.currentTime().seconds
        let duration = player.currentItem?.duration.seconds ?? 0
        player.pause()
        player.replaceCurrentItem(with: nil)
        guard request.saveHistory else { return }
        guard position.isFinite, position > 0 else { return }
        let item = HistoryItem(
            id: store.favoriteID(configID: request.configID, siteKey: request.siteKey, vodID: request.vodID),
            configID: request.configID,
            siteKey: request.siteKey,
            siteName: request.siteName,
            vodID: request.vodID,
            name: request.vodName,
            pic: request.pic,
            episodeName: request.episodeName,
            sourceIndex: request.sourceIndex,
            episodeIndex: request.episodeIndex,
            url: request.url,
            position: position,
            duration: duration.isFinite ? duration : 0,
            date: Date()
        )
        store.recordHistory(item)
    }
}
