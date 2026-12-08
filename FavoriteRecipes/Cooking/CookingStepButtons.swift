import SwiftUI

/// Back, read-aloud and Next buttons for cooking mode. They sit side by side, or stack when the text is too large.
struct CookingStepButtons: View {
    let model: CookingModel
    let speech: CookingSpeech
    /// Closes the Mac cooking window from the last step; `nil` outside such a window.
    var onClose: (() -> Void)?

    var body: some View {
        ViewThatFits {
            HStack {
                Button(.previousStep, systemImage: "chevron.left", action: goBack)
                    .keyboardShortcut(.leftArrow, modifiers: [])
                    .accessibilityIdentifier("previousStepButton")
                    .disabled(model.isFirstStep)
                Spacer()
                CookingSpeakButton(speech: speech, step: currentStep)
                Spacer()
                CookingNextButton(model: model, onClose: onClose, action: goForward)
            }
            VStack {
                CookingNextButton(model: model, onClose: onClose, action: goForward)
                Button(.previousStep, systemImage: "chevron.left", action: goBack)
                    .keyboardShortcut(.leftArrow, modifiers: [])
                    .accessibilityIdentifier("previousStepButton")
                    .labelStyle(.titleAndIcon)
                    .disabled(model.isFirstStep)
                CookingSpeakButton(speech: speech, step: currentStep)
            }
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
    }

    private var currentStep: String {
        model.steps.indices.contains(model.currentStep) ? model.steps[model.currentStep] : ""
    }

    private func goBack() {
        withAnimation { model.previousStep() }
    }

    private func goForward() {
        withAnimation { model.nextStep() }
    }
}
