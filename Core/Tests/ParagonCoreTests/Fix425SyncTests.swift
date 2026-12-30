import XCTest
@testable import ParagonCore

/// Build 425, the fix round of the reliability check (lane "sync", 30 Dec 2026). Each test
/// failed on build 424 and is named by what it guards. Invented notes only.
final class Fix425SyncTests: XCTestCase {
    var vault: Vault!
    var store: InMemoryRemindersStore!
    var engine: SyncEngine!
    var clock: Date!
    let zone = TimeZone(identifier: "Europe/Stockholm")!

    override func setUpWithError() throws {
        vault = try makeTemporaryVault()
        store = InMemoryRemindersStore(lists: ["Reminders"])
        store.zone = zone
        clock = try XCTUnwrap(moment("2027-01-10", "12:00"))
        engine = device("mac", vault)
    }

    override func tearDown() { removeVault(vault) }

    private func device(_ id: String, _ vault: Vault) -> SyncEngine {
        let engine = SyncEngine(vault: vault, store: store, deviceID: id)
        engine.goneGrace = 0
        engine.listsWait = 0
        engine.timeZone = zone
        engine.now = { [unowned self] in self.clock }
        return engine
    }

    private func moment(_ day: String, _ time: String) -> Date? {
        Alarms.moment(on: DateOnly(day)!, at: TimeOfDay(time)!, zone: zone)
    }

    @discardableResult
    private func note(_ title: String, _ body: String, due: String? = nil, in vault: Vault? = nil) throws -> Note {
        let vault = vault ?? self.vault!
        var note = try vault.createNote(kind: .project, title: title)
        note.body = body
        if let due { note.frontmatter.set("due", due) }
        return try vault.save(note)
    }

    private func reminder(_ title: String) throws -> ReminderRecord {
        try XCTUnwrap(store.records.values.first { $0.title == title })
    }

    // SYNC probe A: a line he changes while a sync runs.
    func testALineHeChangedWhileTheSyncRanKeepsHisWords() async throws {
        try note("Trip", "- [ ] Call Ann >2027-01-12\n")
        try await engine.run()
        let made = try reminder("Call Ann")
        // He ticks it in Apple Reminders (the phone)...
        store.simulateUserEdit(identifier: made.identifier) { $0.isCompleted = true; $0.completedAt = self.clock }
        // ...and while the Mac's sync waits on Reminders he adds words to the same line.
        let url = vault.url(for: "Projects/Trip.md")
        store.beforeFetch = {
            let text = try String(contentsOf: url, encoding: .utf8)
                .replacingOccurrences(of: "Call Ann ", with: "Call Ann about the ferry tickets ")
            try text.write(to: url, atomically: true, encoding: .utf8)
            try FileManager.default.setAttributes([.modificationDate: Date().addingTimeInterval(10)], ofItemAtPath: url.path)
        }
        try await engine.run()
        let text = try vault.loadNote(relativePath: "Projects/Trip.md").text
        XCTAssertTrue(text.contains("about the ferry tickets"), "his words were written over:\n\(text)")
        // The next sync sees a change on both sides and says so; his words stay.
        let report = try await engine.run()
        XCTAssertEqual(report.conflicts.count, 1)
        XCTAssertTrue(try vault.loadNote(relativePath: "Projects/Trip.md").text.contains("about the ferry tickets"))
    }

