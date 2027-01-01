# TVBox iOS

SwiftUI 原生播放器客户端，兼容 TVBox 生态的 JSON 配置（`sites` / `lives` / `parses` / `spider` / `flags`），并针对三条真实配置做了完整适配：

> **仓库**：<https://github.com/MIX77Q/tvbox-ios>（公开） · **构建状态**：[Build unsigned iOS IPA](https://github.com/MIX77Q/tvbox-ios/actions) 已通过（**v3.1.0 / VBoxTV**，[run 53069639952](https://github.com/MIX77Q/tvbox-ios/actions/runs/53069639952) 15/15 步全绿：模拟器编译检查 + 142 条逻辑断言 + 内嵌 Python 自检 + libmpv 0.36 自检与软/硬解播放探针 + 11 页 UI 截图 + 断言门禁 + 未签名设备包） · **产物**：`dist/TVBox-unsigned.ipa`（v3.1.0 build 21，30,452,246 bytes，全新品牌图标 + Apple 风格黑曜石/分组灰配色 + 发丝玻璃 UI；libmpv 引擎为 MarcoMovie 桥接 + libmpv 0.36 + GLES3 16F FBO/IOSurface + Metal，显示名 VBoxTV，未签名，需 Sideloadly / AltStore 自签安装） · **自检报告**：`dist/v3.1.0-自检报告.md`，逐页截图在 `dist/ui-probe-v3.1.0/`，新图标 `dist/v3.1.0-icon.png`（历史版本报告：v3.0.0 / v2.0.5 / v2.0.4 / v2.0.3 / v2.0.2 / v2.0.1 / v2.0.0 / v1.9.0 / v1.8.0 / v1.7.0 / v1.6.0 / v1.5.0 / v1.4.0 同名目录保留） · **许可**：GPL-3.0（见 `LICENSE` 与 `THIRD_PARTY_NOTICES.md`）

## MarcoMovie 重建版：VBoxTV（原生 MarcoMovie iOS 内核整包重打包）

以 `Pilipala9919/MarcoMovie` 的原生 iOS 工程（Swift + libmpv 0.36 + QuickJS/CatPaw + 内嵌 Python）为基础的第二个客户端，固定上游 commit `ba87557`，由 `marco/rebrand.py` 自动重构后打包：

- **去品牌化**：显示名 `Marco Movie` → `VBoxTV`，Bundle ID `com.pilipala.marcoMovie` → `com.vboxtv.app`，URL scheme 增加 `vboxtv://`（保留 `marcomovie://` 兼容），Bonjour 服务、Emby/Plex 客户端标识、OAuth 完成页文案全部替换；应用图标 / Logo / 明暗两版横幅字标换成自绘珍珠银 V 胶片缎带品牌（`marco/brand/`，Pillow 程序化生成）。
- **去作者端点**：更新检查、远程公告、官网下载页全部指向本仓库（`MIX77Q/tvbox-ios`），可信下载白名单同步收紧；`marco/ota/notice.json` 预置关闭公告。
- **预置源**：首次启动自动导入三个 TVBox 配置（麦田影院 tvbox-py / EasyTV 综合 / Clun 盒子源），全失败时下次冷启动重试；上游 ConfigDecoder 原生支持 TVBox JSON（sites/spider/lives/Base64/Hex-AES）、drpy Python 源（内嵌 CPython）与 QuickJS 脚本源。
- **合规边界**：GPL-3.0 要求保留版权与许可声明——上游 `LICENSE` / `NOTICE` / `THIRD_PARTY_NOTICES.md` 及源文件 `Copyright (C) 2026 Pilipala` 头**原样保留**，仅替换用户可见品牌层；补丁与固定 commit 全部入库可审计。
- **构建**：GitHub 托管 runner 最高 Xcode 26.6（iPhoneOS SDK 26.5），补丁放宽上游 27.2 门禁后 **SDK 26.5 一次编译通过**；CI `build-marco-ipa.yml`（run 53078426984 全绿）产出 `dist/VBoxTV-0.9.4-ios-unsigned.ipa`（69,008,618 bytes，sha256 `0e279162…72b1d9`，131 个内嵌框架：Mpv/FFmpeg/NodeMobile/Python/lxml/pycryptodome）。

## v3.1.0：全新品牌图标 · Apple 风格色彩系统 · 玻璃 UI 风格

- **图标**：新设计黑曜石底 + 珍珠银胶片缎带「V」+ 天蓝玻璃播放三角（Pillow 4× 超采样矢量绘制），写入 `AppIcon` / `AppLogo`；此前引用的 `AppIcon.icns` 磁盘上不存在，故自行设计。
- **色彩**（对齐 MarcoMovie Apple Design 令牌）：画布浅 `#F2F2F7` / 深 `#0B0C10`；卡片白 / `#161820`；墨色 `#121316` / `#F5F6FA`；发丝描边黑 8% / 白 14%；影院金评分 `#C9870B` / `#F9C447`；默认强调色改 `#0A84FF` 并微调全部色板；背景由四色高饱和光斑改为克制的蓝 / 靛紫 / 青光晕。
- **UI 风格**：`LiquidGlassSurface` 改为薄材质 + 表面着色（白玻璃 / 黑曜石玻璃）+ 收敛的镜面高光 + 发丝描边 + 柔和阴影；底部导航改为 Apple 抬升胶囊（选中浅色白玻璃片 / 深色抬升深灰玻璃，强调色仅着色图标与微透光）；大标题由圆体 Heavy 改为 SF Pro 粗体；分类 Chip、评分角标、设置/搜索/记录/追剧全部继承新系统；首页横幅过渡到 `Palette.canvas` 并加标题柔和暗角保证浅色可读性。
- **CI**：run 53069639952 15/15 全绿；142 条断言；11 页探针首次通过；`player-mpv` 画面正常。

## v3.0.0：以 MarcoMovie 为基座全新重构 libmpv 引擎（libmpv 0.36 + GLES3 16F FBO/IOSurface + Metal）

- 播放内核换成 MarcoMovie（`Pilipala9919/MarcoMovie`，GPL-3.0）的原生桥接 `MMMpvNativeBridge`（Objective-C++）与 media-kit `libmpv-darwin-build v0.6.0`（libmpv 0.36.0 / API 2.1），移除 MPVKit（mpv 0.42）与 v2.0.5 的 Swift 软件渲染器。
- 渲染：专用串行队列独占 OpenGL ES 3 上下文，4 槽轮转 IOSurface 离屏 FBO（ES3 优先 RGBA16F 半浮点，失败退 32BGRA），Metal `CVMetalTextureCache` 零拷贝贴到 `CAMetalLayer`；硬解 `videotoolbox` 零拷贝；`ao=audiounit`；`sub-font-provider=none` 关闭 libass 字体扫描。
- 前后台：`willResignActive` 同步排空渲染队列 + `glFinish` + 关闭 GL 上下文访问；`didBecomeActive` 恢复。销毁顺序与 MarcoMovie 一致（幂等 destroy → 等事件线程 → 渲染队列 free → terminate）。
- 模拟器回退：桥接层新增 `allocateReadbackFramebuffersOnRenderQueueWidth:height:`，`CVOpenGLESTextureCache` 返回 -6683 时改用 RGBA8 GL 纹理 FBO + `glReadPixels` 回读；真机保持零拷贝。
- Swift 控制器 `MPVPlayerController` 重写为桥接适配层（Metal 帧展示、事件映射、日志、回调、控制命令）；`MPVSafety` 降级语义更新（0 = VideoToolbox 零拷贝硬解 + GLES3/Metal；1 = 仅软解；2 = 停用 libmpv）。
- 构建：`project.yml` 去掉 SPM；18 个 xcframework 只链接（`embed: false`），由构建后脚本 `Embed libmpv Frameworks` 按 SDK 切片拷入 `App/Frameworks`（绕过 Xcode `bitcode_strip` 在 v0.6.0 旧式二进制上的报错）；CI 新增 "Fetch libmpv xcframeworks" 步骤（SHA-256 校验），timeout 50 → 75 分钟。
- 许可：新增 `LICENSE`（GPL-3.0）与 `THIRD_PARTY_NOTICES.md`（MarcoMovie 归属与本地修改说明）。
- CI：run 53056735693 15/15 全绿；142 条断言全过；`SELFTEST mpv = api=2.1 version=mpv 0.36.0`；11 页探针首次通过；模拟器实测 `renderer=gles-fbo-metal`、`stream opened`、`first frame`、`pos=5s mem=139MB`。

## v2.0.5：libmpv 去 OpenGL ES 化（软件渲染 + Metal）· 整体液态玻璃 UI

### 1. 4K 视频闪退：彻底移除 OpenGL ES

- 判断：网盘 HTTP Range 流不参与解码；连续几版都集中在 4K / 10-bit HEVC / DDP5.1 线路被系统直接终止（无 `crash-*.txt`），最不可控的一环是已弃用的 OpenGL ES 上下文 / IOSurface 纹理 / 半浮点 FBO 在真机新系统上的渲染链路。
- 渲染改为 libmpv 软件渲染 API（`MPV_RENDER_API_TYPE_SW`，格式 `bgr0`）：专用串行渲染队列在 3 块轮转的 `CVPixelBuffer`（32BGRA、IOSurface、Metal 兼容）上直接出帧，主线程用 Metal 零拷贝贴到 `CAMetalLayer`；宽高比仍按 `dwidth/dheight` 等比适配并在 Metal 居中留黑边。
- 删除全部 GL 代码：`EAGLContext`、`CVOpenGLESTextureCache`、GL 纹理 / FBO、`glReadPixels`、`glFinish`、`import OpenGLES` 全部移除；不再有 ES2 / ES3、dumb mode、半浮点 FBO 兼容问题。
- 音频：`ao=audiounit` + `audio-channels=stereo`，统一立体声，规避 DDP5.1 / Atmos 多声道在 iOS AudioUnit 上的潜在异常。
- 内存：`cache-secs=6`、`demuxer-readahead-secs=3`、`demuxer-max-bytes=32MB`、`hwdec-extra-frames=2`。
- 线程 / 生命周期：`mpv_render_*` 只在 `renderQueue` 调用，更新回调只做合并调度；切后台停止渲染，回前台恢复；销毁顺序 主线程 → 渲染队列释放 render context → 事件队列 `mpv_terminate_destroy`。
- 自愈降级含义更新：0 = 硬解 copy + 软件渲染 / Metal；1 = 仅软解；2 = 停用 libmpv；保留「设置 → 播放设置 → libmpv 兼容状态」重置。
- 权衡：软件渲染为单线程 CPU 缩放 / 色彩转换，功耗与 CPU 占用高于 GPU 路径，4K HDR 色调映射为保守近似；稳定性优先。

### 2. 液态玻璃 UI

- 新增 `LiquidGlassSurface`：材质模糊 + 渐变着色 + 顶部镜面高光带 + 四段式对角折射描边 + 黑色落影 + 主题色柔光；卡片（`cardStyle`）与胶囊（`glassCapsule`）统一使用。
- 底部导航 `FloatingNavBar`：玻璃外壳加内圈折射高光；选中页签为强调色透光「透镜」胶囊（材质 + 强调色 + 镜面反光 + 白/强调色/白描边 + 双层阴影），滑动切换，切换 / 长按触发镜面扫光；保留长按 0.28s 震动 + 胶囊先行滑动 + 图标放大 1.24× + 松手切换；下滑收起为 58×56 小胶囊、上滑 / 回顶 / 点击展开。
- `SegmentedPill` 改为玻璃胶囊 + 渐变玻璃选中片；全 App 搜索框、筛选 Chip、输入框、圆形按钮等由纯色卡片统一改为 `LiquidGlassSurface`。
- 背景 `AppBackdrop` 渐变与蓝 / 紫 / 青 / 粉四个光斑提高饱和度，底色与卡片不透明度下调，玻璃更通透。

## v2.0.4：4K 10-bit/HDR 半浮点 16F FBO · 底部悬浮导航滚动收起

### 1. 4K 闪退修复：RGBA16F 离屏 FBO（疑似 dumb mode）

- 分析：网盘直链只是 HTTP Range 流，本身不参与解码；4K 网盘 MKV 多为 10-bit HEVC / HDR，而 v2.0.3 的离屏 FBO 是 8-bit，会触发 libmpv「High bit depth FBOs unsupported. Enabling dumb mode.」（v2.0.0 真机日志出现过），CPU 转换 4K 帧极易被系统终止。
- ES3 下离屏 FBO 改用半浮点：零拷贝 `CVPixelBuffer` 64RGBAHalf + `CVOpenGLESTextureCache`（internalFormat `GL_RGBA16F` / type `GL_HALF_FLOAT`）+ `mpv_opengl_fbo.internal_format=GL_RGBA16F`；回读路径同样 16F；Metal 按像素格式选 `.rgba16Float` / `.bgra8Unorm`；任一 16F 步骤失败自动退回 32BGRA。
- 新增 `tone-mapping=bt.2390`、`hdr-compute-peak=no`、`target-trc=srgb`；日志新增 `pix=` / `primaries=` 与 `mode=…-f16` / `-bgra`。

### 2. 底部悬浮导航滚动收起（X 液态玻璃风格）

- 向下滚动：收起为仅含当前页签图标的小玻璃胶囊；向上滚回 / 回到顶部 / 点击小胶囊：弹簧展开为完整三页签。
- iOS 18+ 用 `onScrollGeometryChange`（`.tracksNavCollapse($navCollapsed)`）接入首页、记录（历史/收藏/追剧）、设置；iOS 16–17 降级为不收起。

### 3. CI 实测结果（v2.0.4，run 52959420676，15/15 全绿）

| 项目 | 结果 |
| --- | --- |
| 纯逻辑断言 | **142 条全部 PASS**；`all assertions passed: 142` |
| libmpv 探针 | `fbo allocated 1280x720 slots=3 mode=readback-f16` → `first frame fbo=1280x720 renderer=metal` → `video display 640x360 -> fbo 1206x678` → `fbo allocated 1206x678 mode=readback-f16` → `pos=1s/5s mem=70/116MB` |
| UI 探针 | 11 页全部 `ALIVE`，截图 11/11 attempt 1 通过，0 崩溃报告 |
| 设备包 | `2.0.4(18)`，36,078,161 bytes；97 framework；未签名 |

