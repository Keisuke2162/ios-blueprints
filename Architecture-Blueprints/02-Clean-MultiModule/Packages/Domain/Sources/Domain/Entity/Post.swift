import Foundation

/// 投稿を表すドメインエンティティ。
/// API レスポンスの構造には依存せず、アプリ内部で使用する純粋なデータ型。
public struct Post: Sendable, Identifiable, Equatable {
    public let id: Int
    public let userId: Int
    public let title: String
    public let body: String

    public init(id: Int, userId: Int, title: String, body: String) {
        self.id = id
        self.userId = userId
        self.title = title
        self.body = body
    }
}

// MARK: - Sample Data

extension Post {
    /// Preview・テスト用のサンプルデータ。
    public static let sampleData: [Post] = [
        Post(id: 1, userId: 1,
             title: "SwiftUI で宣言的 UI を構築する",
             body: "SwiftUI は宣言的なシンタックスで UI を記述できるフレームワークです。状態管理と連携して、データの変更が自動的に画面に反映されます。"),
        Post(id: 2, userId: 1,
             title: "Clean Architecture の基本概念",
             body: "Clean Architecture はソフトウェアの関心事を層で分離する設計手法です。ビジネスロジックを外部依存から守ることで、テストしやすく変更に強いコードを実現します。"),
        Post(id: 3, userId: 2,
             title: "Swift Concurrency 入門",
             body: "async/await を使った非同期処理は、コールバック地獄を解消し、直線的で読みやすいコードを書けるようにします。actor による安全な共有状態管理も重要な機能です。"),
        Post(id: 4, userId: 2,
             title: "SPM マルチモジュール構成のメリット",
             body: "Swift Package Manager でモジュールを分割することで、ビルド時間の短縮、依存関係の明確化、コードの再利用性向上が期待できます。"),
        Post(id: 5, userId: 3,
             title: "依存性注入によるテスタビリティ向上",
             body: "Initializer Injection を用いることで、テスト時にモックオブジェクトを差し込みやすくなり、ユニットテストの信頼性が向上します。"),
    ]
}
