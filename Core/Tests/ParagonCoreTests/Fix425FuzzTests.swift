import XCTest
@testable import ParagonCore

/// Build 425, faults the random tests found (FUZZ-1 to FUZZ-4), each as its smallest example.
final class Fix425FuzzTests: XCTestCase {
    var zone: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Stockholm")!
        return c
    }
    var noon: Date { DateOnly(year: 2026, month: 11, day: 21).date(at: TimeOfDay(hour: 12, minute: 0), calendar: zone)! }
    let car = "- [ ] Clean the car >2026-11-21 @repeat(weekly)\n  - [ ] Vacuum\n  note under the task\n- [ ] Other\n"

    // MARK: FUZZ-1

    func testNextTimeLineStandsAfterTheStepsOfTheTickedTask() {
        var note = Note(relativePath: "Projects/Car.md", kind: .project, body: car)
        let vacuum = note.tasks[1]
        note.complete(task: vacuum, at: noon, calendar: zone)
        _ = note.tickParentsWhenStepsDone(afterTicking: vacuum, at: noon, calendar: zone)
        let lines = note.body.components(separatedBy: "\n")
        XCTAssertTrue(lines[0].hasPrefix("- [x] Clean the car"), note.body)
        XCTAssertTrue(lines[1].hasPrefix("  - [x] Vacuum"), note.body)
        XCTAssertEqual(lines[2], "  note under the task")
        XCTAssertTrue(lines[3].hasPrefix("- [ ] Clean the car >2026-11-28 @repeat(weekly)"), note.body)
        XCTAssertEqual(lines[4], "- [ ] Other")
        let fresh = note.tasks.first { $0.title == "Clean the car" && $0.status == .open }!
        XCTAssertTrue(note.subtasks(of: fresh).isEmpty)
    }

    func testUntickTakesTheNextTimeLineAwayAgainAlsoBehindSteps() {
        var note = Note(relativePath: "Projects/Car.md", kind: .project, body: car)
        note.complete(task: note.tasks[0], at: noon, calendar: zone)
        XCTAssertEqual(note.tasks.filter { $0.title == "Clean the car" }.count, 2)
        XCTAssertEqual(note.reopen(task: note.tasks[0], calendar: zone), true)
        XCTAssertEqual(note.body, car)
    }

    func testUntickStillFindsANextTimeLineWrittenByAnOlderBuild() {
        // Builds up to 424 wrote it right under the ticked line.
        var note = Note(relativePath: "Projects/Car.md", kind: .project,
                        body: "- [x] Clean the car >2026-11-21 @repeat(weekly) @done(2026-11-21 12:00)\n- [ ] Clean the car >2026-11-28 @repeat(weekly)\n  - [ ] Vacuum\n")
        XCTAssertEqual(note.reopen(task: note.tasks[0], calendar: zone), true)
        XCTAssertEqual(note.body, "- [ ] Clean the car >2026-11-21 @repeat(weekly)\n  - [ ] Vacuum\n")
    }

    func testARepeatingTaskOnTheLastLineAndOneWithoutSteps() {
        var last = Note(relativePath: "Inbox.md", kind: .inbox, body: "- [ ] Water >2026-11-21 @repeat(daily)\n  - [ ] Fern")
        last.complete(task: last.tasks[0], at: noon, calendar: zone)
        let lines = last.body.components(separatedBy: "\n")
        XCTAssertEqual(lines.count, 3, last.body)
        XCTAssertTrue(lines[2].hasPrefix("- [ ] Water >2026-11-22"), last.body)
        var plain = Note(relativePath: "Inbox.md", kind: .inbox, body: "- [ ] Water >2026-11-21 @repeat(daily)\n- [ ] Other\n")
        plain.complete(task: plain.tasks[0], at: noon, calendar: zone)
        XCTAssertTrue(plain.body.components(separatedBy: "\n")[1].hasPrefix("- [ ] Water >2026-11-22"), plain.body)
    }

    func testABoxInTheTextPutsTheNextTimeLineAfterTheStepsAndTakesItBack() {
        for text in [car, car.replacingOccurrences(of: "\n", with: "\r\n")] {
            let end = text.contains("\r\n") ? "\r\n" : "\n"
            let ticked = TaskBox.tick(text, at: 3, date: noon, calendar: zone)!.text
            let lines = ticked.components(separatedBy: end)
            XCTAssertTrue(lines[0].hasPrefix("- [x] Clean the car"), ticked)
            XCTAssertEqual(lines[1], "  - [ ] Vacuum")
            XCTAssertEqual(lines[2], "  note under the task")
            XCTAssertTrue(lines[3].hasPrefix("- [ ] Clean the car >2026-11-28"), ticked)
            XCTAssertEqual(lines[4], "- [ ] Other")
            XCTAssertEqual(TaskBox.tick(ticked, at: 3, date: noon, calendar: zone)!.text, text)
        }
    }

    // MARK: FUZZ-2

    func testRemoveThenUndoGivesTheNoteBackAsItWas() {
        let note = Note(relativePath: "Projects/P.md", kind: .project, body: "- [ ] Paint the fence\nbuy brushes first\n  - [ ] Sand it\nlast line\n")
        let removal = note.removingTaskBlock(for: note.tasks[0])!
        XCTAssertEqual(removal.note.body, "buy brushes first\nlast line\n")
        var back = removal.note
        XCTAssertEqual(back.putBack(removal.record), .sameSpot)
        XCTAssertEqual(back.body, note.body)
    }

    // MARK: FUZZ-3

    func testATaskWithTwoDatesKeepsItsDayAndItsWords() {
        let first = TaskParser.parse(line: "- [ ] Book the trip >2027-01-10 or at the latest >2027-02-01")!
        XCTAssertEqual(first.dueDate, DateOnly(year: 2027, month: 2, day: 1))
        XCTAssertEqual(first.serialized, "- [ ] Book the trip >2027-01-10 or at the latest >2027-02-01")
        let again = TaskParser.parse(line: first.serialized)!
        XCTAssertEqual(again.dueDate, first.dueDate)
        XCTAssertEqual(again.serialized, first.serialized)
        // A line build 424 has rewritten already: the day it wrote last is the day it meant.
        XCTAssertEqual(TaskParser.parse(line: "- [ ] Book the trip or at the latest >2027-02-01 >2027-01-10")!.dueDate,
                       DateOnly(year: 2027, month: 1, day: 10))
        // A date that is no day stays among the words.
        let odd = TaskParser.parse(line: "- [ ] Call >2026-13-01")!
        XCTAssertNil(odd.dueDate)
        XCTAssertEqual(odd.serialized, "- [ ] Call >2026-13-01")
    }

    // MARK: FUZZ-4

    func testAMovedTaskKeepsItsOwnMarkInAMerge() {
        let base = "- [ ] Alpha ^taaaaaa\n- [ ] Beta ^tbbbbbb\n- [ ] Delta"
        let theirs = "- [ ] Alpha ^taaaaaa\n- [ ] Beta ^tbbbbbb\n- [ ] Delta ^tdddddd"
        let mine = "- [ ] Beta ^tbbbbbb\n- [ ] Alpha ^taaaaaa\n- [ ] Delta\n- [ ] Gamma"
        guard case .merged(let text) = Material.threeWay(base: base, mine: mine, theirs: theirs) else { return }
        let marks = Dictionary(text.components(separatedBy: "\n").compactMap { line in TaskParser.parse(line: line).map { ($0.title, $0.id ?? "none") } }, uniquingKeysWith: { a, _ in a })
        XCTAssertEqual(marks["Beta"], "tbbbbbb", text)
        XCTAssertEqual(marks["Alpha"], "taaaaaa", text)
        XCTAssertEqual(marks["Gamma"], "none", text)
    }

    func testTasksSwappedInTheEditorKeepTheirOwnMarks() {
        let original = "- [ ] Alpha ^taaaaaa\n- [ ] Beta ^tbbbbbb\n- [ ] Same ^tccccc1\n- [ ] Same ^tccccc2"
        let edited = "- [ ] Beta\n- [ ] New\n- [ ] Alpha\n- [ ] Same\n- [ ] Same"
        XCTAssertEqual(TaskIDMasking.restored(edited, from: original),
                       "- [ ] Beta ^tbbbbbb\n- [ ] New\n- [ ] Alpha ^taaaaaa\n- [ ] Same ^tccccc1\n- [ ] Same ^tccccc2")
        // A changed line still takes the mark of the line it was.
        XCTAssertEqual(TaskIDMasking.restored("- [ ] Alpha\n- [ ] Beta bread", from: "- [ ] Alpha ^taaaaaa\n- [ ] Beta ^tbbbbbb"),
                       "- [ ] Alpha ^taaaaaa\n- [ ] Beta bread ^tbbbbbb")
    }

    /// FUZZ-7: where the clocks go forward at midnight, tomorrow is one day away.
    func testTomorrowIsOneDayAwayWhereTheClocksChangeAtMidnight() {
        for zone in ["Africa/Cairo", "America/Santiago", "Atlantic/Azores", "Europe/Stockholm"] {
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = TimeZone(identifier: zone)!
            var day = DateOnly(year: 2026, month: 1, day: 1)
            for _ in 0..<730 {
                let next = day.adding(days: 1)
                XCTAssertEqual(day.days(until: next, calendar: calendar), 1, "\(zone) \(day)")
                XCTAssertEqual(next.days(until: day, calendar: calendar), -1, "\(zone) \(day)")
                day = next
            }
        }
    }
}
