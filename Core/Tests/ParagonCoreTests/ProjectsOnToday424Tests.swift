import XCTest
@testable import ParagonCore

/// Build 424, Projects on Today: the ONE count, the stalled rule, Today's order of projects, and
/// the once-only rule of Today's lists. Every name is invented.
final class ProjectsOnToday424Tests: XCTestCase {
    private let today = DateOnly(year: 2026, month: 12, day: 29)

    private func project(_ title: String, created: String = "2026-12-01", due: String? = nil,
                         status: String? = nil, order: Int? = nil, _ body: String) -> Note {
        var head = "---\ntitle: \(title)\ntype: project\ncreated: \(created)\n"
        if let due { head += "due: \(due)\n" }
        if let status { head += "status: \(status)\n" }
        if let order { head += "order: \(order)\n" }
        return Note(relativePath: "Projects/\(title).md", kind: .project, text: head + "---\n# \(title)\n\n" + body)
    }

    // MARK: The ONE count

    func testTheCountTakesTopLevelTasksAndLeavesFourKindsOut() {
        let note = project("Boat", """
            - [x] Buy the rope @done(2026-12-20 09:00)
            - [ ] Paint the hull
                - [ ] Sand it first
                - [x] Tape the windows
            - [ ] Check the engine
            - [-] Sell the old sail
            - [ ] Air the cabin @repeat(weekly) >2026-12-30
            - [x] Air the cabin @repeat(weekly) @done(2026-12-23 08:00)
            - [ ] Sail to Gotland #someday
            - [ ] In the water >2027-05-01 #milestone
            - [>] Order the new sail
            """)
        let count = note.taskCount
        XCTAssertEqual(count.total, 4, "in: the bought rope, the hull, the engine, the ordered sail")
        XCTAssertEqual(count.done, 1)
        XCTAssertEqual(count.open, 3)
        XCTAssertEqual(count.ofText, "1 of 4")
        XCTAssertEqual(TaskCount.openText(count.open), "3 open")
        // Every screen's figure comes from it.
        XCTAssertEqual(note.progress.done, 1)
        XCTAssertEqual(note.progress.total, 4)
        let index = NoteIndex(notes: [note])
        let line = ProjectLine(note: note, index: index, today: today)
        XCTAssertEqual([line.done, line.total, line.openCount], [1, 4, 3])
        XCTAssertEqual(ChainProject(note: note).openTaskCount, 3)
        XCTAssertEqual(index.health(of: note, today: today, config: VaultConfig()).openTaskCount, 3)
        XCTAssertEqual(line.weekly.total, 1, "the weekly bars count the same lines: not the repeating one")
    }

    // MARK: Stalled

    func testStalledIsFourteenDaysWithNoTaskFinished() {
        let quiet = project("Fence", "- [x] Buy the paint @done(2026-12-13 10:00)\n- [ ] Sand the old paint\n")
        XCTAssertEqual(Stalled.days(of: quiet, today: today), 16)
        XCTAssertEqual(Stalled.text(days: 16), "Stalled 16 days")
        let justIn = project("Fence", "- [x] Buy the paint @done(2026-12-16 10:00)\n- [ ] Sand the old paint\n")
        XCTAssertNil(Stalled.days(of: justIn, today: today), "13 days: not yet")
        let onTheDay = project("Fence", "- [x] Buy the paint @done(2026-12-15 10:00)\n- [ ] Sand the old paint\n")
        XCTAssertEqual(Stalled.days(of: onTheDay, today: today), 14)
        // A ticked step is work too; a stamp in the future is not believed.
        let step = project("Fence", created: "2026-11-01",
                           "- [ ] Sand\n    - [x] One side @done(2026-12-27 10:00)\n- [x] Later @done(2027-01-05 10:00)\n")
        XCTAssertNil(Stalled.days(of: step, today: today))
    }

    func testStalledCountsFromTheCreatedDayWhenNothingWasEverTicked() {
        XCTAssertEqual(Stalled.days(of: project("Shed", created: "2026-12-09", "- [ ] Draw it\n"), today: today), 20)
        XCTAssertNil(Stalled.days(of: project("Shed", created: "2026-12-20", "- [ ] Draw it\n"), today: today))
        let noDay = Note(relativePath: "Projects/Shed.md", kind: .project,
                         text: "---\ntitle: Shed\ntype: project\n---\n- [ ] Draw it\n")
        XCTAssertNil(Stalled.days(of: noDay, today: today), "no created day: never guessed")
        let noStamp = project("Shed", created: "2026-11-01", "- [x] Draw it\n- [ ] Buy the wood\n")
        XCTAssertNil(Stalled.days(of: noStamp, today: today), "ticked without a day: the file cannot say since when")
    }

    func testOnHoldEndedAndWaitingOnlyAreNeverStalled() {
        let old = "- [x] Start @done(2026-11-01 10:00)\n- [ ] Go on\n"
        XCTAssertNotNil(Stalled.days(of: project("A", old), today: today))
        XCTAssertNil(Stalled.days(of: project("A", status: "on-hold", old), today: today))
        XCTAssertNil(Stalled.days(of: project("A", status: "done", old), today: today))
        let waits = project("A", "- [x] Ask @done(2026-11-01 10:00)\n- [ ] Waiting for Anna: the quote #waiting\n")
        XCTAssertNil(Stalled.days(of: waits, today: today), "every open line is in somebody else's hands")
        let index = NoteIndex(notes: [waits])
        XCTAssertNil(ProjectLine(note: waits, index: index, today: today).stalledDays)
        // The setting may move the 14.
        XCTAssertNil(Stalled.days(of: project("A", old), today: today, after: 90))
    }

