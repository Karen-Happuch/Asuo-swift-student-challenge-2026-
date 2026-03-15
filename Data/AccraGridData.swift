import Foundation

// MARK: - Grid Builder

enum AccraGridData {

    /// Build pathfinding grid from zone risk levels
    static func buildGrid(zones: [FloodZone]) -> [[GridNode]] {
        var grid: [[GridNode]] = []
        for row in 0..<PathfindingConstants.rows {
            var rowNodes: [GridNode] = []
            for col in 0..<PathfindingConstants.columns {
                let point = CGPoint(
                    x: Double(col) / Double(PathfindingConstants.columns),
                    y: Double(row) / Double(PathfindingConstants.rows)
                )

                // Zone lookup
                let zone = zones.first { containsPoint($0.polygon, point) }

                let cost: Double
                let walkable: Bool

                switch zone?.riskLevel {
                case .danger:
                    cost = Double.infinity
                    walkable = false
                case .caution:
                    cost = 5.0
                    walkable = true
                case .safe:
                    cost = 1.0
                    walkable = true
                case .none:
                    cost = 1.0
                    walkable = true
                }

                rowNodes.append(GridNode(
                    row: row,
                    col: col,
                    isWalkable: walkable,
                    cost: cost
                ))
            }
            grid.append(rowNodes)
        }
        return grid
    }

    // MARK: - Point-in-Polygon

    /// Ray casting point-in-polygon test
    static func containsPoint(_ polygon: [CGPoint], _ point: CGPoint) -> Bool {
        guard polygon.count >= 3 else { return false }

        var inside = false
        var j = polygon.count - 1

        for i in 0..<polygon.count {
            let pi = polygon[i]
            let pj = polygon[j]

            if ((pi.y > point.y) != (pj.y > point.y)) &&
                (point.x < (pj.x - pi.x) * (point.y - pi.y) / (pj.y - pi.y) + pi.x) {
                inside.toggle()
            }
            j = i
        }

        return inside
    }

    /// Nearest grid node to a point
    static func nearestNode(to point: CGPoint) -> (row: Int, col: Int) {
        let row = min(max(Int(point.y * Double(PathfindingConstants.rows)), 0), PathfindingConstants.rows - 1)
        let col = min(max(Int(point.x * Double(PathfindingConstants.columns)), 0), PathfindingConstants.columns - 1)
        return (row, col)
    }
}
