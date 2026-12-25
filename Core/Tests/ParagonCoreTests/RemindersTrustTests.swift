import XCTest
@testable import ParagonCore

/// The code audit of 25 December 2026, findings 20–25 and 49 (the Reminders sync). Each test
/// is named by what it guards; the number is the finding's.
final class RemindersTrustTests: XCTestCase {
    var vault: Vault!
    var store: InMemoryRemindersStore!
    var engine: SyncEngine!

    override func setUpWithError() throws {
        vault = try makeTemporaryVault()
        store = InMemoryRemindersStore(lists: ["Reminders"])
        engine = device("mac")
    }

    override func tearDown() { removeVault(vault) }

    private func device(_ id: String) -> SyncEngine {
        let engine = SyncEngine(vault: vault, store: store, deviceID: id)
        engine.goneGrace = 0
        engine.listsWait = 0
        return engine
    }

    @discardableResult
    private func note(_ title: String, _ body: String, kind: ParaKind = .project) throws -> Note {
        var note = try vault.createNote(kind: kind, title: title)
        note.body = body
        return try vault.save(note)
    }

    private func project(_ title: String) throws -> Note { try vault.loadNote(relativePath: "Projects/\(title).md") }

    private func setBody(_ title: String, _ body: String) throws {
        var note = try project(title)
        note.body = body
        try vault.save(note, force: true)
    }

    private func titles(in list: String) async throws -> [String] {
        try await store.reminders(inList: list).map(\.title).sorted()
    }

    private func reminder(_ title: String) throws -> ReminderRecord {
        try XCTUnwrap(store.records.values.first { $0.title == title })
    }

    // MARK: 20

    func testATickInRemindersIsKeptWhenAnotherDeviceLinksTheTaskForTheFirstTime() async throws {
        try note("Trip", "- [ ] Book hotel\n")
        let phone = device("phone")
        try await engine.run()
        try await phone.run()
        // Not the phone's first sync any more. The Mac adds two tasks; one is ticked in Apple
        // Reminders and the other renamed there before the phone syncs.
        try setBody("Trip", try project("Trip").body + "- [ ] Pack\n- [ ] Buy maps\n")
        try await engine.run()
        store.simulateUserEdit(identifier: try reminder("Pack").identifier) { $0.isCompleted = true; $0.completedAt = Date() }
        store.simulateUserEdit(identifier: try reminder("Buy maps").identifier) { $0.title = "Buy paper maps" }

        let report = try await phone.run()
        XCTAssertEqual(report.conflicts, [])
        XCTAssertTrue(try reminder("Pack").isCompleted)
        XCTAssertEqual(try project("Trip").tasks.filter(\.isDone).map(\.title), ["Pack"])
        XCTAssertTrue(try project("Trip").tasks.contains { $0.title == "Buy paper maps" })
    }

    func testANewTaskIsNotTickedByAnOldCompletedReminderWithTheSameMark() async throws {
        try note("Trip", "- [ ] Pack\n")
        try await engine.run()
        let old = try reminder("Pack").identifier
        store.simulateUserEdit(identifier: old) { $0.isCompleted = true; $0.completedAt = Date(timeIntervalSinceNow: -2 * 86_400) }
        // The note is removed (completed reminders stay), and made again with the same words.
        let gone = try project("Trip")
        try vault.trash(gone)
        try await engine.releaseReminders(of: gone, .keep)
        try note("Trip", "- [ ] Pack\n")

        try await engine.run()
        let task = try XCTUnwrap(try project("Trip").tasks.first)
        XCTAssertFalse(task.isDone, "typed anew: not done")
        XCTAssertEqual(store.records[old]?.isCompleted, true, "the old one stays as it was")
        XCTAssertEqual(store.records.values.filter { !$0.isCompleted && $0.title == "Pack" }.count, 1)
        // The other device agrees, and nothing goes back and forth.
        let phone = try await device("phone").run()
        XCTAssertEqual(phone.changeCount, 0)
        let again = try await engine.run()
        XCTAssertEqual(again.changeCount, 0)
    }

    // MARK: 21

