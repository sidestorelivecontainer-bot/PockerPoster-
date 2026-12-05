import SwiftUI

@main
struct PosterFlowApp: App {
    @StateObject private var engine = EscapeEngine()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(engine)
        }
    }
}
