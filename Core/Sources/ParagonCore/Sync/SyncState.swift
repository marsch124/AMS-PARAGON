import Foundation

/// The link between one task line and one reminder, plus what both looked like after the last sync.
public struct TaskLink: Codable, Equatable, Sendable {
    public var taskID: String
    public var reminderID: String
    public var notePath: String
    public var listName: String
    public var lastTaskFingerprint: String
    public var lastReminderFingerprint: String
    public var lastSyncedAt: Date
    /// Build 423: the time alarms Apple Reminders gave back for the reminder at the last sync.
    /// The bell on a task is drawn from this, never from the note. Optional: a memory written
    /// by an older build has none, and an older build reads this file as ever.
    public var alarms: [Date]?
    /// Build 423: PARAGON's own alarm among them (the task's time, or 09:00 on its day), so it
    /// can be taken off again when the task's day moves. His own alarms are never in here.
    public var ownAlarm: Date?
    /// Build 426: since when a tick in Reminders is left alone here, because another device
    /// has dealt with it already (`SyncEngine.foundTick`).
    public var tickHeldSince: Date?
    /// The last sync that held back, and the time the syncs since the first one add up to. A
    /// device that was off for the weekend has not waited for anything.
    public var tickHeldLast: Date?
    public var tickHeldFor: TimeInterval?

    mutating func holdTick(at now: Date) {
        tickHeldFor = (tickHeldFor ?? 0) + (tickHeldLast.map { min(max(0, now.timeIntervalSince($0)), 3_600) } ?? 0)
        tickHeldSince = tickHeldSince ?? now
        tickHeldLast = now
    }

    /// A day has passed, and in it this device looked again and again for hours.
    func hasHeldTickLongEnough(at now: Date) -> Bool {
        guard let since = tickHeldSince, let last = tickHeldLast else { return false }
        return now.timeIntervalSince(since) >= 86_400 && now.timeIntervalSince(last) <= 2 * 3_600 && (tickHeldFor ?? 0) >= 3 * 3_600
    }

    public init(taskID: String, reminderID: String, notePath: String, listName: String,
                lastTaskFingerprint: String, lastReminderFingerprint: String, lastSyncedAt: Date) {
        self.taskID = taskID
        self.reminderID = reminderID
        self.notePath = notePath
        self.listName = listName
        self.lastTaskFingerprint = lastTaskFingerprint
        self.lastReminderFingerprint = lastReminderFingerprint
        self.lastSyncedAt = lastSyncedAt
    }
}

/// Persisted per device (reminder identifiers are device local in EventKit).
public struct SyncState: Codable, Equatable, Sendable {
    public var version = 1
    public var links: [String: TaskLink] = [:]
    public var lastRun: Date?
    /// The Reminders lists PARAGON is linked to: list name → the list's own identity. A list
    /// with the same name but another identity is not ours until its reminders say so.
    public var listIDs: [String: String] = [:]
    /// Tasks that had a mark but no link and no reminder at the last sync. They came from
    /// another device, whose reminder may still be on its way: a reminder is made for them
    /// only when the next sync still finds none.
    public var waitingForReminder: Set<String> = []
    /// Build 331: task id → when a sync first found the task's line gone from a note it had
    /// read. The reminder is NOT deleted then: a task moved to another note on another device
    /// looks exactly like this for as long as iCloud has brought the note it left and not yet
    /// the note it went to. It is deleted when a later sync, at least `SyncEngine.goneGrace`
    /// on, still finds the task nowhere; a task that turns up again is simply forgotten here.
    public var goneSince: [String: Date] = [:]
    /// Audit 24a: task id → when a sync first found the task's reminder gone. The task is
    /// cancelled only when a later sync, `SyncEngine.goneGrace` on, still finds none.
    public var reminderGoneSince: [String: Date] = [:]
    /// Audit 24b: note path → when a sync first found no file and no placeholder there.
    public var noteGoneSince: [String: Date] = [:]
    /// Renamed note's path → the Reminders list with its old name, until that list is renamed too.
    public var renamedNoteLists: [String: String] = [:]
    /// A Reminders list seen under another name than its note's, and since when.
    public struct SeenRename: Codable, Equatable, Sendable {
        public var name: String
        public var since: Date
    }
    /// Note path → that list. Written into the note only by a later sync: the note's own new
    /// name may still be on its way from the device that renamed both.
    public var listRenameSeen: [String: SeenRename] = [:]
    /// Since when a new device has held back making lists that may still be on their way.
    public var listsHeldSince: Date?
    /// The restore this device has finished a full sync after (`LastRestore.id`).
    public var settledRestore: String?
    /// Build 423: the alarms before a project's deadline, by `Alarms.deadlineKey`, as this
    /// device last saw them in the list `Alarms.deadlineList`.
    public var deadlineAlarms: [String: DeadlineLink] = [:]
    /// Build 423: deadline alarms a sync found missing, and since when. They may still be on
    /// their way from another device: a later sync, `SyncEngine.goneGrace` on, makes them when
    /// there still are none.
    public var deadlineAlarmsWaiting: [String: Date] = [:]
    /// Build 423 (re-review): deadline alarms whose project was not among the notes read, and
    /// since when. A project renamed or moved on another device is half here for a moment:
    /// its alarms are ticked off only by a later sync, `SyncEngine.goneGrace` on.
    public var deadlineGoneSince: [String: Date] = [:]
    /// Build 425: the open, dated tasks of archived notes whose reminders this device last
    /// looked at (to take PARAGON's own alarm off), and when. Older builds leave it out.
    public var archivedQuietSeen: Set<String> = []
    public var archivedQuietAt: Date?
    /// Build 425: when this device last looked through all lists for a renamed deadline list.
    public var deadlineListLookedAt: Date?
    /// Build 426: ids of the lines for next time that a sync took out of a note again, because
    /// the tick was taken off in Reminders. Their reminders go without a question.
    public var takenBack: Set<String> = []