    func testHisOwnRemovalsDoNotStopTheSyncButASlipAndAStrangersDo() async throws {
        try note("Trip", (1...4).map { "- [ ] Task \($0) ^t0000a\($0)\n" }.joined())
        try note("House", (10...34).map { "- [ ] Job \($0) ^t0000\($0)\n" }.joined())
        try await engine.run()
        try await engine.run()

        // Two of four, removed here: gone without a question.
        try setBody("Trip", "- [ ] Task 3 ^t0000a3\n- [ ] Task 4 ^t0000a4\n")
        engine.removedHere = ["t0000a1", "t0000a2"]
        let own = try await engine.run()
        XCTAssertEqual(own.remindersDeleted, 2)

        // A whole note emptied here is still asked about.
        try setBody("House", "")
        engine.removedHere = Set((10...34).map { "t0000\($0)" })
        guard case .needsConfirmation(let slip) = try await engine.sync() else { return XCTFail("25 at once must be asked") }
        XCTAssertEqual(slip.remindersToDelete, 25)

        // And the same, gone by somebody else's change, after its wait.
        engine.removedHere = []
        try await engine.run()
        guard case .needsConfirmation = try await engine.sync() else { return XCTFail("the brake must hold") }
        XCTAssertEqual(store.records.values.filter { $0.listName == "House" }.count, 25)
    }

    func testAStoppedSyncStaysVisible() {
        let then = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(SyncStatus.line(syncing: false, waiting: false, finishedAt: then, conflicts: 0, stopped: true, now: then),
                       "Sync stopped to ask you")
        XCTAssertEqual(SyncRing.mood(syncing: false, waiting: false, finishedAt: then, conflicts: 0, stopped: true, now: then), .aging)
        XCTAssertEqual(SyncRing.fill(syncing: false, waiting: false, finishedAt: then, conflicts: 0, stopped: true, now: then), 1)
        XCTAssertEqual(SyncRing.caption(syncing: true, waiting: false, finishedAt: then, conflicts: 0, stopped: true, now: then), "Syncing")
    }

    // MARK: 22

    func testOneRefusedWriteDoesNotEndTheRun() async throws {
        try note("Trip", "- [ ] Alpha\n- [ ] Beta\n- [ ] Gamma\n")
        store.refusedTitles = ["Beta"]
        let first = try await engine.run()
        XCTAssertEqual(first.writesFailed, 1)
        XCTAssertEqual(first.toLookAt, 1)
        let made = try await titles(in: "Trip")
        XCTAssertEqual(made, ["Alpha", "Gamma"])

        store.refusedTitles = []
        let second = try await engine.run()
        XCTAssertEqual(second.remindersCreated, 1, "tried again")
        XCTAssertEqual(second.writesFailed, 0)
        XCTAssertEqual(store.records.values.filter { $0.title == "Beta" }.count, 1)
    }

    // MARK: 23

    func testARenamedNoteKeepsItsListAndItsReminders() async throws {
        try note("Trip", "- [ ] Pack\n- [ ] Book hotel\n")
        let phone = device("phone")
        try await engine.run()
        try await phone.run()
        let list = store.listIDs["Trip"]
        let before = Set(store.records.keys)
        // A reminder added in the list in the same moment comes along and its list stays one.
        try await store.simulateUserCreate(list: "Trip", title: "Buy maps")
        _ = try vault.rename(try project("Trip"), to: "Trip 2027")

        let report = try await engine.run()
        XCTAssertEqual(store.lists.filter { $0.hasPrefix("Trip") }, ["Trip 2027"], "the same list, renamed")
        XCTAssertEqual(store.listIDs["Trip 2027"], list)
        XCTAssertTrue(before.isSubset(of: Set(store.records.keys)))
        XCTAssertEqual(report.remindersCreated + report.tasksCancelled + report.remindersDeleted, 0)
        XCTAssertEqual(try project("Trip 2027").tasks.count, 3)

        // The rename reaches the other device by the note and by the list; both are settled.
        let there = try await phone.run()
        XCTAssertEqual(there.changeCount, 0)
        let again = try await engine.run()
        XCTAssertEqual(again.changeCount, 0)
        XCTAssertEqual(again.warnings, [])
        XCTAssertEqual(store.lists.filter { $0.hasPrefix("Trip") }, ["Trip 2027"])
    }

