import XCTest
@testable import ParagonCore

/// The code audit of 25 Dec 2026, findings 30, 31, 35, 40 and 47: backups, restores and a
/// notes folder that is still arriving. One test for each thing they guard. All names invented.
final class BackupsAndArrivalTests: XCTestCase {
    var vault: Vault!
    let fm = FileManager.default
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUpWithError() throws { vault = try makeTemporaryVault() }
    override func tearDown() { removeVault(vault) }

    private func write(_ text: String, _ path: String) throws {
        let url = vault.url(for: path)
        try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try text.write(to: url, atomically: true, encoding: .utf8)
    }

    // MARK: 30a — a copy with notes missing

    func testACopyWithNotesMissingSaysSoAndNeverReplacesAWholeOne() throws {
        _ = try vault.createNote(kind: .project, title: "Boat")
        let whole = try XCTUnwrap(vault.makeBackup(reason: "daily", now: now.addingTimeInterval(-3_600)))
        XCTAssertTrue(whole.isWhole)

        // A note that is only a placeholder here.
        try write("", "Projects/.Harbour.md.icloud")
        let part = try XCTUnwrap(vault.makeBackup(reason: "daily", now: now))
        XCTAssertEqual(part.missingNotes, 1)
        XCTAssertEqual(vault.backups().first?.missingWords, "1 note missing", "still known when read back")
        XCTAssertFalse(VaultBackup.toRemove(from: vault.backups(), now: now.addingTimeInterval(20 * 86_400))
            .contains { $0.folderName == whole.folderName }, "the last whole copy stays, whatever its age")

        // The day's copy waits for notes, but not for ever, and only one is made with gaps.
        XCTAssertTrue(DailyCopy.isDue(waiting: 0, waitedFor: 0, partMadeToday: true))
        XCTAssertFalse(DailyCopy.isDue(waiting: 3, waitedFor: 60, partMadeToday: false))
        XCTAssertTrue(DailyCopy.isDue(waiting: 3, waitedFor: 3_600, partMadeToday: false))
        XCTAssertFalse(DailyCopy.isDue(waiting: 3, waitedFor: 9_000, partMadeToday: true))
        // The wait goes on where it was after the app was closed; a clock moved back starts it anew.
        let first = now.addingTimeInterval(-4_000)
        XCTAssertEqual(DailyCopy.waitsSince(stored: nil, waiting: 3, now: now), now)
        XCTAssertEqual(DailyCopy.waitsSince(stored: first, waiting: 3, now: now), first)
        XCTAssertEqual(DailyCopy.waitsSince(stored: now.addingTimeInterval(60), waiting: 3, now: now), now)
        XCTAssertNil(DailyCopy.waitsSince(stored: first, waiting: 0, now: now))
    }

    // MARK: 30b — what a restore puts back

    func testARestoreLeavesOtherDevicesAloneAndRemovesNothing() throws {
        let note = try vault.createNote(kind: .project, title: "Boat")
        let paths = ["sync-state-MAC.json", "sync-state-PHONE.json", "devices/PHONE.json", "Deleted/Old.md"]
            .map { ".ams-para/\($0)" }
        for path in paths { try write("old", path) }
        let backup = try XCTUnwrap(vault.makeBackup(reason: "manual", now: now))
        for path in paths { try write("newer", path) }
        try fm.removeItem(at: vault.url(for: paths[3]))
        try vault.save(try vault.loadNote(relativePath: note.relativePath).settingLookingBack("later"))
        let later = try vault.createNote(kind: .project, title: "Made since")

        _ = try vault.restore(backup, deviceID: "MAC", now: now.addingTimeInterval(120))
        func text(_ path: String) -> String? { try? String(contentsOf: vault.url(for: path), encoding: .utf8) }
        XCTAssertEqual(text(paths[0]), "old", "this device's own sync memory goes with the notes")
        XCTAssertEqual(text(paths[1]), "newer")
        XCTAssertEqual(text(paths[2]), "newer")
        XCTAssertNil(text(paths[3]), "a removed note does not come back into Deleted")
        XCTAssertEqual(text(note.relativePath), note.text)
        XCTAssertNotNil(text(later.relativePath), "a note made since stays")
    }

