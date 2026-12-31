import SwiftUI
import ParagonCore

/// Build 421: **a hand-over goes into its project** — by the project's hidden id when the line
/// names one (`targetID`), or after he picked the project in the chooser (`…&pick=project`).
/// The rules are in the Core (`HandOver.swift`, `ProjectIdentity.swift`, tested in
/// `Build421Tests`); this file is what the app does with their answers and what it says.
extension AppModel {
    /// What filing one line did, for the message.
    struct HandOverFiling {
        var note: Note
        /// "Added to Summer cabin", when it went into a project.
        var addedTo: String?
        /// It was there already (the same key, the same address): nothing was written.
        var wasThere = false
        /// Why it went to the Inbox instead of its project.
        var detour: HandOverDetour?
    }

    /// Files one line: into its project, into the Inbox with a reason, or — thrown as
    /// `notDownloadedYet` — not yet, because its project has not come to this device.
    /// Called for every waiting line (`drainOutbox`) and for a capture link.
    func fileHandOver(_ item: CaptureItem, in vault: Vault, filesRoot: URL?) throws -> HandOverFiling {
        var item = item
        // The age rule (review of build 420): a line that waited in the unread file for more
        // than a week is shown to him in the Inbox, with its day; it is not acted on as new.
        if item.isLate() {
            log("capture: a line from \(DateOnly(item.createdAt)) was read only now; it goes to the Inbox with its day")
            item = item.lateForm()
        }
        // The same key never twice, wherever its task is by now.
        let mark = item.taskMark
        let makesTask = item.asKind == .task || item.asKind == .milestone || (item.asKind == nil && item.asTask)
        if let mark, makesTask, (item.files ?? []).isEmpty,
           handOverMarksFiled.contains(mark) || marksInNotes().contains(mark) {
            log("capture: key \(mark) is in the notes already; not added again")
            let there = try index.notes.first { $0.holdsTask(marked: mark) } ?? vault.inboxNote()
            return HandOverFiling(note: there, wasThere: true)
        }
        // A keyed line of notes or a Material line that stands in the Inbox already is not
        // written again (`Vault.capture`); then it is "there", not "filed".
        let inboxBefore = (item.key != nil || item.asKind == .material) && (item.files ?? []).isEmpty ? try? vault.inboxNote() : nil
        func wasThere(_ note: Note) -> Bool {
            guard let inboxBefore else { return false }
            return inboxBefore.relativePath == note.relativePath && inboxBefore.text == note.text
        }
        // Build 425: a project whose file is only not downloaded is on its way too.
        let arriving = NoteIndex.projectMayArrive(for: item, arriving: vault.isArriving, notesWaiting: notesWaitingForCloud.count)
        switch index.place(for: item, arriving: arriving, firstMiss: handOverFirstMiss[item.id]) {
        case .asItSays:
            let note = try vault.capture(item, today: DateOnly(item.createdAt), filesRoot: filesRoot)
            datesMayHaveChanged(written: note)   // build 425: a captured date reaches Reminders shortly
            if let mark, makesTask { handOverMarksFiled.insert(mark) }
            return HandOverFiling(note: note, wasThere: wasThere(note))
        case .project(let path, let title):
            let project = index.note(path: path)
            let result = try vault.hand(item, intoProjectAt: path, idToWrite: project.flatMap { index.idToWrite(for: $0) },
                                        filesRoot: filesRoot,
                                        filesPlace: (item.files ?? []).isEmpty ? nil : project.flatMap { vault.projectFilesPlace(for: $0, among: notes) })
            handOverFirstMiss[item.id] = nil
            if let mark, makesTask { handOverMarksFiled.insert(mark) }
            switch result {
            case .added(let note):
                datesMayHaveChanged(written: note)   // build 425
                return HandOverFiling(note: note, addedTo: title)
            case .alreadyThere(let note): return HandOverFiling(note: note, addedTo: title, wasThere: true)
            }
        case .wait:
            // Not while the folder's list is still coming: that is no look for the project yet.
            if handOverFirstMiss[item.id] == nil, !arriving { handOverFirstMiss[item.id] = Date() }
            handOverWaitingNow.insert(item.id)
            log("capture: the project \(item.targetID ?? "?") is not on this device yet; the line waits")
            throw VaultError.notDownloadedYet("Its project")
        case .inbox(let detour):
            var plain = item
            plain.targetID = nil
            let note = try vault.capture(plain, today: DateOnly(item.createdAt), filesRoot: filesRoot)
            datesMayHaveChanged(written: note)   // build 425
            handOverFirstMiss[item.id] = nil
            log("capture: filed in the Inbox instead of its project (\(detour))")
            return HandOverFiling(note: note, wasThere: wasThere(note), detour: detour)
        }
    }