    func testARenamedNoteNeverTakesOverAListAnotherNoteUses() async throws {
        try note("Garden", "- [ ] Water roses\n", kind: .area)
        try note("Shed", "- [ ] Buy screws\n")
        try await engine.run()
        _ = try vault.rename(try project("Shed"), to: "Garden")

        let report = try await engine.run()
        XCTAssertEqual(report.notesLeftOut, [])
        XCTAssertEqual(try project("Garden").frontmatter.string("reminders-list"), "Shed")
        let shed = try await titles(in: "Shed"), garden = try await titles(in: "Garden")
        XCTAssertEqual(shed, ["Buy screws"])
        XCTAssertEqual(garden, ["Water roses"])
    }

    func testASharedListAndOneThatMayNotBeRenamedKeepTheirName() async throws {
        var shared = try note("Party", "- [ ] Order cake\n")
        shared.frontmatter.set("shared-with", list: ["Kim"])
        try vault.save(shared)
        try note("Shed", "- [ ] Buy screws\n")
        try await engine.run()
        _ = try vault.rename(try project("Party"), to: "Summer party")
        _ = try vault.rename(try project("Shed"), to: "Workshop")
        store.failRenames = true

        try await engine.run()
        let party = try await titles(in: "Party"), shed = try await titles(in: "Shed")
        XCTAssertEqual(party, ["Order cake"])
        XCTAssertEqual(shed, ["Buy screws"])
        XCTAssertFalse(store.lists.contains("Summer party"))
        XCTAssertFalse(store.lists.contains("Workshop"))
        XCTAssertEqual(try project("Summer party").remindersListName, "Party")
        XCTAssertNil(try project("Workshop").frontmatter.string("reminders-list"), "refused once is not for good")
        let again = try await engine.run()
        XCTAssertEqual(again.changeCount, 0)
        let still = try await titles(in: "Shed")
        XCTAssertEqual(still, ["Buy screws"])
        // Reminders takes the new name at a later sync.
        store.failRenames = false
        let later = try await engine.run()
        XCTAssertEqual(later.changeCount, 0)
        let workshop = try await titles(in: "Workshop")
        XCTAssertEqual(workshop, ["Buy screws"])
        XCTAssertFalse(store.lists.contains("Shed"))
        XCTAssertEqual(try vault.loadSyncState(deviceID: "mac").renamedNoteLists, [:])
    }

    func testTasksMovedIntoANewNoteNeverRenameTheListTheyCameFrom() async throws {
        try note("Trip", "- [ ] Pack\n- [ ] Book hotel\n")
        try await engine.run()
        let line = try XCTUnwrap(try project("Trip").lines.first { $0.contains("Pack") })
        try setBody("Trip", try project("Trip").body.replacingOccurrences(of: line + "\n", with: ""))
        try note("Luggage", line + "\n")

        try await engine.run()
        let trip = try await titles(in: "Trip"), luggage = try await titles(in: "Luggage")
        XCTAssertEqual(trip, ["Book hotel"])
        XCTAssertEqual(luggage, ["Pack"])
    }

    // MARK: 24

    func testATaskRemovedOnAnotherDeviceDoesNotComeBackCancelled() async throws {
        try note("Trip", "- [ ] Pack\n- [ ] Book hotel\n")
        try await engine.run()
        let line = try XCTUnwrap(try project("Trip").lines.first { $0.contains("Pack") })
        // The other device took the reminder; its note has not arrived.
        try await store.delete(identifier: try reminder("Pack").identifier)
        engine.goneGrace = 120
        let first = try await engine.run()
        XCTAssertEqual(first.tasksWaitingToCancel, 1)
        XCTAssertTrue(first.isWaiting)
        XCTAssertFalse(try project("Trip").text.contains("[-]"))
        // Now it arrives, without the line.
        try setBody("Trip", try project("Trip").body.replacingOccurrences(of: line + "\n", with: ""))
        try await engine.run()
        XCTAssertFalse(try project("Trip").text.contains("Pack"))
        XCTAssertEqual(try vault.loadSyncState(deviceID: "mac").reminderGoneSince, [:])
    }

