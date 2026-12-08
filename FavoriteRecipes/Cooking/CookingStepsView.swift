import SwiftUI

/// One preparation step at a time in large type, with previous/next buttons.
struct CookingStepsView: View {
    @Bindable var model: CookingModel
    let speech: CookingSpeech
    /// Called when the cook taps "Done Cooking" on the last step.
    var onFinish: () -> Void = {}
    /// Closes the Mac cooking window from the last step; `nil` outside such a window.
    var onClose: (() -> Void)?

    var body: some View {
        if model.steps.isEmpty {
            ContentUnavailableView {
                Label(.noStepsTitle, systemImage: "list.number")
            } description: {
                Text(.noStepsMessage)
            }
        } else {
            VStack {
                TabView(selection: $model.currentStep) {
                    ForEach(model.steps.indices, id: \.self) { index in
                        CookingStepPage(step: model.steps[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                StepTimerButtons(step: model.steps[model.currentStep], recipeName: model.recipeName)

                Text(.stepProgress(model.currentStep + 1, model.steps.count))
                    .font(.headline)
                    .foregroundStyle(.secondary)

                if model.isLastStep {
                    Button(.finishCooking, systemImage: "checkmark.circle.fill", action: onFinish)
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                }

                CookingStepButtons(model: model, speech: speech, onClose: onClose)
                    .padding()
            }
            .sensoryFeedback(.selection, trigger: model.currentStep)
        }
    }
}
