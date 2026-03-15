import SwiftUI

// MARK: - Route Path Shape

struct RoutePathOverlay: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let first = points.first else { return path }

        path.move(to: CGPoint(
            x: first.x * rect.width,
            y: first.y * rect.height
        ))

        for point in points.dropFirst() {
            path.addLine(to: CGPoint(
                x: point.x * rect.width,
                y: point.y * rect.height
            ))
        }

        return path
    }
}

// MARK: - Animated Route Overlay

struct AnimatedRouteOverlay: View {
    let route: Route
    @State private var dashPhase: CGFloat = 0

    var body: some View {
        RoutePathOverlay(points: route.points)
            .stroke(
                AsuoTheme.teal,
                style: StrokeStyle(
                    lineWidth: 3,
                    lineCap: .round,
                    lineJoin: .round,
                    dash: [8, 4],
                    dashPhase: dashPhase
                )
            )
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    dashPhase = 12
                }
            }
    }
}

// MARK: - Partial Route Overlay

struct PartialRouteOverlay: View {
    let points: [CGPoint]
    let progress: Double         // 0.0 to 1.0

    @State private var dashPhase: CGFloat = 0

    var body: some View {
        ZStack {
            // Traveled portion
            TraveledRoutePath(points: points, progress: progress)
                .stroke(
                    AsuoTheme.safeGreen,
                    style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)
                )

            // Glow
            TraveledRoutePath(points: points, progress: progress)
                .stroke(
                    AsuoTheme.safeGreen.opacity(0.3),
                    lineWidth: 10
                )

            // Remaining portion
            RemainingRoutePath(points: points, progress: progress)
                .stroke(
                    AsuoTheme.teal.opacity(0.6),
                    style: StrokeStyle(
                        lineWidth: 3,
                        lineCap: .round,
                        lineJoin: .round,
                        dash: [6, 4],
                        dashPhase: dashPhase
                    )
                )
        }
        .onAppear {
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                dashPhase = 10
            }
        }
    }
}

// MARK: - Traveled Route Path

struct TraveledRoutePath: Shape {
    let points: [CGPoint]
    let progress: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard points.count >= 2 else { return path }

        let splitPoints = pointsUpTo(progress: progress)
        guard let first = splitPoints.first else { return path }

        path.move(to: CGPoint(x: first.x * rect.width, y: first.y * rect.height))
        for point in splitPoints.dropFirst() {
            path.addLine(to: CGPoint(x: point.x * rect.width, y: point.y * rect.height))
        }

        return path
    }

    private func pointsUpTo(progress: Double) -> [CGPoint] {
        guard points.count >= 2 else { return points }

        // Path length
        var segmentLengths: [Double] = []
        var totalLength: Double = 0
        for i in 1..<points.count {
            let dx = points[i].x - points[i-1].x
            let dy = points[i].y - points[i-1].y
            let len = sqrt(dx * dx + dy * dy)
            segmentLengths.append(len)
            totalLength += len
        }

        let targetLength = progress * totalLength
        var accumulated: Double = 0
        var result: [CGPoint] = [points[0]]

        for i in 0..<segmentLengths.count {
            if accumulated + segmentLengths[i] >= targetLength {
                // Interpolate
                let remaining = targetLength - accumulated
                let fraction = segmentLengths[i] > 0 ? remaining / segmentLengths[i] : 0
                let interpX = points[i].x + (points[i+1].x - points[i].x) * fraction
                let interpY = points[i].y + (points[i+1].y - points[i].y) * fraction
                result.append(CGPoint(x: interpX, y: interpY))
                break
            }
            accumulated += segmentLengths[i]
            result.append(points[i + 1])
        }

        return result
    }
}

// MARK: - Remaining Route Path

struct RemainingRoutePath: Shape {
    let points: [CGPoint]
    let progress: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard points.count >= 2 else { return path }

        let splitPoints = pointsFrom(progress: progress)
        guard let first = splitPoints.first else { return path }

        path.move(to: CGPoint(x: first.x * rect.width, y: first.y * rect.height))
        for point in splitPoints.dropFirst() {
            path.addLine(to: CGPoint(x: point.x * rect.width, y: point.y * rect.height))
        }

        return path
    }

    private func pointsFrom(progress: Double) -> [CGPoint] {
        guard points.count >= 2 else { return points }

        var segmentLengths: [Double] = []
        var totalLength: Double = 0
        for i in 1..<points.count {
            let dx = points[i].x - points[i-1].x
            let dy = points[i].y - points[i-1].y
            let len = sqrt(dx * dx + dy * dy)
            segmentLengths.append(len)
            totalLength += len
        }

        let targetLength = progress * totalLength
        var accumulated: Double = 0
        var result: [CGPoint] = []

        for i in 0..<segmentLengths.count {
            if accumulated + segmentLengths[i] >= targetLength {
                let remaining = targetLength - accumulated
                let fraction = segmentLengths[i] > 0 ? remaining / segmentLengths[i] : 0
                let interpX = points[i].x + (points[i+1].x - points[i].x) * fraction
                let interpY = points[i].y + (points[i+1].y - points[i].y) * fraction
                result.append(CGPoint(x: interpX, y: interpY))
                // Remaining points
                for j in (i+1)..<points.count {
                    result.append(points[j])
                }
                break
            }
            accumulated += segmentLengths[i]
        }

        return result
    }
}
