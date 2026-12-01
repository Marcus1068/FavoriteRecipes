import SwiftUI

extension Color.Resolved {
    /// Relative luminance as defined by WCAG 2, from 0 (black) to 1 (white).
    /// Uses the linear sRGB components, clamped because SwiftUI colours may use an extended range.
    var relativeLuminance: Double {
        func clamped(_ channel: Float) -> Double { Double(min(max(channel, 0), 1)) }
        return 0.2126 * clamped(linearRed) + 0.7152 * clamped(linearGreen) + 0.0722 * clamped(linearBlue)
    }

    /// The WCAG contrast ratio between two colours, from 1 (none) to 21 (black on white).
    func contrastRatio(to other: Color.Resolved) -> Double {
        let lighter = max(relativeLuminance, other.relativeLuminance)
        let darker = min(relativeLuminance, other.relativeLuminance)
        return (lighter + 0.05) / (darker + 0.05)
    }

    /// Whether text on this background should be white rather than black.
    /// White is kept while it reaches `minimumRatio` (WCAG asks 4.5 : 1 for normal text and 3 : 1 for large
    /// or bold text); otherwise the colour with the higher contrast wins.
    func prefersWhiteText(minimumRatio: Double = 4.5) -> Bool {
        let white = Color.Resolved(red: 1, green: 1, blue: 1)
        let black = Color.Resolved(red: 0, green: 0, blue: 0)
        let whiteRatio = contrastRatio(to: white)
        return whiteRatio >= minimumRatio || whiteRatio >= contrastRatio(to: black)
    }
}
