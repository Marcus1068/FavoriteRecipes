import SwiftUI

/// A capsule button for one category in the filter bar.
struct FilterChip: View {
    let title: LocalizedStringResource
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.self) private var environment

    /// White where it reaches 3 : 1 (red, pink, blue, as on system buttons), black on light colours
    /// such as orange, green or mint, where white text is hard to read.
    private var selectedTextColor: Color {
        color.resolve(in: environment).prefersWhiteText(minimumRatio: 3) ? .white : .black
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(icon)
                    .font(.subheadline)
                    .accessibilityHidden(true)
                Text(title).font(.subheadline.weight(.semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? color : Color.secondary.opacity(0.12), in: .capsule)
            .foregroundStyle(isSelected ? selectedTextColor : .primary)
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .hoverEffect(.highlight)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: isSelected)
    }
}
