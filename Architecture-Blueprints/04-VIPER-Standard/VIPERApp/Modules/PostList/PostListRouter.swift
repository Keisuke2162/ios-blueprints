import SwiftUI

/// PostList モジュールの Router。
/// 全パーツの生成と依存注入を `buildModule()` に集約する。
///
/// VIPER における Router の役割:
///   1. Module の組み立て（Factory）: 各パーツを生成し、依存関係を注入する
///   2. 画面遷移: 遷移先の Module を生成し、ナビゲーションを実行する
///
/// SwiftUI では NavigationStack/NavigationLink が遷移を管理するため、
/// Router は主に Module Factory としての役割を担う。
enum PostListRouter: PostListRouterProtocol {

    /// PostList モジュールの全パーツを生成・結合し、完成した View を返す。
    ///
    /// 依存の組み立て順:
    ///   APIClient → Interactor → Presenter → View
    @MainActor
    static func buildModule() -> PostListView<PostListPresenter> {
        let interactor = PostListInteractor()
        let presenter = PostListPresenter(interactor: interactor)
        return PostListView(presenter: presenter)
    }
}
