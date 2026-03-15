import SwiftUI

struct CountdownBanner: View {
    let minutes: Int
    let phase: FloodPhase

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: phase.icon)
                .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text(phase.label)
                    .font(.headline)
                if phase == .clear {
                    Text("Rain in \(minutes) min")
                        .font(.subheadline)
                        .opacity(0.9)
                } else {
                    Text(phase.description)
                        .font(.subheadline)
                        .opacity(0.9)
                }
            }

            Spacer()
        }
        .foregroundStyle(.white)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: AsuoTheme.cornerRadius)
                .fill(phase.color.gradient)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Current status: \(phase.label). \(phase.description)")
    }
}
