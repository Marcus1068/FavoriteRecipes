import Foundation

/// How sending the shopping list to Reminders went, and what the alert offers afterwards.
enum RemindersOutcome: Equatable {
    case added
    case denied
    case failed

    /// Sends the items and turns any error into an outcome the view can show.
    static func send(_ items: [String], listName: String, with exporter: any RemindersExporting) async -> Self {
        do {
            try await exporter.add(items: items, listName: listName)
            return .added
        } catch RemindersError.accessDenied {
            return .denied
        } catch {
            return .failed
        }
    }

    var message: LocalizedStringResource {
        switch self {
        case .added:  .remindersAdded
        case .denied: .remindersDenied
        case .failed: .remindersFailed
        }
    }

    /// Only a denied permission can be fixed by the user, in the app's page in Settings.
    var offersSettings: Bool { self == .denied }
}
