import XCTest
@testable import ParagonCore

/// Build 426: a repeating task gets fresh steps, and FUZZ-9. Invented words only.
final class FreshSteps426Tests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Stockholm")!
        return c
    }
    private var noon: Date { DateOnly(year: 2026, month: 12, day: 27).date(at: TimeOfDay(hour: 12, minute: 0), calendar: cal)! }
    private let car = """
    - [ ] Clean the car >2026-12-27 @repeat(weekly) ^taaaaaa
        - [x] Vacuum @done(2026-12-26 10:00) ^tbbbbbb
        - [ ] Buy wax >2026-12-26 ^tcccccc
            - [ ] Ask Sam
        the blue bucket
    - [ ] Other
    """

    private func note(_ body: String) -> Note { Note(relativePath: "Projects/Car.md", kind: .project, body: body) }
    private func bare(_ note: Note) -> [String] { note.lines.map { TaskIDMasking.stripped($0) ?? $0 } }

    func testTheNextOneHasAllStepsOpenAndTheFinishedOneKeepsItsOwn() {
        var n = note(car)
        let next = n.complete(task: n.tasks[0], at: noon, calendar: cal)
        XCTAssertEqual(next?.lineIndex, 5)
        let stamp = DoneStamp.string(from: noon)
        XCTAssertEqual(n.lines, [
            "- [x] Clean the car >2026-12-27 @repeat(weekly) @done(\(stamp)) ^taaaaaa",
            "    - [x] Vacuum @done(2026-12-26 10:00) ^tbbbbbb",
            "    - [-] Buy wax >2026-12-26 @done(\(stamp)) ^tcccccc",
            "        - [-] Ask Sam @done(\(stamp))",
            "    the blue bucket",
            "- [ ] Clean the car >2027-01-03 @repeat(weekly)",
            "    - [ ] Vacuum",
            "    - [ ] Buy wax >2027-01-02",
            "        - [ ] Ask Sam",
            "    the blue bucket",
            "- [ ] Other",
        ])
        XCTAssertEqual(n.tasks.filter { !$0.isDone }.map(\.title), ["Clean the car", "Vacuum", "Buy wax", "Ask Sam", "Other"], "nothing stands open twice")
    }

    func testOpeningItAgainGivesTheNoteBackAsItWas() {
        let start = note(car)
        var n = start
        n.complete(task: n.tasks[0], at: noon, calendar: cal)
        let ticked = n
        XCTAssertEqual(n.reopen(task: n.tasks[0], calendar: cal), true)
        XCTAssertEqual(n.lines, start.lines)
        // The sync gave the new lines their marks: still untouched.
        var synced = ticked
        synced.lines[5] += " ^tdddddd"
        synced.lines[6] += " ^teeeeee"
        XCTAssertEqual(synced.reopen(task: synced.tasks[0], calendar: cal), true)
        XCTAssertEqual(synced.lines, start.lines)
        // He has ticked a step of the new one: it is his, and stays.
        var used = ticked
        used.lines[6] = "    - [x] Vacuum @done(2026-12-28 08:00)"
        XCTAssertEqual(used.reopen(task: used.tasks[0], calendar: cal), false)
        XCTAssertEqual(used.tasks.filter { $0.title == "Clean the car" }.count, 2)
    }

    func testAStepHeCalledOffHimselfStaysCalledOff() {
        var n = note("- [ ] Clean >2026-12-27 @repeat(weekly)\n  - [-] Wax\n  - [ ] Mats")
        n.complete(task: n.tasks[0], at: noon, calendar: cal)
        XCTAssertEqual(n.tasks.filter { !$0.isDone }.map(\.title), ["Clean", "Wax", "Mats"])
        XCTAssertEqual(n.reopen(task: n.tasks[0], calendar: cal), true)
        XCTAssertEqual(n.lines, ["- [ ] Clean >2026-12-27 @repeat(weekly)", "  - [-] Wax", "  - [ ] Mats"])
    }

    func testTickingTheLastStepBringsFreshStepsToo() {
        var n = note("- [ ] Clean >2026-12-27 @repeat(weekly)\n  - [x] Wax @done(2026-12-26 10:00)\n  - [ ] Mats")
        let step = n.tasks[2]
        n.complete(task: step, at: noon, calendar: cal)
        XCTAssertEqual(n.tickParentsWhenStepsDone(afterTicking: step, at: noon, calendar: cal).map(\.title), ["Clean"])
        XCTAssertEqual(n.tasks.filter(\.isDone).map(\.title), ["Clean", "Wax", "Mats"])
        XCTAssertEqual(n.tasks.filter { !$0.isDone }.map(\.title), ["Clean", "Wax", "Mats"])
        // And the week after.
        let second = n.tasks.first { !$0.isDone }!
        n.complete(task: second, at: noon.addingTimeInterval(7 * 86_400), calendar: cal)
        XCTAssertEqual(n.tasks.filter { !$0.isDone }.map(\.title), ["Clean", "Wax", "Mats"])
    }

    func testAStepThatRepeatsByItselfIsNotDoubled() {
        var n = note("- [ ] Clean >2026-12-27 @repeat(weekly)\n  - [ ] Air >2026-12-26 @repeat(daily)\n  - [ ] Mats")
        n.complete(task: n.tasks[1], at: noon, calendar: cal)
        XCTAssertEqual(n.tasks.filter { $0.title == "Air" }.count, 2)
        n.complete(task: n.tasks[0], at: noon, calendar: cal)
        XCTAssertEqual(n.tasks.filter { !$0.isDone }.map(\.title), ["Clean", "Air", "Mats"], n.body)
    }

    func testALineFromBuild425ComesHomeWithItsSteps() {
        var n = note("- [x] Clean >2026-12-27 @repeat(weekly) @done(\(DoneStamp.string(from: noon)))\n- [ ] Clean >2027-01-03 @repeat(weekly)\n  - [x] Wax @done(2026-12-26 10:00)\n  - [ ] Mats")
        XCTAssertEqual(n.reopen(task: n.tasks[0], calendar: cal), true)
        XCTAssertEqual(n.lines, ["- [ ] Clean >2026-12-27 @repeat(weekly)", "  - [x] Wax @done(2026-12-26 10:00)", "  - [ ] Mats"])
    }

    func testTheBoxInTheTextDoesTheSame() throws {
        for end in ["\n", "\r\n"] {
            let text = car.replacingOccurrences(of: "\n", with: end)
            var row = note(car)
            row.complete(task: row.tasks[0], at: noon, calendar: cal)
            let ticked = try XCTUnwrap(TaskBox.tick(text, at: 3, date: noon, calendar: cal)).text
            XCTAssertEqual(ticked, row.body.replacingOccurrences(of: "\n", with: end))
            XCTAssertEqual(TaskBox.tick(ticked, at: 3, date: noon, calendar: cal)?.text, text)
        }
        // Line ends of two kinds: the rest of the text is not touched.
        let mixed = "One\r\nTwo\n- [ ] Run >2026-12-27 @repeat(weekly)\nEnd"
        let after = try XCTUnwrap(TaskBox.tick(mixed, at: 12, date: noon, calendar: cal)).text
        XCTAssertTrue(after.hasPrefix("One\r\nTwo\n- [x] Run") && after.hasSuffix("\nEnd"), after)
        // A new kind of repeat gets a mark at once; not the same one in every note.
        let a = try XCTUnwrap(TaskBox.tick("- [ ] Run >2026-12-27 @repeat(weekdays)", at: 3, date: noon, calendar: cal)).text
        let b = try XCTUnwrap(TaskBox.tick("- [ ] Run >2026-12-27 @repeat(weekdays)", at: 3, date: noon, calendar: cal)).text
        XCTAssertNotEqual(TaskParser.parse(text: a)[1].id, TaskParser.parse(text: b)[1].id)
    }

    // MARK: With Reminders

    private func twoDevices(_ body: String) async throws -> (Vault, InMemoryRemindersStore, SyncEngine, SyncEngine) {
        let vault = try makeTemporaryVault()
        addTeardownBlock { removeVault(vault) }
        let store = InMemoryRemindersStore(lists: ["Reminders"])
        let mac = SyncEngine(vault: vault, store: store, deviceID: "mac"), phone = SyncEngine(vault: vault, store: store, deviceID: "phone")
        var inbox = try vault.loadNote(relativePath: "Inbox.md")
        inbox.body = body + "\n"
        try vault.save(inbox)
        for _ in 0..<2 { try await mac.run(); try await phone.run() }
        return (vault, store, mac, phone)
    }

    private func tick(_ title: String, in store: InMemoryRemindersStore, at date: Date = Date()) async throws {
        let one = try await store.reminders(inList: "Inbox").first { $0.title == title && !$0.isCompleted }
        store.simulateUserEdit(identifier: try XCTUnwrap(one).identifier) { $0.isCompleted = true; $0.completedAt = date }
    }

    func testTickedInRemindersEveryStepRingsOnce() async throws {
        let (vault, store, mac, phone) = try await twoDevices("- [ ] Clean >2026-12-27 @repeat(weekly)\n  - [ ] Wax\n  - [ ] Mats")
        // The task and one of its steps, ticked before any sync.
        let titles = try await store.reminders(inList: "Inbox").map(\.title)
        let wax = try XCTUnwrap(titles.first { $0.hasSuffix("Wax") })
        try await tick("Clean", in: store)
        try await tick(wax, in: store)
        for _ in 0..<3 { try await mac.run(); try await phone.run() }
        let inbox = try vault.loadNote(relativePath: "Inbox.md")
        XCTAssertEqual(inbox.tasks.filter { !$0.isDone }.map(\.title), ["Clean", "Wax", "Mats"], inbox.body)
        XCTAssertEqual(inbox.tasks.first { $0.title == "Wax" }?.status, .done, "a step ticked in Reminders stays ticked\n" + inbox.body)
        XCTAssertEqual(inbox.tasks.first { $0.title == "Mats" }?.status, .cancelled, inbox.body)
        let open = try await store.reminders(inList: "Inbox").filter { !$0.isCompleted }.map(\.title).sorted()
        XCTAssertEqual(open, titles.sorted(), "each once")
        let ids = inbox.tasks.compactMap(\.id)
        XCTAssertEqual(ids.count, 6)
        XCTAssertEqual(Set(ids).count, 6)
    }

    func testTheTickTakenOffInRemindersGivesTheNoteBack() async throws {
        let (vault, store, mac, phone) = try await twoDevices("- [ ] Clean >2026-12-27 @repeat(weekly)\n  - [ ] Wax\n  - [ ] Mats")
        let before = try vault.loadNote(relativePath: "Inbox.md").text
        try await tick("Clean", in: store)
        for _ in 0..<2 { try await mac.run(); try await phone.run() }
        XCTAssertEqual(try vault.loadNote(relativePath: "Inbox.md").tasks.count, 6)
        let done = try await store.reminders(inList: "Inbox").first { $0.title == "Clean" && $0.isCompleted }
        store.simulateUserEdit(identifier: try XCTUnwrap(done).identifier) { $0.isCompleted = false; $0.completedAt = nil }
        for _ in 0..<3 { try await mac.run(); try await phone.run() }
        XCTAssertEqual(try vault.loadNote(relativePath: "Inbox.md").text, before)
    }

    /// Its line for next time goes with six steps: no "This sync would remove 7 reminders".
    func testTakingATickOffInRemindersAsksNoQuestion() async throws {
        let steps = ["Wax", "Mats", "Seats", "Glass", "Boot", "Doors"]
        let (vault, store, mac, phone) = try await twoDevices("- [ ] Clean >2026-12-27 @repeat(weekly)\n" + steps.map { "  - [ ] \($0)" }.joined(separator: "\n"))
        try await tick("Clean", in: store)
        for _ in 0..<3 { try await mac.run(); try await phone.run() }
        let done = try await store.reminders(inList: "Inbox").first { $0.title == "Clean" && $0.isCompleted }
        store.simulateUserEdit(identifier: try XCTUnwrap(done).identifier) { $0.isCompleted = false; $0.completedAt = nil }
        for i in 0..<4 {
            mac.now = { Date().addingTimeInterval(Double(i) * 600) }
            phone.now = mac.now
            if case .needsConfirmation(let what) = try await mac.sync() { XCTFail("asked on the Mac: \(what)") }
            if case .needsConfirmation(let what) = try await phone.sync() { XCTFail("asked on the phone: \(what)") }
        }
        let open = try await store.reminders(inList: "Inbox").filter { !$0.isCompleted }
        XCTAssertEqual(open.count, 7, "\(open.map(\.title))")
        XCTAssertEqual(try vault.loadNote(relativePath: "Inbox.md").tasks.count, 7)
    }

    // MARK: FUZZ-9

    func testATickTakenOffOnPurposeStaysOff() async throws {
        let (vault, store, mac, phone) = try await twoDevices("- [ ] Call the bank >2026-12-29")
        try await tick("Call the bank", in: store)
        try await mac.run()
        var inbox = try vault.loadNote(relativePath: "Inbox.md")
        XCTAssertTrue(inbox.tasks[0].isDone)
        inbox.reopen(task: inbox.tasks[0])
        try vault.save(inbox)
        for _ in 0..<2 { try await phone.run(); try await mac.run() }
        XCTAssertFalse(try vault.loadNote(relativePath: "Inbox.md").tasks[0].isDone)
        let open = try await store.reminders(inList: "Inbox").filter { !$0.isCompleted }
        XCTAssertEqual(open.count, 1)
        // A new tick is a new tick.
        try await tick("Call the bank", in: store, at: Date().addingTimeInterval(5))
        try await phone.run()
        XCTAssertTrue(try vault.loadNote(relativePath: "Inbox.md").tasks[0].isDone)
    }

    /// The other half: the Mac's ticked line has not come to the phone yet. The tick must live.
    func testATickWhoseLineIsStillOnItsWayIsNotTakenOff() async throws {
        let (vault, store, mac, phone) = try await twoDevices("- [ ] Call the bank >2026-12-29")
        let before = try vault.loadNote(relativePath: "Inbox.md").text
        try await tick("Call the bank", in: store)
        try await mac.run()
        let after = try vault.loadNote(relativePath: "Inbox.md").text
        try before.write(to: vault.url(for: "Inbox.md"), atomically: true, encoding: .utf8)
        try await phone.run()
        var open = try await store.reminders(inList: "Inbox").filter { !$0.isCompleted }
        XCTAssertEqual(open.count, 0, "the tick is still in Reminders")
        try after.write(to: vault.url(for: "Inbox.md"), atomically: true, encoding: .utf8)
        try await phone.run()
        try await mac.run()
        open = try await store.reminders(inList: "Inbox").filter { !$0.isCompleted }
        XCTAssertEqual(open.count, 0)
        XCTAssertTrue(try vault.loadNote(relativePath: "Inbox.md").tasks[0].isDone)
    }

    /// The Mac is switched off for days after he took the tick off.
    func testAfterADayTheOpenLineCounts() async throws {
        let (vault, store, mac, phone) = try await twoDevices("- [ ] Call the bank >2026-12-29")
        try await tick("Call the bank", in: store)
        try await mac.run()
        var inbox = try vault.loadNote(relativePath: "Inbox.md")
        inbox.reopen(task: inbox.tasks[0])
        try vault.save(inbox)
        // The phone opened after two days: the ticked line may still be on its way to it.
        phone.now = { Date().addingTimeInterval(2 * 86_400) }
        try await phone.run()
        let held = try await store.reminders(inList: "Inbox").filter { !$0.isCompleted }
        XCTAssertEqual(held.count, 0, "nothing is changed at the first look")
        // Off again for a weekend: that is no waiting either.
        phone.now = { Date().addingTimeInterval(5 * 86_400) }
        try await phone.run()
        let weekend = try await store.reminders(inList: "Inbox").filter { !$0.isCompleted }
        XCTAssertEqual(weekend.count, 0)
        for half in 1...8 {
            phone.now = { Date().addingTimeInterval(5 * 86_400 + Double(half) * 1_800) }
            try await phone.run()
        }
        let open = try await store.reminders(inList: "Inbox").filter { !$0.isCompleted }
        XCTAssertEqual(open.count, 1)
        XCTAssertFalse(try vault.loadNote(relativePath: "Inbox.md").tasks[0].isDone)
    }
}

