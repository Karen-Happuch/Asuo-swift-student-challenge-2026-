import SwiftUI

struct FloodMapView: View {
    @Environment(FloodSimulationEngine.self) var engine
    @State private var selectedZone: FloodZone? = nil
    @State private var showTapHint = true

    var body: some View {
        NavigationStack {
            ZStack {
                ZoomableMapView {
                    ZStack {
                        // Flood zones
                        ForEach(engine.zones) { zone in
                            FloodZoneShape(polygon: zone.polygon)
                                .fill(zone.riskLevel.color.opacity(0.35))
                                .overlay(
                                    FloodZoneShape(polygon: zone.polygon)
                                        .stroke(zone.riskLevel.color.opacity(0.7), lineWidth: 1.5)
                                )
                        }

                        // Odaw River
                        RoutePathOverlay(points: AccraMapData.odawRiverPath)
                            .stroke(
                                AsuoTheme.riverBlue.opacity(engine.rainIntensity == .none ? 0.6 : 0.9),
                                lineWidth: engine.rainIntensity == .none ? 2.5 : 2.5 + CGFloat(engine.rainIntensity.rawValue)
                            )

                        // Zone labels
                        ForEach(engine.zones) { zone in
                            ZoneLabel(zone: zone)
                        }

                        // Tap targets
                        ForEach(engine.zones) { zone in
                            ZoneTapTarget(zone: zone) {
                                selectedZone = zone
                            }
                        }

                        // Shelters
                        ForEach(engine.shelters) { shelter in
                            ShelterMarkerView(
                                location: shelter,
                                isActive: engine.currentPhase == .active
                            )
                        }

                        // Water level badges
                        if engine.rainIntensity != .none {
                            ForEach(engine.zones.filter { $0.riskLevel == .danger }) { zone in
                                WaterLevelBadge(
                                    label: zone.waterDepthLabel(for: engine.rainIntensity),
                                    position: zone.centroid
                                )
                            }
                        }

                        // User marker
                        UserPositionMarker()

                        // Rain overlay
                        if engine.rainIntensity != .none {
                            RainAnimationView(intensity: engine.rainIntensity)
                                .opacity(0.3)
                                .allowsHitTesting(false)
                        }
                    }
                }
                .ignoresSafeArea()

                // Title overlay
                VStack {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Flood Map")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundStyle(Color.black)
                            Text("Accra, Ghana")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(Color.black.opacity(0.5))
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

                // Tap hint
                if showTapHint {
                    TapHintOverlay(zones: engine.zones)
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }

                // Legend
                VStack {
                    Spacer()
                    HStack {
                        MapLegendView()
                        Spacer()
                    }
                    .padding()
                }

                // Attribution
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Text("© OpenStreetMap contributors")
                            .font(.system(size: 8))
                            .foregroundStyle(Color.black.opacity(0.5))
                            .padding(6)
                            .background(Color(red: 245/255, green: 245/255, blue: 247/255), in: RoundedRectangle(cornerRadius: 4))
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 4)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selectedZone) { zone in
                ZoneDetailSheet(zone: zone, rainIntensity: engine.rainIntensity)
                    .presentationDetents([.medium])
            }
            .onChange(of: selectedZone?.id) { _, newValue in
                if newValue != nil && showTapHint {
                    withAnimation(.easeOut(duration: 0.4)) {
                        showTapHint = false
                    }
                }
            }
        }
    }
}

// MARK: - Zone Label

private struct ZoneLabel: View {
    let zone: FloodZone

    var body: some View {
        GeometryReader { geo in
            let pos = CGPoint(
                x: zone.centroid.x * geo.size.width,
                y: zone.centroid.y * geo.size.height
            )
            Text(zone.name)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.8), radius: 2, x: 0, y: 1)
                .position(pos)
        }
    }
}

// MARK: - Zone Tap Target

private struct ZoneTapTarget: View {
    let zone: FloodZone
    let action: () -> Void

    var body: some View {
        GeometryReader { geo in
            let pos = CGPoint(
                x: zone.centroid.x * geo.size.width,
                y: zone.centroid.y * geo.size.height
            )
            Color.clear
                .frame(width: 60, height: 60)
                .contentShape(Rectangle())
                .position(pos)
                .onTapGesture { action() }
                .accessibilityLabel("\(zone.name), \(zone.riskLevel.rawValue) zone")
                .accessibilityHint("Double tap for details about this flood zone")
                .accessibilityAddTraits(.isButton)
        }
    }
}

// MARK: - Water Level Badge

private struct WaterLevelBadge: View {
    let label: String
    let position: CGPoint

    var body: some View {
        GeometryReader { geo in
            let pos = CGPoint(
                x: position.x * geo.size.width,
                y: position.y * geo.size.height + 20
            )
            Text(label)
                .font(AsuoTheme.badgeText)
                .foregroundStyle(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(
                    Capsule()
                        .fill(AsuoTheme.dangerRed.opacity(0.85))
                )
                .position(pos)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - User Position Marker

private struct UserPositionMarker: View {
    private let position = MapCoordinateSystem.point(lat: 5.566, lon: -0.213)

    @State private var isPulsing = false

    var body: some View {
        GeometryReader { geo in
            let pos = CGPoint(
                x: position.x * geo.size.width,
                y: position.y * geo.size.height
            )
            ZStack {
                // Pulse ring
                Circle()
                    .fill(Color.blue.opacity(0.15))
                    .frame(width: 28, height: 28)
                    .scaleEffect(isPulsing ? 1.4 : 1.0)
                    .opacity(isPulsing ? 0.0 : 0.6)

                // Outer ring
                Circle()
                    .fill(Color.blue.opacity(0.3))
                    .frame(width: 20, height: 20)

                Circle()
                    .stroke(Color.white, lineWidth: 2)
                    .frame(width: 20, height: 20)

                // Inner dot
                Circle()
                    .fill(Color.blue)
                    .frame(width: 10, height: 10)
            }
            .position(pos)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: false)) {
                    isPulsing = true
                }
            }
            .accessibilityLabel("Your location: Circle area")
        }
    }
}

// MARK: - Tap Hint Overlay

private struct TapHintOverlay: View {
    let zones: [FloodZone]

    @State private var isBouncing = false

    private var hintZone: FloodZone? {
        zones.first { $0.riskLevel == .danger }
        ?? zones.first { $0.riskLevel == .caution }
        ?? zones.first
    }

    var body: some View {
        GeometryReader { geo in
            if let zone = hintZone {
                let pos = CGPoint(
                    x: zone.centroid.x * geo.size.width,
                    y: zone.centroid.y * geo.size.height - 40
                )

                VStack(spacing: 4) {
                    Text("Tap to explore")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(Color.black.opacity(0.7))
                        )

                    Image(systemName: "hand.point.up.left.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.6), radius: 6, x: 0, y: 3)
                        .scaleEffect(isBouncing ? 0.85 : 1.0)
                }
                .offset(y: isBouncing ? 4 : -4)
                .position(pos)
                .onAppear {
                    withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                        isBouncing = true
                    }
                }
            }
        }
        .accessibilityHidden(true)
    }
}
