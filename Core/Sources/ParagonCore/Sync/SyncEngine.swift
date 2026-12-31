import Foundation

/// Two-way sync between task lines in PARA notes and Apple Reminders lists.
///
/// Mapping: `Inbox.md` <-> the configured inbox list; every Project (and Area) note <-> a list named
/// after the note (or its `reminders-list` frontmatter key). Each task line gets a stable `^tXXXXXX` id;
/// the mirrored reminder carries `ams-para:^tXXXXXX` in its notes so links survive across devices.
public final class SyncEngine {
    public static let markerPrefix = "ams-para:"
    static let markerRegex = try! NSRegularExpression(pattern: #"ams-para:\s*\^?(t[0-9a-f]{4,12})"#)

    public let vault: Vault
    public let store: RemindersStore
    public let deviceID: String
    public var config: VaultConfig
    public var now: () -> Date = { Date() }
    /// Build 331: how long a task's line must have been gone before its reminder is deleted.
    /// Long enough for iCloud to bring the second of two notes a task was moved between
    /// (they are written within a second of each other and arrive seconds apart), short
    /// enough that a task he really deleted loses its reminder while he still remembers it.
    public var goneGrace: TimeInterval = SyncEngine.standardGoneGrace
    public static let standardGoneGrace: TimeInterval = 120
    /// The identity of each list PARAGON is linked to, by name, for the run in progress.
    private var knownListIDs: [String: String] = [:]
    /// Build 361: the Reminders lists of shared notes in this run. Their reminders carry
    /// `ams-para-from:` with this folder's own name, and take in the other person's tasks.
    private var sharedLists: Set<String> = []

    /// Build 332: the ids of tasks a change made on THIS device removed since the last sync
    /// (`RemovedHere`). The app saw them go, so nothing is in transit: their reminders are
    /// deleted in this run, without the wait. The other tests still hold — the id must be in
    /// no note at all and the note it was in must have been read.
    public var removedHere: Set<String> = []

    // MARK: Build 425

    /// SYNC-5: how long a run may write after it read the notes. A run that iOS held still
    /// for hours must not carry on with what it read before: it stops before its next write,
    /// keeps what it had finished, and the caller starts a fresh one.
    public var longestRun: TimeInterval = SyncRunLimit.standard
    /// SYNC-5: asked before every write. The caller says no when the run must end now (the
    /// app's time in the background is nearly over). The run then stops cleanly.
    public var mayGoOn: () -> Bool = { true }
    /// The real clock, apart from `now` (which tests hold still).
    public var wallClock: () -> Date = { Date() }
    /// When this run read the notes; nil outside a run.
    private var readAt: Date?

    /// SYNC-5: throws `SyncEngineError.stopped` when the run may not write any more.
    func checkMayWrite() throws {
        guard let readAt else { return }
        if let reason = SyncRunLimit.stop(readAt: readAt, now: wallClock(), longest: longestRun, mayGoOn: mayGoOn()) {
            throw SyncEngineError.stopped(reason)
        }
    }

    /// Every write to Reminders goes through this: it asks `checkMayWrite` first.
    private lazy var write = CheckedWrites(store: store) { [unowned self] in try self.checkMayWrite() }

    /// SYNC-3: tasks whose line he changed while this run worked. The run's own change to
    /// that line was left out, and the link stays as it was, so the next sync settles it.
    private var changedMeanwhile: [String: Set<String>] = [:]
    /// SYNC-4: ids of the next lines of repeats this run wrote. They are from this device.
    private var insertedNow = Set<String>()
    /// Build 426: ids of lines for next time this run took out again (`SyncState.takenBack`).
    private var takenBackNow = Set<String>()
    private func isRemovedHere(_ id: String, _ state: SyncState) -> Bool { removedHere.contains(id) || state.takenBack.contains(id) }

    /// SYNC-3: a change to one task line that is made only while the line still reads as the
    /// sync read it. The first time (on the run's own copy) it always does.
    /// `tick`: the sync's change ticks the task (done in Reminders at that moment). A tick is
    /// never lost: on a line he changed meanwhile it is set on the line as it reads now, and
    /// nothing else of the sync's change is.
    private func whileAsRead(_ read: TaskItem, at path: String, tick: Date? = nil, _ mutate: @escaping (inout Note) -> Bool) -> (inout Note) -> Bool {
        { [unowned self] note in
            guard SyncLineGuard.isAsRead(read, in: note) else {
                if let id = read.id { self.changedMeanwhile[path, default: []].insert(id) }
                guard let tick, let id = read.id, let fresh = note.tasks.first(where: { $0.id == id }), fresh.status != .done,
                      fresh.status != .cancelled || fresh.wasLeftOver else { return false }
                var ticked = fresh
                ticked.markDone(at: tick)
                ticked = TaskParser.normalized(ticked)
                guard note.replace(task: ticked) else { return false }
                if let next = fresh.nextOccurrence(completedOn: DateOnly(tick)) {
                    ticked.lineIndex = note.tasks.first { $0.id == id }?.lineIndex ?? ticked.lineIndex
                    self.insertedNow.formUnion(note.writeNextTime(next, after: ticked).marks)
                }
                return true
            }
            return mutate(&note)
        }
    }

    /// Build 425 (FUZZ-5, FUZZ-6): the tasks some OTHER device has already seen ticked in
    /// Reminders, read once per run from their sync memories; and whether one of those
    /// memories could not be read (then nothing is known, and no tick is carried over).
    private var ticksSeenElsewhere: (ids: Set<String>, openAt: [String: Date], tickedAt: [String: Date], unsure: Bool)?
    /// `tickedAt`: when the reminder was ticked. Another device that synced the task as OPEN
    /// after that moment has dealt with the tick (he took it off again there, and Reminders
    /// here has not caught up): then nothing is carried either.
    private func tickSeenElsewhere(_ taskID: String?, tickedAt: Date?) -> Bool {
        lookElsewhere()
        guard let seen = ticksSeenElsewhere, !seen.unsure, let taskID else { return true }
        if let open = seen.openAt[taskID], open > (tickedAt ?? .distantPast) { return true }
        return seen.ids.contains(taskID)
    }

    /// Build 426 (FUZZ-9): what to do with a tick from Reminders while the line here is open and
    /// this device remembers both sides open.
    enum FoundTick { case new, leaveToTheOther, takenOffHere }

    /// Another device has this very tick in its memory already. Then the open line says one of
    /// two things: that device's ticked line has not come yet, or he took the tick off again. The
    /// other device knows which, so this one touches neither side and its memory stays. A day
    /// after THIS device first held back (`TaskLink.holdTick`), hours of them with this device syncing, with no note still on its
    /// way, the line has long arrived: he took it off.
    /// A tick made after the other device looked is a new one.
    private func foundTick(_ taskID: String?, tickedAt: Date?, link: TaskLink) -> FoundTick {
        lookElsewhere()
        // The memories hold whole seconds.
        guard let taskID, let tickedAt, let seen = ticksSeenElsewhere?.tickedAt[taskID],
              tickedAt.timeIntervalSince1970.rounded(.down) <= seen.timeIntervalSince1970 else { return .new }
        guard link.hasHeldTickLongEnough(at: now()), vault.notesWaitingForCloud.isEmpty else { return .leaveToTheOther }
        return .takenOffHere
    }

    private func lookElsewhere() {
        if ticksSeenElsewhere == nil {
            var ids = Set<String>(), openAt: [String: Date] = [:], tickedAt: [String: Date] = [:], unsure = false
            // A memory not written for 30 days is a device no longer in use: it says nothing.
            for file in vault.otherSyncStateFiles(currentDeviceID: deviceID)
            where (file.modifiedAt ?? .distantPast) > now().addingTimeInterval(-30 * 86_400) {
                guard let other = try? vault.loadSyncState(deviceID: file.deviceName) else {
                    unsure = true
                    continue
                }
                for (id, link) in other.links {
                    switch TickCarry.wasOpen(link.lastReminderFingerprint) {
                    case false?:
                        ids.insert(id)
                        tickedAt[id] = max(tickedAt[id] ?? .distantPast, link.lastSyncedAt)
                    case true?: openAt[id] = max(openAt[id] ?? .distantPast, link.lastSyncedAt)
                    case nil: break
                    }
                }
            }
            ticksSeenElsewhere = (ids, openAt, tickedAt, unsure)
        }
    }

    /// Build 331: true when an earlier sync already found this task's line gone, at least
    /// `goneGrace` ago. Build 332: or when the task was removed on this device.
    private func hasBeenGoneLongEnough(_ taskID: String, in state: SyncState) -> Bool {
        if isRemovedHere(taskID, state) { return true }
        // Audit 24: a note that is still coming from iCloud may be the one the task is in now.
        guard vault.notesWaitingForCloud.isEmpty else { return false }
        guard let since = state.goneSince[taskID] else { return false }
        return now().timeIntervalSince(since) >= goneGrace
    }

    /// Audit 24a, the same wait the other way round: an earlier sync already found this task's
    /// reminder gone, at least `goneGrace` ago. Another device that removed the task takes its
    /// reminder away at once, and the note without the line may arrive here later.
    private func reminderHasBeenGoneLongEnough(_ taskID: String, in state: SyncState) -> Bool {
        guard let since = state.reminderGoneSince[taskID] else { return false }
        return now().timeIntervalSince(since) >= goneGrace
    }

    /// How long a device whose Reminders has shown nothing yet waits before it makes the lists
    /// other devices have synced (a new phone gets its notes and its lists separately).
    public static let standardListsWait: TimeInterval = 60 * 60
    public var listsWait: TimeInterval = SyncEngine.standardListsWait

    /// Audit 49: the time zone of this device, for a due time that was set in another one.
    public var timeZone: TimeZone = .current

    /// A reminder whose due time was set in another time zone, with the same moment as this
    /// device's clock shows it. Every other reminder is handed back as it is.
    private func inThisTimeZone(_ reminder: ReminderRecord) -> ReminderRecord {
        guard let moment = reminder.dueMoment else { return reminder }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: moment)
        var here = reminder
        here.dueDate = DateOnly(components: parts)
        here.dueTime = TimeOfDay(components: parts)
        here.dueMoment = nil
        return here
    }

    /// Audit 23: a renamed note and the Reminders list that still has its old name.
    private struct RenamedNote {
        var path: String
        var oldList: String
        var newList: String
        /// The old list's identity when the list itself can be renamed; nil: it keeps its name
        /// (see `pinsOldName`).
        var renameListID: String?
        /// The old name is there to stay (the note is shared, or the new name is taken) and the
        /// note says so (`reminders-list:`). Otherwise a later sync tries the rename again.
        var pinsOldName = false
    }

    /// Audit 23: the notes that were renamed (here or on another device) while their reminders
    /// are all still in the list with the old name. Until then such a note was given a NEW list
    /// and its reminders were moved there, out of a list that may be shared with somebody.
    ///
    /// Strict on purpose; anything else goes the way it always did: the note takes its list's
    /// name from its title; the old list carries the note's old file name; no note is at the old
    /// place any more, and no other note uses the old list.
    private func renamedNotes(among notes: [Note], owners: [String: String], state: SyncState, loadedPaths: Set<String>,
                              storeLists: [ReminderList]) async throws -> [RenamedNote] {
        var result: [RenamedNote] = []
        let chosenByHim: Set<String> = [config.inboxListName, config.dailyNotesListName]
        func fileName(_ path: String) -> String { ((path as NSString).lastPathComponent as NSString).deletingPathExtension.lowercased() }
        for note in notes where note.kind != .inbox && note.kind != .daily && note.frontmatter.string("reminders-list") == nil {
            let path = note.relativePath
            let new = listName(for: note)
            // The links this note had under its old name, not those of a task moved into it.
            let own = note.tasks.compactMap(\.id).filter { owners[$0] == path }.compactMap { state.links[$0] }.filter { link in
                link.notePath == path || vault.isSameFile(link.notePath, path)
                    || (!loadedPaths.contains(link.notePath) && !CloudFiles.exists(vault.url(for: link.notePath)))
            }
            guard let old = own.first?.listName, old != new, own.allSatisfy({ $0.listName == old }),
                  !chosenByHim.contains(old) else { continue }
            let formerNames = (own.map(\.notePath) + note.formerPaths).map(fileName)
            let keptBefore = (own.map(\.notePath) + [path]).contains { state.renamedNoteLists[$0] == old }
            guard keptBefore || formerNames.contains(Vault.sanitizeFileName(old).lowercased()) else { continue }
            let named = storeLists.filter { $0.name == old }
            guard !named.isEmpty, !notes.contains(where: { $0.relativePath != path && listName(for: $0) == old }) else { continue }
            let found = try await store.findReminders(own.map { ReminderLookup(taskID: $0.taskID, identifier: $0.reminderID) })
            guard !found.isEmpty, found.values.allSatisfy({ $0.listName == old }) else { continue }
            // The list itself is renamed only when that can touch nothing else: one list with the
            // old name and it is ours, the new name free, and the note not shared with anybody.
            let newIsTaken = storeLists.contains { $0.name == new } || chosenByHim.contains(new)
                || notes.contains { $0.relativePath != path && listName(for: $0) == new }
            let isOurs = named.count == 1 && !named[0].id.isEmpty && (state.listIDs[old] ?? named[0].id) == named[0].id
            result.append(RenamedNote(path: path, oldList: old, newList: new,
                                      renameListID: isOurs && !newIsTaken && !note.isShared ? named[0].id : nil,
                                      pinsOldName: newIsTaken || note.isShared))
        }
        return result
    }

    /// Whether a file in Deleted has not arrived from iCloud: it may be any missing note.
    private func deletedNotesStillComing() -> Bool {
        let folder = vault.deletedFolderURL
        let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        return names.contains { CloudFiles.realName(ofPlaceholder: $0) != nil || CloudFiles.presence(of: folder.appendingPathComponent($0)) == .away }
    }

    public init(vault: Vault, store: RemindersStore, deviceID: String, config: VaultConfig? = nil) {
        self.vault = vault
        self.store = store
        self.deviceID = deviceID
        self.config = config ?? vault.config
    }

    // MARK: Public API

