//
//  WatchFeedViewModel.swift
//  watchOS 侧视图模型：拉取列表、维护当前索引、暴露状态给 SwiftUI。
//  纯逻辑，可跨平台复用；不引用 WatchKit 控件。
//

import Foundation

@MainActor
final class WatchFeedViewModel: ObservableObject {
    /// 已加载条目
    @Published var items: [VideoItem] = []
    /// 当前索引
    @Published var currentIndex: Int = 0
    /// 界面状态
    @Published var phase: Phase = .idle
    @Published var errorText: String?

    enum Phase: Equatable {
        case idle, loading, loaded, error
    }

    private let repository: VideoRepositoryProtocol

    init(repository: VideoRepositoryProtocol) {
        self.repository = repository
    }

    var currentItem: VideoItem? {
        guard items.indices.contains(currentIndex) else { return nil }
        return items[currentIndex]
    }

    /// 首次加载 / 下拉重试
    func load() {
        phase = .loading
        errorText = nil
        repository.fetchFeed(cursor: nil) { [weak self] result in
            Task { @MainActor in
                guard let self = self else { return }
                switch result {
                case .success(let response):
                    self.items = response.items
                    self.currentIndex = 0
                    self.phase = self.items.isEmpty ? .error : .loaded
                    if self.items.isEmpty { self.errorText = "暂无内容" }
                case .failure(let error):
                    self.phase = .error
                    self.errorText = error.errorDescription
                }
            }
        }
    }

    /// 上一个
    func movePrevious() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
    }

    /// 下一个
    func moveNext() {
        guard currentIndex < items.count - 1 else { return }
        currentIndex += 1
    }

    /// 跳到指定索引（列表点击）
    func show(at index: Int) {
        guard items.indices.contains(index) else { return }
        currentIndex = index
    }
}
