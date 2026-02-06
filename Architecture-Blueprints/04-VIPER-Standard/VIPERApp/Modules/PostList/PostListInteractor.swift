import Foundation

/// PostList モジュールの Interactor。
/// APIClient を使用して JSONPlaceholder から投稿データを取得する。
/// Protocol 経由で Presenter から呼び出され、async/await の戻り値でデータを返す。
final class PostListInteractor: PostListInteractorProtocol, Sendable {
    private let apiClient: APIClient

    init(apiClient: APIClient = APIClient()) {
        self.apiClient = apiClient
    }

    func fetchPosts() async throws -> [Post] {
        try await apiClient.request(PostEndpoint.list)
    }
}
