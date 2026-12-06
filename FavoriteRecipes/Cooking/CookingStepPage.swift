import SwiftUI

/// One page in cooking mode: the step's text and, in the space left below it, its animation.
struct CookingStepPage: View {
    let step: String

    @State private var pageHeight: CGFloat = 0
    @State private var textHeight: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text(step)
                    .font(.title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { textHeight = $0 }

                CookingStepAnimation(step: step, availableHeight: pageHeight - textHeight)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { pageHeight = $0 }
    }
}