报告与截图：`dist/v2.0.4-自检报告.md`、`dist/ui-probe-v2.0.4/`。

## v2.0.3：libmpv 渲染架构重写（离屏 FBO + IOSurface + Metal）· 液态玻璃底部导航长按 · 直播回到顶栏圆钮

### 1. 真机 libmpv 闪退修复：离屏 FBO + Metal 显示（对齐 MarcoMovie 真机方案）

- v2.0.1 仍由 `GLKViewController` 在主线程把 mpv 画到 `CAEAGLLayer` 默认帧缓冲，真机 iOS 27 上起播仍被系统终止；本轮整体改为「GL 只画离屏 FBO，Metal 零拷贝显示」。
- 新增 `Engine/MPVMetalRenderer.swift`：`MPVMetalVideoView`（`CAMetalLayer` + `CVMetalTextureCache` + 运行时编译 MSL 着色器，按 `scaleX/scaleY` 居中绘制）。
- `MPVPlayerController` 改为 `UIViewController`（`MPVHostView` 承载）：专用串行 `renderQueue` 独占 `EAGLContext`(ES3)，所有 `mpv_render_*` 只在该队列调用；更新回调合并调度；3 槽轮转离屏 FBO：真机 `CVPixelBuffer`(32BGRA, Metal+OpenGLES 兼容 IOSurface) + `CVOpenGLESTextureCache`（`mode=iosurface`），遇到 `-6683`（如模拟器）自动回退普通 GL 纹理 FBO + `glReadPixels`（`mode=readback`）。
- 槽位退休机制：FBO 尺寸变化立即分配新槽，旧槽等 Metal 命令缓冲完成后清理；三槽全忙时 `SKIP_RENDERING=1` 跳帧。
- 宽高比适配：事件线程读取 `dwidth/dheight`（`FILE_LOADED` 与首个 `time-pos`，失败退回 `width/height`），按视频宽高比在 drawable 内等比分配 FBO（640×360 → 1206×678），Metal 四边形居中留黑边；伪横屏布局变化自动重算。
- 后台门禁：`willResignActive` 排空渲染队列 + `glFinish` + 纹理缓存 flush + 释放上下文；后台期间零 GL/零 Metal；`didBecomeActive` 恢复重绘。
- 诊断增强：`mpv: metal ready` / `texture cache status` / `zero-copy fbo failed` / `fbo allocated WxH slots=3 mode=…` / `video display WxH -> fbo WxH` / `first frame fbo=… renderer=metal` / 每 5 秒 `pos=Ns mem=…MB`；阶段 `mpv-loaded`、`mpv-first-frame`。解码保持 `videotoolbox-copy` 与 `MPVSafety` 三级自愈。

### 2. 底部液态玻璃导航（iOS 文件 App 风格 + 长按变化）

- 深色半透明胶囊 + 选中页签深色「透镜」胶囊（浅色为白色玻璃片）+ 强调色图标文字，`matchedGeometryEffect` 弹簧滑动。
- 长按任意页签 0.28s：`Haptics.rigid()` + 选中胶囊液态滑到该页签 + 图标放大 1.22× + 页签放大 1.06×，松手切换到该页签。

### 3. 直播入口回到首页顶栏圆钮

- 顶栏顺序：站点胶囊 / 全部站点网格 / **直播 `play.tv.fill` 圆形玻璃按钮（原刷新钮位置与样式）** / 搜索；移除「全部站点」面板中的直播卡片。

### 4. CI 实测结果（v2.0.3，run 52907765774，15/15 全绿）

| 项目 | 结果 |
| --- | --- |
| 模拟器编译检查 | **通过** |
| 纯逻辑断言 | **142 条全部 PASS，0 FAIL**；门禁 `all assertions passed: 142` |
| libmpv 探针 | `metal ready pipeline=true cache=true` → `gl context=es3` → `zero-copy fbo failed: -6683` → `fallback to readback` → `fbo allocated 1280x720` → `first frame fbo=1280x720 renderer=metal` → `fbo desired 1206x2622` → `fbo allocated 1206x2622` → `video display 640x360 -> fbo 1206x678` → `fbo allocated 1206x678` → `pos=1s/5s mem=68/113MB` |
| UI 探针 | 11 页全部 `ALIVE`，截图 **11/11 attempt 1 通过**，0 崩溃报告 |
| 设备包 | `2.0.3(17)`，36,060,158 bytes；97 framework（含 Libmpv / Python）；未签名 |

报告与截图：`dist/v2.0.3-自检报告.md`、`dist/ui-probe-v2.0.3/`。真机待确认：MKV 播放日志应见 `mode=iosurface` 与 `first frame … renderer=metal`；底部导航深浅色与长按效果；顶栏直播圆钮。

## v2.0.2：液态玻璃底部导航、直播入口迁移、搜索当前站点、设置页精简

### 1. 底部导航（iOS 液态玻璃风格）

- `FloatingNavBar` 重写：`ultraThinMaterial` 胶囊 + 多段镜面高光 / 底部折射压暗 + 左上强镜面 → 中段透明 → 右下回光的液态描边 + 内层玻璃厚度细线 + 柔和落影与主题色光晕。
- 选中页签为浮起的液态玻璃胶囊（镜面填充 + 强调色晕染 + 高光描边 + 双层阴影），`matchedGeometryEffect` 在「首页 / 记录 / 设置」三页签间以弹簧动画滑动（`RootView.select` 改 `.spring(response: 0.34, dampingFraction: 0.82)`）。
- 底部只剩 3 个页签；原「直播」按钮删除。

### 2. 直播入口移至首页「全部站点」

- 首页顶栏网格按钮打开的「全部站点」面板顶部新增直播入口卡片（「N 个直播源 · 进入频道列表」/「当前配置暂无直播源」）；点击后 `onDismiss` 衔接进入 `LiveView`，避免 sheet 与全屏页同时呈现。
- 设置页「直播」项与 `onOpenLive` 回调删除；`LiveView` 空态文案改为提示通过「全部站点」切换配置或在「配置源与检查」刷新。
- 首页顶栏刷新圆钮删除（下拉刷新保留）。

### 3. 搜索新增「当前站点」

- `SearchScope { site, config, all }`：搜索页 Chip 改为「当前站点 / 当前配置 / 全部配置（N）」，持久化 `search.scope`（兼容旧 `search.scopeAll`）。
- 选「当前站点」时显示「仅搜索首页当前站点：站点名」，仅以 `HomeSiteResolver` 解析出的首页当前站点为目标；站点不支持搜索时给出可切换范围的提示。
- 首页与搜索页共用 `HomeSiteResolver.pick(from:savedKey:)`、`AppStore.resolvedHomeSite()`、`rememberHomeSite(_:)`（解析或切换站点即写回 `home.site.<configID>`）。

### 4. 设置页精简

- 「点播」与「源检查」合并并改名 **配置源与检查**：配置源列表（切换 / 刷新 / 删除 / 添加）+ 引擎覆盖 / 多仓子仓库 + 内嵌源检查面板（汇总、重新检查、分享、明细）。
- 删除「偏好设置」（默认启动页页面与路由；`StartTab` 模型保留，旧偏好仍生效）、删除独立「清除缓存」（仅保留「数据管理」里的清除缓存，并补充清空内存图片缓存）。
- 去掉设置页顶部「设置」大标题与「搜索设置项」搜索框；列表精简为 6 项：配置源与检查 / 外观设置 / 播放设置 / 数据管理 / 诊断日志 / 关于。

### 5. CI 实测结果（v2.0.2，run 52871220447，15/15 全绿）

| 项目 | 结果 |
| --- | --- |
| 模拟器编译检查 | **通过**（x86_64 + arm64） |
| 纯逻辑断言 | **142 条全部 PASS，0 FAIL**（新增 `AppTab.no-live`、`SearchScope.titles`、`SearchScope.resolve`、`HomeSiteResolver.pick`） |
| 断言门禁 | `all assertions passed: 142` |
| libmpv 探针 | `mpv: gl context=es3` → `render context ok` → `stream opened dur=6.0 video=H.264` → `file loaded kind=mpv dur=6.0 mem=36MB` → `first frame 1206x2622` |
| UI 探针 | 11 页全部 `ALIVE`、截图 **11/11 attempt 1 通过**、0 崩溃报告 |
| 设备包 | `2.0.2(16)`，36,040,821 bytes；97 framework（含 Libmpv / Python）；未签名 |

报告与截图：`dist/v2.0.2-自检报告.md`、`dist/ui-probe-v2.0.2/`。真机待确认：液态导航观感与切页滑动、全部站点面板顶部直播入口跳转、设置页 6 项精简与源检查内嵌、搜索「当前站点」范围与站点联动。

## v2.0.1：修复真机 libmpv MKV 播放闪退（copy 硬解 + GLES3 + 崩溃自愈）

### 1. 根因

真机（iPhone17,1 / iOS 27.3）播 MKV 线路：AVPlayer 不支持 → 自动回退 libmpv `hwdec=videotoolbox`（零拷贝 VideoToolbox→GLES 互操作）+ ES2 渲染上下文 → 打印 `High bit depth FBOs unsupported. Enabling dumb mode.` 后约 4 秒被系统无信号终止（无 `crash-*.txt`，下次启动残留 `stage=mpv-start`）。叠加问题：`mpvRenderUpdate` 回调无节流地向主队列堆积 `display()`；render context 在事件线程 / 非当前 GL 上下文释放；`drawIn` 未先 `mpv_render_context_update`；后台仍执行 GL 命令；mpv 缓存无上限。

### 2. 修复

- **硬解改 `videotoolbox-copy`**（仍为 VideoToolbox 硬解，帧拷回内存再上传纹理），绕开 GL 互操作；`MPVDecodeConfig.hwdecValue` 返回 `hardware ? "videotoolbox-copy" : "no"`。
- **OpenGL ES 3 优先**：`EAGLContext(api: .openGLES3)`，失败回退 ES2；`activateGLContext()` 每次渲染/释放前确保上下文为 current（日志 `mpv: gl context=es3`）。
- **渲染时序**：GLKViewController 60fps 驱动 `mpv_render_context_update → render → report_swap`；`mpvRenderUpdate` 回调置空，不再堆积主队列任务。
- **主线程安全销毁**：`shutdown()` 转主线程 `teardownOnMain()`（清回调 → `activateGLContext()` → `mpv_render_context_free` → 事件队列 `mpv_terminate_destroy`）；`MPV_EVENT_SHUTDOWN` 同转主线程。
- **后台暂停**：绘制回调在后台直接返回；播放页 `scenePhase == .background` 时暂停 libmpv、回前台恢复。
- **缓存上限**：`cache-secs=8`、`demuxer-readahead-secs=4`、`demuxer-max-bytes=48MB`、`demuxer-max-back-bytes=8MB`、`vd-queue-max-bytes=64MB`、`vd-queue-max-samples=4`、`network-timeout=15`。
- **日志升级 info 级**：`mpv: init decode=... hwdec=... safety=N`、`mpv: render context ok`、`mpv: stream opened dur=... hwdec-current=... video=...`、`mpv: first frame WxH`、`mpv: file loaded ...`。

### 3. libmpv 崩溃自愈（新增 `Engine/MPVSafety.swift`）

- 等级 0 标准（`videotoolbox-copy`）→ 1 仅软解（`hwdec=no`，`effectiveKind` 把 `mpv` 映射为 `mpvSoft`）→ 2 停用 libmpv（只走 AVPlayer，给出明确提示）。
- `MPVSessionGuard` 持久化会话哨兵 `mpv.session.active`：起播写入（`stage=starting`）→ `onFileLoaded` → 播放 ≥15s 视为稳定 → 正常结束 / 错误 / 切集 / 切后台清除；启动时 `reconcileOnLaunch()` 发现上次未正常结束则等级 +1 并记 `mpv: previous session ended abnormally (...) -> safety level 0->1`；`CFBundleVersion` 变化自动复位；探针页禁用。
- 设置 → 播放设置新增「libmpv 兼容状态」卡片：显示正常 / 已降级为仅软解 / 已停用 libmpv；等级 >0 时可「重置 libmpv 兼容状态」。
- 断言新增 `MPVDecodeConfig.hwdec`（期望 `videotoolbox-copy`）、`MPVSafety.levels`、`MPVSafety.hwdec`、`MPVSafety.effectiveKind`（共 138 条）。

### 4. CI 实测结果（v2.0.1，run 52856934484，15/15 全绿）

| 项目 | 结果 |
| --- | --- |
| 模拟器编译检查 | **通过**（x86_64 + arm64） |
| 纯逻辑断言 | **138 条全部 PASS，0 FAIL** |
| libmpv 自检 | `SELFTEST mpv = api=2.6 version=mpv v0.42.0-dirty`，`logicSummary = ok` |
| 断言门禁 | `all assertions passed: 138`（门禁已强化：0 断言或 summary 非 ok 直接判失败） |
| libmpv 探针（模拟器 `hwdec=no`） | `mpv: gl context=es3` → `mpv: render context ok` → `mpv: stream opened dur=6.0 hwdec-current=? video=H.264` → `mpv: file loaded kind=mpv dur=6.0 mem=38MB` → `mpv: first frame 1206x2622 mem=120MB`；软解探针 `kind=mpvSoft mem=36MB` |
| UI 探针 | 11 页全部 `ALIVE`、截图 **11/11 attempt 1 通过**、`crash files collected: 0` |
| 设备包 | `2.0.1(15)`，36,054,019 bytes；97 framework（含 Libmpv / Python）；未签名 |

