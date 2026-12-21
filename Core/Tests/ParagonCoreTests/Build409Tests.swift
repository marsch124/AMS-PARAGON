import XCTest
@testable import ParagonCore

/// Build 409: weekly time goal, Where my time went, the clock on a whole project.
final class Build409Tests: XCTestCase {
    private func note(_ path: String, _ kind: ParaKind, _ front: String = "", body: String = "") -> Note {
        Note(relativePath: path, kind: kind, text: front.isEmpty ? body : "---\n\(front)\n---\n\(body)")
    }

    func testTheWeeklyGoalIsReadWrittenAndWorded() {
        let shed = note("Projects/Garden shed.md", .project, "title: Garden shed")
        XCTAssertNil(WeeklyTimeGoal.minutes(of: shed))
        let five = WeeklyTimeGoal.setting(300, on: shed)
        XCTAssertEqual(five.frontmatter.string("week-hours"), "5")
        XCTAssertEqual(WeeklyTimeGoal.minutes(of: five), 300)
        let half = WeeklyTimeGoal.setting(150, on: shed)
        XCTAssertEqual(half.frontmatter.string("week-hours"), "2.5")
        XCTAssertEqual(WeeklyTimeGoal.minutes(of: note("P.md", .project, "week-hours: 2,5 h")), 150)
        XCTAssertNil(WeeklyTimeGoal.minutes(of: note("P.md", .project, "week-hours: lots")))
        XCTAssertNil(WeeklyTimeGoal.minutes(of: note("P.md", .project, "week-hours: 0")))
        XCTAssertNil(WeeklyTimeGoal.setting(nil, on: five).frontmatter.string("week-hours"))
        XCTAssertEqual(WeeklyTimeGoal.progress(spent: 130, goal: 300), "2 h 10 min of 5 h this week")
        XCTAssertEqual(WeeklyTimeGoal.perWeek(300), "5 h a week")
        XCTAssertEqual(WeeklyTimeGoal.share(spent: 400, goal: 300), 1)
    }

    func testWhereMyTimeWentIsPerTopAreaWithTheRestOutside() {
        let notes = [
            note("Areas/Home.md", .area, "title: Home"),
            note("Areas/Garden.md", .area, "title: Garden\nparent: Home"),
            note("Areas/Work.md", .area, "title: Work\nweek-hours: 10"),
            note("Projects/Garden shed.md", .project, "title: Garden shed\narea: Garden\nweek-hours: 5"),
            note("Projects/Boat.md", .project, "title: Boat"),
            note("Calendar/20261214.md", .daily, body: "# Day\n\n## Worked\n\n"
                 + "- 08:00-09:00 Paint \u{B7} [[Garden shed]]\n"
                 + "- 09:00-09:30 Mail \u{B7} [[Work]]\n"
                 + "- 10:00-10:45 Sand \u{B7} [[Boat]]\n"
                 + "- 11:00-11:15 Plain line\n"),
        ]
        let index = NoteIndex(notes: notes)
        let week = WeekRef(containing: DateOnly(year: 2026, month: 12, day: 14))
        let went = WhereTimeWent(spent: TimeSpent(index: index), index: index, week: week, workedMinutes: 150)
        // Garden sits under Home, so only Home and Work are top areas.
        XCTAssertEqual(went.areas.map(\.title), ["Home", "Work"])
        XCTAssertEqual(went.areas.map(\.minutes), [60, 30])
        XCTAssertEqual(went.outside, 60, "Boat (no area) and the plain line")
        // Furthest behind first: Work 30 of 600 (5 %), then Garden shed 60 of 300 (20 %).
        XCTAssertEqual(went.goals.map(\.title), ["Work", "Garden shed"])
    }

    func testAClockOnAWholeProjectHasNoTaskToTick() {
        let whole = FocusSession.onNote(path: "Projects/Garden shed.md", title: "Garden shed", startedAt: Date())
        XCTAssertFalse(whole.hasTask)
        let task = FocusSession(notePath: "Projects/Garden shed.md", taskTitle: "Paint", title: "Paint",
                                plannedMinutes: nil, startedAt: Date())
        XCTAssertTrue(task.hasTask)
        // A clock saved by build 408 (no wholeNote key) still reads, as a task's clock.
        let data = try! JSONEncoder().encode(task)
        XCTAssertTrue(String(data: data, encoding: .utf8)!.contains("wholeNote") == false)
        XCTAssertTrue(try! JSONDecoder().decode(FocusSession.self, from: data).hasTask)
    }
}
