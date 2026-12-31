# Third-party notices

## MarcoMovie (libmpv 原生播放桥接)

VBoxTV 的 libmpv 播放内核（`ios/TVBox/Sources/Engine/Native/MMMpvNativeBridge.{h,mm}`、
`ios/TVBox/Sources/Engine/Native/CLibmpv.h`，以及 `ios/TVBox/Sources/Engine/MPVEngine.swift` 中
`MPVPlayerController` 的接入方式）基于以下项目（GPL-3.0-only）：

- **MarcoMovie** — Copyright (C) 2026 Pilipala — <https://github.com/Pilipala9919/MarcoMovie>
- License: GNU General Public License v3.0（见仓库根目录 `LICENSE`）

本地修改（与原项目的差异）：

- `MMMpvNativeBridge.mm` 增加 iOS 模拟器回退路径 `allocateReadbackFramebuffersOnRenderQueueWidth:height:`：
  当 `CVOpenGLESTextureCacheCreateTextureFromImage` 在模拟器上无法包装 IOSurface（错误码 -6683）时，
  使用普通 RGBA8 GL 纹理 FBO 渲染并通过 `glReadPixels` 拷回 Metal 兼容的 `CVPixelBuffer`；
  真机仍走原有的 IOSurface 零拷贝 / RGBA16F 半浮点 FBO 路径。
- 移除 MarcoMovie 的 Dolby Vision / PiP / 字幕渲染 / 播放会话等上层逻辑，仅保留桥接层并在 VBoxTV 中重新接入。

因包含上述 GPL-3.0 代码，VBoxTV 整体以 GNU General Public License v3.0 发布（见 `LICENSE`）。

## libmpv / FFmpeg xcframeworks

- libmpv 0.36.0 及其依赖（FFmpeg、libass、dav1d、HarfBuzz、FreeType、FriBidi、mbedTLS、libxml2 等）
  来自 [media-kit/libmpv-darwin-build](https://github.com/media-kit/libmpv-darwin-build) `v0.6.0`
  的 `libmpv-xcframeworks_v0.6.0_ios-universal-video-default.tar.gz`，按各自许可证分发（libmpv：GPL-2.0+；
  FFmpeg：LGPL/GPL 视编译选项；其余组件见各自项目）。
