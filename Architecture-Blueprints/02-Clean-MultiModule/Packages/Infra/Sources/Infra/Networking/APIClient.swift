import Foundation
import os

/// 汎用 API クライアント。
/// Shared-Assets/API-Template.swift の設計を継承し、
/// APIEndpoint プロトコルに準拠したエンドポイントを受け取り、
/// レスポンスを指定された Decodable 型にデコードして返す。
public final class APIClient: Sendable {
    private let session: URLSession
    private let decoder: JSONDecoder
    private let logger = Logger(subsystem: "com.blueprints.infra", category: "APIClient")

    public init(session: URLSession = .shared, decoder: JSONDecoder = .init()) {
        self.session = session
        self.decoder = decoder
    }

    /// エンドポイントにリクエストを送信し、レスポンスをデコードして返す。
    public func request<T: Decodable & Sendable>(_ endpoint: some APIEndpoint) async throws -> T {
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
