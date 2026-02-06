import Foundation

/// JSONPlaceholder /posts のレスポンスに対応するモデル。
public struct Post: Codable, Sendable, Identifiable, Equatable {
    public let userId: Int
    public let id: Int
    public let title: String
    public let body: String

    public init(userId: Int, id: Int, title: String, body: String) {
        self.userId = userId
        self.id = id
        self.title = title
        self.body = body
    }
}

// MARK: - Sample Data

extension Post {
    /// Preview・テスト用のサンプルデータ。
    public static let sampleData: [Post] = [
        Post(userId: 1, id: 1,
             title: "TCA で状態管理を一元化する",
             body: "The Composable Architecture は、アプリの状態を一元管理し、副作用をテスト可能にする Swift フレームワークです。"),
        Post(userId: 1, id: 2,
             title: "Reducer パターンの基本",
             body: "Reducer は State と Action を受け取り、新しい State と Effect を返す純粋関数です。ビジネスロジックをここに集約します。"),
        Post(userId: 2, id: 3,
             title: "@Dependency で副作用を管理する",
             body: "ネットワーク通信やデータベースアクセスなどの副作用は @Dependency で注入し、テスト時にモックに差し替えます。"),
        Post(userId: 2, id: 4,
             title: "TestStore による宣言的テスト",
             body: "TestStore を使えば、Action 送信 → State 変化 → Effect 結果の流れを宣言的に検証できます。"),
        Post(userId: 3, id: 5,
             title: "Feature 単位のモジュール分割",
             body: "Feature ごとに SPM パッケージを作成することで、ビルド時間の短縮と関心事の分離を実現します。"),
    ]
}
