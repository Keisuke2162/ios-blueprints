import SwiftUI

/// PostList モジュールの View。
///
/// Presenter Protocol に対して Generic になっており、
/// 本番では `PostListPresenter`、Preview では `MockPostListPresenter` を注入できる。
///
/// View はロジックを一切持たず、以下のみを行う:
///   - Presenter の @Published プロパティを表示する
///   - ユーザーイベントを Presenter に通知する
struct PostListView<Presenter: PostListPresenterProtocol>: View {
    @StateObject var presenter: Presenter

    init(presenter: Presenter) {
        _presenter = StateObject(wrappedValue: presenter)
    }

    var body: some View {
        NavigationStack {
            Group {
                if presenter.isLoading && presenter.posts.isEmpty {
                    loadingView
                } else if let errorMessage = presenter.errorMessage, presenter.posts.isEmpty {
                    errorView(message: errorMessage)
                } else {
                    postList
                }
            }
            .navigationTitle("Posts")
            .refreshable {
                await presenter.onRefresh()
            }
            .task {
                presenter.onAppear()
            }
        }
    }

    // MARK: - Subviews

    private var loadingView: some View {
        ProgressView("読み込み中...")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(message: String) -> some View {
        ContentUnavailableView {
            Label("読み込みに失敗", systemImage: "wifi.exclamationmark")
        } description: {
            Text(message)
        } actions: {
            Button("再試行") {
                presenter.onAppear()
            }
            .buttonStyle(.bordered)
        }
    }

    private var postList: some View {
        List(presenter.posts) { post in
            PostRowView(post: post)
        }
        .listStyle(.plain)
        .overlay {
            if presenter.posts.isEmpty && !presenter.isLoading {
                ContentUnavailableView(
                    "投稿がありません",
                    systemImage: "doc.text"
                )
            }
        }
    }
}

// MARK: - PostRowView

/// 投稿リストの各行を表示するコンポーネント。
struct PostRowView: View {
    let post: Post

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(post.title)
                .font(.headline)
                .lineLimit(2)

            Text(post.body)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview

#Preview("実データ風") {
    PostListView(presenter: MockPostListPresenter())
}

#Preview("ローディング") {
    PostListView(presenter: MockPostListPresenter(isLoading: true, posts: []))
}

#Preview("エラー") {
    PostListView(presenter: MockPostListPresenter(
        posts: [],
        errorMessage: "ネットワーク接続を確認してください。"
    ))
}

#Preview("行コンポーネント") {
    List(Post.sampleData) { post in
        PostRowView(post: post)
    }
    .listStyle(.plain)
}