    /// Notes whose tasks are mirrored to Reminders.
    public func syncableNotes(from notes: [Note]) -> [Note] {
        notes.filter { note in
            guard note.kind.isTaskKind, note.isSyncEnabled, !note.isArchived, !note.isConflictCopy else { return false }
            if note.kind == .area && !config.syncAreas { return false }
            if note.kind == .daily && !config.syncDailyNotes { return false }
            return true
        }
    }

    public func listName(for note: Note) -> String {
        switch note.kind {
        case .inbox: return note.frontmatter.string("reminders-list") ?? config.inboxListName
        case .daily: return note.frontmatter.string("reminders-list") ?? config.dailyNotesListName
        default: return note.remindersListName
        }
    }

    /// Runs a sync. Throws `SyncEngineError.needsConfirmation` when the run would cancel or
    /// delete more than a handful, or join a new note to a list PARAGON did not make, and
    /// `allowMassChanges` is false; nothing was changed then.
    @discardableResult
    public func run(allowMassChanges: Bool = false) async throws -> SyncReport {
        switch try await sync(allowMassChanges: allowMassChanges) {
        case .finished(let report): return report
        case .needsConfirmation(let summary): throw SyncEngineError.needsConfirmation(summary)
        }
    }

    /// Runs a sync. When it would cancel tasks or delete open reminders beyond
    /// `MassChangeSummary.needsConfirmation`, it stops before writing anything, to notes or to
    /// Reminders, and says what it would do. Only a run started by a person who then said yes
    /// passes `allowMassChanges: true`; a timed sync never does.
    /// The same stop and the same yes cover a new note whose name is that of a Reminders list
    /// PARAGON did not make and that has reminders in it (hardening-14).
    public func sync(allowMassChanges: Bool = false) async throws -> SyncOutcome {
        var report = SyncReport(startedAt: now())
        readAt = nil
        changedMeanwhile = [:]
        insertedNow = []
        takenBackNow = []
        defer { readAt = nil }
        var state = try vault.loadSyncState(deviceID: deviceID)
        // A device with no memory of an earlier sync must not call every difference a conflict
        // and let the note win: what was ticked or renamed in Reminders is taken over instead.
        let firstSync = state.links.isEmpty
        // After a restore the notes win, until this device has finished one full sync
        // (`LastRestore`): a task that came back keeps its place and gets a new reminder.
        let lastRestore = vault.lastRestore()
        let restore = lastRestore.shown.flatMap { $0.isOpen(for: state, deviceID: deviceID, now: now()) ? $0 : nil }
        let restoredHere = restore != nil && restore?.deviceID == deviceID
        /// Audit 49: this device has never finished a sync here.
        let emptyMemory = firstSync && state.lastRun == nil && !restoredHere
        knownListIDs = state.listIDs
        /// Ids given to tasks in this run: these tasks are from this device.
        var assignedNow = Set<String>()
        /// Of those, the ones made up in this run (not a lost mark given back): task id → note.
        var madeNow: [String: String] = [:]

        // 1. Load notes, assign ids to tasks that have none, and give copies of an id a fresh one.
        // Up to `cloudFetchesPerLoad` waits for iCloud, as before build 261. `run()` is
        // nonisolated async, so this is off the main thread; each wait now ends after
        // `CloudFiles.longestWait`, and a try that brings nothing still counts.
        let allNotes = try vault.allNotes(cloudFetches: Vault.cloudFetchesPerLoad)
        readAt = wallClock()
        for skipped in vault.skippedFiles {
            report.warnings.append("\(skipped) could not be read and was left alone.")
        }
        for waiting in vault.notesWaitingForCloud {
            report.warnings.append("\(waiting) has not arrived from iCloud yet and was left alone.")
        }
        let loadedPaths = Set(allNotes.map(\.relativePath))
        /// When each note was last written, before this run writes any.
        let writtenAt = Dictionary(allNotes.map { ($0.relativePath, $0.modifiedAt) }, uniquingKeysWith: { a, _ in a })
        var allTaskIDs = Set(allNotes.flatMap { $0.tasks.compactMap(\.id) })
        /// Build 425 (SYNC-2): the tasks that are in an archived note now.
        // Not of a shared project: the other person may not have archived it.
        let archivedTaskIDs = Set(allNotes.filter { $0.isArchived && !$0.isShared }.flatMap { $0.tasks.compactMap(\.id) })
        var notesByPath: [String: Note] = [:]
        var dirtyPaths = Set<String>()
        /// Every change made to a note during the run, so it can be applied again to a fresher
        /// copy when the file changed on disk in the meantime.
        var mutations: [String: [(inout Note) -> Bool]] = [:]
        var listForPath: [String: String] = [:]
        /// The note that receives reminders created in a list. All daily notes share one list; today's note receives.
        var pathForList: [String: String] = [:]
        let todayPath = vault.dailyNotePath(for: DateOnly(now()))
        let syncable = syncableNotes(from: allNotes)

        // The note an id belongs to: the one this device linked it to, else the first that has it.
        // A line copied into a second note keeps its text but gets a fresh id there.
        var idOwners: [String: String] = [:]
        for note in syncable {
            for task in note.tasks {
                guard let id = task.id else { continue }
                if idOwners[id] == nil || state.links[id]?.notePath == note.relativePath { idOwners[id] = note.relativePath }
            }
        }

        // A task whose `^t` marker was edited away is recognised by its note and title, so it
        // gets the same marker back and keeps its reminder instead of it being replaced.
        var recoverableIDs: [String: String] = [:]
        for (taskID, link) in state.links where !allTaskIDs.contains(taskID) {
            let title = String(link.lastTaskFingerprint.split(separator: "|", omittingEmptySubsequences: false).first ?? "")
            guard !title.isEmpty else { continue }
            recoverableIDs["\(link.notePath)\n\(title)"] = taskID
        }

        func record(_ path: String, _ mutate: @escaping (inout Note) -> Bool) {
            mutations[path, default: []].append(mutate)
        }

        /// Audit 49: the lines of a note that carry a mark another line of the same note has too
        /// (a line copied and pasted). The line the link was made with keeps it, else the first.
        func linesWithADoubleMark(in note: Note) -> Set<Int> {
            var extra = Set<Int>()
            for (id, tasks) in Dictionary(grouping: note.tasks.filter { $0.id != nil }, by: { $0.id ?? "" }) where tasks.count > 1 {
                let known = state.links[id]?.lastTaskFingerprint
                let title = known?.split(separator: "|", omittingEmptySubsequences: false).first.map(String.init)
                let keeper = tasks.first { Self.fingerprint($0, parentPrefix: note.parentPrefix(for: $0)) == known }
                    ?? tasks.first { Self.reminderTitle(for: $0.title, parentPrefix: note.parentPrefix(for: $0)) == title }
                    ?? tasks[0]
                extra.formUnion(tasks.map(\.lineIndex).filter { $0 != keeper.lineIndex })
            }
            return extra
        }

        // The lists as they are now. Read before the notes are given theirs (audit 23): a
        // renamed note stays with the list its reminders are in.
        let storeLists = try await store.lists()
        let existingLists = Set(storeLists.map(\.name))
        let existingListIDs = Set(storeLists.map(\.id))
        let renamed = try await renamedNotes(among: syncable, owners: idOwners, state: state,
                                             loadedPaths: loadedPaths, storeLists: storeLists)

        for var note in syncable {
            let doubles = linesWithADoubleMark(in: note)
            for var task in note.tasks where task.id == nil || idOwners[task.id ?? ""] != note.relativePath || doubles.contains(task.lineIndex) {
                let previousID = task.id
                let isDouble = previousID != nil && idOwners[previousID ?? ""] == note.relativePath
                if isDouble {
                    report.warnings.append("\(note.relativePath): \"\(task.title)\" was in the note twice with the same hidden mark; the second line got its own.")
                } else if let previousID {
                    report.warnings.append("\(note.relativePath): \"\(task.title)\" had the id of a task in \(idOwners[previousID] ?? "another note") and got a new one.")
                }
                var id: String
                let key = "\(note.relativePath)\n\(Self.reminderTitle(for: task.title, parentPrefix: note.parentPrefix(for: task)))"
                if previousID == nil, let recovered = recoverableIDs.removeValue(forKey: key), !allTaskIDs.contains(recovered) {
                    id = recovered
                    report.warnings.append("\(note.relativePath): restored the Reminders link of \"\(task.title)\".")
                } else {
                    id = TaskItem.steadyID(for: key, avoiding: allTaskIDs)
                    madeNow[id] = note.relativePath
                }
                allTaskIDs.insert(id)
                assignedNow.insert(id)
                task.id = id
                let assigned = task
                if note.replace(task: assigned, previousID: previousID) {
                    report.idsAssigned += 1
                    dirtyPaths.insert(note.relativePath)
                    record(note.relativePath) { fresh in
                        guard isDouble else {
                            // Build 425 (SYNC-3): in a newer copy the line gets the mark and
                            // keeps everything else as it reads now (a date he added meanwhile).
                            guard previousID == nil else { return fresh.replace(task: assigned, previousID: previousID) }
                            guard !fresh.tasks.contains(where: { $0.id == assigned.id }) else { return false }
                            let open = fresh.tasks.filter { $0.id == nil && $0.title == assigned.title }
                            guard var line = open.first(where: { $0.lineIndex == assigned.lineIndex }) ?? open.first else { return false }
                            line.id = assigned.id
                            return fresh.replace(task: line)
                        }
                        // In a newer copy the lines may stand elsewhere: only a line that is
                        // still there twice is given the new mark, with its own words.
                        let same = fresh.tasks.filter { $0.id == previousID }
                        guard same.count > 1, var twin = same.last(where: { $0.title == assigned.title }) else { return false }
                        twin.id = assigned.id
                        return fresh.replace(task: twin, previousID: previousID)
                    }
                }
            }
            let list = renamed.first { $0.path == note.relativePath }?.oldList ?? listName(for: note)
            if list == Alarms.deadlineList {
                // Build 423: that list is PARAGON's own, for the alarms before a deadline. No
                // note is ever mapped to it; this one is left out and its page says why.
                report.warnings.append("\(note.relativePath) is named like PARAGON's own list \"\(list)\"; its tasks are not synced.")
                report.notesLeftOut.append(.init(path: note.relativePath, title: note.displayTitle, listName: list, usedBy: "PARAGON",
                                                 reason: "Tasks not synced: the Reminders list \u{201C}\(list)\u{201D} is PARAGON\u{2019}s own, for the alarms before a deadline. Give this note another name."))
                continue
            }
            if note.kind == .daily {
                if pathForList[list] == nil || note.relativePath == todayPath { pathForList[list] = note.relativePath }
            } else if let existing = pathForList[list] {
                report.warnings.append("\(note.relativePath) and \(existing) both map to the list \"\(list)\"; only \(existing) is synced.")
                report.notesLeftOut.append(.init(path: note.relativePath, title: note.displayTitle, listName: list,
                                                 usedBy: notesByPath[existing]?.displayTitle ?? existing))
                continue
            } else {
                pathForList[list] = note.relativePath
            }
            listForPath[note.relativePath] = list
            notesByPath[note.relativePath] = note
        }
        sharedLists = Set(notesByPath.values.filter { $0.isShared && SharedTasks.cleanName(config.myName) != nil }
            .compactMap { listForPath[$0.relativePath] })
        if config.syncDailyNotes, pathForList[config.dailyNotesListName] == nil {
            pathForList[config.dailyNotesListName] = todayPath // fetched even before the first daily note exists
        }
        report.notesSynced = notesByPath.count

        /// Writes the changed notes. A note that changed on disk while the engine worked (the editor,
        /// another device) is reloaded and the engine's changes are applied to the fresh copy.
        func persist(_ path: String) throws {
            guard let note = notesByPath[path] else { return }
            do {
                notesByPath[path] = try vault.save(note)
            } catch VaultError.modifiedOnDisk {
                var fresh = try vault.loadNote(relativePath: path)
                for mutate in mutations[path] ?? [] { _ = mutate(&fresh) }
                notesByPath[path] = try vault.save(fresh)
                report.warnings.append("\(path) changed while syncing; the sync's changes were added to the new version.")
            }
        }

        var handledReminderIDs = Set<String>()
        /// Marker writes for imported reminders, done after the notes and state are saved.
        var pendingReminderUpdates: [ReminderRecord] = []

        // 2. Read Reminders; nothing is written yet. Every mapped list that exists, plus lists
        // that linked reminders were last seen in, so a renamed note finds its reminders.
        var remindersByID: [String: ReminderRecord] = [:]
        var remindersByMarker: [String: ReminderRecord] = [:]
        /// Every reminder that carries a mark, so two with the same mark are seen (hardening-10).
        var allByMarker: [String: [ReminderRecord]] = [:]
        var fetchedLists = Set<String>()
        func fetch(_ list: String) async throws {
            guard fetchedLists.insert(list).inserted else { return }
            for record in try await store.reminders(inList: list) {
                remindersByID[record.identifier] = record
                if let marker = Self.markerTaskID(in: record.notes) {
                    allByMarker[marker, default: []].append(record)
                    if remindersByMarker[marker] == nil { remindersByMarker[marker] = record }
                }
            }
        }
        let linkedLists = Set(state.links.values.map(\.listName)).filter { existingLists.contains($0) }
        for list in Set(pathForList.keys).union(linkedLists).sorted() where existingLists.contains(list) {
            try await fetch(list)
        }

        // Audit 20: a mark made up in this run is worked out from the note's place and the task's
        // words, so a task typed anew can come out with the mark of an old, completed reminder.
        // Linked to it, the new task would be ticked at once. A reminder completed at least a day
        // before the note was last written is such an old one: it stays as it is, and the task
        // gets another mark (the same one on every device). Anything nearer may be this very
        // task, done a moment ago while another line of the note was typed: it counts as done.
        for (id, path) in madeNow.sorted(by: { $0.key < $1.key }) {
            guard let old = remindersByMarker[id], old.isCompleted, var note = notesByPath[path],
                  let completed = old.completedAt, let written = writtenAt[path] ?? nil,
                  written.timeIntervalSince(completed) >= 86_400,
                  var task = note.tasks.first(where: { $0.id == id }), !task.isDone else { continue }
            let key = "\(path)\n\(Self.reminderTitle(for: task.title, parentPrefix: note.parentPrefix(for: task)))"
            task.id = TaskItem.steadyID(for: key, avoiding: allTaskIDs.union(remindersByMarker.keys))
            let assigned = task
            guard let newID = assigned.id, note.replace(task: assigned, previousID: id) else { continue }
            notesByPath[path] = note
            record(path) { $0.replace(task: assigned, previousID: id) }
            allTaskIDs.remove(id)
            allTaskIDs.insert(newID)
            assignedNow.remove(id)
            assignedNow.insert(newID)
        }

        // Index tasks by id (rebuilt after reconciliation so later steps see the current lines).
        var taskLocations: [String: (path: String, task: TaskItem)] = [:]
        func indexTasks() {
            taskLocations = [:]
            for (path, note) in notesByPath {
                for task in note.tasks {
                    if let id = task.id { taskLocations[id] = (path, task) }
                }
            }
        }
        indexTasks()

        // 2b. A linked reminder that is in none of those lists is not yet "deleted": the list may
        // have been renamed, or two lists share a name. Look for it everywhere, by its identifier
        // and by its mark, and follow it.
        let strays = state.links.sorted { $0.key < $1.key }.filter { taskID, link in
            taskLocations[taskID] != nil && remindersByID[link.reminderID] == nil && remindersByMarker[taskID] == nil
        }
        var foundElsewhere: [String: ReminderRecord] = [:]
        if !strays.isEmpty {
            foundElsewhere = try await store.findReminders(strays.map { ReminderLookup(taskID: $0.key, identifier: $0.value.reminderID) })
            for (taskID, record) in foundElsewhere {
                remindersByID[record.identifier] = record
                remindersByMarker[taskID] = record
            }
        }

        // The list a link was last seen in was renamed (by another device, after its note): the
        // reminders came along, but a link whose reminder is gone went on naming a list that is
        // not there, and nothing was ever decided about it. The note's present list takes over
        // when it is surely the same one: its identity, or another reminder of the note in it.
        // Without that proof (an account that is switched off, say) the link is left alone.
        for (taskID, link) in state.links where !existingLists.contains(link.listName) {
            guard let path = taskLocations[taskID]?.path, let list = listForPath[path], existingLists.contains(list) else { continue }
            let sameList = state.listIDs[link.listName].map { id in storeLists.contains { $0.id == id && $0.name == list } } ?? false
            guard sameList || state.links.values.contains(where: { other in
                other.taskID != taskID && taskLocations[other.taskID]?.path == path && remindersByID[other.reminderID]?.listName == list
            }) else { continue }
            state.links[taskID]?.listName = list
        }

        // 2b-2. Two reminders with the same mark (hardening-10): two devices each made one for
        // the same task before they saw the other's. The older one stays, so every device picks
        // the same one; without dates, the one linked here. A twin with the same title is
        // removed (a tick on it is kept); one with another title is somebody's own reminder
        // and becomes a task of its own instead. Decided here, done after the brake.
        var twinsToRemove: [ReminderRecord] = []
        var keepersToTick: [ReminderRecord] = []
        var looseTwins = Set<String>()
        for (marker, records) in allByMarker.sorted(by: { $0.key < $1.key }) where records.count > 1 && taskLocations[marker] != nil {
            let linkedID = state.links[marker]?.reminderID
            // Audit 49: a reminder that repeats leaves a completed one behind with the same mark
            // when it is ticked in Apple Reminders. Those are not twins: none is removed and no
            // tick is carried over. Without a link the open one is the task's.
            if records.contains(where: \.repeats) {
                if let open = records.first(where: { !$0.isCompleted }) { remindersByMarker[marker] = open }
                continue
            }
            let dated = records.allSatisfy { $0.createdAt != nil }
            let ordered = records.sorted { a, b in
                if dated, a.createdAt != b.createdAt { return (a.createdAt ?? .distantPast) < (b.createdAt ?? .distantPast) }
                if (a.identifier == linkedID) != (b.identifier == linkedID) { return a.identifier == linkedID }
                return a.identifier < b.identifier
            }
            var keeper = ordered[0]
            var tick = false
            for twin in ordered.dropFirst() {
                if Self.withoutDeadlineMark(Self.singleLine(twin.title)) == Self.withoutDeadlineMark(Self.singleLine(keeper.title)) {
                    if twin.isCompleted, !keeper.isCompleted {
                        keeper.isCompleted = true
                        keeper.completedAt = twin.completedAt ?? now()
                        tick = true
                    }
                    twinsToRemove.append(twin)
                    remindersByID[twin.identifier] = nil
                } else {
                    looseTwins.insert(twin.identifier)
                }
            }
            if tick { keepersToTick.append(keeper) }
            remindersByID[keeper.identifier] = keeper
            remindersByMarker[marker] = keeper
            if state.links[marker] != nil { state.links[marker]?.reminderID = keeper.identifier }
        }

        // 2b-3. A new note named like a Reminders list that PARAGON is not linked to
        // (hardening-14). A list is ours when its identity is the one remembered, when this
        // device linked reminders in it before identities were kept, or when a reminder in it
        // carries the mark of one of the note's tasks (another device made it). The inbox and
        // daily lists and a list named in the note's `reminders-list:` were chosen by the user.
        // Any other list with reminders of its own is joined only after a yes.
        var joins: [MassChangeSummary.ListJoin] = []
        var joinPlaces: [(list: String, path: String)] = []
        var keptApart: [(list: String, path: String)] = []
        for (list, path) in pathForList.sorted(by: { $0.key < $1.key }) where existingLists.contains(list) {
            guard let note = notesByPath[path], note.kind != .inbox, note.kind != .daily,
                  note.frontmatter.string("reminders-list") == nil else { continue }
            if let known = state.listIDs[list] {
                if storeLists.contains(where: { $0.name == list && $0.id == known }) { continue }
            } else if state.links.values.contains(where: { $0.listName == list }) {
                continue
            }
            let inList = remindersByID.values.filter { $0.listName == list }
            let own = Set(note.tasks.compactMap(\.id))
            if inList.contains(where: { Self.markerTaskID(in: $0.notes).map(own.contains) ?? false }) { continue }
            // Build 315, "Keep them apart": he said this list and this note are two different
            // things. The note is taken out of this run whole, whatever the list holds now:
            // nothing of it goes to Reminders, nothing of the list comes into it, no question.
            let ids = storeLists.filter { $0.name == list && !$0.id.isEmpty }.map(\.id)
            if ListsKeptApart.isKeptApart(name: list, ids: ids, deviceListIDs: existingListIDs,
                                          deviceID: deviceID, in: config.listsKeptApart) {
                keptApart.append((list, path))
                continue
            }
            let foreign = inList.filter { Self.markerTaskID(in: $0.notes) == nil }.count
            if foreign > 0 {
                joins.append(.init(noteTitle: note.title, listName: list, reminderCount: foreign, listID: ids.first ?? ""))
                joinPlaces.append((list, path))
            }
        }
        // Build 423: a clash holds only the note that clashes. Until this build one such note
        // stopped the whole sync, and every alarm with it. Without his yes the note is left out
        // of this run exactly like one kept apart; the rest goes on, and the app asks about it
        // afterwards. With his yes (`allowMassChanges`) it is joined, as before.
        if !allowMassChanges {
            for (join, place) in zip(joins, joinPlaces) {
                keptApart.append(place)
                let n = join.reminderCount
                report.notesLeftOut.append(.init(path: place.path, title: join.noteTitle, listName: place.list, usedBy: "",
                    reason: "Tasks not synced yet: Reminders already has a list called \u{201C}\(place.list)\u{201D} with \(n) reminder\(n == 1 ? "" : "s") of its own. Sync now asks what to do."))
            }
            report.listsToJoin = joins
        }
        for (list, path) in keptApart {
            pathForList[list] = nil
            listForPath[path] = nil
            notesByPath[path] = nil
            // Task ids this run gave its lines are not written: the note stays as it is.
            dirtyPaths.remove(path)
            mutations[path] = nil
            report.notesSynced -= 1
        }
        if !keptApart.isEmpty { indexTasks() }

        // 2c. Mapped lists that do not exist. When all of a note's reminders now live together in
        // one other list that no note uses, the list was renamed in Reminders: the note follows it
        // (`reminders-list:` in its frontmatter) and no empty list is made under the old name.
        var listsToCreate: [String] = []
        var renamesSeen: [String: SyncState.SeenRename] = [:]
        /// Audit 49: lists this device does not make in its first sync, because other devices
        /// have synced these notes: the list is most likely on its way to this device's
        /// Reminders, and a second one with the same name would stay. A later sync makes it: once
        /// Reminders has shown anything of PARAGON's, or after `listsWait`.
        var listsNotMadeYet = Set<String>()
        let otherDevicesSynced = notesByPath.values.contains { $0.tasks.contains { !assignedNow.contains($0.id ?? "") } }
        let remindersHasShown = !remindersByMarker.isEmpty
            || notesByPath.values.contains { $0.kind != .inbox && $0.kind != .daily && existingLists.contains(listForPath[$0.relativePath] ?? "") }
        let holdsLists = emptyMemory || state.listsHeldSince.map { !remindersHasShown && now().timeIntervalSince($0) < listsWait } ?? false
        for list in Set(pathForList.keys).subtracting(existingLists).sorted() {
            guard let path = pathForList[list] else { continue }
            let links = state.links.filter { taskLocations[$0.key]?.path == path }
            var homes = Set(links.keys.compactMap { foundElsewhere[$0]?.listName })
            // Seen at an earlier sync: its reminders are no longer "elsewhere" but in a list this
            // run has read, and the links name that list.
            if homes.isEmpty, let seen = state.listRenameSeen[path]?.name {
                homes = Set(links.compactMap { (remindersByID[$0.value.reminderID] ?? remindersByMarker[$0.key])?.listName })
                if homes != [seen] { homes = [] }
            }
            if let home = homes.first, homes.count == 1, existingLists.contains(home), pathForList[home] == nil,
               notesByPath[path] != nil, notesByPath[path]?.kind != .daily,
               links.values.allSatisfy({ $0.listName == list || $0.listName == state.listRenameSeen[path]?.name }) {
                pathForList[list] = nil
                pathForList[home] = path
                listForPath[path] = home
                for taskID in links.keys { state.links[taskID]?.listName = home }
                try await fetch(home)
                // Another device may have renamed the note, and the list after it, and only the
                // list has arrived here. Followed at once, but written into the note only when a
                // later sync still finds the note under its old name.
                let seen = state.listRenameSeen[path].flatMap { $0.name == home ? $0 : nil } ?? .init(name: home, since: now())
                renamesSeen[path] = seen
                guard state.listRenameSeen[path] == seen, now().timeIntervalSince(seen.since) >= goneGrace else { continue }
                renamesSeen[path] = nil
                notesByPath[path]?.frontmatter.set("reminders-list", home)
                dirtyPaths.insert(path)
                record(path) { $0.frontmatter.set("reminders-list", home); return true }
                report.warnings.append("\(path): the Reminders list \"\(list)\" is now called \"\(home)\"; the note follows it.")
            } else if holdsLists, otherDevicesSynced, !notesByPath.values.contains(where: { note in
                listForPath[note.relativePath] == list && !note.tasks.isEmpty
                    && note.tasks.allSatisfy { assignedNow.contains($0.id ?? "") }
            }) {
                listsNotMadeYet.insert(list)
            } else if config.createMissingLists {
                listsToCreate.append(list)
                fetchedLists.insert(list) // made below; a new list is empty
            }
        }

        if !listsNotMadeYet.isEmpty, !emptyMemory {
            report.warnings.append("\(listsNotMadeYet.count) Reminders list\(listsNotMadeYet.count == 1 ? " has" : "s have") not arrived on this device yet. If nothing comes within an hour, PARAGON makes \(listsNotMadeYet.count == 1 ? "it" : "them").")
        }

        /// Audit 23: the renamed note keeps the list under its old name, and says so.
        func keepOldListName(_ item: RenamedNote) {
            notesByPath[item.path]?.frontmatter.set("reminders-list", item.oldList)
            dirtyPaths.insert(item.path)
            record(item.path) { $0.frontmatter.set("reminders-list", item.oldList); return true }
            report.warnings.append("\(item.path) was renamed; its tasks stay in the Reminders list \"\(item.oldList)\".")
        }
        for item in renamed where item.pinsOldName && notesByPath[item.path] != nil { keepOldListName(item) }

        // 2d. The brake: count what this run would cancel or delete, with the same tests as
        // step 3 uses, and stop before anything is written when that is more than a handful.
        if !allowMassChanges {
            var summary = MassChangeSummary()
            var linkedPerList: [String: Int] = [:]
            var changesPerList: [String: Int] = [:]
            var cancelTitles: [String] = []
            var deleteTitles: [String] = []
            /// Audit 21: tasks he removed himself on this device are no surprise to ask about.
            var removedByHim = 0
            for (taskID, link) in state.links.sorted(by: { $0.key < $1.key }) {
                linkedPerList[link.listName, default: 0] += 1
                let reminder = remindersByID[link.reminderID] ?? remindersByMarker[taskID]
                if let location = taskLocations[taskID] {
                    guard restore == nil, !lastRestore.isComing,
                          reminder == nil, fetchedLists.contains(link.listName), !location.task.isDone,
                          !PutBackStamp.isNewer(in: notesByPath[location.path], than: link.lastSyncedAt, for: taskID),
                          reminderHasBeenGoneLongEnough(taskID, in: state) else { continue }
                    summary.tasksToCancel += 1
                    cancelTitles.append(location.task.title)
                } else if let reminder {
                    guard !reminder.isCompleted, !allTaskIDs.contains(taskID), loadedPaths.contains(link.notePath) else { continue }
                    // Build 331: only what this run would really delete (see `goneSince`).
                    guard hasBeenGoneLongEnough(taskID, in: state) else { continue }
                    guard restore == nil || isRemovedHere(taskID, state) else { continue }
                    summary.remindersToDelete += 1
                    deleteTitles.append(reminder.title)
                    if isRemovedHere(taskID, state) {
                        removedByHim += 1
                        continue
                    }
                } else {
                    continue
                }
                changesPerList[link.listName, default: 0] += 1
            }
            let mass = MassChangeSummary.needsConfirmation(total: summary.total - removedByHim,
                                                           perList: changesPerList.map { ($0.value, linkedPerList[$0.key] ?? 0) })
                || removedByHim > MassChangeSummary.mostRemovedHereWithoutAsking
            // Build 423: only a real mass change stops the run. A list clash alone holds its note.
            if mass {
                summary.exampleTitles = Array((cancelTitles + deleteTitles).prefix(5))
                summary.lists = changesPerList.keys.sorted()
                summary.listsToJoin = joins
                return .needsConfirmation(summary)
            }
        }
        for join in joins where allowMassChanges {
            report.warnings.append("The note \"\(join.noteTitle)\" was joined to the Reminders list \"\(join.listName)\", which was already there.")
        }

        // Ids are written before Reminders is changed, so a failure later cannot leave
        // reminders carrying ids no note knows about.
        // A note that was renamed or removed since it was read is left out of this run whole; its
        // links and reminders stay, and the next sync finds it at its new place.
        var vanishedPaths = Set<String>()
        try checkMayWrite()
        for path in dirtyPaths.sorted() {
            do { try persist(path) } catch {
                guard !CloudFiles.exists(vault.url(for: path)) || CloudFiles.presence(of: vault.url(for: path)) == .away else { throw error }
                vanishedPaths.insert(path)
                notesByPath[path] = nil
                listForPath[path] = nil
                pathForList = pathForList.filter { $0.value != path }
                mutations[path] = nil
                report.notesSynced -= 1
                report.warnings.append("\(path) was renamed or removed while syncing and was left alone.")
            }
        }
        dirtyPaths = []
        listsToCreate.removeAll { pathForList[$0] == nil }
        indexTasks()
        // Which list a renamed note is still in, until that list has the new name.
        state.renamedNoteLists = Dictionary(renamed.filter { !$0.pinsOldName }.map { ($0.path, $0.oldList) }, uniquingKeysWith: { a, _ in a })
        // A task that got its id in this run is from this device: it never waits for a reminder,
        // also not when this run fails before making one.
        state.waitingForReminder.formUnion(assignedNow)
        /// Two lists with one name: unmarked reminders in the one PARAGON is not linked to stay out.
        var otherListsLeftAlone = Set<String>()
        /// Paths of notes in Deleted, read once and only when a link points at a missing note.
        var deletedPaths: Set<String>?
        func isInDeleted(_ path: String) -> Bool {
            let paths = deletedPaths ?? Set(vault.deletedNotes().map(\.originalPath))
            deletedPaths = paths
            return paths.contains(path)
        }

        /// Audit 22: one write Apple Reminders refuses is reported and the rest goes on; until
        /// then it ended the whole run, at the same task every time. What was refused keeps its
        /// old link, so the next sync tries it again. No access at all still ends the run.
        func couldNotWrite(_ what: String, _ error: Error) throws {
            if error is CancellationError { throw error }
            if case SyncEngineError.stopped = error { throw error }
            if case RemindersStoreError.accessDenied = error { throw error }
            report.writesFailed += 1
            guard report.writesFailed <= 10 else { return }
            report.warnings.append("\"\(what)\" could not be synced (\(error.localizedDescription)). The next sync tries it again.")
        }

        /// The links before this run changed any.
        let linksBefore = state.links
        /// Audit 49: writes the notes one by one at the end of a run. A note that cannot be
        /// written gets its old links back: the sync must not remember a tick, a new title or a
        /// new line the note does not have, or the next run would undo it in Reminders.
        func persistNotesOrForget(writing: Bool = true) {
            for path in dirtyPaths.sorted() {
                do {
                    // Build 425 (SYNC-5): a run that was stopped writes no note from what it
                    // read long ago; the links go back, so the next run does it afresh.
                    guard writing else { throw SyncEngineError.stopped(.tookTooLong) }
                    try persist(path)
                    // Build 425 (SYNC-3): a line he changed meanwhile kept his words. Its link
                    // stays as it was, so the next sync sees both changes and settles them.
                    for id in (changedMeanwhile[path] ?? []).sorted() {
                        state.links[id] = linksBefore[id]
                        report.warnings.append("\(path): a task line was changed while syncing and was left as you wrote it; the next sync settles it.")
                    }
                    changedMeanwhile[path] = nil
                } catch SyncEngineError.stopped {
                    let ids = Set(state.links.filter { $0.value.notePath == path }.keys)
                        .union(linksBefore.filter { $0.value.notePath == path }.keys)
                    for id in ids { state.links[id] = linksBefore[id] }
                    pendingReminderUpdates.removeAll { update in
                        Self.markerTaskID(in: update.notes).map { ids.contains($0) && linksBefore[$0] == nil } ?? false
                    }
                } catch {
                    report.writesFailed += 1
                    if error as? VaultError == .noteNotFound(path) {
                        report.warnings.append("\(path) was renamed or removed while syncing and was left alone.")
                    } else {
                        report.warnings.append("\(path) could not be written (\(error.localizedDescription)). The next sync tries it again.")
                    }
                    let ids = Set(state.links.filter { $0.value.notePath == path }.keys)
                        .union(linksBefore.filter { $0.value.notePath == path }.keys)
                    for id in ids { state.links[id] = linksBefore[id] }
                    pendingReminderUpdates.removeAll { update in
                        Self.markerTaskID(in: update.notes).map { ids.contains($0) && linksBefore[$0] == nil } ?? false
                    }
                }
            }
            dirtyPaths = []
        }

        do {
            /// Lists that could not be made: their tasks wait for the next sync.
            var listsNotMade = listsNotMadeYet
            for list in listsToCreate {
                do { try await write.ensureList(named: list) } catch {
                    try couldNotWrite(list, error)
                    listsNotMade.insert(list)
                }
            }

            // The twins found in 2b-2: a tick moves to the one that stays, the other goes.
            var marksNotTicked = Set<String>()
            for keeper in keepersToTick {
                do { try await write.update(keeper) } catch {
                    try couldNotWrite(keeper.title, error)
                    if let mark = Self.markerTaskID(in: keeper.notes) { marksNotTicked.insert(mark) }
                }
            }
            for twin in twinsToRemove {
                // The tick did not reach the one that stays: this one still holds it.
                if let mark = Self.markerTaskID(in: twin.notes), marksNotTicked.contains(mark) { continue }
                do { try await write.delete(identifier: twin.identifier) } catch {
                    try couldNotWrite(twin.title, error)
                    continue
                }
                report.remindersDeleted += 1
                report.warnings.append("\"\(twin.title)\" was in Reminders twice; the extra one was removed.")
            }

            /// `Parent › Child` prefix for subtasks, nil for top-level tasks.
            func parentPrefix(_ path: String, _ task: TaskItem) -> String? {
                notesByPath[path]?.parentPrefix(for: task)
            }

            /// Applies a change to a note in memory and remembers it. Nothing is marked dirty when
            /// the change did not apply (the task is gone) or changed nothing.
            func updateNote(_ path: String, _ mutate: @escaping (inout Note) -> Bool) {
                guard var note = notesByPath[path] else { return }
                let before = note.body
                guard mutate(&note), note.body != before else { return }
                notesByPath[path] = note
                dirtyPaths.insert(path)
                record(path, mutate)
            }

            /// Audit 20: a link made for the first time has no "last time" to compare with. A
            /// reminder changed after the note was last written is the newer of the two. Anything
            /// else cannot be told (the note may have been written for another line).
            func isNewer(_ reminder: ReminderRecord, than path: String) -> Bool {
                guard let changed = reminder.lastModified, let written = writtenAt[path] ?? nil else { return false }
                return changed > written
            }

            /// Open reminders left behind by notes that are gone for good, per note.
            var leftByGoneNotes: [String: Int] = [:]
            /// Open reminders whose task is not in the restored notes, per list.
            var leftByRestore: [String: Int] = [:]
            let deletedNotesComing = deletedNotesStillComing()
            let notesFoundGoneEarlier = Set(state.noteGoneSince.keys)

            // 3. Reconcile existing links.
            for (taskID, link) in state.links.sorted(by: { $0.key < $1.key }) {
                let location = taskLocations[taskID]
                let reminder = remindersByID[link.reminderID] ?? remindersByMarker[taskID]
                if location == nil, vanishedPaths.contains(link.notePath) {
                    if let reminder { handledReminderIDs.insert(reminder.identifier) }
                    continue
                }

                switch (location, reminder) {
                case let (location?, reminder?):
                    handledReminderIDs.insert(reminder.identifier)
                    state.reminderGoneSince[taskID] = nil
                    let listName = listForPath[location.path] ?? link.listName
                    do {
                        state.links[taskID] = try await reconcile(task: location.task, at: location.path, listName: listName,
                                                                  parentPrefix: parentPrefix(location.path, location.task),
                                                                  reminder: reminder, link: link, restoredAt: restore?.at,
                                                                  report: &report, updateNote: updateNote)
                    } catch {
                        try couldNotWrite(location.task.title, error)
                    }
                case let (location?, nil):
                    guard fetchedLists.contains(link.listName) else {
                        // The list it lived in was not looked at (it is gone, or not readable now):
                        // that is not evidence the reminder was deleted. Leave the task and the link,
                        // and a wait that had begun starts afresh when the list is back.
                        state.reminderGoneSince[taskID] = nil
                        report.warnings.append("\(location.path): \"\(location.task.title)\" was last seen in the Reminders list \"\(link.listName)\", which is not available; left unchanged.")
                        continue
                    }
                    // The list of restores is still coming from iCloud: nothing is decided yet.
                    if lastRestore.isComing { continue }
                    // The task came back with a restore after its reminder had gone: it stays, and
                    // step 4 gives it a new one. At once on the device that restored; the others
                    // leave it one more sync, or each would make one.
                    if restore != nil, !location.task.isDone {
                        state.links[taskID] = nil
                        if restoredHere { state.waitingForReminder.insert(taskID) }
                        continue
                    }
                    // Build 425 (HAND-1): the note was removed with its reminders on another
                    // device and put back since this device last synced the task (the note
                    // says so, `put-back:`). The missing reminder is that removal, not his
                    // wish to cancel: the task stays open, the old link goes, and a reminder
                    // is made like for any task that came from another device.
                    if !location.task.isDone, PutBackStamp.isNewer(in: notesByPath[location.path], than: link.lastSyncedAt, for: taskID) {
                        state.links[taskID] = nil
                        state.reminderGoneSince[taskID] = nil
                        continue
                    }
                    // Reminder deleted in Apple Reminders: cancel the task instead of deleting the user's text.
                    // Audit 24a: not at the first sync that misses it. The task may have been removed
                    // on another device, whose note without the line has not arrived here yet.
                    if !location.task.isDone {
                        guard reminderHasBeenGoneLongEnough(taskID, in: state) else {
                            if state.reminderGoneSince[taskID] == nil { state.reminderGoneSince[taskID] = now() }
                            report.tasksWaitingToCancel += 1
                            continue
                        }
                        let task = location.task
                        updateNote(location.path, whileAsRead(task, at: location.path) { note in
                            var t = task
                            t.markCancelled()
                            return note.replace(task: t)
                        })
                        report.tasksCancelled += 1
                    }
                    state.links[taskID] = nil
                case let (nil, reminder?):
                    handledReminderIDs.insert(reminder.identifier)
                    if allTaskIDs.contains(taskID) {
                        // The task moved to a note that is not synced (archived, sync: false). Leave the reminder alone.
                        // Build 425 (SYNC-2): but a task of an ARCHIVED project must not go on
                        // ringing. Only the alarm PARAGON set itself goes (`ownAlarm`, as this
                        // device saw it); his own alarms and the reminder stay. A project
                        // that is put back gets the alarm again through the mark (step 4).
                        if !reminder.isCompleted, archivedTaskIDs.contains(taskID),
                           !ArchivedAlarms.isTheOthers(reminder, sharedLists: sharedLists),
                           let quieter = ArchivedAlarms.without(own: link.ownAlarm, in: reminder) {
                            do {
                                try await write.update(quieter)
                                report.alarmsTakenOff += 1
                            } catch {
                                // The link stays, so the next sync tries again.
                                try couldNotWrite(reminder.title, error)
                                continue
                            }
                        }
                        state.links[taskID] = nil
                    } else if restore != nil, loadedPaths.contains(link.notePath), !isRemovedHere(taskID, state) {
                        // Made after the copy, so it is not in the restored note. That is no
                        // removal of his: the reminder stays, and its mark links it again.
                        state.links[taskID] = nil
                        if !reminder.isCompleted { leftByRestore[reminder.listName, default: 0] += 1 }
                    } else if loadedPaths.contains(link.notePath) {
                        // The note was read and the task line is gone: deleted — or moved to a
                        // note whose new text iCloud has not brought yet (build 331). The first
                        // sync that sees it only writes the time down; the reminder goes when a
                        // later sync, `goneGrace` on, still finds the task nowhere.
                        guard hasBeenGoneLongEnough(taskID, in: state) else {
                            if state.goneSince[taskID] == nil { state.goneSince[taskID] = now() }
                            report.remindersWaitingToGo += 1
                            continue
                        }
                        do { try await write.delete(identifier: reminder.identifier) } catch {
                            try couldNotWrite(reminder.title, error)
                            continue
                        }
                        report.remindersDeleted += 1
                        state.links[taskID] = nil
                    } else if isInDeleted(link.notePath) {
                        // The note is in Deleted: keep the reminder, forget the link, say nothing.
                        // Putting the note back links it again through the mark on the reminder.
                        state.links[taskID] = nil
                    } else if !CloudFiles.exists(vault.url(for: link.notePath)), vault.notesWaitingForCloud.isEmpty, !deletedNotesComing {
                        // Audit 24b: no file and no iCloud placeholder, nothing on its way and no
                        // such note in Deleted: the note is gone (removed in the Finder, say).
                        // After the same wait the link is forgotten and it is said once. The
                        // reminder STAYS, as for a note in Deleted: a missing file is no proof
                        // that he wants his reminders gone, and the mark links it again.
                        let since = state.noteGoneSince[link.notePath] ?? now()
                        state.noteGoneSince[link.notePath] = since
                        guard now().timeIntervalSince(since) >= goneGrace, notesFoundGoneEarlier.contains(link.notePath) else {
                            report.remindersWaitingToGo += 1
                            continue
                        }
                        state.links[taskID] = nil
                        if !reminder.isCompleted { leftByGoneNotes[link.notePath, default: 0] += 1 }
                    } else {
                        // The note itself is missing or unreadable (not downloaded yet, moved away):
                        // keep the reminder and the link until the note is seen again.
                        report.warnings.append("\(link.notePath) is missing or unreadable; its reminder \"\(reminder.title)\" was kept.")
                    }
                case (nil, nil):
                    state.links[taskID] = nil
                }
            }
            for (path, count) in leftByGoneNotes.sorted(by: { $0.key < $1.key }) {
                report.warnings.append("\(path) is no longer in your notes folder. Its \(count) open reminder\(count == 1 ? " stays" : "s stay") in Apple Reminders; remove \(count == 1 ? "it" : "them") there if you do not need \(count == 1 ? "it" : "them").")
            }
            for (list, count) in leftByRestore.sorted(by: { $0.key < $1.key }) {
                report.warnings.append("\(count) open reminder\(count == 1 ? "" : "s") in the Reminders list \"\(list)\" \(count == 1 ? "is" : "are") not in the notes you restored. \(count == 1 ? "It stays" : "They stay") in Apple Reminders.")
            }

            indexTasks()

            // 4a. An open task that came with a mark but has no link and no reminder in its list
            // was made on another device (hardening-10). Its reminder may be in another list, so
            // look everywhere; and it may not have arrived yet, so the first sync that sees the
            // task only notes it, and the next one makes the reminder if there still is none.
            let arrived = taskLocations.sorted { $0.key < $1.key }.filter { taskID, location in
                state.links[taskID] == nil && remindersByMarker[taskID] == nil && !location.task.isDone && !assignedNow.contains(taskID)
            }
            if !arrived.isEmpty {
                for (taskID, record) in try await store.findReminders(arrived.map { ReminderLookup(taskID: $0.key, identifier: "") })
                where !handledReminderIDs.contains(record.identifier) {
                    remindersByID[record.identifier] = record
                    remindersByMarker[taskID] = record
                }
            }

            // 4. Tasks without a link: match by marker, else create a reminder for open tasks.
            for (taskID, location) in taskLocations.sorted(by: { $0.key < $1.key }) where state.links[taskID] == nil {
                var listName = listForPath[location.path] ?? ""
                if let reminder = remindersByMarker[taskID], !handledReminderIDs.contains(reminder.identifier) {
                    handledReminderIDs.insert(reminder.identifier)
                    // Its own list has not arrived here yet: nothing is moved meanwhile.
                    if listsNotMade.contains(listName) { listName = reminder.listName }
                    let provisional = TaskLink(taskID: taskID, reminderID: reminder.identifier, notePath: location.path, listName: listName,
                                               lastTaskFingerprint: "", lastReminderFingerprint: "", lastSyncedAt: now())
                    do {
                        state.links[taskID] = try await reconcile(task: location.task, at: location.path, listName: listName,
                                                                  parentPrefix: parentPrefix(location.path, location.task),
                                                                  reminder: reminder, link: provisional,
                                                                  remindersIsNewer: isNewer(reminder, than: location.path),
                                                                  restoredAt: restore?.at,
                                                                  report: &report, updateNote: updateNote)
                    } catch {
                        try couldNotWrite(location.task.title, error)
                    }
                    continue
                }
                guard !location.task.isDone else { continue }
                guard state.waitingForReminder.contains(taskID) else {
                    state.waitingForReminder.insert(taskID)
                    report.tasksNotedForNextRun += 1
                    continue
                }
                guard !listsNotMade.contains(listName) else { continue }
                let prefix = parentPrefix(location.path, location.task)
                var draft = ReminderRecord(listName: listName, listID: knownListIDs[listName] ?? "", title: location.task.title)
                apply(task: location.task, to: &draft, listName: listName, parentPrefix: prefix)
                // Build 423: born with PARAGON's own alarm (09:00, or the task's time).
                draft.alarms = settledAlarms(of: draft, for: location.task, lastOwn: nil)
                let created: ReminderRecord
                do { created = try await write.create(draft) } catch {
                    try couldNotWrite(location.task.title, error)
                    continue
                }
                handledReminderIDs.insert(created.identifier)
                report.remindersCreated += 1
                if !draft.alarms.isEmpty { report.alarmsSet += 1 }
                var made = TaskLink(taskID: taskID, reminderID: created.identifier, notePath: location.path, listName: listName,
                                    lastTaskFingerprint: Self.fingerprint(location.task, parentPrefix: prefix),
                                    lastReminderFingerprint: Self.fingerprint(Alarms.withoutOwnNine(created, for: location.task)),
                                    lastSyncedAt: now())
                noteAlarms(of: created, for: location.task, in: &made)
                state.links[taskID] = made
            }

            // 5. Reminders without a link: import into the note that owns the list.
            for found in remindersByID.values.sorted(by: { $0.identifier < $1.identifier }) where !handledReminderIDs.contains(found.identifier) {
                let reminder = inThisTimeZone(found)
                // An alarm before a deadline is never taken in as a task, whatever list it is in.
                guard Alarms.deadlineKey(inNotes: found.notes) == nil else { continue }
                guard var path = pathForList[reminder.listName] else { continue }
                if let ours = knownListIDs[reminder.listName], existingListIDs.contains(ours),
                   !reminder.listID.isEmpty, reminder.listID != ours {
                    otherListsLeftAlone.insert(reminder.listName)
                    continue
                }
                var theirID: String?
                if let mark = Self.markerTaskID(in: reminder.notes), !looseTwins.contains(reminder.identifier) {
                    // Marked by PARAGON but not linked here and not in any note this device can see.
                    // That happens on a fresh device before the notes arrive; never delete on that basis.
                    // Build 361: in a shared list, a task from the OTHER person's folder is taken in,
                    // under its own id, so both folders hold the same line.
                    guard sharedLists.contains(reminder.listName),
                          SharedTasks.takesIn(markID: mark, knownIDs: allTaskIDs, noteShared: true,
                                              from: SharedTasks.from(inNotes: reminder.notes), me: config.myName) else { continue }
                    theirID = mark
                }
                if reminder.isCompleted && !config.importCompletedReminders { continue }

                if config.syncDailyNotes, reminder.listName == config.dailyNotesListName {
                    // Reminders added to the daily list belong in today's note, created on demand.
                    if notesByPath[todayPath] == nil {
                        // Audit finding 31: not made while the folder's list is still coming.
                        // The reminder stays where it is and the next sync takes it in.
                        if vault.isArriving, !CloudFiles.exists(vault.url(for: todayPath)) { continue }
                        do { notesByPath[todayPath] = try vault.dailyNote(for: DateOnly(now())) } catch {
                            try couldNotWrite(reminder.title, error)
                            continue
                        }
                        listForPath[todayPath] = reminder.listName
                    }
                    pathForList[reminder.listName] = todayPath
                    path = todayPath
                }

                // After a vault switch the link memory can be missing: before writing a NEW line,
                // look for a task in that note with the same words that no reminder owns, and
                // link to it instead (two devices adding the same words must not double up).
                let words = Self.sameWords(Self.taskTitle(fromReminderTitle: reminder.title, parentPrefix: nil))
                // Not for the other person's task (build 361): it keeps its own id, or the two
                // folders would write two different marks into one reminder, turn about.
                if theirID == nil, !words.isEmpty,
                   let twin = notesByPath[path]?.tasks.first(where: { candidate in
                       guard let candidateID = candidate.id, state.links[candidateID] == nil,
                             remindersByMarker[candidateID] == nil, !candidate.isSubtask,
                             candidate.isDone == reminder.isCompleted else { return false }
                       return Self.sameWords(candidate.title) == words
                   }), let twinID = twin.id {
                    handledReminderIDs.insert(reminder.identifier)
                    let provisional = TaskLink(taskID: twinID, reminderID: reminder.identifier, notePath: path, listName: reminder.listName,
                                               lastTaskFingerprint: "", lastReminderFingerprint: "", lastSyncedAt: now())
                    do {
                        state.links[twinID] = try await reconcile(task: twin, at: path, listName: reminder.listName,
                                                                  parentPrefix: nil, reminder: found, link: provisional,
                                                                  remindersIsNewer: isNewer(reminder, than: path), report: &report, updateNote: updateNote)
                    } catch {
                        try couldNotWrite(reminder.title, error)
                    }
                    continue
                }

                let id = theirID ?? TaskItem.steadyID(for: "\(path)\n\(reminder.title)", avoiding: allTaskIDs)
                allTaskIDs.insert(id)

                var task = TaskItem(title: Self.taskTitle(fromReminderTitle: reminder.title, parentPrefix: nil), id: id)
                apply(reminder: reminder, to: &task)
                // A reminder that comes in new with a deadline written in its title keeps it,
                // as the task's deadline.
                task.deadline = Self.deadlineMark(inReminderTitle: reminder.title).flatMap(DateOnly.init)
                task = TaskParser.normalized(task)
                var appended = task
                let toAppend = task
                updateNote(path) { note in
                    // On a newer copy of the note that already has the line: not a second time.
                    if note.tasks.contains(where: { $0.id == toAppend.id }) { return false }
                    appended = note.append(task: toAppend)
                    return true
                }
                report.tasksCreated += 1

                var updated = reminder
                updated.notes = Self.notes(reminder.notes, withMarkerFor: id)
                pendingReminderUpdates.append(updated)

                var taken = TaskLink(taskID: id, reminderID: reminder.identifier, notePath: path, listName: reminder.listName,
                                     lastTaskFingerprint: Self.fingerprint(appended),
                                     lastReminderFingerprint: Self.fingerprint(updated), lastSyncedAt: now())
                // Build 423: what it rings with today; the next sync adds PARAGON's own alarm.
                noteAlarms(of: reminder, for: appended, in: &taken)
                state.links[id] = taken
            }
            for list in otherListsLeftAlone.sorted() {
                report.warnings.append("There are two Reminders lists called \"\(list)\". PARAGON uses the one it is linked to and leaves the other alone.")
            }

            // 5b. Audit 23: the list of a renamed note gets the note's new name. Last, so every
            // step above saw one name; the reminders and their list stay the same ones.
            for item in renamed {
                guard let listID = item.renameListID, notesByPath[item.path] != nil else { continue }
                do { try await write.renameList(id: listID, from: item.oldList, to: item.newList) } catch {
                    if error is CancellationError { throw error }
                    if case SyncEngineError.stopped = error { throw error }
                    // Not for good: the tasks stay in the old list and the next sync tries again.
                    report.warnings.append("The Reminders list \"\(item.oldList)\" could not be renamed to \"\(item.newList)\" (\(error.localizedDescription)). Its tasks stay where they are; the next sync tries it again.")
                    continue
                }
                for id in state.links.keys where state.links[id]?.listName == item.oldList { state.links[id]?.listName = item.newList }
                state.renamedNoteLists[item.path] = nil
                state.listIDs[item.oldList] = nil
                state.listIDs[item.newList] = listID
                listForPath[item.path] = item.newList
                for id in remindersByID.keys where remindersByID[id]?.listName == item.oldList { remindersByID[id]?.listName = item.newList }
                for i in pendingReminderUpdates.indices where pendingReminderUpdates[i].listName == item.oldList {
                    pendingReminderUpdates[i].listName = item.newList
                }
                report.warnings.append("The Reminders list \"\(item.oldList)\" is now called \"\(item.newList)\", like its note.")
            }

            // 5b2. Build 425 (review 3): the open, dated tasks of archived notes do not ring,
            // whichever device archived them and whatever this device remembers. Their
            // reminders are found by the mark, and PARAGON's own alarm comes off (another
            // device that has not got the archive yet may have put it back). Looked at when
            // the set of such tasks changes and once an hour, at most a few writes a run.
            let quiet = ArchivedAlarms.tasks(in: allNotes, synced: Set(taskLocations.keys), now: now(), zone: timeZone)
            if quiet.isEmpty {
                state.archivedQuietSeen = []
                state.archivedQuietAt = nil
            } else if vault.notesWaitingForCloud.isEmpty,
                      ArchivedAlarms.looksNow(Set(quiet.keys), seen: state.archivedQuietSeen, lastLooked: state.archivedQuietAt, now: now()),
                      let found = try? await store.findReminders(quiet.keys.sorted().map { ReminderLookup(taskID: $0, identifier: "") }) {
                var taken = 0, settled = true
                for (taskID, reminder) in found.sorted(by: { $0.key < $1.key }) where !reminder.isCompleted {
                    guard let task = quiet[taskID], !ArchivedAlarms.isTheOthers(reminder, sharedLists: sharedLists),
                          let quieter = ArchivedAlarms.without(own: Alarms.own(in: reminder.alarms, for: task, zone: timeZone), in: reminder) else { continue }
                    guard taken < ArchivedAlarms.mostPerRun else { settled = false; break }
                    do {
                        try await write.update(quieter)
                        taken += 1
                        report.alarmsTakenOff += 1
                    } catch {
                        try couldNotWrite(reminder.title, error)
                        settled = false
                    }
                }
                state.archivedQuietSeen = settled ? Set(quiet.keys) : []
                state.archivedQuietAt = settled ? now() : nil
            }

            // 5c. Build 423: the alarms 7 days and 1 day before each project's deadline.
            try await settleDeadlineAlarms(notes: allNotes, noteLists: Set(listForPath.values), holdsList: holdsLists && otherDevicesSynced, state: &state, report: &report)
        } catch {
            // Keep what was achieved so far; the next run continues from here instead of redoing it.
            if case SyncEngineError.stopped = error { persistNotesOrForget(writing: false) } else { persistNotesOrForget() }
            try? vault.save(syncState: state, deviceID: deviceID)
            throw error
        }

        // 6. Persist notes and state first, then the marker writes that depend on them.
        // Build 425 (review 1): a run that was held still writes no note either. Its ticks and
        // the lines it took in were read long ago; the links go back and the next run does it.
        do { try checkMayWrite() } catch {
            persistNotesOrForget(writing: false)
            try? vault.save(syncState: state, deviceID: deviceID)
            throw error
        }
        persistNotesOrForget()
        if report.writesFailed > 10 { report.warnings.append("\(report.writesFailed) changes in all could not be written this time.") }
        state.lastRun = now()
        // Any device that finishes a sync with this restore in view is done with it.
        if let seen = lastRestore.shown, seen.isSettled(notesWaiting: vault.notesWaitingForCloud.count, now: now()) {
            state.settledRestore = seen.id
        }
        state.listRenameSeen = renamesSeen
        state.listsHeldSince = listsNotMadeYet.isEmpty ? nil : (state.listsHeldSince ?? now())
        // What he removed himself and Reminders refused to give up is still his own removal.
        report.removalsNotDone = removedHere.filter { state.links[$0] != nil && !allTaskIDs.contains($0) }
        indexTasks()
        // Build 425 (SYNC-4): the next line of a repeat this run wrote is from this device.
        state.waitingForReminder.formUnion(insertedNow)
        // Kept until their reminders are gone; one that stands in a note again is no longer meant.
        state.takenBack = state.takenBack.filter { state.links[$0] != nil && !allTaskIDs.contains($0) }.union(takenBackNow)
        state.waitingForReminder = state.waitingForReminder.filter { taskID in
            state.links[taskID] == nil && taskLocations[taskID].map { !$0.task.isDone } ?? false
        }
        // Build 331: a task that turned up again, or whose link is settled, is no longer "gone".
        state.goneSince = state.goneSince.filter { taskID, _ in
            state.links[taskID] != nil && taskLocations[taskID] == nil
        }
        // Audit 24, the same for a reminder and for a whole note.
        state.reminderGoneSince = state.reminderGoneSince.filter { taskID, _ in
            state.links[taskID] != nil && taskLocations[taskID].map { !$0.task.isDone } ?? false
        }
        let linkedPaths = Set(state.links.values.map(\.notePath))
        state.noteGoneSince = state.noteGoneSince.filter { path, _ in linkedPaths.contains(path) && !loadedPaths.contains(path) }
        // Remember each mapped list by its own identity (hardening-14). When two share the name,
        // the one a linked reminder is in.
        if let lists = try? await store.lists() {
            let mapped = Set(listForPath.values)
            for list in mapped {
                let ids = lists.filter { $0.name == list && !$0.id.isEmpty }.map(\.id)
                if let known = state.listIDs[list], ids.contains(known) { continue }
                let linkedIDs = Set(state.links.values.map(\.reminderID))
                let home = remindersByID.values.sorted { $0.identifier < $1.identifier }
                    .first { $0.listName == list && linkedIDs.contains($0.identifier) && ids.contains($0.listID) }?.listID
                state.listIDs[list] = home ?? ids.first
            }
            let linkedNames = Set(state.links.values.map(\.listName))
            state.listIDs = state.listIDs.filter { mapped.contains($0.key) || linkedNames.contains($0.key) }
        }
        try vault.save(syncState: state, deviceID: deviceID)
        for updated in pendingReminderUpdates {
            do {
                try await write.update(updated)
            } catch {
                // Stopped: none of the others would be written either, and it is no fault.
                if case SyncEngineError.stopped = error { break }
                // The link exists; the next run puts the marker on the reminder through reconcile.
                report.warnings.append("Could not tag the reminder \"\(updated.title)\"; it will be retried.")
            }
        }
        report.finishedAt = now()
        return .finished(report)
    }

