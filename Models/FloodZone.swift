import SwiftUI

// MARK: - Risk Level

enum RiskLevel: String, CaseIterable, Sendable {
    case danger = "Danger"
    case caution = "Caution"
    case safe = "Safe"

    var color: Color {
        switch self {
        case .danger: return AsuoTheme.dangerRed
        case .caution: return AsuoTheme.cautionYellow
        case .safe: return AsuoTheme.safeGreen
        }
    }

    var icon: String {
        switch self {
        case .danger: return "xmark.octagon.fill"
        case .caution: return "exclamationmark.triangle.fill"
        case .safe: return "checkmark.circle.fill"
        }
    }

    var sortOrder: Int {
        switch self {
        case .danger: return 0
        case .caution: return 1
        case .safe: return 2
        }
    }
}

// MARK: - Flood Zone

struct FloodZone: Identifiable, Sendable {
    let id: String
    let name: String
    var riskLevel: RiskLevel
    let polygon: [CGPoint]  // Normalized 0...1 coordinates
    let population: String
    let elevation: String
    let floodHistory: String
    let drainageStatus: String
    var imageName: String? = nil   // Asset catalog image name (e.g. "zone_circle")

    // Factors for flood prediction (1-5 scale, 5 = worst)
    let drainageScore: Double   // 5 = very poor drainage
    let elevationScore: Double  // 5 = very low lying
    let riverProximity: Double  // 5 = right next to river

    /// Calculate the centroid of the polygon for label placement
    var centroid: CGPoint {
        guard !polygon.isEmpty else { return .zero }
        let sumX = polygon.reduce(0.0) { $0 + $1.x }
        let sumY = polygon.reduce(0.0) { $0 + $1.y }
        return CGPoint(
            x: sumX / Double(polygon.count),
            y: sumY / Double(polygon.count)
        )
    }

    /// Calculate flood score based on rain intensity and zone characteristics
    /// Formula: (Rain × 0.4) + (Drainage × 0.3) + (Elevation × 0.2) + (River × 0.1)
    func floodScore(for rainIntensity: RainIntensity) -> Double {
        let rainFactor = Double(rainIntensity.rawValue) * (5.0 / 4.0) // Normalize to 0-5
        return (rainFactor * 0.4) + (drainageScore * 0.3) + (elevationScore * 0.2) + (riverProximity * 0.1)
    }

    /// Estimated water depth in meters based on flood score
    func estimatedWaterDepth(for rainIntensity: RainIntensity) -> Double {
        let score = floodScore(for: rainIntensity)
        // Score range: 0-5, map to 0-2.0 meters
        return max(0, (score - 1.0) * 0.5)
    }

    /// Formatted water depth string
    func waterDepthLabel(for rainIntensity: RainIntensity) -> String {
        let depth = estimatedWaterDepth(for: rainIntensity)
        if depth < 0.1 {
            return "Dry"
        } else if depth < 1.0 {
            return String(format: "~%.1fm", depth)
        } else {
            return String(format: "~%.1fm", depth)
        }
    }

    /// Determine risk level based on current rain intensity
    func calculatedRiskLevel(for rainIntensity: RainIntensity) -> RiskLevel {
        let score = floodScore(for: rainIntensity)
        if score >= 3.5 {
            return .danger
        } else if score >= 2.0 {
            return .caution
        } else {
            return .safe
        }
    }
}
