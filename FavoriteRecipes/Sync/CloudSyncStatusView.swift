import SwiftUI

/// The iCloud status card: account, recipe sync with its last transfers and problem, and the shopping list.
struct CloudSyncStatusView: View {
    @Environment(CloudSyncMonitor.self) private var monitor
    @Environment(ShoppingStore.self) private var shoppingStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        let state = monitor.state
        NavigationStack {
            Form {
                Section {
                    Label {
                        Text(state.title)
                            .font(.headline)
                    } icon: {
                        Image(systemName: state.systemImage)
                            .foregroundStyle(state == .problem ? .orange : .accentColor)
                    }
                    .accessibilityIdentifier("cloudSyncState")
                }

                Section {
                    LabeledContent {
                        Text(monitor.account.title)
                    } label: {
                        Text(.syncAccount)
                    }
                    if monitor.account == .noAccount {
                        Button(.syncOpenSettings, systemImage: "gear", action: openSettings)
                    }
                }

                Section {
                    LabeledContent {
                        Text(monitor.isCloudBacked ? .syncWithICloud : .syncLocalOnly)
                    } label: {
                        Text(.recipes)
                    }
                    if monitor.isCloudBacked {
                        CloudSyncDateRow(title: .syncLastReceived, date: monitor.lastReceived)
                        CloudSyncDateRow(title: .syncLastSent, date: monitor.lastSent)
                    }
                    if let problem = monitor.problem {
                        Label {
                            Text(problem.message)
                        } icon: {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                        }
                    }
                } footer: {
                    if !monitor.isCloudBacked {
                        Text(.syncLocalOnlyExplanation)
                    } else if monitor.account == .noAccount {
                        Text(.syncProblemNotSignedIn)
                    }
                }

                Section {
                    LabeledContent {
                        Text(shoppingStore.syncsWithCloud ? .syncWithICloud : .syncLocalOnly)
                    } label: {
                        Text(.shoppingListTitle)
                    }
                    if shoppingStore.syncsWithCloud {
                        CloudSyncDateRow(title: .syncLastReceived, date: shoppingStore.lastReceivedFromCloud)
                    }
                }
            }
            .navigationTitle(Text(.iCloudSync))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(.done) { dismiss() }
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        openURL(url)
    }
}
