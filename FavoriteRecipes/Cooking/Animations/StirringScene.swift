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
                Ellipse()
                    .stroke(.white.opacity(0.8), style: StrokeStyle(
                        lineWidth: size * 0.015, lineCap: .round,
                        dash: [size * 0.06, size * 0.05], dashPhase: -time * size * 0.25
                    ))
                    .frame(width: size * 0.38, height: size * 0.07)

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