    public init() {}

    /// Files written before a field existed still load.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        version = try c.decodeIfPresent(Int.self, forKey: .version) ?? 1
        links = try c.decode([String: TaskLink].self, forKey: .links)
        lastRun = try c.decodeIfPresent(Date.self, forKey: .lastRun)
        listIDs = try c.decodeIfPresent([String: String].self, forKey: .listIDs) ?? [:]
        waitingForReminder = try c.decodeIfPresent(Set<String>.self, forKey: .waitingForReminder) ?? []
        goneSince = try c.decodeIfPresent([String: Date].self, forKey: .goneSince) ?? [:]
        reminderGoneSince = try c.decodeIfPresent([String: Date].self, forKey: .reminderGoneSince) ?? [:]
        noteGoneSince = try c.decodeIfPresent([String: Date].self, forKey: .noteGoneSince) ?? [:]
        renamedNoteLists = try c.decodeIfPresent([String: String].self, forKey: .renamedNoteLists) ?? [:]
        listRenameSeen = try c.decodeIfPresent([String: SeenRename].self, forKey: .listRenameSeen) ?? [:]
        listsHeldSince = try c.decodeIfPresent(Date.self, forKey: .listsHeldSince)
        settledRestore = try c.decodeIfPresent(String.self, forKey: .settledRestore)
        deadlineAlarms = try c.decodeIfPresent([String: DeadlineLink].self, forKey: .deadlineAlarms) ?? [:]
        deadlineAlarmsWaiting = try c.decodeIfPresent([String: Date].self, forKey: .deadlineAlarmsWaiting) ?? [:]
        deadlineGoneSince = try c.decodeIfPresent([String: Date].self, forKey: .deadlineGoneSince) ?? [:]
        archivedQuietSeen = try c.decodeIfPresent(Set<String>.self, forKey: .archivedQuietSeen) ?? []
        archivedQuietAt = try c.decodeIfPresent(Date.self, forKey: .archivedQuietAt)
        deadlineListLookedAt = try c.decodeIfPresent(Date.self, forKey: .deadlineListLookedAt)
        takenBack = try c.decodeIfPresent(Set<String>.self, forKey: .takenBack) ?? []
    }

    public static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    public static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()
}

/// Why a device's sync memory could not be used. The sync stops; nothing is changed.
public enum SyncStateError: Error, LocalizedError, Equatable {
    /// The file is in iCloud and its contents are not on this device yet. A download was asked for.
    case notDownloaded(String)
    /// The file is there but cannot be read or understood.
    case unreadable(String)

    public var errorDescription: String? {
        switch self {
        case .notDownloaded(let name):
            return "The sync was not started: this device's sync memory (\(name)) has not arrived from iCloud yet. Nothing was changed. Try again in a moment."
        case .unreadable(let name):
            return "The sync was not started: this device's sync memory (\(name)) cannot be read. Nothing was changed."
        }
    }
}

/// One `sync-state-….json` file in the vault's state folder.
public struct SyncStateFile: Equatable, Sendable, Identifiable {
    public let fileName: String
    /// The part of the file name that names the device.
    public let deviceName: String
    public let modifiedAt: Date?
    public let url: URL
    public var id: String { fileName }

    /// "sync-state-mac-1.json" → "mac-1"; nil for any other file.
    public static func deviceName(fromFileName name: String) -> String? {
        let prefix = "sync-state-", suffix = ".json"
        guard name.hasPrefix(prefix), name.hasSuffix(suffix), name.count > prefix.count + suffix.count else { return nil }
        return String(name.dropFirst(prefix.count).dropLast(suffix.count))
    }
}

