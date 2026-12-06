import SwiftUI

extension View {
    /// On the Mac, shows the tabs as a sidebar, the way Mac apps navigate.
    /// iPhone and iPad keep the tab bar.
    func macSidebar() -> some View {
        #if targetEnvironment(macCatalyst)
        tabViewStyle(.sidebarAdaptable)
        #else
        self
        #endif
    }
}
