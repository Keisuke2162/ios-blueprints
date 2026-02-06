import Infra
import UseCase

/// アプリ全体の依存関係を組み立てる DI コンテナ。
/// Initializer Injection により、各レイヤーのオブジェクトを生成・結合する。
///
/// 依存の流れ:
///   APIClient → PostRepositoryImpl → FetchPostsUseCase → ViewModel
@MainActor
final class DependencyContainer {
    let fetchPostsUseCase: FetchPostsUseCase

    init() {
        let apiClient = APIClient()
        let postRepository = PostRepositoryImpl(apiClient: apiClient)
        self.fetchPostsUseCase = FetchPostsUseCase(repository: postRepository)
    }
}
