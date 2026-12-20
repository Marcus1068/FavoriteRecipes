import SwiftUI

/// The recipe's photo, darkened at the bottom so the title stays readable; without a photo,
/// the category's emoji on a soft colour.
struct RecipeOfTheDayBackground: View {
    let image: UIImage?
    let emoji: String

    var body: some View {
        if let image {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .overlay {
                    LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                }
        } else {
            ZStack {
                LinearGradient(colors: [.orange, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
                Text(verbatim: emoji)
                    .font(.largeTitle)
                    .opacity(0.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding()
                    .accessibilityHidden(true)
            }
        }
    }
}
