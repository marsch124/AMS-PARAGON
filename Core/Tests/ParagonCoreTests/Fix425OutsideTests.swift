import XCTest
@testable import ParagonCore

/// Build 425, what lives outside the window: widget ticks and note links. Invented words only.
final class Fix425OutsideTests: XCTestCase {
    private var folders: [URL] = []
    private let monday = DateOnly(year: 2026, month: 12, day: 28)

    override func tearDown() {
        for folder in folders { try? FileManager.default.removeItem(at: folder) }
        folders = []
    }

    private func queue() throws -> WidgetTickQueue {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("fix425-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        folders.append(url)
        return WidgetTickQueue(container: url)
    }

    private func tick(_ title: String, key: String = "a", at: Date = Date(timeIntervalSince1970: 1_798_000_000)) -> WidgetTick {
        WidgetTick(key: key, notePath: "Areas/Home.md", taskID: nil, title: title, due: nil, at: at)
    }

    private func home(_ body: String) -> Note {
        Note(relativePath: "Areas/Home.md", kind: .area, text: "# Home\n" + body)
    }

    // MARK: The queue

    func testAHalfWrittenPressDoesNotEatTheNextOne() throws {
        let queue = try queue()
        try Data(#"{"key":"a","notePa"#.utf8).write(to: queue.fileURL)
        try queue.append(tick("Paint the door", key: "b"))
        XCTAssertEqual(queue.pending().map(\.title), ["Paint the door"])
    }

    func testTheWidgetStillSeesATickTheAppHasTakenAndNotFinished() throws {
        let queue = try queue()
        try queue.append(tick("Paint the door"))
        let taken = queue.take()
        XCTAssertEqual(queue.pending().count, 1)
        queue.finish(taken, waiting: [])
        XCTAssertEqual(queue.pending(), [])
    }

    /// The app is closed after the note was saved and before the queue was finished: the next
    /// run must not tick the next time of a repeat, which looks just the same.
    func testATickInItsNoteAlreadyIsNotMadeAgain() throws {
        let queue = try queue()
        let press = tick("Water the plants")
        try queue.append(press)
        let taken = queue.take()
        let before = home("- [ ] Water the plants\n")
        XCTAssertTrue(queue.begin(press, in: before, of: taken))

        // Closed before the save: the tick is still to be made.
        let first = try XCTUnwrap(queue.take().ticks.first)
        guard case .tick = first.outcome(in: before, notesStillArriving: false) else { return XCTFail("not made yet") }

        // Closed after the save.
        var after = before
        after.complete(task: after.tasks[0], at: press.moment())
        after.append(task: TaskItem(title: "Water the plants"))
        let again = queue.take()
        XCTAssertEqual(again.ticks.count, 1)
        XCTAssertEqual(again.ticks[0].outcome(in: after, notesStillArriving: false), .gone)
        XCTAssertTrue(again.ticks[0].isDone(in: after))
        queue.finish(again, waiting: [])
        XCTAssertEqual(queue.take().ticks, [])
    }

    /// A new press in the very minute of an earlier tick is a press of its own.
    func testASecondPressInTheSameMinuteIsMade() {
        var note = home("- [ ] Water the plants\n")
        note.complete(task: note.tasks[0], at: tick("").at)
        note.append(task: TaskItem(title: "Water the plants"))
        guard case .tick = tick("Water the plants", at: tick("").at.addingTimeInterval(9))
            .outcome(in: note, notesStillArriving: false) else { return XCTFail("the press was dropped") }
    }

    /// Pressed on Monday, written on Friday: it is Monday's tick, and the repeat counts from it.
    func testATickKeepsTheDayItWasPressed() throws {
        var note = home("")
        note.append(task: TaskItem(title: "Water the plants", dueDate: monday, repeatRule: RepeatRule("3d after done")))
        let pressed = try XCTUnwrap(monday.date()).addingTimeInterval(20 * 3600)
        let friday = pressed.addingTimeInterval(4 * 86_400)
        let press = WidgetTick(key: "a", notePath: note.relativePath, taskID: nil, title: "Water the plants",
                               due: monday, at: pressed)
        XCTAssertEqual(press.moment(now: friday), pressed)
        let next = note.complete(task: note.tasks[0], at: press.moment(now: friday))
        XCTAssertEqual(next?.dueDate, DateOnly(year: 2026, month: 12, day: 31))
        // A clock that was set back never writes a tick in the future.
        XCTAssertEqual(press.moment(now: pressed.addingTimeInterval(-60)), pressed.addingTimeInterval(-60))
    }

    /// While iCloud still lists the notes: what is here is ticked at once, what is not waits.
    func testATickIsMadeAtOnceWhenItsTaskIsHereAndWaitsWhenItIsNot() {
        let note = home("- [ ] Water the plants\n- [x] Paint the door\n")
        guard case .tick = tick("Water the plants").outcome(in: note, notesStillArriving: false, listStillComing: true)
        else { return XCTFail("its task is here") }
        XCTAssertEqual(tick("Sand the bench").outcome(in: note, notesStillArriving: false, listStillComing: true), .wait)
        XCTAssertEqual(tick("Sand the bench").outcome(in: nil, notesStillArriving: false, listStillComing: true), .wait)
        XCTAssertEqual(tick("Paint the door").outcome(in: note, notesStillArriving: false, listStillComing: true), .gone)
        XCTAssertEqual(tick("Water the plants").outcome(in: note, notesStillArriving: false, noteBeingUpdated: true,
                                                        listStillComing: true), .wait)
    }

    func testAPressIsKeptForTwoMinutes() {
        let pressed = tick("").at
        XCTAssertTrue(WaitingPress.stillCounts(pressed: pressed, now: pressed.addingTimeInterval(119)))
        XCTAssertFalse(WaitingPress.stillCounts(pressed: pressed, now: pressed.addingTimeInterval(121)))
        XCTAssertFalse(WaitingPress.stillCounts(pressed: pressed, now: pressed.addingTimeInterval(-5)))
    }

    // MARK: The numbers

    func testATaskDueByItsDeadlineLeavesTheCountWhenTicked() {
        var task = TaskItem(title: "Send the form")
        task.deadline = monday
        var note = home("")
        note.append(task: task)
        let snapshot = NoteIndex(notes: [note]).widgetSnapshot(on: monday, inboxCount: 0, dueForReview: 0)
        XCTAssertEqual(snapshot.dueToday, 1)
        XCTAssertEqual(snapshot.settled([snapshot.items[0].tick(at: Date())!]).dueToday, 0)
    }

    // MARK: The share sheet

    /// Two links, one the beginning of the other: each is kept whole, the words with the first.
    func testSeveralSharedLinksAreAnItemEach() throws {
        let links = ["https://example.com/a", "https://example.com/a/b", "https://example.com/a"].compactMap(URL.init(string:))
        let shared = CaptureItem(text: "For the shed", url: links[0], files: ["x/1.jpg"], targetID: "p-3fa2c19b07de", as: .material)
        let items = shared.split(over: links)
        XCTAssertEqual(items.map { $0.url?.absoluteString }, ["https://example.com/a", "https://example.com/a/b"])
        XCTAssertEqual(items[0], shared)
        XCTAssertNil(items[1].files)
        XCTAssertEqual(items[1].targetID, shared.targetID)
        XCTAssertTrue(items[1].lineText.contains("(https://example.com/a/b)"))
        XCTAssertEqual(Material.line(text: items[1].text, url: items[1].url).address, "https://example.com/a/b")
        XCTAssertNotEqual(items[0].id, items[1].id)
        // One link, or none: the item as it was.
        XCTAssertEqual(CaptureItem(id: shared.id, text: "Milk", createdAt: shared.createdAt).split(over: []).count, 1)

        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("fix425-\(UUID().uuidString)")
        folders.append(folder)
        let outbox = CaptureOutbox(fileURL: folder.appendingPathComponent("capture-outbox.jsonl"))
        try outbox.append(items)
        XCTAssertEqual(Set(outbox.peek().map(\.id)), Set(items.map(\.id)))
    }

    // MARK: Calendars

    func testSwitchingEveryCalendarOffShowsNone() {
        let all: Set = ["a", "b"]
        XCTAssertNil(CalendarChoice.shown(nil, remembered: [:], calendars: all))
        XCTAssertEqual(CalendarChoice.shown([], remembered: [:], calendars: all), [])
        XCTAssertEqual(CalendarChoice.shown(["a", "gone"], remembered: [:], calendars: all), ["a"])
        // The chosen one is away: the others do not come up in its place.
        XCTAssertEqual(CalendarChoice.shown(["gone"], remembered: ["gone": "x"], calendars: all), [])
        // A choice from an earlier build that names nothing known: all, as it was.
        XCTAssertNil(CalendarChoice.shown(["gone"], remembered: [:], calendars: all))
        XCTAssertEqual(CalendarChoice.switching("b", on: false, chosen: ["b"], calendars: all), [])
        XCTAssertNil(CalendarChoice.switching("b", on: true, chosen: ["a"], calendars: all))
        // A lost id does not make up the number.
        XCTAssertEqual(CalendarChoice.switching("a", on: true, chosen: ["gone"], calendars: all), ["a", "gone"])
    }

    func testAChosenCalendarIsFoundUnderItsNewID() {
        let work = CalendarChoice.name(title: "Work", source: "iCloud")
        let home = CalendarChoice.name(title: "Home", source: "iCloud")
        XCTAssertEqual(CalendarChoice.found(["old"], remembered: ["old": work], calendars: ["new": work, "h": home]), ["new"])
        XCTAssertEqual(CalendarChoice.found(["old"], remembered: ["old": work], calendars: ["1": work, "2": work]), ["old"])
        XCTAssertEqual(CalendarChoice.found(["old"], remembered: [:], calendars: ["new": work]), ["old"])
        XCTAssertEqual(CalendarChoice.found(["h"], remembered: ["h": work], calendars: ["h": home, "w": work]), ["h"])
    }

    // MARK: Links

    func testANoteLinkCarriesItsTitleBack() throws {
        for title in ["Garden shed", "Jönköping 70.3", "Race: the plan", "Shed [old]", "50% done", "100%25", "a/b", "What next?",
                      "Tom & Jerry", "me@home", "Sum = 3; ok", "Trip #2", "Åre 🎿", "Mail", "Capture"] {
            let url = try XCTUnwrap(URL(string: WidgetSnapshot.link(toNoteTitled: title)))
            XCTAssertEqual(WidgetSnapshot.title(inLink: url), title)
        }
    }

    func testANoteWithACommandsNameIsOpenedAsANote() throws {
        for title in ["Mail", "capture", "Record", "Timeblock"] {
            XCTAssertTrue(WidgetSnapshot.namesANote(try XCTUnwrap(URL(string: WidgetSnapshot.link(toNoteTitled: title)))))
        }
        XCTAssertEqual(WidgetSnapshot.link(toNoteTitled: "Mail", projectID: "p1"), "amspara://Mail?open=note&id=p1")
        XCTAssertEqual(WidgetSnapshot.link(toNoteTitled: "Shed", projectID: "p1"), "amspara://Shed?id=p1")
        // The commands themselves stay commands.
        for link in ["amspara://capture", "amspara://record", "amspara://mail", "amspara://timeblock",
                     "amspara://capture?text=Milk&id=7", "https://example.com?open=note"] {
            XCTAssertFalse(WidgetSnapshot.namesANote(try XCTUnwrap(URL(string: link))), link)
        }
    }
}
