# 视频数据来源、格式与播放方案（合规与技术边界）

## 一、合法可用的视频数据来源

### 1. 官方开放平台（推荐路径）
- **抖音开放平台 / 抖音小店开放能力**：面向开发者的官方接口需注册开发者、申请对应权限、按官方授权流程（OAuth/Access Token）获取用户授权内容；可访问的字段与接口以官方文档为准。
- 注意：私有 App 内的 `/aweme/v1/*` 是客户端私有业务接口，配合设备注册与风控签名使用，**不属于公开 API**；未授权不得在自研产品中调用，也不得复刻其鉴权流程。

### 2. 用户授权 / 自有内容
- 你自己拍摄、拥有版权的视频；
- 已获权利人书面授权的视频；
- 用户主动上传到你自有服务的内容；
- 明确以 CC0 / 公开授权协议发布、且授权范围覆盖手表端播放的素材。

### 3. 合法的分享与传递方式
- **系统分享 / 链接导入**：用户在 iPhone 端通过系统 Share Sheet 把授权视频链接/文件传给配套 App。
- **WatchConnectivity**：仅同步轻量元数据（收藏 ID、标题、封面索引、设置），**不要**通过它传大视频文件；大文件走自有服务/CDN 或 CloudKit。
- **CloudKit / 自有后端**：跨端云端同步收藏、进度、设置，手表与 iPhone 各自从服务拉取。
- 版权内容（音乐、影视、他人作品）不得未经授权抓取、缓存或在手表端播放。

## 二、Apple Watch 支持的视频格式

### 1. 编码与容器（Apple 设备 HLS / 媒体规范）
- 视频编码：**H.264/AVC**、**HEVC/H.265**（部分新机型）；H.264 建议 High Profile，级别不超过规范上限。
- 容器：MP4（fMP4 分段）、MPEG-TS；HLS 播放列表为 `.m3u8`，分片为 `.ts`/`.fmp4`。
- 音频：AAC-LC / HE-AAC；手表外放建议低码率立体声。

### 2. 手表端编码建议（Apple WKInterfaceMovie 官方建议值）
- 视频：H.264 High Profile，最高 30 fps，码率约 **160 kbps**；竖屏约 **208×260**，横屏 320×180。
- 音频：约 **32 kbps** 立体声；片段尽量短，以节省磁盘、电量与下载时间。

### 3. 网络请求方式
- **HLS 流式播放（首选）**：`AVPlayer` 直接指向 `.m3u8`，自适应码率、边下边播，适合手表弱网与省电。
- **MP4 直链**：可由 AVPlayer 播放；老式 WatchKit 媒体接口（`WKInterfaceMovie` / `presentMediaPlayerController`）对远程 URL 是**先整段下载再播放**，不支持自定义边下边播，且要求 `https`（ATS）。
- **网络栈**：`URLSession`（watchOS 可用）；手表可经配对 iPhone 代理、已知 Wi-Fi 或自身蜂窝联网。独立手表 App 不能把 WatchConnectivity 作为唯一数据源。
- 安全传输：视频/封面地址必须 `https`；自有服务需满足 ATS 要求。

## 三、AVPlayer 播放方案（跨平台共享）

### 1. 播放器装配（见 `Shared/Sources/VideoPlayer/PlayerManager.swift`）
- 单个 `AVPlayer` 复用：列表切换时 `replaceCurrentItem(with:)`，避免多实例耗电。
- 状态观察：`AVPlayerItem.status`（readyToPlay / failed / unknown）、播放结束通知、卡顿与缓冲。
- 进度：`addPeriodicTimeObserver` 回调当前时间/总时长，驱动进度条。
- 控制：`play()` / `pause()` / `togglePlayPause()` / `seek(to:)` / `stop()`。

### 2. 手表交互映射
| 操作 | 实现 |
|---|---|
| 上下滑动切换 | 分页/滚动手势 → `movePrevious/moveNext` → 换源播放 |
| 数码表冠 | `DigitalCrownRotation`（SwiftUI）或 `WKCrownSequencer`（WatchKit）→ 进度/滚动/音量，做节流 |
| 播放/暂停 | 点按画面切换 `player.play()/pause()` |
| 加载/错误 | 视图模型 `Phase`：loading / loaded / error，对应加载动画、重试按钮 |

### 3. 性能与电量约束
- 只预取下一条元数据（封面、时长），不预加载全片；
- HLS 选低码率档位；离屏条目释放资源；
- 后台音频需配置 `audio` 后台模式，并遵守手表后台时长限制；
- 手表屏幕小、算力有限，不建议叠加复杂特效/弹幕/实时连麦。

## 四、数据模型落地对照
- 列表/详情：`VideoItem`（id、title、authorName、authorAvatarURL、coverURL、playURL、duration、aspectRatio）。
- 作者：`Author`（id、nickname、avatarURL、signature）。
- 接口响应：`VideoFeedResponse`（items + nextCursor 分页游标）。
- 接入真实接口时，按服务端 JSON 调整 `CodingKeys` 与字段类型。
