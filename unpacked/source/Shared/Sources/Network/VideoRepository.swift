//
//  VideoRepository.swift
//  Shared 数据仓库：聚合网络层，向 UI 提供视频列表 / 详情。
//  iOS 与 watchOS 共用同一套调用方式，差异只在 UI 层。
//

import Foundation

protocol VideoRepositoryProtocol {
    /// 拉取首页信息流
    func fetchFeed(cursor: String?,
                   completion: @escaping (Result<VideoFeedResponse, NetworkError>) -> Void)
}

final class VideoRepository: VideoRepositoryProtocol {
    private let client: HTTPClientProtocol

    init(client: HTTPClientProtocol) {
        self.client = client
    }

    func fetchFeed(cursor: String?,
                   completion: @escaping (Result<VideoFeedResponse, NetworkError>) -> Void) {
        var query: [URLQueryItem] = []
        if let cursor = cursor, !cursor.isEmpty {
            query.append(.init(name: "cursor", value: cursor))
        }
        client.get(Endpoint(path: "/v1/feed", query: query),
                   as: VideoFeedResponse.self,
                   completion: completion)
    }
}
