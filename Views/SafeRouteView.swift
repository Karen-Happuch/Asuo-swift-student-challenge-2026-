import SwiftUI

// MARK: - SafeRouteView

struct SafeRouteView: View {
    @Environment(FloodSimulationEngine.self) var engine
    @State private var viewSize: CGSize = .zero
    @State private var showArrivalOverlay = false

    var body: some View {
        NavigationStack {
            ZStack {
                if engine.isNavigating || engine.hasArrived {
                    // MARK: - Navigation Mode
                    navigationMapView
                } else {
                    // MARK: - Destination Selection Mode
                    destinationSelectionView
                }

                // MARK: - Arrival Overlay
                if showArrivalOverlay {
                    arrivalOverlayView
                        .transition(.opacity.combined(with: .scale(scale: 0.9)))
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .onChange(of: engine.hasArrived) { _, arrived in
                if arrived {
                    withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
                        showArrivalOverlay = true
                    }
                }
            }
        }
    }

    // MARK: - Destination Selection

    @State private var carouselSelection: Int = 1

    private var destinationSelectionView: some View {
        let destinations = AccraShelterData.navigationDestinations

        return ZStack(alignment: .bottom) {
            // Map
            ZoomableMapView(initialOffset: CGSize(width: 0, height: -100)) {
                ZStack {
                    // Flood zones
                    ForEach(engine.zones) { zone in
                        FloodZoneShape(polygon: zone.polygon)
                            .fill(zone.riskLevel.color.opacity(0.25))
                            .overlay(
                                FloodZoneShape(polygon: zone.polygon)
                                    .stroke(zone.riskLevel.color.opacity(0.4), lineWidth: 1)
                            )
                    }

                    // River
                    RoutePathOverlay(points: AccraMapData.odawRiverPath)
                        .stroke(AsuoTheme.riverBlue.opacity(0.5), lineWidth: 2)

                    // Route preview
                    if let route = engine.currentRoute, !route.isBlocked {
                        RoutePathOverlay(points: route.points)
                            .stroke(
                                AsuoTheme.teal.opacity(0.3),
                                lineWidth: 6
                            )
                        AnimatedRouteOverlay(route: route)
                    }

                    // Shelters
                    ForEach(engine.shelters) { shelter in
                        ShelterMarkerView(
                            location: shelter,
                            isActive: false
                        )
                    }

                    // User marker
                    SafeRouteUserMarker()
                }
            }
            .ignoresSafeArea()

            // Title pill
            VStack {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Safe Route")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(Color.black)
                        HStack(alignment: .top, spacing: 5) {
                            Image(systemName: "shield.checkered")
                                .font(.system(size: 11))
                                .foregroundStyle(AsuoTheme.teal)
                                .padding(.top, 2)
                            Text("Routes avoid flooded\nzones automatically")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Color.black.opacity(0.45))
                                .lineSpacing(2)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(red: 245/255, green: 245/255, blue: 247/255))
                    )
                    .padding(.leading, 16)
                    .padding(.top, 4)

                    Spacer()
                }
                Spacer()
            }
            .frame(maxWidth: UIScreen.main.bounds.width)

            // Fog
            BottomFogLayer()

