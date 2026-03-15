import SwiftUI

// MARK: - Location Type

enum LocationType: String, CaseIterable, Sendable {
    case shelter = "Shelter"
    case hospital = "Hospital"
    case landmark = "Landmark"
    case destination = "Destination"

    var icon: String {
        switch self {
        case .shelter: return "house.fill"
        case .hospital: return "cross.circle.fill"
        case .landmark: return "mappin.circle.fill"
        case .destination: return "flag.fill"
        }
    }

    var color: Color {
        switch self {
        case .shelter: return AsuoTheme.shelterBlue
        case .hospital: return AsuoTheme.dangerRed
        case .landmark: return AsuoTheme.teal
        case .destination: return Color.purple
        }
    }
}

// MARK: - Map Location

struct MapLocation: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let type: LocationType
    let position: CGPoint  // Normalized 0...1
    let capacity: Int?
    let description: String
    var imageName: String? = nil

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: MapLocation, rhs: MapLocation) -> Bool {
        lhs.id == rhs.id
    }

    /// Distance to another point in normalized coordinate space
    func distance(to point: CGPoint) -> Double {
        let dx = position.x - point.x
        let dy = position.y - point.y
        return sqrt(dx * dx + dy * dy)
    }
}
