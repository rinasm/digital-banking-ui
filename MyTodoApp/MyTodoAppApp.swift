import SwiftUI
import SnapTestSDK

@main
struct MyTodoAppApp: App {

    init() {
        // Initialize SnapTest SDK for automated test recording
        #if DEBUG
        print("🔵 [MyTodoApp] Initializing SnapTest SDK with auto-discovery...")
        SnapTest.shared.startWithAutoDiscovery()
        print("✅ [MyTodoApp] SnapTest SDK auto-discovery started")
        #endif
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
