import SwiftUI

/// A knife chops a carrot; the cut pieces slide away.
struct ChoppingScene: View {
    let size: CGFloat
    let isAnimating: Bool

    private static let period: TimeInterval = 0.9

    var body: some View {
        TimelineView(.animation(paused: !isAnimating)) { context in
            let time = AnimationClock.time(context.date, isAnimating: isAnimating)
            let lift = Self.lift(at: AnimationClock.cycle(time, period: Self.period))

            ZStack {
                Image(systemName: "carrot.fill")
                    .font(.system(size: size * 0.46))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.orange, .green)
                    .rotationEffect(.degrees(-45))
                    .offset(x: -size * 0.28, y: size * 0.14)

                ForEach(0..<3, id: \.self) { index in
                    let travel = AnimationClock.cycle(time, period: Self.period * 3, offset: Double(index) / 3)
                    RoundedRectangle(cornerRadius: size * 0.015, style: .continuous)
                        .fill(.orange)
                        .frame(width: size * 0.08, height: size * 0.08)
                        .rotationEffect(.degrees(travel * 120))
                        .offset(x: size * 0.02 + travel * size * 0.4, y: size * 0.3)
                        .opacity(1 - travel)
                }

                Knife(size: size)
                    .rotationEffect(.degrees(-8 - lift * 14), anchor: .trailing)
                    .offset(x: size * 0.12, y: -size * 0.02 - lift * size * 0.22)
            }
            .frame(width: size * 1.4, height: size)
        }
    }

    /// How high the knife is: it drops quickly, rests a moment on the board, then rises slowly.
    private static func lift(at cycle: Double) -> Double {
        if cycle < 0.22 { return 1 - cycle / 0.22 }
        if cycle < 0.32 { return 0 }
        let rising = (cycle - 0.32) / 0.68
        return rising * rising * (3 - 2 * rising)
    }
}

/// A chef's knife: a steel blade and a wooden handle.
private struct Knife: View {
    let size: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            KnifeBladeShape()
                .fill(LinearGradient(colors: [.white, .gray], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.42, height: size * 0.13)
            Capsule()
                .fill(.brown)
                .frame(width: size * 0.2, height: size * 0.08)
        }
        .shadow(radius: 1)
    }
}
