# ios-blueprints

iOS アプリ開発のための**アーキテクチャ設計図倉庫**。

MVVM、Clean Architecture、TCA、VIPER の4つの主要アーキテクチャを、**動作可能なコード**として収録しています。新規プロジェクト立ち上げ時にこのリポジトリをリファレンスとして指定することで、設計パターンに沿ったコードを素早く量産できます。

すべてのプロジェクトは [JSONPlaceholder](https://jsonplaceholder.typicode.com) API を使用しており、ビルド後すぐにデータ取得・一覧表示が確認できます。


## リポジトリ構成

```
ios-blueprints/
├── Claude.md                      # 量産ルール（プロジェクト生成時の共通指示）
├── Shared-Assets/                 # 全プロジェクト共通の資産
│   ├── .swiftlint.yml                 SwiftLint 設定
│   ├── Claude-Base.md                 コーディング規約
│   └── API-Template.swift             通信処理テンプレート
└── Architecture-Blueprints/       # アーキテクチャ別の設計図
    ├── 01-MVVM-Simple/                単一モジュール MVVM
    ├── 02-Clean-MultiModule/          SPM マルチモジュール Clean Architecture
    ├── 03-TCA-Standard/               The Composable Architecture
    └── 04-VIPER-Standard/             VIPER（SwiftUI 適応版）
```


## アーキテクチャ一覧と使い分け

### 01-MVVM-Simple

**単一モジュール・迅速開発向け**

| 項目 | 内容 |
|---|---|
| 対象規模 | 小規模（画面数 1〜10） |
| 特徴 | 最小構成で素早く立ち上げ可能 |
| 状態管理 | `@Observable` + `@MainActor` |
| API | JSONPlaceholder `/todos` |
| DI | init 注入 + `TodoFetching` プロトコル |

シンプルな TODO アプリ。`Views / ViewModels / Models / Networking` の4フォルダ構成で、MVVM の基本パターンを一通り網羅しています。

### 02-Clean-MultiModule

**SPM マルチモジュール・レイヤー分離向け**

| 項目 | 内容 |
|---|---|
| 対象規模 | 中〜大規模（画面数 10〜50） |
| 特徴 | Domain / Infra / UseCase を物理的に分離 |
| モジュール | SPM 3パッケージ + AppTarget |
| API | JSONPlaceholder `/posts` |
| DI | `DependencyContainer` による Initializer Injection |

依存は常に外側から内側へ流れます（`AppTarget → UseCase → Domain ← Infra`）。Domain は外部依存ゼロで、DTO → Entity の変換は Infra 内部に閉じています。

### 03-TCA-Standard

**The Composable Architecture（状態管理一元化）向け**

| 項目 | 内容 |
|---|---|
| 対象規模 | 中規模（画面数 5〜50） |
| 特徴 | 状態管理の一元化、副作用のテスタビリティ |
| 依存ライブラリ | swift-composable-architecture 1.17+ |
| API | JSONPlaceholder `/posts` |
| DI | `@Dependency` (`liveValue` / `previewValue` / `testValue`) |

`@Reducer` マクロで State / Action / Effect を1つにカプセル化。通信エラーは Reducer 内で `AlertState` に変換し、View はロジックを一切持ちません。

### 04-VIPER-Standard

**VIPER（責務の完全分離）向け**

| 項目 | 内容 |
|---|---|
| 対象規模 | 中〜大規模（画面数 10〜100） |
| 特徴 | Protocol ベースの完全な疎結合、Module 単位の分割 |
| 状態管理 | `ObservableObject` + `@Published` |
| API | JSONPlaceholder `/posts` |
| DI | Router の `buildModule()` で全パーツ結合 |

View は Presenter Protocol に対して Generic になっており、Mock 差し替えが容易です。SwiftUI + async/await により、従来の UIKit VIPER で問題となる循環参照を構造的に排除しています。


## 選定ガイド

| 判断基準 | MVVM-Simple | Clean-Multi | TCA | VIPER |
|---|:---:|:---:|:---:|:---:|
| 立ち上げ速度 | **最速** | 中 | 中 | 遅い |
| テスタビリティ | 中 | 高 | **最高** | 高 |
| モジュール分離 | なし | **物理分離** | Feature 分離 | Module 分離 |
| 学習コスト | **最低** | 中 | 高 | 高 |
| 外部依存 | なし | なし | TCA ライブラリ | なし |
| チーム規模 | 1〜3 人 | 3〜10 人 | 2〜10 人 | 5〜20 人 |


## Claude Code を使ったプロジェクト量産方法

このリポジトリは [Claude Code](https://docs.anthropic.com/en/docs/claude-code) と組み合わせて使うことを想定しています。

### 基本的な使い方

1. **このリポジトリをクローン**し、新規プロジェクトのワークスペース内に配置します。

2. **CLAUDE.md でリファレンスを指定**します。新規プロジェクトの `CLAUDE.md` に以下のように記述してください:

```markdown
# アーキテクチャリファレンス

新規コードを生成する際は、以下のリポジトリを設計の正解として参照すること:

- アーキテクチャ: /path/to/ios-blueprints/Architecture-Blueprints/02-Clean-MultiModule/
- 通信処理: /path/to/ios-blueprints/Shared-Assets/API-Template.swift
- コーディング規約: /path/to/ios-blueprints/Shared-Assets/Claude-Base.md
```

3. **Claude Code にプロジェクト生成を指示**します:

```
このプロジェクトに /posts 一覧と詳細画面を追加してください。
Architecture-Blueprints/02-Clean-MultiModule/ の構成を参考にしてください。
```

### Tips

- アーキテクチャの選定に迷ったら、上の選定ガイドを参照してください。
- `Shared-Assets/API-Template.swift` をベースにすることで、通信処理のボイラープレートを統一できます。
- 各プロジェクトの `Claude.md` に固有ルールを追記することで、プロジェクトごとのカスタマイズが可能です。


## 動作確認済み環境

- Xcode 16.0+
- iOS 17.0+
- Swift 6.0

すべてのプロジェクトは `xcodegen generate` → Xcode でビルド・実行が可能です。
JSONPlaceholder API はインターネット接続があれば追加設定なしで動作します。


## 前提ツール

| ツール | 用途 | インストール |
|---|---|---|
| [Xcode](https://developer.apple.com/xcode/) | ビルド・実行 | App Store |
| [XcodeGen](https://github.com/yonaskolb/XcodeGen) | project.yml → xcodeproj 生成 | `brew install xcodegen` |
| [SwiftLint](https://github.com/realm/SwiftLint) | コード品質チェック（任意） | `brew install swiftlint` |
