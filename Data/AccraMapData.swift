import SwiftUI

// MARK: - Accra Map Coordinate System
// Map image: accra_map_z16.jpg (5376 × 3840 px, zoom level 16)
// Bounding box: Lat 5.529–5.611, Lon -0.264–(-0.148)
// Note: normalized 0-1 coordinates used throughout the app

enum MapCoordinateSystem {
    // Real-world bounding box of the map image (matches OSM z16 tile grid)
    static let minLat: Double = 5.529
    static let maxLat: Double = 5.611
    static let minLon: Double = -0.264
    static let maxLon: Double = -0.148

    // Map image dimensions (actual pixel size of accra_map_z16.jpg)
    static let imageWidth: CGFloat = 5376
    static let imageHeight: CGFloat = 3840

    /// Convert latitude/longitude to normalized 0...1 coordinates on the map image
    static func normalize(lat: Double, lon: Double) -> CGPoint {
        let x = (lon - minLon) / (maxLon - minLon)
        let y = 1.0 - (lat - minLat) / (maxLat - minLat)
        return CGPoint(x: x, y: y)
    }

    /// Convert normalized coordinate back to lat/lon
    static func toLatLon(_ point: CGPoint) -> (lat: Double, lon: Double) {
        let lon = point.x * (maxLon - minLon) + minLon
        let lat = (1.0 - point.y) * (maxLat - minLat) + minLat
        return (lat, lon)
    }

    /// Convenience: create a CGPoint from lat/lon directly
    static func point(lat: Double, lon: Double) -> CGPoint {
        normalize(lat: lat, lon: lon)
    }
}

// MARK: - Accra Map Data
// 5 central Accra flood zones (focused area around Circle)

enum AccraMapData {

    // MARK: - All 5 Flood Zones (Central Accra)

    static let allZones: [FloodZone] = [

        // === DANGER ZONES (3) ===

        FloodZone(
            id: "circle",
            name: "Circle",
            riskLevel: .danger,
            polygon: [
                MapCoordinateSystem.point(lat: 5.571, lon: -0.225),
                MapCoordinateSystem.point(lat: 5.575, lon: -0.215),
                MapCoordinateSystem.point(lat: 5.572, lon: -0.205),
                MapCoordinateSystem.point(lat: 5.565, lon: -0.200),
                MapCoordinateSystem.point(lat: 5.558, lon: -0.205),
                MapCoordinateSystem.point(lat: 5.557, lon: -0.215),
                MapCoordinateSystem.point(lat: 5.562, lon: -0.225)
            ],
            population: "~50,000",
            elevation: "Low-lying basin",
            floodHistory: "Site of the June 3, 2015 disaster that affected 154 people. Floods several times annually.",
            drainageStatus: "Very Poor. Odaw River overflow zone, blocked drains.",
            imageName: "zone_circle",
            drainageScore: 5.0,
            elevationScore: 5.0,
            riverProximity: 5.0
        ),

        FloodZone(
            id: "kaneshie",
            name: "Kaneshie",
            riskLevel: .danger,
            polygon: [
                MapCoordinateSystem.point(lat: 5.575, lon: -0.245),
                MapCoordinateSystem.point(lat: 5.578, lon: -0.235),
                MapCoordinateSystem.point(lat: 5.575, lon: -0.225),
                MapCoordinateSystem.point(lat: 5.567, lon: -0.225),
                MapCoordinateSystem.point(lat: 5.562, lon: -0.232),
                MapCoordinateSystem.point(lat: 5.565, lon: -0.245)
            ],
            population: "~45,000",
            elevation: "Low-lying",
            floodHistory: "Major market area that floods several times annually. Drainage overwhelmed by waste.",
            drainageStatus: "Poor. Drains blocked by market waste.",
            imageName: "zone_kaneshie",
            drainageScore: 4.5,
            elevationScore: 4.0,
            riverProximity: 3.5
        ),

        FloodZone(
            id: "adabraka",
            name: "Adabraka",
            riskLevel: .danger,
            polygon: [
                MapCoordinateSystem.point(lat: 5.580, lon: -0.215),
                MapCoordinateSystem.point(lat: 5.583, lon: -0.205),
                MapCoordinateSystem.point(lat: 5.580, lon: -0.195),
                MapCoordinateSystem.point(lat: 5.575, lon: -0.195),
                MapCoordinateSystem.point(lat: 5.571, lon: -0.205),
                MapCoordinateSystem.point(lat: 5.575, lon: -0.215)
            ],
            population: "~35,000",
            elevation: "Low-lying",
            floodHistory: "Close to Odaw River. Residential area floods several times annually.",
            drainageStatus: "Poor. Near Odaw River floodplain.",
            imageName: "zone_adabraka",
            drainageScore: 4.0,
            elevationScore: 4.5,
            riverProximity: 5.0
        ),

        // === CAUTION ZONES (2) ===

        FloodZone(
            id: "nima",
            name: "Nima",
            riskLevel: .caution,
            polygon: [
                MapCoordinateSystem.point(lat: 5.590, lon: -0.195),
                MapCoordinateSystem.point(lat: 5.595, lon: -0.185),
                MapCoordinateSystem.point(lat: 5.590, lon: -0.175),
                MapCoordinateSystem.point(lat: 5.583, lon: -0.175),
                MapCoordinateSystem.point(lat: 5.580, lon: -0.185),
                MapCoordinateSystem.point(lat: 5.583, lon: -0.195)
            ],
            population: "~80,000",
            elevation: "Moderate",
            floodHistory: "Dense informal settlement with open drains. Floods several times annually.",
            drainageStatus: "Moderate. Open drains, high density.",
            imageName: "zone_nima",
            drainageScore: 3.5,
            elevationScore: 3.0,
            riverProximity: 2.5
        ),

        FloodZone(
            id: "osu",
            name: "Osu",
            riskLevel: .caution,
            polygon: [
                MapCoordinateSystem.point(lat: 5.562, lon: -0.195),
                MapCoordinateSystem.point(lat: 5.565, lon: -0.185),
                MapCoordinateSystem.point(lat: 5.562, lon: -0.172),
                MapCoordinateSystem.point(lat: 5.555, lon: -0.170),
                MapCoordinateSystem.point(lat: 5.550, lon: -0.178),
                MapCoordinateSystem.point(lat: 5.553, lon: -0.192)
            ],
            population: "~55,000",
            elevation: "Coastal, moderate",
            floodHistory: "Coastal area that floods several times annually during heavy rains.",
            drainageStatus: "Moderate. Coastal drainage, some areas low-lying.",
            imageName: "zone_osu",
            drainageScore: 3.0,
            elevationScore: 3.0,
            riverProximity: 2.0
        )
    ]