            // Carousel
            BottomCarousel(
                destinations: destinations,
                carouselSelection: $carouselSelection,
                travelMode: Binding(
                    get: { engine.travelMode },
                    set: { newMode in
                        engine.travelMode = newMode
                        if let dest = engine.selectedDestination {
                            engine.calculateRoute(to: dest)
                        }
                    }
                ),
                selectedDestination: engine.selectedDestination,
                currentRoute: engine.currentRoute,
                onSelect: { destination in
                    engine.calculateRoute(to: destination)
                },
                onStart: { destination in
                    engine.startNavigation(to: destination)
                }
            )
        }
    }

    // MARK: - Navigation Map

    private var navigationMapView: some View {
        GeometryReader { geo in
            let cameraScale: CGFloat = 3.0
            let cameraOffset = MapCameraUtils.offsetToCenter(
                point: engine.currentNavPosition,
                viewSize: geo.size,
                scale: cameraScale
            )

            ZStack(alignment: .top) {
                // Map
                ZoomableMapView(cameraLocked: true, cameraScale: cameraScale, cameraOffset: cameraOffset) {
                    ZStack {
                        // Flood zones
                        ForEach(engine.zones) { zone in
                            FloodZoneShape(polygon: zone.polygon)
                                .fill(zone.riskLevel.color.opacity(0.30))
                                .overlay(
                                    FloodZoneShape(polygon: zone.polygon)
                                        .stroke(zone.riskLevel.color.opacity(0.5), lineWidth: 1)
                                )
                        }

                        // River
                        RoutePathOverlay(points: AccraMapData.odawRiverPath)
                            .stroke(AsuoTheme.riverBlue.opacity(0.4), lineWidth: 2)

                        // Route line
                        if let route = engine.currentRoute, !route.isBlocked {
                            PartialRouteOverlay(
                                points: route.points,
                                progress: engine.navigationProgress
                            )
                        }

                        // Shelters
                        ForEach(engine.shelters) { shelter in
                            ShelterMarkerView(
                                location: shelter,
                                isActive: shelter.id == engine.nearbyShelter?.id
                            )
                        }

                        // Nav marker
                        if engine.isNavigating {
                            NavigationMarkerView(
                                position: engine.currentNavPosition,
                                heading: engine.currentNavHeading
                            )
                        }

                        // Rain
                        if engine.rainIntensity != .none {
                            RainAnimationView(intensity: engine.rainIntensity)
                                .opacity(0.15)
                                .allowsHitTesting(false)
                        }
                    }
                }

                // Close button
                HStack {
                    Button {
                        HapticManager.lightTap()
                        withAnimation(.easeInOut(duration: 0.3)) {
                            engine.stopNavigation()
                            showArrivalOverlay = false
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.black)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color(red: 245/255, green: 245/255, blue: 247/255)))
                            .padding(16)
                    }
                    .accessibilityLabel("Stop navigation")
                    .accessibilityHint("Returns to destination selection")
                    Spacer()

                    // Travel mode
                    HStack(spacing: 6) {
                        Image(systemName: engine.travelMode.icon)
                            .font(.caption)
                        Text(engine.travelMode.rawValue)
                            .font(.caption.weight(.medium))
                    }
                    .foregroundStyle(.black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color(red: 245/255, green: 245/255, blue: 247/255)))
                    .padding(.trailing, 16)
                }
                .padding(.top, 54)

                // Bottom panel
                VStack {
                    Spacer()
                    NavigationBottomPanel(
                        instruction: engine.navigationInstruction,
                        distance: engine.distanceRemaining,
                        time: engine.timeRemaining,
                        nearbyShelter: engine.nearbyShelter,
                        progress: engine.navigationProgress
                    )
                }
            }
            .ignoresSafeArea()
        }
    }

    // MARK: - Arrival Overlay

    private var arrivalOverlayView: some View {
        ZStack {
            // Background
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                // Icon
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(AsuoTheme.safeGreen)
                    .shadow(color: AsuoTheme.safeGreen.opacity(0.5), radius: 20)

                // Title
                VStack(spacing: 8) {
                    Text("You Arrived Safely")
                        .font(.system(.title, design: .rounded, weight: .bold))
                        .foregroundStyle(.white)

                    if let dest = engine.selectedDestination {
                        Text(dest.name)
                            .font(.title3)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }

                // Stats
                VStack(spacing: 12) {
                    if let route = engine.currentRoute {
                        ArrivalStatRow(icon: "map", label: "Route", value: String(format: "%.1f km", route.totalDistance * 10.0))
                        ArrivalStatRow(icon: "clock", label: "Time", value: "\(route.estimatedMinutes) min")
                    }
                    ArrivalStatRow(
                        icon: "exclamationmark.triangle.fill",
                        label: "Danger zones avoided",
                        value: "\(engine.dangerZonesAvoided)"
                    )
                    ArrivalStatRow(
                        icon: "shield.checkered",
                        label: "Status",
                        value: "Safe arrival"
                    )
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(red: 245/255, green: 245/255, blue: 247/255))
                )
                .padding(.horizontal, 40)

                Spacer()

                // Done
                Button {
                    HapticManager.lightTap()
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showArrivalOverlay = false
                        engine.stopNavigation()
                        engine.currentRoute = nil
                        engine.selectedDestination = nil
                    }
                } label: {
                    Text("Done")
                        .font(.system(.title3, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(AsuoTheme.teal)
                        )
                }
                .accessibilityLabel("Done")
                .accessibilityHint("Return to destination selection")
                .padding(.horizontal, 40)

                Spacer()
                    .frame(height: 40)
            }
        }
    }
}

