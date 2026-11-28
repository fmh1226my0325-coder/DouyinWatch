//
//  iOSSessionManager.swift
//  iPhone 侧 WatchConnectivity 桥接：向手表同步收藏、当前播放与设置。
//  作为机会性优化；手表自身可独立联网，不依赖此通道。
//

import WatchConnectivity
import Foundation

final class iOSSessionManager: NSObject, WCSessionDelegate, ObservableObject {
    static let shared = iOSSessionManager()

    private let session: WCSession? = WCSession.isSupported() ? .default : nil

    @Published var favoriteIDs: [String] = []

    private override init() {
        super.init()
        session?.delegate = self
        session?.activate()
    }

    /// 同步到手表（应用上下文，覆盖式）
    func sync(favoriteIDs: [String], currentItemID: String?, settings: [String: String]) {
        let payload = SyncPayload(messageType: .favoriteItems,
                                  itemIDs: favoriteIDs,
                                  currentItemID: currentItemID,
                                  settings: settings)
        try? session?.updateApplicationContext(payload.dictionary())
    }

    /// 即时消息（双方均前台时）
    func send(message: [String: Any]) {
        session?.sendMessage(message, replyHandler: nil) { _ in }
    }

    // MARK: WCSessionDelegate

    func sessionDidActivate(_ session: WCSession) {}
    func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {}
    #if os(iOS)
    func sessionDidDeactivate(_ session: WCSession) {}
    func sessionWatchStateDidChange(_ session: WCSession) {}
    #endif
}
