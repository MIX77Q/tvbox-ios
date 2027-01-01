#!/usr/bin/env python3
"""Rebrand a fresh clone of Pilipala9919/MarcoMovie (iOS subtree) into VBoxTV.

Applies to the upstream tree, in place:
  1. Brand assets  : app icon, transparent logo mark, dark/light horizontal lockups.
  2. App identity  : bundle id, display name, URL schemes, Bonjour service name.
  3. Author-facing : update-check / remote-notice / official-page endpoints, Emby &
     Plex client strings, OAuth completion page copy.
  4. Preset sources: seeds three TVBox config URLs on first launch (AppStateStore).
  5. Build gate    : relax DUO_MIN_SDK so GitHub-hosted Xcode 26.5 SDK can compile.

GPL-3.0 compliance: the upstream LICENSE, NOTICE, THIRD_PARTY_NOTICES.md and every
"Copyright (C) 2026 Pilipala" source header are intentionally LEFT UNTOUCHED — the
license and copyright notices must be preserved when redistributing a modified GPL
work. Only user-visible branding is replaced.

Usage: python3 marco/rebrand.py /path/to/MarcoMovie
"""
from __future__ import annotations

import os
import shutil
import sys

BRAND_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "brand")

PRESET_SOURCES_FUNC = '''
    // MARK: - VBoxTV preloaded TVBox sources (seeded once, first successful launch)

    private static let vboxPreloadedSources: [(url: String, name: String)] = [
        ("https://cdn.jsdelivr.net/gh/zc1230/tvbox-py@main/tvbox.json", "麦田影院 · TVBox 源"),
        ("https://gh-proxy.org/https://raw.githubusercontent.com/niubihu1/tvbox/main/1.json", "EasyTV 综合源"),
        ("https://clun.top/box.json", "Clun 盒子源"),
    ]

    private func seedVBoxTVPreloadedSourcesIfNeeded() {
        guard storage.subscriptions().isEmpty else { return }
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: "vboxtv.didPreloadSources") else { return }
        Task { @MainActor [weak self] in
            var succeeded = 0
            for preset in Self.vboxPreloadedSources {
                guard let self else { return }
                do {
                    _ = try await self.addSubscriptionFromUrl(preset.url, name: preset.name, group: "预置源")
                    succeeded += 1
                } catch {
                    // 首次启动网络可能未就绪；只要有任一成功就不再重试，全部失败则下次冷启动重试。
                }
            }
            if succeeded > 0 {
                UserDefaults.standard.set(true, forKey: "vboxtv.didPreloadSources")
            }
        }
    }
'''


class PatchError(RuntimeError):
    pass


def read(path: str) -> str:
    with open(path, "r", encoding="utf-8") as f:
        return f.read()


def write(path: str, content: str) -> None:
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(content)


def replace_once(content: str, old: str, new: str, path: str) -> str:
    count = content.count(old)
    if count != 1:
        raise PatchError(f"{path}: anchor found {count} times (expected 1): {old[:80]!r}")
    return content.replace(old, new, 1)


def copy_asset(src_name: str, dst_path: str) -> None:
    src = os.path.join(BRAND_DIR, src_name)
    if not os.path.isfile(src):
        raise PatchError(f"missing brand asset: {src}")
    os.makedirs(os.path.dirname(dst_path), exist_ok=True)
    shutil.copyfile(src, dst_path)
    print(f"  asset {src_name} -> {os.path.relpath(dst_path, REPO)}")


REPO = ""