    // MARK: Notes that go to Deleted

    /// The open reminders that belong to a note, wherever they are in Reminders: the ones this
    /// device linked to it and the ones that carry the mark of one of its tasks. For asking
    /// "delete its reminders too?" only when there is something to delete.
    public func openLinkedReminders(of note: Note) async throws -> [ReminderRecord] {
        let state = try vault.loadSyncState(deviceID: deviceID)
        return try await linkedReminders(of: note, in: state).filter { !$0.isCompleted }
    }

    /// Call when a note goes to Deleted. Deletes its open reminders or keeps them, and in both
    /// cases forgets its links, so later syncs have nothing to warn about. Completed reminders
    /// always stay. A note put back links again through the mark on the reminders that were kept;
    /// its open tasks get new reminders when the old ones were deleted.
    /// Returns how many reminders were deleted.
    @discardableResult
    public func releaseReminders(of note: Note, _ choice: LinkedReminderChoice) async throws -> Int {
        var state = try vault.loadSyncState(deviceID: deviceID)
        var deleted = 0
        if choice == .delete {
            for reminder in try await linkedReminders(of: note, in: state) where !reminder.isCompleted {
                try await write.delete(identifier: reminder.identifier)
                deleted += 1
            }
        }
        let taskIDs = Set(note.tasks.compactMap(\.id))
        let before = state.links.count
        state.links = state.links.filter { $0.value.notePath != note.relativePath && !taskIDs.contains($0.key) }
        if state.links.count != before { try vault.save(syncState: state, deviceID: deviceID) }
        return deleted
    }

