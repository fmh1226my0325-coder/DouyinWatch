//
//  WatchSessionDelegate.swift
//  watchOS 侧 WatchConnectivity 桥接：接收 iPhone 同步过来的收藏/设置。
//  仅做机会性同步；手表断连时仍可独立联网使用。
//

import WatchConnectivity
import Foundation

final class WatchSessionDelegate: NSObject, WCSessionDelegate, ObservableObject {
    @Published var favoriteIDs: [String] = []
    @Published var syncedSettings: [String: String] = [:]

    static let shared = WatchSessionDelegate()

    private override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    // MARK: WCSessionDelegate

    func sessionDidActivate(_ session: WCSession) {}

    func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {}

    /// 接收即时消息
    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        apply(dictionary: message)
    }

    /// 接收应用上下文（覆盖式最新状态）
    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        apply(dictionary: applicationContext)
    }

    /// 接收用户信息队列
    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        apply(dictionary: userInfo)
    }

    private func apply(dictionary: [String: Any]) {
        guard let payload = SyncPayload(dictionary: dictionary) else { return }
        Task { @MainActor in
            self.favoriteIDs = payload.itemIDs
            self.syncedSettings = payload.settings
        }
    }
}
