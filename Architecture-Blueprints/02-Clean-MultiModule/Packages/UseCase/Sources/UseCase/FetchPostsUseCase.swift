import Domain

/// 投稿一覧を取得するユースケース。
/// Repository プロトコル経由でデータを取得するため、
/// API・DB などのデータソースの詳細には依存しない。
public final class FetchPostsUseCase: Sendable {
    private let repository: any PostRepository

    public init(repository: any PostRepository) {
        self.repository = repository
    }

    /// すべての投稿を取得して返す。
    public func execute() async throws -> [Post] {
        try await repository.fetchAll()
    }
}
