import SwiftUI

/// Servings and times of a recipe file, if it has any.
struct RecipeFileFacts: View {
    let file: RecipeFile

    var body: some View {
        if file.servings != nil || file.prepMinutes != nil || file.cookMinutes != nil {
            Section {
                if let servings = file.servings {
                    LabeledContent(.servings) {
                        Text(servings, format: .number)
                    }
                }
                if let prep = file.prepMinutes {
                    LabeledContent(.prepTime) {
                        Text(Self.duration(prep))
                    }
                }
                if let cook = file.cookMinutes {
                    LabeledContent(.cookTime) {
                        Text(Self.duration(cook))
                    }
                }
            }
        }
    }

    private static func duration(_ minutes: Int) -> String {
        Duration.seconds(minutes * 60).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }
}
