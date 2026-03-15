import SwiftUI

// MARK: - Travel Mode

enum TravelMode: String, CaseIterable, Sendable {
    case walking = "Walking"
    case driving = "Driving"

    var icon: String {
        switch self {
        case .walking: return "figure.walk"
        case .driving: return "car.fill"
        }
    }

    /// Speed in km/h
    var speedKmh: Double {
        switch self {
        case .walking: return 3.0
        case .driving: return 25.0
        }
    }
}

// MARK: - Flood Simulation Engine

@MainActor
@Observable
final class FloodSimulationEngine {

    // MARK: - State

    var currentPhase: FloodPhase = .clear
    var rainIntensity: RainIntensity = .none
    var minutesToRain: Int = 45
    var zones: [FloodZone] = AccraMapData.allZones
    var shelters: [MapLocation] = AccraShelterData.allShelters
    var currentRoute: Route? = nil
    var selectedDestination: MapLocation? = nil
    var travelMode: TravelMode = .walking
    var statusMessage: String = "Flood warning issued for Greater Accra."
    var isSimulationRunning: Bool = false
    var safeToMoveIn: Int? = nil

    // Dashboard stats
    var dangerZoneCount: Int { zones.filter { $0.riskLevel == .danger }.count }
    var cautionZoneCount: Int { zones.filter { $0.riskLevel == .caution }.count }
    var safeZoneCount: Int { zones.filter { $0.riskLevel == .safe }.count }

    // MARK: - Navigation State

    var isNavigating: Bool = false
    var navigationProgress: Double = 0.0
    var currentNavPosition: CGPoint = .zero
    var currentNavHeading: Double = 0.0
    var nearbyShelter: MapLocation? = nil
    var navigationInstruction: String = ""
    var distanceRemaining: String = ""
    var timeRemaining: String = ""
    var hasArrived: Bool = false
    var dangerZonesAvoided: Int = 0

    // MARK: - Speech

    var speechManager: SpeechManager?

    // MARK: - Private

    private var elapsedSeconds: Double = 0
    private var timer: Timer?
    private var grid: [[GridNode]] = []
    private var lastAnnouncedPhase: FloodPhase?

    private var navigationTimer: Timer?
    private var navigationRoutePoints: [CGPoint] = []
    private var navigationTotalDistance: Double = 0.0
    private var navigationTotalMinutes: Int = 0
    private let shelterProximityThreshold: Double = 0.04

    private let navigationTickInterval: TimeInterval = 0.05
    private let navigationSpeedPerTick: Double = 0.0016

    // MARK: - Simulation Control

