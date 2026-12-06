import SwiftUI

/// A pot over a flame, with bubbles popping up and steam rising.
struct BoilingScene: View {
    let size: CGFloat
    let isAnimating: Bool

    private static let bubbleSpots: [Double] = [-0.16, -0.05, 0.07, 0.17]

    var body: some View {
        TimelineView(.animation(paused: !isAnimating)) { context in
            let time = AnimationClock.time(context.date, isAnimating: isAnimating)

            ZStack {
                Image(systemName: "flame.fill")
                    .font(.system(size: size * 0.2))
                    .foregroundStyle(.orange.gradient)
                    .scaleEffect(1 + 0.08 * sin(time * 9), anchor: .bottom)
                    .offset(y: size * 0.38)

                // Steam behind the pot.
                ForEach(0..<3, id: \.self) { index in
                    let rise = AnimationClock.cycle(time, period: 2.4, offset: Double(index) / 3)
                    Capsule()
                        .fill(.gray.opacity(0.5))
                        .frame(width: size * 0.07, height: size * 0.16)
                        .blur(radius: size * 0.025)
                        .offset(x: (Double(index) - 1) * size * 0.14 + sin(rise * .pi * 2) * size * 0.03,
                                y: -size * 0.12 - rise * size * 0.3)
                        .opacity(sin(rise * .pi) * 0.9)
                }

                ForEach(Self.bubbleSpots.indices, id: \.self) { index in
                    let rise = AnimationClock.cycle(time, period: 1.1, offset: Double(index) * 0.29)
                    Circle()
                        .stroke(.blue.opacity(0.7), lineWidth: size * 0.012)
                        .frame(width: size * (0.04 + 0.03 * rise), height: size * (0.04 + 0.03 * rise))
                        .offset(x: Self.bubbleSpots[index] * size, y: -size * 0.04 - rise * size * 0.12)
                        .opacity(1 - rise)
                }

                Pot(size: size)
                    .offset(y: size * 0.12)
            }
            .frame(width: size * 1.4, height: size)
        }
    }
}

/// A cooking pot with handles, seen from the front.
private struct Pot: View {
    let size: CGFloat

    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: size * 0.06, style: .continuous)
                .fill(LinearGradient(colors: [.gray, .gray.opacity(0.6)], startPoint: .leading, endPoint: .trailing))
                .frame(width: size * 0.56, height: size * 0.34)
            Capsule()
                .fill(.blue.opacity(0.6))
                .frame(width: size * 0.5, height: size * 0.05)
                .offset(y: -size * 0.02)
            Capsule()
                .fill(.gray)
                .frame(width: size * 0.66, height: size * 0.035)
            HStack {
                Capsule().fill(.gray)
                    .frame(width: size * 0.1, height: size * 0.04)
                Spacer()
                Capsule().fill(.gray)
                    .frame(width: size * 0.1, height: size * 0.04)
            }
            .frame(width: size * 0.76)
            .offset(y: size * 0.06)
        }
    }
}
