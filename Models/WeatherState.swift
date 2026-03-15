import SwiftUI

// MARK: - Rain Intensity

enum RainIntensity: Int, CaseIterable, Comparable, Sendable {
    case none = 0
    case light = 1
    case moderate = 2
    case heavy = 3
    case severe = 4

    static func < (lhs: RainIntensity, rhs: RainIntensity) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var label: String {
        switch self {
        case .none: return "None"
        case .light: return "Light"
        case .moderate: return "Moderate"
        case .heavy: return "Heavy"
        case .severe: return "Severe"
        }
    }

    var description: String {
        switch self {
        case .none: return "Clear skies"
        case .light: return "Light drizzle expected"
        case .moderate: return "Steady rain. Some areas may flood."
        case .heavy: return "Heavy downpour. Flooding likely."
        case .severe: return "Extreme rainfall. Severe flooding expected."
        }
    }

    var dropsPerFrame: Int {
        switch self {
        case .none: return 0
        case .light: return 40
        case .moderate: return 90
        case .heavy: return 160
        case .severe: return 260
        }
    }

    var color: Color {
        switch self {
        case .none: return AsuoTheme.safeGreen
        case .light: return AsuoTheme.aqua
        case .moderate: return AsuoTheme.cautionYellow
        case .heavy: return Color.orange
        case .severe: return AsuoTheme.dangerRed
        }
    }

    var icon: String {
        switch self {
        case .none: return "sun.max.fill"
        case .light: return "cloud.drizzle.fill"
        case .moderate: return "cloud.rain.fill"
        case .heavy: return "cloud.heavyrain.fill"
        case .severe: return "cloud.bolt.rain.fill"
        }
    }

    var intensityFactor: Double {
        Double(rawValue) / 4.0
    }
}

// MARK: - Flood Phase

enum FloodPhase: String, CaseIterable, Sendable {
    case clear = "Clear"
    case approaching = "Approaching"
    case active = "Active"
    case receding = "Receding"
    case safe = "All Clear"

    var label: String { rawValue }

    var description: String {
        switch self {
        case .clear: return "Flood warning issued. Prepare now."
        case .approaching: return "Rain beginning. Stay alert."
        case .active: return "Seek shelter immediately."
        case .receding: return "Conditions improving. Stay cautious."
        case .safe: return "Roads reopening. Safe to move."
        }
    }

    var color: Color {
        switch self {
        case .clear: return AsuoTheme.teal
        case .approaching: return AsuoTheme.cautionYellow
        case .active: return AsuoTheme.dangerRed
        case .receding: return Color.orange
        case .safe: return AsuoTheme.teal
        }
    }

    var icon: String {
        switch self {
        case .clear: return "exclamationmark.triangle.fill"
        case .approaching: return "cloud.rain.fill"
        case .active: return "exclamationmark.octagon.fill"
        case .receding: return "arrow.down.circle.fill"
        case .safe: return "sun.max.fill"
        }
    }
}
