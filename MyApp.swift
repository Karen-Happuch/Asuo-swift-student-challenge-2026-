import SwiftUI

@main
struct AsuoApp: App {
    @State private var engine = FloodSimulationEngine()
    @State private var speechManager = SpeechManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(engine)
                .environment(speechManager)
        }
    }
}
