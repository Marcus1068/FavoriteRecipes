import SwiftUI

/// Options in the Mac Settings window.
///
/// The window has its own backup model, so its save and open dialogs appear in this window.
/// The menu's backup commands stay with the main window.
struct MacSettingsWindow: View {
    @State private var backup = BackupModel()

    var body: some View {
        OptionsView()
            .environment(backup)
            .backupPresentations(backup, handlesMenuCommands: false)
    }
}
