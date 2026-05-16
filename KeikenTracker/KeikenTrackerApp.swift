import SwiftUI

@main
struct KeikenTrackerApp: App {
    @StateObject private var store = ExperienceStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
