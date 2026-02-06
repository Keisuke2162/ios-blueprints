import Foundation
import os

// =============================================================================
// Networking.swift — Shared-Assets/API-Template.swift ベースの通信層
// =============================================================================
// API-Template.swift の構造（HTTPMethod, APIEndpoint, AppError, APIClient）を
// そのまま使用し、本プロジェクト固有の TodoEndpoint と TodoFetching を追加している。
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

// MARK: - TodoEndpoint

/// JSONPlaceholder API のエンドポイント定義。
enum TodoEndpoint: APIEndpoint {
    case list
    case get(id: Int)

    var baseURL: URL {
        URL(string: "https://jsonplaceholder.typicode.com")!
    }

    var path: String {
        switch self {
        case .list:
            return "/todos"
        case .get(let id):
            return "/todos/\(id)"
        }
    }

    var method: HTTPMethod { .get }

    var headers: [String: String] {
        ["Accept": "application/json"]
    }

    var body: Data? { nil }

    var queryItems: [URLQueryItem]? { nil }
}

// MARK: - TodoFetching

/// Todo データの取得を抽象化するプロトコル。
/// APIClient の実装を直接参照せず、Preview やテストでモックに差し替え可能にする。
protocol TodoFetching: Sendable {
    func fetchTodos() async throws -> [Todo]
}

// MARK: - APIClient

final class APIClient: Sendable {
    private let session: URLSession
    private let decoder: JSONDecoder
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "SimpleApp",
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
            logger.error("予期しないエラー: \(error.localizedDescription)")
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

// MARK: - APIClient + TodoFetching

extension APIClient: TodoFetching {
    func fetchTodos() async throws -> [Todo] {
        try await request(TodoEndpoint.list)
    }
}

// MARK: - MockTodoFetcher

/// Preview・テスト用のモック実装。
/// 固定データを即座に返す。エラーシナリオのテストも可能。
struct MockTodoFetcher: TodoFetching {
    var result: Result<[Todo], Error> = .success(Todo.sampleData)

    func fetchTodos() async throws -> [Todo] {
        try result.get()
    }
}

// MARK: - Todo + Sample Data

extension Todo {
    static let sampleData: [Todo] = [
        Todo(userId: 1, id: 1, title: "SwiftUI のレイアウトを学ぶ", completed: true),
        Todo(userId: 1, id: 2, title: "async/await を使った通信処理を実装する", completed: false),
        Todo(userId: 1, id: 3, title: "MVVM アーキテクチャを理解する", completed: true),
        Todo(userId: 2, id: 4, title: "ユニットテストを書く", completed: false),
        Todo(userId: 2, id: 5, title: "アクセシビリティ対応を行う", completed: false),
    ]
}
