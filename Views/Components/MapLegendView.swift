import SwiftUI

struct MapLegendView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Legend")
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundStyle(Color.black.opacity(0.6))

            LegendItem(color: AsuoTheme.dangerRed, label: "Danger Zone")
            LegendItem(color: AsuoTheme.cautionYellow, label: "Caution Zone")
            LegendItem(color: AsuoTheme.safeGreen, label: "Safe Zone")

            Divider()
                .frame(width: 80)

            HStack(spacing: 4) {
                Image(systemName: "house.fill")
                    .font(.system(size: 8))
                    .foregroundStyle(AsuoTheme.shelterBlue)
                Text("Shelter")
                    .font(.system(size: 9))
                    .foregroundStyle(Color.black)
            }

            HStack(spacing: 4) {
                Image(systemName: "cross.circle.fill")
                    .font(.system(size: 8))
                    .foregroundStyle(AsuoTheme.dangerRed)
                Text("Hospital")
                    .font(.system(size: 9))
                    .foregroundStyle(Color.black)
            }

            HStack(spacing: 4) {
                Circle()
                    .fill(.blue)
                    .frame(width: 8, height: 8)
                Text("Your Location")
                    .font(.system(size: 9))
                    .foregroundStyle(Color.black)
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: AsuoTheme.smallCornerRadius)
                .fill(Color(red: 245/255, green: 245/255, blue: 247/255))
                .shadow(radius: 3)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Map legend: Red is danger zone, yellow is caution, green is safe. Blue markers are shelters, red crosses are hospitals.")
    }
}

struct LegendItem: View {
    let color: Color
    let label: String

    var body: some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color.opacity(0.6))
                .frame(width: 14, height: 10)
                .overlay(
                    RoundedRectangle(cornerRadius: 2)
                        .stroke(color, lineWidth: 0.5)
                )
            Text(label)
                .font(.system(size: 9))
                .foregroundStyle(Color.black)
        }
    }
}
