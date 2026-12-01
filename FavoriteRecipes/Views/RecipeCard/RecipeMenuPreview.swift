import SwiftUI

/// The small card shown above the long-press menu. Without it, the menu lifts the whole
/// carousel as its preview, which on small screens pushes the last items (Delete) off screen.
struct RecipeMenuPreview: View {
    let recipe: Recipe

    private let width: CGFloat = 280
    private let height: CGFloat = 170

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RecipeCardPhoto(recipe: recipe, width: width, height: height)
            LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom)
            Text(recipe.displayName)
                .font(.headline)
                .foregroundStyle(.white)
                .lineLimit(2)
                .padding()
        }
        .frame(width: width, height: height)
    }
}
