import Foundation

/// A press on a reminder, a widget or a link that came before the notes were open (build 425).
public enum WaitingPress {
    /// How long it is kept. After that he has gone on to something else, and a page that opens
    /// by itself would only be in the way.
    public static let lasts: TimeInterval = 120

    public static func stillCounts(pressed: Date, now: Date) -> Bool {
        let age = now.timeIntervalSince(pressed)
        return age >= 0 && age <= lasts
    }
}