// MARK: - Fog Layer

private struct BottomFogLayer: View {
    @Environment(\.colorScheme) private var colorScheme

    private var fogBase: Color {
        colorScheme == .dark ? Color.black : Color.white
    }

    var body: some View {
        GeometryReader { geo in
            let screenH = geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
            let fogHeight = screenH * 0.48

            VStack(spacing: 0) {
                Spacer()
                LinearGradient(
                    stops: [
                        .init(color: fogBase.opacity(0.0), location: 0.0),
                        .init(color: fogBase.opacity(0.15), location: 0.10),
                        .init(color: fogBase.opacity(0.4), location: 0.22),
                        .init(color: fogBase.opacity(0.65), location: 0.38),
                        .init(color: fogBase.opacity(0.85), location: 0.58),
                        .init(color: fogBase.opacity(0.95), location: 0.78),
                        .init(color: fogBase, location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: fogHeight)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}

// MARK: - Bottom Carousel

private struct BottomCarousel: View {
    let destinations: [MapLocation]
    @Binding var carouselSelection: Int
    @Binding var travelMode: TravelMode
    let selectedDestination: MapLocation?
    let currentRoute: Route?
    let onSelect: (MapLocation) -> Void
    let onStart: (MapLocation) -> Void

    var body: some View {
        VStack(spacing: 10) {
            TravelModeToggle(selectedMode: $travelMode)

            DestinationCarousel(
                destinations: destinations,
                selectedIndex: $carouselSelection,
                selectedDestination: selectedDestination,
                currentRoute: currentRoute,
                onSelect: onSelect,
                onStart: onStart
            )
            .frame(height: 260)
        }
        .padding(.bottom, 4)
    }
}

// MARK: - Travel Mode Toggle

private struct TravelModeToggle: View {
    @Binding var selectedMode: TravelMode

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TravelMode.allCases, id: \.self) { mode in
                Button {
                    HapticManager.selectionChanged()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedMode = mode
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: mode.icon)
                            .font(.system(size: 12, weight: .medium))
                        Text(mode.rawValue)
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(selectedMode == mode ? .white : Color.black.opacity(0.6))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(
                        Capsule()
                            .fill(selectedMode == mode ? AsuoTheme.teal : Color.clear)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(mode.rawValue)")
                .accessibilityHint(selectedMode == mode ? "Currently selected" : "Double tap to switch to \(mode.rawValue.lowercased())")
            }
        }
        .padding(3)
        .background(
            Capsule()
                .fill(Color(red: 245/255, green: 245/255, blue: 247/255))
                .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
        )
    }
}

// MARK: - Destination Carousel

private struct DestinationCarousel: View {
    let destinations: [MapLocation]
    @Binding var selectedIndex: Int
    let selectedDestination: MapLocation?
    let currentRoute: Route?
    let onSelect: (MapLocation) -> Void
    let onStart: (MapLocation) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var currentIndex: Int = 1
    @State private var dragOffset: CGFloat = 0

    private let cardWidth: CGFloat = 200
    private let cardSpacing: CGFloat = 16

    var body: some View {
        let screenWidth = UIScreen.main.bounds.width
        let step = cardWidth + cardSpacing
        let shift = -CGFloat(currentIndex - 1) * step + dragOffset

        HStack(spacing: cardSpacing) {
            ForEach(Array(destinations.enumerated()), id: \.element.id) { index, destination in
                let dist = CGFloat(index - currentIndex) * step + dragOffset
                let norm = min(max(dist / (screenWidth / 2), -1), 1)
                let angle = reduceMotion ? Angle.zero : Angle(degrees: Double(norm) * -15)
                let sc = reduceMotion ? 1.0 : (1.0 - abs(Double(norm)) * 0.08)

                DestinationImageCard(
                    destination: destination,
                    isSelected: selectedDestination?.id == destination.id,
                    route: selectedDestination?.id == destination.id ? currentRoute : nil,
                    onTap: {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            currentIndex = index
                        }
                        onSelect(destination)
                    },
                    onStart: { onStart(destination) }
                )
                .frame(width: cardWidth)
                .scaleEffect(sc)
                .rotation3DEffect(angle, axis: (x: 0, y: 1, z: 0), perspective: 0.5)
            }
        }
        .offset(x: shift)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: currentIndex)
        .contentShape(Rectangle())
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = value.translation.width
                }
                .onEnded { value in
                    let threshold: CGFloat = 50
                    if value.translation.width < -threshold && currentIndex < destinations.count - 1 {
                        currentIndex += 1
                    } else if value.translation.width > threshold && currentIndex > 0 {
                        currentIndex -= 1
                    }
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        dragOffset = 0
                    }
                }
        )
        .onChange(of: selectedIndex) { _, newValue in
            withAnimation(.spring(response: 0.35)) {
                currentIndex = newValue
            }
        }
    }
}