    // MARK: - Odaw River Path (real coordinates)

    static let odawRiverPath: [CGPoint] = [
        MapCoordinateSystem.point(lat: 5.608, lon: -0.225),
        MapCoordinateSystem.point(lat: 5.600, lon: -0.220),
        MapCoordinateSystem.point(lat: 5.593, lon: -0.215),
        MapCoordinateSystem.point(lat: 5.585, lon: -0.212),
        MapCoordinateSystem.point(lat: 5.578, lon: -0.210),
        MapCoordinateSystem.point(lat: 5.572, lon: -0.208),
        MapCoordinateSystem.point(lat: 5.565, lon: -0.210),
        MapCoordinateSystem.point(lat: 5.558, lon: -0.212),
        MapCoordinateSystem.point(lat: 5.550, lon: -0.215),
        MapCoordinateSystem.point(lat: 5.542, lon: -0.218),
        MapCoordinateSystem.point(lat: 5.535, lon: -0.220),
    ]

    // MARK: - Major Roads (real coordinates)

    static let majorRoads: [(from: CGPoint, to: CGPoint, name: String)] = [
        // N1 Highway (north-south through Circle)
        (MapCoordinateSystem.point(lat: 5.600, lon: -0.215),
         MapCoordinateSystem.point(lat: 5.555, lon: -0.210),
         "N1 Highway"),

        // Liberation Road (east-west through Circle)
        (MapCoordinateSystem.point(lat: 5.568, lon: -0.245),
         MapCoordinateSystem.point(lat: 5.573, lon: -0.170),
         "Liberation Road"),

        // Ring Road West
        (MapCoordinateSystem.point(lat: 5.578, lon: -0.230),
         MapCoordinateSystem.point(lat: 5.582, lon: -0.200),
         "Ring Road West"),

        // Ring Road East
        (MapCoordinateSystem.point(lat: 5.582, lon: -0.200),
         MapCoordinateSystem.point(lat: 5.575, lon: -0.175),
         "Ring Road East"),

        // Oxford Street, Osu
        (MapCoordinateSystem.point(lat: 5.558, lon: -0.190),
         MapCoordinateSystem.point(lat: 5.555, lon: -0.172),
         "Oxford Street"),

        // George W. Bush Highway
        (MapCoordinateSystem.point(lat: 5.575, lon: -0.250),
         MapCoordinateSystem.point(lat: 5.592, lon: -0.210),
         "George W. Bush Hwy"),

        // Achimota Road
        (MapCoordinateSystem.point(lat: 5.583, lon: -0.212),
         MapCoordinateSystem.point(lat: 5.602, lon: -0.225),
         "Achimota Road"),
    ]
}
