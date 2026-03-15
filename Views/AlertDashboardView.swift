import SwiftUI

struct AlertDashboardView: View {
    @Environment(FloodSimulationEngine.self) var engine
    @Environment(SpeechManager.self) var speechManager

    private let hPadding: CGFloat = 16

    var body: some View {
        @Bindable var speech = speechManager
        NavigationStack {
            ScrollView {
                VStack(spacing: AsuoTheme.sectionSpacing) {

                    // Phase Banner
                    PhaseBannerView(phase: engine.currentPhase)
                        .padding(.horizontal, hPadding)

                    // Rain Intensity
                    RainIntensityCard(intensity: engine.rainIntensity)
                        .padding(.horizontal, hPadding)

                    // Weather status
                    WeatherStatusCard(
                        phase: engine.currentPhase,
                        minutesToRain: engine.minutesToRain,
                        safeToMoveIn: engine.safeToMoveIn,
                        rainIntensity: engine.rainIntensity
                    )
                    .padding(.horizontal, hPadding)

                    // Flood status
                    FloodStatusSection(zones: engine.zones, intensity: engine.rainIntensity)

                    // Status Message Card
                    StatusMessageCard(
                        message: engine.statusMessage,
                        icon: engine.currentPhase.icon
                    )
                    .padding(.horizontal, hPadding)

                    // SOS
                    SOSSlideButton()
                        .padding(.horizontal, hPadding)
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Alert Dashboard")
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        speechManager.isEnabled.toggle()
                        if speechManager.isEnabled {
                            speechManager.speak("Voice alerts enabled.")
                        } else {
                            speechManager.stop()
                        }
                        HapticManager.lightTap()
                    } label: {
                        Image(systemName: speechManager.isEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(speechManager.isEnabled ? AsuoTheme.teal : .secondary)
                    }
                    .accessibilityLabel(speechManager.isEnabled ? "Disable voice alerts" : "Enable voice alerts")
                    .accessibilityHint("Toggles spoken announcements for flood updates and navigation")
                }
            }
            .onAppear {
                // Connect speech to engine
                engine.speechManager = speechManager
                // Auto-restart
                if !engine.isSimulationRunning && engine.currentPhase == .safe {
                    engine.resetSimulation()
                    engine.startSimulation()
                }
            }
        }
    }
}

// MARK: - Phase Banner

struct PhaseBannerView: View {
    let phase: FloodPhase

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: phase.icon)
                .font(.title2)
            VStack(alignment: .leading, spacing: 2) {
                Text(phase.label)
                    .font(.headline)
                Text(phase.description)
                    .font(.subheadline)
                    .opacity(0.9)
            }
            Spacer()
        }
        .foregroundStyle(.white)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: AsuoTheme.cornerRadius)
                .fill(phase.color)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Flood phase: \(phase.label). \(phase.description)")
    }
}

// MARK: - Rain Intensity Card

struct RainIntensityCard: View {
    let intensity: RainIntensity

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: intensity.icon)
                    .foregroundStyle(AsuoTheme.teal)
                Text("Rain Intensity")
                    .font(.headline)
                Spacer()
                Text(intensity.label)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(AsuoTheme.teal)
            }

            // Intensity Bar
            RainIntensityMeter(intensity: intensity)

            Text(intensity.description)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: AsuoTheme.cornerRadius)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Rain intensity: \(intensity.label). \(intensity.description)")
    }
}

// MARK: - Weather Status Card

struct WeatherStatusCard: View {
    let phase: FloodPhase
    let minutesToRain: Int
    let safeToMoveIn: Int?
    let rainIntensity: RainIntensity

    // Icon
    private var squareIcon: String {
        switch phase {
        case .clear: return ""  // Shows number instead
        case .approaching: return "cloud.rain.fill"
        case .active: return "exclamationmark.triangle.fill"
        case .receding: return "arrow.down.circle.fill"
        case .safe: return "sun.max.fill"
        }
    }

    // Title
    private var title: String {
        switch phase {
        case .clear: return "Rain Expected"
        case .approaching: return "Rain Starting"
        case .active: return "Flooding Active"
        case .receding:
            if let min = safeToMoveIn {
                return "Safe to move in ~\(min) min"
            }
            return "Rain Easing"
        case .safe: return "Skies Clearing"
        }
    }

    // Subtitle
    private var subtitle: String {
        switch phase {
        case .clear:
            return "Flood warning active. Prepare for heavy rainfall in the next \(minutesToRain) minutes."
        case .approaching:
            return "Monitor conditions closely. Flooding may develop."
        case .active:
            return "Avoid flood-prone areas until conditions improve."
        case .receding:
            return "Water levels dropping. Exercise caution on roads."
        case .safe:
            return "Flood event has ended. All zones returning to normal."
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            // Icon
            ZStack {
                if phase == .clear {
                    // Countdown
                    Text("\(minutesToRain)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.3), value: minutesToRain)

                    Text("min")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                        .offset(y: 24)
                } else {
                    // Phase
                    Image(systemName: squareIcon)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(.white)
                        .contentTransition(.symbolEffect(.replace))
                }
            }
            .frame(width: 80, height: 80)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AsuoTheme.teal)
            )

            // Text
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.3), value: title)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
                    .animation(.easeInOut(duration: 0.3), value: subtitle)
            }

            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: AsuoTheme.cornerRadius)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .animation(.easeInOut(duration: 0.4), value: phase)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(subtitle)")
    }
}

// MARK: - Flood Status Section