    private func linkedReminders(of note: Note, in state: SyncState) async throws -> [ReminderRecord] {
        var wanted: [String: ReminderLookup] = [:]
        for (taskID, link) in state.links where link.notePath == note.relativePath {
            wanted[taskID] = ReminderLookup(taskID: taskID, identifier: link.reminderID)
        }
        for taskID in note.tasks.compactMap(\.id) where wanted[taskID] == nil {
            wanted[taskID] = ReminderLookup(taskID: taskID, identifier: state.links[taskID]?.reminderID ?? "")
        }
        guard !wanted.isEmpty else { return [] }
        let found = try await store.findReminders(wanted.values.sorted { $0.taskID < $1.taskID })
        var seen = Set<String>()
        return found.values.filter { seen.insert($0.identifier).inserted }.sorted { $0.identifier < $1.identifier }
    }

    // MARK: Reconciliation

    private func reconcile(task: TaskItem, at path: String, listName: String, parentPrefix: String?,
                           reminder found: ReminderRecord, link: TaskLink, remindersIsNewer: Bool = false, restoredAt: Date? = nil,
                           report: inout SyncReport, updateNote: (String, @escaping (inout Note) -> Bool) -> Void) async throws -> TaskLink {
        var task = task
        // Build 423: PARAGON's own 09:00 never comes back into the note as a time of day.
        let reminder = Alarms.withoutOwnNine(found, for: task)
        let firstLink = link.lastTaskFingerprint.isEmpty
        // After a restore the note is what counts: an old tick or an old title in Reminders is
        // not taken over. What he changed in Reminders since the restore is his, as ever.
        let restoredNoteWins = restoredAt.map { (reminder.lastModified ?? .distantPast) <= $0 } ?? false
        // Build 426 (FUZZ-9): only the tick is new, and another device has had it before.
        var tookTheTickOff = false
        if !firstLink, !restoredNoteWins, reminder.isCompleted, !task.isDone,
           Self.fingerprint(task, parentPrefix: parentPrefix) == link.lastTaskFingerprint,
           TickCarry.wasOpen(link.lastReminderFingerprint) == true {
            switch foundTick(task.id, tickedAt: reminder.completedAt, link: link) {
            case .new: break
            case .leaveToTheOther:
                var held = link
                held.holdTick(at: now())
                return held
            case .takenOffHere: tookTheTickOff = true
            }
        }
        // Build 425 (FUZZ-5, FUZZ-6): a tick made in Reminders since this device last looked is
        // carried over on its own before words and dates are compared: it is ticked there,
        // open here, this device remembers it open there, and no other device has seen the
        // tick (else the open line is his own doing: he took the tick off again). Before, a
        // date or words changed in PARAGON meanwhile made "the note wins" take the tick off.
        var onlyTheTickCame = false
        let carriesTick = !firstLink && !restoredNoteWins && reminder.isCompleted && !task.isDone
            && Self.fingerprint(task, parentPrefix: parentPrefix) != link.lastTaskFingerprint
            && TickCarry.wasOpen(link.lastReminderFingerprint) == true
            && !tickSeenElsewhere(task.id, tickedAt: reminder.completedAt)
        if carriesTick {
            var unticked = reminder
            unticked.isCompleted = false
            onlyTheTickCame = Self.fingerprint(unticked) == link.lastReminderFingerprint
        }
        if (firstLink && !remindersIsNewer && !restoredNoteWins && reminder.isCompleted && !task.isDone) || carriesTick {
            // A tick on either side is kept, whichever words win below.
            let open = task
            task.markDone(at: reminder.completedAt ?? now())
            task = TaskParser.normalized(task)
            let ticked = task
            let next = open.nextOccurrence(completedOn: DateOnly(reminder.completedAt ?? now()))
            updateNote(path, whileAsRead(open, at: path, tick: reminder.completedAt ?? now()) { [unowned self] note in
                guard note.replace(task: ticked) else { return false }
                if let next {
                    var done = ticked
                    done.lineIndex = note.tasks.first { $0.id != nil && $0.id == ticked.id }?.lineIndex ?? ticked.lineIndex
                    self.insertedNow.formUnion(note.writeNextTime(next, after: done).marks)
                }
                return true
            })
            report.tasksUpdated += 1
        }
        let taskFP = Self.fingerprint(task, parentPrefix: parentPrefix)
        let reminderFP = Self.fingerprint(reminder)
        let taskChanged = taskFP != link.lastTaskFingerprint
        // Nothing but the tick came from Reminders, and it is in the note now: no conflict.
        let reminderChanged = reminderFP != link.lastReminderFingerprint && !onlyTheTickCame
        let listChanged = reminder.listName != listName
        var newLink = link
        newLink.notePath = path
        newLink.listName = listName
        newLink.lastSyncedAt = now()
        newLink.tickHeldSince = nil
        newLink.tickHeldLast = nil
        newLink.tickHeldFor = nil

        if !taskChanged && !reminderChanged && !listChanged && Self.markerTaskID(in: reminder.notes) == task.id
            && !needsFromLine(reminder, listName: listName) {
            // Build 423: nothing to settle but the alarm. It is set when the reminder has none
            // for the task's day, and put back when another device took it off.
            var settled = reminder
            settled.alarms = settledAlarms(of: reminder, for: task, lastOwn: lastOwn(of: link, in: found), found: found)
            var held = reminder
            if settled.alarms != reminder.alarms {
                keepFoldedNine(&settled, found: found, task: task)
                held = try await write.update(settled)
                report.alarmsSet += 1
            }
            noteAlarms(of: held, for: task, in: &newLink, found: found)
            return newLink
        }

        let noteWins: Bool
        if restoredNoteWins || tookTheTickOff {
            noteWins = true
        } else if firstLink && remindersIsNewer && taskFP != reminderFP {
            // Linked for the first time, through the mark, and Reminders was changed last: take over what Reminders has (a tick, a new title) and call nothing
            // a conflict. Only a task already finished in the note stays finished.
            noteWins = task.isDone && !reminder.isCompleted
        } else if Self.differOnlyByMilestoneTag(task, reminder, parentPrefix: parentPrefix) {
            // Build 428: another device put the tag back on the note's line. No conflict to report.
            noteWins = true
        } else if taskChanged && reminderChanged && taskFP != reminderFP {
            noteWins = config.conflictPolicy == .noteWins || (firstLink && task.isDone && !reminder.isCompleted)
            report.conflicts.append("\(path): \"\(task.title)\" changed in both places; kept the \(noteWins ? "note" : "reminder") version.")
        } else if taskFP == reminderFP {
            noteWins = true // same content on both sides, only refresh the marker / list
        } else {
            noteWins = taskChanged || (!reminderChanged && listChanged)
        }

        if noteWins {
            var updated = reminder
            apply(task: task, to: &updated, listName: listName, parentPrefix: parentPrefix)
            updated.alarms = settledAlarms(of: updated, for: task, lastOwn: lastOwn(of: link, in: found), found: found)
            var held = updated
            if updated != reminder {
                var written = updated
                keepFoldedNine(&written, found: found, task: task)
                held = try await write.update(written)
                report.remindersUpdated += 1
                if updated.alarms != reminder.alarms { report.alarmsSet += 1 }
            }
            newLink.lastTaskFingerprint = taskFP
            newLink.lastReminderFingerprint = Self.fingerprint(updated)
            noteAlarms(of: held, for: task, in: &newLink, found: found)
        } else {
            let zoned = reminder
            // Audit 49: a time set in another time zone is taken over as the same moment here.
            let reminder = inThisTimeZone(zoned)
            var t = task
            apply(reminder: reminder, to: &t, parentPrefix: parentPrefix)
            t = TaskParser.normalized(t)
            // Build 428: a title tidied in Reminders must not turn a milestone into a task.
            if task.isMilestone, !t.isMilestone {
                t.title = Milestones.title(named: t.title)
                t = TaskParser.normalized(t)
            }
            let replacement = t
            let completedNow = replacement.isDone && !task.isDone
            let completedOn = DateOnly(reminder.completedAt ?? now())
            updateNote(path, whileAsRead(task, at: path, tick: completedNow ? (reminder.completedAt ?? now()) : nil) { [unowned self] note in
                guard note.replace(task: replacement) else { return false }
                if completedNow, let next = replacement.nextOccurrence(completedOn: completedOn) {
                    var done = replacement
                    done.lineIndex = note.tasks.first { $0.id != nil && $0.id == replacement.id }?.lineIndex ?? replacement.lineIndex
                    self.insertedNow.formUnion(note.writeNextTime(next, after: done).marks)
                }
                // Build 426: the tick was taken off in Reminders: as in the app, the line for
                // next time goes when it is untouched, and the steps left over are open again.
                if task.isDone, !replacement.isDone, task.repeatRule != nil {
                    var was = task
                    was.lineIndex = note.tasks.first { $0.id != nil && $0.id == replacement.id }?.lineIndex ?? replacement.lineIndex
                    let ids = Set(note.tasks.compactMap(\.id))
                    if note.takeNextTimeBack(for: was) { self.takenBackNow.formUnion(ids.subtracting(note.tasks.compactMap(\.id))) }
                }
                return true
            })
            report.tasksUpdated += 1
            var updated = reminder
            let needsMark = Self.markerTaskID(in: updated.notes) != task.id || listChanged || reminder != zoned
            if needsMark {
                updated.notes = Self.notes(updated.notes, withMarkerFor: task.id ?? "")
                if listChanged { updated.listID = knownListIDs[listName] ?? "" }
                updated.listName = listName
            }
            // Build 423: the day or time was moved in Apple Reminders: PARAGON's own alarm
            // follows it there. His own alarms stay where he put them.
            updated.alarms = settledAlarms(of: updated, for: t, lastOwn: lastOwn(of: link, in: found), found: found)
            var held = updated
            if needsMark || updated.alarms != reminder.alarms {
                var written = updated
                keepFoldedNine(&written, found: found, task: t)
                held = try await write.update(written)
                if updated.alarms != reminder.alarms { report.alarmsSet += 1 }
            }
            newLink.lastTaskFingerprint = Self.fingerprint(t, parentPrefix: parentPrefix)
            newLink.lastReminderFingerprint = Self.fingerprint(updated)
            noteAlarms(of: held, for: t, in: &newLink, found: found)
        }
        return newLink
    }

