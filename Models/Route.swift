import SwiftUI

// MARK: - Route Segment

struct RouteSegment: Sendable {
    let from: CGPoint
    let to: CGPoint
    let risk: RiskLevel
}

// MARK: - Route

struct Route: Identifiable, Sendable {
    let id = UUID()
    let points: [CGPoint]            // Sequence of normalized coordinates
    let estimatedMinutes: Int
    let riskSegments: [RouteSegment]  // Color-coded segments
    let isBlocked: Bool              // true = no safe route exists
    let destinationName: String

    /// Total distance in normalized coordinate space
    var totalDistance: Double {
        guard points.count > 1 else { return 0 }
        var distance = 0.0
        for i in 1..<points.count {
            let dx = points[i].x - points[i-1].x
            let dy = points[i].y - points[i-1].y
            distance += sqrt(dx * dx + dy * dy)
        }
        return distance
    }

    /// A blocked route placeholder
    static func blocked(to destination: String) -> Route {
        Route(
            points: [],
            estimatedMinutes: 0,
            riskSegments: [],
            isBlocked: true,
            destinationName: destination
        )
    }
}
