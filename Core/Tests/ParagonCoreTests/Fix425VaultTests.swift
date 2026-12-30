import XCTest
@testable import ParagonCore

/// Build 425, the reliability check of the notes folder (findings VAULT-2, 3, 5, 7, 8).
final class Fix425VaultTests: XCTestCase {
    private var vault: Vault!

    override func setUpWithError() throws { vault = try makeTemporaryVault() }
    override func tearDown() { removeVault(vault); vault = nil }

    // MARK: VAULT-3 — a line written by itself waits for the newer copy

    func testTheRuleWaitsOnlyForANewerCopyAndNeverForEver() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(NewerCopyWait.waits(presence: .here, firstSeen: nil, now: start))
        XCTAssertFalse(NewerCopyWait.waits(presence: .away, firstSeen: nil, now: start), "a note not here has its own rule")
        XCTAssertTrue(NewerCopyWait.waits(presence: .stale, firstSeen: nil, now: start))
        XCTAssertTrue(NewerCopyWait.waits(presence: .stale, firstSeen: start, now: start.addingTimeInterval(119)))
        XCTAssertFalse(NewerCopyWait.waits(presence: .stale, firstSeen: start, now: start.addingTimeInterval(120)))
        XCTAssertFalse(NewerCopyWait.waits(presence: .stale, firstSeen: start, now: start.addingTimeInterval(-5)), "a clock set back")
        XCTAssertEqual(NewerCopyWait.pause(awayFor: nil, inCloud: true), 0)
        XCTAssertEqual(NewerCopyWait.pause(awayFor: 10, inCloud: true), 0)
        XCTAssertEqual(NewerCopyWait.pause(awayFor: 300, inCloud: false), 0)
        XCTAssertEqual(NewerCopyWait.pause(awayFor: 300, inCloud: true), NewerCopyWait.pauseAtFront)
    }

    func testACapturedLineWaitsWhileANewerInboxIsComingAndIsFiledAfterwards() throws {
        var presence = CloudFiles.Presence.stale
        vault.presenceForNewerCopy = { _ in presence }
        let before = try vault.loadNote(relativePath: "Inbox.md").text
        let item = CaptureItem(text: "Buy screws")
        XCTAssertThrowsError(try vault.capture(item)) { XCTAssertEqual($0 as? VaultError, .notDownloadedYet("Inbox.md")) }
        XCTAssertEqual(try vault.loadNote(relativePath: "Inbox.md").text, before, "written into the older copy")
        XCTAssertTrue(vault.hasLinesWaitingForNewerCopy)
        XCTAssertFalse(vault.takeEndedNewerCopyWaits(), "the newer copy is still coming")
        // The newer copy is here: the look is due once, and the line goes in.
        presence = .here
        XCTAssertTrue(vault.takeEndedNewerCopyWaits())
        XCTAssertFalse(vault.takeEndedNewerCopyWaits(), "said once")
        try vault.capture(item)
        XCTAssertTrue(try vault.loadNote(relativePath: "Inbox.md").text.contains("Buy screws"))
    }

    func testOfflineTheLineIsFiledAfterTheLimitAsBefore() throws {
        vault.presenceForNewerCopy = { _ in .stale }
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertThrowsError(try vault.stopWhileNewerCopyComes("Inbox.md", now: start))
        XCTAssertThrowsError(try vault.stopWhileNewerCopyComes("Inbox.md", now: start.addingTimeInterval(60)))
        XCTAssertFalse(vault.takeEndedNewerCopyWaits(now: start.addingTimeInterval(60)))
        XCTAssertTrue(vault.takeEndedNewerCopyWaits(now: start.addingTimeInterval(121)))
        XCTAssertNoThrow(try vault.stopWhileNewerCopyComes("Inbox.md", now: start.addingTimeInterval(121)))
        // Still offline a little later: no second wait.
        XCTAssertNoThrow(try vault.stopWhileNewerCopyComes("Inbox.md", now: start.addingTimeInterval(300)))
        // Much later it is another newer copy: one more wait, again with an end.
        XCTAssertThrowsError(try vault.stopWhileNewerCopyComes("Inbox.md", now: start.addingTimeInterval(1000)))
        XCTAssertNoThrow(try vault.stopWhileNewerCopyComes("Inbox.md", now: start.addingTimeInterval(1121)))
    }

    func testASeedboardTickAndAVoiceLineWaitToo() throws {
        var inbox = try vault.loadNote(relativePath: "Inbox.md")
        inbox.append(task: TaskItem(title: "Oil the worktop"))
        try vault.save(inbox)
        vault.presenceForNewerCopy = { $0 == "Inbox.md" ? .stale : .here }
        XCTAssertThrowsError(try vault.tickSeedboardDone(SeedboardDone(words: "Oil the worktop", board: "b", place: "inbox", path: nil)))
        let before = try vault.loadNote(relativePath: "Inbox.md").text
        let thought = VoiceThought(transcript: "An idea about the shed", tasks: [], recordedAt: Date(timeIntervalSince1970: 1_800_000_000), duration: 12)
        let filed = try vault.fileVoiceThoughtNote(thought, today: DateOnly(year: 2026, month: 12, day: 30))
        XCTAssertFalse(filed.listed, "the voice note is saved; its line goes by the waiting list")
        XCTAssertTrue(CloudFiles.exists(vault.url(for: filed.path)))
        XCTAssertEqual(try vault.loadNote(relativePath: "Inbox.md").text, before)
    }

    // MARK: VAULT-2 — a copy that has only partly arrived

    func testACopyThatHasOnlyPartlyArrivedIsNotWholeAndItsRestoreSaysSo() throws {
        var notes: [Note] = []
        for name in ["Roof", "Garden", "Shed", "Boat"] {
            var note = try vault.createNote(kind: .project, title: name)
            note.text += "\n- [ ] as it was in the copy\n"
            notes.append(try vault.save(note))
        }
        let made = try XCTUnwrap(try vault.makeBackup(reason: "daily"))
        XCTAssertTrue(try XCTUnwrap(vault.backups().first).isWhole)
        XCTAssertEqual(vault.backups().first?.noteCount, made.noteCount, "counted from the list as it was counted by walking")
        // The same copy as another device made it, arriving here under its own name.
        let backup = VaultBackup(folderName: "2026-12-29 0900~daily", date: Date(timeIntervalSince1970: 1_798_534_800), noteCount: 0, reason: "daily")
        let folder = vault.backupsURL.appendingPathComponent(backup.folderName)
        try FileManager.default.copyItem(at: vault.backupsURL.appendingPathComponent(made.folderName), to: folder)
        // What this device sees while the copy is still arriving: two notes not listed yet.
        try FileManager.default.removeItem(at: folder.appendingPathComponent(notes[2].relativePath))
        try FileManager.default.removeItem(at: folder.appendingPathComponent(notes[3].relativePath))
        for note in notes {
            var changed = try vault.loadNote(relativePath: note.relativePath)
            changed.text = changed.text.replacingOccurrences(of: "as it was in the copy", with: "changed since")
            _ = try vault.save(changed)
        }
        // A second vault object: this device has not made the copy and holds nothing about it.
        let listed = try XCTUnwrap(vault.backups().first { $0.folderName == backup.folderName })
        XCTAssertEqual(listed.missingNotes, 2)
        XCTAssertEqual(listed.missingWords, "2 notes missing")
        let result = try vault.restore(listed)
        XCTAssertFalse(result.isComplete)
        XCTAssertEqual(Set(result.failed), [notes[2].relativePath, notes[3].relativePath])
        XCTAssertFalse(RestoreResult.lineSaysAllWentWell(result.line(stamp: "2026-12-30 09:00")))
    }

    func testACopyWhoseListHasNotArrivedMayHaveNotesMissing() throws {
        _ = try vault.createNote(kind: .project, title: "Roof")
        let backup = try XCTUnwrap(try vault.makeBackup(reason: "daily"))
        let folder = vault.backupsURL.appendingPathComponent(backup.folderName)
        try FileManager.default.removeItem(at: folder.appendingPathComponent("signature.txt"))
        let listed = try XCTUnwrap(vault.backups().first { $0.folderName == backup.folderName })
        XCTAssertNil(listed.missingNotes)
        XCTAssertEqual(listed.missingWords, "some notes may be missing")
        XCTAssertFalse(try vault.restore(listed).isComplete)
    }

    func testTheListNamesItsFilesAlsoWithAnAtInTheName() {
        let list = "Projects/Roof.md@1800000000.5@120\nProjects/Mail @ home.md@1800000001.0@80\nAreas/Gone.md@0.0@0@away\nAreas/Full.md@1800000002.0@10@skipped"
        XCTAssertEqual(CopyCheck.pathsNamed(in: list), ["Projects/Roof.md", "Projects/Mail @ home.md"])
        XCTAssertEqual(CopyCheck.pathsNamed(in: "x"), [])
    }

    // MARK: VAULT-5 — a file that could not be copied is marked, so the next copy is made

    func testAFileThatCouldNotBeCopiedIsMarkedInTheCopysList() {
        let list = "Areas/Home.md@1800000000.0@10\nProjects/Roof.md@1800000000.5@120\nAreas/Gone.md@0.0@0@away"
        let marked = CopyCheck.marking(skipped: ["Projects/Roof.md", "Areas/Gone.md"], in: list)
        XCTAssertEqual(marked, "Areas/Home.md@1800000000.0@10\nProjects/Roof.md@1800000000.5@120@skipped\nAreas/Gone.md@0.0@0@away")
        XCTAssertNotEqual(marked, list, "the next copy must not take the notes for unchanged")
        XCTAssertEqual(CopyCheck.marking(skipped: [], in: list), list)
        // Tried again, but not at every look: after six hours.
        let made = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertTrue(CopyCheck.saysUnchanged(last: list, now: list, lastMade: made, at: made.addingTimeInterval(86_400)))
        XCTAssertTrue(CopyCheck.saysUnchanged(last: marked, now: list, lastMade: made, at: made.addingTimeInterval(600)))
        XCTAssertFalse(CopyCheck.saysUnchanged(last: marked, now: list, lastMade: made, at: made.addingTimeInterval(7 * 3600)))
        XCTAssertFalse(CopyCheck.saysUnchanged(last: marked, now: list + "\nAreas/New.md@1800000003.0@5", lastMade: made, at: made.addingTimeInterval(600)))
    }

    // MARK: VAULT-8 — a whole copy is not walked again

    func testAWholeCopyIsCountedOnceAndAHalfOneEveryTime() throws {
        _ = try vault.createNote(kind: .project, title: "Roof")
        let garden = try vault.createNote(kind: .project, title: "Garden")
        let backup = try XCTUnwrap(try vault.makeBackup(reason: "daily"))
        let folder = vault.backupsURL.appendingPathComponent(backup.folderName)
        let first = try XCTUnwrap(CopyCheck.facts(of: folder))
        XCTAssertEqual(first.notesNotThere, 0)
        // Taken out behind its back (never done by PARAGON): a whole copy is not asked again.
        try FileManager.default.removeItem(at: folder.appendingPathComponent(garden.relativePath))
        XCTAssertEqual(CopyCheck.facts(of: folder), first)
        // A copy that is not whole is looked at each time, so it becomes whole when the rest arrives.
        _ = try vault.createNote(kind: .project, title: "Shed")
        let second = try XCTUnwrap(try vault.makeBackup(reason: "manual", now: Date().addingTimeInterval(120)))
        let other = vault.backupsURL.appendingPathComponent("2026-12-29 0900~daily")
        try FileManager.default.copyItem(at: vault.backupsURL.appendingPathComponent(second.folderName), to: other)
        let parked = vault.rootURL.appendingPathComponent("parked.md")
        try FileManager.default.moveItem(at: other.appendingPathComponent(garden.relativePath), to: parked)
        XCTAssertEqual(CopyCheck.facts(of: other)?.notesNotThere, 1)
        try FileManager.default.moveItem(at: parked, to: other.appendingPathComponent(garden.relativePath))
        XCTAssertEqual(CopyCheck.facts(of: other)?.notesNotThere, 0)
    }

    // MARK: VAULT-7 — a rename that was cut off is finished at the next start

    private func slips() -> RenameSlips {
        RenameSlips(fileURL: vault.rootURL.deletingLastPathComponent().appendingPathComponent("rename-\(UUID().uuidString).json"))
    }

    func testARenameCutOffBeforeItsLinksIsFinishedAtTheNextStart() throws {
        let slips = slips()
        defer { try? FileManager.default.removeItem(at: slips.fileURL) }
        let roof = try vault.createNote(kind: .project, title: "Roof")
        var garden = try vault.createNote(kind: .project, title: "Garden")
        garden.text += "\nSee [[Roof]] first.\n"
        garden = try vault.save(garden)
        // The app was closed after the note got its new name and before any link was rewritten.
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        slips.add(RenameSlip(oldTitle: "Roof", newTitle: "New roof", oldPath: roof.relativePath, at: start))
        _ = try vault.rename(roof, to: "New roof")
        XCTAssertTrue(try vault.loadNote(relativePath: garden.relativePath).text.contains("[[Roof]]"))
        // The next start, before the notes are read: the slip waits.
        XCTAssertTrue(vault.finishRenames(slips, notes: [], now: start.addingTimeInterval(30)).isEmpty)
        XCTAssertEqual(slips.all().count, 1)
        let done = vault.finishRenames(slips, notes: try vault.allNotes(), now: start.addingTimeInterval(60))
        XCTAssertEqual(done.count, 1)
        XCTAssertEqual(done.first?.rewritten, 1)
        XCTAssertTrue(try vault.loadNote(relativePath: garden.relativePath).text.contains("[[New roof]]"))
        XCTAssertTrue(slips.all().isEmpty)
    }

    func testAWholeRenameLeavesNoSlipAndASlipThatNeverHappenedTouchesNothing() throws {
        let slips = slips()
        defer { try? FileManager.default.removeItem(at: slips.fileURL) }
        let roof = try vault.createNote(kind: .project, title: "Roof")
        var garden = try vault.createNote(kind: .project, title: "Garden")
        garden.text += "\nSee [[Shed]] and [[Roof]].\n"
        garden = try vault.save(garden)
        _ = try vault.rename(roof, to: "New roof", updating: try vault.allNotes(), slips: slips)
        XCTAssertTrue(slips.all().isEmpty)
        XCTAssertTrue(try vault.loadNote(relativePath: garden.relativePath).text.contains("[[New roof]]"))
        // Closed before the rename itself: the note still has its old name.
        let shed = try vault.createNote(kind: .project, title: "Shed")
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        slips.add(RenameSlip(oldTitle: "Shed", newTitle: "Boat house", oldPath: shed.relativePath, at: start))
        XCTAssertTrue(vault.finishRenames(slips, notes: try vault.allNotes(), now: start.addingTimeInterval(60)).isEmpty)
        XCTAssertTrue(try vault.loadNote(relativePath: garden.relativePath).text.contains("[[Shed]]"))
        XCTAssertTrue(slips.all().isEmpty)
    }

    func testASlipIsLetGoWhenItIsNotClearAnyMore() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let slip = RenameSlip(oldTitle: "Roof", newTitle: "New roof", oldPath: "Projects/Roof.md", at: start)
        XCTAssertEqual(slip.standing(titles: ["New roof", "Garden"], oldPathIsThere: false, now: start.addingTimeInterval(60)), .finish)
        XCTAssertEqual(slip.standing(titles: ["Roof", "Garden"], oldPathIsThere: true, now: start.addingTimeInterval(60)), .neverHappened)
        // A note goes by the old name again (made on another device): its links are its own.
        XCTAssertEqual(slip.standing(titles: ["Roof", "New roof"], oldPathIsThere: true, now: start.addingTimeInterval(60)), .letGo)
        XCTAssertEqual(slip.standing(titles: ["Garden"], oldPathIsThere: false, now: start.addingTimeInterval(60)), .letGo)
        XCTAssertEqual(slip.standing(titles: ["New roof"], oldPathIsThere: false, now: start.addingTimeInterval(8 * 86_400)), .letGo)
    }
}