    /// Build 423: writes into the link what Apple Reminders holds for the reminder now. The
    /// bell is drawn from this and from nothing else.
    private func noteAlarms(of reminder: ReminderRecord, for task: TaskItem, in link: inout TaskLink, found: ReminderRecord? = nil) {
        // Counted alarms ring from the reminder's real due time: when the 09:00 that
        // Reminders folded in was read away, it is put back for the count (third review).
        var asHeld = reminder
        if task.dueTime == nil, asHeld.dueDate != nil, asHeld.dueTime == nil, found?.dueTime == Alarms.nine { asHeld.dueTime = Alarms.nine }
        link.alarms = asHeld.ringMoments(zone: timeZone)
        // A ticked task wants no alarm, but PARAGON's own is still on its reminder: it stays
        // known as PARAGON's, so an un-tick with a new date moves it and does not leave it
        // behind as "his" (re-review).
        let before = link.ownAlarm
        link.ownAlarm = Alarms.own(in: reminder.alarms, for: task, zone: timeZone)
            ?? (task.isDone ? before.flatMap { own in reminder.alarms.first { Alarms.same($0, own) } } : nil)
    }

    /// The dated alarms a reminder should carry for its task. Alarms counted from the due
    /// time ("15 minutes before") are taken as they will ring once the reminder has the
    /// task's date: they count as cover and are never written as a fixed alarm (second review).
    ///
    /// `found` is the reminder as Reminders gave it. When it holds PARAGON's 09:00 as a due
    /// time (folded) on a task without a time, the counted alarms ring from 09:00, not from
    /// midnight (re-review).
    private func settledAlarms(of reminder: ReminderRecord, for task: TaskItem, lastOwn: Date?, found: ReminderRecord? = nil) -> [Date] {
        let folded = task.dueTime == nil && found?.dueTime == Alarms.nine
        return Alarms.settled(reminder.alarms,
                              moving: Alarms.moving(reminder.alarmOffsets, on: task.dueDate, at: task.dueTime ?? (folded ? Alarms.nine : nil), zone: timeZone),
                              for: task, lastOwn: lastOwn, now: now(), zone: timeZone)
    }

