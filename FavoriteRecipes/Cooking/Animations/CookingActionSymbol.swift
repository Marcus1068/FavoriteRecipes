import SwiftUI

/// An animated symbol for the actions without their own scene, such as whisking or resting.
struct CookingActionSymbol: View {
    let action: CookingAction
    let size: CGFloat
    let isAnimating: Bool

    var body: some View {
        let image = Image(systemName: systemImage)
            .font(.system(size: size * 0.5))
            .foregroundStyle(color.gradient)

        Group {
            switch action {
            case .whisk, .blend, .rest:
                image.symbolEffect(.rotate, options: .repeat(.continuous), isActive: isAnimating)
            case .knead, .drain, .serve:
                image.symbolEffect(.bounce, options: .repeat(.continuous), isActive: isAnimating)
            default:
                image.symbolEffect(.breathe, options: .repeat(.continuous), isActive: isAnimating)
            }
        }
        .frame(width: size * 1.4, height: size)
    }

    private var systemImage: String {
        switch action {
        case .whisk:  "tornado"
        case .knead:  "hands.and.sparkles.fill"
        case .blend:  "hurricane"
        case .grill:  "flame.fill"
        case .drain:  "water.waves.and.arrow.down"
        case .season: "sparkles"
        case .chill:  "snowflake"
        case .rest:   "hourglass"
        case .serve:  "fork.knife"
        // These have a scene; the symbol is only a fallback.
        case .oven:   "oven.fill"
        case .chop:   "carrot.fill"
        case .boil:   "cooktop.fill"
        case .fry:    "frying.pan.fill"
        case .stir:   "arrow.trianglehead.clockwise"
        }
    }

    private var color: Color {
        switch action {
        case .whisk:         .yellow
        case .knead:         .brown
        case .blend:         .purple
        case .grill, .fry:   .red
        case .drain:         .blue
        case .season:        .orange
        case .chill:         .cyan
        case .rest:          .indigo
        case .serve:         .green
        case .oven, .chop:   .orange
        case .boil, .stir:   .teal
        }
    }
}
