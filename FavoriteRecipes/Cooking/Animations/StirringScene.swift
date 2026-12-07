import SwiftUI

/// A wooden spoon circles through a bowl, swirling its contents.
struct StirringScene: View {
    let size: CGFloat
    let isAnimating: Bool

    var body: some View {
        TimelineView(.animation(paused: !isAnimating)) { context in
            let time = AnimationClock.time(context.date, isAnimating: isAnimating, still: 1)
            let angle = time * 3

            ZStack {
                // The surface inside the bowl, with a swirl going round.
                Ellipse()
                    .fill(.yellow.opacity(0.8))
                    .frame(width: size * 0.68, height: size * 0.14)
                Swirl(size: size, time: time)

                Spoon(size: size)
                    .rotationEffect(.degrees(18 * cos(angle)))
                    .offset(x: cos(angle) * size * 0.16, y: -size * 0.14 + sin(angle) * size * 0.025)

                // The front of the bowl hides the spoon's bowl under the surface.
                BowlShape()
                    .fill(LinearGradient(colors: [.teal, .teal.opacity(0.6)], startPoint: .top, endPoint: .bottom))
                    .frame(width: size * 0.72, height: size * 0.34)
                    .offset(y: size * 0.17)
            }
            .offset(y: size * 0.04)
            .frame(width: size * 1.4, height: size)
        }
    }
}

/// Short strokes going round on the surface. Moving shapes instead of animating a dashed
/// stroke's phase: on the Mac, a dash phase that changed every frame kept the WindowServer
/// fully busy.
private struct Swirl: View {
    let size: CGFloat
    let time: TimeInterval

    private static let strokeCount = 7

    var body: some View {
        let radiusX = size * 0.19
        let radiusY = size * 0.035
        ZStack {
            ForEach(0..<Self.strokeCount, id: \.self) { index in
                let angle = time * 2 + Double(index) / Double(Self.strokeCount) * 2 * .pi
                // Along the ellipse, so each stroke follows the swirl.
                let tangent = atan2(radiusY * cos(angle), -radiusX * sin(angle))
                Capsule()
                    .fill(.white.opacity(0.8))
                    .frame(width: size * 0.06, height: size * 0.015)
                    .rotationEffect(.radians(tangent))
                    .offset(x: cos(angle) * radiusX, y: sin(angle) * radiusY)
            }
        }
    }
}

/// A wooden spoon standing upright: a long handle with the bowl at the bottom.
private struct Spoon: View {
    let size: CGFloat

    var body: some View {
        VStack(spacing: -size * 0.01) {
            Capsule()
                .fill(.brown)
                .frame(width: size * 0.045, height: size * 0.36)
            Ellipse()
                .fill(.brown)
                .frame(width: size * 0.09, height: size * 0.12)
        }
    }
}
