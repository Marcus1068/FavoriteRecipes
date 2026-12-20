import Foundation

/// A recipe as the widgets know it. This file is part of both the app and the widget extension.
nonisolated struct WidgetRecipe: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var title: String
    /// The category's emoji, such as "🥦".
    var emoji: String
    /// The size of the recipe's photo, to notice a new photo; `nil` without a photo.
    var imageSize: Int?

    var hasImage: Bool { imageSize != nil }
}
