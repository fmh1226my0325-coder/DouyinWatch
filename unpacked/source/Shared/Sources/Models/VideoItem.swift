//
//  VideoItem.swift
//  Shared（iOS 与 watchOS 共用的数据模型）
//  Codable 结构：字段对齐你自己的后端 / 官方开放平台响应。
//  注意：本模型为通用示例，接入真实接口时按实际 JSON 增删字段。
//

import Foundation

/// 单个视频条目（列表项 + 详情共用）
struct VideoItem: Identifiable, Codable, Equatable {
    /// 服务端唯一 ID
    let id: String
    /// 视频标题 / 文案
    let title: String
    /// 作者昵称
    let authorName: String
    /// 作者头像 URL（可空）
    let authorAvatarURL: URL?
    /// 封面图 URL（可空）
    let coverURL: URL?
    /// 可播放地址（HLS m3u8 或 MP4）
    let playURL: URL
    /// 时长（秒，可空）
    let duration: TimeInterval?
    /// 宽高比（用于封面布局，可空）
    let aspectRatio: Double?

    enum CodingKeys: String, CodingKey {
        case id, title, authorName, authorAvatarURL, coverURL, playURL, duration, aspectRatio
    }
}

/// 列表接口响应包装（示例：{ "items": [ ... ], "nextCursor": "..." }）
struct VideoFeedResponse: Codable, Equatable {
    let items: [VideoItem]
    let nextCursor: String?
}

/// 作者信息（详情页可独立展示）
struct Author: Identifiable, Codable, Equatable {
    let id: String
    let nickname: String
    let avatarURL: URL?
    let signature: String?
}
