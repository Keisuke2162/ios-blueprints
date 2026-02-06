import Foundation

/// PostList モジュールの Presenter。
/// View からのイベントを受け取り、Interactor にデータ取得を指示し、
/// 結果を @Published プロパティ経由で View に反映する。
///
/// 参照関係:
///   View (@StateObject) ── strong ──→ Presenter ── strong ──→ Interactor
///   （Interactor → Presenter の逆参照は不要: async/await で戻り値を返すため）
@MainActor
final class PostListPresenter: PostListPresenterProtocol {

    // MARK: - Published State

    @Published private(set) var posts: [Post] = []
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    // MARK: - Dependencies (strong references)

    private let interactor: any PostListInteractorProtocol

    // MARK: - Init

    init(interactor: any PostListInteractorProtocol) {
        self.interactor = interactor
    }

    // MARK: - Presenter Protocol

    func onAppear() {
        guard posts.isEmpty else { return }
        Task { await loadPosts() }
    }

    func onRefresh() async {
        await loadPosts()
    }

    // MARK: - Private

    private func loadPosts() async {
        isLoading = true
        errorMessage = nil

        do {
            posts = try await interactor.fetchPosts()
        } catch {
            errorMessage = (error as? AppError)?.errorDescription
                ?? error.localizedDescription
        }

        isLoading = false
    }
}
