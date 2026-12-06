import SwiftUI

/// The content of a Mac Settings or About window, in the window's fixed size.
struct MacWindowContent: View {
    let window: MacWindow

    var body: some View {
        Group {
            switch window {
            case .settings: MacSettingsWindow()
            case .about:    AboutView()
            }
        }
        #if targetEnvironment(macCatalyst)
        .background(MacWindowSizer(size: window.size))
        #endif
    }
}