    func testNothingIsSavedWhileARestoreRunsAndLeftoversGo() throws {
        let note = try vault.createNote(kind: .project, title: "Boat")
        try write("---\ndeleted: 2020-01-01 10:00\n---\nold", ".ams-para/Deleted/2020-01-01 1000 Old.md")
        // Work off the main thread has a vault of its own, made before the restore began.
        let own = try Vault(rootURL: vault.rootURL, config: vault.config)
        vault.isHeldForRestore = true
        own.purgeDeleted(olderThan: 30)
        XCTAssertEqual(own.deletedNotes().count, 1)
        XCTAssertFalse(own.noteDevice(VaultDevice(deviceID: "MAC", name: "Mac", build: 1, kind: "mac", seenAt: now)))
        XCTAssertEqual(own.settleParkedVersions(of: [note.relativePath]).notYet, [note.relativePath])
        XCTAssertThrowsError(try own.takeInOtherVersion(Data("{}".utf8), of: "config.json", at: now))
        XCTAssertThrowsError(try vault.save(note))
        XCTAssertThrowsError(try vault.save(config: vault.config))
        XCTAssertThrowsError(try vault.rememberTag("sea"))
        XCTAssertThrowsError(try vault.trash(note))
        XCTAssertTrue(fm.fileExists(atPath: vault.url(for: note.relativePath).path))
        vault.isHeldForRestore = false
        XCTAssertNoThrow(try vault.save(note))

        try write("half", "Projects/\(Vault.restoreTempPrefix)A1.tmp")
        vault.clearRestoreLeftovers()
        XCTAssertEqual(try fm.contentsOfDirectory(atPath: vault.url(for: "Projects").path), ["Boat.md"])
    }

    // MARK: 31 — a folder still arriving

    func testNothingIsMadeByItselfWhileTheFolderArrives() throws {
        let day = try XCTUnwrap(DateOnly("2026-12-25"))
        try fm.removeItem(at: vault.url(for: vault.config.inboxFile))
        vault.isArriving = true
        XCTAssertThrowsError(try vault.dailyNote(for: day, byItself: true))
        XCTAssertThrowsError(try vault.capture(CaptureItem(text: "Buy rope", target: .today), today: day))
        XCTAssertThrowsError(try vault.capture(CaptureItem(text: "Buy rope", target: .inbox), today: day))
        XCTAssertFalse(vault.dailyNoteExists(for: day))
        XCTAssertNoThrow(try vault.dailyNote(for: day), "what he opens himself always works")

        let empty = FolderLook(inCloud: true, isEmpty: true)
        let full = FolderLook(noteCount: 40, isVault: true, inCloud: true)
        var half = full; half.foldersNotListed = 2
        func standing(_ look: FolderLook, gathered: Bool, quiet: TimeInterval?, waited: TimeInterval) -> VaultArrival {
            VaultArrival.standing(gathered: gathered, quietFor: quiet, waited: waited, look: look)
        }
        XCTAssertFalse(VaultArrival.hasToWait(inCloud: false, justSetUp: false), "a folder outside iCloud")
        XCTAssertFalse(VaultArrival.hasToWait(inCloud: true, justSetUp: true), "a new user, also offline")
        XCTAssertTrue(VaultArrival.hasToWait(inCloud: true, justSetUp: false))
        XCTAssertEqual(standing(full, gathered: true, quiet: 1, waited: 3), .arriving)
        XCTAssertEqual(standing(full, gathered: true, quiet: 6, waited: 8), .listed)
        XCTAssertEqual(standing(half, gathered: true, quiet: 6, waited: 8), .arriving)
        XCTAssertEqual(standing(full, gathered: false, quiet: nil, waited: 61), .waitedLongEnough, "no internet")
        // A folder in it not listed, iCloud still at work, or nothing to be seen: up to ten
        // minutes, and then never as if the folder were new.
        XCTAssertEqual(standing(half, gathered: true, quiet: 60, waited: 300), .arriving)
        XCTAssertEqual(standing(full, gathered: false, quiet: 1, waited: 300), .arriving)
        XCTAssertEqual(standing(empty, gathered: true, quiet: 200, waited: 300), .arriving)
        for look in [half, empty] { XCTAssertEqual(standing(look, gathered: true, quiet: 1, waited: 600), .waitedLongEnough) }
        // The walks through the folder come further and further apart.
        var waited = 60.0, looks = 0
        while waited < VaultArrival.upperLimit { waited += VaultArrival.pause(looks: looks, waited: waited); looks += 1 }
        XCTAssertLessThan(looks, 12)
    }

