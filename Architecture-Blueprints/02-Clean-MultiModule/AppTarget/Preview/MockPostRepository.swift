import Foundation
import Domain

/// Preview・テスト用の PostRepository モック実装。
/// 固定データを即座に返す。エラーシナリオのテストも可能。
struct MockPostRepository: PostRepository {
    var result: Result<[Post], Error> = .success(Post.sampleData)

    func fetchAll() async throws -> [Post] {
        try result.get()
    }

    func fetch(id: Int) async throws -> Post {
        let posts = try result.get()
        guard let post = posts.first(where: { $0.id == id }) else {
            throw NSError(domain: "Mock", code: 404,
                          userInfo: [NSLocalizedDescriptionKey: "Post not found"])
        }
        return post
    }
}