    func startSimulation() {
        guard !isSimulationRunning else { return }
        isSimulationRunning = true
        elapsedSeconds = 0
        rebuildGrid()

        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    func stopSimulation() {
        timer?.invalidate()
        timer = nil
        isSimulationRunning = false
    }

    func resetSimulation() {
        stopSimulation()
        stopNavigation()
        elapsedSeconds = 0
        currentPhase = .clear
        rainIntensity = .none
        minutesToRain = 45
        zones = AccraMapData.allZones
        currentRoute = nil
        selectedDestination = nil
        statusMessage = "Flood warning issued for Greater Accra."
        safeToMoveIn = nil
        rebuildGrid()
    }

    // MARK: - Tick

    private func tick() {
        elapsedSeconds += 0.5

        switch elapsedSeconds {
        // Clear
        case 0..<6:
            currentPhase = .clear
            rainIntensity = .none
            minutesToRain = max(0, 45 - Int(elapsedSeconds * 7))
            statusMessage = "Flood warning issued. Rain expected in \(minutesToRain) min."

        // Approaching
        case 6..<12:
            currentPhase = .approaching
            rainIntensity = .light
            minutesToRain = 0
            statusMessage = "Drizzle reported across central Accra."
            updateZoneRisks()

        case 12..<18:
            currentPhase = .approaching
            rainIntensity = .moderate
            statusMessage = "Rainfall picking up. Low-lying areas at risk."
            updateZoneRisks()

        // Active
        case 18..<26:
            currentPhase = .active
            rainIntensity = .heavy
            statusMessage = "Circle and Kaneshie reporting significant water levels."
            updateZoneRisks()
            safeToMoveIn = 30

        case 26..<34:
            currentPhase = .active
            rainIntensity = .severe
            statusMessage = "Odaw River overflowing. Multiple roads impassable."
            updateZoneRisks()
            safeToMoveIn = 20

        // Receding
        case 34..<40:
            currentPhase = .receding
            rainIntensity = .heavy
            statusMessage = "Peak rainfall has passed. Drainage ongoing."
            updateZoneRisks()
            safeToMoveIn = 15

        case 40..<46:
            currentPhase = .receding
            rainIntensity = .moderate
            statusMessage = "Water levels falling in most areas."
            updateZoneRisks()
            safeToMoveIn = 8

        case 46..<52:
            currentPhase = .receding
            rainIntensity = .light
            statusMessage = "Light showers remaining. Most roads clearing."
            updateZoneRisks()
            safeToMoveIn = 3

        // All Clear
        default:
            currentPhase = .safe
            rainIntensity = .none
            statusMessage = "Normal conditions resumed across Greater Accra."
            updateZoneRisks()
            safeToMoveIn = nil
            stopSimulation()
        }

        // Phase change feedback
        if currentPhase != lastAnnouncedPhase {
            lastAnnouncedPhase = currentPhase
            switch currentPhase {
            case .active:
                HapticManager.warning()
                let msg = "Flood phase now active. \(statusMessage)"
                AccessibilityAnnouncer.announce(msg)
                speechManager?.speak(msg)
            case .safe:
                HapticManager.success()
                let msg = "All clear. \(statusMessage)"
                AccessibilityAnnouncer.announce(msg)
                speechManager?.speak(msg)
            case .approaching:
                HapticManager.lightTap()
                let msg = "Rain approaching. \(statusMessage)"
                AccessibilityAnnouncer.announce(msg)
                speechManager?.speak(msg)
            case .receding:
                HapticManager.lightTap()
                let msg = "Flood receding. \(statusMessage)"
                AccessibilityAnnouncer.announce(msg)
                speechManager?.speak(msg)
            default:
                break
            }
        }

        // Recalculate route
        if let dest = selectedDestination {
            calculateRoute(to: dest)
        }
    }

    // MARK: - Zone Risks

    private func updateZoneRisks() {
        for i in zones.indices {
            zones[i].riskLevel = zones[i].calculatedRiskLevel(for: rainIntensity)
        }
        rebuildGrid()
    }

    // MARK: - Grid

    private func rebuildGrid() {
        grid = AccraGridData.buildGrid(zones: zones)
    }

    // MARK: - Routing

    func calculateRoute(to destination: MapLocation) {
        selectedDestination = destination

        // Start position
        let startPosition = MapCoordinateSystem.point(lat: 5.566, lon: -0.213)

        if let pathPoints = PathfindingEngine.findPath(
            from: startPosition,
            to: destination.position,
            grid: grid
        ) {
            let time = PathfindingEngine.estimateTravelTime(path: pathPoints, speedKmh: travelMode.speedKmh)

            // Risk segments
            var segments: [RouteSegment] = []
            for i in 1..<pathPoints.count {
                let midPoint = CGPoint(
                    x: (pathPoints[i-1].x + pathPoints[i].x) / 2,
                    y: (pathPoints[i-1].y + pathPoints[i].y) / 2
                )
                let zone = zones.first { AccraGridData.containsPoint($0.polygon, midPoint) }
                let risk = zone?.riskLevel ?? .safe
                segments.append(RouteSegment(from: pathPoints[i-1], to: pathPoints[i], risk: risk))
            }

            let newRoute = Route(
                points: pathPoints,
                estimatedMinutes: time,
                riskSegments: segments,
                isBlocked: false,
                destinationName: destination.name
            )
            // Announce change
            let prevBlocked = currentRoute?.isBlocked ?? true
            currentRoute = newRoute
            if prevBlocked {
                let msg = "Route to \(destination.name), approximately \(time) minutes \(travelMode.rawValue.lowercased())"
                AccessibilityAnnouncer.announce(msg)
                speechManager?.speak(msg)
            }
        } else {
            let wasNotBlocked = currentRoute?.isBlocked == false
            currentRoute = Route.blocked(to: destination.name)
            if wasNotBlocked || currentRoute == nil {
                let msg = "Route to \(destination.name) is blocked. Not safe to move."
                AccessibilityAnnouncer.announce(msg)
                speechManager?.speak(msg)
            }
        }
    }

    /// Nearest reachable shelter
    func findNearestShelter() -> MapLocation? {
        let currentPosition = MapCoordinateSystem.point(lat: 5.566, lon: -0.213)
        return PathfindingEngine.findNearestShelter(
            from: currentPosition,
            shelters: shelters,
            grid: grid
        )
    }

    // MARK: - Navigation

    /// Start navigation along route
    func startNavigation(to destination: MapLocation) {
        // Route
        calculateRoute(to: destination)

        guard let route = currentRoute, !route.isBlocked, route.points.count >= 2 else { return }

        // Route data
        navigationRoutePoints = route.points
        navigationTotalDistance = route.totalDistance
        navigationTotalMinutes = route.estimatedMinutes

        // Danger zones
        dangerZonesAvoided = zones.filter { $0.riskLevel == .danger }.count

        // Init state
        navigationProgress = 0.0
        currentNavPosition = route.points[0]
        hasArrived = false
        isNavigating = true

        // Heading
        if route.points.count >= 2 {
            currentNavHeading = headingBetween(from: route.points[0], to: route.points[1])
        }

        // Info
        updateNavigationInfo()

        // Timer
        navigationTimer = Timer.scheduledTimer(withTimeInterval: navigationTickInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.navigationTick()
            }
        }
    }

