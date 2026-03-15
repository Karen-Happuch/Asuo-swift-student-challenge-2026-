import SwiftUI

struct ShelterMarkerView: View {
    let location: MapLocation
    let isActive: Bool

    @State private var isPulsing = false

    var body: some View {
        GeometryReader { geo in
            let pos = CGPoint(
                x: location.position.x * geo.size.width,
                y: location.position.y * geo.size.height
            )
            VStack(spacing: 2) {
                Image(systemName: location.type.icon)
                    .font(.system(size: 14))
                    .foregroundStyle(.white)
                    .frame(width: 26, height: 26)
                    .background(
                        Circle()
                            .fill(location.type.color)
                            .shadow(color: location.type.color.opacity(0.5), radius: isPulsing ? 8 : 2)
                    )
                    .scaleEffect(isPulsing ? 1.15 : 1.0)

                Text(location.name)
                    .font(.system(size: 7, weight: .medium))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.7), radius: 2, x: 0, y: 1)
                    .lineLimit(1)
                    .frame(width: 65)
            }
            .position(pos)
            .onChange(of: isActive) { _, active in
                if active {
                    withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                        isPulsing = true
                    }
                } else {
                    withAnimation { isPulsing = false }
                }
            }
            .accessibilityLabel("\(location.type.rawValue): \(location.name)")
            .accessibilityHint(location.description)
        }
    }
}
