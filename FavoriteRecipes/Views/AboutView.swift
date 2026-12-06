import SwiftUI

struct AboutView: View {
    @ScaledMetric(relativeTo: .largeTitle) private var iconSize = 84

    private let links = AboutLinks()

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–"
    }

    private var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "–"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    Image(systemName: "fork.knife.circle.fill")
                        .font(.system(size: iconSize))
                        .foregroundStyle(.tint)
                        .symbolRenderingMode(.hierarchical)
                        .accessibilityHidden(true)

                    VStack(spacing: 6) {
                        Text(verbatim: "FavoriteRecipes")
                            .font(.largeTitle.bold())
                        Text(.aboutVersion(version, build))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Text(.aboutDescription)
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 36)

                    AboutLinkList(links: links)

                    // The name is the same in every language.
                    Text(verbatim: "© 2026 Marcus Deuß")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 56)
                .padding(.bottom)
            }
            #if targetEnvironment(macCatalyst)
            .navigationTitle(.aboutAppMenu)
            #else
            .navigationTitle(.about)
            #endif
        }
    }
}

#Preview {
    AboutView()
}
