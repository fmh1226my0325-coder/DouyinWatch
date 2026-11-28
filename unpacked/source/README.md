# CompanionVideoApp —— iPhone + 配套 Apple Watch 视频应用工程骨架

本目录是基于 IPA 逆向结论给出的**可落地工程模板**：包含共享模型/网络/播放层、iOS 入口、watchOS 界面与桥接、打包与合规说明。
当前环境为 Linux，无 Xcode / Swift 编译器，`.swift` 源码需在 **macOS + Xcode 14+** 中组装编译；本目录已按 Xcode target 划分好目录与文件职责。

## 一、目录与 Target 归属

```
CompanionVideoApp/
├── ARCHITECTURE.md              # 模块划分、依赖方向、Bundle ID 规划
├── PACKAGING.md                 # 嵌入关系、签名、Archive/导出 IPA 流程
├── DATA_AND_PLAYBACK.md         # 合法数据源、格式、网络与 AVPlayer 方案
│
├── Shared/Sources/              # 跨平台公共层（加入 iOS 与 Watch 两个 target 的 Target Membership）
│   ├── Models/VideoItem.swift           # VideoItem / VideoFeedResponse / Author
│   ├── Network/HTTPClient.swift          # URLSession 客户端 + 错误类型 + Endpoint
│   ├── Network/VideoRepository.swift    # 数据仓库
│   ├── VideoPlayer/PlayerManager.swift  # AVPlayer 封装（状态/进度/切换/seek）
│   └── Common/SyncPayload.swift         # iPhone↔Watch 同步消息结构
│
├── iOSApp/
│   ├── Info.plist
│   └── Sources/
│       ├── iOSAppEntry.swift        # @main App + iPhone 首页
│       └── iOSSessionManager.swift  # 手机侧 WCSession 桥接
│
├── WatchApp/                    # 手表 App 壳（图标/资源/入口场景）
│   ├── Info.plist
│   └── WatchAppEntry.swift        # 单 target 形态 @main 入口
│
└── WatchExtension/              # 手表业务代码（传统双 target 形态）
    ├── Info.plist
    └── Sources/
        ├── ExtensionDelegate.swift     # WKApplicationDelegate（双 target 用）
        ├── WatchFeedViewModel.swift    # 手表视图模型
        ├── WatchVideoFeedView.swift    # 短视频浏览 SwiftUI 界面
        └── WatchSessionDelegate.swift  # 手表侧 WCSession 桥接
```

## 二、在 Xcode 中组装步骤

1. 新建 Xcode 工程，选择 **iOS App**，产品名 `CompanionVideo`，语言 Swift，界面 SwiftUI。
2. 添加 watchOS target：
   - 推荐 **单 target**：File → New → Target → watchOS → App；
   - 或传统双 target：WatchKit App + WatchKit Extension。
3. 把 `Shared/Sources/` 下所有 `.swift` 加入 **iOS target** 和 **watchOS target** 的 Target Membership。
4. 对照本目录把对应文件拖入 iOSApp / WatchApp / WatchExtension，替换/对齐 `Info.plist`。
5. Bundle ID 按下表设置（前缀一致）：

   | Target | Bundle ID |
   |---|---|
   | iOSApp | `com.example.companionvideo` |
   | WatchApp | `com.example.companionvideo.watchkitapp` |
   | WatchExtension | `com.example.companionvideo.watchkitextension` |

6. iOSApp → General → Frameworks, Libraries, and Embedded Content → 嵌入 watchOS App（Embed App Extension）。
7. 把 `https://your-content.example.com` 替换为你自有服务 / 官方开放平台的真实 baseURL。
8. 选择主 App scheme → Any iOS Device → Archive → 导出 IPA（详见 `PACKAGING.md`）。

## 三、关键合规边界（务必遵守）
- 不可反编译/复用抖音 IPA 内的闭源二进制、私有接口、签名风控与设备注册逻辑。
- 视频、音乐、头像、文案等内容需自有或已获授权；手表端不得抓取受版权保护的内容。
- WatchConnectivity 只做机会性同步；独立手表 App 必须能自行联网取数。
- 真实上架需自备开发者账号、描述文件、隐私清单与权限说明。

## 四、与原 IPA 的关系（复核结论）
- 原 IPA：Bundle ID `com.ss.iphone.ugc.Aweme`，版本 29.8.0，arm64 单切片，379MB 核心库；纯 iOS/iPadOS。
- 全 IPA **未链接 WatchKit**，无 watchOS 二进制/扩展/适配资源；无源码、无业务头文件。
- 因此不能"直接改包加手表"，只能以官方规范新建配套工程，共享源码在新工程内重写。