    /// A reminder of a task without a time that came back with 09:00 as its due time AND an
    /// alarm counted from it: a write that took the time away would make that alarm ring
    /// from midnight. The time stays in Reminders; the note still gets none.
    private func keepFoldedNine(_ updated: inout ReminderRecord, found: ReminderRecord, task: TaskItem) {
        guard task.dueTime == nil, task.dueDate != nil, updated.dueDate != nil, updated.dueTime == nil,
              found.dueTime == Alarms.nine, !found.alarmOffsets.isEmpty else { return }
        updated.dueTime = Alarms.nine
    }

    /// PARAGON's own former alarm on a reminder: what this device last saw at the task's
    /// moment. A link written by a build before 423 has none; such a build put its alarm at
    /// the reminder's due time, so that one is taken for it (second review: a time changed in
    /// the note before the first sync of 423 otherwise rang at the old time AND the new one).
    private func lastOwn(of link: TaskLink, in reminder: ReminderRecord) -> Date? {
        if let own = link.ownAlarm { return own }
        guard link.alarms == nil, let day = reminder.dueDate, let time = reminder.dueTime else { return nil }
        return Alarms.moment(on: day, at: time, zone: timeZone)
    }

    // MARK: A project's deadline (build 423)

    /// The alarms before each project's deadline, in the ONE list no note is mapped to.
    ///
    /// - Made for a live project with a deadline, 7 days and 1 day before, at 09:00, and only
    ///   while that moment is still to come. Made by the second sync that finds none (at least
    ///   `goneGrace` on): another device may have made it a moment ago.
    /// - Two with one mark (two devices each made one): the older stays.
    /// - PARAGON never removes one. One whose day has passed, or whose project has no
    ///   deadline any more, is ticked off; one he ticked himself stays ticked; one he removed
    ///   in Apple Reminders is not made again until the deadline moves.
    /// - A reminder for a project this device does not know (its notes have not arrived, a
    ///   new phone) is left exactly as it is.
    private func settleDeadlineAlarms(notes: [Note], noteLists: Set<String> = [], holdsList: Bool, state: inout SyncState, report: inout SyncReport) async throws {
        func refused(_ what: String, _ error: Error) throws {
            if error is CancellationError { throw error }
            if case SyncEngineError.stopped = error { throw error }
            if case RemindersStoreError.accessDenied = error { throw error }
            report.writesFailed += 1
            report.warnings.append("The alarm \"\(what)\" could not be set (\(error.localizedDescription)). The next sync tries it again.")
        }
        let ids = ProjectIDs(notes: notes)
        // Every alarm the deadlines stand for, and those whose moment is still to come.
        let all = Alarms.deadlines(for: notes, ids: ids, now: .distantPast, zone: timeZone)
        let standing = Dictionary(all.map { ($0.key, $0.day) }, uniquingKeysWith: { first, _ in first })
        let wanted = all.filter { $0.moment > now() }
        let lists = try await store.lists()
        let listIDs = Set(lists.map(\.id))
        // Build 425 (SYNC-6): the list is known by its identity too. When he gave it another
        // name in Apple Reminders, PARAGON goes on using it under that name, and makes no
        // second list with a second set of alarms.
        var deadlineListName = DeadlineListHome.name(in: lists, known: state.deadlineAlarms.values.compactMap(\.listID))
        // Review 7: a device that remembers nothing (a new phone) knows a renamed list by
        // what is in it. Only looked for when a list would otherwise be made.
        // At most once an hour, never a list a note uses, and only a list whose open
        // reminders are mostly deadline alarms (one alarm dragged into another list is not it).
        if deadlineListName == nil, !wanted.isEmpty,
           state.deadlineListLookedAt.map({ now().timeIntervalSince($0) >= ArchivedAlarms.looksAgainAfter || now() < $0 }) ?? true {
            state.deadlineListLookedAt = now()
            for list in lists.sorted(by: { ($0.name, $0.id) < ($1.name, $1.id) }) where !noteLists.contains(list.name) {
                guard let held = try? await store.reminders(inList: list.name), DeadlineListHome.isTheList(held) else { continue }
                deadlineListName = list.name
                break
            }
        }
        if deadlineListName != nil { state.deadlineListLookedAt = nil }
        let listIsThere = deadlineListName != nil
        if let deadlineListName, deadlineListName != Alarms.deadlineList {
            report.warnings.append("The Reminders list \"\(Alarms.deadlineList)\" is called \"\(deadlineListName)\" now; the alarms before a deadline stay in it.")
        }
        // Who else syncs (a sync memory written in the last day), and whether any of them
        // already has deadline alarms: then the list exists and is on its way here.
        var makesListFirst = true, othersHaveTheList = false
        if !listIsThere {
            let others = vault.otherSyncStateFiles(currentDeviceID: deviceID)
            let lately = Set(others.filter { ($0.modifiedAt ?? .distantPast) > now().addingTimeInterval(-86_400) }.map(\.deviceName))
            let devices = vault.devices()
            let syncing = Set(devices.map(\.deviceID).filter { lately.contains(Vault.sanitizeFileName($0)) })
            makesListFirst = Alarms.makesDeadlineListFirst(devices, thisDeviceID: deviceID, syncing: syncing, now: now())
            othersHaveTheList = others.contains { file in
                (file.modifiedAt ?? .distantPast) > now().addingTimeInterval(-30 * 86_400)
                    // One that cannot be read now (still in iCloud) counts as "has it":
                    // waiting an hour is the smaller harm than a second list.
                    && ((try? vault.loadSyncState(deviceID: file.deviceName)).map { !$0.deadlineAlarms.isEmpty } ?? true)
            }
        }
        guard listIsThere || !wanted.isEmpty else {
            state.deadlineAlarms = [:]
            state.deadlineAlarmsWaiting = [:]
            return
        }
        var byKey: [String: [ReminderRecord]] = [:]
        if listIsThere {
            for record in try await store.reminders(inList: deadlineListName ?? Alarms.deadlineList) {
                guard let key = Alarms.deadlineKey(inNotes: record.notes) else { continue }
                byKey[key, default: []].append(record)
            }
        } else {
            // The list is gone (removed, or its account is off): what this device remembers of
            // it says nothing about a single alarm he removed. They are made anew.
            state.deadlineAlarms = [:]
        }

        // Two with one mark: the older one stays, on every device the same one.
        for (key, records) in byKey.sorted(by: { $0.key < $1.key }) where records.filter({ !$0.isCompleted }).count > 1 {
            let open = records.filter { !$0.isCompleted }.sorted { a, b in
                if a.createdAt != b.createdAt { return (a.createdAt ?? .distantPast) < (b.createdAt ?? .distantPast) }
                return a.identifier < b.identifier
            }
            var kept = records.filter(\.isCompleted) + [open[0]]
            for twin in open.dropFirst() {
                do {
                    try await write.delete(identifier: twin.identifier)
                    report.remindersDeleted += 1
                    report.warnings.append("\"\(twin.title)\" was in Reminders twice; the extra one was removed.")
                } catch {
                    try refused(twin.title, error)
                    kept.append(twin)
                }
            }
            byKey[key] = kept
        }

        func probe(_ day: DateOnly) -> TaskItem {
            var task = TaskItem(title: "")
            task.dueDate = day
            return task
        }
        let today = DateOnly(now(), calendar: Alarms.calendar(timeZone))
        let wantedKeys = Set(wanted.map(\.key))
        var links: [String: DeadlineLink] = [:]
        var waiting: [String: Date] = [:]

        for alarm in wanted {
            let title = alarm.reminderTitle(zone: timeZone)
            let known = state.deadlineAlarms[alarm.key]
            let lastOwn = known.flatMap { Alarms.moment(on: $0.day, at: nil, zone: timeZone) }
            let records = byKey[alarm.key] ?? []
            if let existing = records.first(where: { !$0.isCompleted }) ?? records.first {
                // Ticked for this very day by him: it stays ticked. One PARAGON ticked itself
                // on this device (the project had ended, the deadline had gone) is opened again.
                if existing.isCompleted, existing.dueDate == alarm.day, !Alarms.isOwnTick(existing) {
                    links[alarm.key] = DeadlineLink(reminderID: existing.identifier, day: alarm.day, alarms: [], listID: existing.listID)
                    continue
                }
                var updated = existing
                updated.title = title
                updated.dueDate = alarm.day
                updated.dueTime = nil
                updated.isCompleted = false
                updated.completedAt = nil
                updated.notes = Alarms.notes(existing.notes, withDeadlineKey: alarm.key)     // PARAGON's tick mark goes
                updated.alarms = Alarms.settled(existing.alarms, for: probe(alarm.day),
                                                lastOwn: lastOwn ?? existing.dueDate.flatMap { Alarms.moment(on: $0, at: nil, zone: timeZone) },
                                                now: now(), zone: timeZone)
                var held = existing
                var wasRefused = false
                if updated != Alarms.withoutOwnNine(existing, for: probe(alarm.day)) {
                    do {
                        held = try await write.update(updated)
                        report.alarmsSet += 1
                    } catch {
                        try refused(title, error)
                        wasRefused = true
                    }
                }
                // A write that was refused leaves the reminder AND this device's memory as they
                // were: the day it really has (so its old 09:00 is still known as PARAGON's and
                // moves next time), no bell on a ticked one, PARAGON's own tick still known.
                links[alarm.key] = DeadlineLink(reminderID: held.identifier,
                                                day: wasRefused ? (known?.day ?? existing.dueDate ?? alarm.day) : alarm.day,
                                                alarms: held.isCompleted ? [] : held.alarms,
                                                tickedHere: Alarms.isOwnTick(held) ? true : nil, listID: held.listID)
                continue
            }
            // None in Reminders. One this device saw for this very day was removed there by
            // him: it is not made again until the deadline moves. Not so when the whole list
            // it was in is gone (a second list of that name he tidied away): then it is made anew.
            let itsListIsGone = known?.listID.map { !$0.isEmpty && !listIDs.contains($0) } ?? false
            if let known, known.day == alarm.day, !itsListIsGone {
                links[alarm.key] = DeadlineLink(reminderID: known.reminderID, day: known.day, alarms: [], listID: known.listID)
                continue
            }
            // It may be on its way from another device: the first sync only writes the time down.
            // While the list itself is missing, ONE device makes it first (the one whose
            // id sorts first among those on this build); the others give it `listsWait`, so
            // two devices that sync in the same minute do not make a list each (second review).
            // A list that another device's memory already knows is on its way: wait for it.
            // An alarm due within the wait is made at once by whoever sees it (an extra list
            // is the smaller harm than a deadline that never rang).
            let since = state.deadlineAlarmsWaiting[alarm.key] ?? now()
            let long = max(goneGrace, listsWait)
            let dueSoon = alarm.moment.timeIntervalSince(now()) < long + 1_800
            let grace = (listIsThere || dueSoon) ? goneGrace : othersHaveTheList ? long : makesListFirst ? goneGrace : long
            guard state.deadlineAlarmsWaiting[alarm.key] != nil, now().timeIntervalSince(since) >= grace else {
                waiting[alarm.key] = since
                // Only a short wait asks the app for another quiet sync soon; the hour-long
                // one is picked up by the next timed sync (re-review: 28 syncs in that hour).
                if grace <= goneGrace { report.alarmsWaiting += 1 }
                continue
            }
            // The list itself is held back like every other list on a device whose Reminders
            // may still be arriving (audit 49): two lists of one name would stay for good.
            guard (config.createMissingLists && !holdsList) || listIsThere else {
                waiting[alarm.key] = since
                continue
            }
            var draft = ReminderRecord(listName: deadlineListName ?? Alarms.deadlineList, title: title, dueDate: alarm.day,
                                       notes: Alarms.notes(nil, withDeadlineKey: alarm.key))
            draft.alarms = [alarm.moment]
            do {
                let created = try await write.create(draft)
                report.remindersCreated += 1
                report.alarmsSet += 1
                links[alarm.key] = DeadlineLink(reminderID: created.identifier, day: alarm.day, alarms: created.alarms, listID: created.listID)
            } catch {
                try refused(title, error)
                waiting[alarm.key] = since
            }
        }
        if !config.createMissingLists, !listIsThere, !wanted.isEmpty {
            report.warnings.append("The alarms before a deadline need the Reminders list \"\(Alarms.deadlineList)\". It is not made while \"Create missing Reminders lists\" is off.")
        }

        // What is in the list and not to be made or moved now. Never removed: ticked off, and
        // only when this device knows why.
        var goneSince: [String: Date] = [:]
        let allArrived = vault.notesWaitingForCloud.isEmpty
        for (key, records) in byKey.sorted(by: { $0.key < $1.key }) where !wantedKeys.contains(key) {
            let known = state.deadlineAlarms[key]
            for record in records {
                if record.isCompleted {
                    // PARAGON's own tick (the mark is in the reminder, so every device knows).
                    if Alarms.isOwnTick(record) {
                        links[key] = DeadlineLink(reminderID: record.identifier, day: record.dueDate ?? known?.day ?? today,
                                                  alarms: [], tickedHere: true, listID: record.listID)
                    }
                    continue
                }
                let dayIsOver = record.dueDate.map { $0 < today } ?? false
                // The deadline stands and this alarm has rung (or was made too late to ring):
                // it stays open until its day is over. Also when he moved it on in Reminders
                // after it rang ("remind me tomorrow"): then it is his until that day is over.
                if !dayIsOver, let day = standing[key], record.dueDate == day || known?.day == day {
                    links[key] = DeadlineLink(reminderID: record.identifier, day: day, alarms: record.alarms, listID: record.listID)
                    continue
                }
                // The deadline went or moved, or the project ended or was removed. Only a device
                // that had this alarm in its memory ticks it, and only when it has read every
                // note. A project that is not among the notes (removed — or renamed or moved
                // on another device and half arrived) waits `goneGrace`, like a task's reminder.
                var mayTick = dayIsOver
                // Build 425 (SYNC-7): a device that never had this alarm in its memory (a new
                // phone; the one that made it is gone) ticks it too, but only on proof that
                // its copy of the project is the newer of the two: the note was written after
                // the reminder was last changed. Until then the alarm rang for a deadline
                // that was gone, and no device ever tidied it.
                // Not while the deadline stands and the alarm's day is still to come: that is
                // one he moved on himself in Reminders ("remind me tomorrow").
                if !mayTick, known == nil, allArrived, vault.skippedFiles.isEmpty,
                   !DeadlineListHome.isHisToKeep(deadlineStands: standing[key] != nil, alarmDay: record.dueDate, today: today),
                   let path = ids.path(for: Alarms.projectID(ofKey: key)),
                   let note = notes.first(where: { $0.relativePath == path }),
                   DeadlineListHome.noteIsNewer(noteWritten: note.modifiedAt, reminderChanged: record.lastModified) {
                    mayTick = true
                }
                if !mayTick, known != nil, allArrived {
                    if ids.path(for: Alarms.projectID(ofKey: key)) != nil {
                        mayTick = true          // the project was read: its deadline went, or it ended
                    } else if vault.skippedFiles.isEmpty {   // an unreadable file may be this very project
                        let since = state.deadlineGoneSince[key] ?? now()
                        if state.deadlineGoneSince[key] != nil, now().timeIntervalSince(since) >= goneGrace {
                            mayTick = true
                        } else {
                            goneSince[key] = since
                            report.alarmsWaiting += 1
                        }
                    }
                }
                guard mayTick else {
                    if let known { links[key] = known }
                    continue
                }
                var done = record
                done.isCompleted = true
                done.completedAt = now()
                done.notes = Alarms.notes(record.notes, withDeadlineKey: key, ownTick: true)
                do {
                    try await write.update(done)
                    links[key] = DeadlineLink(reminderID: record.identifier, day: record.dueDate ?? known?.day ?? today,
                                              alarms: [], tickedHere: true, listID: record.listID)
                } catch {
                    try refused(record.title, error)
                    if let known { links[key] = known }
                }
            }
        }
        state.deadlineGoneSince = goneSince
        state.deadlineAlarms = links
        state.deadlineAlarmsWaiting = waiting
    }