CI 排障：run 52/53 为 `EAGLContext.current()` 写法与可选值赋值编译错误；run 54 首页 console 未捕获导致门禁失效（增加模拟器预热 + 12 次截图重试 + 0 断言判失败）；run 55 门禁拦下 `MPVSafety.effectiveKind` 对非 mpv 请求误映射（改为 `guard requested.usesMPV else { return requested }`）；run 56 全绿。

报告与截图：`dist/v2.0.1-自检报告.md`、`dist/ui-probe-v2.0.1/`。真机验证：正常应见 `mpv: init decode=hardware hwdec=videotoolbox-copy safety=0` 与 `hwdec-current=videotoolbox-copy`；若仍被强杀，下次启动自动降级（日志 `safety level 0->1`）后以软解播放；可在「设置 → 播放设置 → 重置 libmpv 兼容状态」恢复。

## v2.0.0：多内核自动选择、深色玻璃 UI、三页签、全屏内嵌选集、流畅度优化

### 1. 多内核自动选择（AVPlayer → libmpv 硬解 → libmpv 软解）

- **内核与偏好**：`PlayerEngineKind { avplayer, mpv, mpvSoft }`（`usesMPV` / `hardwareDecode`），`EnginePreference { auto, avplayer, mpv, mpvSoft }` 存 `@AppStorage("player.engine")`，兼容旧 `player.preferMPV` 自动迁移。
- **回退链 `EnginePlanner.candidates(...)`**：
  - 自动：`[.avplayer, .mpv, .mpvSoft]`；
  - AVPlayer 探测不支持（MKV / FLV / TS 容器、Dolby Vision、无参数集 hev1、设备不支持的 AV1 / VP9 / VVC、非 HDR 设备播 HDR、HLS 主清单同类问题）：`[.mpv, .mpvSoft]`（未开自动回退或 libmpv 不可用时给出明确拦截文案）；
  - 无 libmpv 时只有 `[.avplayer]` 或空链；`forced` 可强制任一内核。
- **硬解 → 软解自动降级**：`MPVDecodeConfig.hwdecValue(hardware:simulator:)`（真机 `videotoolbox`，模拟器恒为 `no`）；`MPVPlayerController(hardwareDecode:)` 按内核设置 `hwdec`，`startMPV(kind:)` 在硬/软切换时重建实例；mpv 错误回调 → `tryFallbackToMPVSoft(reason: "mpv-error")`；18 秒 `startMPVWatchdog` → `fallback:hw-timeout`；`mpvSoftTried` 去重，只降一次；`onFileLoaded` 取消看门狗；`bindMPVCallbacks` 以 `[weak controller]` + 身份校验防串台。
- **AVPlayer 侧**：25 秒看门狗、`item FAILED`、`FailedToPlayToEndTime` → `tryFallbackToMPV`。
- **手动切换**：播放页「更多」菜单内核子菜单（自动 / AVPlayer / libmpv 硬解 / libmpv 软解）+「改用 libmpv 硬解 / 软解重播」（`switchEngine(to:)` 保留进度）；顶栏副标题显示当前内核（如 `第 1 集 · 4K · libmpv 软解`）；设置 → 播放设置提供内核偏好四选一 +「失败自动回退」开关。

### 2. 深色模式与每页交互

- 新增 `GlassTones(colorScheme)` 统一深浅色语义（高光 / 描边 / 阴影 / 强调光晕），`GlassPillModifier`、`GlassCardModifier`、`FloatingNavBar` 在深色下改用语义色调；`Palette` 深色值重调（`bg 06080D@0.34`、`card 1A1F2A@0.62`、`cardHi 2A3140@0.74`、`stroke 白@0.12`）。
- 新增 `PressScaleButtonStyle` / `.pressable()` 按压回弹与 `Haptics`（tap / select / success），覆盖首页分类 Chip、海报卡、顶栏源胶囊、站点行、`GlassCircleButton`、`SegmentedPill`、底部导航；`FloatingNavBar` 选中胶囊底色 + 图标缩放动画 + `accessibilityLabel`。
- 新增 `PageBackground()` 统一 14 处页面底色（`AppRoute` / 详情 / 直播 / 搜索 / 站点 / 记录 / 追剧 / 设置），玻璃层次一致。

### 3. 底部导航三页签，追剧并入记录页

- `AppTab { home, records, settings }`（首页 / 记录 / 直播 / 设置）；`StartTab` 去除 `following`，旧值 `"following"` 迁移为 `.records`。
- `RecordsView` 分段改为「历史 / 收藏 / 追剧」，第三分段嵌入 `FollowingPanel`（星期筛选、编辑、清空），header 编辑/删除按钮仅前两段显示；`FollowingView` 仅作探针壳保留。

### 4. 播放页全屏模式完善

- 伪横屏内嵌 `episodePanel`：竖屏底部 440pt 上滑，横屏右侧 420pt 全高侧滑（取代原 portrait sheet，切集不再退出横屏）；`.transition(.move(edge: landscape ? .trailing : .bottom))`。
- 安全区映射修正（顺时针 90°：`notchTop`→trailing，`notchBottom`→leading）；横屏紧凑底栏（`compact = landscape`，按钮 34pt、间距 6、选集仅图标）；切换横竖屏 HUD（「全屏横屏」/「竖屏播放」）；`.onChange(of: landscape)` 与 `scenePhase == .active` 重新 `measureSafeInsets()`；延迟隐藏控制条在探针页不生效以便截图。

### 5. 流畅度优化

- `AppBackdrop` 由大面积 `.blur` 改为 3 个 `RadialGradient`。
- 新增 `ImageCache`（`NSCache` + ImageIO 下采样 720px + 独立 `URLCache`），`RemoteImage` 改 `.task(id:)` 异步加载；重复进入页面命中缓存。
- `RootView` 三页签懒加载并常驻（`visitedTabs` + 透明度 + `allowsHitTesting` + `zIndex`），切页不重建视图树；切页动画 `.easeOut(duration: 0.16)`。

### 6. CI 实测结果（v2.0.0，run 52827952251，15/15 全绿）

| 项目 | 结果 |
| --- | --- |
| 模拟器编译检查 | **通过**（x86_64 + arm64） |
| 内嵌 CPython | `3.13.18` 四步 OK，`SELFTEST pythonSummary = ok` |
| 纯逻辑断言 | **135 条全部 PASS，0 FAIL**（新增 16 条：`EnginePlanner.chain-*` ×9、`EnginePlanner.forced-mpv-soft`、`EnginePreference.map`、`MPVDecodeConfig.hwdec`、`PlayerEngineKind.usesMPV`、`AppTab.three-tabs`、`AppTab.no-following`、`StartTab.no-following`） |
| 多内核日志 | AVPlayer：`engine: avplayer reason=avplayer`；硬解：`engine: forced mpv` → `mpv: init decode=hardware hwdec=no` → `mpv: file loaded kind=mpv dur=6.0 mem=115MB`；软解：`engine: forced mpvSoft` → `mpv: init decode=software hwdec=no` → `mpv: file loaded kind=mpvSoft dur=6.0 mem=115MB` |
| UI 探针 | 11 页（home / detail / player / player-land / player-mpv / player-mpv-soft / settings / records / following / search / rotate）全部 `ALIVE`、截图 **11/11 attempt 1 通过**、0 崩溃报告 |
| 断言门禁 | `all assertions passed: 135` |
| 设备包 | `2.0.0(14)`，36,040,119 bytes；96 framework；显示名 VBoxTV + AppIcon |

报告与截图：`dist/v2.0.0-自检报告.md`、`dist/ui-probe-v2.0.0/`。真机待确认：深色模式观感、三页签与追剧分段、全屏右侧选集面板与横屏底栏、libmpv 硬解失败自动降级软解（日志 `engine: fallback mpv-hw -> mpv-soft` / `fallback:hw-timeout`）、设置页内核偏好。

## v1.9.0：AVPlayer（画中画 / AirPlay 2）+ libmpv 双引擎自动回退

### 1. 双引擎架构

- **主引擎 AVPlayer**：保留画中画（PiP）与 AirPlay 2，播放页顶栏新增 AirPlay 路由按钮（`AVRoutePickerView`）。
- **回退引擎 libmpv**：通过 SwiftPM 引入 `MPVKit 1.1.1`（mpv `v0.42.0` + FFmpeg，静态 xcframework，LGPL）；新增 `ios/TVBox/Sources/Engine/MPVEngine.swift`，`MPVPlayerController` 用 GLKit + `vo=libmpv` + OpenGL 渲染回调输出画面，`hwdec=videotoolbox`，观测 `time-pos / duration / pause / paused-for-cache / eof-reached` 与 `log-message` 事件，`http-header-fields` 透传蜘蛛返回的请求头。
- **引擎决策 `EnginePlanner.decide`**：AVPlayer 优先；探测到 AVPlayer 明确不支持时，在「自动回退 libmpv」开启且 libmpv 可用时改走 libmpv，否则给出明确拦截文案；`forced` 可强制任一引擎。
- **自动回退触发点**：探测阶段（MKV / FLV / TS 容器、Dolby Vision、无参数集 hev1、设备不支持的 AV1 / VP9 / VVC、非 HDR 设备播 HDR、HLS 主清单同类问题）；运行期（`item FAILED`、`FailedToPlayToEndTime`）；起播看门狗（AVPlayer 25 秒未就绪）。
- **手动切换**：播放页「更多」菜单底部「切换到 libmpv / 切回 AVPlayer」；错误层新增「用 libmpv 播放」；设置页新增「自动回退 libmpv」「优先使用 libmpv 内核」开关。libmpv 模式下进度条、倍速、长按 2x、双击快进快退、亮度 / 音量手势与观看进度保存、切集全部适配；`keep-open=yes` 播完保留最后一帧。

### 2. CI 实测结果（v1.9.0，run 52787821595，15/15 全绿）

| 项目 | 结果 |
| --- | --- |
| 模拟器编译检查 | **通过**（SwiftPM `MPVKit 1.1.1` 解析 + `build-spm` 缓存） |
| 纯逻辑断言 | **120 条全部 PASS，0 FAIL**（新增 11 条：9 条 `EnginePlanner` 决策 + `MPV.linked-and-init` + `MPV.api-version`） |
| libmpv 自检 | `SELFTEST mpv = api=2.6 version=mpv v0.42.0-dirty` |
| libmpv 播放探针 | `engine: mpv start … reason=forced-mpv` → `mpv: file loaded dur=6.0 mem=113MB`，截图可见末帧画面，GL 渲染正常 |
| AVPlayer 播放探针 | `engine: avplayer reason=avplayer` → `item ready dur=6.0 mem=40MB`，顶栏 AirPlay 按钮显示正常 |
| UI 探针 | 10 页全部 `ALIVE`、截图 10/10 通过、0 崩溃 |
| 断言门禁 | 新增「Verify self-test assertions」：`all assertions passed: 120`（放在 IPA 上传之后，断言失败会让 run 变红但产物仍可下载） |
| 设备包 | `1.9.0(13)`，35,979,841 bytes；96 framework（新增 Libmpv / Libavcodec / Libavformat / Libavutil / Libswscale / Libswresample / Libavfilter / Libplacebo / Libass / Libdav1d / Libdovi / Libbluray / Libshaderc_combined 等 23 个 MPVKit 组件）；显示名 VBoxTV + AppIcon |

排障：run 48 `mpv_client_api_version` 返回类型不匹配（`UInt64` → `UInt`）；run 49 5 条 `EnginePlanner` 断言失败（`decide` 只看 `raw.problem`，改为内部用 `MP4RawInspector.evaluateRaw` 补算），同时发现冒烟步骤 `continue-on-error` 会掩盖断言失败，因此新增断言门禁；run 50 全绿。报告：`dist/v1.9.0-自检报告.md`、`dist/ui-probe-v1.9.0/`。

## v1.8.0：解码器层 MP4 盒探测 + hev1→hvc1 中继、伪横屏（彻底去掉窗口旋转）、玻璃 UI

### 1. 4K 无法播放：从解码器层拿证据并修复

- **原始 MP4 盒探测**（`Core/StreamRelay.swift`：`MP4RawInspector` / `MP4BoxParser`）：不依赖 AVFoundation 能否打开容器，直接用 Range 读取前 64KB（本地文件用 `FileHandle`），按 `ftyp` / `moov` / `trak` / `mdia` / `hdlr` / `minf` / `stbl` / `stsd` 逐层解析，读取真实编码四字节码、宽高、`hvcC`（profile / tier / level、chroma、位深、参数集数量）、`colr`（PQ / HLG）、`dvcC/dvvC`（Dolby Vision）、音频编码；moov 在文件尾（非 faststart）时从尾部 768KB 回找。
- **hev1 → hvc1 本地中继**：Apple 播放器只认 `hvc1` 采样描述，x265 默认写 `hev1` 的 4K MP4 会直接 `item FAILED`。新增 `StreamRelay`（Network.framework `NWListener`，只绑定 127.0.0.1 随机端口）把 AVPlayer 的 Range 请求转发到上游（Python 网盘代理或 CDN 直链，自动带上蜘蛛返回的请求头），并在 moov 内的采样描述偏移处把 4 字节 `hev1` 改写为 `hvc1`，其余字节流式透传（206 / `Content-Range` / `Accept-Ranges`，单次响应上限 8MB）；中继不可用自动回退直连。
- **编码判定更新**：`hev1` 不再拦截（交给中继改写）；`av01` 改为按 `VTIsHardwareDecodeSupported` 判定（A17 Pro 及之后机型放行，其余给出「设备没有 AV1 硬件解码器」提示）；新增 MKV / FLV / TS 容器拦截、`hvcC` 无参数集的 `hev1` 拦截；AVFoundation 读轨探测加 12 秒超时。
- 日志新增 `box probe: …`（`container / brand / video / profile / 分辨率 / 位深 / tf / hvcC-arrays / audio / size / moov / patches / problem`）与 `box patch: hev1 -> hvc1 via relay`。

### 2. 「页面突然变大」：伪横屏取代窗口旋转

