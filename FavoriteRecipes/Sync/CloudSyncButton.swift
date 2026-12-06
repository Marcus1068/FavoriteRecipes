import SwiftUI

/// The iCloud symbol in the recipes toolbar. Its look follows the sync state; tapping it shows
/// the status card (a popover on iPad and Mac, a sheet on iPhone).
struct CloudSyncButton: View {
    @Environment(CloudSyncMonitor.self) private var monitor
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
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
        .help(Text(state.title))
        .popover(isPresented: $isShowingStatus) {
            // The size is only for the popover. On iPhone the popover becomes a sheet, where a
            // minimum height taller than the detent pushes the title and Done button off the top.
            let isPopover = horizontalSizeClass == .regular
            CloudSyncStatusView()
                .frame(minWidth: isPopover ? 380 : nil,
                       idealWidth: isPopover ? 400 : nil,
                       minHeight: isPopover ? 560 : nil)
                .presentationDetents([.medium, .large])
        }
    }
}
