import ComposableArchitecture
import Foundation

// MARK: - PostClient

/// 投稿データの取得を担う依存クライアント。
/// @DependencyClient マクロにより、testValue（XCTFail 付き）が自動生成される。
///
/// 使用例（Reducer 内）:
///
///     @Dependency(\.postClient) var postClient
///     // ...
///     try await postClient.fetchAll()
@DependencyClient
public struct PostClient: Sendable {
    /// すべての投稿を取得する。
    public var fetchAll: @Sendable () async throws -> [Post]
}

// MARK: - DependencyKey

extension PostClient: DependencyKey {
    /// 本番環境用の実装。JSONPlaceholder API を直接呼び出す。
    public static let liveValue = PostClient(
        fetchAll: {
            let url = URL(string: "https://jsonplaceholder.typicode.com/posts")!
            let (data, response) = try await URLSession.shared.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
                throw PostClientError.serverError(statusCode: statusCode)
            }

            return try JSONDecoder().decode([Post].self, from: data)
        }
    )

    /// Preview 用の実装。固定のサンプルデータを即座に返す。
    public static let previewValue = PostClient(
        fetchAll: {
            try await Task.sleep(for: .milliseconds(500))
            return Post.sampleData
        }
    )
}

// MARK: - DependencyValues

extension DependencyValues {
    public var postClient: PostClient {
        get { self[PostClient.self] }
        set { self[PostClient.self] = newValue }
    }
}

// MARK: - PostClientError

/// PostClient 固有のエラー型。
public enum PostClientError: LocalizedError, Equatable, Sendable {
    case serverError(statusCode: Int)
    case decodingFailed

    public var errorDescription: String? {
        switch self {
        case .serverError(let statusCode):
            return "サーバーエラー（ステータスコード: \(statusCode)）"
        case .decodingFailed:
            return "データの読み取りに失敗しました"
        }
    }
}
