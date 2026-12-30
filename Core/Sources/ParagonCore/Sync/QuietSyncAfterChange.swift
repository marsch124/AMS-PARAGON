import Foundation

/// Build 425: one quiet sync shortly after a date, a time or a deadline was changed here, and
/// shortly after the folder was opened.
///
/// An alarm rings from Apple Reminders, and Reminders learns of a new date only in a sync.
/// Until this build the next sync was the timed one, up to its whole interval later, and it
/// counted from the app's start: a task moved to "in ten minutes" on a PARAGON that was then
/// put away rang at its old time, or not at all.
///
/// The waits and the gates are those of `QuietSyncAfterRemoval`: 12 seconds after the LAST
/// change by a button (many changes make one sync), 60 after typing; never while a sync is
/// running (once after it); nothing when the timed sync is off or Reminders access is missing,
/// and it never asks for that access by itself.
public enum QuietSyncAfterChange {
    /// Seconds after the folder opened. The notes are read and the day's backup has started
    /// by then; a folder still coming from iCloud makes the sync wait by its own rule.
    public static let waitAfterOpening: TimeInterval = 30

    /// What an alarm in Reminders goes by, for one note: its open tasks' dates, times and
    /// deadlines, and the project's own deadline. The order of the lines does not count.
    public static func alarmsDiffer(before: Note, after: Note) -> Bool {
        marks(of: before) != marks(of: after)
    }

    static func marks(of note: Note) -> Set<String> {
        var result = Set<String>()
        if Alarms.deadlineRings(for: note), let due = note.dueDate { result.insert("note|\(due)") }
        for task in note.tasks where !task.isDone && (task.dueDate != nil || task.deadline != nil) {
            let day = task.dueDate.map(\.description) ?? "-"
            let time = task.dueTime.map(\.description) ?? "-"
            let deadline = task.deadline.map(\.description) ?? "-"
            result.insert("task|\(task.id ?? task.title)|\(day)|\(time)|\(deadline)")
        }
        return result
    }

    /// When the quiet sync is due after a change: `QuietSyncAfterRemoval`'s own waits.
    public static func due(changeAt: Date, byTyping: Bool, plannedFor: Date?) -> Date {
        QuietSyncAfterRemoval.due(removalAt: changeAt, byTyping: byTyping, plannedFor: plannedFor)
    }

    /// After the folder opened; never earlier than what a change planned already.
    public static func due(openedAt: Date, plannedFor: Date?) -> Date {
        let mine = openedAt.addingTimeInterval(waitAfterOpening)
        return max(mine, plannedFor ?? mine)
    }

    /// The shortest time between two of these syncs: a brake, so that nothing that keeps
    /// changing a date (by a fault, here or on the other device) can make sync follow sync.
    public static let shortestGap: TimeInterval = 60

    public static func plan(due: Date?, syncRunning: Bool, timedSyncOn: Bool, hasAccess: Bool,
                            lastStarted: Date? = nil) -> QuietSyncAfterRemoval.Plan {
        guard let due, timedSyncOn, hasAccess else { return .none }
        if syncRunning { return .afterRunningSync }
        return .run(at: max(due, lastStarted?.addingTimeInterval(shortestGap) ?? due))
    }

    /// After a sync that finished: nothing waits any more when no change was made since it
    /// read the notes; a change made while it ran keeps its own quiet sync.
    public static func stillDue(_ due: Date?, changes: Int, changesWhenSyncRead: Int) -> Date? {
        changes == changesWhenSyncRead ? nil : due
    }
}
