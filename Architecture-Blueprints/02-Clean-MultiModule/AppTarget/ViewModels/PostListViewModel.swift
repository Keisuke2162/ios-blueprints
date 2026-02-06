import Foundation
import Observation
import Domain
import UseCase

/// 投稿一覧画面のロジックを管理する ViewModel。
/// FetchPostsUseCase を介してデータを取得し、View にバインドする。
@Observable
@MainActor
final class PostListViewModel {

    // MARK: - State

    private(set) var posts: [Post] = []
    private(set) var isLoading = false
    var errorMessage: String?

    // MARK: - Dependencies

    private let fetchPostsUseCase: FetchPostsUseCase

    // MARK: - Init

    init(fetchPostsUseCase: FetchPostsUseCase) {
        self.fetchPostsUseCase = fetchPostsUseCase
    }

    // MARK: - Actions

    func fetchPosts() async {
        isLoading = true
        errorMessage = nil

        do {
            posts = try await fetchPostsUseCase.execute()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
