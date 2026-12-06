import SwiftUI

extension View {
    /// For Mac screenshots: opens the Settings or About window on launch when
    /// `-ui-showcase-screen settings|about` asks for it.
    func showcaseMacWindow() -> some View {
        #if targetEnvironment(macCatalyst)
        modifier(ShowcaseMacWindowOpener())
        #else
        self
        #endif
    }
}

#if targetEnvironment(macCatalyst)
private struct ShowcaseMacWindowOpener: ViewModifier {
    @Environment(\.openWindow) private var openWindow

    func body(content: Content) -> some View {
        content.task {
            switch ShowcaseData.screen {
            case .settings: openWindow(value: MacWindow.settings)
            case .about:    openWindow(value: MacWindow.about)
            default:        break
            }
        }
    }
}
#endif