    /// Stop navigation
    func stopNavigation() {
        navigationTimer?.invalidate()
        navigationTimer = nil
        isNavigating = false
        hasArrived = false
        navigationProgress = 0.0
        currentNavPosition = .zero
        nearbyShelter = nil
        navigationInstruction = ""
        distanceRemaining = ""
        timeRemaining = ""
        navigationRoutePoints = []
    }

    // MARK: - Nav Tick

    private func navigationTick() {
        guard isNavigating else { return }

        // Progress
        navigationProgress = min(1.0, navigationProgress + navigationSpeedPerTick)

        // Position
        let (position, segmentIndex) = interpolatePosition(at: navigationProgress)
        currentNavPosition = position

        // Heading
        if segmentIndex < navigationRoutePoints.count - 1 {
            let from = navigationRoutePoints[segmentIndex]
            let to = navigationRoutePoints[segmentIndex + 1]
            let targetHeading = headingBetween(from: from, to: to)
            // Smooth
            currentNavHeading = lerpAngle(from: currentNavHeading, to: targetHeading, t: 0.15)
        }

        // Shelters
        checkShelterProximity()

        // Update info
        updateNavigationInfo()

        // Arrival
        if navigationProgress >= 1.0 {
            hasArrived = true
            isNavigating = false
            navigationTimer?.invalidate()
            navigationTimer = nil
            navigationInstruction = "You have arrived!"
            distanceRemaining = "0 m"
            timeRemaining = "Arrived"
            HapticManager.success()
            let msg = "You arrived safely at \(selectedDestination?.name ?? "your destination")"
            AccessibilityAnnouncer.announce(msg)
            speechManager?.speak(msg)
        }
    }

    // MARK: - Nav Helpers

