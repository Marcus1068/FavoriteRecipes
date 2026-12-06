import SwiftUI

/// One preparation step at a time in large type, with previous/next buttons.
struct CookingStepsView: View {
    @Bindable var model: CookingModel
    /// Called when the cook taps "Done Cooking" on the last step.
    var onFinish: () -> Void = {}

    var body: some View {
        if model.steps.isEmpty {
            ContentUnavailableView {
                Label(.noStepsTitle, systemImage: "list.number")
            } description: {
                Text(.noStepsMessage)
            }
        } else {
            VStack {
                CookingStepAnimation(step: model.steps[model.currentStep])
                    .id(model.currentStep)
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))

                TabView(selection: $model.currentStep) {
                    ForEach(model.steps.indices, id: \.self) { index in
                        ScrollView {
                            Text(model.steps[index])
                                .font(.title)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                        }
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

                CookingStepButtons(model: model)
                    .padding()
            }
            .animation(.smooth, value: model.currentStep)
            .sensoryFeedback(.selection, trigger: model.currentStep)
        }
    }
}
