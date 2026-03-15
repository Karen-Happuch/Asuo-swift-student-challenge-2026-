import SwiftUI

// MARK: - Flood Zone Shape
// A Shape that draws a flood zone polygon, scaled to the given rect

struct FloodZoneShape: Shape {
    let polygon: [CGPoint]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let first = polygon.first else { return path }

        path.move(to: CGPoint(
            x: first.x * rect.width,
            y: first.y * rect.height
        ))

        for point in polygon.dropFirst() {
            path.addLine(to: CGPoint(
                x: point.x * rect.width,
                y: point.y * rect.height
            ))
        }

        path.closeSubpath()
        return path
    }
}