    /// Build 425: a box ticked on a Seedboard board. By project and key when the line names
    /// them, else by its words in the note it names. True when a task was ticked; throws when
    /// the line has to wait (said to nobody: the tick is not lost, its task is on its way).
    func tickFromSeedboard(_ item: CaptureItem, _ done: SeedboardDone, in vault: Vault) throws -> Bool {
        guard done.namesItsTask else { return try vault.tickSeedboardDone(done, at: item.createdAt, among: notes) }
        // The rule and the limits of a hand-over: a project whose file is only not downloaded
        // is on its way too.
        let arriving = NoteIndex.projectMayArrive(for: item, arriving: vault.isArriving || !notesBeingUpdated.isEmpty,
                                                  notesWaiting: notesWaitingForCloud.count)
        switch try vault.tickByKey(done, in: index, at: item.createdAt, arriving: arriving,
                                   firstMiss: handOverFirstMiss[item.id]) {
        case .ticked:
            handOverFirstMiss[item.id] = nil
            return true
        case .doneAlready:
            handOverFirstMiss[item.id] = nil
            return false
        case .notThere:
            handOverFirstMiss[item.id] = nil
            ticksGivenUp.append(done.words)
            log("capture: a tick from Seedboard found no task with its key (\(done.key ?? "none"))")
            return false
        case .wait:
            if handOverFirstMiss[item.id] == nil, !arriving { handOverFirstMiss[item.id] = Date() }
            handOverWaitingNow.insert(item.id)
            handOverWaitSaid.insert(item.id)
            throw VaultError.notDownloadedYet("Its task")
        }
    }

    /// The task marks in the notes, read once for a whole look at the waiting list.
    private func marksInNotes() -> Set<String> {
        if let known = handOverMarksInNotes { return known }
        let marks = index.taskMarks()
        handOverMarksInNotes = marks
        return marks
    }

    /// "1 hand-over waits for its project to arrive from iCloud."
    static func waitMessage(_ count: Int) -> String {
        count == 1 ? "1 hand-over waits for its project to arrive from iCloud."
                   : "\(count) hand-overs wait for their projects to arrive from iCloud."
    }

    // MARK: When a line's project was first missed (kept over a restart)

    private static let firstMissKey = "handOverFirstMiss421"

    /// Read at the start: a line older than a day goes to the Inbox only after a second look
    /// at least 5 minutes after the first miss, and that first miss must survive a restart
    /// (second review: in memory only, the second look needed one long run of the app).
    static func storedFirstMisses() -> [UUID: Date] {
        let stored = UserDefaults.standard.dictionary(forKey: firstMissKey) as? [String: Double] ?? [:]
        let tooOld = Date().addingTimeInterval(-30 * 24 * 3600).timeIntervalSince1970
        var out: [UUID: Date] = [:]
        for (id, at) in stored where at > tooOld {
            if let id = UUID(uuidString: id) { out[id] = Date(timeIntervalSince1970: at) }
        }
        return out
    }

    func keepFirstMisses() {
        guard !handOverFirstMiss.isEmpty else {
            UserDefaults.standard.removeObject(forKey: Self.firstMissKey)
            return
        }
        var stored: [String: Double] = [:]
        for (id, at) in handOverFirstMiss { stored[id.uuidString] = at.timeIntervalSince1970 }
        UserDefaults.standard.set(stored, forKey: Self.firstMissKey)
    }

    // MARK: The list for the share sheet