def main() -> None:
    global REPO
    if len(sys.argv) != 2:
        raise SystemExit("usage: rebrand.py <MarcoMovie checkout>")
    REPO = os.path.abspath(sys.argv[1])
    ios = os.path.join(REPO, "ios")

    # ---------------------------------------------------------------- assets
    print("[1/5] brand assets")
    copy_asset("icon-1024.png", os.path.join(REPO, "flutter", "brand", "ios", "1024.png"))
    copy_asset("logo-mark.png", os.path.join(REPO, "android-tv", "src", "main", "res", "drawable-nodpi", "logo_mark.png"))
    copy_asset("logo-mark.png", os.path.join(REPO, "android-mobile", "src", "main", "res", "drawable-nodpi", "logo_mark.png"))
    copy_asset("brand-horizontal-dark.png", os.path.join(REPO, "docs", "images", "brand-horizontal-dark.png"))
    copy_asset("brand-horizontal-light.png", os.path.join(REPO, "docs", "images", "brand-horizontal-light.png"))

    # ------------------------------------------------------- app identity
    print("[2/5] app identity (prepare_ios.py)")
    p = os.path.join(ios, "prepare_ios.py")
    c = read(p)
    c = replace_once(c, 'BUNDLE_IDENTIFIER = "com.pilipala.marcoMovie"', 'BUNDLE_IDENTIFIER = "com.vboxtv.app"', p)
    c = replace_once(c, '"CFBundleDisplayName": "Marco Movie"', '"CFBundleDisplayName": "VBoxTV"', p)
    c = replace_once(c, '"CFBundleURLSchemes": ["marcomovie"]', '"CFBundleURLSchemes": ["vboxtv", "marcomovie"]', p)
    c = replace_once(c, '"_marcomovie-cast._tcp"', '"_vboxtv-cast._tcp"', p)
    write(p, c)

    # ------------------------------------------------- author-facing endpoints
    print("[3/5] author-facing endpoints & client strings")
    p = os.path.join(ios, "Sources", "MarcoIOSCore", "Services", "AppUpdateService.swift")
    c = read(p)
    c = replace_once(
        c,
        'public static let mirrorManifestUrl = "https://marcotv.wlj9919.top/movie/updates/ios-ota.json"',
        'public static let mirrorManifestUrl = "https://raw.githubusercontent.com/MIX77Q/tvbox-ios/main/marco/ota/ios-ota.json"',
        p,
    )
    c = replace_once(
        c,
        'public static let githubReleasesUrl = "https://api.github.com/repos/Pilipala9919/MarcoMovie/releases?per_page=30"',
        'public static let githubReleasesUrl = "https://api.github.com/repos/MIX77Q/tvbox-ios/releases?per_page=30"',
        p,
    )
    c = replace_once(
        c,
        'public static let githubReleasesFullUrl = "https://api.github.com/repos/Pilipala9919/MarcoMovie/releases?per_page=100"',
        'public static let githubReleasesFullUrl = "https://api.github.com/repos/MIX77Q/tvbox-ios/releases?per_page=100"',
        p,
    )
    c = replace_once(
        c,
        'public static let officialDownloadPageUrl = "https://marcotv.wlj9919.top/movie/"',
        'public static let officialDownloadPageUrl = "https://github.com/MIX77Q/tvbox-ios"',
        p,
    )
    c = replace_once(c, 'if host == "marcotv.wlj9919.top" && url.path.hasPrefix("/movie/")', 'if host == "raw.githubusercontent.com" && url.path.hasPrefix("/MIX77Q/tvbox-ios/")', p)
    c = replace_once(c, 'if host == "marcotv.wlj9919.top", !cleanVer.isEmpty {', 'if host == "github.com", !cleanVer.isEmpty {', p)
    c = replace_once(
        c,
        '"https://github.com/Pilipala9919/MarcoMovie/releases/download/ios-v\\(cleanVer)/\\(assetName)"',
        '"https://github.com/MIX77Q/tvbox-ios/releases/download/ios-v\\(cleanVer)/\\(assetName)"',
        p,
    )
    c = replace_once(
        c,
        'if host == "github.com" && url.path.hasPrefix("/Pilipala9919/MarcoMovie/releases/download/")',
        'if host == "github.com" && url.path.hasPrefix("/MIX77Q/tvbox-ios/releases/download/")',
        p,
    )
    write(p, c)

    p = os.path.join(ios, "Sources", "MarcoIOSCore", "Services", "RemoteNoticeService.swift")
    c = read(p)
    c = replace_once(
        c,
        'public static let primaryManifestUrl = "https://marcotv.wlj9919.top/movie/updates/notice.json"',
        'public static let primaryManifestUrl = "https://raw.githubusercontent.com/MIX77Q/tvbox-ios/main/marco/ota/notice.json"',
        p,
    )
    c = replace_once(
        c,
        'public static let fallbackManifestUrl = "https://raw.githubusercontent.com/Pilipala9919/mtv/main/movie/updates/notice.json"',
        'public static let fallbackManifestUrl = "https://raw.githubusercontent.com/MIX77Q/tvbox-ios/main/marco/ota/notice.json"',
        p,
    )
    c = replace_once(
        c,
        'public static let defaultOfficialUrl = "https://marcotv.wlj9919.top/movie/"',
        'public static let defaultOfficialUrl = "https://github.com/MIX77Q/tvbox-ios"',
        p,
    )
    write(p, c)

    p = os.path.join(ios, "Sources", "MarcoIOSCore", "MediaLibrary", "MediaLibraryConnectors.swift")
    c = read(p)
    c = c.replace('Client="Marco Movie"', 'Client="VBoxTV"')
    c = c.replace('forHTTPHeaderField: "X-Plex-Product")', 'forHTTPHeaderField: "X-Plex-Product")')
    c = c.replace('"Marco Movie", forHTTPHeaderField', '"VBoxTV", forHTTPHeaderField')
    c = c.replace('"Name": "Marco Movie iOS"', '"Name": "VBoxTV iOS"')
    write(p, c)

    p = os.path.join(ios, "Sources", "MarcoIOSCore", "Services", "AiOAuthCoordinator.swift")
    c = read(p)
    c = c.replace("<title>Marco Movie 授权完成</title>", "<title>VBoxTV 授权完成</title>")
    c = c.replace("正在返回 Marco Movie…", "正在返回 VBoxTV…")
    write(p, c)

    # -------------------------------------------------------- preset sources
    print("[4/5] preset TVBox sources (AppStateStore)")
    p = os.path.join(ios, "Sources", "MarcoMovieIOS", "App", "AppStateStore.swift")
    c = read(p)
    anchor = "        SeriesCalendar.shared.reconcile(self)\n"
    c = replace_once(c, anchor, "        seedVBoxTVPreloadedSourcesIfNeeded()\n\n" + anchor, p)
    func_anchor = "    private func bootstrap() {\n"
    c = replace_once(c, func_anchor, PRESET_SOURCES_FUNC + "\n" + func_anchor, p)
    write(p, c)

    # ------------------------------------------------------------- SDK gate
    print("[5/5] relax DUO_MIN_SDK & bundle-id gate for GitHub-hosted runners")
    p = os.path.join(ios, "patch_ios_ipa.py")
    c = read(p)
    c = replace_once(c, 'DUO_MIN_SDK = "27.2"', 'DUO_MIN_SDK = "26.5"', p)
    c = replace_once(c, 'DEFAULT_BUNDLE_ID = "com.pilipala.marcoMovie"', 'DEFAULT_BUNDLE_ID = "com.vboxtv.app"', p)
    write(p, c)

    print("rebrand complete.")


if __name__ == "__main__":
    main()
