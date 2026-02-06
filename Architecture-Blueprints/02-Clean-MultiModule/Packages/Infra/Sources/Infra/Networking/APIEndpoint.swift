import Foundation

/// API エンドポイントを定義するためのプロトコル。
/// Shared-Assets/API-Template.swift の設計を継承。
/// 各機能で具象 enum を定義し、このプロトコルに準拠させる。
public protocol APIEndpoint: Sendable {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var body: Data? { get }
    var queryItems: [URLQueryItem]? { get }
}

extension APIEndpoint {
    /// プロトコルの各プロパティから URLRequest を組み立てる。
    public func urlRequest() throws -> URLRequest {
        guard var components = URLComponents(
            url: baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: true
        ) else {
            throw AppError.invalidURL
        }
        components.queryItems = queryItems

        guard let url = components.url else {
            throw AppError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.httpBody = body

        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        return request
    }
}
