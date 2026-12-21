import XCTest
@testable import ParagonCore

/// Build 410: Where my time went from one count, this week against last, the clock following a rename.
final class Build410Tests: XCTestCase {
    private func note(_ path: String, _ kind: ParaKind, _ front: String = "", body: String = "") -> Note {
        Note(relativePath: path, kind: kind, text: front.isEmpty ? body : "---\n\(front)\n---\n\(body)")
    }

    private func day(_ file: String, _ lines: String) -> Note {
        note("Calendar/\(file).md", .daily, body: "# Day\n\n## Worked\n\n" + lines)
    }

    func testAreasAndOutsideAddUpAndKnowLastWeek() {
        let notes = [
            note("Areas/Home.md", .area, "title: Home"),
            note("Areas/Work.md", .area, "title: Work"),
            // A goal in Work, and the project in Home: two top areas above one project.
            note("Goals/Promotion.md", .goal, "title: Promotion\narea: Work"),
            note("Projects/Desk.md", .project, "title: Desk\narea: Home\ngoal: Promotion"),
            // Last week (Monday 7 Dec): 2 h on Work, 30 min on nothing.
            day("20261207", "- 08:00-10:00 Mail \u{B7} [[Work]]\n- 10:00-10:30 Plain line\n"),
            // This week (Monday 14 Dec): 1 h on Desk, 15 min on nothing.
            day("20261214", "- 08:00-09:00 Saw \u{B7} [[Desk]]\n- 11:00-11:15 Plain line\n"),
        ]
        let index = NoteIndex(notes: notes)
        let spent = TimeSpent(index: index)
        let week = WeekRef(containing: DateOnly(year: 2026, month: 12, day: 14))
        XCTAssertEqual(spent.weekMinutes(week), 75)
        let went = WhereTimeWent(spent: spent, index: index, week: week)
        // Desk's hour goes to ONE top area, so the rows add up to the week's whole.
        XCTAssertEqual(went.areas.map(\.minutes).reduce(0, +) + went.outside, 75)
        XCTAssertEqual(went.outside, 15)
        XCTAssertEqual(went.total, 75, "the timer line's figure is the same count")
        XCTAssertEqual(went.outsideLastWeek, 30)
        // Work had no time this week but 2 h last week: it stays, with its arrow pointing down.
        let work = went.areas.first { $0.title == "Work" }
        XCTAssertEqual(work?.minutes, 0)
        XCTAssertEqual(work?.lastWeek, 120)
        XCTAssertEqual(WhereTimeWent.Change(now: 0, before: 120), .less)
        XCTAssertEqual(WhereTimeWent.Change(now: 60, before: 0), .more)
        XCTAssertEqual(WhereTimeWent.Change(now: 30, before: 30), .same)
        XCTAssertEqual(WhereTimeWent.lastWeekWords(120), "last week 2 h")
        XCTAssertEqual(WhereTimeWent.lastWeekWords(0), "none last week")
        XCTAssertEqual(WhereTimeWent.lastWeekWords(45, shownIsThisWeek: false), "the week before 45 min")
    }

    func testAClockOnAWholeProjectFollowsARename() {
        let session = FocusSession.onNote(path: "Projects/Shed.md", title: "Shed", startedAt: Date())
        let renamed = note("Projects/Garden shed.md", .project, "title: Garden shed\nformer-paths:\n  - Projects/Shed.md")
        let moved = session.following(NoteIndex(notes: [renamed]))
        XCTAssertEqual(moved?.notePath, "Projects/Garden shed.md")
        XCTAssertEqual(moved?.title, "Garden shed")
        // Nothing changed: nothing to do. A task's clock keeps the task's words.
        XCTAssertNil(moved?.following(NoteIndex(notes: [renamed])))
        let task = FocusSession(notePath: "Projects/Shed.md", taskTitle: "Paint", title: "Paint",
                                plannedMinutes: nil, startedAt: Date())
        XCTAssertNil(task.following(NoteIndex(notes: [renamed])))
    }
}
