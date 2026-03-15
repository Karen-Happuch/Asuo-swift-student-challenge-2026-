import Foundation

// MARK: - Grid Node for Pathfinding

struct GridNode: Hashable, Sendable {
    let row: Int
    let col: Int
    var isWalkable: Bool
    var cost: Double  // 1.0 for safe, 5.0 for caution, infinity for danger

    /// Convert grid position to normalized 0...1 coordinates
    var position: CGPoint {
        CGPoint(
            x: Double(col) / Double(PathfindingConstants.columns),
            y: Double(row) / Double(PathfindingConstants.rows)
        )
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(row)
        hasher.combine(col)
    }

    static func == (lhs: GridNode, rhs: GridNode) -> Bool {
        lhs.row == rhs.row && lhs.col == rhs.col
    }
}

// MARK: - Constants

enum PathfindingConstants {
    static let rows = 40
    static let columns = 30
}
