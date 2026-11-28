//
//  iOSAppEntry.swift
//  iPhone 侧最小入口：注入共享仓库与播放器，演示与手表共用同一套模型/网络/播放层。
//  正式项目可在此接入你现有的 iOS 界面与业务。
//

import SwiftUI

@main
struct CompanionIOSApp: App {
    @StateObject private var session = iOSSessionManager.shared

    var body: some Scene {
        WindowGroup {
            iOSHomeView(repository: makeRepository())
                .environmentObject(session)
        }
    }

    private func makeRepository() -> VideoRepository {
        let client = URLSessionHTTPClient(baseURL: URL(string: "https://your-content.example.com")!)
        return VideoRepository(client: client)
    }
}

struct iOSHomeView: View {
    @StateObject private var viewModel: WatchFeedViewModel
    @StateObject private var player: PlayerManager

    init(repository: VideoRepositoryProtocol) {
        _viewModel = StateObject(wrappedValue: WatchFeedViewModel(repository: repository))
        _player = StateObject(wrappedValue: PlayerManager())
    }

    var body: some View {
        NavigationStack {
            List(viewModel.items.indices, id: \.self) { index in
                Button {
                    viewModel.show(at: index)
                    if let item = viewModel.currentItem { player.play(item) }
                } label: {
                    VStack(alignment: .leading) {
                        Text(viewModel.items[index].title)
                        Text(viewModel.items[index].authorName).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("我的视频")
            .onAppear { viewModel.load() }
        }
    }
}
