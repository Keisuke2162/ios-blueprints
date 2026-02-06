# 02-Clean-MultiModule — プロジェクト固有ルール

本プロジェクトはルート `Claude.md` および `Shared-Assets/Claude-Base.md` の規約に従う。
以下はプロジェクト固有の補足事項である。


## 概要

SPM マルチモジュール構成の Clean Architecture ブループリント。
中〜大規模アプリで、レイヤー間の物理的な分離とテスタビリティを重視する場合のリファレンス実装。

- **対象規模**: 画面数 10〜50 程度の中規模〜大規模アプリ
- **アーキテクチャ**: Clean Architecture（Domain / Infra / UseCase の3層）
- **モジュール構成**: SPM マルチパッケージ（3パッケージ + アプリターゲット）
- **最小デプロイターゲット**: iOS 17.0


## レイヤー構成と依存方向

依存は常に外側から内側へ流れる。内側のレイヤーは外側のレイヤーを知らない。

```
AppTarget (結合・UI)
    ↓ depends on
UseCase (ビジネスロジック)
    ↓ depends on
Domain (エンティティ・リポジトリプロトコル)  ← 依存なし
    ↑ depends on
Infra (API実装・DTO・リポジトリ具象)
```

- **Domain**: Entity と Repository プロトコルのみ。外部依存ゼロ。
- **UseCase**: ビジネスロジック。Domain にのみ依存。
- **Infra**: API 通信・DTO・Repository 具象実装。Domain に依存。
- **AppTarget**: DI による結合、ViewModel、View。全モジュールに依存。


## ディレクトリ構成

```
02-Clean-MultiModule/
├── Claude.md
├── project.yml
├── Packages/
│   ├── Domain/
│   │   ├── Package.swift
│   │   └── Sources/Domain/
│   │       ├── Entity/Post.swift
│   │       └── Repository/PostRepository.swift
│   ├── Infra/
│   │   ├── Package.swift
│   │   └── Sources/Infra/
│   │       ├── Networking/          # API-Template.swift の設計を継承
│   │       │   ├── HTTPMethod.swift
│   │       │   ├── APIEndpoint.swift
│   │       │   ├── AppError.swift
│   │       │   └── APIClient.swift
│   │       ├── DTO/PostDTO.swift
│   │       ├── Endpoint/PostEndpoint.swift
│   │       └── Repository/PostRepositoryImpl.swift
│   └── UseCase/
│       ├── Package.swift
│       └── Sources/UseCase/
│           └── FetchPostsUseCase.swift
└── AppTarget/
    ├── App/CleanMultiModuleApp.swift
    ├── DI/DependencyContainer.swift
    ├── ViewModels/PostListViewModel.swift
    ├── Views/
    │   ├── PostListView.swift
    │   └── PostRowView.swift
    └── Preview/MockPostRepository.swift
```


## 設計方針

- **Initializer Injection**: AppTarget の DependencyContainer で全依存を組み立て、ViewModel に注入する。
- **Mock 注入**: Domain の Repository プロトコルを Mock 実装で差し替え、Preview・テストで使用する。
- **DTO → Entity 変換**: Infra 内で DTO から Domain Entity への変換を行い、Domain は API レスポンス構造を知らない。
- **APIClient**: `Shared-Assets/API-Template.swift` の設計を継承した汎用的な APIClient を Infra 内に実装する。
