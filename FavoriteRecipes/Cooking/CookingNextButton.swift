import SwiftUI

/// The Next button of cooking mode. On the last step of a Mac cooking window, which has no step
/// to go on to, it becomes a Close button in the same place, so the window can be left from there.
struct CookingNextButton: View {
    let model: CookingModel
    /// Closes the cooking window, or `nil` when cooking mode is not in a window of its own.
    let onClose: (() -> Void)?
    let action: () -> Void

    var body: some View {
        if model.isLastStep, let onClose {
            Button(.close, systemImage: "xmark", action: onClose)
                .keyboardShortcut(.cancelAction)
                .accessibilityIdentifier("closeCookingButton")
                .labelStyle(.titleAndIcon)
        } else {
            Button(.nextStep, systemImage: "chevron.right", action: action)
                .keyboardShortcut(.rightArrow, modifiers: [])
                .accessibilityIdentifier("nextStepButton")
                .labelStyle(.titleAndIcon)
                .disabled(model.isLastStep)
        }
    }
}
