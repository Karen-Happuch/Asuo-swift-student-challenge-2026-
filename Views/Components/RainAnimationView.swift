import SwiftUI

// MARK: - Rain Particle Animation

struct RainAnimationView: View {
    let intensity: RainIntensity

    @State private var drops: [Raindrop] = []
    @State private var startTime: Date = .now

    struct Raindrop {
        let startX: Double     // 0...1 normalized
        let startY: Double     // 0...1 normalized (initial offset)
        let speed: Double      // Normalized speed
        let length: Double     // Visual length in points
        let opacity: Double
        let thickness: Double
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                let elapsed = timeline.date.timeIntervalSince(startTime)

                for drop in drops {
                    // Calculate position from elapsed time (no state mutation)
                    let totalTravel = drop.speed * elapsed * 0.6
                    let cycleLength = 1.3  // from -0.2 to 1.1
                    let phase = totalTravel.truncatingRemainder(dividingBy: cycleLength)
                    let currentY = drop.startY + phase
                    let normalizedY = currentY > 1.1 ? currentY - cycleLength : currentY

                    // Draw raindrop as a short line
                    let startX = drop.startX * size.width
                    let startY = normalizedY * size.height
                    let endX = startX - 1.5  // Slight angle
                    let endY = startY + drop.length

                    var path = Path()
                    path.move(to: CGPoint(x: startX, y: startY))
                    path.addLine(to: CGPoint(x: endX, y: endY))

                    context.stroke(
                        path,
                        with: .color(.white.opacity(drop.opacity)),
                        lineWidth: drop.thickness
                    )
                }
            }
        }
        .onAppear { generateDrops() }
        .onChange(of: intensity) { _, _ in generateDrops() }
        .accessibilityHidden(true)
    }

    private func generateDrops() {
        startTime = .now
        drops = (0..<intensity.dropsPerFrame).map { _ in
            Raindrop(
                startX: Double.random(in: 0...1),
                startY: Double.random(in: -0.2...1.1),
                speed: Double.random(in: 0.4...1.0),
                length: Double.random(in: 8...22),
                opacity: Double.random(in: 0.15...0.5),
                thickness: Double.random(in: 1.0...2.0)
            )
        }
    }
}
