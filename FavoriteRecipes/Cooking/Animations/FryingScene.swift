import SwiftUI

/// A pan rocks over a flame while drops of fat sizzle above it.
struct FryingScene: View {
    let size: CGFloat
    let isAnimating: Bool

    private static let sizzleSpots: [Double] = [-0.3, -0.2, -0.1, 0.0]

    var body: some View {
        TimelineView(.animation(paused: !isAnimating)) { context in
            let time = AnimationClock.time(context.date, isAnimating: isAnimating)

            ZStack {
                Image(systemName: "flame.fill")
                    .font(.system(size: size * 0.22))
                    .foregroundStyle(.orange.gradient)
                    .scaleEffect(1 + 0.1 * sin(time * 10), anchor: .bottom)
                    .offset(x: -size * 0.09, y: size * 0.45)

                ForEach(Self.sizzleSpots.indices, id: \.self) { index in
                    let hop = abs(sin(time * 7 + Double(index) * 1.7))
                    Circle()
                        .fill(index.isMultiple(of: 2) ? Color.yellow : Color.orange)
                        .frame(width: size * 0.035, height: size * 0.035)
                        .offset(x: Self.sizzleSpots[index] * size, y: -size * 0.02 - hop * size * 0.14)
                        .opacity(0.4 + 0.6 * hop)
                }

                Image(systemName: "frying.pan.fill")
                    .font(.system(size: size * 0.6))
                    .foregroundStyle(.gray)
                    .rotationEffect(.degrees(sin(time * 6) * 3), anchor: .trailing)
                    .offset(y: size * 0.12)
            }
            .frame(width: size * 1.4, height: size)
        }
    }
}
