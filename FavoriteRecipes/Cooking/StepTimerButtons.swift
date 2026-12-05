import SwiftUI

/// "Start 10 min timer" buttons for the durations mentioned in the current step.
struct StepTimerButtons: View {
    let step: String
    let recipeName: String

    @Environment(TimerCenter.self) private var timerCenter

    var body: some View {
        let suggestions = StepTimerParser.suggestions(in: step)
        if !suggestions.isEmpty {
            FlowLayout {
                ForEach(suggestions) { suggestion in
                    let length = Duration.seconds(suggestion.seconds)
                        .formatted(.units(allowed: [.hours, .minutes, .seconds], width: .abbreviated))
                    let title = "\(recipeName) · \(length)"
                    let isRunning = timerCenter.runningTimer(titled: title) != nil
                    Button(length, systemImage: isRunning ? "timer.circle.fill" : "timer") {
                        timerCenter.start(seconds: suggestion.seconds, title: title)
                    }
                    .disabled(isRunning)
                    .accessibilityValue(isRunning ? Text(.timerRunning) : Text(verbatim: ""))
                    .labelStyle(.titleAndIcon)
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .controlSize(.large)
                    .accessibilityLabel(Text(.startTimerLabel(length)))
                    .accessibilityIdentifier("startTimerButton")
                }
            }
            .padding(.horizontal)
        }
    }
}
