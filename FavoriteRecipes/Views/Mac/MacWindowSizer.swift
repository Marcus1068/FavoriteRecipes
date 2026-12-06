#if targetEnvironment(macCatalyst)
import SwiftUI
import UIKit

/// Gives the Settings or About window it is placed in a fixed size.
///
/// SwiftUI on Mac Catalyst has no window size modifiers, so this reaches the window scene
/// through a plain UIKit view once the view is in a window.
struct MacWindowSizer: UIViewRepresentable {
    let size: CGSize

    func makeUIView(context: Context) -> SizingView {
        SizingView(size: size)
    }

    func updateUIView(_ uiView: SizingView, context: Context) {}

    final class SizingView: UIView {
        private let size: CGSize

        init(size: CGSize) {
            self.size = size
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }

        required init?(coder: NSCoder) { nil }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let scene = window?.windowScene else { return }
            MacWindowManager.configureAuxiliary(scene, size: size)
        }
    }
}
#endif