    // MARK: 35 — the start log

    func testTheStartLogKeepsTheLastFiveAndSurvivesACutOffLine() throws {
        let file = vault.rootURL.appendingPathComponent("starts/starts.txt")
        for n in 1...7 {
            let log = StartLog(fileURL: file)
            log.note(.settled)   // before `begin`: nothing
            log.begin(build: 400 + n, at: now)
            log.note(.notesRead, count: 12, at: now.addingTimeInterval(0.25))
            if n < 7 { log.note(.firstScreen, at: now.addingTimeInterval(1)) }
        }
        let handle = try FileHandle(forWritingTo: file)
        _ = try handle.seekToEnd()
        try handle.write(contentsOf: Data("900 firstScr".utf8))
        try handle.close()
        let starts = StartLog(fileURL: file).starts()
        XCTAssertEqual(starts.map(\.build), [403, 404, 405, 406, 407])
        XCTAssertEqual(starts.last?.steps, [.init(phase: .notesRead, seconds: 0.25, count: 12)])
        XCTAssertEqual(starts.map(\.showedAScreen), [true, true, true, true, false])
    }

    // MARK: 40 — how many copies stay

    func testManyRenamesInADayDoNotPileUpOrPushOutTheOthers() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let evening = calendar.startOfDay(for: now).addingTimeInterval(20 * 3_600)
        func copy(_ minutesAgo: Double, _ reason: String, missing: Int? = 0) -> VaultBackup {
            VaultBackup(folderName: "\(minutesAgo)~\(reason)", date: evening.addingTimeInterval(-minutesAgo * 60),
                        noteCount: 1, reason: reason, missingNotes: missing)
        }
        let renames = (1...12).map { copy(Double($0) * 20, "rename") }
        let others = [copy(600, "daily"), copy(500, "manual"), copy(550, "before restore")]
        let gone = Set(VaultBackup.toRemove(from: renames + others, now: evening, calendar: calendar).map(\.folderName))
        XCTAssertEqual(gone, Set(renames.dropFirst(5).map(\.folderName)))

        // Copies made in the last minutes stay, however many: their rename may still be at work.
        // Several restores in a row: the first one's copy is the notes before any of it.
        let restores = (1...8).map { copy(Double($0) * 20, "before restore") }
        XCTAssertEqual(Set(VaultBackup.toRemove(from: restores, now: evening, calendar: calendar).map(\.folderName)),
                       Set(restores[5...6].map(\.folderName)))

        let fresh = (1...8).map { copy(Double($0), "rename") }
        XCTAssertTrue(VaultBackup.toRemove(from: fresh, now: evening, calendar: calendar).isEmpty)

