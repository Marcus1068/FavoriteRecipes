import SwiftUI

/// "Last received" or "Last sent" with a relative time that keeps itself current.
struct CloudSyncDateRow: View {
    let title: LocalizedStringResource
    let date: Date?

    var body: some View {
        LabeledContent {
            if let date {
                TimelineView(.periodic(from: .now, by: 30)) { _ in
                    Text(date, format: .relative(presentation: .named))
                }
            } else {
                Text(.syncNotYet)
            }
        } label: {
            Text(title)
        }
    }
}
