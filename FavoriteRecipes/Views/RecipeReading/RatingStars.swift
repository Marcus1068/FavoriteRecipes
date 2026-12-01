import SwiftUI

/// Read-only star rating, e.g. ★★★★☆ for 4 of 5.
struct RatingStars: View {
    let rating: Int

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .foregroundStyle(star <= rating ? .yellow : .secondary)
            }
        }
        .font(.subheadline)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(.rating))
        .accessibilityValue(Text(.ratingValue(rating)))
    }
}
