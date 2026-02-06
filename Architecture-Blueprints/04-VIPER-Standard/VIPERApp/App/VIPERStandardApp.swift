import SwiftUI

@main
struct VIPERStandardApp: App {
    var body: some Scene {
        WindowGroup {
            PostListRouter.buildModule()
        }
    }
}
