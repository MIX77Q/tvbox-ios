import SwiftUI
import UIKit

enum Palette {
    static let bg = Color(red: 0.055, green: 0.065, blue: 0.085)
    static let card = Color(red: 0.115, green: 0.13, blue: 0.165)
    static let cardHi = Color(red: 0.17, green: 0.19, blue: 0.24)
    static let accent = Color(red: 0.98, green: 0.62, blue: 0.16)
    static let danger = Color(red: 0.95, green: 0.42, blue: 0.36)
    static let secondary = Color.white.opacity(0.6)
    static let tertiary = Color.white.opacity(0.38)
}

struct AlertMessage: Identifiable {
    let id = UUID()
    let text: String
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
            Color(white: 0.16)
            Image(systemName: "film").font(.title3).foregroundColor(.white.opacity(0.22))
        }
    }
}

struct PosterCard: View {
    let vod: Vod

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Color.clear
                .aspectRatio(2.0 / 3.0, contentMode: .fit)
                .overlay(RemoteImage(url: vod.pic))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(alignment: .bottomTrailing) {
                    if !vod.remarks.isEmpty {
                        Text(vod.remarks)
                            .font(.system(size: 10))
                            .lineLimit(1)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.black.opacity(0.68))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                            .padding(4)
                    }
                }
            Text(vod.name)
                .font(.footnote)
                .foregroundColor(.white)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct Chip: View {
    let title: String
    var selected: Bool = false

    var body: some View {
        Text(title)
            .font(.subheadline)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .foregroundColor(selected ? .black : .white.opacity(0.92))
            .background(selected ? Palette.accent : Palette.card)
            .clipShape(Capsule())
    }
}

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundColor(.white)
    }
}

struct NoteView: View {
    let icon: String
    let title: String
    var message: String? = nil

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(.white.opacity(0.25))
            Text(title)
                .font(.headline)
                .foregroundColor(.white.opacity(0.88))
            if let message = message, !message.isEmpty {
                Text(message)
                    .font(.footnote)
                    .foregroundColor(Palette.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct SiteTile: View {
    let site: Site

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                Circle()
                    .fill(site.isPlayable ? Palette.accent : Color.white.opacity(0.22))
                    .frame(width: 6, height: 6)
                Text(site.name)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(site.isPlayable ? .white : .white.opacity(0.42))
                    .lineLimit(1)
            }
            Text(subtitle)
                .font(.system(size: 10))
                .foregroundColor(Palette.tertiary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 10))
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
                .font(.title3.bold())
                .foregroundColor(color)
            Text(label)
                .font(.caption2)
                .foregroundColor(Palette.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Palette.cardHi.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
