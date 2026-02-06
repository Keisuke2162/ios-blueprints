import ComposableArchitecture
import SwiftUI

/// 投稿一覧を表示する View。
/// Store を受け取り、Action の送信と State の読み取りのみを行う。
/// ロジック（エラーハンドリング含む）は一切持たず、すべて Reducer に委譲する。
public struct PostListView: View {
    @Bindable public var store: StoreOf<PostListFeature>

    public init(store: StoreOf<PostListFeature>) {
        self.store = store
    }

    public var body: some View {
        NavigationStack {
            Group {
                if store.isLoading && store.posts.isEmpty {
                    loadingView
                } else if store.posts.isEmpty {
                    emptyView
                } else {
                    postList
                }
            }
            .navigationTitle("Posts")
            .task { store.send(.onAppear) }
            .refreshable { await store.send(.refresh).finish() }
            .alert($store.scope(state: \.alert, action: \.alert))
        }
    }

    // MARK: - Subviews

    private var loadingView: some View {
        ProgressView("読み込み中...")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyView: some View {
        ContentUnavailableView(
            "投稿がありません",
            systemImage: "doc.text",
            description: Text("Pull-to-Refresh で再取得できます")
        )
    }

    private var postList: some View {
        List(store.posts) { post in
            PostRowView(post: post)
        }
        .listStyle(.plain)
    }
}

// MARK: - Preview

#Preview("サンプルデータ") {
    PostListView(
        store: Store(
            initialState: PostListFeature.State(posts: Post.sampleData)
        ) {
            PostListFeature()
        }
    )
}

#Preview("API 取得（Preview 用 Dependency）") {
    PostListView(
        store: Store(initialState: PostListFeature.State()) {
            PostListFeature()
        }
    )
}

#Preview("エラー Alert") {
    PostListView(
        store: Store(
            initialState: PostListFeature.State(
                alert: AlertState {
                    TextState("読み込みエラー")
                } actions: {
                    ButtonState(action: .retryTapped) { TextState("再試行") }
                    ButtonState(role: .cancel) { TextState("閉じる") }
                } message: {
                    TextState("データの読み込みに失敗しました。")
                }
            )
        ) {
            PostListFeature()
        }
    )
}
