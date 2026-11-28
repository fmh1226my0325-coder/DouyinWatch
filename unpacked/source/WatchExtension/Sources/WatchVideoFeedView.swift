//
//  WatchVideoFeedView.swift
//  watchOS 短视频浏览界面（SwiftUI）。
//  包含：封面、标题、作者、上一个/下一个、播放/暂停、视频列表、加载与错误态。
//  适配小屏：紧凑排版、大触控热区、支持数码表冠切换。
//

import SwiftUI

@available(watchOS 9.0, *)
struct WatchVideoFeedView: View {
    @StateObject private var viewModel: WatchFeedViewModel
    @StateObject private var player: PlayerManager

    init(repository: VideoRepositoryProtocol) {
        _viewModel = StateObject(wrappedValue: WatchFeedViewModel(repository: repository))
        _player = StateObject(wrappedValue: PlayerManager())
    }

    var body: some View {
        ScrollableStack {
            switch viewModel.phase {
            case .idle, .loading:
                loadingView
            case .error:
                errorView
            case .loaded:
                playerView
            }
        }
        .navigationTitle("短视频")
        .onAppear { viewModel.load() }
        .onChange(of: viewModel.currentItem?.id) { _, itemID in
            // 切换条目时换源播放
            if let item = viewModel.currentItem { player.play(item) }
        }
    }

    // MARK: - 主播放视图

    private var playerView: some View {
        VStack(alignment: .leading, spacing: 6) {
            // 封面 / 视频画面区域
            ZStack {
                if let cover = viewModel.currentItem?.coverURL {
                    AsyncImage(url: cover) { phase in
                        if let image = phase.image {
                            image.resizable().scaledToFill()
                        } else {
                            Color.gray.opacity(0.2)
                        }
                    }
                } else {
                    Color.gray.opacity(0.2)
                }

                // 播放/暂停遮罩按钮
                Button {
                    player.togglePlayPause()
                } label: {
                    Image(systemName: player.state == .playing ? "pause.fill" : "play.fill")
                        .font(.title2)
                        .padding(10)
                        .background(.black.opacity(0.35))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, minHeight: 140, maxHeight: 200)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 标题与作者
            Text(viewModel.currentItem?.title ?? "")
                .font(.caption)
                .lineLimit(2)
            HStack(spacing: 4) {
                if let avatar = viewModel.currentItem?.authorAvatarURL {
                    AsyncImage(url: avatar) { $0.image?.resizable() }
                        .frame(width: 16, height: 16)
                        .clipShape(Circle())
                }
                Text(viewModel.currentItem?.authorName ?? "")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            // 进度条
            ProgressView(value: player.progress)
                .tint(.white)

            // 上一个 / 下一个
            HStack {
                Button { viewModel.movePrevious() } label: {
                    Label("上一个", systemImage: "chevron.up")
                }
                .disabled(viewModel.currentIndex == 0)

                Spacer()

                Button { viewModel.moveNext() } label: {
                    Label("下一个", systemImage: "chevron.down")
                }
                .disabled(viewModel.currentIndex >= viewModel.items.count - 1)
            }
            .font(.system(size: 11))

            // 视频列表（点击跳转）
            listSection
        }
        .padding(8)
    }

    // MARK: - 列表

    private var listSection: some View {
        List(viewModel.items.indices, id: \.self) { index in
            Button {
                viewModel.show(at: index)
            } label: {
                HStack {
                    AsyncImage(url: viewModel.items[index].coverURL) { $0.image?.resizable() }
                        .frame(width: 36, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                    Text(viewModel.items[index].title)
                        .font(.system(size: 11))
                        .lineLimit(2)
                    if index == viewModel.currentIndex {
                        Image(systemName: "checkmark")
                            .foregroundStyle(.accent)
                    }
                }
            }
        }
        .listStyle(.plain)
        .frame(maxHeight: 160)
    }

    // MARK: - 状态视图

    private var loadingView: some View {
        VStack(spacing: 8) {
            ProgressView()
            Text("加载中…").font(.caption)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var errorView: some View {
        VStack(spacing: 8) {
            Image(systemName: "wifi.exclamationmark")
                .font(.title2)
            Text(viewModel.errorText ?? "网络错误")
                .font(.caption)
                .multilineTextAlignment(.center)
            Button("重试") { viewModel.load() }
                .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

/// 兼容 watchOS 9 的纵向滚动容器（TabView 分页可按需要替换）
@available(watchOS 9.0, *)
private struct ScrollableStack<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        ScrollView { content() }
    }
}
