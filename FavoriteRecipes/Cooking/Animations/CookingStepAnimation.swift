import SwiftUI

/// The animation below a cooking step's text. It stays away when the setting is off, when the step
/// names no known action, and when space is tight (large text, iPhone in landscape).
/// With Reduce Motion it shows a still picture.
struct CookingStepAnimation: View {
    let step: String

    @AppStorage(CookingAnimationSettings.key) private var isEnabled = CookingAnimationSettings.defaultValue
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 190

    var body: some View {
        if isEnabled, !dynamicTypeSize.isAccessibilitySize, verticalSizeClass != .compact,
           let action = CookingActionClassifier.action(in: step) {
            CookingActionView(
                action: action,
                size: min(size, 250),
                isAnimating: !reduceMotion,
                temperature: action == .oven ? CookingActionClassifier.ovenTemperature(in: step) : nil
            )
            .accessibilityHidden(true)
        }
    }
}
