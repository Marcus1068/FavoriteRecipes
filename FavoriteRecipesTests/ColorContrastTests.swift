import SwiftUI
import Testing
@testable import FavoriteRecipes

struct ColorContrastTests {
    private let white = Color.Resolved(red: 1, green: 1, blue: 1)
    private let black = Color.Resolved(red: 0, green: 0, blue: 0)

    @Test func blackOnWhiteHasTheHighestRatio() {
        #expect(abs(black.contrastRatio(to: white) - 21) < 0.01)
        #expect(abs(white.contrastRatio(to: black) - 21) < 0.01)
    }

    @Test func aColourHasNoContrastToItself() {
        let grey = Color.Resolved(red: 0.5, green: 0.5, blue: 0.5)
        #expect(abs(grey.contrastRatio(to: grey) - 1) < 0.001)
    }

    @Test func darkBackgroundsKeepWhiteText() {
        #expect(black.prefersWhiteText())
        #expect(Color.Resolved(red: 0.5, green: 0.05, blue: 0.05).prefersWhiteText())
    }

    @Test func lightBackgroundsGetBlackText() {
        #expect(!white.prefersWhiteText())
        // System orange and mint in light mode.
        #expect(!Color.Resolved(red: 1, green: 0.55, blue: 0.16).prefersWhiteText(minimumRatio: 3))
        #expect(!Color.Resolved(red: 0, green: 0.78, blue: 0.7).prefersWhiteText(minimumRatio: 3))
    }

    @Test func systemBlueKeepsWhiteTextOnlyForLargeText() {
        let blue = Color.Resolved(red: 0, green: 0.533, blue: 1)
        #expect(blue.prefersWhiteText(minimumRatio: 3))
        #expect(!blue.prefersWhiteText())
    }
}