    // MARK: Field mapping

    func apply(task: TaskItem, to reminder: inout ReminderRecord, listName: String, parentPrefix: String? = nil) {
        if reminder.listName != listName { reminder.listID = knownListIDs[listName] ?? "" }
        reminder.listName = listName
        // Build 316 does not put the deadline in a reminder's title, but build 315 does (to
        // 315 it is part of the task's words). While a device is still on 315, a title that
        // lost its `@deadline(…)` would make that device take the deadline off the note line.
        // So a mark that is already in the title stays: with the task's own deadline when it
        // has one, else exactly as it is. A title without the mark never gets one.
        let existingMark = Self.deadlineMark(inReminderTitle: reminder.title)
        reminder.title = Self.reminderTitle(for: task.title, parentPrefix: parentPrefix)
        if let existingMark {
            reminder.title += " @deadline(\(task.deadline?.description ?? existingMark))"
        }
        reminder.dueDate = task.dueDate
        reminder.dueTime = task.dueDate == nil ? nil : task.dueTime
        reminder.priority = task.priority
        // The note is the truth for a place (round 350): a task with none takes it off.
        reminder.place = task.place
        if task.isDone {
            if !reminder.isCompleted {
                reminder.completedAt = task.doneDate ?? now()
            }
            reminder.isCompleted = true
        } else {
            reminder.isCompleted = false
            reminder.completedAt = nil
        }
        if let id = task.id {
            reminder.notes = Self.notes(reminder.notes, withMarkerFor: id)
        }
        // Build 361: who does it, and in a shared list whose task this is. A `from` line
        // another person's PARAGON wrote is never replaced: the task stays theirs.
        if task.who != SharedTasks.who(inNotes: reminder.notes) {
            reminder.notes = SharedTasks.notes(reminder.notes, who: task.who)
        }
        if needsFromLine(reminder, listName: listName) {
            reminder.notes = SharedTasks.notes(reminder.notes, from: config.myName)
        }
    }

