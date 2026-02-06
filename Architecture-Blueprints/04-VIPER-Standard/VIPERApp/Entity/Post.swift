import Foundation

/// 投稿を表す Entity。
/// VIPER の Entity はビジネスロジックを持たない純粋なデータ構造。
struct Post: Codable, Sendable, Identifiable, Equatable {
    let userId: Int
    let id: Int
    let title: String
    let body: String
}

// MARK: - Sample Data

extension Post {
    static let sampleData: [Post] = [
        Post(userId: 1, id: 1,
             title: "VIPER アーキテクチャの基本",
             body: "VIPER は View, Interactor, Presenter, Entity, Router の5つの要素で構成されるアーキテクチャです。"),
        Post(userId: 1, id: 2,
             title: "Protocol 指向で疎結合を実現",
             body: "各パーツは Protocol を介して通信するため、Mock への差し替えが容易でテスタビリティが高くなります。"),
        Post(userId: 2, id: 3,
             title: "SwiftUI と VIPER の融合",
             body: "SwiftUI の ObservableObject を活用することで、従来の delegate パターンによる循環参照問題を回避できます。"),
        Post(userId: 2, id: 4,
             title: "Router によるモジュール組み立て",
             body: "Router の buildModule() で全パーツの生成と依存注入を一箇所に集約し、モジュールの構成を明確にします。"),
        Post(userId: 3, id: 5,
             title: "async/await で Interactor をシンプルに",
             body: "async/await を使えば Interactor から Presenter への Output delegate が不要になり、コードが大幅に簡潔になります。"),
    ]
}
