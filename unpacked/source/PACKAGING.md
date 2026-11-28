# 打包、签名与出 IPA 指南

> 前提：你需要自己的 Apple 开发者账号、已注册的 App ID、开发/发布描述文件。本流程不涉及破解签名或盗用他人证书。

## 一、Xcode 内工程配置

### 1. 三个 Target 的签名
- 每个 Target → **Signing & Capabilities** → 勾选 Automatically manage signing，选择 Team。
- Bundle ID 按 `ARCHITECTURE.md` 第四节填写，三个 ID 前缀一致。
- 若手动管理：为 iOS App、Watch App、Watch Extension 分别准备独立 Provisioning Profile（App Store / Ad Hoc / Development）。

### 2. 把 Watch App 嵌入 iOS App（关键嵌入关系）
1. 选中 **iOSApp** target → **General** → **Frameworks, Libraries, and Embedded Content**。
2. 点 "+" 添加你的 watchOS App（形态 A）或 WatchKit App（形态 B）。
3. 嵌入方式选择 **Embed App Extension**（手表扩展/ App 必须被主 App 打包进 `PlugIns/`）。
4. 确认 watchOS target 的 **Target Membership** 与依赖已加入 Shared 源码。

### 3. 部署目标与能力
- iOS 最低版本按需求设置；watchOS 建议 9.0（SwiftUI/AVPlayer 能力更完整）。
- 能力（Capabilities）按需开启：Push Notifications、Background Modes（audio）、Watch Connectivity（框架自动链接）、iCloud/CloudKit（如需跨端云同步）。
- 手表若要脱离 iPhone 独立运行：在 Watch App Info.plist 保留 `WKRunsIndependentlyOfCompanionApp = true`；若做依赖型则删除该键。

## 二、构建产物在 IPA 内的标准布局

打包成功后，解压最终 `.ipa` 应看到：

```
Payload/
└── CompanionVideo.app/
    ├── CompanionVideo                  # iOS 主二进制
    ├── Info.plist
    ├── Frameworks/                     # 共享框架（如有）
    └── PlugIns/
        └── CompanionWatchApp.app/      # 配套 Watch App（传统形态为 .watchkitapp）
            ├── CompanionWatchApp       # 手表二进制（单 target）
            ├── Info.plist
            ├── Assets.xcassets
            └── PlugIns/
                └── CompanionWatchExtension.appex/   # 仅双 target 形态存在
                    ├── CompanionWatchExtension
                    └── Info.plist
```

- 传统形态：`WatchKit App.app` 内的 `PlugIns/` 放 `.watchkitextension.appex`。
- 单 target 形态：手表二进制直接在 `.app` 内，不再有独立 appex 代码层。

## 三、Archive 与导出 IPA（Xcode 图形流程）

1.  Scheme 选择 **iOSApp**（主 App），目标设备选择 **Any iOS Device (arm64)**。
2. 菜单 **Product → Archive**，等待归档完成（Xcode 会连带构建被嵌入的手表 target）。
3. Organizer 中选中归档 → **Distribute App**：
   - 上架：App Store Connect → 按向导上传；
   - 内测/装机：Ad Hoc 或 Development → 导出 `.ipa`。
4. 导出的 IPA 可通过 Xcode → Window → Devices and Simulators 拖入配对设备安装，或用 MDM/企业签名分发。

## 四、命令行导出（可选，CI 场景）

```bash
# 1. 构建归档（scheme 为主 App）
xcodebuild archive \
  -project CompanionVideo.xcodeproj \
  -scheme CompanionVideo \
  -configuration Release \
  -archivePath build/CompanionVideo.xcarchive

# 2. 导出 IPA（需要导出导出选项plist，含 method=app-store/ad-hoc/development）
xcodebuild -exportArchive \
  -archivePath build/CompanionVideo.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath build/ipa
```

`ExportOptions.plist` 关键字段示例：

```xml
<plist version="1.0">
<dict>
  <key>method</key><string>ad-hoc</string>
  <key>teamID</key><string>YOUR_TEAM_ID</string>
  <key>uploadSymbols</key><true/>
  <key>stripSwiftSymbols</key><true/>
</dict>
</plist>
```

## 五、签名校验清单
- [ ] 主 App、Watch App、Watch Extension 三个 Bundle ID 唯一且前缀一致。
- [ ] 每个可执行二进制均由对应证书签名，嵌入正确 Provisioning Profile。
- [ ] Watch App 的 `WKCompanionAppBundleIdentifier` 指向主 App ID。
- [ ] Extension 的 `WKAppBundleIdentifier` 指向 Watch App ID。
- [ ] IPA 解压后手表 `.app`/`.appex` 位于主 App 的 `PlugIns/` 下，层级正确。
- [ ] 隐私清单（Privacy Manifest）与所申请权限说明齐全。

## 六、从现有抖音 IPA 无法直接得到的东西（必须补齐）
- 没有 `.xcodeproj / .xcworkspace / project.pbxproj`，无法在原工程上加手表 target；需新建 Xcode 工程，再按本方案迁入共享源码。
- 没有业务头文件与源码，iOS 现有界面/逻辑无法反编译复用；只能参考其信息架构。
- 私有接口、签名风控、设备注册不可复刻；内容源必须走官方开放平台授权或自有/已授权服务。
