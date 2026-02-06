import SwiftUI
import Domain
import UseCase

/// 投稿一覧を表示するメイン画面。
struct PostListView: View {
    @State private var viewModel: PostListViewModel

    init(viewModel: PostListViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.posts.isEmpty {
                    loadingView
                } else if let errorMessage = viewModel.errorMessage, viewModel.posts.isEmpty {
                    errorView(message: errorMessage)
                } else {
                    postList
                }
            }
            .navigationTitle("Posts")
            .refreshable {
                await viewModel.fetchPosts()
            }
            .task {
                if viewModel.posts.isEmpty {
                    await viewModel.fetchPosts()
                }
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
                Task {
                    await viewModel.fetchPosts()
                }
            }
            .buttonStyle(.bordered)
        }
    }

    private var postList: some View {
        List(viewModel.posts) { post in
            PostRowView(post: post)
        }
        .listStyle(.plain)
    }
}

// MARK: - Preview

#Preview("実データ風") {
    let mockRepo = MockPostRepository()
    let useCase = FetchPostsUseCase(repository: mockRepo)
    PostListView(viewModel: PostListViewModel(fetchPostsUseCase: useCase))
}

#Preview("エラー") {
    let mockRepo = MockPostRepository(
        result: .failure(URLError(.notConnectedToInternet))
    )
    let useCase = FetchPostsUseCase(repository: mockRepo)
    PostListView(viewModel: PostListViewModel(fetchPostsUseCase: useCase))
}
