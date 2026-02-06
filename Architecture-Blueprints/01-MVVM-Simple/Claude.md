# 01-MVVM-Simple — プロジェクト固有ルール

本プロジェクトはルート `Claude.md` および `Shared-Assets/Claude-Base.md` の規約に従う。
以下はプロジェクト固有の補足事項である。


## 概要

単一モジュール・迅速開発用の MVVM アーキテクチャブループリント。
小〜中規模のアプリを素早く立ち上げる際のリファレンス実装として使用する。

- **対象規模**: 画面数 1〜10 程度の小規模アプリ
- **アーキテクチャ**: MVVM（Model-View-ViewModel）
- **モジュール構成**: 単一ターゲット（マルチモジュール分割なし）
- **最小デプロイターゲット**: iOS 17.0


## ディレクトリ構成

```
SimpleApp/
├── App/
│   └── SimpleAppApp.swift      # @main エントリポイント
├── Models/
│   └── Todo.swift              # データモデル
├── Networking/
│   └── Networking.swift        # API-Template.swift ベースの通信層
├── ViewModels/
│   └── TodoListViewModel.swift # 画面ロジック
└── Views/
    ├── TodoListView.swift      # メインリスト画面
    └── TodoRowView.swift       # リスト行コンポーネント
```


## 設計方針

- **View** は描画のみ。ロジックは ViewModel に委譲する。
- **ViewModel** は `@Observable` + `@MainActor` で定義する。
- **Model** は `Codable` + `Identifiable` + `Sendable` に準拠する。
- **Networking** は `Shared-Assets/API-Template.swift` の構造をそのまま使用し、具象エンドポイントを追加する。
- **Mock 注入**: ViewModel のイニシャライザでプロトコル経由の依存を受け取り、Preview やテストでモックに差し替え可能にする。