- 旧方案让整个 App 窗口在点全屏时旋转到横屏，退出/返回时再转回竖屏；旋转转场与全屏页退场叠加会让底层 NavigationStack 页面被缩放/尺寸错位。延迟 dismiss 的补丁在真机上仍会复现。
- 现在 App 窗口始终竖屏：`PlayerView` 点全屏只把播放页内容按「宽高互换 + `rotationEffect(90°)` + 居中」铺满窗口，安全区（灵动岛 / Home 指示条）在横屏时映射成左右内边距；手势坐标随内容一起旋转。进出全屏不再触发任何窗口旋转转场，底层页面不会出现缩放或横屏残留。
- `AppOrientation` 仅保留给自检探针 `rotate` 做回归；新增探针页 `player-land`（`PlayerView(initialLandscape: true)`）验证横屏布局。

### 3. 玻璃 UI

- 新增 `AppBackdrop`（渐变 + 三团模糊光斑，随深浅色切换）与 `GlassCardModifier`（`.ultraThinMaterial` + 高光渐变 + 细描边 + 柔和投影）；`cardStyle`、`glassCapsule`、底部悬浮导航、详情页圆形按钮与剧集方块、播放页圆形按钮与 HUD 全部改为玻璃材质。
- `Palette.bg / card / cardHi / stroke` 改为半透明，页面背景透出 `AppBackdrop` 的光斑层次；深色详情页的剧集方块压暗高光，避免在暗底上发灰。

### 4. CI 实测结果（v1.8.0，run 52615080334）

| 项目 | 结果 |
| --- | --- |
| 模拟器编译检查 | **通过**（x86_64 + arm64） |
| 内嵌 CPython | `3.13.18` 四步 OK，`SELFTEST pythonSummary = ok` |
| 纯逻辑断言 | **109 条实际执行全部 PASS，0 FAIL**（新增 16 条：MP4 盒解析、hev1 补丁、applyPatches、moov 尾部定位、容器识别、MKV/无参数集 hev1/HDR/AV1 拦截判定） |
| 播放探针 | `box probe: container=mp4 brand=mp42 video=avc1 640x360 size=123470 moov=head problem=none` → `probe: avc1 640x360 24.0fps dur=6s problem=none` → `stage: ready` → `item ready dur=6.0 mem=24MB` |
| UI 探针 | 9 页（含新增 `player-land`）全部 `ALIVE`、截图 attempt 1 全通过、0 崩溃报告 |
| 旋转自检探针 | `ROTATE-PROBE`：enter(1/2) → after enter(3/24) → after return(1/2) → after dismiss(1/2) |
| 设备包 | `1.8.0(11)`，22,632,090 bytes；69 `.framework` / 68 `.fwork` / 0 `.so` / 19 项 `site-packages` / 无 `_CodeSignature`；显示名 VBoxTV + AppIcon |

报告与截图：`dist/v1.8.0-自检报告.md`、`dist/ui-probe-v1.8.0/`。本轮 CI 排障：run 45 `NWConnection.send` 参数标签错误（3 处）→ 修正；run 46 自检 7 条新断言失败（`parseMoov` 未进入完整 moov box 的负载导致找不到 `trak`）→ 修复后 run 47 全绿。

## v1.7.0：修复夸克 4K 闪退（本机代理流直连播放）、取消 4K 限制、搜索/源检查/多仓源、改名 VBoxTV 与图标

### 1. 4K 闪退根因与修复（保留 4K 原始画质，不做任何清晰度限制）

用户日志（`text.txt`）：

```
stage: resolve
resolve start: site=py_src_175b1ad5 flag=夸克无限196集#1 ep=196 4K · 1.2G · MP4
stage: resolve-done
resolve done: url=http://127.0.0.1/s/9e3779b1 parse=true headers=1 mem=73MB
（下一次启动）previous run ended without clean backgrounding ... stage=resolve-done
```

- **根因**：Python 网盘蜘蛛（玩偶 / 木偶 / 多多等夸克蜘蛛）会在进程内起本地 HTTP 代理，返回 `http://127.0.0.1:<port>/s/<sid>` 作为播放流（蜘蛛返回 `parse: 0`；日志里 `shortURL` 不记端口所以看着像 `127.0.0.1/s/...`）。旧代码 `parse || !PlayURL.isDirect(url)` 因代理地址没有 `.mp4/.m3u8` 后缀，把它误判成「需要解析」→ 详情页走「选择解析方式 / 网页嗅探」或把本机 4K 流塞进 `WKWebView` → 内存被撑爆、进程被系统直接杀掉（无崩溃信号、无 crash 文件，正是日志里的 abnormal session）。
- **修复**：
  - `PlayURL.isLoopbackProxy`（`127.0.0.1` / `localhost` / `::1`）、`isNativePlayable`、`requiresParse`：回环代理地址按直链直接交给 AVPlayer，同时尊重蜘蛛显式 `parse=1`。
  - `PySpiderEngine` / `JSEngine` / `XBPQEngine` 的 `PlayResolution.parse` 统一走 `requiresParse`。
  - `DetailView.playEpisode` 判定 `needsParse` 时排除回环地址；`openWeb` 遇到回环地址直接转 `startPlayer`（解析面板里点「网页嗅探播放」也一样）；播放页切集用 `isNativePlayable`。
- **取消 4K 限制**：删除 v1.6.0 的「HLS 4K / HDR 自动选 1080p」开关与 `preferredMaximumResolution`；HLS 主清单只做日志与「原生解不了的编码（AV1 / VP9 / Dolby Vision / VVC / hev1）」拦截，4K / HDR 原样播放。4K 预缓冲仍为 4 秒。

### 2. 搜索优化 + 去掉底部搜索按钮

- `FloatingNavBar` 移除底部独立搜索按钮（首页顶栏搜索图标、详情页「换源」入口保留），底部胶囊改为 5 项：首页 / 记录 / 直播 / 追剧 / 设置。
- `SearchView` 重写：
  - **范围切换**：当前配置 / 全部配置（记忆选择，全部配置会聚合所有已加载配置的可搜索站点）。
  - **搜索历史**：最近 12 条，点按复搜、可清空（本机保存）。
  - **结果体验**：渐进出结果、站点筛选 chips（带数量）、同站点按 vod id 去重、结果统计（已搜索站点数 / 找到条数 / 耗时 / 失败站点数）、配置名标签、可随时「停止」。
- 新增 `SearchKit`（关键词清洗 / 去重 / 历史更新）并纳入自检。

### 3. 源检查（新增，设置 → 源检查）

- 并发检测全部配置源与多仓子仓库：URL 可访问性、HTTP 状态、响应耗时、是否有效 TVBox JSON、可解析站点数（采集 / JS / Python / XBPQ 可用数）、直播与解析线路数量。
- 区分 **正常 / 异常 / 失败**：失败（超时、无法连接、未联网、DNS、TLS 证书、HTTP 非 2xx）；异常（HTML 拦截页、非 JSON、缺少字段、可用站点 0 全部依赖 Java 插件等）；支持重新检查与分享文本结果。

### 4. 多仓源逻辑（新增）

- `TVBoxConfig.repos` 解析 `{"urls":[...]}` / `{"repos":[...]}`（对象 `{name,url}` 或纯 URL 字符串），`isMultiRepo = repos 非空且无 sites`。
- `AppStore.importRepo`：把子仓库拉取并添加为独立配置源（已存在则直接切换；相对地址按父配置地址补全）。
- **首页**：当前源是多仓时进入「多仓源」选择页，列子仓库（名称 / 地址 / 已添加或加载中状态），点选即导入并切换。
- **设置 → 点播**：多仓源显示「多仓子仓库（N）」卡片，可逐个「导入并切换」；源列表与首页源面板状态行显示「多仓 · N 个仓库」。

### 5. VBoxTV 名称 / 应用图标 / 关于页

- `CFBundleDisplayName`、`CFBundleName` → **VBoxTV**（桌面显示名；产物包名仍为 `TVBox.app` 以兼容 CI 路径；设置页品牌卡与关于页同步改为 VBoxTV）。
- 新增 `ios/TVBox/Resources/Assets.xcassets`：`AppIcon`（1024×1024 蓝紫渐变电视 + 播放图标，`ASSETCATALOG_COMPILER_APPICON_NAME=AppIcon`）与 `AppLogo`（设置/关于页展示）；IPA 内已生成 `AppIcon60x60@2x.png`、`AppIcon76x76@2x~ipad.png` 与 `Assets.car`。
- 关于页：展示新 logo 与 VBoxTV 名称，**移除原「界面参考 AVBox」说明**；诊断日志路径文案同步改为 `我的 iPhone → VBoxTV → TVBoxLogs`。

### 6. 自检

新增 13 条断言（共 **93 条**）：`PlayURL.loopback / loopback-direct / parse-respected / non-http-not-native`、`config.multi-repo / repos-key / not-multi-repo`、`SearchKit.normalize / dedupe / history / history-limit`、`SourceChecker.summary / empty-summary`。

### 7. CI 实测结果（v1.7.0，run 52597560822）

详细报告见 `dist/v1.7.0-自检报告.md`，逐页截图见 `dist/ui-probe-v1.7.0/`。

| 项目 | 结果 |
| --- | --- |
| 模拟器编译检查 | **通过**（x86_64 + arm64）；新增 `SourceCheck.swift`、重写 `SearchView.swift`、`Assets.xcassets` 全部一次编译通过 |
| 内嵌 CPython | `3.13.18` 四步 OK，`SELFTEST pythonSummary = ok` |
| 纯逻辑断言 | **93 条实际执行全部 PASS**，0 FAIL（新增 13 条：回环代理 4、多仓 3、搜索 4、源检查汇总 2） |
| 全屏横屏 → 恢复竖屏 | `ROTATE-PROBE`：enter(1/2) → after enter(3/24) → after return(1/2) → after dismiss(1/2) |
| UI 探针 | 8 页全部 `ALIVE`、attempt 1 截图全过、0 崩溃；设置页品牌卡显示新 logo + VBoxTV + 「源检查」入口；搜索页显示范围 chips / 停止 / 统计 / 结果网格；底部导航已无搜索圆钮 |
| 播放探针 | `probe.mp4`：`probe: avc1 640x360 24.0fps dur=6s problem=none` → `stage: ready` → `item ready dur=6.0 mem=33MB` |
| 设备包 | 显示名 **VBoxTV**；`1.7.0(10)`，22,550,493 bytes；`CFBundleIcons` = AppIcon（`AppIcon60x60@2x.png`、`AppIcon76x76@2x~ipad.png`、`Assets.car`）；69 `.framework` / 68 `.fwork` / 0 `.so` / 19 项 `site-packages` / 无 `_CodeSignature` |

**本轮 CI 排障**：run 42 编译失败 1 处（`Store.importRepo` 里 `HTTP.makeURL` 返回可选未解包）；run 44 首次排队 15 分钟未拿到 `macos-15-intel` runner 被取消（`rerun-failed-jobs` 后 attempt 2 全绿）。

## v1.6.0：播放页功能扩展 + 退出全屏时序修复 + 4K 防护增强

### 1. 全屏播放返回后「页面突然变大」/ 尺寸异常（修复）

> 注：本版新增的「HLS 4K/HDR 自动选 1080p」限制已在 v1.7.0 按用户要求移除，4K/HDR 恢复原画播放。

v1.5.0 在 `closePlayer()` 里先请求收回竖屏、紧接着 `dismiss()`；全屏页退场转场与系统旋转动画重叠时，iOS 26/27 上底层页面的缩放 / 尺寸可能残留（返回后详情页等看起来整体变大）。v1.6.0 调整时序：

- 先 `returnToPortrait()` 收回竖屏，等待旋转动画走完（0.42s）再 `dismiss()`；
- `cleanup()` 里新增兜底 `AppOrientation.finishPlayerSession()`：无条件收回横屏支持，若场景仍在横屏则补一次竖屏请求，避免异常退出路径把横屏状态漏到其他页面。

### 2. 播放页功能扩展（`PlayerView` + 新增 `PlayerGestureOverlay.swift`）

- **手势**：单击显隐控制条；双击左 / 右半屏快退 / 快进 10 秒；横向拖动进度（视频时长 25% 映射为 30~180 秒，带时间 HUD）；左半屏上下滑调屏幕亮度、右半屏上下滑调系统音量（`MPVolumeView` 隐藏滑块）；长按 2 倍速，松开恢复。
- **进度条**：自绘进度条，显示已缓冲段、已播放段与可拖动圆点（拖动时圆点放大），时间在拖动中实时预览。
- **倍速**：0.5x / 0.75x / 1.0x / 1.25x / 1.5x / 1.75x / 2.0x / 2.5x / 3.0x，切换时弹 HUD 提示。
- **更多菜单**：画面比例（适应 / 填充 `AVPlayerLayer.videoGravity`）、画中画（`AVPictureInPictureController`，设备支持时显示；`Info.plist` 增加 `UIBackgroundModes: audio`）、音轨选择、字幕选择（`AVMediaSelectionGroup`，存在轨道时才出现）。
- **锁定**：顶栏锁定按钮，锁定后隐藏控制条、全屏手势失效，只保留「点击解锁」。
- **常亮 / 后台**：播放页屏幕常亮（退出恢复原亮度与常亮设置）；支持后台音频与画中画。
- **手势计算** 抽成纯函数 `PlayerGestureMath`（`clamp` / `seekSpan` / `seekTarget` / `verticalValue`），纳入逻辑自检。

### 3. 4K 闪退防护增强 + 诊断升级

