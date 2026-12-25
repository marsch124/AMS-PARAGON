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
}
