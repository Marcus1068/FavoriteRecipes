import SwiftUI

/// The website, support and source code links in the About tab.
struct AboutLinkList: View {
    let links: AboutLinks

    var body: some View {
        VStack(spacing: 12) {
            if let website = links.website {
                Link(destination: website) {
                    Label(.aboutWebsite, systemImage: "globe")
                }
            }
            if let support = links.support {
                Link(destination: support) {
                    Label(.aboutSupport, systemImage: "questionmark.circle")
                }
            }
            if let sourceCode = links.sourceCode {
                Link(destination: sourceCode) {
                    Label(.aboutSourceCode, systemImage: "chevron.left.forwardslash.chevron.right")
                }
            }
        }
        .buttonStyle(.bordered)
    }
}