- **HLS 主清单探测**：播放 m3u8 前抓取主清单（5 秒超时，失败不拦截），解析 `#EXT-X-STREAM-INF` 变体（`RESOLUTION` / `CODECS` / `VIDEO-RANGE` / `FRAME-RATE` / `BANDWIDTH`），日志输出 `hls probe: ...` 与 `problem=...`。最高变体为 Dolby Vision / AV1 / VP9 / VVC 时直接拦截；**最高变体是 4K 或 HDR 时默认限制到 1080p**（`AVPlayerItem.preferredMaximumResolution`，开关在 设置 → 播放设置 → 「HLS 4K / HDR 自动选 1080p」，默认开启）。
- **编码拦截补充**：`dvh1 / dvhe / dva1 / dvav`（Dolby Vision）、`vvc1 / vvi1`（VVC）加入黑名单。
- **缓冲与请求头**：4K 视频 `preferredForwardBufferDuration` 降为 4 秒（普通 8 秒）；请求头做空白清理后再注入 `AVURLAssetHTTPHeaderFieldsKey`。
- **解析阶段日志**：详情页点播前后写入 `stage: resolve / resolve-done / resolve-failed`，记录解析结果短地址、`parse` 标记、header 数量与内存占用，用于区分「解析（蜘蛛）阶段崩」与「播放阶段崩」。
- **内存与异常退出**：`item ready / FAILED / play end` 均记录 `mem=...MB`（`task_vm_info.phys_footprint`）；新增前台会话标记 `session.alive`（退到后台即清除），若下次启动发现上次前台会话既无崩溃信号也没正常退后台，则记录 `previous run ended without clean backgrounding ...`，用来区分 jetsam 内存被杀 / watchdog 与信号崩溃。

### 4. 自检

`SelfTest` 新增断言：HLS 属性解析 / 变体筛选 / 4K HDR / 4K SDR / Dolby 拦截 / 媒体清单不误判、Dolby 与 VVC 编码拦截、`PlayerGestureMath` 5 组手势计算。

### 5. CI 实测结果（v1.6.0，run 52551510133）

详细报告见 `dist/v1.6.0-自检报告.md`，逐页截图见 `dist/ui-probe-v1.6.0/`。

| 项目 | 结果 |
| --- | --- |
| 模拟器编译检查 | **通过**：新增/改动的 9 个 Swift 文件一次编译通过（x86_64 + arm64），0 错误 |
| 内嵌 CPython | `3.13.18`；四步 OK，`SELFTEST pythonSummary = ok` |
| 纯逻辑断言 | **80 条实际执行全部 PASS**，0 FAIL，`SELFTEST logicSummary = ok`（新增 13 条：Dolby/VVC 2、HLS 主清单 6、手势计算 5） |
| 全屏横屏 → 恢复竖屏 | `ROTATE-PROBE` 四行证据：enter(1/2) → after enter(3/24) → after return(1/2) → after dismiss(1/2) |
| UI 探针 | 8 页（home/detail/player/settings/records/following/search/rotate）全部 `ALIVE`、attempt 1 截图全过、0 崩溃报告；新版播放页控制条（进度条/锁定/更多菜单/倍速胶囊）截图确认渲染正确 |
| 播放探针 | `probe.mp4`：`probe: avc1 640x360 24.0fps dur=6s problem=none` → `stage: ready` → `item ready dur=6.0 mem=40MB` |
| 设备包 | `1.6.0(8)`，22,109,464 bytes；`UIBackgroundModes [audio]`；69 `.framework` / 68 `.fwork` / 0 `.so` / 19 项 `site-packages` / 无 `_CodeSignature` |

**本轮 CI 排障**：run 40 attempt 2 跑到第 11 步「Package IPA」时撞上 `timeout-minutes: 30`（xcodegen 安装 ~7 分钟 + 模拟器冒烟 ~14 分钟 + 设备包 ~6.5 分钟，总时长超过 30 分钟）被系统取消；run 41 两次排队 15 分钟拿不到 `macos-15-intel` runner 被取消（注解 `The job was not acquired by Runner of type hosted even after multiple attempts`），`rerun-failed-jobs` 后 attempt 2 拿到 runner 并 12/12 步全绿。已将 `timeout-minutes` 提到 50、xcodegen 已安装则跳过 brew，并放宽冒烟日志的 grep（含 `hls probe` / `hls guard` / `resolve`）。

## v1.5.0：全屏播放返回恢复竖屏 + 直播 `$线路名` 后缀修复（参考 MarcoMovie）

### 1. 全屏播放返回后整页残留横屏（修复）

根因：v1.4.0 的 `toggleOrientation()` 直接 `requestGeometryUpdate` 到横屏，退出播放页时没有任何地方把方向收回来；而 `Info.plist` 允许 iPhone 横屏，于是全屏返回后首页 / 详情 / 设置全都停在横屏。

- 新增 `Core/AppOrientation.swift`：`AppDelegate` 通过 `application(_:supportedInterfaceOrientationsFor:)` 统一声明当前允许方向（参考 MarcoMovie `CinemaPlayerViewController` 的 `preferredOrientationMask` 做法）。iPhone 平时只允许竖屏，播放页点「全屏」时临时放开横屏；iPad 继续全方向。
- 切换方向前遍历 `rootViewController → presentedViewController` 调用 `setNeedsUpdateOfSupportedInterfaceOrientations()`，再 `requestGeometryUpdate`，失败时记录日志；`returnToPortrait()` 在 0.45s 后再兜底检查一次（关闭全屏页转场期间系统可能丢弃几何请求）。
- `PlayerView`：`toggleOrientation()` 改走 `AppOrientation`；`closePlayer()`（返回按钮）与 `cleanup()`（页面消失兜底）都会把全屏横屏收回来再 dismiss。
- CI 新增 `-tvbox-ui-probe=rotate`：走真实 `fullScreenCover` 路径执行「进入横屏 → 恢复竖屏 → 关闭」，控制台输出 `ROTATE-PROBE ... sceneOrientation=...`（1 竖屏 / 3、4 横屏），冒烟日志直接能看到每个阶段的方向。

### 2. 直播地址 `$线路名` 后缀导致 404 / CoreMedia 失败（内核修复）

用户日志里反复失败的都是这种地址：

`https://bp-resource-dfl.bestv.cn/148/3/video.m3u8$LR•IPV4•2『线路1』`

`$` 之后是直播源给线路起的标注（clun.top 的 `lib/iptv.m3u` 里 5227 条带 `$` 的地址全是这种），不是地址的一部分；原样交给 AVPlayer 必然 404（带 `?query` 的还会把 query 搅乱，表现为 `CoreMediaErrorDomain 1718449215`）。`LiveParser` 之前把整行当 URL。

- `PlayURL.splitLineSuffix(_:)` / `cleanPlaybackURL(_:)`：拆出干净地址和线路名；仅在 `$` 前是 http(s) 地址且 `$` 后含非 ASCII（`•`、`『』`、中文线路名）时判定为标注，`?token=a$b` 这类真实查询参数不受影响。
- `LiveParser`：M3U 与 TXT 两种格式都剥离后缀，`LiveChannel.line` 保留线路标注。
- `PlayListParser`（点播 `名称$地址`）与 `PlayerView.loadAndPlay` / 历史记录在播放入口再兜底清理一次。

### 3. 自检

`SelfTest` 新增 9 条断言：`PlayURL.line-suffix.*`（纯路径后缀 / 带 query 后缀 / 保留 query 里的 `$` / 直链判定）、`PlayListParser.episode-line-suffix`、`LiveParser.line-suffix.*`、`LiveParser.txt-line-suffix`。

### 4. CI 实测结果（v1.5.0，run 52527049574）

详细报告见 `dist/v1.5.0-自检报告.md`，逐页截图见 `dist/ui-probe-v1.5.0/`。

| 项目 | 结果 |
| --- | --- |
| 模拟器编译检查 | **通过**：`AppOrientation.swift`、`PlayerView`、`LiveParser`、`Models`、`SelfTest` 全部编译通过（x86_64 + arm64） |
| 内嵌 CPython | `3.13.18`；`tvbox_init` + `home / category / detail / play` 四步 OK，`SELFTEST pythonSummary = ok`；bundle 资源 6/6 |
| 纯逻辑断言 | **67 条实际执行全部 PASS**，0 FAIL，`SELFTEST logicSummary = ok`；新增 9 条线路后缀断言全部 PASS（含 `?key=...&authid=0$LR•IPV4•7『线路1』` 剥离后保留完整 query） |
| 全屏横屏 → 恢复竖屏（本次核心） | `-tvbox-ui-probe=rotate` 走真实 `fullScreenCover`：`ROTATE-PROBE enter landscape: sceneOrientation=1 mask=2` → `after enter: sceneOrientation=3 mask=24`（横屏）→ `after return portrait: sceneOrientation=1 mask=2` → `after dismiss: sceneOrientation=1 mask=2`；`playback.log` 同步记录 `orientation: request mask=8 allowedLandscape=true from=1` / `orientation: request mask=2 allowedLandscape=false from=3`，**关闭播放页后页面保持竖屏** |
| UI 探针 | 8 个页面（home/detail/player/settings/records/following/search/rotate）全部 `ALIVE`、截图有效、**0 崩溃报告**，`crash-pending.txt` 为 0 字节 |
| 播放探针 | `probe.mp4` 链路仍正常：`stage: probe` → `probe: avc1 640x360 24.0fps dur=6s problem=none` → `stage: ready` → `item ready dur=6.0` |
| 设备包 | `1.5.0(7)`，22,028,328 bytes；69 个 `.framework`、68 个 `.fwork`、0 个 `.so`、19 项 `site-packages`、无 `_CodeSignature` |

## v1.4.0：4K 解码层面排查工具 + 全量逻辑/UI 自检

### 1. 解码器层面：播放前探测（`Core/MediaProbe.swift`）

每次播放前（HLS 除外）先用 `AVURLAsset` 异步读轨信息，写进诊断日志，并拦下已知原生播放器处理不了的组合：

| 探测项 | 来源 | 处理 |
| --- | --- | --- |
| 视频编码 fourcc | `CMFormatDescriptionGetMediaSubType`（`hvc1` / `hev1` / `avc1` / `av01` / `vp09` / `mp4v` …） | `av01`/`vp09`/`mp4v` 等直接提示「编码不支持，换线路/清晰度」，不再交给 AVPlayer 硬解 |
| `hev1` 标记的 HEVC | 同上 | Apple 播放器只支持 `hvc1`，给出明确提示（这类 MP4 在国区「4K 网盘」资源里很常见） |
| 位深 / 色彩传递函数（HDR） | `kCMFormatDescriptionExtension_BitsPerComponent`、`..._TransferFunction`（PQ / HLG） | 设备 `AVPlayer.eligibleForHDRPlayback == false` 时提示不支持 HDR |
| 分辨率 / 帧率 / 音频编码 / 时长 | `CMVideoFormatDescriptionGetDimensions`、`nominalFrameRate`、音频轨 fourcc | 记入日志；≥3000px 标注 `[4K]` |

探测失败（网络/容器异常）不拦截，交给 AVPlayer 自己尝试并报错；`PlayURL` 判定为 m3u8 的跳过探测。

### 2. 应用内诊断日志 + 崩溃现场（`Core/Diagnostics.swift`、`Core/tvbox_crash.c`）

- 日志目录 `Documents/TVBoxLogs/`，`Info.plist` 开启 `UIFileSharingEnabled` + `LSSupportsOpeningDocumentsInPlace` → 可在「文件」App → 我的 iPhone → TVBox 里直接看到，也可在 **设置 → 诊断日志** 里查看并「分享诊断日志」。
- `playback.log`（≤400KB 自动轮转）记录：每次播放的短地址（query 只记长度，不落 token）、请求头 key、探测结果（编码/分辨率/位深/HDR/帧率/音频/时长）、`item ready / FAILED`、`AVPlayerItemErrorLog` / `AVPlayerErrorLog`（HTTP 状态、errorDomain、errorComment）、切集与退出时的位置。
- 崩溃现场：`tvbox_crash.c` 安装 `SIGSEGV/SIGBUS/SIGABRT/SIGILL/SIGFPE/SIGSYS/SIGTRAP` 处理器，崩溃时把「信号号 + 当时阶段（probe / starting / ready / failed …）+ `backtrace` 符号」写进预先打开的 `crash-pending.txt`；`NSSetUncaughtExceptionHandler` 记录 ObjC 异常。下次启动自动归档为 `crash-<时间>.txt`（保留最近 3 份）。
- **若 4K 仍闪退**：装 v1.4.0 → 复现 → 打开 **设置 → 诊断日志 → 分享诊断日志** 发出来。`playback.log` 里 `probe:` 那一行就是该视频的编码/位深/HDR，`crash-*.txt` 里有信号与调用栈，能直接区分是「解码器崩溃」还是「内存被杀（无 crash 文件、日志停在某一步）」。

### 3. 逻辑自检（`-tvbox-selftest`，CI 每次跑）

`SelfTest.run()` 在首页启动时跑完内嵌 Python 四步后，再执行 50+ 条断言，逐条输出 `CHECK PASS/FAIL`，末尾输出 `SELFTEST logicSummary = ok|failed(n)`：JSONSanitizer（注释/尾随逗号）、JSONValue 各访问器与编码回环、`PlayListParser`（线路/剧集/无 `$` 命名/空输入/默认线路名）、`PlayURL.isDirect`、`resolveURLString`/`normalizeExtString`、`HTMLUtils.strip`、`playerTimeText`/`progressPercent`/`ratingOf`、`LiveParser`（M3U/TXT）、`TVBoxConfig` 解析与 `stats` 七元组、`EngineContext.resolvedAPI/resolvedExt`、XBPQ DSL（`evalField` 属性/文本、`md5Hex`、`base64Decode`、`splitTop`、`subExtractAll`）、`MediaInspector` 编码判定、`Diag.shortURL` 脱敏。

### 4. UI 逐页自检（CI 截图）

`-tvbox-ui-probe=<page>` 用假数据盖上指定页面，CI 依次安装启动并截图 7 张：`home / detail / player / settings / records / following / search`，连同控制台、`crash`、App 内 `Documents/TVBoxLogs` 一起作为 `simulator-smoke-report` 产物。播放页探针用 CI 现场用 `AVAssetWriter` 生成的 6 秒 H.264 测试视频（`probe.mp4`）真实走一遍「探测 → 播放 → 解码渲染」，并在自检模式下保持控制条可见以便截图核对。

### 5. 顺手修的逻辑问题