struct FloodStatusSection: View {
    let zones: [FloodZone]
    let intensity: RainIntensity

    private var sortedZones: [FloodZone] {
        zones.sorted { $0.riskLevel.sortOrder < $1.riskLevel.sortOrder }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            VStack(alignment: .leading, spacing: 4) {
                Text("Flood Status")
                    .font(.headline)
                Text("Top flood-prone zones in Accra")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)

            // Cards
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(sortedZones) { zone in
                        FloodZoneCard(zone: zone, intensity: intensity)
                    }
                }
                .padding(.horizontal, 16)
            }

            // Attribution
            Text("Photos © Wikimedia Commons contributors · CC BY-SA")
                .font(.system(size: 9))
                .foregroundStyle(.tertiary)
                .padding(.horizontal, 16)
        }
    }
}

// MARK: - Flood Zone Card

struct FloodZoneCard: View {
    let zone: FloodZone
    let intensity: RainIntensity

    // Status text
    private var statusText: String {
        let depth = zone.waterDepthLabel(for: intensity)
        if depth == "Dry" {
            return "No flooding"
        }
        return depth
    }

    // Status color
    private var statusColor: Color {
        if intensity == .none { return AsuoTheme.teal }
        return zone.riskLevel.color
    }

    // Status label
    private var statusLabel: String {
        if intensity == .none { return "Clear" }
        return zone.riskLevel.rawValue
    }

    var body: some View {
        HStack(spacing: 10) {
            // Image
            ZStack(alignment: .bottomLeading) {
                if let imageName = zone.imageName {
                    Image(imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 110, height: 126)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                // Scrim
                LinearGradient(
                    colors: [.clear, .black.opacity(0.5)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                // Location label
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 10))
                    Text(zone.name)
                        .font(.caption2)
                        .fontWeight(.medium)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.45))
                )
                .padding(6)
            }
            .frame(width: 110, height: 126)

            // Info
            VStack(alignment: .leading, spacing: 6) {
                // Name
                Text(zone.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                // Depth
                Text(statusText)
                    .font(.system(.title3, design: .monospaced))
                    .fontWeight(.bold)
                    .foregroundStyle(AsuoTheme.teal)

                // Drainage
                Text(zone.drainageStatus.components(separatedBy: ". ").dropFirst().joined(separator: ". "))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Spacer()

                // Status
                Text(statusLabel)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(statusColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(statusColor.opacity(0.12))
                    )
            }
            .padding(.vertical, 10)
            .padding(.trailing, 10)
            .frame(maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(8)
        .frame(width: 280, height: 150)
        .background(
            RoundedRectangle(cornerRadius: AsuoTheme.cornerRadius, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(zone.name), \(statusLabel), \(statusText)")
    }
}


// MARK: - Status Message Card

struct StatusMessageCard: View {
    let message: String
    let icon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(AsuoTheme.teal)

            Text(message)
                .font(AsuoTheme.bodyText)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 80, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AsuoTheme.cornerRadius)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message)
    }
}

// MARK: - SOS Slide Button

struct SOSSlideButton: View {
    @State private var dragOffset: CGFloat = 0
    @State private var didTrigger = false

    private let trackHeight: CGFloat = 64
    private let thumbSize: CGFloat = 52
    private let threshold: CGFloat = 0.75

    var body: some View {
        VStack(spacing: 10) {
            GeometryReader { geo in
                let maxDrag = geo.size.width - thumbSize - 12
                let progress = maxDrag > 0 ? dragOffset / maxDrag : 0

                ZStack(alignment: .leading) {
                    // Track
                    RoundedRectangle(cornerRadius: trackHeight / 2, style: .continuous)
                        .fill(
                            didTrigger
                                ? Color.green.opacity(0.2)
                                : Color.red.opacity(0.12)
                        )

                    // Label
                    HStack {
                        Spacer()
                        Text(didTrigger ? "Calling 192..." : "Slide to call emergency")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(
                                didTrigger
                                    ? .green.opacity(0.8)
                                    : .red.opacity(0.6 - progress * 0.4)
                            )
                        Spacer()
                    }

                    // Thumb
                    Circle()
                        .fill(didTrigger ? Color.green : Color.red)
                        .frame(width: thumbSize, height: thumbSize)
                        .overlay(
                            Image(systemName: didTrigger ? "checkmark" : "phone.fill")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(.white)
                        )
                        .padding(.leading, 6)
                        .offset(x: dragOffset)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    guard !didTrigger else { return }
                                    dragOffset = min(max(value.translation.width, 0), maxDrag)
                                }
                                .onEnded { _ in
                                    if dragOffset > maxDrag * threshold {
                                        didTrigger = true
                                        withAnimation(.spring(response: 0.3)) {
                                            dragOffset = maxDrag
                                        }
                                        HapticManager.heavyTap()
                                        if let url = URL(string: "tel://192") {
                                            UIApplication.shared.open(url)
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                            withAnimation(.spring(response: 0.4)) {
                                                dragOffset = 0
                                                didTrigger = false
                                            }
                                        }
                                    } else {
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                            dragOffset = 0
                                        }
                                    }
                                }
                        )
                }
            }
            .frame(height: trackHeight)

            // Caption
            Text("Call the Ghana National Fire Service (192) during a flood emergency for rescue and assistance.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement()
        .accessibilityLabel("Emergency SOS. Slide to call Ghana National Fire Service at 192.")
        .accessibilityAddTraits(.isButton)
    }
}
