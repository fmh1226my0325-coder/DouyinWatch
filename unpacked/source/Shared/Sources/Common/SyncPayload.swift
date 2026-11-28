//
//  WatchConnectivity 桥接（Shared）
//  两端各自实现 WCSessionDelegate，通过同一份消息字典结构同步数据。
//  官方建议：WatchConnectivity 只作为"机会性优化"，不能作为手表唯一数据源；
//  独立手表 App 必须能自行联网取数。
//

import Foundation

/// 同步消息类型（字典 key 约定，两端共用）
enum SyncMessage: String {
    case favoriteItems      // 收藏列表
    case currentPlayingID   // 当前播放条目 ID
    case userSettings       // 设置项
}

/// 可在 iPhone ↔ Watch 之间传输的轻量模型（小字典/文件，勿传大视频）
struct SyncPayload: Codable, Equatable {
    let messageType: String
    let itemIDs: [String]
    let currentItemID: String?
    let settings: [String: String]

    func dictionary() -> [String: Any] {
        var dict: [String: Any] = ["messageType": messageType, "itemIDs": itemIDs]
        if let currentItemID { dict["currentItemID"] = currentItemID }
        dict["settings"] = settings
        return dict
    }

    init(messageType: SyncMessage, itemIDs: [String], currentItemID: String?, settings: [String: String]) {
        self.messageType = messageType.rawValue
        self.itemIDs = itemIDs
        self.currentItemID = currentItemID
        self.settings = settings
    }

    init?(dictionary: [String: Any]) {
        guard let type = dictionary["messageType"] as? String else { return nil }
        self.messageType = type
        self.itemIDs = dictionary["itemIDs"] as? [String] ?? []
        self.currentItemID = dictionary["currentItemID"] as? String
        self.settings = dictionary["settings"] as? [String: String] ?? [:]
    }
}
