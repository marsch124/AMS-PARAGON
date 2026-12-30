import Foundation

/// Build 425: what follows when a new day begins while PARAGON stays open (a Mac left on
/// overnight, an iPhone that was never closed).
public enum DayTurn {
    /// The day Time Blocks shows after the day turned: it goes on to the new today when it
    /// stood on the old one, and stays on any other day he had chosen himself.
    public static func plannerDay(shown: DateOnly, was: DateOnly, today: DateOnly) -> DateOnly {
        shown == was ? today : shown
    }

    /// Whether the day's own jobs (the daily backup, emptying what was removed 30 days ago)
    /// start at this look: once after the day turned, with a folder open and no sync running.
    /// Until then they keep waiting for the next look.
    public static func startsDailyJobs(waiting: Bool, folderOpen: Bool, syncRunning: Bool) -> Bool {
        waiting && folderOpen && !syncRunning
    }
}
