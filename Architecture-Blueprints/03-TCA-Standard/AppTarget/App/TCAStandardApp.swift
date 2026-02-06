import ComposableArchitecture
import FeaturePost
import SwiftUI

@main
struct TCAStandardApp: App {
    /// アプリ全体で1つの Store を保持する。
    /// static let で宣言することで、App の再生成時にも Store が維持される。
    static let store = Store(initialState: PostListFeature.State()) {
        PostListFeature()
    }

    var body: some Scene {
        WindowGroup {
            PostListView(store: TCAStandardApp.store)
        }
    }
}