    /// Writes the projects the share sheet offers into the app group (`ShareProjects`).
    /// **Only when the notes folder is settled**: a folder still coming from iCloud lists fewer
    /// projects than there are, and a short list would hide projects from the share sheet.
    /// Only when what it says changed.
    func noteShareProjects() {
        // No notes at all read yet is "not settled" too: an empty list is never written over a
        // full one because the notes had not been read.
        guard let vault, !vault.isArriving, !notes.isEmpty else { return }
        let group = Self.outboxURL.deletingLastPathComponent()
        do {
            let before = notesWaitingForCloud.isEmpty ? [] : ShareProjects.read(inGroup: group)?.projects ?? []
            let list = ShareProjects(build: BuildStamp.number,
                                     projects: ShareProjects.projects(in: index, before: before, waiting: notesWaitingForCloud.count,
                                                                      removed: { Self.removedProjectIDs(in: vault) }))
            if try list.write(inGroup: group) { log("share sheet: \(list.projects.count) projects listed") }
        } catch {
            log("share sheet: the project list could not be written: \(error.localizedDescription)")
        }
    }

    /// The ids of the projects in Removed, read again only when a file there came, went or changed.
    private static var removedProjects: (root: URL, names: [String], ids: Set<String>)?
    private static func removedProjectIDs(in vault: Vault) -> Set<String> {
        let names = vault.deletedFileNames()
        if let known = removedProjects, known.root == vault.rootURL, known.names == names { return known.ids }
        let ids = vault.deletedProjectIDs()
        removedProjects = (vault.rootURL, names, ids)
        return ids
    }

    // MARK: The project chooser

    private static let projectPicksKey = "projectPicksWaiting421"

    /// Another app (or a link) handed something over and asked for the chooser. It is kept on
    /// this device until he has picked a project, the Inbox, or Cancel — also over a restart:
    /// a hand-over is never lost because the app was closed with the chooser open.
    func askForProject(_ item: CaptureItem) {
        // What waited from the last run first (second review: a pick link that started the
        // app came before the first look at the waiting list, and the kept ones were written over).
        loadProjectPicks()
        guard !projectPicks.contains(where: { $0.id == item.id }) else { return }
        projectPicks.append(item)
        keepProjectPicks()
        showProjectChooserWhenFree()
    }

    /// Opens the chooser for what still waits (after a start, when the folder is open).
    func showProjectChooserWhenFree() {
        guard vault != nil, !projectPicks.isEmpty, activeSheet != .projectPick else { return }
        afterUpdate {
            guard !self.projectPicks.isEmpty, self.activeSheet != .projectPick else { return }
            if self.activeSheet != nil || self.focusQuestionPending || self.whatNext != nil {
                self.openWhenFree(.projectPick)
            } else {
                self.activeSheet = .projectPick
            }
        }
    }

    /// Reads what waited for the chooser when the app was closed.
    /// Put in front of what came in this run; one that is in the list already is not doubled.
    /// The kept list is written again at every change, so reading it twice adds nothing.
    func loadProjectPicks() {
        guard let data = UserDefaults.standard.data(forKey: Self.projectPicksKey) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let kept = (try? decoder.decode([CaptureItem].self, from: data)) ?? []
        let here = Set(projectPicks.map(\.id))
        let missing = kept.filter { !here.contains($0.id) }
        if !missing.isEmpty { projectPicks = missing + projectPicks }
    }

    private func keepProjectPicks() {
        guard !projectPicks.isEmpty else {
            UserDefaults.standard.removeObject(forKey: Self.projectPicksKey)
            return
        }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(projectPicks) { UserDefaults.standard.set(data, forKey: Self.projectPicksKey) }
    }

    /// False for half a second after the thing on top changed: the second tap of a double tap
    /// (or a held Escape) lands on the next thing, which he has not read yet.
    private var pickIsMeant: Bool { Date().timeIntervalSince(projectPickChangedAt) > 0.5 }

    /// The projects the chooser offers: the same list the share sheet gets.
    var projectsToPick: [ShareProjects.Project] { ShareProjects.projects(in: index) }

    /// He picked a project for the thing on top of the list.
    /// `for id`: the thing the chooser showed when he tapped. A second tap of a double tap
    /// comes when the next thing is on top already, and must not file that one unseen.
    func pickProject(_ project: ShareProjects.Project, for id: UUID?) {
        guard var item = projectPicks.first, id == nil || item.id == id, pickIsMeant else { return }
        item.targetID = project.id
        // What it becomes, when the sender did not say: a thing with a link is Material.
        if item.asKind == nil, !Material.line(text: item.text, url: item.url).address.isEmpty {
            item.asWord = CaptureAs.material.rawValue
        }
        finishPick(filing: item)
    }

