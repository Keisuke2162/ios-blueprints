import Foundation

/// JSONPlaceholder /posts API のエンドポイント定義。
enum PostEndpoint: APIEndpoint {
    case list
    case get(id: Int)

    var baseURL: URL {
        URL(string: "https://jsonplaceholder.typicode.com")!
    }

    var path: String {
        switch self {
        case .list:
            return "/posts"
        case .get(let id):
            return "/posts/\(id)"
        }
    }

    var method: HTTPMethod { .get }

    var headers: [String: String] {
        ["Accept": "application/json"]
    }

    var body: Data? { nil }

    var queryItems: [URLQueryItem]? { nil }
}
