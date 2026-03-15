import SwiftUI

// MARK: - Navigation Arrow Marker
// Blue directional arrow that moves along the route during navigation simulation.
// Rotates to face the direction of travel. Includes pulsing accuracy circle.

struct NavigationMarkerView: View {
    let position: CGPoint       // Normalized 0...1
    let heading: Double         // Radians (0 = north/up)

    @State private var isPulsing = false

    var body: some View {
        GeometryReader { geo in
            let pos = CGPoint(
                x: position.x * geo.size.width,
                y: position.y * geo.size.height
            )
            ZStack {
                // Accuracy circle (pulsing)
                Circle()
                    .fill(Color.blue.opacity(0.12))
                    .frame(width: 50, height: 50)
                    .scaleEffect(isPulsing ? 1.3 : 1.0)

                // Direction arrow
                Image(systemName: "location.north.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .blue, radius: 4)
                    .rotationEffect(.radians(heading))

                // Inner glow ring
                Circle()
                    .stroke(Color.blue, lineWidth: 2)
                    .frame(width: 36, height: 36)
            }
            .position(pos)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }
            .accessibilityLabel("Your current position")
        }
    }
}