        // Of a day long ago, the whole copy stays and not the newer one with notes missing.
        let week = 5.0 * 24 * 60
        let old = [copy(week, "daily", missing: 4), copy(week + 60, "daily")]
        XCTAssertEqual(VaultBackup.toRemove(from: fresh + old, now: evening, calendar: calendar).map(\.folderName),
                       [old[0].folderName])
    }

    // MARK: 47 — the other version of what is not a note

    func testTheOtherVersionOfAListIsPutInAndOfTheSettingsKept() throws {
        try write("# Plan\n", "Work/Plan.md")
        let besides = vault.pathsBesidesNotes()
        for path in ["Work/Plan.md", "Templates/Project.md", ".ams-para/config.json", ".ams-para/searches.json",
                     ".ams-para/tags.json", ".ams-para/first.json"] {
            XCTAssertTrue(besides.contains(path), path)
        }
        let encoder = JSONEncoder()
        try vault.addSavedSearch(name: "Boat", query: "boat")
        let theirs = [SavedSearch(name: "boat", query: "boat"), SavedSearch(name: "Boat", query: "sail"),
                      SavedSearch(name: "Garden", query: "garden")]
        XCTAssertEqual(try vault.takeInOtherVersion(encoder.encode(theirs), of: "searches.json", at: now), .joined)
        XCTAssertEqual(vault.savedSearches().map(\.name), ["Boat", "Boat 2", "Garden"])
        XCTAssertEqual(try vault.takeInOtherVersion(encoder.encode(theirs), of: "searches.json", at: now), .nothingNew)

        try vault.rememberTag("sea")
        XCTAssertEqual(try vault.takeInOtherVersion(encoder.encode(["Sea", "rope"]), of: "tags.json", at: now), .joined)
        XCTAssertEqual(vault.knownTags(), ["sea", "rope"])

        let picks = FirstPicks(byDay: ["2026-12-25": [FirstPick(notePath: "Projects/Boat.md", title: "Buy rope")]])
        XCTAssertEqual(try vault.takeInOtherVersion(encoder.encode(picks), of: "first.json", at: now), .joined)
        XCTAssertEqual(vault.firstPicks(), picks)

        let before = vault.config
        var other = before
        other.workFolder = "Office"
        XCTAssertEqual(try vault.takeInOtherVersion(encoder.encode(before), of: "config.json", at: now), .nothingNew)
        XCTAssertEqual(try vault.takeInOtherVersion(encoder.encode(other), of: "config.json", at: now), .keptBeside)
        XCTAssertEqual(vault.configOnDisk(), before, "the settings in use are not touched")

        // Settings whose contents iCloud has taken off this device are not written over.
        try fm.moveItem(at: vault.configURL, to: CloudFiles.placeholderURL(for: vault.configURL))
        XCTAssertThrowsError(try vault.save(config: other))
        XCTAssertFalse(fm.fileExists(atPath: vault.configURL.path))
    }

    // MARK: After a restore, the sync

    private func device(_ id: String, _ store: InMemoryRemindersStore) -> SyncEngine {
        let engine = SyncEngine(vault: vault, store: store, deviceID: id)
        engine.goneGrace = 0
        engine.listsWait = 0
        return engine
    }

    /// Four tasks removed and synced, one renamed, one ticked in Reminders; then the restore.
    /// `order` is which device syncs when.
    private func tasksAfterARestore(syncing order: [String], losing memory: Bool = false) async throws -> [String] {
        vault = try makeTemporaryVault()
        defer { removeVault(vault) }
        let store = InMemoryRemindersStore(lists: ["Reminders"])
        var note = try vault.createNote(kind: .project, title: "Boat")
        note.body = "- [ ] Rope\n- [ ] Paint\n- [ ] Sail\n- [ ] Anchor\n- [ ] Lamp\n- [ ] Map\n"
        try vault.save(note)
        for id in ["mac", "phone", "mac"] { try await device(id, store).run() }
        let backup = try XCTUnwrap(vault.makeBackup(reason: "manual"))
        if memory { try fm.removeItem(at: vault.backupsURL.appendingPathComponent("\(backup.folderName)/.ams-para/sync-state-mac.json")) }

        note = try vault.loadNote(relativePath: note.relativePath)
        note.body = note.lines.filter { $0.contains("Lamp") || $0.contains("Map") }.joined(separator: "\n")
            .replacingOccurrences(of: "Map", with: "Chart") + "\n- [ ] Made since\n"
        try vault.save(note)
        let lamp = try XCTUnwrap(store.records.values.first { $0.title == "Lamp" })
        store.simulateUserEdit(identifier: lamp.identifier) { $0.isCompleted = true; $0.completedAt = Date() }
        // The phone has not synced since: its memory still says all six are linked.
        for _ in 0..<2 { try await device("mac", store).run(allowMassChanges: true) }
        XCTAssertEqual(store.records.values.map(\.title).sorted(), ["Chart", "Lamp", "Made since"])

        try await Task.sleep(for: .milliseconds(20))
        _ = try vault.restore(backup, deviceID: "mac")
        for id in order { try await device(id, store).run() }

        let after = try vault.loadNote(relativePath: note.relativePath).tasks
        XCTAssertEqual(after.map(\.title), ["Rope", "Paint", "Sail", "Anchor", "Lamp", "Map"])
        XCTAssertEqual(store.records.values.filter { !$0.isCompleted }.map(\.title).sorted(),
                       ["Anchor", "Lamp", "Made since", "Map", "Paint", "Rope", "Sail"], "\(order)")
        // Finished with it: a reminder removed from now on cancels its task, as ever.
        let rope = try XCTUnwrap(store.records.values.first { $0.title == "Rope" })
        try await store.delete(identifier: rope.identifier)
        for _ in 0..<2 { try await device("mac", store).run() }
        XCTAssertEqual(try vault.loadNote(relativePath: note.relativePath).tasks.first?.status, .cancelled)
        return after.filter { $0.status == .open }.map(\.title)
    }

    func testRestoredTasksStayWhicheverDeviceSyncsFirst() async throws {
        removeVault(vault)
        let all = ["Rope", "Paint", "Sail", "Anchor", "Lamp", "Map"]
        for order in [["mac", "mac", "phone", "phone", "mac"], ["phone", "phone", "mac", "mac", "phone"],
                      ["phone", "mac", "phone", "mac"]] {
            let open = try await tasksAfterARestore(syncing: order)
            XCTAssertEqual(open, all, "\(order)")
            // The copy holds no memory of this device: the newer one here is set aside.
            let without = try await tasksAfterARestore(syncing: order, losing: true)
            XCTAssertEqual(without, all, "\(order), no memory in the copy")
        }
        vault = try makeTemporaryVault()
    }

    func testTheRestoreMarkEndsAfterADayForTheOtherDevices() {
        let restore = LastRestore(at: now, deviceID: "mac")
        var state = SyncState()
        state.lastRun = now.addingTimeInterval(-3600)
        let nextWeek = now.addingTimeInterval(7 * 86_400)
        XCTAssertTrue(restore.isOpen(for: state, deviceID: "phone", now: now.addingTimeInterval(60)))
        XCTAssertFalse(restore.isOpen(for: state, deviceID: "phone", now: nextWeek))
        XCTAssertTrue(restore.isOpen(for: state, deviceID: "mac", now: nextWeek), "the device that restored")
        state.settledRestore = restore.id
        XCTAssertFalse(restore.isOpen(for: state, deviceID: "mac", now: now))
    }

    // MARK: The reviewer's small ones

    func testTheWantedDayIsReadBeforeOrBehindTheRule() throws {
        for marks in ["@repeat(monthly) @repeat(day 31)", "@repeat(day 31) @repeat(monthly)", "@repeat(Day 31) @repeat(monthly)"] {
            XCTAssertEqual(TaskParser.parse(line: "- [ ] Pay rent >2026-02-28 \(marks)")?.serialized,
                           "- [ ] Pay rent >2026-02-28 @repeat(monthly) @repeat(day 31)", marks)
        }
    }

    func testASecondVersionOfAHiddenWorkNoteIsNotNamed() {
        var found = ParkedVersionsFound()
        found.kept = [.init(note: "Work/Secret plan.md", noteTitle: "Secret plan", copy: "c", copyTitle: "Secret plan (conflict)")]
        XCTAssertEqual(found.message(hiding: "Work")?.contains("Secret"), false)
        XCTAssertEqual(found.message?.contains("Secret plan"), true)
        found.kept[0].note = "Projects/Boat.md"
        XCTAssertEqual(found.message(hiding: "Work"), found.message)
    }

    func testAFileNobodyChangedIsWrittenBackByteForByte() throws {
        for text in ["\u{FEFF}---\r\ntitle: Boat\r\ntags: []\r\n---\r\nRope\r\n", "\u{FEFF}Rope", "---\ntitle: Boat\n---", "---\n---\nRope"] {
            try write(text, "Projects/Boat.md")
            try vault.save(try vault.loadNote(relativePath: "Projects/Boat.md"))
            XCTAssertEqual(try Data(contentsOf: vault.url(for: "Projects/Boat.md")), Data(text.utf8), text)
        }
    }

    func testAnOddlyWrittenNoteMovesToDeletedAndBackAsItIs() throws {
        let bytes = Data("# Old\nK".utf8) + Data([0xF6]) + Data("p\n".utf8)
        let path = "Projects/Old.md"
        try bytes.write(to: vault.url(for: path))
        try vault.moveToDeleted(try vault.loadNote(relativePath: path))
        let deleted = try XCTUnwrap(vault.deletedNotes().first)
        XCTAssertEqual(deleted.originalPath, path)
        XCTAssertEqual(deleted.title, "Old")
        XCTAssertFalse(fm.fileExists(atPath: vault.url(for: path).path))
        XCTAssertEqual(try vault.restore(deleted).relativePath, path)
        XCTAssertEqual(try Data(contentsOf: vault.url(for: path)), bytes)
        XCTAssertEqual(try fm.contentsOfDirectory(atPath: vault.deletedFolderURL.path), [])

        // The other version of a note, in such letters: kept as the file it is, once.
        try write("# Old\n", path)
        let other = ParkedVersion(text: "# Old\nKöp\n", modifiedAt: now, bytes: bytes)
        let copies = try vault.keepParkedCopies(of: path, versions: [other, other])
        XCTAssertEqual(copies.count, 1)
        XCTAssertEqual(try Data(contentsOf: vault.url(for: copies[0].relativePath)), bytes)
        XCTAssertEqual(try vault.keepParkedCopies(of: path, versions: [other]).map(\.relativePath), copies.map(\.relativePath))
        // And the other way round: the note in such letters, the other version an ordinary one.
        try bytes.write(to: vault.url(for: path))
        XCTAssertEqual(try vault.keepParkedCopies(of: path, versions: [ParkedVersion(text: "Rope\n", modifiedAt: now.addingTimeInterval(120))])
            .map(\.text), ["Rope\n"])
    }

    func testALetterCutOffAtTheEndDoesNotTurnTheWholeNote() throws {
        let cut = Data("Köp båt".utf8) + Data([0xC3])
        XCTAssertEqual(Vault.decode(cut)?.text, "Köp båt\u{FFFD}")
        XCTAssertEqual(Vault.decode(cut)?.guessed, true)
        XCTAssertEqual(Vault.decode(Data("Rope ".utf8) + Data([0xE2, 0x82, 0x0A]))?.text, "Rope \u{FFFD}\n")
        XCTAssertEqual(Vault.decode(Data("Caf".utf8) + Data([0xE9]))?.text, "Café", "the older kind of letters")
    }
}
