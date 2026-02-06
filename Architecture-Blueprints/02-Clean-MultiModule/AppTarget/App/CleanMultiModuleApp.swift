import SwiftUI

@main
struct CleanMultiModuleApp: App {
    private let container = DependencyContainer()

    var body: some Scene {
        WindowGroup {
            PostListView(
                viewModel: PostListViewModel(
                    fetchPostsUseCase: container.fetchPostsUseCase
                )
            )
        }
    }
}
