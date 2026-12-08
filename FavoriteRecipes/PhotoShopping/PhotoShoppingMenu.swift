import SwiftUI

/// The toolbar menu for adding foods from a photo: choose one from the library or take one.
///
/// The menu only sets flags; the pickers are presented by `photoShopping(_:recognizer:)`,
/// because a `PhotosPicker` inside a menu disappears together with the menu.
struct PhotoShoppingMenu: View {
    let flow: PhotoShoppingFlow

    var body: some View {
        Menu {
            Button(.chooseFromLibrary, systemImage: "photo.on.rectangle") {
                flow.isChoosingPhoto = true
            }
            #if !targetEnvironment(macCatalyst)
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button(.takePhoto, systemImage: "camera") {
                    flow.isTakingPhoto = true
                }
            }
            #endif
        } label: {
            Label(.photoShoppingAdd, systemImage: "camera.viewfinder")
        }
        .help(Text(.photoShoppingAdd))
        .accessibilityIdentifier("shopping.photo")
    }
}
