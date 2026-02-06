import Domain

/// JSONPlaceholder /posts API のレスポンスに対応する Data Transfer Object。
/// API のレスポンス構造と Domain Entity の間の変換を担う。
/// Infra 内部でのみ使用し、外部には Domain の Post エンティティを返す。
struct PostDTO: Codable, Sendable {
    let userId: Int
    let id: Int
    let title: String
    let body: String

    func toDomain() -> Post {
        Post(id: id, userId: userId, title: title, body: body)
    }
}
