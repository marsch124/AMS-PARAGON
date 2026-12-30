import Foundation

/// Build 425 (SYNC-5): when a running sync has to stop before its next write.
///
/// iOS can hold an app still in the middle of a sync and let it go on hours later. The run
/// would then write what it read before: an old title, an old date, an old tick. So a run
/// counts the time since it read the notes, and the caller can say "no further" (its time
/// in the background is nearly over). A stopped run has changed nothing it did not finish:
/// what was written to Reminders is remembered, no note is written from the old reading,
/// and the next run starts afresh.
public enum SyncRunLimit {
    /// The longest a run may go on writing after it read the notes.
    public static let standard: TimeInterval = 5 * 60

    public enum Reason: String, Equatable, Sendable {
        /// More than `longest` passed since the notes were read (the app was held still).
        case tookTooLong
        /// The caller said the run must end now.
        case toldToStop
    }

    /// Nil: the run may write. The one decision, apart from the engine so it can be tested.
    public static func stop(readAt: Date, now: Date, longest: TimeInterval, mayGoOn: Bool) -> Reason? {
        if !mayGoOn { return .toldToStop }
        if now.timeIntervalSince(readAt) > longest { return .tookTooLong }
        return nil
    }

    /// Whether the caller should start a fresh sync at once after this stop: yes after a run
    /// that was held still (the app is awake again), no when the caller itself said stop.
    public static func startsAfresh(after reason: Reason) -> Bool { reason == .tookTooLong }

    /// SYNC-10: after this long a sync that has not ended is named in the log and on screen.
    /// It is NOT ended by force: the run may still be alive, and two runs at once are worse.
    public static let saysStillRunningAfter: TimeInterval = 5 * 60
    public static let stillRunningWords = "The sync has not finished after 5 minutes. If it stays like this, quit PARAGON and open it again."
}

/// Build 425 (SYNC-3): whether a task's line in a newer copy of the note still reads as the
/// sync read it. When he changed the line while the sync ran, the sync's own change to that
/// line (made from the older reading) is left out, so his words are never written over.
public enum SyncLineGuard {
    public static func isAsRead(_ read: TaskItem, in note: Note) -> Bool {
        // A line that is gone, or has no mark, is for `Note.replace` to refuse.
        guard let id = read.id, let now = note.tasks.first(where: { $0.id == id }) else { return true }
        return now.serialized.trimmingCharacters(in: .whitespaces) == read.serialized.trimmingCharacters(in: .whitespaces)
    }
}

/// Build 425 (SYNC-9): a task removed on this device less than the Undo offer ago is not
/// handed to a sync yet. Otherwise a timed sync (or Sync now) inside the offer removed the
/// reminder, and Undo brought the line back without it.
public extension RemovedHere {
    static func handedToSync(_ dates: [String: Date], at now: Date = Date(),
                             wait: TimeInterval = QuietSyncAfterRemoval.waitAfterDelete) -> Set<String> {
        Set(current(dates, at: now).filter { now.timeIntervalSince($0.value) >= wait }.keys)
    }
}

/// Build 425 (SYNC-8): a sync nobody pressed says a problem once, not at every timed run.
public enum QuietSyncProblem {
    /// True when a quiet sync should say `problem` now: it is another one than the last said.
    public static func says(_ problem: String, lastSaid: String?) -> Bool { problem != lastSaid }
}

/// Every write to Reminders asks first whether the run may still write.
final class CheckedWrites {
    private let store: RemindersStore
    private let check: () throws -> Void

    init(store: RemindersStore, check: @escaping () throws -> Void) {
        self.store = store
        self.check = check
    }

    func ensureList(named name: String) async throws { try check(); try await store.ensureList(named: name) }
    func renameList(id: String, from old: String, to new: String) async throws { try check(); try await store.renameList(id: id, from: old, to: new) }
    func create(_ draft: ReminderRecord) async throws -> ReminderRecord { try check(); return try await store.create(draft) }
    @discardableResult
    func update(_ record: ReminderRecord) async throws -> ReminderRecord { try check(); return try await store.update(record) }
    func delete(identifier: String) async throws { try check(); try await store.delete(identifier: identifier) }
}

/// Build 425 (SYNC-2): what goes from a reminder when its project is archived.
public enum ArchivedAlarms {
    /// The reminder without PARAGON's own alarm, or nil when there is nothing to take off:
    /// this device never saw an alarm of PARAGON's on it, or it is no longer there. An alarm
    /// he set himself is never in `own` and never goes.
    public static func without(own: Date?, in reminder: ReminderRecord) -> ReminderRecord? {
        guard let own, reminder.alarms.contains(where: { Alarms.same($0, own) }) else { return nil }
        var quieter = reminder
        quieter.alarms.removeAll { Alarms.same($0, own) }
        return quieter
    }
}

/// Build 425 (SYNC-6, SYNC-7): small rules about the list of deadline alarms.
public enum DeadlineListHome {
    /// The name the list of deadline alarms has now: its own name, else the name of a list
    /// whose identity this device remembers its alarms in. Nil: there is none.
    public static func name(in lists: [ReminderList], known ids: [String]) -> String? {
        if lists.contains(where: { $0.name == Alarms.deadlineList }) { return Alarms.deadlineList }
        let known = Set(ids.filter { !$0.isEmpty })
        return lists.first { known.contains($0.id) }?.name
    }

