import SwiftUI

/// The photo with a progress indicator while the foods are recognized.
struct PhotoShoppingProgress: View {
    let imageData: Data

    var body: some View {
        VStack {
            if let image = UIImage(data: imageData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: 16))
                    .containerRelativeFrame(.vertical) { height, _ in height * 0.5 }
                    .accessibilityHidden(true)
            }
            ProgressView {
                Text(.photoShoppingRecognizing)
            }
            .padding()
        }
        .padding()
    }
}
