import SwiftUI

// =============================================================================
// PostListContract.swift — PostList モジュールの全 Protocol 定義
// =============================================================================
// VIPER の各パーツ間の通信規約をこのファイルに集約する。
// 新しいパーツを追加・変更する際は、まずここの Protocol を更新する。
// =============================================================================

// MARK: - Presenter Protocol (View → Presenter)

/// View が Presenter に対して呼び出すインターフェース。
/// ObservableObject に準拠し、@Published プロパティの変更を View が自動で検知する。
@MainActor
protocol PostListPresenterProtocol: ObservableObject {
    /// 投稿の一覧（View のリスト表示用）。
    var posts: [Post] { get }

    /// データ取得中かどうか。
    var isLoading: Bool { get }

    /// エラーメッセージ（nil ならエラーなし）。
    var errorMessage: String? { get }

    /// 画面が表示されたときに呼ばれる。
    func onAppear()

    /// Pull-to-Refresh 時に呼ばれる。
    func onRefresh() async
}

// MARK: - Interactor Protocol (Presenter → Interactor)

/// Presenter が Interactor に対して呼び出すインターフェース。
/// ビジネスロジックとデータ取得を担う。
/// async/await の戻り値でデータを返すため、Output delegate は不要。
protocol PostListInteractorProtocol: Sendable {
    /// API から投稿一覧を取得して返す。
    func fetchPosts() async throws -> [Post]
}

// MARK: - Router Protocol (Module 組み立て)

/// Module の組み立てと画面遷移を担うインターフェース。
@MainActor
protocol PostListRouterProtocol {
    /// PostList モジュールの全パーツを生成・結合し、View を返す。
    static func buildModule() -> PostListView<PostListPresenter>
}
