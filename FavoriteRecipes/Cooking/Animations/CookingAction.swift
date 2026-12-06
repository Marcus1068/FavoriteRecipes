import Foundation

/// What a cooking step is mainly about. Cooking mode shows a small animation for it.
/// The order of the cases breaks ties when two actions start at the same place in a step.
nonisolated enum CookingAction: CaseIterable, Sendable {
    case oven
    case chop
    case boil
    case fry
    case stir
    case whisk
    case knead
    case blend
    case grill
    case drain
    case season
    case chill
    case rest
    case serve

    /// The five actions with their own animated scene; the others animate a symbol.
    var hasScene: Bool {
        switch self {
        case .oven, .chop, .boil, .fry, .stir: true
        default: false
        }
    }
}
