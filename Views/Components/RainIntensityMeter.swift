import SwiftUI

struct RainIntensityMeter: View {
    let intensity: RainIntensity

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Track
                Capsule()
                    .fill(Color.gray.opacity(0.15))

                // Fill
                Capsule()
                    .fill(AsuoTheme.teal)
                    .frame(width: max(geo.size.width * fillPercent, fillPercent > 0 ? 24 : 0))
                    .animation(.easeInOut(duration: 0.8), value: intensity)

                // Labels
                HStack(spacing: 0) {
                    ForEach(RainIntensity.allCases, id: \.rawValue) { level in
                        Text(level.label.prefix(1))
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundStyle(intensity.rawValue >= level.rawValue ? .white : .gray)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .frame(height: 24)
        .accessibilityElement()
        .accessibilityLabel("Rain intensity meter")
        .accessibilityValue("\(intensity.label), level \(intensity.rawValue) of 4")
    }

    private var fillPercent: CGFloat {
        CGFloat(intensity.rawValue) / CGFloat(RainIntensity.allCases.count - 1)
    }

}
