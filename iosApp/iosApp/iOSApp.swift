import SwiftUI

@main
struct iOSApp: App {
    var body: some Scene {
        WindowGroup {
            AppRootView()
        }
    }

    init() {
        CaptureTemporaryStore.removeAll()
    }
}
