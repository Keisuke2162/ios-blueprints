# ios-blueprints — 量産ルール

このファイルは `ios-blueprints` リポジトリ全体に適用されるルールを定義する。
新規プロジェクト作成時、および既存プロジェクトの修正時に必ず参照すること。


## 1. Architecture-Blueprints を正解として模倣する

新しい iOS プロジェクトを作成する際は、`Architecture-Blueprints/` ディレクトリ内の各フォルダを **設計の正解** として扱い、その構造・パターン・命名規則を忠実に模倣すること。

具体的には以下を遵守する:

- **ディレクトリ構成**: Blueprint プロジェクトと同じフォルダ階層を踏襲する。勝手にディレクトリ構造を変更しない。
- **アーキテクチャパターン**: 該当する Blueprint が採用しているアーキテクチャ（MVVM, Clean Architecture, TCA など）をそのまま適用する。独自のアレンジを加えない。
- **レイヤー分離**: Blueprint で定義されたレイヤー（Presentation / Domain / Data など）の責務境界を厳守する。
- **命名規則**: Blueprint 内のファイル名・型名・変数名のパターンに従う。詳細は `Shared-Assets/Claude-Base.md` を参照。
- **設計判断に迷った場合**: 常に Blueprint の既存実装を優先する。Blueprint に存在しないパターンが必要な場合は、最も近い Blueprint を参考にした上で、その判断をコメントで記録する。


## 2. API-Template.swift をベースに具象コードを生成する

各プロジェクトの通信処理は `Shared-Assets/API-Template.swift` を起点として実装する。

### 手順

1. `Shared-Assets/API-Template.swift` をプロジェクトの `Networking/` ディレクトリにコピーする。
2. `APIEndpoint` プロトコルに準拠した具象 enum を定義し、プロジェクト固有のエンドポイントを実装する。
3. `AppError` にプロジェクト固有のエラー case が必要であれば追加する。
4. `APIClient` はそのまま使用するか、認証トークンの自動付与やリトライロジックなどプロジェクト要件に応じて拡張する。

### 禁止事項

- `APIEndpoint` プロトコルのインターフェースを変更しない。拡張は Extension で行う。
- `AppError` の既存 case を削除・改名しない。追加のみ許可する。
- `APIClient` を一から書き直さない。既存実装を継承または拡張する。
- completionHandler ベースの通信処理を新規作成しない。必ず async/await を使用する。


## 3. 共通資産の適用

すべてのプロジェクトは以下の共通資産を適用すること:

| 資産 | パス | 用途 |
|---|---|---|
| SwiftLint 設定 | `Shared-Assets/.swiftlint.yml` | コード品質の統一 |
| コーディング規約 | `Shared-Assets/Claude-Base.md` | 命名規則・async/await・SwiftUI・エラーハンドリング |
| API テンプレート | `Shared-Assets/API-Template.swift` | 通信処理の雛形 |

新規プロジェクト作成時は、上記すべてを適用した状態で開始すること。


## 4. プロジェクト固有の CLAUDE.md

各プロジェクトには独自の `CLAUDE.md` を配置してよい。その場合:

- 本ファイル（ルート `Claude.md`）のルールが最優先。
- プロジェクト固有の `CLAUDE.md` はルートルールに **追加** する形で記述する。矛盾する場合はルートが優先される。
- `Shared-Assets/Claude-Base.md` の内容を参照し、プロジェクト固有の補足を追記する。
