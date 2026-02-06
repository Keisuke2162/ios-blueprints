// =============================================================================
// API-Template.swift — 通信処理の雛形
// =============================================================================
// このファイルは ios-blueprints の共通テンプレートである。
// 新規プロジェクトを作成する際は、このファイルをベースにプロジェクト固有の
// エンドポイントとエラー型を定義する。
//
// 使い方:
//   1. このファイルをプロジェクトの Networking/ ディレクトリにコピーする。
//   2. AppError にプロジェクト固有の case を追加する。
//   3. APIEndpoint に準拠した具象 enum を定義してエンドポイントを実装する。
//   4. APIClient をそのまま使用するか、プロジェクト要件に応じて拡張する。
// =============================================================================

import Foundation
import os

// MARK: - HTTPMethod

/// HTTP メソッドを表す列挙型。
enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

// MARK: - APIEndpoint

/// API エンドポイントを定義するためのプロトコル。
/// 各プロジェクトで具象 enum を定義し、このプロトコルに準拠させる。
///
/// 使用例:
///
///     enum UserEndpoint: APIEndpoint {
///         case getUser(id: String)
///         case createUser(name: String, email: String)
///
///         var baseURL: URL { URL(string: "https://api.example.com")! }
///         var path: String {
///             switch self {
///             case .getUser(let id): return "/users/\(id)"
///             case .createUser:      return "/users"
///             }
///         }
///         var method: HTTPMethod {
///             switch self {
///             case .getUser:    return .get
///             case .createUser: return .post
///             }
///         }
///         var headers: [String: String] {
///             ["Content-Type": "application/json"]
///         }
///         var body: Data? {
///             switch self {
///             case .getUser:
///                 return nil
///             case .createUser(let name, let email):
///                 return try? JSONEncoder().encode(["name": name, "email": email])
///             }
///         }
///         var queryItems: [URLQueryItem]? { nil }
///     }
protocol APIEndpoint {
    /// API のベース URL（例: https://api.example.com）
    var baseURL: URL { get }

    /// エンドポイントのパス（例: /users/123）
    var path: String { get }

    /// HTTP メソッド
    var method: HTTPMethod { get }

    /// リクエストヘッダー
    var headers: [String: String] { get }

    /// リクエストボディ（GET の場合は nil）
    var body: Data? { get }

    /// URL クエリパラメータ
    var queryItems: [URLQueryItem]? { get }
}

extension APIEndpoint {
    /// プロトコルの各プロパティから URLRequest を組み立てる。
    /// baseURL + path + queryItems で URL を構築し、method / headers / body を設定する。
    func urlRequest() throws -> URLRequest {
        guard var components = URLComponents(url: baseURL.appendingPathComponent(path),
                                             resolvingAgainstBaseURL: true) else {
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

/// アプリ全体で使用する統一エラー型。
/// プロジェクト固有のエラーが必要な場合は case を追加するか、
/// `underlying` でラップする。
enum AppError: LocalizedError {
    /// URL の構築に失敗した。
    case invalidURL

    /// サーバーがエラーステータスコードを返した。
    /// - Parameter statusCode: HTTP ステータスコード（例: 404, 500）
    case serverError(statusCode: Int)

    /// レスポンスデータのデコードに失敗した。
    /// - Parameter DecodingError: Swift 標準の DecodingError
    case decodingFailed(DecodingError)

    /// ネットワーク接続に失敗した（オフライン、タイムアウトなど）。
    /// - Parameter Error: 元の URLSession エラー
    case networkError(Error)

    /// 認証に失敗した（トークン期限切れ、未認証など）。
    case unauthorized

    /// その他の想定外エラー。
    /// - Parameter Error: 元のエラー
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

// MARK: - APIClient

/// 汎用 API クライアント。
/// APIEndpoint プロトコルに準拠したエンドポイントを受け取り、
/// レスポンスを指定された Decodable 型にデコードして返す。
///
/// 使用例:
///
///     let client = APIClient()
///     let user: User = try await client.request(UserEndpoint.getUser(id: "123"))
final class APIClient: Sendable {
    private let session: URLSession
    private let decoder: JSONDecoder
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "App",
                                category: "APIClient")

    init(session: URLSession = .shared, decoder: JSONDecoder = .init()) {
        self.session = session
        self.decoder = decoder
    }

    /// エンドポイントにリクエストを送信し、レスポンスをデコードして返す。
    ///
    /// - Parameter endpoint: リクエスト先のエンドポイント
    /// - Returns: デコード済みのレスポンスオブジェクト
    /// - Throws: `AppError` — ネットワーク障害、サーバーエラー、デコード失敗時
    func request<T: Decodable & Sendable>(_ endpoint: some APIEndpoint) async throws -> T {
        let urlRequest: URLRequest
        do {
            urlRequest = try endpoint.urlRequest()
        } catch {
            logger.error("URL の構築に失敗: \(error.localizedDescription)")
            throw error
        }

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
                        userInfo: [NSLocalizedDescriptionKey: "HTTPURLResponse ではないレスポンスを受信"])
            )
        }

        logger.debug("レスポンス受信: ステータス \(httpResponse.statusCode)")

        switch httpResponse.statusCode {
        case 200...299:
            break
        case 401:
            logger.warning("認証エラー (401)")
            throw AppError.unauthorized
        default:
            logger.error("サーバーエラー: \(httpResponse.statusCode)")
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

    /// レスポンスボディを必要としないリクエスト（DELETE など）を送信する。
    ///
    /// - Parameter endpoint: リクエスト先のエンドポイント
    /// - Throws: `AppError` — ネットワーク障害、サーバーエラー時
    func requestVoid(_ endpoint: some APIEndpoint) async throws {
        let urlRequest = try endpoint.urlRequest()

        logger.debug("リクエスト送信 (void): \(urlRequest.httpMethod ?? "?") \(urlRequest.url?.absoluteString ?? "?")")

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
                        userInfo: [NSLocalizedDescriptionKey: "HTTPURLResponse ではないレスポンスを受信"])
            )
        }

        switch httpResponse.statusCode {
        case 200...299:
            break
        case 401:
            throw AppError.unauthorized
        default:
            throw AppError.serverError(statusCode: httpResponse.statusCode)
        }

        _ = data // レスポンスボディは意図的に破棄
    }
}
