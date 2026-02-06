import ComposableArchitecture
import Foundation

/// 投稿一覧画面の Feature。
/// State, Action, Reducer を1つの @Reducer にカプセル化する。
///
/// 動作フロー:
///   1. 画面表示時に `.onAppear` が送信される
///   2. Reducer が PostClient.fetchAll() を Effect として発行
///   3. 結果が `.postsResponse` で返り、成功なら State を更新、失敗なら Alert を表示
///   4. Alert の「再試行」ボタンで再取得が可能
@Reducer
public struct PostListFeature {

    // MARK: - State

    @ObservableState
    public struct State: Equatable {
        public var posts: [Post] = []
        public var isLoading = false
        @Presents public var alert: AlertState<Action.Alert>?

        public init(
            posts: [Post] = [],
            isLoading: Bool = false,
            alert: AlertState<Action.Alert>? = nil
        ) {
            self.posts = posts
            self.isLoading = isLoading
            self.alert = alert
        }
    }

    // MARK: - Action

    public enum Action {
        /// 画面の初回表示時に送信される。
        case onAppear
        /// Pull-to-Refresh 時に送信される。
        case refresh
        /// API レスポンスの結果。
        case postsResponse(Result<[Post], Error>)
        /// Alert からのアクション。
        case alert(PresentationAction<Alert>)

        @CasePathable
        public enum Alert: Equatable, Sendable {
            /// 「再試行」ボタンがタップされた。
            case retryTapped
        }
    }

    // MARK: - Dependencies

    @Dependency(\.postClient) var postClient

    // MARK: - Init

    public init() {}

    // MARK: - Reducer

    public var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                guard state.posts.isEmpty else { return .none }
                return fetchPosts(state: &state)

            case .refresh:
                return fetchPosts(state: &state)

            case .postsResponse(.success(let posts)):
                state.isLoading = false
                state.posts = posts
                return .none

            case .postsResponse(.failure):
                state.isLoading = false
                state.alert = AlertState {
                    TextState("読み込みエラー")
                } actions: {
                    ButtonState(action: .retryTapped) {
                        TextState("再試行")
                    }
                    ButtonState(role: .cancel) {
                        TextState("閉じる")
                    }
                } message: {
                    TextState("データの読み込みに失敗しました。\nネットワーク接続を確認してください。")
                }
                return .none

            case .alert(.presented(.retryTapped)):
                return fetchPosts(state: &state)

            case .alert:
                return .none
            }
        }
        .ifLet(\.$alert, action: \.alert)
    }

    // MARK: - Private

    private func fetchPosts(state: inout State) -> Effect<Action> {
        state.isLoading = true
        return .run { send in
            await send(
                .postsResponse(
                    Result { try await postClient.fetchAll() }
                )
            )
        }
    }
}
