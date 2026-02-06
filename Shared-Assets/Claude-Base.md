# Claude-Base — iOS プロジェクト共通コーディング規約

このドキュメントは `ios-blueprints` 配下のすべてのプロジェクトに適用される共通規約である。
各プロジェクトの `CLAUDE.md` はこのファイルを参照し、プロジェクト固有のルールを追記する形で運用する。


## 1. 命名規則

### 1.1 全般

- **Swift API Design Guidelines** に準拠する。
- 名前は省略せず、意図が伝わる英語で記述する。
  - OK: `fetchUserProfile`, `isNetworkReachable`
  - NG: `fetchUP`, `isNR`

### 1.2 型・プロトコル

| 種別 | 規則 | 例 |
|---|---|---|
| struct / class / enum / actor | UpperCamelCase | `UserProfile`, `NetworkClient` |
| protocol（能力を表す） | `-able` / `-ible` / `-ing` 接尾辞 | `Fetchable`, `Configuring` |
| protocol（役割を表す） | 名詞 | `DataSource`, `Repository` |
| associatedtype | UpperCamelCase | `Element`, `Response` |

### 1.3 変数・関数・引数

| 種別 | 規則 | 例 |
|---|---|---|
| 変数 / 定数 | lowerCamelCase | `userName`, `maxRetryCount` |
| 関数 / メソッド | lowerCamelCase、動詞で始める | `fetchUser(id:)`, `configure(with:)` |
| Bool 型 | `is` / `has` / `should` / `can` で始める | `isLoading`, `hasPermission` |
| クロージャ引数 | 名前付き引数を使用（`$0` は単一行かつ自明な場合のみ許可） | `users.map { user in user.name }` |

### 1.4 ファイル名

- 1 ファイル 1 型を原則とし、型名と同名にする。
  - `UserProfile.swift` → `struct UserProfile`
- Extension は `型名+カテゴリ.swift` とする。
  - `String+Validation.swift`
- View は末尾に `View` を付ける。
  - `UserProfileView.swift`
- ViewModel は末尾に `ViewModel` を付ける。
  - `UserProfileViewModel.swift`


## 2. 非同期処理 — async/await 必須

### 2.1 基本方針

- **すべての非同期処理は Swift Concurrency（async/await）で実装する。**
- Combine の `Future` / `sink` や `completionHandler` ベースの非同期は新規コードでは使用しない。
- 既存の completionHandler API をラップする場合は `withCheckedThrowingContinuation` を使用する。

### 2.2 Actor の活用

- 共有状態へのアクセスは `actor` で保護する。
- `@MainActor` は UI 更新が必要なクラス・メソッドにのみ付与する。ViewModel は `@MainActor` を付与する。
- `nonisolated` の使用は最小限にとどめ、使用時はコメントで理由を明記する。

### 2.3 Task の管理

- View の `task` modifier または `onAppear` 内で `Task` を生成する。
- 画面遷移時のキャンセルには `.task` modifier の自動キャンセルを活用する。
- 長寿命の Task は明示的にキャンセルハンドリングを実装する。

### 2.4 コード例

```swift
// Good
func fetchUser(id: String) async throws -> User {
    let request = try UserEndpoint.get(id: id).urlRequest()
    let (data, response) = try await URLSession.shared.data(for: request)
    guard let httpResponse = response as? HTTPURLResponse,
          (200...299).contains(httpResponse.statusCode) else {
        throw AppError.serverError(statusCode: (response as? HTTPURLResponse)?.statusCode ?? -1)
    }
    return try JSONDecoder().decode(User.self, from: data)
}

// Bad — completionHandler
func fetchUser(id: String, completion: @escaping (Result<User, Error>) -> Void) { ... }
```


## 3. UI フレームワーク — SwiftUI 推奨

### 3.1 基本方針

- **新規画面は SwiftUI で実装する。**
- UIKit は SwiftUI で実現困難な場合（カスタム遷移アニメーション、複雑なテキスト入力制御など）にのみ使用し、`UIViewRepresentable` / `UIViewControllerRepresentable` でラップする。

### 3.2 View の設計

- View は描画責務のみを持つ。ロジックは ViewModel に委譲する。
- `body` は可能な限り宣言的に保つ。条件分岐が複雑になる場合はサブ View に抽出する。
- `@State` は View 内部の一時的な状態にのみ使用する。
- 画面の状態管理には `@StateObject`（iOS 14+）または `@State` + `@Observable`（iOS 17+）を使用する。

### 3.3 プレビュー

- すべての View に `#Preview` を実装する。
- プレビューにはモックデータを使用し、実 API への依存を排除する。

### 3.4 アクセシビリティ

- 画像には `accessibilityLabel` を付与する。
- インタラクティブ要素には適切な `accessibilityHint` を設定する。
- Dynamic Type に対応するため、固定フォントサイズを避ける。


## 4. エラーハンドリング指針

### 4.1 エラー型の設計

- アプリ全体で統一された `AppError` 列挙型を使用する（`Shared-Assets/API-Template.swift` 参照）。
- ドメイン固有のエラーが必要な場合は `AppError` に case を追加するか、専用の Error 型を定義して `AppError.underlying` でラップする。

### 4.2 エラーの伝搬

- エラーは `throw` で上位に伝搬する。握りつぶさない。
- `try?` は意図的にエラーを無視する場合にのみ使用し、コメントで理由を明記する。
- `do-catch` は最終的にユーザーへフィードバックする層（ViewModel / View）で行う。

### 4.3 ユーザーへのフィードバック

- エラー発生時はユーザーに対して適切なメッセージを表示する。
- 技術的な詳細（ステータスコード、内部エラーメッセージ）はログに記録し、ユーザーには平易な表現で通知する。
- リトライ可能なエラー（ネットワークエラーなど）にはリトライ導線を提供する。

### 4.4 ログ

- エラーログには `os.Logger` を使用する。`print()` / `NSLog()` は使用しない。
- ログレベルを適切に使い分ける:
  - `.error` — 回復不能なエラー
  - `.warning` — 回復可能だが注意が必要な事象
  - `.info` — 正常だが記録しておきたいイベント
  - `.debug` — 開発時のみ有用な情報


## 5. アーキテクチャ共通原則

### 5.1 依存関係の方向

- 依存は常に「外側 → 内側」（View → ViewModel → UseCase/Repository → DataSource）。
- 内側の層は外側の層を知らない。

### 5.2 プロトコル指向

- 外部依存（API クライアント、データベース、位置情報など）はプロトコルで抽象化し、テスト時にモックへ差し替え可能にする。

### 5.3 DI（依存性注入）

- 依存はイニシャライザ注入を原則とする。
- SwiftUI の `@Environment` / `@EnvironmentObject` を DI コンテナとして活用してもよい。


## 6. テスト

- ビジネスロジック（ViewModel, UseCase, Repository）には必ずユニットテストを書く。
- テストは `Given / When / Then` パターンで構造化する。
- テストメソッド名は `test_対象_条件_期待結果` の形式にする。
  - 例: `test_fetchUser_withValidID_returnsUser()`
- 非同期テストには `async` テストメソッドを使用する。
