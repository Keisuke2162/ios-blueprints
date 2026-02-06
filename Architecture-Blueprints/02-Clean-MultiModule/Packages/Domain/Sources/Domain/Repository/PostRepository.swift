/// 投稿データへのアクセスを抽象化するリポジトリプロトコル。
/// Domain 層はこのプロトコルのみを知り、具象実装（API, DB 等）には依存しない。
/// 具象実装は Infra 層で提供する。
public protocol PostRepository: Sendable {
    /// すべての投稿を取得する。
    func fetchAll() async throws -> [Post]

    /// 指定された ID の投稿を取得する。
    func fetch(id: Int) async throws -> Post
}
