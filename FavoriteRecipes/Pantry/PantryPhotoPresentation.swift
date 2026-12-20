import PhotosUI
import SwiftUI

extension View {
    /// Presents the photo library and the camera for "What Can I Cook?", and hands over the photo.
    func pantryPhoto(_ flow: PhotoShoppingFlow, onPhoto: @escaping (Data) -> Void) -> some View {
        modifier(PantryPhotoPresentation(flow: flow, onPhoto: onPhoto))
    }
}

/// Like the shopping list's photo flow, but the foods go straight into the list of what is at home.
private struct PantryPhotoPresentation: ViewModifier {
    @Bindable var flow: PhotoShoppingFlow
    let onPhoto: (Data) -> Void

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
            .onChange(of: flow.photo?.id) {
                guard let photo = flow.photo else { return }
                flow.photo = nil
                onPhoto(photo.data)
            }
            .alert(Text(.couldNotLoadPhoto), isPresented: $flow.loadFailed) {
                Button(.ok) {}
            }
    }
}