    /// Interpolate position along route at progress (0-1)
    private func interpolatePosition(at progress: Double) -> (CGPoint, Int) {
        guard navigationRoutePoints.count >= 2 else {
            return (navigationRoutePoints.first ?? .zero, 0)
        }

        // Segment lengths
        var segmentLengths: [Double] = []
        var totalLength: Double = 0
        for i in 1..<navigationRoutePoints.count {
            let dx = navigationRoutePoints[i].x - navigationRoutePoints[i-1].x
            let dy = navigationRoutePoints[i].y - navigationRoutePoints[i-1].y
            let len = sqrt(dx * dx + dy * dy)
            segmentLengths.append(len)
            totalLength += len
        }

        let targetLength = progress * totalLength
        var accumulated: Double = 0

        for i in 0..<segmentLengths.count {
            if accumulated + segmentLengths[i] >= targetLength {
                let remaining = targetLength - accumulated
                let fraction = segmentLengths[i] > 0 ? remaining / segmentLengths[i] : 0
                let p1 = navigationRoutePoints[i]
                let p2 = navigationRoutePoints[i + 1]
                let interpX = p1.x + (p2.x - p1.x) * fraction
                let interpY = p1.y + (p2.y - p1.y) * fraction
                return (CGPoint(x: interpX, y: interpY), i)
            }
            accumulated += segmentLengths[i]
        }

        return (navigationRoutePoints.last!, navigationRoutePoints.count - 2)
    }

    /// Heading between two points in radians
    private func headingBetween(from: CGPoint, to: CGPoint) -> Double {
        let dx = to.x - from.x
        let dy = to.y - from.y
        // Angle from north
        return atan2(dx, -dy)
    }

    /// Lerp between angles
    private func lerpAngle(from: Double, to: Double, t: Double) -> Double {
        var diff = to - from
        // Normalize
        while diff > .pi { diff -= 2 * .pi }
        while diff < -.pi { diff += 2 * .pi }
        return from + diff * t
    }

    /// Check nearby shelters
    private func checkShelterProximity() {
        nearbyShelter = shelters.first { shelter in
            let dx = shelter.position.x - currentNavPosition.x
            let dy = shelter.position.y - currentNavPosition.y
            let dist = sqrt(dx * dx + dy * dy)
            return dist < shelterProximityThreshold
        }
    }

    /// Update nav info
    private func updateNavigationInfo() {
        let remainingFraction = 1.0 - navigationProgress
        let remainingKm = navigationTotalDistance * 10.0 * remainingFraction

        // Distance
        if remainingKm < 0.1 {
            distanceRemaining = "\(Int(remainingKm * 1000)) m"
        } else {
            distanceRemaining = String(format: "%.1f km", remainingKm)
        }

        // Time
        let remainingMin = Int(Double(navigationTotalMinutes) * remainingFraction)
        if remainingMin <= 1 {
            timeRemaining = "< 1 min"
        } else {
            timeRemaining = "\(remainingMin) min"
        }

        // Instruction
        let newInstruction = nearestRoadInstruction()
        if newInstruction != navigationInstruction {
            navigationInstruction = newInstruction
            speechManager?.speak(newInstruction)
        }
    }

    /// Nearest road instruction
    private func nearestRoadInstruction() -> String {
        let pos = currentNavPosition
        var bestRoad = "the safe route"
        var bestDist = Double.infinity

        for road in AccraMapData.majorRoads {
            // Distance
            let dist = distanceToSegment(
                point: pos,
                segStart: road.from,
                segEnd: road.to
            )
            if dist < bestDist {
                bestDist = dist
                bestRoad = road.name
            }
        }

        // Direction
        if navigationProgress < 0.1 {
            return "Head towards \(bestRoad)"
        } else if navigationProgress > 0.9 {
            return "Approaching destination"
        } else {
            return "Continue on \(bestRoad)"
        }
    }

    /// Point-to-segment distance
    private func distanceToSegment(point: CGPoint, segStart: CGPoint, segEnd: CGPoint) -> Double {
        let dx = segEnd.x - segStart.x
        let dy = segEnd.y - segStart.y
        let lengthSq = dx * dx + dy * dy

        guard lengthSq > 0 else {
            let px = point.x - segStart.x
            let py = point.y - segStart.y
            return sqrt(px * px + py * py)
        }

        // Project onto segment
        let t = max(0, min(1, ((point.x - segStart.x) * dx + (point.y - segStart.y) * dy) / lengthSq))
        let projX = segStart.x + t * dx
        let projY = segStart.y + t * dy
        let distX = point.x - projX
        let distY = point.y - projY
        return sqrt(distX * distX + distY * distY)
    }
}