/// Build 426 (OUT-3): what is done in the few seconds iOS gives.
final class WidgetCatchUp426Tests: XCTestCase {
    private func step(ready: Bool = true, waiting: Int = 0, made: Bool = true, waited: TimeInterval = 4, syncRunning: Bool = false,
                      allowed: Bool = true, another: Bool = false, runs: Int = 0, inFront: Bool = false) -> WidgetCatchUp.Step {
        WidgetCatchUp.step(ready: ready, waiting: waiting, made: made, waited: waited, syncRunning: syncRunning,
                           syncAllowed: allowed, wantsAnother: another, runsDone: runs, inFront: inFront)
    }

    func testTheStepsInOrder() {
        XCTAssertEqual(step(ready: false, waiting: 1, made: false), .wait)
        XCTAssertEqual(step(waiting: 1, made: false), .wait, "its note is still coming")
        XCTAssertEqual(step(), .sync)
        XCTAssertEqual(step(waiting: 1, made: true), .sync, "one of two is written")
        XCTAssertEqual(step(syncRunning: true, runs: 1), .wait)
        XCTAssertEqual(step(runs: 1), .end)
        XCTAssertEqual(step(another: true, runs: 1), .sync)
        XCTAssertEqual(step(another: true, runs: 2), .end)
    }

    func testItNeverWaitsForever() {
        XCTAssertEqual(step(ready: false, waiting: 1, made: false, waited: 15), .end)
        XCTAssertEqual(step(waiting: 1, made: false, waited: 15), .end)
        XCTAssertEqual(step(allowed: false), .end, "no Reminders access, or the timed sync is off")
        XCTAssertEqual(step(syncRunning: true, inFront: true), .end)
        XCTAssertLessThan(WidgetCatchUp.earliest(waiting: 1, justRan: false), WidgetCatchUp.earliest(waiting: 0, justRan: false))
    }

    func testTheNameIsTheOneIniOSsList() throws {
        let plist = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("App/Config/Paragon/Info.plist")
        XCTAssertTrue(try String(contentsOf: plist, encoding: .utf8).contains(WidgetCatchUp.taskID), "iOS ends an app that registers a name not in the list")
    }
}
