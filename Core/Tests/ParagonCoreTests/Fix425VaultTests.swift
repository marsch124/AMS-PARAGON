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
        XCTAssertFalse(NewerCopyWait.waits(presence: .here, waited: 0))
        XCTAssertFalse(NewerCopyWait.waits(presence: .away, waited: 0), "a note not here has its own rule")
        XCTAssertTrue(NewerCopyWait.waits(presence: .stale, waited: 0))
        XCTAssertTrue(NewerCopyWait.waits(presence: .stale, waited: 119))
        XCTAssertFalse(NewerCopyWait.waits(presence: .stale, waited: 120))
        // Only time at work counts: a long gap (the background) counts as one step.
        XCTAssertEqual(NewerCopyWait.step(since: nil, now: start), 0)
        XCTAssertEqual(NewerCopyWait.step(since: start, now: start.addingTimeInterval(10)), 10)
        XCTAssertEqual(NewerCopyWait.step(since: start, now: start.addingTimeInterval(3600)), NewerCopyWait.longestStep)
        XCTAssertEqual(NewerCopyWait.step(since: start, now: start.addingTimeInterval(-5)), 0, "a clock set back")
        XCTAssertEqual(NewerCopyWait.pause(awayFor: nil, inCloud: true), 0)
        XCTAssertEqual(NewerCopyWait.pause(awayFor: 10, inCloud: true), 0)
        XCTAssertEqual(NewerCopyWait.pause(awayFor: 300, inCloud: false), 0)
        XCTAssertEqual(NewerCopyWait.pause(awayFor: 300, inCloud: true), NewerCopyWait.pauseAtFront)
        XCTAssertEqual(NewerCopyWait.pause(awayFor: .infinity, inCloud: true), NewerCopyWait.pauseAtFront, "a start, a wake")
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
        var presence = CloudFiles.Presence.stale
        vault.presenceForNewerCopy = { _ in presence }
        var now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertThrowsError(try vault.stopWhileNewerCopyComes("Inbox.md", now: now))
        // The looks, every ten seconds: 110 s are not enough, 120 are.
        for _ in 0..<11 {
            now.addTimeInterval(10)
            XCTAssertFalse(vault.takeEndedNewerCopyWaits(now: now))
        }
        now.addTimeInterval(10)
        XCTAssertTrue(vault.takeEndedNewerCopyWaits(now: now))
        XCTAssertNoThrow(try vault.stopWhileNewerCopyComes("Inbox.md", now: now))
        // Still offline hours later: no second wait for the same newer copy.
        XCTAssertNoThrow(try vault.stopWhileNewerCopyComes("Inbox.md", now: now.addingTimeInterval(7200)))
        // The newer copy came; the next one gets a wait of its own.
        presence = .here
        XCTAssertFalse(vault.takeEndedNewerCopyWaits(now: now.addingTimeInterval(7210)))
        presence = .stale
        XCTAssertThrowsError(try vault.stopWhileNewerCopyComes("Inbox.md", now: now.addingTimeInterval(7220)))
    }

    func testTimeInTheBackgroundDoesNotCountAndShortVisitsAddUp() throws {
        let memory = vault.rootURL.deletingLastPathComponent().appendingPathComponent("newer-copy-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: memory) }
        vault.presenceForNewerCopy = { _ in .stale }
        vault.newerCopyMemory = memory
        var now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertThrowsError(try vault.stopWhileNewerCopyComes("Inbox.md", now: now))
        // An hour in the background is not an hour waited: the line still waits.
        now.addTimeInterval(3600)
        XCTAssertFalse(vault.takeEndedNewerCopyWaits(now: now))
        XCTAssertThrowsError(try vault.stopWhileNewerCopyComes("Inbox.md", now: now))
        // Many short visits, the app closed in between: what was waited is kept on the device.
        var visits = 0
        var filed = false
        while !filed, visits < 40 {
            visits += 1
            let again = try Vault(rootURL: vault.rootURL, config: vault.config)
            again.presenceForNewerCopy = { _ in .stale }
            again.newerCopyMemory = memory
            now.addTimeInterval(86_400)
            filed = (try? again.stopWhileNewerCopyComes("Inbox.md", now: now)) != nil
        }
        XCTAssertTrue(filed, "a line must not wait without end")
        XCTAssertLessThanOrEqual(visits, 9)
    }

    func testALineHandedToAProjectAndLateVoiceTasksWaitToo() throws {
        let roof = try vault.createNote(kind: .project, title: "Roof")
        vault.presenceForNewerCopy = { $0 == roof.relativePath || $0 == "Inbox.md" ? .stale : .here }
        XCTAssertThrowsError(try vault.hand(CaptureItem(text: "Order tiles"), intoProjectAt: roof.relativePath)) {
            XCTAssertEqual($0 as? VaultError, .notDownloadedYet(roof.relativePath))
        }
        XCTAssertFalse(try vault.loadNote(relativePath: roof.relativePath).text.contains("Order tiles"))
        // A late summary: the summary goes into its note, the tasks are handed back to wait.
        var thought = VoiceThought(transcript: "About the shed", tasks: [], recordedAt: Date(timeIntervalSince1970: 1_800_000_000), duration: 12)
        thought.summaryPending = true
        let filed = try vault.fileVoiceThoughtNote(thought, today: DateOnly(year: 2026, month: 12, day: 30))
        let before = try vault.loadNote(relativePath: "Inbox.md").text
        XCTAssertThrowsError(try vault.addLateVoiceSummary(path: filed.path, summary: "The shed needs paint.", tasks: ["Buy paint"])) { error in
            let waits = error as? VoiceTasksNotListed
            XCTAssertEqual(waits?.waiting, ["Buy paint"])
            XCTAssertEqual(waits?.target, "Inbox.md")
        }
        XCTAssertEqual(try vault.loadNote(relativePath: "Inbox.md").text, before)
        XCTAssertTrue(try vault.loadNote(relativePath: filed.path).text.contains("The shed needs paint."))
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
        XCTAssertTrue(CopyCheck.saysUnchanged(last: list, now: list, lastMade: made, at: made.addingTimeInterval(86_400), reason: "manual"))
        XCTAssertTrue(CopyCheck.saysUnchanged(last: marked, now: list, lastMade: made, at: made.addingTimeInterval(600), reason: "daily"))
        XCTAssertFalse(CopyCheck.saysUnchanged(last: marked, now: list, lastMade: made, at: made.addingTimeInterval(7 * 3600), reason: "daily"))
        XCTAssertFalse(CopyCheck.saysUnchanged(last: marked, now: list + "\nAreas/New.md@1800000003.0@5", lastMade: made, at: made.addingTimeInterval(600), reason: "sync"))
    }

    func testACopyHeAsksForIsNeverHeldBackByTheSixHours() {
        let list = "Areas/Home.md@1800000000.0@10\nProjects/Roof.md@1800000000.5@120"
        let marked = CopyCheck.marking(skipped: ["Projects/Roof.md"], in: list)
        let made = Date(timeIntervalSince1970: 1_800_000_000)
        for reason in ["manual", "before restore", "rename", "before move"] {
            XCTAssertFalse(CopyCheck.saysUnchanged(last: marked, now: list, lastMade: made, at: made.addingTimeInterval(60), reason: reason), reason)
        }
    }

    func testARestoreFromACopyThatLeftNotesOutSaysSo() throws {
        let roof = try vault.createNote(kind: .project, title: "Roof")
        let garden = try vault.createNote(kind: .project, title: "Garden")
        let made = try XCTUnwrap(try vault.makeBackup(reason: "manual"))
        // The copy as a full disk (or a note still in iCloud) leaves it: the note is not in
        // it, and its list says so.
        let folder = vault.backupsURL.appendingPathComponent(made.folderName)
        try FileManager.default.removeItem(at: folder.appendingPathComponent(garden.relativePath))
        let listURL = folder.appendingPathComponent("signature.txt")
        let list = try String(contentsOf: listURL, encoding: .utf8)
        XCTAssertEqual(CopyCheck.pathsLeftOut(in: CopyCheck.marking(skipped: [garden.relativePath], in: list)), [garden.relativePath])
        XCTAssertEqual(CopyCheck.pathsLeftOut(in: "Areas/Gone.md@0.0@0@away\nAreas/Home.md@1.0@2"), ["Areas/Gone.md"])
        try CopyCheck.marking(skipped: [garden.relativePath], in: list).write(to: listURL, atomically: true, encoding: .utf8)
        let copy = VaultBackup(folderName: "2026-12-29 0900~daily", date: Date(timeIntervalSince1970: 1_798_534_800), noteCount: 0, reason: "daily")
        try FileManager.default.moveItem(at: folder, to: vault.backupsURL.appendingPathComponent(copy.folderName))
        let listed = try XCTUnwrap(vault.backups().first { $0.folderName == copy.folderName })
        XCTAssertEqual(listed.missingNotes, 1)
        let result = try vault.restore(listed)
        XCTAssertEqual(result.failed, [garden.relativePath])
        XCTAssertFalse(result.isComplete)
        XCTAssertTrue(CloudFiles.exists(vault.url(for: roof.relativePath)))
    }

    // MARK: Clearing out goes by what a copy left out when it was made, the same on every device

    func testTwoDevicesClearOutTheSameCopiesWhateverHasArrived() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        // Three weeks of daily copies, as two devices see them: on the phone some have not
        // fully arrived (more notes missing, or the list not here), on the Mac all are here.
        // One old copy (build 424) was partial when made: skipped.txt says so on both.
        func copies(arrivedEverywhere: Bool) -> [VaultBackup] {
            (0..<40).map { index in
                var copy = VaultBackup(folderName: "day \(index / 2) \(index % 2)~daily",
                                       date: now.addingTimeInterval(Double(-index) * 43_200 - 3600), noteCount: 5, reason: "daily")
                copy.wholeWhenMade = index != 9
                copy.missingNotes = index == 9 ? 2 : 0
                if !arrivedEverywhere, index % 3 == 1 { copy.missingNotes = index % 2 == 0 ? nil : 4 }
                return copy
            }
        }
        let onMac = VaultBackup.toRemove(from: copies(arrivedEverywhere: true), now: now).map(\.folderName)
        let onPhone = VaultBackup.toRemove(from: copies(arrivedEverywhere: false), now: now).map(\.folderName)
        XCTAssertFalse(onMac.isEmpty)
        XCTAssertEqual(onMac, onPhone)
        // The old partial copy is thinned out like any other: its day keeps the whole one.
        let tenDaysAgo = now.addingTimeInterval(-10 * 86_400)
        var oldPartial = VaultBackup(folderName: "old partial~daily", date: tenDaysAgo.addingTimeInterval(-7200), noteCount: 5, reason: "daily")
        oldPartial.missingNotes = 2
        oldPartial.wholeWhenMade = false
        let oldWhole = VaultBackup(folderName: "old whole~daily", date: tenDaysAgo.addingTimeInterval(-3600), noteCount: 5, reason: "daily")
        let newest = VaultBackup(folderName: "newest~daily", date: now.addingTimeInterval(-60), noteCount: 5, reason: "daily")
        XCTAssertEqual(VaultBackup.toRemove(from: [oldPartial, oldWhole, newest], now: now).map(\.folderName), ["old partial~daily"])
        // And the list sets the mark from skipped.txt alone.
        _ = try vault.createNote(kind: .project, title: "Roof")
        let garden = try vault.createNote(kind: .project, title: "Garden")
        let made = try XCTUnwrap(try vault.makeBackup(reason: "daily"))
        let other = vault.backupsURL.appendingPathComponent("2026-12-29 0900~daily")
        try FileManager.default.copyItem(at: vault.backupsURL.appendingPathComponent(made.folderName), to: other)
        try FileManager.default.removeItem(at: other.appendingPathComponent(garden.relativePath))
        let arriving = try XCTUnwrap(vault.backups().first { $0.folderName == "2026-12-29 0900~daily" })
        XCTAssertEqual(arriving.missingNotes, 1)
        XCTAssertEqual(arriving.wholeWhenMade, true)
        try garden.relativePath.write(to: other.appendingPathComponent("skipped.txt"), atomically: true, encoding: .utf8)
        XCTAssertEqual(vault.backups().first { $0.folderName == "2026-12-29 0900~daily" }?.wholeWhenMade, false)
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

    func testAStopBetweenTheMoveAndTheTitleIsPutRight() throws {
        let slips = slips()
        defer { try? FileManager.default.removeItem(at: slips.fileURL) }
        let roof = try vault.createNote(kind: .project, title: "Roof")
        var garden = try vault.createNote(kind: .project, title: "Garden")
        garden.text += "\nSee [[Roof]] first.\n"
        garden = try vault.save(garden)
        // Closed after the file got its new name and before its new title was written.
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let newPath = "Projects/New roof.md"
        slips.add(RenameSlip(oldTitle: "Roof", newTitle: "New roof", oldPath: roof.relativePath, at: start, newPath: newPath))
        try FileManager.default.moveItem(at: vault.url(for: roof.relativePath), to: vault.url(for: newPath))
        XCTAssertEqual(try vault.loadNote(relativePath: newPath).displayTitle, "Roof")
        // A note changed after the slip was written was given its title on purpose: not touched.
        let late = RenameSlips(fileURL: slips.fileURL.appendingPathExtension("late"))
        late.add(RenameSlip(oldTitle: "Roof", newTitle: "New roof", oldPath: roof.relativePath, at: Date().addingTimeInterval(-3600), newPath: newPath))
        _ = vault.finishRenames(late, notes: try vault.allNotes(), now: Date())
        XCTAssertEqual(try vault.loadNote(relativePath: newPath).displayTitle, "Roof")
        XCTAssertTrue(late.all().isEmpty)
        let done = vault.finishRenames(slips, notes: try vault.allNotes(), now: start.addingTimeInterval(60))
        XCTAssertEqual(try vault.loadNote(relativePath: newPath).displayTitle, "New roof")
        XCTAssertEqual(done.first?.titlePutRight, true)
        XCTAssertTrue(try vault.loadNote(relativePath: garden.relativePath).text.contains("[[New roof]]"))
        XCTAssertEqual(done.first?.rewritten, 1)
        XCTAssertTrue(slips.all().isEmpty)
    }

    func testARenameFinishedElsewhereUnderAnotherNameIsFollowedOrSaid() throws {
        let slips = slips()
        defer { try? FileManager.default.removeItem(at: slips.fileURL) }
        let roof = try vault.createNote(kind: .project, title: "Roof")
        var garden = try vault.createNote(kind: .project, title: "Garden")
        garden.text += "\nSee [[Roof]] first.\n"
        garden = try vault.save(garden)
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        // Cut off here; another device then called it "Tin roof".
        let id = try XCTUnwrap(roof.ownProjectID)
        _ = try vault.rename(try vault.rename(roof, to: "New roof", idToWrite: id), to: "Tin roof")
        slips.add(RenameSlip(oldTitle: "Roof", newTitle: "New roof", oldPath: roof.relativePath, at: start, projectID: id))
        let done = vault.finishRenames(slips, notes: try vault.allNotes(), now: start.addingTimeInterval(60))
        XCTAssertEqual(done.first?.title, "Tin roof")
        XCTAssertTrue(try vault.loadNote(relativePath: garden.relativePath).text.contains("[[Tin roof]]"))
        // Without an id nothing is guessed, and it is said.
        var shed = try vault.createNote(kind: .project, title: "Shed")
        shed.text += "\nNext to [[Boat]].\n"
        shed = try vault.save(shed)
        slips.add(RenameSlip(oldTitle: "Boat", newTitle: "Big boat", oldPath: "Projects/Boat.md", at: start))
        let unclear = vault.finishRenames(slips, notes: try vault.allNotes(), now: start.addingTimeInterval(60))
        XCTAssertEqual(unclear.first?.letGo, true)
        XCTAssertTrue(try vault.loadNote(relativePath: shed.relativePath).text.contains("[[Boat]]"))
        XCTAssertTrue(slips.all().isEmpty)
    }

    func testASlipIsLetGoWhenItIsNotClearAnyMore() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let slip = RenameSlip(oldTitle: "Roof", newTitle: "New roof", oldPath: "Projects/Roof.md", at: start)
        XCTAssertEqual(slip.standing(titles: ["New roof", "Garden"], oldPathIsThere: false, now: start.addingTimeInterval(60)), .finish(to: "New roof"))
        // Renamed once more on another device: found by its id, the links get the present name.
        XCTAssertEqual(slip.standing(titles: ["Tin roof", "Garden"], oldPathIsThere: false, presentTitle: "Tin roof", now: start.addingTimeInterval(60)), .finish(to: "Tin roof"))
        XCTAssertEqual(slip.standing(titles: ["Roof", "Garden"], oldPathIsThere: true, now: start.addingTimeInterval(60)), .neverHappened)
        // A note goes by the old name again (made on another device): its links are its own.
        XCTAssertEqual(slip.standing(titles: ["Roof", "New roof"], oldPathIsThere: true, now: start.addingTimeInterval(60)), .letGo)
        XCTAssertEqual(slip.standing(titles: ["Garden"], oldPathIsThere: false, now: start.addingTimeInterval(60)), .letGo)
        XCTAssertEqual(slip.standing(titles: ["New roof"], oldPathIsThere: false, now: start.addingTimeInterval(8 * 86_400)), .letGo)
    }
}