    /// He chose the Inbox instead.
    func pickInbox(for id: UUID?) {
        guard var item = projectPicks.first, id == nil || item.id == id, pickIsMeant else { return }
        item.targetID = nil
        item.target = .inbox
        finishPick(filing: item)
    }

    /// Cancel: the thing on top is not added anywhere.
    func dropProjectPick(for id: UUID?) {
        guard let first = projectPicks.first, id == nil || first.id == id, pickIsMeant else { return }
        projectPickChangedAt = Date()
        projectPicks.removeFirst()
        keepProjectPicks()
        if projectPicks.isEmpty, activeSheet == .projectPick { activeSheet = nil }
        flash("Not added.")
    }

    private func finishPick(filing item: CaptureItem) {
        // Out of the list only when it is somewhere: filed, or kept in the waiting list.
        guard capture(item) != .lost else { return }
        projectPickChangedAt = Date()
        projectPicks.removeAll { $0.id == item.id }
        keepProjectPicks()
        if projectPicks.isEmpty, activeSheet == .projectPick { activeSheet = nil }
    }

    // MARK: Links

    /// `amspara://<title>?id=<project id>`: the link to a note; for a project it carries the
    /// hidden id, so it still opens after a rename. An older PARAGON reads only the title.
    func link(to note: Note) -> String {
        guard let id = index.projectID(of: note) else { return WidgetSnapshot.link(toNoteTitled: note.displayTitle) }
        return WidgetSnapshot.link(toNoteTitled: note.displayTitle, projectID: id)
    }

    /// The note a link names: the project with the link's id first, else the note with the title.
    func note(forLink url: URL) -> Note? {
        let id = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "id" }?.value
        if let project = index.project(withID: id) { return project }
        guard let host = WidgetSnapshot.title(inLink: url) else { return nil }
        return index.note(matching: host)
    }
}

// MARK: Coming to the front (build 425)

extension AppModel {
    /// When PARAGON last went to the background (on the Mac: stopped being the app in front).
    private static var wentAwayAt: Date?
    /// Until when the waiting list is left alone (`NewerCopyWait.pauseAtFront`).
    private static var frontPauseUntil: Date?
    private static var frontPauseNumber = 0

    func noteWentAway() { Self.wentAwayAt = Date() }

    /// True for the few seconds after a start, a wake or a return from the background in which
    /// the waiting list is left alone. `drainOutbox` and the ten-second look ask it.
    var frontPausePending: Bool { Self.frontPauseUntil.map { Date() < $0 } ?? false }