// MARK: - Destination Card

private struct DestinationImageCard: View {
    let destination: MapLocation
    let isSelected: Bool
    let route: Route?
    let onTap: () -> Void
    let onStart: () -> Void

    private var destinationIcon: String {
        switch destination.id {
        case "home-adenta": return "house.fill"
        case "work-east-legon": return "building.2.fill"
        default: return "cross.circle.fill"
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            Button(action: {
                onTap()
            }) {
                VStack(spacing: 10) {
                    // Image card
                    ZStack(alignment: .bottomTrailing) {
                        // Photo
                        if let imageName = destination.imageName {
                            Image(imageName)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 176, height: 150)
                                .clipped()
                        } else {
                            Rectangle()
                                .fill(AsuoTheme.teal.opacity(0.15))
                                .frame(width: 176, height: 150)
                                .overlay(
                                    Image(systemName: destinationIcon)
                                        .font(.system(size: 36))
                                        .foregroundStyle(AsuoTheme.teal.opacity(0.5))
                                )
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(6)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(.white)
                            .shadow(color: .black.opacity(0.12), radius: 12, y: 5)
                    )

                    // Location pill
                    VStack(spacing: 3) {
                        // Name
                        HStack(spacing: 5) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 11))
                                .foregroundStyle(AsuoTheme.teal)
                            Text(destination.name)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.primary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Color(.secondarySystemGroupedBackground))
                                .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
                        )

                        // Address
                        Text(destination.description)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(destination.name), \(destination.description)")
            .accessibilityHint(isSelected ? "Route selected" : "Double tap to calculate route")

            // Route info
            if isSelected, let route = route {
                if route.isBlocked {
                    // Blocked warning
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 10))
                        Text("Not safe to move, stay safe")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(AsuoTheme.dangerRed)
                            .shadow(color: AsuoTheme.dangerRed.opacity(0.3), radius: 6, y: 3)
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                    .accessibilityLabel("Route blocked. Not safe to move, stay safe.")
                    .onAppear { HapticManager.error() }
                } else {
                    Button(action: {
                        HapticManager.lightTap()
                        onStart()
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "location.north.fill")
                                .font(.system(size: 10))
                            Text("Go  \(route.estimatedMinutes) min")
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(AsuoTheme.teal)
                                .shadow(color: AsuoTheme.teal.opacity(0.3), radius: 6, y: 3)
                        )
                    }
                    .accessibilityLabel("Go, approximately \(route.estimatedMinutes) minutes")
                    .accessibilityHint("Start navigation to \(destination.name)")
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                }
            }
        }
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