    /// A reminder in a shared list that does not yet say whose task it is.
    private func needsFromLine(_ reminder: ReminderRecord, listName: String) -> Bool {
        sharedLists.contains(listName) && SharedTasks.from(inNotes: reminder.notes) == nil
    }

    func apply(reminder: ReminderRecord, to task: inout TaskItem, parentPrefix: String? = nil) {
        task.title = Self.taskTitle(fromReminderTitle: reminder.title, parentPrefix: parentPrefix)
        task.dueDate = reminder.dueDate
        task.dueTime = reminder.dueDate == nil ? nil : reminder.dueTime
        task.priority = reminder.priority
        // A place set in Apple Reminders is taken over; none there never clears the note's.
        if let place = reminder.place { task.place = place }
        // Build 361: the `Who:` line is the reminder's side of `@who(…)`.
        task.who = SharedTasks.who(inNotes: reminder.notes)
        if reminder.isCompleted && !task.isDone {
            task.markDone(at: reminder.completedAt ?? now())
        } else if !reminder.isCompleted && task.isDone {
            task.markOpen()
        }
    }

    /// The same milestone on both sides, but for `#milestone` in the reminder's title.
    static func differOnlyByMilestoneTag(_ task: TaskItem, _ reminder: ReminderRecord, parentPrefix: String?) -> Bool {
        guard task.isMilestone, fingerprint(task, parentPrefix: parentPrefix) != fingerprint(reminder) else { return false }
        var plainTask = task, plainReminder = reminder
        plainTask.title = Milestones.withoutTag(task.title)
        plainReminder.title = Milestones.withoutTag(reminder.title)
        return fingerprint(plainTask, parentPrefix: parentPrefix) == fingerprint(plainReminder)
    }

    /// Subtasks are mirrored as `Parent › Child` because EventKit has no public subtask API.
    static func reminderTitle(for taskTitle: String, parentPrefix: String?) -> String {
        let base = taskTitle.isEmpty ? "Untitled task" : taskTitle
        guard let parentPrefix, !parentPrefix.isEmpty else { return base }
        return parentPrefix + Note.subtaskSeparator + base
    }

    /// Strips the `Parent › ` prefix again when a subtask's reminder comes back, and removes
    /// `^tXXXXXX` ids and `@done(...)` stamps typed into a reminder title, which would otherwise
    /// be read back as the task's own id or completion. A `@deadline(…)` in the title (a
    /// device on build 315 puts it there) is removed too: the task keeps its own deadline.
    static func taskTitle(fromReminderTitle title: String, parentPrefix: String?) -> String {
        var clean = singleLine(title)
        for regex in [TaskParser.idRegex, TaskParser.doneRegex, deadlineMarkRegex] {
            let ns = clean as NSString
            clean = regex.stringByReplacingMatches(in: clean, range: NSRange(location: 0, length: ns.length), withTemplate: "")
        }
        clean = TaskParser.collapseWhitespace(clean)
        guard let parentPrefix, !parentPrefix.isEmpty else { return clean }
        let prefix = parentPrefix + Note.subtaskSeparator
        return clean.hasPrefix(prefix) ? String(clean.dropFirst(prefix.count)).trimmingCharacters(in: .whitespaces) : clean
    }

    /// `@deadline(…)` in a reminder's title, whatever is between the brackets.
    static let deadlineMarkRegex = try! NSRegularExpression(pattern: #"(?<!\S)@deadline\(([^)]*)\)"#)

    /// What is between the brackets of the first `@deadline(…)` in a reminder's title, or nil.
    static func deadlineMark(inReminderTitle title: String) -> String? {
        let ns = title as NSString
        guard let m = deadlineMarkRegex.firstMatch(in: title, range: NSRange(location: 0, length: ns.length)) else { return nil }
        return ns.substring(with: m.range(at: 1)).trimmingCharacters(in: .whitespaces)
    }

    /// A reminder's title without any `@deadline(…)`: the part build 316 compares and shows.
    static func withoutDeadlineMark(_ title: String) -> String {
        let ns = title as NSString
        return TaskParser.collapseWhitespace(deadlineMarkRegex.stringByReplacingMatches(
            in: title, range: NSRange(location: 0, length: ns.length), withTemplate: " "))
    }

    /// Words only, for telling whether two lines say the same thing: trimmed, lower case.
    static func sameWords(_ title: String) -> String {
        singleLine(title).trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func singleLine(_ text: String) -> String {
        TaskParser.collapseWhitespace(text.replacingOccurrences(of: "\r", with: " ").replacingOccurrences(of: "\n", with: " "))
    }

    /// The part of a task or reminder that both sides share.
    public static func fingerprint(_ task: TaskItem, parentPrefix: String? = nil) -> String {
        fingerprint(title: reminderTitle(for: task.title, parentPrefix: parentPrefix), done: task.isDone,
                    due: task.dueDate, time: task.dueDate == nil ? nil : task.dueTime, priority: task.priority,
                    place: task.place, who: task.who)
    }

    public static func fingerprint(_ reminder: ReminderRecord) -> String {
        // Without a `@deadline(…)` a build 315 device left in the title: the deadline is not
        // part of what the two sides share, so its coming and going is no change.
        fingerprint(title: withoutDeadlineMark(singleLine(reminder.title)), done: reminder.isCompleted,
                    due: reminder.dueDate, time: reminder.dueDate == nil ? nil : reminder.dueTime, priority: reminder.priority,
                    place: reminder.place, who: SharedTasks.who(inNotes: reminder.notes))
    }

    private static func fingerprint(title: String, done: Bool, due: DateOnly?, time: TimeOfDay?, priority: Int,
                                    place: ReminderPlace? = nil, who: String? = nil) -> String {
        var base: String = "\(TaskParser.collapseWhitespace(title))|\(done ? 1 : 0)|\(due?.description ?? "")\(time.map { "T\($0)" } ?? "")|\(priority)"
        // A place is added only when there is one, so every link made before round 350 keeps
        // the fingerprint it was stored with. The same for who does it (build 361).
        if let place { base += "|@" + place.fingerprint }
        if let who { base += "|who:" + who }
        return base
    }

    // MARK: Marker in the reminder notes

    public static func markerTaskID(in notes: String?) -> String? {
        guard let notes else { return nil }
        let ns = notes as NSString
        guard let m = markerRegex.firstMatch(in: notes, range: NSRange(location: 0, length: ns.length)) else { return nil }
        return ns.substring(with: m.range(at: 1))
    }

    public static func marker(for taskID: String) -> String {
        "\(markerPrefix)^\(taskID)"
    }

    /// Keeps the user's own notes text and makes sure exactly one marker line for `taskID` is present.
    public static func notes(_ existing: String?, withMarkerFor taskID: String) -> String {
        let keep = (existing ?? "")
            .split(separator: "\n", omittingEmptySubsequences: false)
            .filter { !$0.contains(markerPrefix) }
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return keep.isEmpty ? marker(for: taskID) : keep + "\n\n" + marker(for: taskID)
    }
}
