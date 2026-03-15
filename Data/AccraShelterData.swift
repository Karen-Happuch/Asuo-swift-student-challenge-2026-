import SwiftUI

// MARK: - Accra Shelter and Destination Data
// All positions use real lat/lon via MapCoordinateSystem

enum AccraShelterData {

    // MARK: - Emergency Shelters (within our focused map area)

    static let allShelters: [MapLocation] = [
        MapLocation(
            id: "accra-sports-stadium",
            name: "Accra Sports Stadium",
            type: .shelter,
            position: MapCoordinateSystem.point(lat: 5.560, lon: -0.205),
            capacity: 500,
            description: "Large covered venue on elevated ground. Emergency supplies available."
        ),
        MapLocation(
            id: "ridge-hospital",
            name: "Ridge Hospital",
            type: .hospital,
            position: MapCoordinateSystem.point(lat: 5.580, lon: -0.200),
            capacity: 200,
            description: "Major hospital on elevated ridge. Medical emergency services available."
        ),
        MapLocation(
            id: "independence-square",
            name: "Independence Square",
            type: .shelter,
            position: MapCoordinateSystem.point(lat: 5.548, lon: -0.190),
            capacity: 2000,
            description: "Large open square on slightly elevated coastal ground."
        ),
        MapLocation(
            id: "korle-bu-hospital",
            name: "Korle Bu Hospital",
            type: .hospital,
            position: MapCoordinateSystem.point(lat: 5.555, lon: -0.232),
            capacity: 300,
            description: "Ghana's largest hospital. Emergency department available 24/7."
        ),
        MapLocation(
            id: "national-theatre",
            name: "National Theatre",
            type: .shelter,
            position: MapCoordinateSystem.point(lat: 5.563, lon: -0.208),
            capacity: 600,
            description: "Large public building near Ring Road. Covered venue."
        ),
        MapLocation(
            id: "christ-the-king",
            name: "Christ the King Church",
            type: .shelter,
            position: MapCoordinateSystem.point(lat: 5.578, lon: -0.188),
            capacity: 400,
            description: "Large church building on higher ground in Cantonments."
        ),
    ]

    // MARK: - Navigation Destinations (3 curated for simulation)
    // These are the three choices in the Safe Route navigation simulation

    static let navigationDestinations: [MapLocation] = [
        MapLocation(
            id: "home-adenta",
            name: "Home",
            type: .destination,
            position: MapCoordinateSystem.point(lat: 5.600, lon: -0.162),
            capacity: nil,
            description: "Adabraka, GH-101",
            imageName: "dest_home"
        ),
        MapLocation(
            id: "work-east-legon",
            name: "Work",
            type: .destination,
            position: MapCoordinateSystem.point(lat: 5.590, lon: -0.170),
            capacity: nil,
            description: "East Legon, Boundary Rd",
            imageName: "dest_work"
        ),
        MapLocation(
            id: "shelter-national-theatre",
            name: "Shelter",
            type: .destination,
            position: MapCoordinateSystem.point(lat: 5.563, lon: -0.208),
            capacity: nil,
            description: "National Theatre, Ring Rd",
            imageName: "dest_shelter"
        ),
    ]

    /// All locations combined (shelters + navigation destinations)
    static var allLocations: [MapLocation] {
        allShelters + navigationDestinations
    }
}
