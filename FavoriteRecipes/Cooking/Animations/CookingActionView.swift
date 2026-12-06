import SwiftUI

/// The animation for one cooking action: a scene for the main actions, a symbol for the rest.
struct CookingActionView: View {
    let action: CookingAction
    let size: CGFloat
    let isAnimating: Bool
    var temperature: String?

    var body: some View {
        switch action {
        case .chop: ChoppingScene(size: size, isAnimating: isAnimating)
        case .oven: OvenScene(size: size, isAnimating: isAnimating, temperature: temperature)
        case .boil: BoilingScene(size: size, isAnimating: isAnimating)
        case .fry:  FryingScene(size: size, isAnimating: isAnimating)
        case .stir: StirringScene(size: size, isAnimating: isAnimating)
        default:    CookingActionSymbol(action: action, size: size, isAnimating: isAnimating)
        }
    }
}

#Preview {
    ScrollView {
        ForEach(CookingAction.allCases, id: \.self) { action in
            CookingActionView(action: action, size: 120, isAnimating: true, temperature: "180 °C")
        }
    }
}
