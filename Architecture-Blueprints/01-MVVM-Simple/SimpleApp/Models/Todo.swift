import Foundation

/// JSONPlaceholder /todos のレスポンスモデル。
///
/// API レスポンス例:
///
///     {
///       "userId": 1,
///       "id": 1,
///       "title": "delectus aut autem",
///       "completed": false
///     }
struct Todo: Codable, Identifiable, Sendable {
    let userId: Int
    let id: Int
    let title: String
    let completed: Bool
}