    func testANoteThatIsGoneIsSaidOnceAndAPlaceholderIsNeverGone() async throws {
        try note("Trip", "- [ ] Pack\n")
        try await engine.run()
        let file = vault.url(for: "Projects/Trip.md")
        let words = try Data(contentsOf: file)
        try FileManager.default.removeItem(at: file)
        try Data().write(to: CloudFiles.placeholderURL(for: file))
        for _ in 0..<3 { try await engine.run() }
        XCTAssertEqual(try vault.loadSyncState(deviceID: "mac").links.count, 1, "still with iCloud: not gone")

        try FileManager.default.removeItem(at: CloudFiles.placeholderURL(for: file))
        let first = try await engine.run()
        XCTAssertTrue(first.isWaiting)
        let second = try await engine.run()
        XCTAssertEqual(second.warnings.filter { $0.contains("no longer in your notes folder") }.count, 1)
        XCTAssertEqual(store.records.count, 1, "the reminder is left alone")
        let third = try await engine.run()
        XCTAssertEqual(third.warnings, [])

        // It comes back after all: linked again, nothing doubled.
        try words.write(to: file)
        try await engine.run()
        XCTAssertEqual(store.records.count, 1)
        XCTAssertEqual(try vault.loadSyncState(deviceID: "mac").links.count, 1)
    }

    func testARemovedNoteIsNotWrittenBackByASaveOrBySync() async throws {
        let held = try note("Trip", "- [ ] Pack\n")
        try await engine.run()
        store.simulateUserEdit(identifier: try reminder("Pack").identifier) { $0.isCompleted = true; $0.completedAt = Date() }
        store.beforeFetch = { [vault] in _ = try vault!.rename(try vault!.loadNote(relativePath: "Projects/Trip.md"), to: "Holiday") }
        let report = try await engine.run()
        XCTAssertFalse(vault.isThere("Projects/Trip.md"), "not made again at its old place")
        XCTAssertEqual(report.writesFailed, 1)
        XCTAssertThrowsError(try vault.save(held)) { XCTAssertEqual($0 as? VaultError, .modifiedOnDisk("Projects/Trip.md")) }
        // The tick was not remembered as done here, so it is not undone in Reminders either.
        try await engine.run()
        XCTAssertTrue(try reminder("Pack").isCompleted)
        XCTAssertEqual(try project("Holiday").tasks.map(\.isDone), [true])
    }

    // MARK: 25

    func testANoteLeftOutBecauseOfItsListIsNamed() async throws {
        try note("Garden", "- [ ] Water roses\n")
        try note("Garden", "- [ ] Buy a rake\n", kind: .area)
        let report = try await engine.run()
        let left = try XCTUnwrap(report.notesLeftOut.first)
        XCTAssertEqual(report.notesLeftOut.count, 1)
        XCTAssertEqual(left.listName, "Garden")
        XCTAssertEqual(report.toLookAt, 1)
        let now = Date()
        XCTAssertTrue(SyncStatus.line(syncing: false, waiting: false, finishedAt: now, conflicts: 0, toLookAt: 1, now: now).hasSuffix("1 to look at"))
        XCTAssertEqual(SyncRing.caption(syncing: false, waiting: false, finishedAt: now, conflicts: 0, toLookAt: 1, now: now), "Synced · 1 to look at")
    }

    // MARK: 49

    func testTwoLinesWithOneMarkInANoteBecomeTwoTasks() async throws {
        try note("Trip", "- [ ] Pack ^t0000aa\n")
        try await engine.run()
        try await engine.run()
        try setBody("Trip", "- [ ] Pack the tent ^t0000aa\n- [ ] Pack ^t0000aa\n")
        try await engine.run()
        let tasks = try project("Trip").tasks
        XCTAssertEqual(tasks.first { $0.title == "Pack" }?.id, "t0000aa", "the line it was linked to keeps it")
        XCTAssertEqual(Set(tasks.compactMap(\.id)).count, 2)
        let made = try await titles(in: "Trip")
        XCTAssertEqual(made, ["Pack", "Pack the tent"])
        let again = try await engine.run()
        XCTAssertEqual(again.changeCount, 0)
    }

    func testANewDeviceDoesNotMakeListsThatAreOnTheirWay() async throws {
        try note("Trip", "- [ ] Pack ^t0000aa\n")
        try note("Empty", "")
        let phone = device("phone")
        try await phone.run()
        XCTAssertEqual(store.lists, ["Reminders"], "nothing is made in the first sync")
        // The lists arrive in Reminders before the next one.
        _ = try await store.create(ReminderRecord(listName: "Trip", title: "Pack", notes: SyncEngine.marker(for: "t0000aa")))
        try await phone.run()
        XCTAssertEqual(store.records.count, 1)
        XCTAssertTrue(store.lists.contains("Empty"), "still missing at the second: made")
    }