    /// Review 8: an alarm for a deadline that still stands, whose day is today or later, is
    /// one he moved on himself. A device without memory of it leaves it alone.
    public static func isHisToKeep(deadlineStands: Bool, alarmDay: DateOnly?, today: DateOnly) -> Bool {
        guard deadlineStands, let alarmDay else { return false }
        return alarmDay >= today
    }

    /// Whether the note was surely written after the reminder was last changed. A minute's
    /// room for two clocks; anything not known is a no.
    public static func noteIsNewer(noteWritten: Date?, reminderChanged: Date?) -> Bool {
        guard let noteWritten, let reminderChanged else { return false }
        return noteWritten.timeIntervalSince(reminderChanged) > 60
    }
}

/// Build 425 (HAND-1): the moment a note was put back from Removed, written into the note
/// (`put-back: 2027-01-10T12:00:00Z`) by the device that put it back. Every other device
/// reads it: a reminder that went missing before that moment went with the removal, and its
/// task is not cancelled. Builds before 425 keep the line and make nothing of it.
public enum PutBackStamp {
    public static let key = "put-back"

    private static func formatter() -> ISO8601DateFormatter { ISO8601DateFormatter() }

    /// The value to write: the moment, and the hidden marks of the tasks it is about.
    public static func words(for moment: Date, marks: [String] = []) -> String {
        ([formatter().string(from: moment)] + marks.map { "^" + $0 }).joined(separator: " ")
    }

    private static func parts(_ note: Note?) -> [Substring] { (note?.frontmatter.string(key) ?? "").split(separator: " ") }

    /// The tasks it is about. None named: every task in the note.
    public static func marks(in note: Note?) -> Set<String> {
        Set(parts(note).dropFirst().filter { $0.hasPrefix("^") }.map { String($0.dropFirst()) })
    }

    public static func moment(in note: Note?) -> Date? {
        parts(note).first.flatMap { formatter().date(from: String($0)) }
    }

    /// Whether the task was put back after `lastSynced` (when this device last settled it).
    public static func isNewer(in note: Note?, than lastSynced: Date, for taskID: String) -> Bool {
        guard let moment = moment(in: note), moment > lastSynced else { return false }
        let named = marks(in: note)
        return named.isEmpty || named.contains(taskID)
    }
}

/// Build 425 (FUZZ-5, FUZZ-6): reading "was it ticked?" out of a remembered reminder state.
public enum TickCarry {
    private static let shape = try? NSRegularExpression(
        pattern: #"^.*\|([01])\|(?:\d{4}-\d{2}-\d{2}(?:T[^|]*)?)?\|-?\d+(?:\|@.*)?(?:\|who:.*)?$"#, options: [.dotMatchesLineSeparators])

    /// True: the remembered state was open. False: ticked. Nil: not known (never synced, or
    /// a shape this build does not read), and then nothing is concluded from it.
    public static func wasOpen(_ fingerprint: String) -> Bool? {
        let ns = fingerprint as NSString
        guard let match = shape?.firstMatch(in: fingerprint, range: NSRange(location: 0, length: ns.length)) else { return nil }
        return ns.substring(with: match.range(at: 1)) == "0"
    }
}

public extension ArchivedAlarms {
    /// The most reminders changed in one run (a first run on a folder with many old archives).
    static let mostPerRun = 20
    /// How long until the same tasks' reminders are looked at again.
    static let looksAgainAfter: TimeInterval = 3600

    /// The tasks in archived notes that could still ring: open, with a mark, their moment
    /// still to come, and not also in a note that is synced (then that note decides).
    static func tasks(in notes: [Note], synced: Set<String>, now: Date, zone: TimeZone) -> [String: TaskItem] {
        var result: [String: TaskItem] = [:]
        // Not a shared project: the other person may not have archived it.
        for note in notes where note.isArchived && !note.isConflictCopy && !note.isShared {
            for task in note.tasks where !task.isDone && task.status != .cancelled {
                guard let id = task.id, !synced.contains(id), result[id] == nil,
                      let moment = Alarms.wanted(for: task, zone: zone), moment > now else { continue }
                result[id] = task
            }
        }
        return result
    }

    /// Whether to look in Reminders now: a task is new in the set, or an hour has passed.
    static func looksNow(_ tasks: Set<String>, seen: Set<String>, lastLooked: Date?, now: Date) -> Bool {
        guard !tasks.isEmpty else { return false }
        guard let lastLooked, tasks.isSubset(of: seen) else { return true }
        return now.timeIntervalSince(lastLooked) >= looksAgainAfter || now < lastLooked
    }
}

public extension ArchivedAlarms {
    /// A reminder that is (also) the other person's: in a shared list, or from their folder.
    /// Its alarm is never taken off because a project was archived here.
    static func isTheOthers(_ reminder: ReminderRecord, sharedLists: Set<String>) -> Bool {
        sharedLists.contains(reminder.listName) || SharedTasks.from(inNotes: reminder.notes) != nil
    }
}

public extension DeadlineListHome {
    /// Whether a list is the (renamed) list of deadline alarms: more than half of its open
    /// reminders carry the deadline line, or, with none open, all it holds do.
    static func isTheList(_ reminders: [ReminderRecord]) -> Bool {
        let open = reminders.filter { !$0.isCompleted }
        let looked = open.isEmpty ? reminders : open
        let marked = looked.filter { Alarms.deadlineKey(inNotes: $0.notes) != nil }.count
        return marked > 0 && marked * 2 > looked.count
    }
}
