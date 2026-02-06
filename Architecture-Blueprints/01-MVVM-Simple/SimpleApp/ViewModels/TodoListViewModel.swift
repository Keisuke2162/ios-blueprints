import Foundation
import Observation

/// TODO リスト画面のロジックを管理する ViewModel。
///
/// `TodoFetching` プロトコル経由で依存を受け取るため、
/// Preview やテストではモック（`MockTodoFetcher`）に差し替え可能。
///
/// 使用例（View 側）:
///
///     @State private var viewModel = TodoListViewModel()
///
/// 使用例（Preview）:
///
///     TodoListView(viewModel: TodoListViewModel(fetcher: MockTodoFetcher()))
@Observable
@MainActor
final class TodoListViewModel {

    // MARK: - Published State

    private(set) var todos: [Todo] = []
    private(set) var isLoading = false
    var errorMessage: String?

    // MARK: - Filter

    var filter: TodoFilter = .all

    enum TodoFilter: String, CaseIterable, Identifiable {
        case all = "すべて"
        case incomplete = "未完了"
        case completed = "完了済み"

        var id: String { rawValue }
    }

    var filteredTodos: [Todo] {
        switch filter {
        case .all:
            return todos
        case .incomplete:
            return todos.filter { !$0.completed }
        case .completed:
            return todos.filter { $0.completed }
        }
    }

    // MARK: - Dependencies

    private let fetcher: TodoFetching

    // MARK: - Init

    init(fetcher: TodoFetching = APIClient()) {
        self.fetcher = fetcher
    }

    // MARK: - Actions

    func fetchTodos() async {
        isLoading = true
        errorMessage = nil

        do {
            todos = try await fetcher.fetchTodos()
        } catch {
            errorMessage = (error as? AppError)?.errorDescription
                ?? error.localizedDescription
        }

        isLoading = false
    }
}
