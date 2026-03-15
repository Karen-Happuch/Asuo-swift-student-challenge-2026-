import SwiftUI

struct ZoneDetailSheet: View {
    let zone: FloodZone
    let rainIntensity: RainIntensity

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                // Title
                Text(zone.name)
                    .font(.system(size: 28, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)

                // Hero image
                    if let imageName = zone.imageName {
                        ZStack(alignment: .bottomLeading) {
                            Image(imageName)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 160)
                                .clipped()

                            // Scrim
                            LinearGradient(
                                colors: [.clear, .black.opacity(0.6)],
                                startPoint: .top,
                                endPoint: .bottom
                            )

                            // Risk badge
                            HStack {
                                HStack(spacing: 6) {
                                    Image(systemName: zone.riskLevel.icon)
                                        .font(.subheadline)
                                    Text(zone.riskLevel.rawValue)
                                        .font(.subheadline)
                                        .fontWeight(.bold)
                                }
                                .foregroundStyle(.white)

                                Spacer()

                                if rainIntensity != .none {
                                    Text(zone.waterDepthLabel(for: rainIntensity))
                                        .font(.system(size: 16, weight: .bold, design: .monospaced))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(
                                            Capsule().fill(zone.riskLevel.color)
                                        )
                                }
                            }
                            .padding(16)
                        }
                        .frame(height: 160)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .padding(.horizontal, 16)
                    }

                    // MARK: - Details
                    VStack(spacing: 0) {
                        DetailCardRow(
                            icon: "person.3.fill",
                            title: "Population",
                            value: zone.population,
                            showDivider: true
                        )
                        DetailCardRow(
                            icon: "arrow.up.and.down",
                            title: "Elevation",
                            value: zone.elevation,
                            showDivider: true
                        )
                        DetailCardRow(
                            icon: "drop.triangle.fill",
                            title: "Drainage",
                            value: zone.drainageStatus,
                            showDivider: false
                        )
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(.secondarySystemGroupedBackground))
                    )
                    .padding(.horizontal, 16)

                    // MARK: - Flood History
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Flood History", systemImage: "clock.arrow.circlepath")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(AsuoTheme.teal)

                        Text(zone.floodHistory)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(.secondarySystemGroupedBackground))
                    )
                    .padding(.horizontal, 16)

                    // MARK: - Flood Risk
                    VStack(alignment: .leading, spacing: 14) {
                        Label("Flood Risk Score", systemImage: "chart.bar.fill")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(AsuoTheme.teal)

                        ScoreRow(label: "Rain Intensity", score: Double(rainIntensity.rawValue) * (5.0/4.0), max: 5, weight: "40%")
                        ScoreRow(label: "Drainage Quality", score: zone.drainageScore, max: 5, weight: "30%")
                        ScoreRow(label: "Elevation Risk", score: zone.elevationScore, max: 5, weight: "20%")
                        ScoreRow(label: "River Proximity", score: zone.riverProximity, max: 5, weight: "10%")

                        // Total
                        HStack {
                            Text("Total Score")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            Spacer()
                            Text(String(format: "%.1f / 5.0", zone.floodScore(for: rainIntensity)))
                                .font(.system(.title3, design: .monospaced))
                                .fontWeight(.bold)
                                .foregroundStyle(zone.riskLevel.color)
                        }
                        .padding(.top, 4)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(.secondarySystemGroupedBackground))
                    )
                    .padding(.horizontal, 16)
                }
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        .padding(.top, 15)
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - Detail Card Row

private struct DetailCardRow: View {
    let icon: String
    let title: String
    let value: String
    let showDivider: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundStyle(AsuoTheme.teal)
                    .frame(width: 24, height: 24)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(value)
                        .font(.subheadline)
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            if showDivider {
                Divider()
                    .padding(.leading, 52)
            }
        }
    }
}

// MARK: - Score Row

struct ScoreRow: View {
    let label: String
    let score: Double
    let max: Double
    let weight: String

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text(label)
                    .font(.caption)
                Spacer()
                Text(weight)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Text(String(format: "%.1f", score))
                    .font(.system(.caption, design: .monospaced))
                    .fontWeight(.semibold)
                    .foregroundStyle(scoreColor)
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemFill))
                    Capsule()
                        .fill(scoreColor)
                        .frame(width: geo.size.width * CGFloat(score / max))
                }
            }
            .frame(height: 16)
        }
    }

    private var scoreColor: Color {
        if score >= 4.0 { return AsuoTheme.dangerRed }
        if score >= 2.5 { return AsuoTheme.cautionYellow }
        return AsuoTheme.safeGreen
    }
}
