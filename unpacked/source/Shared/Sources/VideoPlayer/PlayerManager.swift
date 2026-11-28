//
//  PlayerManager.swift
//  Shared 播放管理：封装 AVPlayer，暴露播放/暂停/切换/进度与状态回调。
//  跨平台可用（watchOS 6+ / iOS），不依赖任何私有播放器引擎。
//

import Foundation
import AVFoundation
import Combine

/// 播放状态
enum PlaybackState: Equatable {
    case idle
    case loading
    case playing
    case paused
    case failed(String)
}

/// 单播放器复用管理器：列表滑动切换时只 replaceCurrentItem，避免多播放器耗电。
final class PlayerManager: ObservableObject {
    /// 系统播放器（watchOS 6+ 可用 AVPlayer）
    let player: AVPlayer

    @Published private(set) var state: PlaybackState = .idle
    @Published private(set) var currentItem: VideoItem?
    @Published var progress: Double = 0      // 0...1

    private var timeObserver: Any?
    private var itemObservers: [NSKeyValueObservation] = []
    private var isSeeking = false

    init(player: AVPlayer = AVPlayer()) {
        self.player = player
        setupPeriodicTimeObserver()
        // 静音开关按需设置；手表外放场景注意音量与功耗
        player.automaticallyWaitsToMinimizeStalling = true
    }

    deinit {
        if let timeObserver = timeObserver {
            player.removeTimeObserver(timeObserver)
        }
        itemObservers.forEach { $0.invalidate() }
    }

    // MARK: - 控制

    /// 加载并播放一个视频条目
    func play(_ item: VideoItem) {
        currentItem = item
        state = .loading
        progress = 0

        let asset = AVURLAsset(url: item.playURL)
        let playerItem = AVPlayerItem(asset: asset)
        observe(item: playerItem)
        player.replaceCurrentItem(with: playerItem)
        player.play()
    }

    func pause() {
        player.pause()
        if state == .playing { state = .paused }
    }

    func resume() {
        player.play()
        if state == .paused { state = .playing }
    }

    func togglePlayPause() {
        if player.timeControlStatus == .playing {
            pause()
        } else {
            resume()
        }
    }

    /// 跳转到进度（表冠/进度条使用）
    func seek(to fraction: Double) {
        guard let duration = player.currentItem?.duration,
              duration.isFinite else { return }
        let target = CMTime(seconds: duration.seconds * fraction,
                            preferredTimescale: duration.timescale)
        isSeeking = true
        player.seek(to: target) { [weak self] _ in
            self?.isSeeking = false
        }
    }

    func stop() {
        player.pause()
        player.replaceCurrentItem(with: nil)
        currentItem = nil
        state = .idle
        progress = 0
    }

    // MARK: - 内部观察

    private func setupPeriodicTimeObserver() {
        let interval = CMTime(value: 1, timescale: 10)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval,
                                                      queue: .main) { [weak self] time in
            guard let self = self, !self.isSeeking,
                  let item = self.player.currentItem,
                  item.duration.isFinite, item.duration.seconds > 0 else { return }
            self.progress = min(max(time.seconds / item.duration.seconds, 0), 1)
        }
    }

    private func observe(item: AVPlayerItem) {
        itemObservers.forEach { $0.invalidate() }
        itemObservers.removeAll()

        itemObservers.append(item.observe(\.status, options: [.new]) { [weak self] item, _ in
            guard let self = self else { return }
            switch item.status {
            case .readyToPlay: self.state = .playing
            case .failed:      self.state = .failed(item.error?.localizedDescription ?? "播放失败")
            case .unknown:     self.state = .loading
            @unknown default:  self.state = .loading
            }
        })

        // 播放结束
        NotificationCenter.default.addObserver(
            forName: AVPlayerItemDidPlayToEndTimeNotification,
            object: item, queue: .main) { [weak self] _ in
            self?.state = .paused
            self?.progress = 1
        }
    }
}
