//
//  HTTPClient.swift
//  Shared 网络层：基于 URLSession，iOS 与 watchOS 均可编译。
//  只做标准 HTTP 请求 + JSON 解码；不内置任何私有签名 / 风控 / 设备注册逻辑。
//

import Foundation

/// 网络错误类型
enum NetworkError: Error, Equatable, LocalizedError {
    case invalidURL
    case transport(Error)
    case badResponse(statusCode: Int)
    case decoding(Error)
    case emptyData

    var errorDescription: String? {
        switch self {
        case .invalidURL:            return "地址无效"
        case .transport(let e):      return "网络连接失败：\(e.localizedDescription)"
        case .badResponse(let code): return "服务器错误（\(code)）"
        case .decoding:              return "数据解析失败"
        case .emptyData:             return "返回内容为空"
        }
    }
}

/// 统一网络客户端
protocol HTTPClientProtocol {
    /// GET 请求并解码为指定类型
    func get<T: Decodable>(_ endpoint: Endpoint,
                            as type: T.Type,
                            completion: @escaping (Result<T, NetworkError>) -> Void)
}

/// 接口描述：路径 + 查询参数（baseURL 在初始化时注入）
struct Endpoint {
    let path: String
    let query: [URLQueryItem]

    init(path: String, query: [URLQueryItem] = []) {
        self.path = path
        self.query = query
    }
}

final class URLSessionHTTPClient: HTTPClientProtocol {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder

    init(baseURL: URL,
         session: URLSession = .shared,
         decoder: JSONDecoder = JSONDecoder()) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = decoder
    }

    func get<T: Decodable>(_ endpoint: Endpoint,
                           as type: T.Type,
                           completion: @escaping (Result<T, NetworkError>) -> Void) {
        guard var components = URLComponents(url: baseURL.appendingPathComponent(endpoint.path),
                                             resolvingAgainstBaseURL: false) else {
            completion(.failure(.invalidURL)); return
        }
        components.queryItems = endpoint.query

        guard let url = components.url else {
            completion(.failure(.invalidURL)); return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        // 如需鉴权（官方开放平台 token / 自有服务会话），在此附加标准 Authorization 头：
        // request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.transport(error))); return
            }
            guard let http = response as? HTTPURLResponse else {
                completion(.failure(.badResponse(-1))); return
            }
            guard (200...299).contains(http.statusCode) else {
                completion(.failure(.badResponse(http.statusCode))); return
            }
            guard let data = data, !data.isEmpty else {
                completion(.failure(.emptyData)); return
            }
            do {
                let decoded = try self.decoder.decode(T.self, from: data)
                completion(.success(decoded))
            } catch {
                completion(.failure(.decoding(error)))
            }
        }
        task.resume()
    }
}
