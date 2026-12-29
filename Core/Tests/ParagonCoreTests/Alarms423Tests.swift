import XCTest
@testable import ParagonCore

/// Build 423, "Alarms you can trust" (release R4 of the plan "idea to project"). One small test
/// per rule; each is named by what it guards.
final class Alarms423Tests: XCTestCase {
    var vault: Vault!
    var store: InMemoryRemindersStore!
    var engine: SyncEngine!
    /// 10 January 2027, 12:00, in the zone every test here counts in.
    var clock: Date!
    let zone = TimeZone(identifier: "Europe/Stockholm")!

    override func setUpWithError() throws {
        vault = try makeTemporaryVault()
        store = InMemoryRemindersStore(lists: ["Reminders"])
        store.zone = zone
        clock = try XCTUnwrap(moment("2027-01-10", "12:00"))
        engine = device("mac")
    }

    override func tearDown() { removeVault(vault) }

    private func device(_ id: String) -> SyncEngine {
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
    private func note(_ title: String, _ body: String, due: String? = nil) throws -> Note {
        var note = try vault.createNote(kind: .project, title: title)
        note.body = body
        if let due { note.frontmatter.set("due", due) }
        return try vault.save(note)
    }

    private func project(_ title: String) throws -> Note { try vault.loadNote(relativePath: "Projects/\(title).md") }

    private func setBody(_ title: String, _ body: String) throws {
        var note = try project(title)
        note.body = body
        try vault.save(note, force: true)
    }

    private func reminder(_ title: String) throws -> ReminderRecord {
        try XCTUnwrap(store.records.values.first { $0.title == title })
    }

    private func link(_ title: String, device id: String = "mac") throws -> TaskLink {
        let task = try XCTUnwrap(store.records.values.first { $0.title == title }.flatMap { SyncEngine.markerTaskID(in: $0.notes) })
        return try XCTUnwrap(vault.loadSyncState(deviceID: id).links[task])
    }

    private func deadlineReminders() -> [ReminderRecord] {
        store.records.values.filter { $0.listName == Alarms.deadlineList }.sorted { ($0.dueDate ?? .today()) < ($1.dueDate ?? .today()) }
    }

    // MARK: The alarm rule

    func testADateWithoutATimeRingsAtNineAndATimeRingsAtItsTime() async throws {
        try note("Trip", "- [ ] Book hotel >2027-01-12\n- [ ] Call Eva >2027-01-13T14:30\n- [ ] Some day\n")
        try await engine.run()
        XCTAssertEqual(try reminder("Book hotel").alarms, [try XCTUnwrap(moment("2027-01-12", "09:00"))])
        XCTAssertNil(try reminder("Book hotel").dueTime, "the 09:00 is an alarm, never a time of day")
        XCTAssertEqual(try reminder("Call Eva").alarms, [try XCTUnwrap(moment("2027-01-13", "14:30"))])
        XCTAssertEqual(try reminder("Some day").alarms, [])
        // A second sync writes nothing: the alarm is there.
        let writes = store.writes
        let report = try await engine.run()
        XCTAssertEqual(store.writes, writes)
        XCTAssertEqual(report.alarmsSet, 0)
    }

    func testAReminderMadeByAnOlderBuildGetsItsAlarmAtTheNextSync() async throws {
        try note("Trip", "- [ ] Book hotel >2027-01-12\n")
        store.dropsAlarms = true            // as build 422 made it: a day, no alarm
        try await engine.run()
        XCTAssertEqual(try reminder("Book hotel").alarms, [])
        store.dropsAlarms = false
        let report = try await engine.run()
        XCTAssertEqual(report.alarmsSet, 1)
        XCTAssertEqual(try reminder("Book hotel").alarms, [try XCTUnwrap(moment("2027-01-12", "09:00"))])
        // Another device on an older build takes it off again: the next sync puts it back.
        store.simulateUserEdit(identifier: try reminder("Book hotel").identifier) { $0.alarms = [] }
        try await engine.run()
        XCTAssertEqual(try reminder("Book hotel").alarms.count, 1)
    }

    func testAnAlarmInThePastIsNeverMadeAndShowsNoBell() async throws {
        try note("Trip", "- [ ] Was due >2027-01-09\n- [ ] Due this morning >2027-01-10\n")
        try await engine.run()
        XCTAssertEqual(try reminder("Was due").alarms, [])
        XCTAssertEqual(try reminder("Due this morning").alarms, [], "09:00 has passed at noon")
        let task = try XCTUnwrap(project("Trip").tasks.first { $0.title == "Was due" })
        XCTAssertEqual(Alarms.shown(for: task, alarms: try link("Was due").alarms, now: clock, zone: zone), .nothing)
        // An alarm that has rung is no bell either.
        let rang = try XCTUnwrap(moment("2027-01-10", "09:00"))
        let today = try XCTUnwrap(project("Trip").tasks.first { $0.title == "Due this morning" })
        XCTAssertEqual(Alarms.shown(for: today, alarms: [rang], now: clock, zone: zone), .nothing)
    }

    // MARK: Never removed

    func testAReminderThatExistsIsNeverRemovedWhenItsTaskLosesItsDate() async throws {
        try note("Trip", "- [ ] Book hotel >2027-01-12\n- [ ] No date at all\n")
        try await engine.run()
        try setBody("Trip", try project("Trip").body.replacingOccurrences(of: " >2027-01-12", with: ""))
        let report = try await engine.run()
        try await engine.run()
        XCTAssertEqual(report.remindersDeleted, 0)
        XCTAssertNil(try reminder("Book hotel").dueDate)
        XCTAssertEqual(try reminder("Book hotel").alarms, [], "PARAGON's own alarm for the day that is gone")
        XCTAssertTrue(store.records.values.contains { $0.title == "No date at all" })
        XCTAssertFalse(try project("Trip").tasks.contains { $0.status == .cancelled })
    }

    func testHisOwnAlarmIsNeverMovedOrRemoved() async throws {
        try note("Trip", "- [ ] Book hotel >2027-01-12\n")
        try await engine.run()
        let own = try XCTUnwrap(moment("2027-01-11", "18:00"))
        store.simulateUserEdit(identifier: try reminder("Book hotel").identifier) { $0.alarms.append(own) }
        try await engine.run()
        // The task moves to another day in the note: PARAGON's alarm follows, his stays.
        try setBody("Trip", "- [ ] Book hotel >2027-01-20 ^\(try XCTUnwrap(project("Trip").tasks.first?.id))\n")
        try await engine.run()
        XCTAssertEqual(Set(try reminder("Book hotel").alarms), [own, try XCTUnwrap(moment("2027-01-20", "09:00"))])
    }

    func testADateMovedInRemindersMovesTheAlarmAndTheNote() async throws {
        try note("Trip", "- [ ] Book hotel >2027-01-12\n")
        try await engine.run()
        store.simulateUserEdit(identifier: try reminder("Book hotel").identifier) { $0.dueDate = DateOnly("2027-01-15") }
        try await engine.run()
        XCTAssertEqual(try project("Trip").tasks.first?.dueDate, DateOnly("2027-01-15"))
        XCTAssertNil(try project("Trip").tasks.first?.dueTime)
        XCTAssertEqual(try reminder("Book hotel").alarms, [try XCTUnwrap(moment("2027-01-15", "09:00"))])
    }

    func testNineComingBackAsADueTimeNeverLandsInTheNote() async throws {
        store.foldsNineIntoDueTime = true
        try note("Trip", "- [ ] Book hotel >2027-01-12\n")
        try await engine.run()
        XCTAssertEqual(try reminder("Book hotel").dueTime, Alarms.nine, "this Reminders folds the alarm into the day")
        let phone = device("phone")
        let report = try await phone.run()
        try await engine.run()
        XCTAssertEqual(report.tasksUpdated, 0)
        XCTAssertNil(try project("Trip").tasks.first?.dueTime)
        XCTAssertFalse(try project("Trip").body.contains("T09:00"))
    }

    // MARK: The bell

    func testTheBellComesFromWhatRemindersGaveBackNotFromTheNote() async throws {
        try note("Trip", "- [ ] Book hotel >2027-01-12\n")
        store.dropsAlarms = true            // Reminders takes the write and keeps no alarm
        try await engine.run()
        let task = try XCTUnwrap(project("Trip").tasks.first)
        XCTAssertEqual(Alarms.shown(for: task, alarms: try link("Book hotel").alarms, now: clock, zone: zone), .noAlarmYet)
        store.dropsAlarms = false
        try await engine.run()
        let nine = try XCTUnwrap(moment("2027-01-12", "09:00"))
        XCTAssertEqual(Alarms.shown(for: task, alarms: try link("Book hotel").alarms, now: clock, zone: zone), .rings(nine))
        XCTAssertEqual(Alarms.words(for: nine, due: task.dueDate, zone: zone), "09:00")
        XCTAssertEqual(Alarms.words(for: nine, due: DateOnly("2027-01-13"), zone: zone), "Tue 12 Jan 09:00")
        // Never synced: no memory, so no bell, whatever the note says.
        XCTAssertEqual(Alarms.shown(for: task, alarms: nil, now: clock, zone: zone), .noAlarmYet)
    }

    // MARK: A project's deadline

    func testADeadlineRingsSevenDaysAndOneDayBefore() async throws {
        try note("Garden shed", "- [ ] Buy wood\n", due: "2027-02-01")
        try note("No deadline", "- [ ] Think\n")
        let wanted = Alarms.deadlines(for: try vault.allNotes(), now: clock, zone: zone)
        XCTAssertEqual(wanted.map(\.day), [DateOnly("2027-01-25"), DateOnly("2027-01-31")])
        XCTAssertEqual(wanted.map { $0.reminderTitle(zone: zone) },
                       ["Garden shed: deadline in 7 days (Mon 1 Feb)", "Garden shed: deadline tomorrow (Mon 1 Feb)"])
        // The first sync only notes them (another device may just have made them); the next makes them.
        let first = try await engine.run()
        XCTAssertEqual(first.alarmsWaiting, 2)
        XCTAssertEqual(deadlineReminders().count, 0)
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.alarms), [[try XCTUnwrap(moment("2027-01-25", "09:00"))], [try XCTUnwrap(moment("2027-01-31", "09:00"))]])
        XCTAssertTrue(deadlineReminders().allSatisfy { $0.dueTime == nil })
        let id = try XCTUnwrap(ProjectIDs(notes: try vault.allNotes()).id(forPath: "Projects/Garden shed.md"))
        let links = try vault.loadSyncState(deviceID: "mac").deadlineAlarms
        XCTAssertEqual(Alarms.deadlineShown(projectID: id, links: links, now: clock).count, 2)
        // No note is ever mapped to that list.
        XCTAssertFalse(try project("Garden shed").body.contains("deadline in 7 days"))
        // A third sync, and a second device, add nothing.
        try await engine.run()
        let phone = device("phone")
        try await phone.run()
        try await phone.run()
        XCTAssertEqual(deadlineReminders().count, 2)
    }

    func testADeadlineAlarmInThePastIsNotMadeAndAMovedDeadlineMovesThem() async throws {
        try note("Garden shed", "", due: "2027-01-14")      // 7 days before was 7 January
        try await engine.run()
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.dueDate), [DateOnly("2027-01-13")])
        var shed = try project("Garden shed")
        shed.frontmatter.set("due", "2027-03-01")
        try vault.save(shed, force: true)
        try await engine.run()
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.dueDate), [DateOnly("2027-02-22"), DateOnly("2027-02-28")])
        XCTAssertEqual(deadlineReminders().flatMap(\.alarms).count, 2)
    }

    func testADeadlineAlarmIsTickedOffNeverRemovedAndOneHeRemovedStaysGone() async throws {
        try note("Garden shed", "", due: "2027-02-01")
        try await engine.run()
        try await engine.run()
        // He removes the 7-day one in Apple Reminders: it is not made again.
        try await store.delete(identifier: deadlineReminders()[0].identifier)
        try await engine.run()
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.dueDate), [DateOnly("2027-01-31")])
        // The deadline goes: the alarm that is left is ticked off, not removed.
        var shed = try project("Garden shed")
        shed.frontmatter.remove("due")
        try vault.save(shed, force: true)
        let report = try await engine.run()
        XCTAssertEqual(report.remindersDeleted, 0)
        XCTAssertEqual(deadlineReminders().map(\.isCompleted), [true])
    }

    func testADeadlineAlarmOfAProjectThisDeviceDoesNotKnowIsLeftAlone() async throws {
        try await store.ensureList(named: Alarms.deadlineList)
        let theirs = try await store.create(ReminderRecord(listName: Alarms.deadlineList, title: "Boat: deadline tomorrow (Mon 1 Feb)",
                                                           dueDate: DateOnly("2027-01-31"),
                                                           notes: Alarms.notes(nil, withDeadlineKey: "p-0123456789ab|1")))
        try note("Trip", "- [ ] Book hotel\n")
        try await engine.run()
        try await engine.run()
        XCTAssertEqual(store.records[theirs.identifier], theirs)
    }

    func testTwoDeadlineAlarmsWithOneMarkBecomeOne() async throws {
        try note("Garden shed", "", due: "2027-02-01")
        try await engine.run()
        try await engine.run()
        var twin = deadlineReminders()[0]
        twin.identifier = ""
        twin.createdAt = clock.addingTimeInterval(60)       // made a minute later by another device
        _ = try await store.create(twin)
        XCTAssertEqual(deadlineReminders().count, 3)
        let older = Set(deadlineReminders().filter { $0.createdAt != twin.createdAt }.map(\.identifier))
        try await engine.run()
        XCTAssertEqual(deadlineReminders().count, 2)
        XCTAssertEqual(Set(deadlineReminders().map(\.identifier)), older, "the older one stays, on every device the same one")
    }

    // MARK: Second review of 423

    func testADeadlineAlarmStaysOpenOnTheDayItRingsAndIsTickedTheDayAfter() async throws {
        try note("Garden shed", "", due: "2027-01-18")       // 7 days before = 11 January
        try await engine.run()
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.dueDate), [DateOnly("2027-01-11"), DateOnly("2027-01-17")])
        clock = try XCTUnwrap(moment("2027-01-11", "09:20"))  // it rang 20 minutes ago
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.isCompleted), [false, false], "open for the whole day it rings")
        clock = try XCTUnwrap(moment("2027-01-12", "08:00"))
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.isCompleted), [true, false], "its day is over")
        XCTAssertEqual(store.records.values.filter { $0.listName == Alarms.deadlineList }.count, 2, "ticked, never removed")
    }

    func testARemovedProjectsDeadlineAlarmsAreTickedOff() async throws {
        try note("Garden shed", "", due: "2027-02-01")
        try await engine.run()
        try await engine.run()
        try vault.delete(try project("Garden shed"))
        // The first sync only writes down that the project is not there (a rename or a move
        // on another device looks the same for a moment); the next one ticks.
        let first = try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.isCompleted), [false, false])
        XCTAssertEqual(first.alarmsWaiting, 2)
        let report = try await engine.run()
        XCTAssertEqual(report.remindersDeleted, 0)
        XCTAssertEqual(deadlineReminders().map(\.isCompleted), [true, true], "a removed project no longer rings")
    }

    func testAnotherDeviceOpensPARAGONsOwnTickAndNeverHis() async throws {
        try note("Garden shed", "", due: "2027-02-01")
        try await engine.run()
        try await engine.run()
        var shed = try project("Garden shed")
        shed.frontmatter.remove("due")
        try vault.save(shed, force: true)
        try await engine.run()                                  // the Mac ticks both
        XCTAssertEqual(deadlineReminders().map(\.isCompleted), [true, true])
        shed = try project("Garden shed")
        shed.frontmatter.set("due", "2027-02-01")
        try vault.save(shed, force: true)
        let phone = device("phone")                             // the deadline comes back on the phone
        try await phone.run()
        try await phone.run()
        XCTAssertEqual(deadlineReminders().map(\.isCompleted), [false, false], "the tick was PARAGON's, on any device")
        XCTAssertFalse(deadlineReminders().contains { ($0.notes ?? "").contains(Alarms.ownTickMark) })
        store.simulateUserEdit(identifier: deadlineReminders()[0].identifier) { $0.isCompleted = true }
        try await phone.run()
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.isCompleted), [true, false], "his tick stays, on every device")
    }

    func testADeadlineAlarmHeMovedOnAfterItRangIsLeftToHim() async throws {
        try note("Garden shed", "", due: "2027-01-18")
        try await engine.run()
        try await engine.run()
        clock = try XCTUnwrap(moment("2027-01-11", "10:00"))    // the 7-day one rang an hour ago
        try await engine.run()
        store.simulateUserEdit(identifier: deadlineReminders()[0].identifier) { $0.dueDate = DateOnly("2027-01-12") }
        try await engine.run()
        XCTAssertEqual(store.records.values.filter { $0.listName == Alarms.deadlineList && !$0.isCompleted }.count, 2, "\"remind me tomorrow\" is his")
        clock = try XCTUnwrap(moment("2027-01-13", "08:00"))
        try await engine.run()
        XCTAssertEqual(store.records.values.filter { $0.listName == Alarms.deadlineList && !$0.isCompleted }.count, 1)
    }

    func testATickedTaskUntickedWithANewDateRingsOnce() async throws {
        try note("Trip", "- [ ] Book hotel >2027-01-12\n")
        try await engine.run()
        let id = try XCTUnwrap(project("Trip").tasks.first?.id)
        try setBody("Trip", "- [x] Book hotel >2027-01-12 ^\(id)\n")
        try await engine.run()
        try setBody("Trip", "- [ ] Book hotel >2027-01-20 ^\(id)\n")
        try await engine.run()
        XCTAssertEqual(try reminder("Book hotel").alarms, [try XCTUnwrap(moment("2027-01-20", "09:00"))], "not on the old day as well")
    }

    func testAnAlarmDueSoonIsMadeAtOnceEvenWhenAnotherDeviceHasTheList() async throws {
        clock = try XCTUnwrap(moment("2027-01-10", "08:40"))
        try note("Garden shed", "", due: "2027-01-17")           // rings today at 09:00 and on 16 January
        let other = device("a-mac")
        try await other.run()
        try await other.run()
        XCTAssertEqual(deadlineReminders().count, 2)
        try FileManager.default.setAttributes([.modificationDate: clock!], ofItemAtPath: vault.syncStateURL(deviceID: "a-mac").path)
        store.simulateUserDeleteList(Alarms.deadlineList)         // the list goes; the other device sleeps
        engine.listsWait = 3600
        try await engine.run()
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.dueDate), [DateOnly("2027-01-10")],
                       "the one that rings in 20 minutes is not left waiting an hour; the other waits for the list")
    }

    func testACountedAlarmOnAFoldedNineIsShownAtItsRealTime() async throws {
        store.foldsNineIntoDueTime = true
        try note("Trip", "- [ ] Book hotel >2027-01-12\n")
        try await engine.run()
        // His own "15 minutes before", and Reminders holds PARAGON's 09:00 as the due time.
        store.simulateUserEdit(identifier: try reminder("Book hotel").identifier) { $0.alarms = []; $0.alarmOffsets = [-900]; $0.dueTime = Alarms.nine }
        try await engine.run()
        XCTAssertEqual(try link("Book hotel").alarms, [try XCTUnwrap(moment("2027-01-12", "08:45"))], "the bell says 08:45, not 23:45 the day before")
        XCTAssertEqual(try reminder("Book hotel").alarms, [], "his alarm covers the day")
        XCTAssertEqual(try reminder("Book hotel").dueTime, Alarms.nine, "the due time his alarm counts from stays")
        XCTAssertNil(try project("Trip").tasks.first?.dueTime)
    }

    func testALongWaitForTheListAsksForNoQuietSyncs() async throws {
        // Another device on 423 that syncs, with a smaller id: this one waits for it.
        let other = device("a-mac")
        try note("Trip", "- [ ] Book hotel\n")
        try await other.run()
        _ = vault.noteDevice(VaultDevice(deviceID: "a-mac", name: "Mac", build: 423, kind: "Mac", seenAt: clock))
        // Its sync memory was written "just now" on the test's clock.
        try FileManager.default.setAttributes([.modificationDate: clock!], ofItemAtPath: vault.syncStateURL(deviceID: "a-mac").path)
        try note("Garden shed", "", due: "2027-03-01")
        engine.listsWait = 3600
        _ = try await engine.run()
        clock = clock.addingTimeInterval(300)
        let second = try await engine.run()
        XCTAssertEqual(deadlineReminders().count, 0, "the device with the smaller id makes the list first")
        XCTAssertEqual(second.alarmsWaiting, 0, "an hour-long wait plans no quiet sync every two minutes")
        clock = clock.addingTimeInterval(3600)
        try await engine.run()
        XCTAssertEqual(deadlineReminders().count, 2, "after the hour this device makes them itself")
    }

    func testADeadlineThatComesBackRingsAgain() async throws {
        try note("Garden shed", "", due: "2027-02-01")
        try await engine.run()
        try await engine.run()
        var shed = try project("Garden shed")
        shed.frontmatter.remove("due")
        try vault.save(shed, force: true)
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.isCompleted), [true, true])
        shed = try project("Garden shed")
        shed.frontmatter.set("due", "2027-02-01")              // put back, the same day
        try vault.save(shed, force: true)
        try await engine.run()
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.isCompleted), [false, false], "PARAGON's own tick is undone")
        XCTAssertEqual(deadlineReminders().flatMap(\.alarms).count, 2)
        // A tick of HIS is never undone.
        store.simulateUserEdit(identifier: deadlineReminders()[0].identifier) { $0.isCompleted = true }
        try await engine.run()
        try await engine.run()
        XCTAssertEqual(deadlineReminders().map(\.isCompleted), [true, false])
    }

    func testDeadlineAlarmsAreMadeAgainWhenTheirListIsGone() async throws {
        try note("Garden shed", "", due: "2027-02-01")
        try await engine.run()
        try await engine.run()
        // He tidies away the list that held them (a second list of the same name stays).
        store.simulateUserDeleteList(Alarms.deadlineList)
        try await store.ensureList(named: Alarms.deadlineList)
        XCTAssertEqual(deadlineReminders().count, 0)
        try await engine.run()
        try await engine.run()
        XCTAssertEqual(deadlineReminders().count, 2, "a removed list is not read as two alarms he removed")
    }

    func testADayHisOwnAlarmHasRungOnSaysNothing() throws {
        var task = TaskItem(title: "Book hotel")
        task.dueDate = DateOnly("2027-01-10")
        clock = try XCTUnwrap(moment("2027-01-10", "08:00"))
        let his = try XCTUnwrap(moment("2027-01-10", "07:30"))
        XCTAssertEqual(Alarms.shown(for: task, alarms: [his], now: clock, zone: zone), .nothing)
        XCTAssertEqual(Alarms.shown(for: task, alarms: [], now: clock, zone: zone), .noAlarmYet)
        XCTAssertEqual(Alarms.shown(for: task, alarms: nil, now: clock, zone: zone), .noAlarmYet)
    }

    func testOnlyOneDeviceMakesTheDeadlineListFirst() throws {
        let now = clock!
        func line(_ id: String, _ build: Int, daysAgo: Double = 0) -> VaultDevice {
            VaultDevice(deviceID: id, name: id, build: build, kind: "Mac", seenAt: now.addingTimeInterval(-daysAgo * 86_400))
        }
        XCTAssertTrue(Alarms.makesDeadlineListFirst([], thisDeviceID: "b", now: now))
        XCTAssertFalse(Alarms.makesDeadlineListFirst([line("a", 423), line("b", 423)], thisDeviceID: "b", now: now))
        XCTAssertTrue(Alarms.makesDeadlineListFirst([line("a", 423), line("b", 423)], thisDeviceID: "a", now: now))
        XCTAssertTrue(Alarms.makesDeadlineListFirst([line("a", 422)], thisDeviceID: "b", now: now), "a device on 422 makes no list")
        XCTAssertTrue(Alarms.makesDeadlineListFirst([line("a", 423, daysAgo: 30)], thisDeviceID: "b", now: now), "a device long away is not waited for")
        XCTAssertTrue(Alarms.makesDeadlineListFirst([line("a", 423)], thisDeviceID: "b", syncing: [], now: now), "a device that does not sync is not waited for")
        XCTAssertFalse(Alarms.makesDeadlineListFirst([line("a", 423)], thisDeviceID: "b", syncing: ["a"], now: now))
    }

    func testADateMovedInRemindersNeverBringsNineIntoTheNote() async throws {
        store.foldsNineIntoDueTime = true
        try note("Trip", "- [ ] Book hotel >2027-01-12\n")
        try await engine.run()
        store.simulateUserEdit(identifier: try reminder("Book hotel").identifier) { $0.dueDate = DateOnly("2027-01-15") }
        try await engine.run()
        try await engine.run()
        XCTAssertEqual(try project("Trip").tasks.first?.dueDate, DateOnly("2027-01-15"))
        XCTAssertNil(try project("Trip").tasks.first?.dueTime, "09:00 is PARAGON's alarm, never his time of day")
        XCTAssertEqual(try reminder("Book hotel").alarms, [try XCTUnwrap(moment("2027-01-15", "09:00"))])
    }

    func testAnAlarmCountedFromTheDueTimeIsNeverMadeAFixedOne() async throws {
        try note("Trip", "- [ ] Call Eva >2027-01-13T14:30\n- [ ] Book hotel >2027-01-12\n")
        try await engine.run()
        // His own: 15 minutes before the call; and 07:00 on the day of the hotel task.
        store.simulateUserEdit(identifier: try reminder("Call Eva").identifier) { $0.alarmOffsets = [-900] }
        store.simulateUserEdit(identifier: try reminder("Book hotel").identifier) { $0.alarmOffsets = [7 * 3600]; $0.alarms = [] }
        try await engine.run()
        XCTAssertEqual(try reminder("Book hotel").alarms, [], "his 07:00 covers the day: no 09:00 beside it")
        XCTAssertEqual(try link("Book hotel").alarms, [try XCTUnwrap(moment("2027-01-12", "07:00"))], "and the bell shows it")
        // The call moves to 16:00 in the note: PARAGON's alarm follows, his counted one moves by itself.
        let id = try XCTUnwrap(project("Trip").tasks.first?.id)
        let hotel = try XCTUnwrap(project("Trip").tasks.last?.id)
        try setBody("Trip", "- [ ] Call Eva >2027-01-13T16:00 ^\(id)\n- [ ] Book hotel >2027-01-12 ^\(hotel)\n")
        try await engine.run()
        XCTAssertEqual(try reminder("Call Eva").alarms, [try XCTUnwrap(moment("2027-01-13", "16:00"))], "no fixed alarm at the old 14:15")
        XCTAssertEqual(try reminder("Call Eva").alarmOffsets, [-900])
    }

    func testATimeChangedBeforeTheFirstSyncOf423LeavesOneAlarm() async throws {
        try note("Trip", "- [ ] Call Eva >2027-01-13T14:30\n")
        try await engine.run()
        // As build 422 left it: the alarm at the due time, nothing about alarms in the memory.
        var state = try vault.loadSyncState(deviceID: "mac")
        for key in state.links.keys { state.links[key]?.alarms = nil; state.links[key]?.ownAlarm = nil }
        try vault.save(syncState: state, deviceID: "mac")
        let id = try XCTUnwrap(project("Trip").tasks.first?.id)
        try setBody("Trip", "- [ ] Call Eva >2027-01-13T16:00 ^\(id)\n")
        try await engine.run()
        XCTAssertEqual(try reminder("Call Eva").alarms, [try XCTUnwrap(moment("2027-01-13", "16:00"))], "not at 14:30 and at 16:00")
    }

    // MARK: Only the note that clashes is held

    func testAListClashHoldsOnlyItsOwnNote() async throws {
        try await store.simulateUserCreate(list: "Shopping", title: "Milk")
        try note("Shopping", "- [ ] Bread\n")
        try note("Trip", "- [ ] Book hotel >2027-01-12\n")
        let outcome = try await engine.sync()
        guard case .finished(let report) = outcome else { return XCTFail("the whole sync stopped") }
        XCTAssertEqual(report.listsToJoin.map(\.listName), ["Shopping"])
        XCTAssertEqual(report.notesLeftOut.map(\.path), ["Projects/Shopping.md"])
        XCTAssertEqual(try reminder("Book hotel").alarms.count, 1, "the other note is synced, with its alarm")
        XCTAssertFalse(store.records.values.contains { $0.title == "Bread" })
        XCTAssertFalse(try project("Shopping").body.contains("Milk"))
        XCTAssertTrue(MassChangeSummary(heldJoins: report.listsToJoin).message.hasSuffix("everything else was synced."))
        // With his yes it is joined.
        try await engine.run(allowMassChanges: true)
        XCTAssertTrue(try project("Shopping").body.contains("Milk"))
    }

    func testANoteNamedLikeTheDeadlineListIsLeftOut() async throws {
        try note(Alarms.deadlineList, "- [ ] Not a deadline\n")
        let report = try await engine.run()
        XCTAssertEqual(report.notesLeftOut.map(\.title), [Alarms.deadlineList])
        XCTAssertFalse(store.records.values.contains { $0.title == "Not a deadline" })
    }

    // MARK: Asked once on each device, and a device on an older build

    func testNeverChosenIsNotTheSameAsOff() {
        XCTAssertEqual(Alarms.Choice.from(minutes: nil, asked: nil), .neverChosen)
        XCTAssertEqual(Alarms.Choice.from(minutes: 0, asked: nil), .off, "he set Off in Settings before: never asked")
        XCTAssertEqual(Alarms.Choice.from(minutes: nil, asked: "no"), .off)
        XCTAssertEqual(Alarms.Choice.from(minutes: 15, asked: nil), .on(minutes: 15))
        XCTAssertEqual(Alarms.Choice.from(minutes: 0, asked: "on"), .off, "turned on, then off again in Settings")
        XCTAssertNotEqual(Alarms.settingsWords(.neverChosen, device: "iPhone", hasAccess: true),
                          Alarms.settingsWords(.off, device: "iPhone", hasAccess: true))
    }

    func testADeviceOnAnOlderBuildIsNamed() {
        let devices = [VaultDevice(deviceID: "a", name: "iPad mini", build: 422, kind: "iPad", seenAt: clock.addingTimeInterval(-86_400)),
                       VaultDevice(deviceID: "b", name: "Martin's iPhone", build: 423, kind: "iPhone", seenAt: clock),
                       VaultDevice(deviceID: "c", name: "Old Mac", build: 300, kind: "Mac", seenAt: clock.addingTimeInterval(-90 * 86_400)),
                       VaultDevice(deviceID: "me", name: "This Mac", build: 400, kind: "Mac", seenAt: clock)]
        let older = Alarms.olderDevices(devices, thisDeviceID: "me", now: clock)
        XCTAssertEqual(older.map(\.name), ["iPad mini"])
        XCTAssertEqual(Alarms.olderDeviceWords(older),
                       "iPad mini is on PARAGON 422: an alarm can be lost when it syncs. This device puts it back at each sync.")
        XCTAssertNil(Alarms.olderDeviceWords([]))
    }

    func testAMemoryWrittenByAnOlderBuildStillLoads() throws {
        let old = #"{"links":{"t1":{"taskID":"t1","reminderID":"r","notePath":"Projects/A.md","listName":"A","lastTaskFingerprint":"a","lastReminderFingerprint":"a","lastSyncedAt":"2026-12-24T10:00:00Z"}},"version":1}"#
        let state = try SyncState.decoder.decode(SyncState.self, from: Data(old.utf8))
        XCTAssertNil(state.links["t1"]?.alarms)
        XCTAssertEqual(state.deadlineAlarms, [:])
    }
}