/// What a sync would cancel or delete when that is more than a handful. Nothing was changed.
public struct MassChangeSummary: Equatable, Sendable {
    /// Open tasks in notes that would be marked cancelled because their reminder is gone.
    public var tasksToCancel = 0
    /// Open reminders that would be deleted because their task line is gone.
    public var remindersToDelete = 0
    /// A few of the titles, tasks first.
    public var exampleTitles: [String] = []
    /// The Reminders lists the changes are in.
    public var lists: [String] = []
    /// New notes named like a Reminders list that PARAGON did not make and that has reminders in it.
    public var listsToJoin: [ListJoin] = []

    /// A note that would be joined to a list that was already there.
    public struct ListJoin: Equatable, Sendable {
        public var noteTitle: String
        public var listName: String
        /// The reminders in that list now.
        public var reminderCount: Int
        /// The list's own identity in Reminders, for "Keep them apart" (build 315).
        public var listID: String

        public init(noteTitle: String, listName: String, reminderCount: Int, listID: String = "") {
            self.noteTitle = noteTitle
            self.listName = listName
            self.reminderCount = reminderCount
            self.listID = listID
        }
    }

    public init() {}

    /// Build 423: the question about notes a finished sync held back (nothing else waits).
    public init(heldJoins: [ListJoin]) {
        listsToJoin = heldJoins
        heldOnly = true
    }

    /// Build 423: the sync has finished; only the notes in `listsToJoin` were held back.
    public var heldOnly = false

    public var total: Int { tasksToCancel + remindersToDelete + listsToJoin.reduce(0) { $0 + $1.reminderCount } }

    public var message: String {
        var sentences: [String] = []
        var parts: [String] = []
        if tasksToCancel > 0 { parts.append("cancel \(tasksToCancel) task\(tasksToCancel == 1 ? "" : "s") in your notes") }
        if remindersToDelete > 0 { parts.append("remove \(remindersToDelete) reminder\(remindersToDelete == 1 ? "" : "s")") }
        if !parts.isEmpty {
            var text = "This sync would " + parts.joined(separator: " and ") + "."
            if !exampleTitles.isEmpty {
                text += " For example: " + exampleTitles.map { "\u{201C}\($0)\u{201D}" }.joined(separator: ", ") + "."
            }
            sentences.append(text)
        }
        for join in listsToJoin {
            let n = join.reminderCount
            sentences.append("Reminders already has a list called \u{201C}\(join.listName)\u{201D} with \(n) reminder\(n == 1 ? "" : "s") that PARAGON did not make. \(heldOnly ? "Do it joins it" : "This sync would join it") to the note \u{201C}\(join.noteTitle)\u{201D} and \(heldOnly ? "adds" : "add") \(n == 1 ? "that reminder" : "those reminders") to the note as tasks.")
        }
        if !listsToJoin.isEmpty { sentences.append("If the note and the list are two different things, choose Keep them apart: PARAGON leaves both as they are and does not ask about \(listsToJoin.count == 1 ? "this list" : "these lists") again.") }
        if heldOnly {
            return sentences.joined(separator: " ") + " Only \(listsToJoin.count == 1 ? "this note was" : "these notes were") held back; everything else was synced."
        }
        return sentences.joined(separator: " ") + " Nothing was changed."
    }

    /// More than this many cancelled tasks and deleted reminders in one run needs a yes.
    public static let mostWithoutAsking = 5
    /// Audit 21: what he removed on this device himself is not counted above, but more than this
    /// many at once (a whole note emptied by a slip) is still asked about.
    public static let mostRemovedHereWithoutAsking = 20
    /// A list with at least this many linked items needs a yes when more than a third would go.
    public static let smallestListForShare = 3

    /// The rule, apart from the engine: more than 5 in all, or more than a third of one list
    /// that had at least 3 linked items.
    public static func needsConfirmation(total: Int, perList: [(changes: Int, linked: Int)]) -> Bool {
        if total > mostWithoutAsking { return true }
        return perList.contains { $0.linked >= smallestListForShare && $0.changes * 3 > $0.linked }
    }
}

/// How a sync ended.
public enum SyncOutcome: Equatable, Sendable {
    case finished(SyncReport)
    /// The run stopped before changing anything; run again with `allowMassChanges: true` after a yes.
    case needsConfirmation(MassChangeSummary)
}

/// Thrown by `SyncEngine.run` when the mass-change brake stops it.
public enum SyncEngineError: Error, LocalizedError, Equatable {
    case needsConfirmation(MassChangeSummary)
    /// Build 425: the run stopped before its next write (`SyncRunLimit`). What it had
    /// finished is kept; nothing was written from an old reading.
    case stopped(SyncRunLimit.Reason)

    public var errorDescription: String? {
        switch self {
        case .needsConfirmation(let summary): return "The sync stopped to ask first. " + summary.message
        case .stopped: return "The sync was stopped half-way and starts again by itself. Nothing was lost."
        }
    }
}

