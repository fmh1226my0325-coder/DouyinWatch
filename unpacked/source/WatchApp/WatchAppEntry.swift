//
//  WatchAppEntry.swift
//  单目标 watchOS App 入口（Xcode 14+，watchOS 7+ 单 target 形态）。
//  若采用传统双 target 形态，入口代码位于 Watch Extension，Watch App 仅承载资源/Storyboard。
//

import SwiftUI
import WatchConnectivity

@main
struct CompanionWatchApp: App {
    @StateObject private var session = WatchSessionDelegate.shared

    /// 依赖型：需要配套 iPhone App；独立型：手表可脱离 iPhone 运行（见 Info 配置说明）。
    var body: some Scene {
        WindowGroup {
            WatchVideoFeedView(repository: makeRepository())
                .environmentObject(session)
        }
    }

    private func makeRepository() -> VideoRepository {
        // 生产环境替换为你自有服务 / 官方开放平台的 baseURL
        let client = URLSessionHTTPClient(baseURL: URL(string: "https://your-content.example.com")!)
        return VideoRepository(client: client)
    }
}
