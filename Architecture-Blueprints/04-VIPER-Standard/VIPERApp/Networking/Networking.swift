import Foundation
import os

// =============================================================================
// Networking.swift — Shared-Assets/API-Template.swift ベースの通信層
// =============================================================================

// MARK: - HTTPMethod

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

// MARK: - APIEndpoint

protocol APIEndpoint {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var body: Data? { get }
    var queryItems: [URLQueryItem]? { get }
}

extension APIEndpoint {
    func urlRequest() throws -> URLRequest {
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

// MARK: - AppError

enum AppError: LocalizedError {
    case invalidURL
    case serverError(statusCode: Int)
    case decodingFailed(DecodingError)
    case networkError(Error)
    case unauthorized
    case underlying(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "無効な URL です。"
        case .serverError(let statusCode):
            return "サーバーエラーが発生しました（ステータスコード: \(statusCode)）。"
        case .decodingFailed:
            return "データの読み取りに失敗しました。"
        case .networkError:
            return "ネットワーク接続を確認してください。"
        case .unauthorized:
            return "認証に失敗しました。再ログインしてください。"
        case .underlying(let error):
            return "予期しないエラーが発生しました: \(error.localizedDescription)"
        }
    }
}

// MARK: - PostEndpoint

enum PostEndpoint: APIEndpoint {
    case list
    case get(id: Int)

    var baseURL: URL {
        URL(string: "https://jsonplaceholder.typicode.com")!
    }

    var path: String {
        switch self {
        case .list:
            return "/posts"
        case .get(let id):
            return "/posts/\(id)"
        }
    }

    var method: HTTPMethod { .get }

    var headers: [String: String] {
        ["Accept": "application/json"]
    }

    var body: Data? { nil }

    var queryItems: [URLQueryItem]? { nil }
}

// MARK: - APIClient

final class APIClient: Sendable {
    private let session: URLSession
    private let decoder: JSONDecoder
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "VIPERApp",
        category: "APIClient"
    )

    init(session: URLSession = .shared, decoder: JSONDecoder = .init()) {
        self.session = session
        self.decoder = decoder
    }

    func request<T: Decodable & Sendable>(_ endpoint: some APIEndpoint) async throws -> T {
        let urlRequest = try endpoint.urlRequest()

        logger.debug("リクエスト送信: \(urlRequest.httpMethod ?? "?") \(urlRequest.url?.absoluteString ?? "?")")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch let urlError as URLError {
            logger.error("ネットワークエラー: \(urlError.localizedDescription)")
            throw AppError.networkError(urlError)
        } catch {
            throw AppError.underlying(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AppError.underlying(
                NSError(domain: "APIClient", code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "HTTPURLResponse ではないレスポンス"])
            )
        }

        logger.debug("レスポンス受信: ステータス \(httpResponse.statusCode)")

        switch httpResponse.statusCode {
        case 200...299:
            break
        case 401:
            throw AppError.unauthorized
        default:
            throw AppError.serverError(statusCode: httpResponse.statusCode)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch let decodingError as DecodingError {
            logger.error("デコード失敗: \(decodingError.localizedDescription)")
            throw AppError.decodingFailed(decodingError)
        } catch {
            throw AppError.underlying(error)
        }
    }
}
