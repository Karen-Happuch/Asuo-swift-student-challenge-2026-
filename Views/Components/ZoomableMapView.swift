import SwiftUI

// MARK: - Zoomable Map

struct ZoomableMapView<Overlay: View>: View {
    var overlay: Overlay

    // Camera control
    var cameraLocked: Bool
    var cameraScale: CGFloat
    var cameraOffset: CGSize

    // Initial offset
    var initialOffset: CGSize

    // Gesture state
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    @State private var didApplyInitialOffset = false

    init(
        cameraLocked: Bool = false,
        cameraScale: CGFloat = 1.0,
        cameraOffset: CGSize = .zero,
        initialOffset: CGSize = .zero,
        @ViewBuilder overlay: () -> Overlay
    ) {
        self.overlay = overlay()
        self.cameraLocked = cameraLocked
        self.cameraScale = cameraScale
        self.cameraOffset = cameraOffset
        self.initialOffset = initialOffset
    }

    // Limits
    private let minScale: CGFloat = 1.0
    private let maxScale: CGFloat = 5.0

    // Active values
    private var activeScale: CGFloat { cameraLocked ? cameraScale : scale }
    private var activeOffset: CGSize { cameraLocked ? cameraOffset : offset }

    var body: some View {
        GeometryReader { geo in
            // Background
            Color(red: 0.68, green: 0.82, blue: 0.90)

            ZStack {
                // Map image
                Image("AccraMap")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()

                // Overlay
                overlay
                    .frame(width: geo.size.width, height: geo.size.height)
            }
            .scaleEffect(activeScale)
            .offset(activeOffset)
            .gesture(cameraLocked ? nil : magnifyGesture())
            .simultaneousGesture(cameraLocked ? nil : dragGesture(viewSize: geo.size))
            .onTapGesture(count: 2) {
                if !cameraLocked {
                    withAnimation(.spring(response: 0.3)) {
                        if scale > 1.5 {
                            scale = 1.0
                            lastScale = 1.0
                            offset = .zero
                            lastOffset = .zero
                        } else {
                            scale = 2.5
                            lastScale = 2.5
                        }
                    }
                }
            }
            .animation(cameraLocked ? .easeInOut(duration: 0.3) : nil, value: cameraScale)
            .animation(cameraLocked ? .easeInOut(duration: 0.3) : nil, value: cameraOffset.width)
            .onAppear {
                if !didApplyInitialOffset && initialOffset != .zero {
                    didApplyInitialOffset = true
                    offset = initialOffset
                    lastOffset = initialOffset
                }
            }
        }
    }

    // MARK: - Gestures

    private func magnifyGesture() -> some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let newScale = lastScale * value.magnification
                scale = min(max(newScale, minScale), maxScale)
            }
            .onEnded { _ in
                lastScale = scale
                if scale < minScale {
                    withAnimation(.spring(response: 0.3)) {
                        scale = minScale
                        lastScale = minScale
                        offset = .zero
                        lastOffset = .zero
                    }
                }
            }
    }

    private func dragGesture(viewSize: CGSize) -> some Gesture {
        DragGesture()
            .onChanged { value in
                let newOffset = CGSize(
                    width: lastOffset.width + value.translation.width,
                    height: lastOffset.height + value.translation.height
                )
                // Pan limits
                let basePan: CGFloat = 0.0
                let maxX = viewSize.width * (max(scale - 1, 0) / 2 + basePan)
                let maxY = viewSize.height * (max(scale - 1, 0) / 2 + basePan)
                offset = CGSize(
                    width: min(max(newOffset.width, -maxX), maxX),
                    height: min(max(newOffset.height, -maxY), maxY)
                )
            }
            .onEnded { _ in
                lastOffset = offset
            }
    }

}

// MARK: - Camera Helpers

enum MapCameraUtils {
    /// Offset to center a normalized point at the given scale
    static func offsetToCenter(point: CGPoint, viewSize: CGSize, scale: CGFloat) -> CGSize {
        let px = point.x * viewSize.width
        let py = point.y * viewSize.height
        let centerX = viewSize.width / 2
        let centerY = viewSize.height / 2
        return CGSize(
            width: (centerX - px) * scale,
            height: (centerY - py) * scale
        )
    }
}
