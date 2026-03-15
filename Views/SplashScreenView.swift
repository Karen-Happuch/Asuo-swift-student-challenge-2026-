import SwiftUI

struct SplashScreenView: View {
    let onEnter: () -> Void

    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var buttonOpacity: Double = 0
    @State private var buttonScale: CGFloat = 0.8
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // Background
            AsuoTheme.splashGradient
                .ignoresSafeArea()

            // Rain
            RainAnimationView(intensity: .moderate)
                .ignoresSafeArea()
                .opacity(0.6)

            // Content
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 120)

                // Title
                VStack(spacing: 12) {
                    Text("Asuo")
                        .font(AsuoTheme.appTitle)
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)

                    Text("Navigating Floods. Saving Lives.")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundStyle(Color(red: 0.0, green: 0.65, blue: 0.72))
                }
                .opacity(titleOpacity)

                Spacer()

                // Stats
                HStack(spacing: 30) {
                    StatBubble(number: "154", label: "Lives Lost\nJune 3, 2015")
                    StatBubble(number: "3K+", label: "Lives Lost in\nFloods in Ghana")
                    StatBubble(number: "6K", label: "Annual Global\nLives Lost in Floods")
                }
                .opacity(subtitleOpacity)
                .padding(.horizontal)
                .padding(.bottom, 24)

                // Enter button
                GeometryReader { geo in
                    let buttonWidth = geo.size.width * 0.65
                    Button(action: {
                        HapticManager.lightTap()
                        onEnter()
                    }) {
                        Text("Begin")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(width: buttonWidth)
                            .padding(.vertical, 18)
                            .background(
                                ZStack {
                                    Capsule()
                                        .fill(Color(red: 0.0, green: 0.45, blue: 0.50))
                                    Capsule()
                                        .stroke(
                                            LinearGradient(
                                                colors: [
                                                    .white.opacity(0.5),
                                                    .white.opacity(0.15),
                                                    .white.opacity(0.08)
                                                ],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            ),
                                            lineWidth: 1.5
                                        )
                                }
                            )
                    }
                    .accessibilityLabel("Begin")
                    .accessibilityHint("Start the flood simulation")
                    .scaleEffect(buttonScale)
                    .opacity(buttonOpacity)
                    .frame(maxWidth: .infinity)
                    .position(x: geo.size.width / 2, y: geo.size.height - 28)
                }
                .frame(height: 80)
            }
        }
        .onAppear {
            if reduceMotion {
                // No animation
                titleOpacity = 1.0
                subtitleOpacity = 1.0
                buttonOpacity = 1.0
                buttonScale = 1.0
            } else {
                withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
                    titleOpacity = 1.0
                }
                withAnimation(.easeOut(duration: 1.0).delay(0.8)) {
                    subtitleOpacity = 1.0
                }
                withAnimation(.easeOut(duration: 0.8).delay(1.4)) {
                    buttonOpacity = 1.0
                    buttonScale = 1.0
                }
                // Pulse
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true).delay(2.2)) {
                    buttonScale = 1.04
                }
            }
        }
    }
}

// MARK: - Stat Bubble

struct StatBubble: View {
    let number: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(number)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(number), \(label.replacingOccurrences(of: "\n", with: " "))")
    }
}