    func testACompletedRepeatAndTheNextOneAreNotTwins() async throws {
        try note("Trip", "- [ ] Pack ^t0000aa\n")
        try await engine.run()
        try await engine.run()
        let first = try reminder("Pack")
        // What a repeat leaves behind: a completed one with the same mark.
        store.simulateUserEdit(identifier: first.identifier) { $0.repeats = true }
        _ = try await store.create(ReminderRecord(listName: "Trip", title: "Pack", isCompleted: true, completedAt: Date(), notes: first.notes))
        let report = try await engine.run()
        XCTAssertEqual(report.remindersDeleted, 0)
        XCTAssertEqual(store.records[first.identifier]?.isCompleted, false)
        XCTAssertEqual(store.records.count, 2)
    }

    func testATimeSetInAnotherTimeZoneIsTheSameMomentHere() async throws {
        let here = try XCTUnwrap(TimeZone(identifier: "Europe/Stockholm")), there = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        var parts = DateComponents(year: 2027, month: 1, day: 12, hour: 20, minute: 0)
        XCTAssertNil(ReminderRecord.dueMoment(of: parts, here: here), "no zone: the clock time as written")
        parts.timeZone = here
        XCTAssertNil(ReminderRecord.dueMoment(of: parts, here: here))
        parts.timeZone = there
        let moment = try XCTUnwrap(ReminderRecord.dueMoment(of: parts, here: here))

        try note("Trip", "")
        try await engine.run()
        _ = try await store.create(ReminderRecord(listName: "Trip", title: "Call the hotel", dueDate: DateOnly(year: 2027, month: 1, day: 12),
                                                  dueTime: TimeOfDay(hour: 20, minute: 0), dueMoment: moment))
        engine.timeZone = here
        try await engine.run()
        let task = try XCTUnwrap(try project("Trip").tasks.first)
        XCTAssertEqual(task.dueDate, DateOnly(year: 2027, month: 1, day: 13))
        XCTAssertEqual(task.dueTime, TimeOfDay(hour: 2, minute: 0))
        XCTAssertNil(try reminder("Call the hotel").dueMoment, "written back as the time here")
        let again = try await engine.run()
        XCTAssertEqual(again.changeCount, 0)
    }

    func testAQuestionWaitsForTheOneBeforeIt() {
        var questions = SyncWait.Questions<String>()
        questions.ask("Trip")
        questions.ask("Shed")
        XCTAssertEqual(questions.current, "Trip")
        questions.answered()
        XCTAssertEqual(questions.current, "Shed")
        questions.answered()
        questions.answered()
        XCTAssertNil(questions.current)
    }

    func testAPressThatCouldNotBeSavedIsSaidForTwoMinutes() throws {
        let name = "paragon-test-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertNil(WidgetPressTrouble.shownUntil(at: now, in: defaults))
        WidgetPressTrouble.note(at: now, in: defaults)
        XCTAssertEqual(WidgetPressTrouble.shownUntil(at: now, in: defaults), now.addingTimeInterval(120))
        XCTAssertNil(WidgetPressTrouble.shownUntil(at: now.addingTimeInterval(121), in: defaults))
    }

    // MARK: The second review (build 417)

    func testAnEditMadeHereBeforeTheFirstLinkIsNotUndone() async throws {
        try note("Trip", "- [ ] Book hotel\n")
        let phone = device("phone")
        try await engine.run()
        try await phone.run()
        try setBody("Trip", try project("Trip").body + "- [ ] Pack\n")
        try await engine.run()
        // The phone has the new line; he changes it there, and it is ticked in Reminders too.
        for (id, record) in store.records where record.title == "Pack" {
            store.simulateUserEdit(identifier: id) { $0.lastModified = Date(timeIntervalSinceNow: -60) }
        }
        try setBody("Trip", try project("Trip").body.replacingOccurrences(of: "- [ ] Pack", with: "- [ ] Pack the big bag >2027-01-10"))
        let report = try await phone.run()
        XCTAssertEqual(report.conflicts.count, 1, "said, not silent")
        let task = try XCTUnwrap(try project("Trip").tasks.last)
        XCTAssertEqual(task.title, "Pack the big bag")
        XCTAssertEqual(task.dueDate, DateOnly(year: 2027, month: 1, day: 10))
        XCTAssertEqual(try reminder("Pack the big bag").dueDate, task.dueDate)
    }