/// What happens to a note's open reminders when the note goes to Deleted.
public enum LinkedReminderChoice: Sendable {
    case delete
    case keep
}

/// What one sync run did.
public struct SyncReport: Equatable, Sendable {
    public var startedAt: Date
    public var finishedAt: Date?
    public var remindersCreated = 0
    public var remindersUpdated = 0
    public var remindersDeleted = 0
    public var tasksCreated = 0
    public var tasksUpdated = 0
    public var tasksCancelled = 0
    /// Build 331: reminders whose task line is gone and that wait out `SyncEngine.goneGrace`
    /// before they are deleted. Not a change; the app plans one more quiet sync for them.
    public var remindersWaitingToGo = 0
    /// Audit 24a: open tasks whose reminder is gone and that wait out the same time.
    public var tasksWaitingToCancel = 0
    /// Something waits for `SyncEngine.goneGrace` to pass: one more quiet sync is worth planning.
    public var isWaiting: Bool { remindersWaitingToGo + tasksWaitingToCancel + alarmsWaiting > 0 }
    /// Build 423: alarms before a deadline that wait out the same time before they are made.
    public var alarmsWaiting = 0
    /// Audit 22: changes that could not be written this time. The next sync tries them again.
    public var writesFailed = 0
    /// Of the tasks he removed on this device, the ones whose reminder is still there.
    public var removalsNotDone: Set<String> = []
    /// Audit 25: notes left out because another note already uses the same Reminders list.
    public var notesLeftOut: [LeftOutNote] = []
    /// Build 423: new notes named like a Reminders list that was already there, with reminders
    /// of its own. Only these notes were held back; everything else was synced. The app asks
    /// "join or keep apart" about them after the sync.
    public var listsToJoin: [MassChangeSummary.ListJoin] = []
    /// Build 423: alarms PARAGON set or put back in this run (tasks and deadlines).
    public var alarmsSet = 0
    /// Build 425: PARAGON's own alarms taken off the tasks of an archived project.
    public var alarmsTakenOff = 0
    /// How many things in this report he should look at, for the sync line.
    public var toLookAt: Int { notesLeftOut.count + (writesFailed > 0 ? 1 : 0) }
    public var idsAssigned = 0
    /// Build 425: open tasks that came with a mark but have no reminder yet, only noted in
    /// this run; the next run makes their reminders.
    public var tasksNotedForNextRun = 0
    public var notesSynced = 0
    public var conflicts: [String] = []
    public var warnings: [String] = []

    public struct LeftOutNote: Equatable, Sendable {
        public var path: String
        public var title: String
        public var listName: String
        /// The note that uses the list.
        public var usedBy: String
        /// Build 423: another reason than "another note uses the list", in whole words.
        public var reason: String?

        public init(path: String, title: String, listName: String, usedBy: String, reason: String? = nil) {
            self.path = path
            self.title = title
            self.listName = listName
            self.usedBy = usedBy
            self.reason = reason
        }

        /// The line on the note's own page.
        public var words: String {
            if let reason { return reason }
            return "Tasks not synced: \u{201C}\(usedBy)\u{201D} already uses the list \u{201C}\(listName)\u{201D}. Give one of the two another name."
        }
    }

    public init(startedAt: Date = Date()) {
        self.startedAt = startedAt
    }

    public var changeCount: Int {
        remindersCreated + remindersUpdated + remindersDeleted + tasksCreated + tasksUpdated + tasksCancelled
    }

    public var summary: String {
        var parts: [String] = []
        if remindersCreated > 0 { parts.append("\(remindersCreated) reminder\(remindersCreated == 1 ? "" : "s") created") }
        if remindersUpdated > 0 { parts.append("\(remindersUpdated) updated") }
        if remindersDeleted > 0 { parts.append("\(remindersDeleted) removed") }
        if tasksCreated > 0 { parts.append("\(tasksCreated) task\(tasksCreated == 1 ? "" : "s") added to notes") }
        if tasksUpdated > 0 { parts.append("\(tasksUpdated) task\(tasksUpdated == 1 ? "" : "s") updated in notes") }
        if tasksCancelled > 0 { parts.append("\(tasksCancelled) cancelled") }
        if alarmsSet > 0 { parts.append("\(alarmsSet) alarm\(alarmsSet == 1 ? "" : "s") set") }
        if !conflicts.isEmpty { parts.append("\(conflicts.count) conflict\(conflicts.count == 1 ? "" : "s")") }
        if !warnings.isEmpty { parts.append("\(warnings.count) warning\(warnings.count == 1 ? "" : "s")") }
        return parts.isEmpty ? "Everything in sync (\(notesSynced) notes)" : parts.joined(separator: ", ")
    }
}
