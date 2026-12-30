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
    /// `before` is nil for a note that was not there (a new project, the first capture).
    public static func alarmsDiffer(before: Note?, after: Note) -> Bool {
        (before.map(marks(of:)) ?? []) != marks(of: after)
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
    /// changing a date (by a fault, here or on the other device) and no sync that keeps
    /// failing can make sync follow sync.
    public static let shortestGap: TimeInterval = 60
    /// A new task needs two syncs (the first notes its line, the second makes its reminder):
    /// the second follows this soon, once.
    public static let waitForSecondRun: TimeInterval = 3
    /// A copy of the notes younger than this is net enough for a quiet sync after a change.
    public static let copyIsFreshFor: TimeInterval = 60 * 60

    public static func plan(due: Date?, syncRunning: Bool, timedSyncOn: Bool, hasAccess: Bool,
                            notBefore: Date? = nil) -> QuietSyncAfterRemoval.Plan {
        guard let due, timedSyncOn, hasAccess else { return .none }
        if syncRunning { return .afterRunningSync }
        return .run(at: max(due, notBefore ?? due))
    }

    /// How a sync ended, for what is planned after it.
    public enum End: Equatable {
        /// Another sync was running, or there is no folder: this call did nothing at all.
        case notRun
        /// It did not start: notes or settings are still coming from iCloud (the sync starts
        /// by itself when they are here), or the notes have moved to another folder.
        case held
        /// It ran to its end. `changesRead`: the count of changes when it read the notes;
        /// `newLines`: task lines it noted for the first time (their reminders come next run).
        case finished(changesRead: Int, newLines: Int)
        /// It stopped to ask (too many changes at once), or it failed.
        case askedFirst, failed
        /// It was told to stop (iOS's time was up), or was held still for too long.
        case toldToStop, heldTooLong
    }

    public struct Next: Equatable {
        /// When the quiet sync is due now; nil: nothing waits.
        public var due: Date?
        /// Not before this moment, whatever `due` says.
        public var notBefore: Date?
        /// The one second run for new task lines has been used.
        public var secondRunUsed: Bool
    }

    /// What waits after a sync ended, decided in one place for every way out.
    /// - A finished sync that read the notes after the last change settles it. Did it note
    ///   new task lines, one second run follows shortly (once), so their reminders are made.
    /// - A change made while it ran keeps its own quiet sync.
    /// - After a failure, or the question about many changes, nothing is tried again by
    ///   itself except for a change made since, and then not before the gap is over: a sync
    ///   that fails every time cannot follow itself.
    /// - A sync told to stop leaves the change waiting.
    public static func next(after end: End, due: Date?, notBefore: Date?, changes: Int, changesAtStart: Int,
                            secondRunUsed: Bool, now: Date) -> Next {
        let gap = now.addingTimeInterval(shortestGap)
        switch end {
        case .notRun:
            return Next(due: due, notBefore: notBefore, secondRunUsed: secondRunUsed)
        case .held:
            return Next(due: nil, notBefore: notBefore, secondRunUsed: false)
        case .finished(let read, let newLines):
            guard let due else { return Next(due: nil, notBefore: notBefore, secondRunUsed: false) }
            if changes != read { return Next(due: due, notBefore: notBefore, secondRunUsed: false) }
            if newLines > 0, !secondRunUsed {
                return Next(due: now.addingTimeInterval(waitForSecondRun), notBefore: nil, secondRunUsed: true)
            }
            return Next(due: nil, notBefore: notBefore, secondRunUsed: false)
        case .askedFirst, .failed:
            return Next(due: changes == changesAtStart ? nil : due, notBefore: gap, secondRunUsed: false)
        case .toldToStop, .heldTooLong:
            return Next(due: due, notBefore: gap, secondRunUsed: secondRunUsed)
        }
    }

    /// The quiet sync after a removal is planned again after a sync that finished (as since
    /// build 334), and after any other end only when a task was removed while it ran: its
    /// plan could not start then. Never again by itself after a sync that failed.
    public static func plansRemovalAgain(after end: End, dueAtStart: Date?, dueNow: Date?) -> Bool {
        switch end {
        case .notRun: return false
        case .finished: return true
        default: return dueNow != nil && dueNow != dueAtStart
        }
    }

    /// Whether a quiet sync after a change makes the copy of the notes first: only when no
    /// whole copy younger than an hour is there. (A timed sync and one he presses always
    /// make theirs.)
    public static func makesCopyFirst(newestWholeCopy: Date?, now: Date) -> Bool {
        guard let newestWholeCopy else { return true }
        let age = now.timeIntervalSince(newestWholeCopy)
        return age < 0 || age > copyIsFreshFor
    }

    /// On leaving the iPhone app, inside the time iOS gives.
    public enum LeavingStep: Equatable {
        /// Nothing to do: no time is asked for, or the time asked for is handed back.
        case end
        /// A sync is running: its end is waited for.
        case wait
        /// The quiet sync runs now.
        case run
    }

    /// Time is taken when a sync is running (so it can end) or a change waits; the running
    /// one is waited for, then the quiet sync runs, once more if something still waits (a
    /// change made meanwhile, a new line's reminder), and then the time is handed back.
    public static func leavingStep(syncRunning: Bool, waits: Bool, runsDone: Int, inFront: Bool = false) -> LeavingStep {
        if syncRunning { return .wait }
        if inFront { return .end }
        return waits && runsDone < 2 ? .run : .end
    }

    /// Minutes awake: the time a wait really ran, without the stretch the device held the
    /// app still. A slice that took much longer than it was set for was slept through and
    /// counts as nothing, so a line like "has not finished after 5 minutes" is never said
    /// on waking, only after another look half a minute later.
    public static func awake(soFar: TimeInterval, sliceSet: TimeInterval, sliceTook: TimeInterval) -> TimeInterval {
        sliceTook > sliceSet * 1.5 ? soFar : soFar + sliceTook
    }
}

/// Build 425: "no further", said to a running sync from any thread (iOS's notice that the
/// time in the background is over) and read by the sync before each write.
public final class SyncStopFlag: @unchecked Sendable {
    private let lock = NSLock()
    private var stopped = false
    public init() {}
    public var mayGoOn: Bool { lock.lock(); defer { lock.unlock() }; return !stopped }
    /// For `SyncEngine.mayGoOn`: made here, so it belongs to no thread and may be asked from any.
    public var asking: () -> Bool { { [self] in self.mayGoOn } }
    public func stop() { lock.lock(); stopped = true; lock.unlock() }
    /// For each new run.
    public func clear() { lock.lock(); stopped = false; lock.unlock() }
}