    func testATickInRemindersIsKeptWhenTheNotesWordsWin() async throws {
        try note("Trip", "- [ ] Pack ^t0000aa\n")
        try await engine.run()
        try await engine.run()
        store.simulateUserEdit(identifier: try reminder("Pack").identifier) {
            $0.isCompleted = true; $0.completedAt = Date(timeIntervalSinceNow: -60); $0.lastModified = Date(timeIntervalSinceNow: -60)
        }
        try setBody("Trip", "- [ ] Pack the big bag ^t0000aa\n")
        try await device("phone").run()
        XCTAssertEqual(try project("Trip").tasks.map(\.title), ["Pack the big bag"])
        XCTAssertEqual(try project("Trip").tasks.map(\.isDone), [true])
        XCTAssertTrue(try reminder("Pack the big bag").isCompleted)
    }

    func testAnotherDeviceFollowsARenamedListAlsoForAReminderThatIsGone() async throws {
        try note("Trip", "- [ ] Pack\n- [ ] Book hotel\n- [ ] Maps\n- [ ] Visa\n")
        let phone = device("phone")
        try await engine.run()
        try await phone.run()
        _ = try vault.rename(try project("Trip"), to: "Trip 2027")
        try await engine.run()
        try await store.delete(identifier: try reminder("Pack").identifier)
        let first = try await phone.run()
        XCTAssertEqual(first.warnings, [])
        XCTAssertEqual(first.tasksWaitingToCancel, 1)
        let second = try await phone.run()
        XCTAssertEqual(second.tasksCancelled, 1)
        XCTAssertEqual(store.lists.filter { $0.hasPrefix("Trip") }, ["Trip 2027"])
    }

    func testAListThatIsAwayStartsTheWaitAfresh() async throws {
        try note("Trip", "- [ ] Pack\n")
        try await engine.run()
        var state = try vault.loadSyncState(deviceID: "mac")
        let id = try XCTUnwrap(state.links.keys.first)
        state.reminderGoneSince = [id: Date(timeIntervalSince1970: 0)]
        try vault.save(syncState: state, deviceID: "mac")
        store.simulateUserDeleteList("Trip")
        engine = SyncEngine(vault: vault, store: store, deviceID: "mac",
                            config: { var c = vault.config; c.createMissingLists = false; return c }())
        engine.goneGrace = 0
        try await engine.run()
        XCTAssertEqual(try vault.loadSyncState(deviceID: "mac").reminderGoneSince, [:])
        XCTAssertFalse(try project("Trip").text.contains("[-]"))
    }

    func testANoteThatVanishesBeforeItsMarksAreWrittenIsLeftOutAlone() async throws {
        try note("Shed", "- [ ] Buy screws\n")
        try note("Trip", "- [ ] Pack\n")
        try await engine.run()
        try setBody("Trip", try project("Trip").body + "- [ ] Visa\n")
        try setBody("Shed", try project("Shed").body + "- [ ] Buy nails\n")
        store.beforeFetch = { [vault] in try FileManager.default.moveItem(at: vault!.url(for: "Projects/Trip.md"), to: vault!.url(for: "Projects/Holiday.md")) }
        let report = try await engine.run()
        XCTAssertEqual(report.remindersCreated, 1, "the other note goes on")
        XCTAssertEqual(report.remindersDeleted + report.tasksCancelled, 0)
        XCTAssertFalse(vault.isThere("Projects/Trip.md"))
        XCTAssertNotNil(try vault.loadSyncState(deviceID: "mac").links.values.first { $0.notePath == "Projects/Trip.md" })
        try await engine.run()
        XCTAssertEqual(store.records.values.map(\.title).sorted(), ["Buy nails", "Buy screws", "Pack", "Visa"])
    }

    func testARefusedRemovalStaysHisOwn() async throws {
        try note("Trip", "- [ ] Pack ^t0000aa\n- [ ] Maps ^t0000ab\n- [ ] Visa ^t0000ac\n")
        try await engine.run()
        try await engine.run()
        try setBody("Trip", "- [ ] Visa ^t0000ac\n")
        engine.removedHere = ["t0000aa", "t0000ab"]
        store.undeletableTitles = ["Maps"]
        let first = try await engine.run()
        XCTAssertEqual(first.removalsNotDone, ["t0000ab"])
        XCTAssertEqual(first.remindersDeleted, 1)
        store.undeletableTitles = []
        engine.removedHere = first.removalsNotDone
        let second = try await engine.run()
        XCTAssertEqual(second.remindersDeleted, 1)
        XCTAssertEqual(second.removalsNotDone, [])
    }