    /// The look at the waiting list when PARAGON starts, wakes or comes to the front. After a
    /// time away iCloud is behind, so the look comes a few seconds later (`NewerCopyWait`):
    /// iCloud is asked for the Inbox at once, the screen is not held up, and a line written
    /// then goes into the newer Inbox instead of making a second version of the old one.
    /// `awayFor`: `.infinity` for a start and a wake; nil = since `noteWentAway()`.
    /// `lookFirst`: the look for changes on disk comes first (the return to the app).
    func drainOutboxAtFront(awayFor: TimeInterval? = nil, lookFirst: Bool = false) {
        let away = awayFor ?? Self.wentAwayAt.map { Date().timeIntervalSince($0) }
        Self.wentAwayAt = nil
        var pause: TimeInterval = 0
        if let vault {
            // Kept on the device, so many short visits add up (`NewerCopyWait`).
            vault.newerCopyMemory = renameSlips.map { $0.fileURL.deletingLastPathComponent()
                .appendingPathComponent($0.fileURL.lastPathComponent.replacingOccurrences(of: "rename-", with: "newer-copy-")) }
            let inbox = vault.url(for: vault.config.inboxFile)
            let inCloud = (try? inbox.resourceValues(forKeys: [.isUbiquitousItemKey]))?.isUbiquitousItem == true
            pause = NewerCopyWait.pause(awayFor: away, inCloud: inCloud)
            if pause > 0 { CloudFiles.startDownload(inbox) }
        }
        // A second return while a pause runs (a system sheet, a quick look at another app): the
        // pause that runs does the look at its end. It must not be ended here without one.
        if pause == 0, frontPausePending {
            if lookFirst { checkForExternalChanges() }
            return
        }
        // Set before the look: a wait that seems over at this moment must not file the line now.
        if pause > 0 { Self.frontPauseUntil = Date().addingTimeInterval(pause) }
        // Numbered: an older pause that ends must not end a newer one.
        Self.frontPauseNumber += 1
        let number = Self.frontPauseNumber
        if lookFirst { checkForExternalChanges() }
        guard pause > 0 else { _ = drainOutbox(); return }
        Task { @MainActor [weak self] in
            let until = Date().addingTimeInterval(pause)
            try? await Task.sleep(for: .seconds(pause))
            guard Self.frontPauseNumber == number else { return }
            Self.frontPauseUntil = nil
            // Whatever folder is open now: one opened meanwhile gets its look here.
            guard let self, self.vault != nil else { return }
            // Slept through (iOS held the app, the Mac slept): iCloud had no time in between, so
            // the few seconds start again now.
            if Date() > until.addingTimeInterval(10) {
                self.drainOutboxAtFront(awayFor: .infinity, lookFirst: true)
                return
            }
            self.checkForExternalChanges()
            _ = self.drainOutbox()
            // Both waited for the same few seconds.
            self.applyWidgetTicks()
            self.syncAgainIfIOSStoppedOne()
        }
    }

    /// The tasks of a late voice summary that only wait for a newer copy of their note go into
    /// the waiting list, as `fileVoiceThought` does. False when there is nothing of the kind.
    func keepLateVoiceTasks(_ notListed: VoiceTasksNotListed) -> Bool {
        guard let vault, let path = notListed.target, !notListed.waiting.isEmpty else { return false }
        let target: CaptureTarget = path == vault.config.inboxFile ? .inbox : .note(path: path)
        var lost = false
        for task in notListed.waiting where capture(text: task, target: target, asTask: true) == .lost { lost = true }
        if !lost { VoiceLog.note("The tasks of a late summary wait for a newer copy of their note.") }
        return !lost
    }
}

// MARK: A rename that was cut off (build 425)

extension AppModel {
    /// The slips of renames under way (`RenameSlips`), on this device only, one file per notes
    /// folder, beside the slips of Make project.
    var renameSlips: RenameSlips? {
        guard let file = makeProjectSlips?.fileURL else { return nil }
        let name = file.lastPathComponent.replacingOccurrences(of: "make-project-", with: "rename-")
        return RenameSlips(fileURL: file.deletingLastPathComponent().appendingPathComponent(name))
    }

    /// Finishes a rename PARAGON was closed in the middle of: the notes that still name the old
    /// title are rewritten. Not while notes are still coming, or during a sync.
    func finishRenames() {
        guard let vault, !vault.isArriving, !isSyncing, notesWaitingForCloud.isEmpty, notesBeingUpdated.isEmpty,
              let slips = renameSlips, !slips.all().isEmpty else { return }
        // What an editor still holds is written first: the links are rewritten in the files.
        flushPendingEdits()
        let done = vault.finishRenames(slips, notes: notes)
        guard !done.isEmpty else { return }
        for one in done {
            if one.titlePutRight { log("rename finished after a stop: the note now carries its title \u{201C}\(one.title)\u{201D}") }
            if one.letGo {
                log("rename after a stop not finished: no note is called \u{201C}\(one.slip.newTitle)\u{201D} now; links to \u{201C}\(one.slip.oldTitle)\u{201D} were left as they are")
            } else {
                log("rename finished after a stop: \(one.rewritten) note(s) now say \u{201C}\(one.title)\u{201D}; \(one.failed.count) could not be written")
            }
        }
        reload()
        if let one = done.first(where: { !$0.failed.isEmpty }) {
            let count = one.failed.count
            errorMessage = "\(count == 1 ? "One note" : "\(count) notes") could not be written, so \(count == 1 ? "it still says" : "they still say") \u{201C}\(one.slip.oldTitle)\u{201D} instead of \u{201C}\(one.title)\u{201D}. Search for the old name to put them right."
        }
    }
}
