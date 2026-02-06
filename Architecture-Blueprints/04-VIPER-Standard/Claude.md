# 04-VIPER-Standard — プロジェクト固有ルール

本プロジェクトはルート `Claude.md` および `Shared-Assets/Claude-Base.md` の規約に従う。
以下はプロジェクト固有の補足事項である。


## 概要

VIPER (View-Interactor-Presenter-Entity-Router) アーキテクチャのブループリント。
各責務を物理的に分離し、Protocol を介した通信で完全なテスタビリティを確保する。

- **対象規模**: 画面数 10〜100 程度の中〜大規模アプリ
- **アーキテクチャ**: VIPER（SwiftUI 適応版）
- **モジュール構成**: Module 単位のフォルダ分割
- **最小デプロイターゲット**: iOS 17.0


## VIPER 各パーツの責務

| パーツ | 責務 | 本プロジェクトでの実装 |
|---|---|---|
| **View** | UI の描画とユーザーイベントの Presenter への通知。ロジックを一切持たない。 | SwiftUI View。Presenter Protocol を Generic で受け取る。 |
| **Interactor** | ビジネスロジック。API やデータベースからデータを取得・加工する。 | `PostListInteractorProtocol` 準拠。APIClient を使用。 |
| **Presenter** | View からのイベントを受け取り Interactor に指示。結果を View 表示用に整形する。 | `ObservableObject` + `@Published`。View が observe する。 |
| **Entity** | シンプルなデータ構造。ビジネスロジックを持たない。 | `Post` struct (Codable, Identifiable)。 |
| **Router** | 画面遷移ロジック。Module の組み立て（DI）と遷移先の View 生成を担当。 | `PostListRouter.buildModule()` で全パーツを結合して返す。 |


## ディレクトリ構成

```
04-VIPER-Standard/
├── Claude.md
├── project.yml
└── VIPERApp/
    ├── App/VIPERStandardApp.swift
    ├── Entity/Post.swift
    ├── Networking/Networking.swift          # API-Template.swift ベース
    ├── Modules/
    │   └── PostList/
    │       ├── PostListContract.swift       # 全 Protocol 定義
    │       ├── PostListView.swift           # Generic<Presenter>
    │       ├── PostListPresenter.swift      # ObservableObject
    │       ├── PostListInteractor.swift     # APIClient 使用
    │       └── PostListRouter.swift         # Module 組み立て
    └── Preview/
        └── MockPostListPresenter.swift      # Preview 用 Mock
```


## 強参照・弱参照の管理（循環参照回避）

VIPER は5つのパーツが相互に参照するため、循環参照に特に注意が必要。
本プロジェクトでは SwiftUI + async/await を採用し、従来の UIKit VIPER で問題となる
循環参照の大部分を構造的に解消している。

### 本プロジェクトの参照関係

```
View (@StateObject) ── strong ──→ Presenter
Presenter ── strong ──→ Interactor
Presenter ── strong ──→ Router (optional)
```

循環参照が発生しない理由:

1. **Presenter → View のコールバックが不要**: SwiftUI の `ObservableObject` + `@Published` により、Presenter の状態変更が自動的に View に反映される。UIKit VIPER で必要だった `weak var view: ViewProtocol?` のデリゲートパターンが不要。

2. **Interactor → Presenter のコールバックが不要**: async/await の戻り値でデータを返すため、Interactor が Presenter への参照（`weak var output: InteractorOutputProtocol?`）を持つ必要がない。

3. **Router → View の参照が不要**: SwiftUI では Router が View インスタンスを返す（`buildModule() -> some View`）ため、Router が View を保持する必要がない。

### UIKit VIPER との比較（参考）

UIKit で VIPER を実装する場合は以下の弱参照が必須:

| 参照 | UIKit VIPER | SwiftUI VIPER（本プロジェクト） |
|---|---|---|
| Presenter → View | **weak**（循環参照回避） | 不要（ObservableObject で自動反映） |
| Interactor → Presenter | **weak**（Output delegate） | 不要（async/await の戻り値） |
| Router → View | **weak**（遷移元参照） | 不要（View を返すだけ） |

### クロージャ内での注意

Presenter 内の `Task` クロージャや `.task` modifier 内で `self` をキャプチャする場合:

```swift
// OK — Task は構造的に有限寿命なので strong capture で問題ない
func onAppear() {
    Task {
        await loadPosts() // self を暗黙キャプチャ
    }
}

// NG — 長寿命のクロージャでは [weak self] が必要
somePublisher.sink { [weak self] value in
    self?.handleValue(value)
}
```

Task は完了すれば自動的にキャプチャを解放するため、短命な Task 内での strong capture は安全。ただし、無限ループやキャンセルされない長寿命 Task では `[weak self]` を検討すること。


## 設計方針

- **Contract ファイル**: 各 Module の全 Protocol を `Contract.swift` に集約する。パーツ間の通信規約が一目でわかるようにする。
- **Generic View**: View は Presenter の Protocol に対して Generic にし、Mock Presenter の注入で Preview・テストを可能にする。
- **Router = Module Factory**: Router の `buildModule()` が全パーツの生成と DI を担う。Module の組み立て方法が1箇所に集約される。
- **Networking**: `Shared-Assets/API-Template.swift` の設計を継承した APIClient を `Networking/` に配置する。