    func testARemovalIsRememberedForAWeek() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let dates = RemovedHere.dated(["a", "b"], from: ["a": now.addingTimeInterval(-8 * 86_400)], at: now)
        XCTAssertEqual(Set(RemovedHere.current(dates, at: now).keys), ["b"])
        XCTAssertEqual(RemovedHere.dated(["b"], from: dates, at: now.addingTimeInterval(60)), ["b": now], "keeps its first time")
    }

    func testANewDeviceWaitsAnHourForItsListsButANewUserDoesNot() async throws {
        try note("Trip", "- [ ] Pack ^t0000aa\n")
        let phone = device("phone")
        phone.listsWait = 3600
        for _ in 0..<3 { try await phone.run() }
        XCTAssertEqual(store.lists, ["Reminders"])
        phone.now = { Date(timeIntervalSinceNow: 3700) }
        try await phone.run()
        XCTAssertEqual(store.records.values.map(\.title), ["Pack"], "nothing came: made")

        let fresh = try makeTemporaryVault()
        defer { removeVault(fresh) }
        var own = try fresh.createNote(kind: .project, title: "Shed")
        own.body = "- [ ] Buy screws\n"
        try fresh.save(own)
        let empty = InMemoryRemindersStore(lists: ["Reminders"])
        let report = try await SyncEngine(vault: fresh, store: empty, deviceID: "new").run()
        XCTAssertEqual(report.remindersCreated, 1)
    }

    func testARenamedListThatArrivesBeforeTheRenamedNoteIsNotWrittenIntoIt() async throws {
        try note("Trip", "- [ ] Pack\n")
        try await engine.run()
        store.simulateUserRenameList("Trip", to: "Trip 2027")
        try await engine.run()
        XCTAssertNil(try project("Trip").frontmatter.string("reminders-list"), "not at the first look")
        XCTAssertFalse(store.lists.contains("Trip"), "and no second list")
        _ = try vault.rename(try project("Trip"), to: "Trip 2027")
        let report = try await engine.run()
        XCTAssertNil(try project("Trip 2027").frontmatter.string("reminders-list"))
        XCTAssertEqual(report.changeCount, 0)
        XCTAssertEqual(store.records.count, 1)
    }

    func testATaskDoneAMomentAgoIsNotMadeAgain() async throws {
        try note("Trip", "- [ ] Pack\n")
        try await engine.run()
        store.simulateUserEdit(identifier: try reminder("Pack").identifier) { $0.isCompleted = true; $0.completedAt = Date(timeIntervalSinceNow: -600) }
        // A device that had not seen the mark yet writes its own copy of the note.
        try setBody("Trip", "- [ ] Pack\n- [ ] Visa\n")
        try await device("phone").run()
        XCTAssertEqual(store.records.values.filter { $0.title == "Pack" }.count, 1)
        XCTAssertEqual(try project("Trip").tasks.filter(\.isDone).map(\.title), ["Pack"])
    }

    // MARK: Two builds in one folder

    func testTheSyncMemoryReadsBothWaysWithBuild414() throws {
        var state = SyncState()
        state.reminderGoneSince = ["t0000aa": Date(timeIntervalSince1970: 1_800_000_000)]
        state.noteGoneSince = ["Projects/Trip.md": Date(timeIntervalSince1970: 1_800_000_000)]
        let written = try SyncState.encoder.encode(state)
        XCTAssertEqual(try SyncState.decoder.decode(SyncState.self, from: written), state)
        // What 414 reads: its own keys, all still there with the same meaning.
        struct State414: Decodable { var version: Int; var links: [String: TaskLink]; var listIDs: [String: String]; var waitingForReminder: Set<String>; var goneSince: [String: Date] }
        XCTAssertNoThrow(try SyncState.decoder.decode(State414.self, from: written))
        let old = Data(#"{"version":1,"links":{},"listIDs":{},"waitingForReminder":[],"goneSince":{}}"#.utf8)
        XCTAssertEqual(try SyncState.decoder.decode(SyncState.self, from: old), SyncState())
    }
}

private extension Vault {
    func isThere(_ path: String) -> Bool { FileManager.default.fileExists(atPath: url(for: path).path) }
}
