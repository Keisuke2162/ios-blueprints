import Foundation

/// アプリ全体で使用する統一エラー型。
/// Shared-Assets/API-Template.swift の設計を継承。
public enum AppError: LocalizedError, Sendable {
    case invalidURL
    case serverError(statusCode: Int)
    case decodingFailed(DecodingError)
    case networkError(any Error)
    case unauthorized
    case underlying(any Error)

    public var errorDescription: String? {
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
