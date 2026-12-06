import Foundation

/// Helpers for looping scene animations driven by a `TimelineView`.
enum AnimationClock {
    /// Seconds since a fixed date, or a fixed moment when the scene stands still
    /// (Reduce Motion), so a still scene still shows a typical frame.
    static func time(_ date: Date, isAnimating: Bool, still: TimeInterval = 0.4) -> TimeInterval {
        isAnimating ? date.timeIntervalSinceReferenceDate : still
    }

    /// Where `time` is within a loop of `period` seconds, from 0 up to 1.
    static func cycle(_ time: TimeInterval, period: TimeInterval, offset: Double = 0) -> Double {
        let value = (time / period + offset).truncatingRemainder(dividingBy: 1)
        return value < 0 ? value + 1 : value
    }
}
