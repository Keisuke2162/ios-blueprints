# 03-TCA-Standard — プロジェクト固有ルール

本プロジェクトはルート `Claude.md` および `Shared-Assets/Claude-Base.md` の規約に従う。
以下はプロジェクト固有の補足事項である。


## 概要

The Composable Architecture (TCA) を使用したブループリント。
状態管理の一元化、副作用のテスタビリティ、Feature 単位のモジュール分割を重視する場合のリファレンス実装。

- **対象規模**: 画面数 5〜50 程度の中規模アプリ
- **アーキテクチャ**: TCA (The Composable Architecture)
- **モジュール構成**: Feature 単位で SPM パッケージ化
- **最小デプロイターゲット**: iOS 17.0
- **依存ライブラリ**: swift-composable-architecture 1.17+


## TCA の主要概念（本プロジェクトでの使い方）

- **State**: 画面の全状態を `@ObservableState` 付きの struct で表現する。`Equatable` 準拠必須。
- **Action**: ユーザー操作やシステムイベントを enum の case で定義する。
- **Reducer**: `@Reducer` マクロを使用。State と Action を受け取り、新しい State と Effect を返す。
- **Store**: State を保持し、Action の dispatch と Effect の実行を担う。アプリのルートで生成し、子 View に渡す。
- **@Dependency**: 外部依存（API クライアント等）を DI する仕組み。`liveValue`（本番）、`previewValue`（Preview）、`testValue`（テスト）の 3 つを定義する。


## ディレクトリ構成

```
03-TCA-Standard/
├── Claude.md
├── project.yml
├── Packages/
│   └── FeaturePost/
│       ├── Package.swift
│       └── Sources/FeaturePost/
│           ├── Model/Post.swift               # データモデル + サンプルデータ
│           ├── Client/PostClient.swift         # @DependencyClient（live/preview/test）
│           ├── Feature/PostListFeature.swift   # @Reducer（State, Action, body）
│           └── View/
│               ├── PostListView.swift          # メインリスト画面
│               └── PostRowView.swift           # リスト行コンポーネント
└── AppTarget/
    └── App/TCAStandardApp.swift               # @main + Store 生成
```


## 設計方針

- **1 Feature = 1 パッケージ**: Feature ごとに SPM パッケージを分割する。Reducer, State, Action, View を同一パッケージにカプセル化する。
- **@Dependency による DI**: ネットワーク層は `@DependencyClient` で定義し、`liveValue` / `previewValue` / `testValue` を実装する。
- **エラーハンドリング**: 通信エラーは Reducer 内で `AlertState` に変換し、View は `.alert` modifier で表示するだけ。エラーロジックが View に漏れない。
- **テスタビリティ**: `TestStore` を使えば、Action の送信 → State の変化 → Effect の結果を宣言的にテストできる。
