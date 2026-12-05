import GameController
import SwiftUI
import UIKit

// MARK: - UIView subclass

/// A clear, non-interactive UIView that holds first-responder status and
/// routes left/right arrow key presses to SwiftUI callbacks.
///
/// Why UIViewRepresentable / pressesBegan instead of SwiftUI onKeyPress or
/// keyboardShortcut:
///
/// • onKeyPress requires the view to hold UIKit first-responder focus.
///   GeometryReader (the root of CarouselView) cannot become first responder,
///   so events never arrive regardless of @FocusState configuration.
///
/// • keyboardShortcut(.leftArrow, modifiers:[]) creates a UIKeyCommand that
///   in theory doesn't need focus, but SwiftUI collapses zero-sized host views
///   on Mac Catalyst and strips them from the effective responder chain.
///
/// pressesBegan is the lowest-level UIKit mechanism — reliable on both
/// Mac Catalyst and iPad with a hardware keyboard.
final class ArrowKeyView: UIView {
    var onLeft: (() -> Void)?
    var onRight: (() -> Void)?
    /// False while a text field (e.g. search) should keep keyboard focus.
    var isEnabled = true

    override var canBecomeFirstResponder: Bool { true }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        requestFocusIfAppropriate()
    }

    /// Whether arrow keys can be pressed at all: always on the Mac, on iPhone and iPad only
    /// with a hardware keyboard attached.
    private static var hasHardwareKeyboard: Bool {
        #if targetEnvironment(macCatalyst)
        true
        #else
        GCKeyboard.coalesced != nil
        #endif
    }

    /// Takes first-responder status unless that would steal it from something
    /// the user is typing into: a focused search field or a presented sheet.
    ///
    /// Without a hardware keyboard it stays out of the way: holding first-responder status there
    /// brought up the on-screen keyboard whenever a menu opened.
    func requestFocusIfAppropriate() {
        guard isEnabled, Self.hasHardwareKeyboard, !isFirstResponder, let window,
              window.rootViewController?.presentedViewController == nil
        else { return }
        // Defer to the next run-loop turn so SwiftUI's layout pass finishes first.
        Task { @MainActor [weak self] in
            self?.becomeFirstResponder()
        }
    }

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        var handled = false
        for press in presses {
            switch press.key?.keyCode {
            case .keyboardLeftArrow:
                onLeft?()
                handled = true
            case .keyboardRightArrow:
                onRight?()
                handled = true
            default:
                break
            }
        }
        if !handled {
            super.pressesBegan(presses, with: event)
        }
    }
}

// MARK: - SwiftUI wrapper

/// Drop into any view hierarchy. The view is transparent and non-interactive
/// by pointer/touch. It acquires and re-acquires UIKit first-responder status
/// automatically.
///
/// Place it as an .overlay on the content area that should respond to arrows.
/// updateUIView is called on every SwiftUI state change (e.g. sheet dismiss),
/// which is where we re-acquire first responder after a modal closes.
struct KeyboardNavigationHandler: UIViewRepresentable {
    /// Set to false while a text field should keep keyboard focus.
    var isEnabled = true
    let onLeft: () -> Void
    let onRight: () -> Void

    func makeUIView(context: Context) -> ArrowKeyView {
        let view = ArrowKeyView()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = false // pass touches through
        view.onLeft = onLeft
        view.onRight = onRight
        return view
    }

    func updateUIView(_ uiView: ArrowKeyView, context: Context) {
        // Always refresh closures so they capture the latest state values.
        uiView.onLeft = onLeft
        uiView.onRight = onRight

        uiView.isEnabled = isEnabled
        if !isEnabled, uiView.isFirstResponder {
            uiView.resignFirstResponder()
        }

        // Re-acquire first responder after state transitions (e.g. sheet
        // dismiss sets newRecipe = nil → SwiftUI re-renders → updateUIView).
        uiView.requestFocusIfAppropriate()
    }
}
