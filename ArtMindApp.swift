import SwiftUI
import FirebaseCore
import FirebaseFirestore

@main
struct ArtMindApp: App {
    init() {
        FirebaseApp.configure()
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