// MARK: - Bottom Panel

private struct NavigationBottomPanel: View {
    let instruction: String
    let distance: String
    let time: String
    let nearbyShelter: MapLocation?
    let progress: Double

    var body: some View {
        VStack(spacing: 12) {
            // Progress
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.2))
                    Capsule()
                        .fill(AsuoTheme.safeGreen)
                        .frame(width: geo.size.width * progress)
                        .animation(.easeInOut(duration: 0.1), value: progress)
                }
            }
            .frame(height: 8)
            .padding(.horizontal)

            // Instruction
            HStack(spacing: 12) {
                Image(systemName: "location.north.fill")
                    .font(.title2)
                    .foregroundStyle(AsuoTheme.teal)
                    .frame(width: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(instruction)
                        .font(.headline)
                        .foregroundStyle(Color.black)
                        .lineLimit(1)
                    HStack(spacing: 12) {
                        Text(distance)
                            .font(.subheadline)
                            .foregroundStyle(Color.black.opacity(0.5))
                        Text("·")
                            .foregroundStyle(Color.black.opacity(0.3))
                        Text(time)
                            .font(.subheadline)
                            .foregroundStyle(Color.black.opacity(0.5))
                    }
                }

                Spacer()
            }
            .padding(.horizontal)

            // Nearby shelter
            if let shelter = nearbyShelter {
                HStack(spacing: 10) {
                    Image(systemName: shelter.type == .hospital ? "cross.circle.fill" : "building.2.fill")
                        .foregroundStyle(AsuoTheme.shelterBlue)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(shelter.name)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Color.black)
                        Text("Safe shelter nearby")
                            .font(.caption)
                            .foregroundStyle(Color.black.opacity(0.5))
                    }
                    Spacer()
                    Image(systemName: "arrow.turn.up.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AsuoTheme.shelterBlue)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(AsuoTheme.shelterBlue.opacity(0.1))
                )
                .padding(.horizontal)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .padding(.vertical, 14)
        .padding(.bottom, 80)
        .background(Color(red: 245/255, green: 245/255, blue: 247/255))
        .clipShape(
            UnevenRoundedRectangle(topLeadingRadius: 20, topTrailingRadius: 20)
        )
        .shadow(color: .black.opacity(0.15), radius: 10, y: -4)
        .animation(.easeInOut(duration: 0.3), value: nearbyShelter?.id)
    }
}

// MARK: - Stat Row

private struct ArrivalStatRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(.black.opacity(0.5))
                .frame(width: 24)
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.black.opacity(0.5))
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.black)
        }
    }
}

// MARK: - User Marker

private struct SafeRouteUserMarker: View {
    private let position = MapCoordinateSystem.point(lat: 5.566, lon: -0.213)

    var body: some View {
        GeometryReader { geo in
            let pos = CGPoint(
                x: position.x * geo.size.width,
                y: position.y * geo.size.height
            )
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.3))
                    .frame(width: 18, height: 18)
                Circle()
                    .fill(Color.blue)
                    .frame(width: 10, height: 10)
                Circle()
                    .stroke(Color.white, lineWidth: 2)
                    .frame(width: 10, height: 10)
            }
            .position(pos)
            .accessibilityLabel("Your location")
        }
    }
}
