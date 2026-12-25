import Foundation

/// When the day's backup is made (audit finding 30a).
///
/// Until then it was put off only when NO note was here. A half-arrived notes folder gave a
/// copy of the half that was here, and the day counted as done.
public enum DailyCopy {
    /// How long the day's copy waits for notes still coming. After that it is made with what
    /// is here — a note iCloud cannot deliver must not mean no backup at all — it says what is
    /// missing, and the day stays open for a whole one.
    public static let longestWait: TimeInterval = 3600

    public static func isDue(waiting: Int, waitedFor: TimeInterval, partMadeToday: Bool) -> Bool {
        if waiting == 0 { return true }
        return !partMadeToday && waitedFor >= longestWait
    }

    /// Since when the copy waits. `stored` is the first moment as it was kept on the device: an
    /// app closed and opened again goes on waiting from there, or an app that is never open for
    /// an hour would never make one. A moment in the future (the clock was moved) does not count.
    public static func waitsSince(stored: Date?, waiting: Int, now: Date) -> Date? {
        guard waiting > 0 else { return nil }
        guard let stored, stored <= now else { return now }
        return stored
    }

    /// The line in Settings while it waits. `until` is a time of day, "17:40".
    public static func words(waiting: Int, until: String) -> String {
        "Today's backup waits for \(waiting) note\(waiting == 1 ? "" : "s") still coming from iCloud. "
            + "If \(waiting == 1 ? "it has" : "they have") not come by \(until), it is made without \(waiting == 1 ? "it" : "them")."
    }
}
