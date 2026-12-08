import PhotosUI
import SwiftUI

/// The steps before the review sheet: choosing or taking a photo.
@Observable
final class PhotoShoppingFlow {
    var isChoosingPhoto = false
    var photoItem: PhotosPickerItem?
    var isTakingPhoto = false
    /// The photo to review; setting it opens the review sheet.
    var photo: PickedPhoto?
    var loadFailed = false
    /// The camera's photo, kept until the camera has closed so the sheet can open after it.
    private var capturedData: Data?

    func load(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        photoItem = nil
        if let data = try? await item.loadTransferable(type: Data.self), UIImage(data: data) != nil {
            photo = PickedPhoto(data: data)
        } else {
            loadFailed = true
        }
    }

    func captured(_ data: Data) {
        capturedData = data
    }

    func cameraClosed() {
        guard let capturedData else { return }
        photo = PickedPhoto(data: capturedData)
        self.capturedData = nil
    }
}
