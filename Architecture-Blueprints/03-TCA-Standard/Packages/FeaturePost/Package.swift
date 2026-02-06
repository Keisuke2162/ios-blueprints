// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "FeaturePost",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "FeaturePost", targets: ["FeaturePost"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/pointfreeco/swift-composable-architecture",
            from: "1.17.0"
        ),
    ],
    targets: [
        .target(
            name: "FeaturePost",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
    ]
)
