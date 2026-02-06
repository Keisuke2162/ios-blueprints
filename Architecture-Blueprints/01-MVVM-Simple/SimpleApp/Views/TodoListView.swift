import SwiftUI

/// TODO リストのメイン画面。
/// ViewModel から取得したデータを List で表示し、フィルター切り替え・リロードに対応する。
struct TodoListView: View {
    @State private var viewModel: TodoListViewModel

    init(viewModel: TodoListViewModel = TodoListViewModel()) {
        self._viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.todos.isEmpty {
                    loadingView
                } else if let errorMessage = viewModel.errorMessage, viewModel.todos.isEmpty {
                    errorView(message: errorMessage)
                } else {
                    todoList
                }
            }
            .navigationTitle("TODO")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    filterMenu
                }
            }
            .refreshable {
                await viewModel.fetchTodos()
            }
            .task {
                if viewModel.todos.isEmpty {
                    await viewModel.fetchTodos()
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
                    await viewModel.fetchTodos()
                }
            }
            .buttonStyle(.bordered)
        }
    }

    private var todoList: some View {
        List(viewModel.filteredTodos) { todo in
            TodoRowView(todo: todo)
        }
        .listStyle(.plain)
        .overlay {
            if viewModel.filteredTodos.isEmpty {
                ContentUnavailableView(
                    "該当する TODO がありません",
                    systemImage: "checklist"
                )
            }
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker("フィルター", selection: $viewModel.filter) {
                ForEach(TodoListViewModel.TodoFilter.allCases) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
        } label: {
            Label("フィルター", systemImage: "line.3.horizontal.decrease.circle")
        }
    }
}

// MARK: - Preview

#Preview("実データ風") {
    TodoListView(viewModel: TodoListViewModel(fetcher: MockTodoFetcher()))
}

#Preview("ローディング") {
    TodoListView(viewModel: {
        let vm = TodoListViewModel(fetcher: MockTodoFetcher(result: .success([])))
        return vm
    }())
}

#Preview("エラー") {
    TodoListView(viewModel: TodoListViewModel(
        fetcher: MockTodoFetcher(result: .failure(AppError.networkError(URLError(.notConnectedToInternet))))
    ))
}
