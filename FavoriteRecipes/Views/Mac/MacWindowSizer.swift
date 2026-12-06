#if targetEnvironment(macCatalyst)
import SwiftUI
import UIKit

/// Gives the window it is placed in its size: fixed for Settings and About, resizable from a
/// minimum for recipe and cooking windows.
///
/// SwiftUI on Mac Catalyst has no window size modifiers, so this reaches the window scene
/// through a plain UIKit view once the view is in a window.
struct MacWindowSizer: UIViewRepresentable {
    let size: CGSize
    var minimumSize: CGSize?

    func makeUIView(context: Context) -> SizingView {
        SizingView(size: size, minimumSize: minimumSize)
    }

    func updateUIView(_ uiView: SizingView, context: Context) {}

    final class SizingView: UIView {
        private let size: CGSize
        private let minimumSize: CGSize?

        init(size: CGSize, minimumSize: CGSize?) {
            self.size = size
            self.minimumSize = minimumSize
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }

        required init?(coder: NSCoder) { nil }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let scene = window?.windowScene else { return }
            MacWindowManager.configureAuxiliary(scene, size: size, minimumSize: minimumSize)
        }
    }
}
#endif
