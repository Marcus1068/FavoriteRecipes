import Foundation

/// A photo taken or chosen for recognizing foods, as the item of the review sheet.
struct PickedPhoto: Identifiable {
    let id = UUID()
    let data: Data
}
