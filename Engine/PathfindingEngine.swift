import Foundation

// MARK: - A* Pathfinding Engine

enum PathfindingEngine {

    /// A* pathfinding from start to end
    static func findPath(
        from startPos: CGPoint,
        to endPos: CGPoint,
        grid: [[GridNode]]
    ) -> [CGPoint]? {
        guard !grid.isEmpty, !grid[0].isEmpty else { return nil }

        let startCoord = AccraGridData.nearestNode(to: startPos)
        let endCoord = AccraGridData.nearestNode(to: endPos)

        let start = grid[startCoord.row][startCoord.col]
        let end = grid[endCoord.row][endCoord.col]

        // Walkability check
        guard start.isWalkable else { return nil }

        // Resolve destination
        let actualEnd: GridNode
        if end.isWalkable {
            actualEnd = end
        } else {
            // Nearest walkable
            if let nearestWalkable = findNearestWalkable(to: end, in: grid) {
                actualEnd = nearestWalkable
            } else {
                return nil
            }
        }

        return astar(from: start, to: actualEnd, in: grid)
    }

    /// A* implementation
    private static func astar(
        from start: GridNode,
        to end: GridNode,
        in grid: [[GridNode]]
    ) -> [CGPoint]? {

        var openSet: Set<GridNode> = [start]
        var cameFrom: [GridNode: GridNode] = [:]
        var gScore: [GridNode: Double] = [start: 0]
        var fScore: [GridNode: Double] = [start: heuristic(start, end)]

        var iterations = 0
        let maxIterations = 5000

        while !openSet.isEmpty && iterations < maxIterations {
            iterations += 1

            // Best node
            let current = openSet.min(by: {
                fScore[$0, default: .infinity] < fScore[$1, default: .infinity]
            })!

            if current == end {
                return reconstructPath(cameFrom, current)
            }

            openSet.remove(current)

            for neighbor in neighbors(of: current, in: grid) {
                guard neighbor.isWalkable else { continue }

                let tentativeG = gScore[current, default: .infinity] + neighbor.cost

                if tentativeG < gScore[neighbor, default: .infinity] {
                    cameFrom[neighbor] = current
                    gScore[neighbor] = tentativeG
                    fScore[neighbor] = tentativeG + heuristic(neighbor, end)
                    openSet.insert(neighbor)
                }
            }
        }

        return nil
    }

    /// Manhattan heuristic
    private static func heuristic(_ a: GridNode, _ b: GridNode) -> Double {
        Double(abs(a.row - b.row) + abs(a.col - b.col))
    }

    /// 4-directional neighbors
    private static func neighbors(of node: GridNode, in grid: [[GridNode]]) -> [GridNode] {
        let directions = [(0, 1), (0, -1), (1, 0), (-1, 0)]
        return directions.compactMap { dr, dc in
            let r = node.row + dr
            let c = node.col + dc
            guard r >= 0, r < grid.count, c >= 0, c < grid[0].count else { return nil }
            return grid[r][c]
        }
    }

    /// Reconstruct path
    private static func reconstructPath(
        _ cameFrom: [GridNode: GridNode],
        _ current: GridNode
    ) -> [CGPoint] {
        var path: [CGPoint] = [current.position]
        var node = current

        while let prev = cameFrom[node] {
            path.insert(prev.position, at: 0)
            node = prev
        }

        // Simplify
        return simplifyPath(path)
    }

    /// Remove collinear points
    private static func simplifyPath(_ path: [CGPoint]) -> [CGPoint] {
        guard path.count > 2 else { return path }

        var simplified: [CGPoint] = [path[0]]

        for i in 1..<(path.count - 1) {
            let prev = path[i - 1]
            let curr = path[i]
            let next = path[i + 1]

            // Direction change
            let dx1 = curr.x - prev.x
            let dy1 = curr.y - prev.y
            let dx2 = next.x - curr.x
            let dy2 = next.y - curr.y

            if abs(dx1 - dx2) > 0.001 || abs(dy1 - dy2) > 0.001 {
                simplified.append(curr)
            }
        }

        simplified.append(path.last!)
        return simplified
    }

    /// Nearest walkable node
    private static func findNearestWalkable(to target: GridNode, in grid: [[GridNode]]) -> GridNode? {
        var bestNode: GridNode?
        var bestDistance = Double.infinity

        let searchRadius = 10

        for dr in -searchRadius...searchRadius {
            for dc in -searchRadius...searchRadius {
                let r = target.row + dr
                let c = target.col + dc
                guard r >= 0, r < grid.count, c >= 0, c < grid[0].count else { continue }

                let node = grid[r][c]
                if node.isWalkable {
                    let dist = sqrt(Double(dr * dr + dc * dc))
                    if dist < bestDistance {
                        bestDistance = dist
                        bestNode = node
                    }
                }
            }
        }

        return bestNode
    }

    /// Nearest reachable shelter
    static func findNearestShelter(
        from position: CGPoint,
        shelters: [MapLocation],
        grid: [[GridNode]]
    ) -> MapLocation? {
        // Sort by distance
        let sorted = shelters.sorted { $0.distance(to: position) < $1.distance(to: position) }

        for shelter in sorted {
            if findPath(from: position, to: shelter.position, grid: grid) != nil {
                return shelter
            }
        }

        // Fallback
        return sorted.first
    }

    /// Estimate travel time in minutes
    static func estimateTravelTime(path: [CGPoint], speedKmh: Double = 3.0) -> Int {
        guard path.count > 1 else { return 0 }

        var distance = 0.0
        for i in 1..<path.count {
            let dx = path[i].x - path[i-1].x
            let dy = path[i].y - path[i-1].y
            distance += sqrt(dx * dx + dy * dy)
        }

        // Convert to km
        let realDistanceKm = distance * 10.0
        let minutes = Int(realDistanceKm / speedKmh * 60.0)
        return max(1, min(minutes, 120))
    }
}
