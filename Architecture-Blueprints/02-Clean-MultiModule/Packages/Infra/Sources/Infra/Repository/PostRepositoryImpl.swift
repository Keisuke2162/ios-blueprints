import Domain

/// PostRepository の具象実装。
/// APIClient を使用して JSONPlaceholder から投稿データを取得し、
/// DTO → Domain Entity に変換して返す。
public final class PostRepositoryImpl: PostRepository, @unchecked Sendable {
    private let apiClient: APIClient

    public init(apiClient: APIClient = APIClient()) {
        self.apiClient = apiClient
    }

    public func fetchAll() async throws -> [Post] {
        let dtos: [PostDTO] = try await apiClient.request(PostEndpoint.list)
        return dtos.map { $0.toDomain() }
    }

    public func fetch(id: Int) async throws -> Post {
        let dto: PostDTO = try await apiClient.request(PostEndpoint.get(id: id))
        return dto.toDomain()
    }
}
