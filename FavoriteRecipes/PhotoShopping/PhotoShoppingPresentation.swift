import PhotosUI
import SwiftUI

extension View {
    /// Presents the camera and the review sheet for adding foods from a photo.
    func photoShopping(_ flow: PhotoShoppingFlow, recognizer: (any GroceryRecognizing)?) -> some View {
        modifier(PhotoShoppingPresentation(flow: flow, recognizer: recognizer))
    }
}

private struct PhotoShoppingPresentation: ViewModifier {
    @Bindable var flow: PhotoShoppingFlow
    let recognizer: (any GroceryRecognizing)?

    func body(content: Content) -> some View {
        content
            .photosPicker(isPresented: $flow.isChoosingPhoto, selection: $flow.photoItem, matching: .images)
            .onChange(of: flow.photoItem) { _, item in
                Task { await flow.load(item) }
            }
            #if !targetEnvironment(macCatalyst)
            .fullScreenCover(isPresented: $flow.isTakingPhoto, onDismiss: flow.cameraClosed) {
                CameraPickerView(allowsEditing: false, onCapture: flow.captured)
            }
            #endif
            .sheet(item: $flow.photo) { photo in
                if let recognizer {
                    PhotoShoppingSheet(imageData: photo.data, recognizer: recognizer)
                }
            }
            .alert(Text(.couldNotLoadPhoto), isPresented: $flow.loadFailed) {
                Button(.ok) {}
            }
    }
}
