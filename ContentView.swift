import SwiftUI

struct ContentView: View {
    @Environment(FloodSimulationEngine.self) var engine
    @State private var showSplash = true
    @State private var selectedTab = 0

    var body: some View {
        ZStack {
            // Tab content always rendered underneath
            TabView(selection: $selectedTab) {
                AlertDashboardView()
                    .tabItem {
                        Label("Alerts", systemImage: "exclamationmark.triangle.fill")
                    }
                    .tag(0)
                    .badge(engine.currentPhase == .active ? "!" : nil)

                FloodMapView()
                    .tabItem {
                        Label("Flood Map", systemImage: "map.fill")
                    }
                    .tag(1)

                SafeRouteView()
                    .tabItem {
                        Label("Safe Route", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                    }
                    .tag(2)
                    .badge(engine.currentRoute?.isBlocked == true ? "!" : nil)
            }
            .tint(AsuoTheme.teal)

            // Splash covers everything, scales up and fades away
            if showSplash {
                SplashScreenView {
                    engine.startSimulation()
                    withAnimation(.easeOut(duration: 0.5)) {
                        showSplash = false
                    }
                }
                .transition(.scale(scale: 1.05).combined(with: .opacity))
            }
        }
    }
}
