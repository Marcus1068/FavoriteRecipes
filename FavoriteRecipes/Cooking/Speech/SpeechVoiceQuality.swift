import Foundation

/// How natural a voice sounds. Better voices are downloaded in the system settings.
nonisolated enum SpeechVoiceQuality: Int, Comparable {
    case standard, enhanced, premium

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

    /// Shown after the voice's name; the standard voices need no label.
    var label: LocalizedStringResource? {
        switch self {
        case .standard: nil
        case .enhanced: .speechVoiceQualityEnhanced
        case .premium:  .speechVoiceQualityPremium
        }
    }
}
