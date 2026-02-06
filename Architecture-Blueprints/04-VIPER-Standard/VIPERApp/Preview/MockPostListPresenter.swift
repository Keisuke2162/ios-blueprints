import Foundation

/// Preview・テスト用の Mock Presenter。
/// PostListPresenterProtocol に準拠し、固定データを返す。
/// View の表示パターン（データ表示 / ローディング / エラー）を
/// init パラメータで切り替え可能。
@MainActor
final class MockPostListPresenter: PostListPresenterProtocol {

    @Published var posts: [Post]
    @Published var isLoading: Bool
    @Published var errorMessage: String?

    init(
        isLoading: Bool = false,
        posts: [Post] = Post.sampleData,
        errorMessage: String? = nil
    ) {
        self.isLoading = isLoading
        self.posts = posts
        self.errorMessage = errorMessage
    }

    func onAppear() {
        // Mock: 何もしない（Preview では初期値をそのまま表示）
    }

    func onRefresh() async {
        // Mock: 短い遅延後にサンプルデータをリロードする動作を模擬
        isLoading = true
        try? await Task.sleep(for: .milliseconds(500))
        posts = Post.sampleData
        isLoading = false
    }
}