    func testStalledJoinsNeedsALookAndTheReviewSaysItInTheSameWords() {
        let note = project("Fence", "- [x] Buy the paint @done(2026-12-13 10:00)\n- [ ] Sand the old paint\n")
        let index = NoteIndex(notes: [note])
        let line = ProjectLine(note: note, index: index, today: today)
        XCTAssertEqual(line.stalledDays, 16)
        XCTAssertTrue(line.needsALook)
        XCTAssertFalse(line.isLate, "stalled is not late")
        XCTAssertEqual(BoardColumn.column(of: line), .needsALook)
        let health = index.health(of: note, today: today, config: VaultConfig())
        XCTAssertTrue(health.flags.contains(.stalled))
        XCTAssertFalse(health.flags.contains(.stale), "a project is stalled, never \"No changes recently\"")
        XCTAssertEqual(health.words(for: .stalled), "Stalled 16 days")
    }

    // MARK: The order on Today

    func testTodayListsRunningProjectsLateThenStalledThenFewestDaysLeft() {
        let fresh = "- [x] Start @done(2026-12-28 10:00)\n- [ ] Go on\n"
        let stale = "- [x] Start @done(2026-12-01 10:00)\n- [ ] Go on\n"
        let notes = [
            project("No deadline", order: 10, fresh),
            project("In forty days", due: "2027-02-07", order: 20, fresh),
            project("Stalled", order: 30, stale),
            project("In nine days", due: "2027-01-07", order: 40, fresh),
            project("Late task", order: 50, "- [x] Start @done(2026-12-28 10:00)\n- [ ] Call >2026-12-27\n"),
            project("Late deadline", due: "2026-12-25", order: 60, fresh),
            project("Stalled, soon", due: "2027-01-02", order: 70, stale),
            project("On hold", due: "2026-12-30", status: "on-hold", order: 80, fresh),
            project("Done", due: "2026-12-30", status: "done", order: 90, fresh),
            project("No deadline either", order: 100, fresh),
        ]
        let rows = NoteIndex(notes: notes).todayProjects(today: today)
        XCTAssertEqual(rows.map(\.note.title),
                       ["Late deadline", "Late task", "Stalled, soon", "Stalled",
                        "In nine days", "In forty days", "No deadline", "No deadline either"])
        XCTAssertEqual(TodayProjects.shown(rows, showingAll: false).count, 5)
        XCTAssertEqual(TodayProjects.shown(rows, showingAll: true).count, 8)
        XCTAssertEqual(TodayProjects.showAllText(count: rows.count), "Show all 8")
        XCTAssertNil(TodayProjects.showAllText(count: 5), "five fit: no button")
        XCTAssertTrue(NoteIndex(notes: []).todayProjects(today: today).isEmpty)
        XCTAssertEqual(rows.first { $0.note.title == "In nine days" }?.daysLeft, 9)
        XCTAssertEqual(ProjectLine.deadlineText(DateOnly(year: 2027, month: 1, day: 7), today: today), "Deadline in 9 days")
        XCTAssertEqual(ProjectLine.deadlineText(DateOnly(year: 2027, month: 1, day: 7), today: today, withDay: true),
                       "Deadline in 9 days \u{00B7} 2027-01-07")
    }

    // MARK: The once-only rule

    func testATaskStandsInOneListOfTodayOnly() {
        let daily = Note(relativePath: "Calendar/20261229.md", kind: .daily, text: """
            # 2026-12-29
            - [ ] Plain line
            - [ ] Due today >2026-12-29
            """)
        let boat = project("Boat", order: 10, "- [ ] Call the insurer >2026-12-27\n- [ ] Second, also late >2026-12-26\n")
        let fence = project("Fence", order: 20, "- [ ] !! Sand the old paint\n")
        let party = project("Party", order: 30, "- [ ] Book the hall >2026-12-29\n")
        let index = NoteIndex(notes: [daily, boat, fence, party])
        let rows = index.todayProjects(today: today)

        let lists = TodayTasks(index: index, today: today, projects: rows)
        let all = lists.allLists.flatMap { $0 }
        XCTAssertEqual(Set(all.map(\.id)).count, all.count, "no task twice")
        XCTAssertEqual(lists.projectNext.map(\.task.title), ["Call the insurer", "!! Sand the old paint", "Book the hall"].map {
            $0.replacingOccurrences(of: "!! ", with: "")
        })
        XCTAssertEqual(lists.overdue.map(\.task.title), ["Second, also late"], "the next task is under its project, not here again")
        XCTAssertEqual(lists.dueToday.map(\.task.title), ["Due today"])
        XCTAssertTrue(lists.important.isEmpty, "the important one is its project's next task")
        // The number at Today: every task that is for today, wherever it stands.
        XCTAssertEqual(lists.count, 5)
        XCTAssertEqual(index.sidebarCounts(today: today, config: VaultConfig()).today, 5)

        // A project whose row is not drawn keeps its dated next task in Overdue; the number stays.
        let fewer = TodayTasks(index: index, today: today, projects: Array(rows.dropFirst()))
        XCTAssertEqual(fewer.overdue.map(\.task.title), ["Second, also late", "Call the insurer"])
        XCTAssertEqual(fewer.count, 5)
        let none = TodayTasks(index: index, today: today)
        XCTAssertEqual(none.count, 5)
        XCTAssertEqual(none.important.map(\.task.title), ["Sand the old paint"])
    }
}