    func testAMarkIsAddedToANewerLineWithoutTakingAwayWhatHeAdded() async throws {
        try note("Trip", "- [ ] Call Ann\n")
        try await store.ensureList(named: "Trip")       // so the run reads Reminders before it writes the mark
        let url = vault.url(for: "Projects/Trip.md")
        store.beforeFetch = {
            let text = try String(contentsOf: url, encoding: .utf8).replacingOccurrences(of: "Call Ann", with: "Call Ann >2027-01-14")
            try text.write(to: url, atomically: true, encoding: .utf8)
            try FileManager.default.setAttributes([.modificationDate: Date().addingTimeInterval(10)], ofItemAtPath: url.path)
        }
        try await engine.run()
        let task = try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first)
        XCTAssertEqual(task.dueDate, DateOnly("2027-01-14"), "the date he added while the sync ran is gone")
        XCTAssertNotNil(task.id)
    }

    // SYNC probe B: two devices see the same tick of a new-style repeat before either's note arrives.
    func testTwoDevicesThatSeeTheSameTickWriteTheSameNextLine() async throws {
        let other = try makeTemporaryVault()
        defer { removeVault(other) }
        try note("Home", "- [ ] Water plants >2027-01-11 @repeat(weekdays)\n")
        try await engine.run()
        // The iPad has the same note (iCloud brought it) and has synced it.
        let text = try String(contentsOf: vault.url(for: "Projects/Home.md"), encoding: .utf8)
        try FileManager.default.createDirectory(at: other.url(for: "Projects"), withIntermediateDirectories: true)
        try text.write(to: other.url(for: "Projects/Home.md"), atomically: true, encoding: .utf8)
        let ipad = device("ipad", other)
        try await ipad.run()
        try await ipad.run()
        XCTAssertEqual(store.records.values.filter { $0.title == "Water plants" }.count, 1)
        // He ticks the reminder on the phone; both devices sync before the other's note arrives.
        let made = try reminder("Water plants")
        store.simulateUserEdit(identifier: made.identifier) { $0.isCompleted = true; $0.completedAt = self.clock }
        try await engine.run()
        try await ipad.run()
        let mac = try String(contentsOf: vault.url(for: "Projects/Home.md"), encoding: .utf8)
        let pad = try String(contentsOf: other.url(for: "Projects/Home.md"), encoding: .utf8)
        XCTAssertEqual(mac, pad, "the two devices wrote two different files for the same change")
    }

    // SYNC-4: the next line of a repeat the sync wrote gets its reminder at the very next sync.
    func testTheNextLineOfARepeatGetsItsReminderAtTheNextSync() async throws {
        try note("Home", "- [ ] Water plants >2027-01-11 @repeat(weekdays)\n")
        try await engine.run()
        let made = try reminder("Water plants")
        store.simulateUserEdit(identifier: made.identifier) { $0.isCompleted = true; $0.completedAt = self.clock }
        try await engine.run()
        try await engine.run()
        let open = store.records.values.filter { $0.title == "Water plants" && !$0.isCompleted }
        XCTAssertEqual(open.map(\.dueDate), [DateOnly("2027-01-12")])
        XCTAssertEqual(open.first?.alarms.count, 1)
    }

    func testTheMarkOfANewRepeatIsTheSameEverywhereAndAnOrdinaryMark() throws {
        var task = try XCTUnwrap(TaskParser.parse(line: "- [ ] Water plants >2027-01-12 @repeat(weekdays)"))
        let one = task.withIDForNewRepeat(avoiding: [], in: "Projects/Home.md").id
        XCTAssertEqual(one, task.withIDForNewRepeat(avoiding: [], in: "Projects/Home.md").id)
        XCTAssertNotEqual(one, task.withIDForNewRepeat(avoiding: [], in: "Projects/Garden.md").id)
        XCTAssertNotEqual(one, task.withIDForNewRepeat(avoiding: [one ?? ""], in: "Projects/Home.md").id)
        task.id = one
        // As builds 419 to 424 read it: t and six small hex letters.
        XCTAssertEqual(TaskParser.parse(line: task.serialized)?.id, one)
        XCTAssertNotNil(one?.range(of: "^t[0-9a-f]{6}$", options: .regularExpression))
    }

    // SYNC probe D: the list "PARAGON Deadlines" gets another name in Apple Reminders.
    func testRenamingTheDeadlineListDoesNotDoubleTheAlarms() async throws {
        try note("Shed", "- [ ] Buy wood\n", due: "2027-02-20")
        try await engine.run()
        try await engine.run()
        let before = store.records.values.filter { Alarms.deadlineKey(inNotes: $0.notes) != nil && !$0.isCompleted }
        XCTAssertEqual(before.count, 2)
        store.simulateUserRenameList(Alarms.deadlineList, to: "Deadlines")
        for _ in 1...3 { try await engine.run() }
        // A new deadline's alarms go into the same list, under its new name.
        try note("Boat", "- [ ] Paint\n", due: "2027-03-20")
        for _ in 1...2 { try await engine.run() }
        XCTAssertFalse(store.lists.contains(Alarms.deadlineList))
        XCTAssertEqual(store.records.values.filter { $0.listName == "Deadlines" && !$0.isCompleted }.count, 4)
        let after = store.records.values.filter { Alarms.deadlineKey(inNotes: $0.notes) != nil && !$0.isCompleted && $0.title.hasPrefix("Shed") }
        XCTAssertEqual(after.count, 2, "each deadline alarm is in Reminders twice now: \(after.map { "\($0.listName): \($0.title)" })")
    }

    // SYNC-2: a project is archived with an open, dated task.
    func testAnArchivedProjectsTasksDoNotGoOnRingingAndRingAgainWhenItComesBack() async throws {
        let trip = try note("Trip", "- [ ] Book hotel >2027-01-12\n- [ ] Pack bags >2027-01-13\n")
        try await engine.run()
        // An alarm of his own on the second one, set in Apple Reminders.
        let own = try XCTUnwrap(moment("2027-01-13", "07:30"))
        store.simulateUserEdit(identifier: try reminder("Pack bags").identifier) { $0.alarms = [own] }
        try await engine.run()
        XCTAssertEqual(try reminder("Book hotel").alarms.count, 1)
        _ = trip
        let archived = try vault.archive(try vault.loadNote(relativePath: "Projects/Trip.md"))
        var report = try await engine.run()
        XCTAssertEqual(report.alarmsTakenOff, 1)
        for _ in 1...2 { report = try await engine.run() }
        XCTAssertEqual(try reminder("Book hotel").alarms, [], "PARAGON's own alarm goes with the archive")
        XCTAssertFalse(try reminder("Book hotel").isCompleted, "the reminder itself stays")
        XCTAssertEqual(try reminder("Pack bags").alarms, [own], "his own alarm is never taken off")
        // He puts the project back: the alarm is set again.
        var text = try String(contentsOf: vault.url(for: archived.relativePath), encoding: .utf8)
        text = text.replacingOccurrences(of: "status: archived", with: "status: active").replacingOccurrences(of: "sync: false\n", with: "")
        try FileManager.default.removeItem(at: vault.url(for: archived.relativePath))
        try text.write(to: vault.url(for: "Projects/Trip.md"), atomically: true, encoding: .utf8)
        for _ in 1...2 { try await engine.run() }
        XCTAssertEqual(try reminder("Book hotel").alarms, [try XCTUnwrap(moment("2027-01-12", "09:00"))])
        XCTAssertEqual(store.records.values.filter { $0.title == "Book hotel" }.count, 1)
    }

    func testOnlyAnAlarmPARAGONSetItselfIsTakenOff() throws {
        let nine = try XCTUnwrap(moment("2027-01-12", "09:00")), his = try XCTUnwrap(moment("2027-01-12", "07:30"))
        let both = ReminderRecord(listName: "Trip", title: "Book hotel", alarms: [his, nine])
        XCTAssertEqual(ArchivedAlarms.without(own: nine, in: both)?.alarms, [his])
        XCTAssertNil(ArchivedAlarms.without(own: nil, in: both), "no memory of an alarm of PARAGON's: nothing is touched")
        XCTAssertNil(ArchivedAlarms.without(own: nine, in: ReminderRecord(listName: "Trip", title: "Book hotel", alarms: [his])))
    }

    // SYNC-5: a run that was held still for long stops before its next write.
    func testARunHeldStillStopsBeforeItsNextWriteAndAFreshRunDoesTheWork() async throws {
        try note("Trip", "- [ ] Call Ann >2027-01-12\n- [ ] Book hotel\n")
        try await engine.run()
        store.simulateUserEdit(identifier: try reminder("Call Ann").identifier) { $0.isCompleted = true; $0.completedAt = self.clock }
        var trip = try vault.loadNote(relativePath: "Projects/Trip.md")
        trip.body = trip.body.replacingOccurrences(of: "Book hotel", with: "Book the hotel")
        try vault.save(trip, force: true)
        let writes = store.writes
        // The notes are read; then iOS holds the app still for an hour.
        var looks = 0
        let start = Date()
        engine.wallClock = { looks += 1; return looks == 1 ? start : start.addingTimeInterval(3600) }
        do {
            try await engine.run()
            XCTFail("the run went on")
        } catch SyncEngineError.stopped(let reason) {
            XCTAssertEqual(reason, .tookTooLong)
            XCTAssertTrue(SyncRunLimit.startsAfresh(after: reason))
        }
        XCTAssertEqual(store.writes, writes, "nothing was written to Reminders from the old reading")
        XCTAssertFalse(try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first).isDone, "nor into the note")
        engine.wallClock = { Date() }
        try await engine.run()
        XCTAssertTrue(try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first).isDone)
        XCTAssertNotNil(store.records.values.first { $0.title == "Book the hotel" })
        XCTAssertEqual(store.records.count, 2)
    }

    func testTheCallerCanEndARunBeforeItsNextWrite() async throws {
        try note("Trip", "- [ ] Call Ann >2027-01-12\n")
        engine.mayGoOn = { false }
        do {
            try await engine.run()
            XCTFail("the run went on")
        } catch SyncEngineError.stopped(let reason) {
            XCTAssertEqual(reason, .toldToStop)
            XCTAssertFalse(SyncRunLimit.startsAfresh(after: reason))
        }
        XCTAssertTrue(store.records.isEmpty)
        XCTAssertNil(try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first).id, "no mark was written either")
        engine.mayGoOn = { true }
        try await engine.run()
        XCTAssertEqual(store.records.count, 1)
    }

    func testTheRuleForStoppingARun() {
        let read = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertNil(SyncRunLimit.stop(readAt: read, now: read.addingTimeInterval(299), longest: 300, mayGoOn: true))
        XCTAssertEqual(SyncRunLimit.stop(readAt: read, now: read.addingTimeInterval(301), longest: 300, mayGoOn: true), .tookTooLong)
        XCTAssertEqual(SyncRunLimit.stop(readAt: read, now: read, longest: 300, mayGoOn: false), .toldToStop)
    }

    // SYNC-9: a task removed here is handed to a sync only when the Undo offer is over.
    func testATaskRemovedAMomentAgoIsNotHandedToASyncYet() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let dates = ["t111111": now.addingTimeInterval(-3), "t222222": now.addingTimeInterval(-13), "t333333": now.addingTimeInterval(-8 * 86_400)]
        XCTAssertEqual(RemovedHere.handedToSync(dates, at: now), ["t222222"])
    }

    // SYNC-8: a quiet sync says the same problem once.
    func testAQuietSyncSaysAProblemOnce() {
        XCTAssertTrue(QuietSyncProblem.says("no access", lastSaid: nil))
        XCTAssertFalse(QuietSyncProblem.says("no access", lastSaid: "no access"))
        XCTAssertTrue(QuietSyncProblem.says("memory not here", lastSaid: "no access"))
    }

    // SYNC probe F: killed after the reminder was made, before the memory was written.
    func testAKillBetweenReminderAndMemoryMakesNoSecondReminder() async throws {
        try note("Trip", "- [ ] Book hotel >2027-01-12\n")
        try await engine.run()
        try FileManager.default.removeItem(at: vault.syncStateURL(deviceID: "mac"))
        for _ in 1...3 { try await engine.run() }
        XCTAssertEqual(store.records.values.filter { $0.title == "Book hotel" }.count, 1)
        XCTAssertEqual(try reminder("Book hotel").alarms.count, 1)
    }

    // SYNC probe G: killed after a reminder was taken into the note, before memory and mark were written.
    func testAKillAfterTakingInAReminderMakesNoSecondLine() async throws {
        try note("Trip", "- [ ] Book hotel\n")
        try await engine.run()
        let made = try await store.simulateUserCreate(list: "Trip", title: "Pack bags", dueDate: DateOnly("2027-01-12"))
        try await engine.run()
        try FileManager.default.removeItem(at: vault.syncStateURL(deviceID: "mac"))
        store.simulateUserEdit(identifier: made.identifier) { $0.notes = nil }
        for _ in 1...3 { try await engine.run() }
        let tasks = try vault.loadNote(relativePath: "Projects/Trip.md").tasks.filter { $0.title == "Pack bags" }
        XCTAssertEqual(tasks.count, 1)
        XCTAssertEqual(store.records.values.filter { $0.title == "Pack bags" }.count, 1)
    }

    // SYNC probe H: the year turn and a night sync.
    func testADayAtTheYearTurnRingsOnItsOwnDay() async throws {
        clock = try XCTUnwrap(moment("2026-12-31", "23:58"))
        try note("Trip", "- [ ] Fireworks >2026-12-31\n- [ ] Brunch >2027-01-01\n- [ ] Call Eva >2027-01-01T00:05\n", due: "2027-01-02")
        try await engine.run()
        try await engine.run()
        XCTAssertEqual(try reminder("Fireworks").alarms, [], "09:00 has gone by: none in the past")
        XCTAssertEqual(try reminder("Brunch").alarms, [try XCTUnwrap(moment("2027-01-01", "09:00"))])
        XCTAssertEqual(try reminder("Call Eva").alarms, [try XCTUnwrap(moment("2027-01-01", "00:05"))])
        let deadline = store.records.values.filter { Alarms.deadlineKey(inNotes: $0.notes) != nil }
        XCTAssertEqual(deadline.map(\.alarms), [[try XCTUnwrap(moment("2027-01-01", "09:00"))]])
        // Ten minutes on, in the new year: nothing is written again.
        clock = try XCTUnwrap(moment("2027-01-01", "00:08"))
        let writes = store.writes
        try await engine.run()
        XCTAssertEqual(store.writes, writes)
    }

    // SYNC probe I: summer time. A time that does not exist on the night the clocks go forward.
    func testATimeInTheHourThatSummerTimeSkipsIsSetOnceAndLeftAlone() async throws {
        clock = try XCTUnwrap(moment("2027-03-27", "12:00"))
        try note("Trip", "- [ ] Night train >2027-03-28T02:30\n- [ ] Breakfast >2027-03-28\n")
        try await engine.run()
        XCTAssertEqual(try reminder("Night train").alarms.count, 1)
        XCTAssertEqual(try reminder("Breakfast").alarms, [try XCTUnwrap(moment("2027-03-28", "09:00"))])
        let writes = store.writes
        try await engine.run()
        clock = try XCTUnwrap(moment("2027-03-28", "01:00"))
        try await engine.run()
        XCTAssertEqual(store.writes, writes)
        XCTAssertEqual(try reminder("Night train").alarms.count, 1)
    }

    // SYNC probe K: he takes the deadline off a project; the device that made the alarms is gone.
    func testADeadlineThatWentIsTickedAlsoByADeviceThatNeverSawItWanted() async throws {
        try note("Shed", "- [ ] Buy wood\n", due: "2027-02-20")
        store.now = { Date().addingTimeInterval(-3600) }    // the alarms were made an hour ago
        try await engine.run()
        try await engine.run()
        var shed = try vault.loadNote(relativePath: "Projects/Shed.md")
        shed.frontmatter.remove("due")
        try vault.save(shed, force: true)
        let new = device("new-phone", vault)
        for _ in 1...3 { try await new.run() }
        let open = store.records.values.filter { Alarms.deadlineKey(inNotes: $0.notes) != nil && !$0.isCompleted }
        XCTAssertTrue(open.isEmpty, "alarms for a deadline that is gone still ring: \(open.map(\.title))")
    }

    func testADeviceWithoutMemoryLeavesADeadlineAlarmThatIsNewerThanItsNote() async throws {
        // The reminder arrived before the note with the deadline: nothing is ticked.
        try note("Shed", "- [ ] Buy wood\n", due: "2027-02-20")
        try await engine.run()
        try await engine.run()
        var shed = try vault.loadNote(relativePath: "Projects/Shed.md")
        shed.frontmatter.remove("due")
        try vault.save(shed, force: true)
        try FileManager.default.setAttributes([.modificationDate: Date().addingTimeInterval(-3600)], ofItemAtPath: vault.url(for: "Projects/Shed.md").path)
        let new = device("new-phone", vault)
        for _ in 1...3 { try await new.run() }
        XCTAssertEqual(store.records.values.filter { Alarms.deadlineKey(inNotes: $0.notes) != nil && !$0.isCompleted }.count, 2)
        XCTAssertFalse(DeadlineListHome.noteIsNewer(noteWritten: nil, reminderChanged: Date()))
    }

    // HAND-1: removed with its reminders on the Mac, put back; the phone had not synced in between.
    func testAProjectPutBackOnAnotherDeviceIsNotCancelledHere() async throws {
        try note("Trip", "- [ ] Book hotel >2027-01-12\n- [ ] Pack bags\n")
        try await engine.run()
        let phone = device("phone", vault)
        try await phone.run()
        // The Mac removes the project with its reminders, and puts it back an hour later.
        for record in store.records.values { try await store.delete(identifier: record.identifier) }
        clock = clock.addingTimeInterval(3600)
        var trip = try vault.loadNote(relativePath: "Projects/Trip.md")
        trip.frontmatter.set(PutBackStamp.key, PutBackStamp.words(for: clock))
        try vault.save(trip, force: true)
        // The phone syncs three times before the Mac has made new reminders.
        clock = clock.addingTimeInterval(60)
        var cancelled = 0
        for _ in 1...3 { cancelled += try await phone.run(allowMassChanges: true).tasksCancelled }
        XCTAssertEqual(cancelled, 0)
        let tasks = try vault.loadNote(relativePath: "Projects/Trip.md").tasks
        XCTAssertEqual(tasks.map { $0.status == .cancelled }, [false, false], "the put-back tasks were cancelled")
        XCTAssertEqual(store.records.values.filter { !$0.isCompleted }.count, 2, "each open task has one reminder again")
        // Without the line in the note, a reminder he removed still cancels its task, as ever.
        try await engine.run()
        try await store.delete(identifier: try reminder("Pack bags").identifier)
        for _ in 1...2 { try await phone.run() }
        XCTAssertEqual(try vault.loadNote(relativePath: "Projects/Trip.md").tasks.map { $0.status == .cancelled }, [false, true])
    }

    // Review 1: held still AFTER the last write to Reminders, before the notes are written.
    func testARunHeldStillBeforeItWritesTheNotesWritesNoOldTick() async throws {
        try note("Trip", "- [ ] Call Ann >2027-01-12\n")
        try await engine.run()
        store.simulateUserEdit(identifier: try reminder("Call Ann").identifier) { $0.isCompleted = true; $0.completedAt = self.clock }
        try await store.ensureList(named: "Errands")
        _ = try await store.create(ReminderRecord(listName: "Trip", title: "Buy map"))
        // A tick and a new line come from Reminders: no write to Reminders is needed before
        // the notes. The run looks at the clock when it has read the notes and before it
        // writes marks; the third look is the one before the notes. There an hour has passed.
        var looks = 0
        let start = Date()
        engine.wallClock = { looks += 1; return looks >= 3 ? start.addingTimeInterval(3600) : start }
        do {
            try await engine.run()
            XCTFail("the run went on")
        } catch SyncEngineError.stopped(let reason) {
            XCTAssertEqual(reason, .tookTooLong)
        }
        let text = try vault.loadNote(relativePath: "Projects/Trip.md").text
        XCTAssertFalse(text.contains("[x]"), "an old tick was written")
        XCTAssertFalse(text.contains("Buy map"), "an old line was written")
        engine.wallClock = { Date() }
        try await engine.run()
        let tasks = try vault.loadNote(relativePath: "Projects/Trip.md").tasks
        XCTAssertEqual(tasks.map(\.title), ["Call Ann", "Buy map"])
        XCTAssertEqual(tasks.map(\.isDone), [true, false])
    }

    // FUZZ-5: ticked on the watch, then the date moved in PARAGON before the next sync.
    func testATickInRemindersSurvivesADateChangeInTheNote() async throws {
        try note("Trip", "- [ ] Pay the bill >2027-01-11\n")
        try await engine.run()
        store.simulateUserEdit(identifier: try reminder("Pay the bill").identifier) { $0.isCompleted = true; $0.completedAt = self.clock }
        var trip = try vault.loadNote(relativePath: "Projects/Trip.md")
        trip.replace(task: trip.tasks[0].settingDueDate(DateOnly("2027-01-12")))
        try vault.save(trip, force: true)
        let report = try await engine.run()
        XCTAssertTrue(try reminder("Pay the bill").isCompleted, "the tick was taken off in Reminders")
        XCTAssertEqual(try reminder("Pay the bill").dueDate, DateOnly("2027-01-12"), "the new date goes to Reminders as before")
        XCTAssertTrue(try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first).isDone)
        XCTAssertEqual(report.conflicts, [], "a tick and a new date are no conflict")
    }

    // FUZZ-6: the other device changed the date and synced; then the tick; this device syncs first.
    func testATickInRemindersSurvivesADeviceWithAnOlderMemory() async throws {
        try note("Trip", "- [ ] Call the bank >2027-01-11\n")
        try await engine.run()
        let phone = device("phone", vault)
        try await phone.run()
        var trip = try vault.loadNote(relativePath: "Projects/Trip.md")
        trip.replace(task: trip.tasks[0].settingDueDate(DateOnly("2027-01-12")))
        try vault.save(trip, force: true)
        try await phone.run()
        store.simulateUserEdit(identifier: try reminder("Call the bank").identifier) { $0.isCompleted = true; $0.completedAt = self.clock }
        let report = try await engine.run()
        XCTAssertTrue(try reminder("Call the bank").isCompleted)
        XCTAssertTrue(try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first).isDone)
        XCTAssertEqual(report.conflicts, [])
        try await phone.run()
        XCTAssertTrue(try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first).isDone)
    }

    // A tick he took off again in PARAGON stays off: on this device, and on one with an older memory.
    func testATickHeTookOffOnPurposeIsNotBroughtBack() async throws {
        try note("Trip", "- [ ] Call the bank >2027-01-11\n")
        try await engine.run()
        let phone = device("phone", vault)
        try await phone.run()
        store.simulateUserEdit(identifier: try reminder("Call the bank").identifier) { $0.isCompleted = true; $0.completedAt = self.clock }
        try await phone.run()
        XCTAssertTrue(try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first).isDone)
        // On the phone: not done after all, and other words. The Mac syncs before the phone.
        var trip = try vault.loadNote(relativePath: "Projects/Trip.md")
        var task = try XCTUnwrap(trip.tasks.first)
        task.markOpen()
        task.title = "Call the bank about the card"
        XCTAssertTrue(trip.replace(task: task))
        try vault.save(trip, force: true)
        XCTAssertFalse(try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first).isDone)
        try await engine.run()
        XCTAssertFalse(try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first).isDone, "the Mac ticked it again")
        try await phone.run()
        XCTAssertFalse(try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first).isDone, "the phone ticked it again")
        XCTAssertFalse(try reminder("Call the bank about the card").isCompleted)
    }

    func testATickInRemindersOnARepeatWhoseWordsChangedMakesOneNextLine() async throws {
        try note("Home", "- [ ] Water plants >2027-01-11 @repeat(weekdays)\n")
        try await engine.run()
        store.simulateUserEdit(identifier: try reminder("Water plants").identifier) { $0.isCompleted = true; $0.completedAt = self.clock }
        var home = try vault.loadNote(relativePath: "Projects/Home.md")
        home.body = home.body.replacingOccurrences(of: "Water plants", with: "Water the plants")
        try vault.save(home, force: true)
        for _ in 1...3 { try await engine.run() }
        let tasks = try vault.loadNote(relativePath: "Projects/Home.md").tasks
        XCTAssertEqual(tasks.map(\.isDone), [true, false])
        XCTAssertEqual(tasks.last?.dueDate, DateOnly("2027-01-12"))
        XCTAssertEqual(store.records.values.filter { !$0.isCompleted }.count, 1)
    }

    // Review 6: he changed the line while the sync ran, and the sync's change was a tick.
    func testATickFromRemindersIsSetOnALineHeChangedWhileTheSyncRan() async throws {
        try note("Trip", "- [ ] Call Ann >2027-01-12\n")
        try await engine.run()
        store.simulateUserEdit(identifier: try reminder("Call Ann").identifier) { $0.isCompleted = true; $0.completedAt = self.clock }
        let url = vault.url(for: "Projects/Trip.md")
        store.beforeFetch = {
            let text = try String(contentsOf: url, encoding: .utf8).replacingOccurrences(of: "Call Ann", with: "Call Ann about the ferry tickets")
            try text.write(to: url, atomically: true, encoding: .utf8)
            try FileManager.default.setAttributes([.modificationDate: Date().addingTimeInterval(10)], ofItemAtPath: url.path)
        }
        try await engine.run()
        store.beforeFetch = nil
        for _ in 1...2 { try await engine.run() }
        let task = try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first)
        XCTAssertTrue(task.isDone, "the tick was lost")
        XCTAssertEqual(task.title, "Call Ann about the ferry tickets")
        XCTAssertTrue(try reminder("Call Ann about the ferry tickets").isCompleted)
    }

    func testReadingTheTickOutOfARememberedState() throws {
        let open = SyncEngine.fingerprint(try XCTUnwrap(TaskParser.parse(line: "- [ ] Pay | the bill|1|x >2027-01-11 10:30")))
        let done = SyncEngine.fingerprint(try XCTUnwrap(TaskParser.parse(line: "- [x] Pay the bill")))
        XCTAssertEqual(TickCarry.wasOpen(open), true)
        XCTAssertEqual(TickCarry.wasOpen(done), false)
        XCTAssertNil(TickCarry.wasOpen(""))
    }

    // Review 3: the archive is quiet whatever a device remembers, also after another device
    // (which has not got the archive yet) put the alarm back.
    func testAnArchivedTaskIsQuietedByADeviceThatNeverSyncedIt() async throws {
        try note("Trip", "- [ ] Book hotel >2027-01-12\n- [ ] Pack bags >2027-01-13\n- [ ] Long ago >2026-11-02\n")
        for _ in 1...2 { try await engine.run() }
        let his = try XCTUnwrap(moment("2027-01-13", "07:30"))
        store.simulateUserEdit(identifier: try reminder("Pack bags").identifier) { $0.alarms = [his] }
        _ = try vault.archive(try vault.loadNote(relativePath: "Projects/Trip.md"))
        let phone = device("phone", vault)
        let report = try await phone.run()
        XCTAssertEqual(report.alarmsTakenOff, 1)
        XCTAssertEqual(try reminder("Book hotel").alarms, [])
        XCTAssertEqual(try reminder("Pack bags").alarms, [his])
        XCTAssertFalse(try reminder("Book hotel").isCompleted)
        // The Mac, still without the archive, puts it back. Within the hour the phone does
        // not look again; after it, the alarm comes off again.
        let nine = try XCTUnwrap(moment("2027-01-12", "09:00"))
        store.simulateUserEdit(identifier: try reminder("Book hotel").identifier) { $0.alarms = [nine] }
        clock = clock.addingTimeInterval(600)
        let taken1 = try await phone.run().alarmsTakenOff
        XCTAssertEqual(taken1, 0)
        clock = clock.addingTimeInterval(3600)
        let taken2 = try await phone.run().alarmsTakenOff
        XCTAssertEqual(taken2, 1)
        XCTAssertEqual(try reminder("Book hotel").alarms, [])
    }

    func testWhenTheRemindersOfArchivedTasksAreLookedAt() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(ArchivedAlarms.looksNow([], seen: [], lastLooked: nil, now: now))
        XCTAssertTrue(ArchivedAlarms.looksNow(["t111111"], seen: [], lastLooked: nil, now: now))
        XCTAssertFalse(ArchivedAlarms.looksNow(["t111111"], seen: ["t111111", "t222222"], lastLooked: now.addingTimeInterval(-600), now: now))
        XCTAssertTrue(ArchivedAlarms.looksNow(["t111111", "t333333"], seen: ["t111111"], lastLooked: now.addingTimeInterval(-600), now: now))
        XCTAssertTrue(ArchivedAlarms.looksNow(["t111111"], seen: ["t111111"], lastLooked: now.addingTimeInterval(-3601), now: now))
    }

    func testAFirstRunOnManyOldArchivesChangesAFewRemindersATime() async throws {
        let lines = (1...25).map { "- [ ] Step \($0) >2027-02-\(String(format: "%02d", $0))" }.joined(separator: "\n")
        try note("Big", lines + "\n")
        for _ in 1...2 { try await engine.run() }
        _ = try vault.archive(try vault.loadNote(relativePath: "Projects/Big.md"))
        let phone = device("phone", vault)
        let taken3 = try await phone.run().alarmsTakenOff
        XCTAssertEqual(taken3, ArchivedAlarms.mostPerRun)
        let taken4 = try await phone.run().alarmsTakenOff
        XCTAssertEqual(taken4, 5)
        let taken5 = try await phone.run().alarmsTakenOff
        XCTAssertEqual(taken5, 0)
        XCTAssertTrue(store.records.values.allSatisfy { $0.alarms.isEmpty && !$0.isCompleted })
    }

    // Review 7: the list was renamed, and this device remembers nothing of it.
    func testANewDeviceFindsTheRenamedDeadlineListByWhatIsInIt() async throws {
        try note("Shed", "- [ ] Buy wood\n", due: "2027-02-20")
        for _ in 1...2 { try await engine.run() }
        store.simulateUserRenameList(Alarms.deadlineList, to: "Deadlines")
        let phone = device("new-phone", vault)
        for _ in 1...3 { try await phone.run() }
        XCTAssertFalse(store.lists.contains(Alarms.deadlineList), "a second list was made")
        XCTAssertEqual(store.records.values.filter { Alarms.deadlineKey(inNotes: $0.notes) != nil && !$0.isCompleted }.count, 2)
    }

    // Review 8.
    func testAnAlarmHeMovedOnIsLeftByADeviceWithoutMemory() {
        let today = DateOnly("2027-02-13")!
        XCTAssertTrue(DeadlineListHome.isHisToKeep(deadlineStands: true, alarmDay: DateOnly("2027-02-14"), today: today))
        XCTAssertTrue(DeadlineListHome.isHisToKeep(deadlineStands: true, alarmDay: today, today: today))
        XCTAssertFalse(DeadlineListHome.isHisToKeep(deadlineStands: false, alarmDay: DateOnly("2027-02-14"), today: today))
        XCTAssertFalse(DeadlineListHome.isHisToKeep(deadlineStands: true, alarmDay: DateOnly("2027-02-12"), today: today))
    }

    // Review 10: one mark, however the device spells the path.
    func testTheMarkOfANewRepeatIsTheSameForBothSpellingsOfAPath() throws {
        let task = try XCTUnwrap(TaskParser.parse(line: "- [ ] Water plants >2027-01-12 @repeat(weekdays)"))
        let one = "Projects/Caf\u{E9}.md", two = "Projects/Cafe\u{301}.md"
        XCTAssertEqual(task.withIDForNewRepeat(avoiding: [], in: one).id, task.withIDForNewRepeat(avoiding: [], in: two).id)
    }

    // Second look 1: the other person's reminders keep their alarms.
    func testAnArchiveNeverQuietensTheOtherPersonsReminders() throws {
        let nine = try XCTUnwrap(moment("2027-01-12", "09:00"))
        let theirs = ReminderRecord(listName: "Trip", title: "Book hotel", notes: "ams-para-from: Ann", alarms: [nine])
        XCTAssertTrue(ArchivedAlarms.isTheOthers(theirs, sharedLists: []))
        XCTAssertTrue(ArchivedAlarms.isTheOthers(ReminderRecord(listName: "Trip", title: "Book hotel"), sharedLists: ["Trip"]))
        XCTAssertFalse(ArchivedAlarms.isTheOthers(ReminderRecord(listName: "Trip", title: "Book hotel"), sharedLists: ["Home"]))
        var shared = Note(relativePath: "Archive/Projects/Trip.md", kind: .archive, body: "- [ ] Book hotel >2027-01-12 ^t111111\n")
        XCTAssertEqual(ArchivedAlarms.tasks(in: [shared], synced: [], now: clock, zone: zone).count, 1)
        shared.frontmatter.set("shared-with", "Ann")
        XCTAssertTrue(shared.isShared)
        XCTAssertTrue(ArchivedAlarms.tasks(in: [shared], synced: [], now: clock, zone: zone).isEmpty)
    }

    // Second look 2: he took the tick off on the phone, the phone synced; Reminders on the
    // Mac still shows the tick.
    func testATickTakenOffOnAnotherDeviceIsNotCarriedWhileRemindersLags() async throws {
        try note("Trip", "- [ ] Call the bank >2027-01-11\n")
        try await engine.run()
        let phone = device("phone", vault)
        try await phone.run()
        let ticked = clock
        // The phone's memory: open, synced an hour after the tick. Its change of words is in
        // the note; Reminders here still holds the tick.
        var trip = try vault.loadNote(relativePath: "Projects/Trip.md")
        var task = try XCTUnwrap(trip.tasks.first)
        task.title = "Call the bank about the card"
        XCTAssertTrue(trip.replace(task: task))
        try vault.save(trip, force: true)
        var memory = try vault.loadSyncState(deviceID: "phone")
        let id = try XCTUnwrap(task.id)
        memory.links[id]?.lastSyncedAt = clock.addingTimeInterval(3600)
        try vault.save(syncState: memory, deviceID: "phone")
        store.simulateUserEdit(identifier: try XCTUnwrap(store.records.values.first).identifier) { $0.isCompleted = true; $0.completedAt = ticked }
        try await engine.run()
        XCTAssertFalse(try XCTUnwrap(vault.loadNote(relativePath: "Projects/Trip.md").tasks.first).isDone, "the tick came back")
    }

    // Second look 3 and 4.
    func testOnlyAListOfDeadlineAlarmsIsTakenForTheRenamedList() {
        let alarm = ReminderRecord(listName: "X", title: "Shed: deadline tomorrow", notes: Alarms.notes(nil, withDeadlineKey: Alarms.deadlineKey("p-0123456789ab", 1)))
        let plain = ReminderRecord(listName: "X", title: "Buy milk")
        XCTAssertTrue(DeadlineListHome.isTheList([alarm, alarm]))
        XCTAssertTrue(DeadlineListHome.isTheList([alarm, alarm, plain]))
        XCTAssertFalse(DeadlineListHome.isTheList([alarm, plain, plain]), "one alarm dragged into an ordinary list")
        XCTAssertFalse(DeadlineListHome.isTheList([plain]))
        XCTAssertFalse(DeadlineListHome.isTheList([]))
    }

    func testADeadlineAlarmDraggedIntoANotesListIsNotTakenInAsATask() async throws {
        try note("Shed", "- [ ] Buy wood\n", due: "2027-02-20")
        for _ in 1...2 { try await engine.run() }
        let alarm = try XCTUnwrap(store.records.values.first { Alarms.deadlineKey(inNotes: $0.notes) != nil })
        store.simulateUserEdit(identifier: alarm.identifier) { $0.listName = "Shed" }
        for _ in 1...2 { try await engine.run() }
        XCTAssertEqual(try vault.loadNote(relativePath: "Projects/Shed.md").tasks.map(\.title), ["Buy wood"])
    }
}
