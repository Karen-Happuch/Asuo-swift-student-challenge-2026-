import SwiftUI

enum AsuoTheme {
    // MARK: - Primary Palette
    static let deepOcean = Color(red: 0.05, green: 0.15, blue: 0.35)
    static let teal = Color(red: 0.0, green: 0.60, blue: 0.65)
    static let aqua = Color(red: 0.3, green: 0.75, blue: 0.85)
    static let stormGray = Color(red: 0.35, green: 0.40, blue: 0.45)
    static let darkSurface = Color(red: 0.10, green: 0.12, blue: 0.18)

    // MARK: - Risk Colors
    static let dangerRed = Color(red: 0.85, green: 0.15, blue: 0.15)
    static let cautionYellow = Color(red: 0.95, green: 0.75, blue: 0.10)
    static let safeGreen = Color(red: 0.15, green: 0.70, blue: 0.30)

    // MARK: - Semantic Colors
    static let warningBanner = Color(red: 0.90, green: 0.30, blue: 0.15)
    static let shelterBlue = Color(red: 0.20, green: 0.50, blue: 0.90)
    static let riverBlue = Color(red: 0.25, green: 0.55, blue: 0.85)
    static let roadGray = Color(red: 0.55, green: 0.55, blue: 0.55)
    static let oceanBlue = Color(red: 0.15, green: 0.35, blue: 0.60)

    // MARK: - Gradients
    static let backgroundGradient = LinearGradient(
        colors: [deepOcean, Color(red: 0.08, green: 0.22, blue: 0.45)],
        startPoint: .top,
        endPoint: .bottom
    )

    static let splashGradient = LinearGradient(
        colors: [
            Color(red: 0.03, green: 0.08, blue: 0.20),
            Color(red: 0.05, green: 0.15, blue: 0.35),
            Color(red: 0.08, green: 0.22, blue: 0.45)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    // MARK: - Typography (HIG-compliant semantic styles)
    // Uses system text styles for Dynamic Type support
    static let appTitle: Font = .system(.largeTitle, design: .rounded, weight: .bold)
    static let screenTitle: Font = .system(.title, design: .rounded, weight: .bold)
    static let sectionHeader: Font = .system(.title3, design: .rounded, weight: .semibold)
    static let bodyText: Font = .body
    static let captionText: Font = .footnote
    static let badgeText: Font = .system(.caption2, design: .monospaced, weight: .bold)

    // MARK: - Spacing
    static let cardPadding: CGFloat = 16
    static let sectionSpacing: CGFloat = 20
    static let cornerRadius: CGFloat = 16
    static let smallCornerRadius: CGFloat = 8
}