- 首页 Hero 轮播原来用 `Timer.publish` 作为 View 存储属性，每次 body 重算都会新建 publisher 重置计时；改为 `.task(id:)` 循环，剧集数或首条变化时才重启。
- `AppStore.load()`：存档文件存在但解码失败（旧版本/损坏）时原来会让 `entries` 保持为空、首页卡在「还没有配置源」；现在会备份为 `state.json.bak` 并回退到预置配置源。
- 播放页：`loadAndPlay` 引入播放令牌（`playToken`），探测期间退出页面/切集后不会再启动过期的播放任务。

### 6. CI 实测结果（v1.4.0，run 52446183056）

详细报告见 `dist/v1.4.0-自检报告.md`，逐页截图见 `dist/ui-probe-v1.4.0/`。

| 项目 | 结果 |
| --- | --- |
| 模拟器编译检查（Xcode 16 / Swift 5 / C） | **通过**：v1.4.0 新增的 `MediaProbe.swift`、`Diagnostics.swift`、`tvbox_crash.c`、`SelfTest` 逻辑断言全部编译通过 |
| 内嵌 CPython | `3.13.18`；`tvbox_init` + `home / category / detail / play` 四步全部 OK，`SELFTEST pythonSummary = ok`；bundle 资源检查 6/6 存在（含 `bootstrap.js`、`Python.framework`、`tvbox_bridge.py`、`base/spider.py`、`Crypto/Cipher/AES.py`、`lxml/etree.py`） |
| 纯逻辑断言 | **58 条实际执行全部 PASS**（源码 62 个断言点，4 个为互斥 `if/else` 分支；12 组：JSON 清洗/访问器、播放列表、直链判定、相对地址、HTML 清理、小工具、直播源、配置解析与 stats、XBPQ DSL、解码器判定、日志脱敏），`SELFTEST logicSummary = ok`，`CHECK FAIL` 0 条 |
| 逐页 UI 探针 | 7 个页面（home/detail/player/settings/records/following/search）全部 `ALIVE`、截图全部有效（截图前用 ImageIO 判定 App 已进入前台，**7/7 attempt 1 通过**）、**0 崩溃报告**，`crash-pending.txt` 为空；首页 Hero/海报墙、深色详情页（与参考截图一致）、播放页控制条、设置（含「诊断日志」入口）、记录、追剧、搜索结果海报网格均确认渲染正确 |
| 播放探针视频 + 解码链路 | CI 现场用 `AVAssetWriter` 生成 6 秒 H.264 `probe.mp4`（123,470 bytes）并放入 App 包；`playback.log` 实测链路：`stage: probe` → `probe: avc1 640x360 24.0fps audio=? dur=6s problem=none` → `stage: starting` → `stage: ready` / `item ready dur=6.0`，即「读轨 → 编码判定 → AVPlayer 解码渲染」真实跑通，无 `item FAILED` |
| 设备包 | `1.4.0(6)`，21,192,022 bytes；69 个 `.framework`、68 个 `.fwork`、0 个残留 `.so`、19 项 `site-packages`（含 lxml/pyquery/base/Crypto）、无 `_CodeSignature` |

关于 4K 闪退的结论：iOS 原生播放器（AVFoundation）并没有「4K 分辨率」本身这个崩溃条件，4K 资源常见的真实死因是**编码/容器组合**（`hev1` 标记的 HEVC、`av01`/`vp09`、10bit HDR、非常规 fourcc）与**大文件缓冲/WKWebView 自动解码导致的内存被杀**。v1.3.0 已处理后者（`preferredForwardBufferDuration = 8`、AVPlayerLayer 替代 VideoPlayer、WKWebView 禁自动播放 + `v.pause()`/`preload='none'`）；v1.4.0 补上前者：播放前读轨信息，把注定解不了的流在交给 AVPlayer 之前拦下并给出明确文案，同时把编码/位深/HDR/帧率与崩溃现场写进 `Documents/TVBoxLogs`，真机复现后可直接从 **设置 → 诊断日志** 判定是解码器不支持还是 jetsam 内存被杀。

**CI runner 排障记录**：`macos-14` 标签解析成 `macos-14-arm64-us-default`，该账号/仓库下不被支持，新 run 会在 2 秒内被取消（check-run 注解 `The configuration ... is not supported`）；`macos-15` arm64 池受容量限制（注解 `Due to capacity constraints...`），排队 15 分钟后被判失败；最终改到 **`macos-15-intel`** 池，任务立刻拿到 runner。工作流同时加了 `concurrency` 组，避免重复 push 堆积排队任务。

## v1.3.0：详情页 / 播放页重做，4K 播放闪退处理

### 1. 详情页（按参考截图重做，深色风格）

- 背景：近黑底 + 顶部海报高斯模糊（渐隐到黑），进入页面自动切深色（`preferredColorScheme(.dark)`，状态栏变白）。
- 顶部：左「返回」圆钮、右「换源」圆钮（半透明圆底 + 白色图标）。
- 头部：左侧 3:4 圆角海报（112×158，描边 + 投影）；右侧依次为
  - 绿色胶囊标签：`● 线路名/站点名 ↻`（多条线路时点按弹出线路菜单切换；截图里的「[网盘]多多免登录夸克」）
  - 片名（25pt heavy，两行）
  - 副标题：`共 N 集 · 备注 · 年份 · 地区`
- 操作行：白色胶囊「▶ 立即播放 / 继续播放」（占满剩余宽度）+ 三个 54pt 圆形按钮：收藏（红心）、追剧（日历）、刷新。
- 选集：`✦ 选集  共 N 集` + 倒序切换圆钮 + `全部选集 ›` 绿色胶囊；三列剧集方块 `EpisodeTile`（两行居中，14pt 圆角，暗色半透明底，当前集高亮描边）。
- 其下为导演 / 主演 / 简介（4 行折叠 + 展开），全部深色排版。
- 修复：倒序时点击剧集记录的集数下标错误（以前直接用了显示序号）。
- 解析方式面板、追剧面板、「全部选集」面板统一深色。

### 2. 播放页（全新自绘）

- 视频层：`AVPlayerLayer`（`PlayerLayerView`，`resizeAspect`）替代原来的 `VideoPlayer`；自动配置 `AVAudioSession.playback`（静音键不再把视频变哑）。
- 控制条（3.6 秒自动隐藏，点画面切换显示）：
  - 顶部渐变：返回圆钮 + 片名 + 当前集名；
  - 中间：播放/暂停大圆钮（缓冲中显示转圈）；
  - 底部渐变：`当前时间 ─ 进度条(可拖动) ─ 总时长`；播放/暂停、**下一集**（`forward.end.fill`，没有下一集时置灰）、**倍速**（0.75x / 1.0x / 1.25x / 1.5x / 2.0x）、**选集**（三列 `EpisodeTile` 面板）、**横竖屏**切换（`requestGeometryUpdate`）。
- 行为：KVO 观察 `AVPlayerItem.status` / `AVPlayer.timeControlStatus`，`AVPlayerItemDidPlayToEndTime` 自动播下一集、`FailedToPlayToEndTime` 与播放失败给出重试/关闭浮层；切集前保存上一集进度；退出/切集都会写入历史（位置 + 总时长）；隐藏状态栏与底部指示条。
- 详情页通过 `PlayerQueue` 把「当前线路全部剧集 + 解析闭包」交给播放页，播放页内即可切集/连播（需要解析线路才能播的集，会提示回详情页选择解析方式）。

### 3. 4K 播放闪退的处理

没有真机日志，无法 100% 确认这次闪退的调用栈，但按最可能的两个来源都做了处理：

1. **网页嗅探页解码 4K 视频把内存打爆（jetsam 杀进程）**：`WebPlayerView` 原来允许自动播放（`mediaTypesRequiringUserActionForPlayback = []`），嗅探用的 WKWebView 打开带 4K 视频的页面时会真的开始解码。现在改为 `[.all]`（禁止自动播放），并在注入脚本里发现 `<video>` 就记录地址后立即 `pause()`、设 `preload = 'none'`，不再在 WKWebView 里解码高码率视频。
2. **播放器侧大文件缓冲**：`AVPlayerItem.preferredForwardBufferDuration = 8` 限制预缓冲；`automaticallyWaitsToMinimizeStalling = true`；播放层换成 `AVPlayerLayer`（不再走 AVKit `VideoPlayer` 的控制层）。

若升级后播放 4K 仍闪退，请把 Crash 日志发来（设置 → 隐私与安全性 → 分析与改进 → 分析数据 → 找 `TVBox-*.ips`），按调用栈再定位。

### 4. 启动自检增强

- 启动参数 `-tvbox-ui-probe`：用内置假数据直接盖上一个详情页（`SelfTest.demoDetail`），CI 模拟器截图因此能看到新版详情页的实际渲染效果。
- CI 冒烟步骤现在带 `-tvbox-selftest -tvbox-ui-probe`，产出 `simulator-smoke-report`（含新版详情页截图）。

## v1.2.1：修复「进入 App 即闪退」

**现象**：真机安装 v1.2.0 后进入即退出（无提示）。

**定位过程**：先排除静态原因（源码无强制解包；IPA 内主程序与 `Python.framework` 均为 `arm64`、平台 `iOS`；`@rpath/Python.framework/Python` 与 rpath `@executable_path/Frameworks` 正确）。随后给 CI 加了「iOS 模拟器冒烟」：`simctl` 安装 → 启动 → 截屏 + 回收 `DiagnosticReports`；并给 App 加了启动自检开关 `-tvbox-selftest`（仅带此参数才执行），在模拟器里真正跑一遍内嵌 Python。结果**在模拟器里复现了同样的崩溃**：`EXC_BAD_ACCESS (SIGSEGV)`，`far=0x10`，`faultingThread=4`（非主线程）。

**根因**：`Sources/PythonBridge/tvbox_py.c` 的 `call_bridge()` 在 `PyGILState_Ensure()` **之前**调用 `pack_args()`（内部是 `PyTuple_New` / `PyUnicode_DecodeUTF8` 等 Python C API）。`tvbox_py_start()` 末尾已用 `PyEval_SaveThread()` 释放 GIL，此后在无 GIL / 无线程状态的情况下碰 Python C API 属于未定义行为，直接段错误。触发路径：首次启动 → 拉到 `tvbox-py` 配置 → 首页站点是 `.py` 蜘蛛 → 启动内嵌 Python → `tvbox_py_init` → 崩溃（进入后约 1–3 秒），表现即「进入就闪退」。任何使用 `.py` 站点的配置都会在打开该站点时崩。

**修复**：
- `call_bridge(func_name, count, values)` 改为**先 `PyGILState_Ensure()`，再在 GIL 内构造参数元组**、调用、释放；运行时就绪前直接返回错误 JSON，不碰 Python 对象。
- 增加分阶段日志（`[tvbox_py] start: …`、`[PyRuntime] …`，仅自检模式输出），便于以后定位。
- 版本升到 **1.2.1（build 4）**。

**验证（CI 模拟器，Debug）**：

```
SELFTEST python home OK = {"class":[{"type_id":"1","type_name":"电影"}]}
SELFTEST python category OK = {"list":[{"vod_name":"自检影片", …}]}
SELFTEST python detail OK = {"list":[{…"vod_play_from":"线路1","vod_play_url":"第1集$http://example.com/a.m3u8"}]}
SELFTEST python play OK = {"parse":1,"url":"http://example.com/a.m3u8"}
SELFTEST python version = 3.13.18 (main, Dec 21 2026, …)
SELFTEST pythonSummary = ok
```

启动后 38 秒仍存活、无崩溃报告；`tvbox_py.c` 另用 CPython 3.13.14 真实头文件以 `-std=c11 -Wall -Wextra -Wpedantic` 编译 0 警告。

**CI 新增**（`.github/workflows/build-ipa.yml`）：`Smoke test on iOS Simulator` 步骤——安装 Debug 模拟器包 → `simctl launch --console-pty … -tvbox-selftest` → 第 15/30/38 秒截屏并检查进程存活 → 回收控制台日志与 `~/Library/Logs/DiagnosticReports/TVBox*.ips`，产物 `simulator-smoke-report`。以后每次推送都会顺带跑一遍内嵌 Python 自检，这类崩溃不会再漏到真机。

## 界面（v1.2.0：AVBox 风格重做）

