import SwiftUI

/// TODO リストの各行を表示するコンポーネント。
struct TodoRowView: View {
    let todo: Todo

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: todo.completed ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(todo.completed ? .green : .secondary)
                .imageScale(.large)
                .accessibilityLabel(todo.completed ? "完了" : "未完了")

            Text(todo.title)
                .strikethrough(todo.completed)
                .foregroundStyle(todo.completed ? .secondary : .primary)
                .lineLimit(2)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Preview

#Preview {
    List {
        TodoRowView(todo: Todo(userId: 1, id: 1, title: "完了済みのタスク", completed: true))
        TodoRowView(todo: Todo(userId: 1, id: 2, title: "未完了のタスク", completed: false))
        TodoRowView(todo: Todo(userId: 1, id: 3, title: "とても長いタスク名がここに入る場合の表示確認用テキスト", completed: false))
    }
    .listStyle(.plain)
}
