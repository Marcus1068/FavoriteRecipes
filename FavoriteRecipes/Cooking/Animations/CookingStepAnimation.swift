import SwiftUI

/// The animation below a cooking step's text. It stays away when the setting is off, when the step
/// names no known action, with accessibility text sizes, and when too little room is left below
/// the text (such as on iPhone in landscape). Otherwise it shrinks to fit the room that is left.
/// With Reduce Motion it shows a still picture.
struct CookingStepAnimation: View {
    let step: String
    /// The height left on the page below the step's text.
    let availableHeight: CGFloat

    @AppStorage(CookingAnimationSettings.key) private var isEnabled = CookingAnimationSettings.defaultValue
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 190

    var body: some View {
        if isEnabled, !dynamicTypeSize.isAccessibilitySize,
           let action = CookingActionClassifier.action(in: step),
           let sceneSize = CookingAnimationLayout.sceneSize(preferred: size, availableHeight: availableHeight) {
            CookingActionView(
                action: action,
                size: sceneSize,
                isAnimating: !reduceMotion,
                temperature: action == .oven ? CookingActionClassifier.ovenTemperature(in: step) : nil
            )
            .accessibilityHidden(true)
        }
    }
}