参考 [XiaochangXu/AVBox](https://github.com/XiaochangXu/AVBox)（Material 3 / COUI 的 Flutter 系多平台 TVBox）的布局与交互重做了 SwiftUI 界面：浅色底 + 玻璃胶囊 + 底部悬浮导航。

- **主框架**：底部玻璃胶囊导航「首页 / 记录 / 直播 / 追剧 / 设置」＋ 右侧圆形搜索按钮（直播全屏打开，搜索以全屏页承载并可带初始关键词）；各页签根页面自持导航栏，进入详情等二级页时自动消失。
- **首页**：全屏 Hero 大图轮播（自动切换 + 圆点指示）＋ 顶栏玻璃胶囊「当前站点 · 首页」（点开切换配置源 / 首页站点）＋ 站点、刷新、搜索三个圆钮；Hero 下方为分类胶囊行与三列海报网格（评分样式 remarks 显示为白色角标）；默认首页站点优先选采集接口（快），可随时切换。
- **详情页**：顶部整屏海报 + 渐隐到页面底色，叠放评分 / 片名 / `备注 · 年份 · 地区` / 类型；白色胶囊「播放 / 继续播放」＋ 四个圆形操作（追剧、收藏、换源、刷新）；简介、导演 / 主演；选集区为线路下拉（粗体标题 + ⌄）、`倒序/正序`、`全部`（弹出全部选集面板）、序号圆圈行、以及两列剧集卡片（16:9 缩略图 + `E01` 角标 + 剧集名）。解析方式 / 网页嗅探 / 换源搜索等原有播放流程全部保留。
- **记录**：大标题 + 右上编辑 / 删除圆钮，分段「历史 / 收藏」。历史卡片：海报、片名、`第 12 集 · 看到 81%`、蓝色进度条 + 百分比、`5 分钟前 · 站点名`，右侧圆形播放键（带 `resume` 路由直达详情并自动续播）；收藏为 2/3 列海报网格。编辑态多选删除，非编辑态点垃圾桶询问清空。
- **追剧**：按「本周 / 周一…周日」筛选（星期胶囊带当天的更新数量角标），卡片展示片名、更新排期（`每周一、周四 21:00 更新`）、观看进度（有历史时）或「还没开始看」。详情页「追剧」打开底部面板（当时会随对 AVBox 的理解打开 —— 实际为 `FollowEditorSheet`）：选星期 + 小时，可取消追剧；数据存入 `FollowItem`（随配置删除一并清理）。
- **设置**：大标题 + 搜索框（过滤设置项）+ 应用卡片 + 分组卡片：点播（配置源管理 + 引擎覆盖统计）/ 直播 / 外观设置 / 播放设置 / 偏好设置；第二组：数据管理 / 清除缓存（显示占用）/ 关于。
  - 外观设置：外观模式（跟随系统 / 浅色 / 深色，色彩自适应）、6 种主题色、收藏海报列数（2/3 列）——全部即时生效（`AppSettings` + `Palette.accent` 计算属性）。
  - 播放设置：默认解析线路；偏好设置：默认启动页（首页/记录/追剧/设置）。
  - 数据管理：清空观看历史 / 收藏 / 追剧（带确认）、清除缓存。
- **直播 / 站点列表 / 聚合搜索**：沿用原有逻辑并改为浅色卡片样式；站点页仍支持分类胶囊、筛选菜单、触底翻页。
- 新增文件：`Core/AppSettings.swift`、`Features/Components/AppRoute.swift`、`Features/Records/RecordsView.swift`、`Features/Following/FollowingView.swift`；重写 `Components`、`HomeView`、`DetailView`、`SearchView`、`SettingsView`、`RootView`；`Store` 增加追剧持久化与批量删除收藏。
- 已知：界面无真机截图验证（Windows 环境无法运行模拟器），布局细节以编译通过 + 逻辑走查为准；深色模式使用同一套自适应色板。

| 配置 | 站点总数 | 采集接口（原生） | JS 蜘蛛（JavaScriptCore） | Python 蜘蛛（内嵌 CPython 3.13） | XBPQ 规则（原生 Swift） | 需 Java 插件（置灰） | 可用率 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `tvbox-py`（zc1230，jsDelivr） | 184 | 0 | 0 | 184（全部 `.py`） | 0 | 0 | **184 / 184**（实际可加载 171，见下） |
| `牛虎 TVBox`（niubihu1，gh-proxy） | 197 | 22 | 10 | 11 | 27 | 127（`csp_AppV7`、`csp_Bili` 等） | **70 / 197** |
| `clun.top/box.json` | 110 | 33 | 6 | 43 | 20 | 8（分隔占位条目） | **102 / 110** |

- 三条配置合计 **356 / 491** 个站点由内置引擎承载（此前为 71）。
- `tvbox-py` 的 184 个 `.py` 里：**171 个**可正常加载；12 个是 Jython 2.7 / T4 契约（`import java/t4/android`），1 个在 `init()` 里做了在线请求后解析失败——这 13 个会在调用时返回明确错误。
- `box.json` 剩余 8 个是 `--- 1 ---` 这类分组占位（无 `type/api`）。

## 功能

- **配置源**：预置三条地址；支持添加/刷新/删除/切换；缓存原文；相对路径（`./js/…`、`./lib/…`、`./py/…`）按配置地址补全；解析前清洗注释与尾随逗号。
- **首页**：站点网格（彩色=内置引擎可用，灰色=需 Java 插件并点按提示原因）、搜索筛选、继续观看、收藏。
- **站点页**：分类胶囊、筛选菜单、海报网格、触底翻页、下拉刷新。
- **详情页**：简介、多线路、选集、收藏、继续观看。
- **播放**：AVPlayer；非直链 → 解析线路（`type 1` 先取 JSON 直链）/ 网页嗅探（WKWebView 注入脚本捕获 m3u8/mp4/flv）→ AVPlayer；Python 蜘蛛返回的 `header` 通过 `AVURLAssetHTTPHeaderFieldsKey` 附带。
- **聚合搜索**：当前配置全部可搜索站点并发（最多 6 路）增量展示。
- **直播**：M3U 与 TVBox 文本源，分组展示。
- **设置**：引擎覆盖统计、默认解析线路、清空数据、关于。

## 引擎架构

```
Sources/Engine/
  SpiderEngine.swift   协议 / SiteKind（cms·js·py·xbpq·unsupported）/ 解析线路
  CMSEngine.swift      苹果 CMS 采集接口
  JSEngine.swift       JavaScriptCore + ESM 打包（drpy2 / JS0）
  PySpiderEngine.swift Python 蜘蛛（调 PyRuntime，映射返回 JSON）
  PyRuntime.swift      嵌入式 CPython 生命周期与超时保护
  XBPQEngine.swift     csp_XBPQ 规则引擎（原生 Swift DSL）
Sources/PythonBridge/
  tvbox_py.h / .c      Python C API 嵌入层：PyConfig 启动、GIL 管理、参数封送
Resources/python/      被安装进 App 的 site-packages（约 3.6M）
  tvbox_bridge.py      Swift ⇄ Python 入口：tvbox_init / tvbox_run
  base/spider.py       tvbox-py 蜘蛛基类（fetch、getProxyUrl、localProxy、缓存、日志…）
  _tvbox_aes.py        纯 Python AES / RC4
  Crypto/              PyCryptodome 兼容子集（AES-ECB/CBC/CTR、ARC4、Padding、RSA/PKCS1_v1_5）
  cryptography/        cryptography 兼容子集（Cipher / algorithms.AES / modes.CBC·CTR·ECB）
  lxml/                lxml.etree 兼容子集（纯 Python HTML 解析 + XPath 子集）
  pyquery/             pyquery 兼容层（基于 bs4 的 PyQuery）
  requests urllib3 idna chardet certifi bs4 soupsieve   官方纯 Python 版本
Resources/bootstrap.js  JS 宿主桥接（req / local / pdfh / pdfa / pd …）
```

### 1. 内嵌 Python（tvbox-py 契约）

- 运行时使用 [Python-Apple-support](https://github.com/beeware/Python-Apple-support) 的 `Python-Apple-support 3.13-b20`（`Python.xcframework` + 标准库），由 `ios/scripts/fetch_python_xcframework.sh` 下载，`ios/scripts/install_python_runtime.sh` 在 Xcode 构建阶段完成：拷入 `python/lib/python3.13` 与 `lib-dynload` → 把每个 `.so` 扩展改造成 `Frameworks/*.framework`（iOS 只允许从 Frameworks 加载代码，并写入 `.fwork` / `.origin` 标记）→ 复制 `Resources/python` 到 `site-packages`。
- 启动（`tvbox_py.c`）：`PyConfig_InitPythonConfig` → `isolated=1 / write_bytecode=0` → `home=<bundle>/python` → `Py_InitializeFromConfig` → 把 `site-packages` 插入 `sys.path[0]` → `PyImport_ImportModule("tvbox_bridge")` → `PyEval_SaveThread()`。之后每次调用 `tvbox_py_run(key, api, source, ext, action, params_json)`，C 层用 `PyGILState_Ensure` 进入、调用 Python 函数、把结果 UTF-8 字符串带回 Swift 释放。
- Swift 侧 `PySpiderEngine`（actor）：按 URL 下载并缓存 `.py` 源码（`Task` 去重）；把 `home / category / detail / search / play` 序列化成 JSON 交给 `tvbox_bridge.tvbox_run`；`PlayResolution.headers` 解析返回的 `header` 字段。`PyRuntime` 对单次调用设 45–60 秒超时（首次写 `continuation` 者生效）。
- Python 侧 `tvbox_bridge.py`：首次访问某站点时编译源码、找到 `class Spider`、实例化并 `init(ext)`；按 action 调用 `homeContent / categoryContent / detailContent / searchContent / playerContent`；把 `JSON 字符串` 结果解析回对象；捕获所有异常并返回 `{ok:false,error,trace}`；`init` 失败会缓存错误，不反复重试。
- 依赖替代：
  - `requests`（102 个蜘蛛使用）→ 官方纯 Python 版 2.32.3 + `urllib3 2.2.3` + `idna` + `certifi` + `chardet`（未装 `charset_normalizer`，requests 自动回退 chardet）；`BS4`（15 个）→ `beautifulsoup4 4.12.3` + `soupsieve`，`BeautifulSoup(..., "lxml")` 在没有真正的 lxml 时运行时回退 `html.parser`，且 `bs4/builder/__init__.py` 加了一个补丁：只有 `etree.LXML_VERSION` 存在才启用 bs4 的 lxml 构建器（否则会被内置的 lxml 兼容层"骗"过去）。
  - `Crypto`（20 个：`AES` 23 处、`ARC4`、`Padding`、`RSA`/`PKCS1_v1_5` 各 1）与 `cryptography`（6 个：`Cipher/AES/CBC·CTR`）→ 纯 Python 实现（AES 与 RC4 已用 NIST 测试向量校验）。
  - `lxml`（8 个站点 `from lxml import etree`）与 `pyquery`（2 个站点 `from pyquery import PyQuery`）→ 自写兼容层：
    - `lxml/etree.py`：纯 Python 的 HTML 解析器（基于标准库 `html.parser`，带隐式闭合与脚本/样式原文处理）建树，节点提供 `tag / attrib / text / tail / get() / xpath() / itertext() / text_content() / iter() / getparent() / find() / findall() / findtext()`；`etree.HTML / HTMLParser / tostring / fromstring / parse`。
    - XPath 子集：`/ // . .. @attr text() *`，轴 `child / descendant / self / parent / attribute / ancestor / sibling`；谓词 `[@a="v"]`、`[contains(@class,"x")]`、`[contains(text(),"x")]`、`[not(self::label)]`、`[.//img and .//a]`、`[3]`、`[last()]`、`[contains(concat(" ", normalize-space(@class), " "), " x ")]`；`= != < > <= >=`、`and / or`、`|` 并集（按节点身份去重）、`$var`（`xpath(expr, id=...)`）；函数 `contains / starts-with / ends-with / string / concat / normalize-space / substring* / string-length / position / last / count / name / not / number / round / floor / ceiling / sum / translate / lower-case / upper-case`。
    - `pyquery/__init__.py`：基于 bs4 的 `PyQuery`（`pq(html)`、`d(sel)`、`.items()`、`.find()`、`.attr()`、`.text()`、`.eq()`、`len()`、可迭代/可索引）。
    - `lxml_test.py` 覆盖 71 条断言（选择器、谓词、并集去重、变量、`..`、`not(self::)`、`string()`、`tostring()`、pyquery 行为、以及 37电影网/厂长影视式的 `concat+normalize-space` 类名匹配）全部通过。
  - **不支持**：Jython/T4 蜘蛛（12 个，依赖 `java`/`t4`）、原生扩展、代理型 `localProxy`（`getProxyUrl()`/`proxyUrl()` 返回空串，蜘蛛会走直连分支；依赖本地代理改写图片/密钥的少数源会缺图或失败）、`spider.jar` 类扩展；lxml 侧不支持的 XPath 语法（命名空间轴、部分函数等）会抛 `XPathError`。
- 已做验证（本地 CPython 3.13 + 同一份 `Resources/python`）：
  - `research/pyspider_load_test.py`：184 个文件中 **171 个** 完成“编译→实例化→init”（12 个 Jython/T4、1 个 `init` 在线请求失败）；
  - `research/pyspider_lxml_smoke.py`（9 个 lxml/pyquery 站点，单站点子进程限时 75 秒）：7 个在 `home`/`category` 上拿到真实数据——vip影院 60/12、初见影视 60/45、剧踪影院 48/42、咕噜影视 0/25、视觉影院 0/72、飞快影视 0/40、影视大集合（pyquery）71/20；**37电影网、厂长影视** 的域名（`www.37dyw.com`、`www.hebeigoogle.com`）在本机网络下 TLS 连接直接失败（curl 也返回 000），未能线上验证，解析逻辑已用同结构的合成 HTML 在 `lxml_test.py` 中覆盖；
  - `research/pyspider_smoke.py`（4 个不同类型站点顺序执行）：普通 requests 源（黄瓜视频）`home/category` 成功；使用 `Crypto.AES` 的 R 星精选 `home/category` 成功；使用 `cryptography` CTR/CBC 的红果短剧 `home/category` 成功；bs4 源（六九影院）`home` 成功、`category` 返回 0 条（站点解析待查）。
- 未验证：Xcode 真机/模拟器上的 Python.framework 链接与 `install_python_runtime.sh` 实际执行结果（Windows 环境无法运行 Xcode）。

### 2. XBPQ 原生引擎（XBPQEngine.swift）

规则来自 `ext`（JSON 对象 / JSON 字符串 / JSON 文件地址，如 `clun.top` 的 `./js/s/飞快.json`）。引擎为纯 Swift，实现：

- **字段别名**：`主页url/首页推荐链接/网站地址/url`、`分类url/分类链接/分类页/class_url/cateUrl`、`搜索url/搜索链接`、`标题/图片/副标题/链接`、`主演/演员`、`影片年代/年份`、`影片地区/地区`、`影片类型/类型` 等，缺省值沿用常见模板（`title="&&"`、`data-original="&&"`、`</a>` 等）。
- **URL 模板**：`{cateId} {catePg} {area} {by} {class} {lang} {letter} {year} {wd}`；`;;` 标志位（`d` 倒序、`d0` 关闭倒序）；`[...]` 第一页独立地址模板；`起始页` 偏移；`;post;` 搜索 POST；`搜索模式 1`（截取模式）；`编码`（UTF-8 / GBK 解码）。
- **请求头**：`请求头` / `搜索请求头` 的 `Key$Value#…` 规则，`手机/电脑`、`MOBILE_UA/PC_UA/IOS_UA` 常量。
- **列表**：`二次截取` → `数组` → 逐项 `标题/图片/副标题/链接`（含 `链接前缀/链接后缀`、相对地址解析、图片/标题空值回退）。
- **详情**：`简介`（去标签）、`导演`、`主演`、`影片年代`、`影片地区`、`影片类型`、`图片`；line 解析：`线路二次截取/线路数组/线路标题` + `播放二次截取/播放数组/播放列表/播放标题/播放链接`，兼容两种形态：① `线路数组` 的每个块内自带播放列表（飞快、大白鲨）；② `线路数组` 只取线路名、剧集位于整页 `播放数组` 容器（毒舌）——后者按“真正含剧集的容器”与线路序号对应。
- **播放**：`跳转播放链接`（从播放页提取真实地址，支持 `urlDecode(Base64(var player_*url":"&&"))` 这类嵌套变换）；无该字段时把剧集地址当作最终地址；返回 `parse = !PlayURL.isDirect(url)`，并附带规则请求头。
- **搜索**：`搜索url`（含 `{wd}`、`{pg}`、`;post;`）、`搜索二次截取`、`搜索数组`、`搜索标题/图片/副标题/链接`（缺省回退 `数组` 与普通字段）。
- **筛选**：结构化 `筛选` 对象（复用 `CMSEngine.parseFilters`）或旧版 `类型/地区/语言/年份/字母/排序` + `*值` 字段（`||` 按分类分组、`&` 分隔、`*` 取名称、`2010-2025` 展开年份）。
- **DSL（XBPDsl）**：`+` 顶层拼接（忽略 `[]` `()` 内分隔符）；`&&`/`$$` 截取，`*` → `[^>]*?`、`**` → `[\s\S]*?`、其余正则转义，捕获组按“前缀通配组数 + 1”定位内容组；数值区间 `a&&b`（支持负数）；`[替换:a>>b#c>>d]`、`[包含:]`、`[不包含:]`、`[排序:]`、`[含序号:]`、`[不含序号:]`；`/regex/` 片段（去掉开头 `/`、匹配结果自带结尾 `/`，先在当前条目里找、找不到回退整页——用于 `/detail/+/&&"` 这类相对链接拼接）；`Base64(...)`、`urlDecode(...)`、`md5(...)`、`Base64` 整页解码、`时间戳`；转义 `\+ \( \) \[ \] \* \& \#`。
- **验证**：逻辑先在 `research/xbpq/xbpq_engine_proto.py` 原型中实现并实测：
  - `毒舌.json`：分类 18 条真实影片（名称/封面/链接正确）→ 详情（标题、简介、封面）→ 线路 `蓝光1`、剧集 `/play/436436-27-2991932.html` → 播放返回 `parse:1` 页面地址（该规则无 `跳转播放链接`，交给 App 嗅探/解析）；
  - `飞快.json` 的列表页实测发现**规则本身已过期**（站点改版后 `/voddetail` 链接只出现在“大家都在看”推荐位），这是规则失效而非引擎问题；`人人/农民/全网看/策弛` 等站点在当前网络下 TLS 握手被重置，未能验证；`星辰` 连接被对端关闭；`熊猫/秀儿` 页面可拉取但返回 0 条（规则/站点已变）。
  - Swift 版为逐行移植，只做了 `tree-sitter-swift` 语法检查（0 错误），**尚未在真机上联动验证**；如遇具体规则解析为空，可对照 `research/xbpq/rules/*.json` 与原型逐步定位。
- **未覆盖**：`首页` 数量、`热门推荐`、`多线数组`、`免嗅/嗅探词/过滤词`、`强制解析`、`短视频`、`域名跳转/发布页`、`搜索模式 0`（JSON 搜索）、`搜索后缀`、`二级截取` 等长尾字段；多数规则用不到，缺失时走合理默认。

### 3. JS 引擎（drpy2 / JS0）与采集接口

见 `Sources/Engine/JSEngine.swift`、`CMSEngine.swift`、`Resources/bootstrap.js`（与上一版一致）：ESM→脚本打包、宿主库暴露、`pdfh/pdfa/pd` 自研选择器、drpy 返回值归一化；Node 侧实测过 腾讯 / 芒果 规则与 `荐片.js`。本轮新增 `PlayResolution.headers`，为 JS/采集站点透传请求头（这些站点目前返回空）。

## 目录结构

```
ios/
  project.yml                     XcodeGen 描述（iOS 16+，链接并嵌入 Vendor/Python.xcframework，postCompile 安装 Python 运行时）
  scripts/fetch_python_xcframework.sh   下载 Python-Apple-support（CI 与本地首次构建都需先执行）
  scripts/install_python_runtime.sh     构建阶段：标准库 + .so→framework + site-packages
  TVBox/Info.plist
  TVBox/Resources/bootstrap.js
  TVBox/Resources/python/                base/、tvbox_bridge.py、_tvbox_aes.py、Crypto/、cryptography/、requests、bs4 …
  TVBox/Sources/
    App/  Core/  Features/  Engine/(CMSEngine, JSEngine, PySpiderEngine, PyRuntime, XBPQEngine)
    PythonBridge/tvbox_py.h, tvbox_py.c
.github/workflows/build-ipa.yml   macOS runner：拉取 xcframework → xcodegen → 模拟器编译检查 → 未签名设备包 → ipa artifact
research/                          分析脚本、测试原型与样例（不参与 App 构建）
  pyspider_load_test.py            184 个 Python 蜘蛛加载测试
  pyspider_smoke.py                4 个不同类型蜘蛛的功能冒烟
  pyspider_lxml_smoke.py           9 个 lxml/pyquery 站点的 home/category 冒烟
  lxml_test.py                     lxml/pyquery 兼容层 71 条断言
  simulate_python_phase.sh         用真实支持包 + rsync/plutil 替身跑 install_python_runtime.sh，验证构建阶段逻辑
  xbpq/xbpq_dsl.py, xbpq_engine_proto.py, rules/*.json, XBPQ_deobf.java
  samples/test_run.mjs, test_bundle.mjs, bootstrap.js   drpy2 Node mock 宿主
  tvbox-py/sources/…               184 个测试用 Python 蜘蛛源码
```

## 构建

### 方式一：GitHub Actions（无需 Mac）

推送到 GitHub（`main`/`master`）或手动触发 **Build unsigned iOS IPA**：依次拉取 `Python.xcframework`、`xcodegen generate`、模拟器编译检查、`CODE_SIGNING_ALLOWED=NO` 构建设备包、打包 `TVBox-unsigned.ipa` 上传 artifact。下载后用 Sideloadly / AltStore 以自有 Apple ID 自签安装。首轮编译若报错，优先看 Simulator 步骤日志（Swift/C 编译错误都在那里）。

### 方式二：macOS + Xcode

```bash
cd ios
sh scripts/fetch_python_xcframework.sh     # 需要：ios/Vendor/Python.xcframework
brew install xcodegen && xcodegen generate
open TVBox.xcodeproj                       # 选 Team / 改 Bundle ID 后真机运行
```

注意：`project.yml` 引用了 `Vendor/Python.xcframework`，**必须先执行 fetch 脚本**再 `xcodegen generate`。

### 已经做完的编译前检查（本机无 Xcode，用替代手段验证）

| 检查对象 | 手段 | 结果 |
| --- | --- | --- |
| `tvbox_py.c`（Python C 桥接） | 下载 NuGet 上的 CPython 3.13.14 Windows 头文件与导入库，用 `zig cc` 编译（`-std=c11 -Wall -Wextra -Wpedantic`） | **通过，0 警告**：`PyConfig_InitPythonConfig` / `PyConfig_SetBytesString` / `Py_InitializeFromConfig` / `PySys_GetObject` / `PyGILState_Ensure` / `PyEval_SaveThread` 等在 3.13 头文件中均存在且签名匹配 |
| `install_python_runtime.sh`（构建阶段安装 Python 运行时） | `research/simulate_python_phase.sh`：真实 3.13-b20 支持包 + `rsync`/`plutil` 替身，模拟 `SRCROOT` 与 `CODESIGNING_FOLDER_PATH`，跑 3 个场景（模拟器 `arm64 x86_64`、重复构建、设备 `arm64`） | **3 个场景全部通过**：68 个 `lib-dynload/*.so` → `Frameworks/*.framework`（68 个 `.fwork`、0 个残留 `.so`），`Info.plist` 的 `CFBundleExecutable` / `CFBundleIdentifier`（`com.example.tvbox.-heapq`）正确，`site-packages` 22 项就位。脚本已按官方 `install_dylib` 对齐：bundle id 下划线转连字符、`plutil -replace`、`codesign -o runtime` |
| 自研 Python 模块（21 个：`tvbox_bridge`、`base/spider`、AES、Crypto/cryptography/lxml/pyquery 兼容层） | `py_compile` | 21/21 通过；行为另有 `research/lxml_test.py` 71 条断言与 4 类站点冒烟 |
| Swift 源码（23 个文件约 5.4k 行） | `tree-sitter-swift` 解析 + 交叉核对：4 个引擎均满足 `SpiderEngine` 签名、`SiteKind` 的 `switch` 穷尽、`Vod`/`VodDetail`/`PlayResolution`/`Episode` 初始化参数、`stats` 7 元组使用点、`JSONValue` 的 case 与访问器 | 语法 0 错误；**类型检查/链接仍需 Xcode** |
| `Info.plist`、`project.yml`、`build-ipa.yml`、两个 `.sh` | `plistlib`、PyYAML、`sh -n` | 全部通过 |

**后续已在 GitHub Actions（macos-15 + Xcode 16）上验证**：模拟器编译检查与 Release 设备构建均通过（`CODE_SIGNING_ALLOWED=NO`）。首次运行只报了 1 个错误——`XBPQEngine` 缺少 `static let shared`——已修复（提交 `075118c`），另去掉 `JSEngine.bundle()` 里一处多余的 `try` 警告。产物检查：主程序与 68 个模块 framework 均为 `arm64`、`Python.framework` 含 `arm64` 切片、`lib-dynload` 68 个 `.fwork` 且无残留 `.so`、`site-packages` 22 项齐全、无 `_CodeSignature`（未签名，待自签工具重签）。

仍未验证：真机/模拟器上的实际运行（AVPlayer 播放、WKWebView 嗅探、内嵌 Python 运行时启动、XBPQ 引擎真机解析）。

已知边界：模拟器 `ARCHS` 同时含 `arm64 x86_64` 时两个切片的 `.so` 同名，后解压的会覆盖前一个（与官方脚本行为一致），此时 framework 只含后者架构；CI 的模拟器步骤是 Debug + 通用目标（Apple Silicon runner 上即 `arm64`），不受影响。若在 Intel Mac 上做双架构 Release 模拟器构建，请显式指定 `ARCHS=x86_64`（或 `ONLY_ACTIVE_ARCH=YES`）。

### 首次真实构建记录

- 仓库：<https://github.com/MIX77Q/tvbox-ios>（公开，`main` 分支），推送即触发 **Build unsigned iOS IPA**（macos-15 / Xcode 16 / XcodeGen）。
- 第一次运行 [52404122892](https://github.com/MIX77Q/tvbox-ios/actions/runs/52404122892) 在 *Compile check (iOS Simulator)* 失败，唯一错误是 `SpiderEngine.swift:129: error: type 'XBPQEngine' has no member 'shared'`；补上 `XBPQEngine.shared` 并清掉 `JSEngine` 的 `try` 警告后，运行 [52405259723](https://github.com/MIX77Q/tvbox-ios/actions/runs/52405259723) **全部通过**（12/12 步，约 90 秒编译）。
- 产物 `TVBox-unsigned-ipa` 已下载到 `dist/TVBox-unsigned.ipa`。
- 在别的机器上复现：`git clone https://github.com/MIX77Q/tvbox-ios.git`，或在 Actions 页手动 Run workflow；本地 Mac 步骤见上面「方式二」。

## 已知限制与路线图

- **Java 蜘蛛**：`csp_AppV7`、`csp_Bili`、`csp_PanWebShare` 等 127 个（config1）+ 0 个（box.json 除占位外已全部支持）仍无法运行；可继续在 Swift 里按站点逐个重写，或实现 Java 字节码解释器（不现实）。
- **Python 侧**：Jython/T4（12 个）、依赖本地代理的源、1 个 `init` 在线失败；`lxml` 兼容层只覆盖 XPath 子集（蜘蛛用到命名空间、XSLT、XSD 等高级特性时会失败）；iOS 上 `requests` 依赖 Python 自带 `_ssl`（OpenSSL），个别站点证书/协议兼容性可能与桌面不同；`socket.setdefaulttimeout(20)` 兜底，卡死的蜘蛛受 45–60 秒超时保护；部分蜘蛛自行把 `session.trust_env` 设为 `False`，会绕过系统代理直连（iOS 端无影响，仅影响在受限网络里做冒烟测试）。
- **XBPQ**：长尾规则字段（见上）与部分站点特殊结构可能解析为空；站长改版会导致规则过期（飞快.json 即为例）。
- **播放**：AVPlayer 仅支持系统解封装格式；不注入 `Referer` 到网页嗅探；无弹幕/字幕/投屏。
- **建议下一步**：① 用 Sideloadly / AltStore 把 `dist/TVBox-unsigned.ipa` 装到真机，验证新界面与播放、Python 运行时启动、XBPQ 解析；② 收集真实 XBPQ 站点解析为空的样本，对照 `research/xbpq/rules` 调 DSL；③ 为 Python 蜘蛛补 `localProxy` 本地 HTTP 服务（仅 3 个站点用到，优先级低）；④ 其余 127 个 Java `csp_*` 蜘蛛逐类手写（分布分散：`csp_Bili` 11、`csp_PanWebShare` 10、`csp_AppV7` 9 …）。

## 合规提示

本 App 不内置、不分发任何影视内容或源地址；预置的三条地址是使用方提供的示例。解析、嗅探、Python/JS 执行能力与通用浏览器 / 运行时类似，请仅用于你有权访问的内容，并自行确认所添加配置源与内容在所在地的合法性。
