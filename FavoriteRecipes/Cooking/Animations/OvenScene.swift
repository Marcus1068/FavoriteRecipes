import SwiftUI

/// An oven glows inside and gives off rising heat, with the step's temperature beside it.
struct OvenScene: View {
    let size: CGFloat
    let isAnimating: Bool
    /// The temperature the step mentions, such as "180 °C".
    let temperature: String?

    var body: some View {
        TimelineView(.animation(paused: !isAnimating)) { context in
            let time = AnimationClock.time(context.date, isAnimating: isAnimating)
            let glow = 0.5 + 0.5 * sin(time * 2.4)

            HStack(alignment: .bottom) {
                ZStack {
                    // Behind the symbol, so it shines through the oven window.
                    Circle()
                        .fill(.orange)
                        .frame(width: size * 0.26, height: size * 0.26)
                        .blur(radius: size * 0.05)
                        .opacity(0.35 + 0.45 * glow)
                        .offset(y: size * 0.1)

                    Image(systemName: "oven.fill")
                        .font(.system(size: size * 0.5))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.gray)
                        .offset(y: size * 0.1)

                    ForEach(0..<2, id: \.self) { index in
                        let rise = AnimationClock.cycle(time, period: 1.8, offset: Double(index) / 2)
                        Image(systemName: "heat.waves")
                            .font(.system(size: size * 0.22))
                            .foregroundStyle(.orange.gradient)
                            .offset(y: -size * 0.2 - rise * size * 0.2)
                            .opacity(sin(rise * .pi))
                    }
                }
                .frame(width: size, height: size)

                if let temperature {
                    Text(verbatim: temperature)
                        .font(.title2.bold())
                        .monospacedDigit()
                        .foregroundStyle(.orange)
                        .fixedSize()
                }
            }
            .frame(height: size)
        }
    }
}
