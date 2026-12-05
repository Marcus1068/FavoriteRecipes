import SwiftUI

/// The iCloud symbol in the recipes toolbar. Its look follows the sync state; tapping it shows
/// the status card (a popover on iPad and Mac, a sheet on iPhone).
struct CloudSyncButton: View {
    @Environment(CloudSyncMonitor.self) private var monitor
    @State private var isShowingStatus = false

    var body: some View {
        let state = monitor.state
        Button {
            isShowingStatus = true
        } label: {
            Label {
                Text(state.title)
            } icon: {
                Image(systemName: state.systemImage)
                    .symbolEffect(.pulse, isActive: state == .syncing)
                    .foregroundStyle(state == .problem ? AnyShapeStyle(.orange) : AnyShapeStyle(.primary))
            }
        }
        .accessibilityLabel(Text(.iCloudSync))
        .accessibilityValue(Text(state.title))
        .accessibilityIdentifier("cloudSyncButton")
        .popover(isPresented: $isShowingStatus) {
            CloudSyncStatusView()
                .frame(minWidth: 380, idealWidth: 400, minHeight: 560)
                .presentationDetents([.medium, .large])
        }
    }
}
