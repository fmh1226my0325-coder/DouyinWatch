# 配套工程模块划分与依赖关系

> 目标产物：一个同时包含 **iPhone App** 与 **配套 Apple Watch App** 的完整产品。
> 模块命名沿用你要求的 iOSApp / WatchApp / WatchExtension / Shared / Network / VideoPlayer。

## 一、Xcode 目标（Target）与目录对照

| 工程 Target | 目录 | 平台/最低版本 | 职责 |
|---|---|---|---|
| **iOSApp** | `iOSApp/` | iOS 15+（可下调） | iPhone 界面、业务入口、本地会话；引用 Shared 全部模块 |
| **WatchApp** | `WatchApp/` | watchOS 9+ | 手表 App 壳：图标、资源、入口场景；Xcode 14+ 单 target 形态可与扩展合并 |
| **WatchExtension** | `WatchExtension/` | watchOS 9+ | 手表业务代码：视图模型、SwiftUI 界面、WCSession 桥接；传统双 target 形态承载全部逻辑 |
| **Shared** | `Shared/Sources/` | 跨平台 | 被 iOS 与 Watch 同时编译的公共层，下分 Models / Network / VideoPlayer / Common |
| **Network**（Shared 子层） | `Shared/Sources/Network/` | 跨平台 | URLSession 客户端、接口 Endpoint、数据仓库 |
| **VideoPlayer**（Shared 子层） | `Shared/Sources/VideoPlayer/` | 跨平台 | AVPlayer 封装、播放状态、进度、切换控制 |

## 二、模块依赖方向（单向，避免循环引用）

```
                 ┌────────────── Shared（Models / Network / VideoPlayer / Common）┐
                 │  纯跨平台代码：模型 + 网络 + 播放 + 同步结构，不含平台 UI 控件   │
                 └───────────────────────▲──────────────────────────────▲─────────┘
                                         │                            │
                              编译链接引用 │                  编译链接引用 │
                                         │                            │
                              ┌───────────┴──────────┐      ┌──────────┴─────────────┐
                              │       iOSApp        │      │  WatchExtension / WatchApp │
                              │  iPhone 界面/业务入口 │      │  手表界面/视图模型/桥接     │
                              └──────────────────────┘      └────────────────────────────┘
```

- Shared **不依赖**任何 App target；App target 依赖 Shared。
- Network 只依赖 Models；VideoPlayer 只依赖 Models；Common 提供同步结构。
- iOS 与 Watch 之间不直接共享二进制，只共享**源码文件**（在 Xcode 中把 Shared 文件夹加入两个 target 的 Target Membership）。

## 三、两种工程形态（按 Xcode 版本选择）

### 形态 A：单 target watchOS App（推荐，Xcode 14+ / watchOS 7+）
- 手表只有一个 watchOS App target，代码、资源、扩展、本地化都在其中；`@main App` 入口见 `WatchApp/WatchAppEntry.swift`。
- 仍需在 iOS App 的 **Frameworks, Libraries, and Embedded Content** 里把该 watchOS App 作为嵌入内容加入。

### 形态 B：传统双 target（WatchKit App + WatchKit Extension）
- **WatchApp**（`.watchkitapp`）：只放图标、Storyboard、资源，不含逻辑。
- **WatchExtension**（`.watchkitextension`）：放全部代码（`WatchExtension/Sources/`），含 `ExtensionDelegate`。
- 老项目与需兼容 watchOS 6 以下场景使用；新工程优先形态 A。

## 四、Bundle ID 规划（反向 DNS，前缀一致）

| Target | 示例 Bundle ID | 说明 |
|---|---|---|
| iOSApp | `com.example.companionvideo` | 主 App，前缀 |
| WatchApp（单 target / 传统 App 壳） | `com.example.companionvideo.watchkitapp` | 必须以主 App ID 为前缀 |
| WatchExtension | `com.example.companionvideo.watchkitextension` | 必须以主 App ID 为前缀 |

- 配套关系靠 Info.plist 键双向绑定：
  - Watch App 的 `WKCompanionAppBundleIdentifier` = iOS App 的 Bundle ID。
  - Watch Extension 的 `WKAppBundleIdentifier` = Watch App 的 Bundle ID。
- 改了主 App Bundle ID，必须同步改上面这些键（Apple 官方要求）。
