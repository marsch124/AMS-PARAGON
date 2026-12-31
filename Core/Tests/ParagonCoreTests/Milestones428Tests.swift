import XCTest
@testable import ParagonCore

/// Build 428, Milestones: one test per rule.
final class Milestones428Tests: XCTestCase {
    private let today = DateOnly("2026-12-31")!
    private func day(_ s: String) -> DateOnly { DateOnly(s)! }
    private func note(_ body: String) -> Note {
        Note(relativePath: "Projects/Boat.md", kind: .project, text: "---\ntitle: Boat\ntype: project\n---\n# Boat\n\n## Tasks\n- [ ] Sand the hull\n" + body)
    }

    /// Written as a dated task with the tag under its own heading; in no count, never next.
    func testAMilestoneIsADatedLineOutsideTheCountAndNext() throws {
        var n = note("")
        n.addMilestone(named: "  Hull #milestone ready\n", on: day("2027-01-09"))
        n.addMilestone(named: "Launch", on: day("2027-02-01"))
        XCTAssertTrue(n.text.contains("## Milestones\n- [ ] Hull ready #milestone"), n.text)
        let all = Milestones.list(in: n.tasks)
        XCTAssertEqual(all.map(Milestones.name), ["Hull ready", "Launch"])
        XCTAssertEqual(all.first?.dueDate, day("2027-01-09"))
        XCTAssertEqual(n.taskCount, TaskCount(done: 0, total: 1))
        XCTAssertEqual(n.nextThing?.title, "Sand the hull")
        XCTAssertEqual(Milestones.tasksWithout(n.tasks).map(\.title), ["Sand the hull"])
    }

    /// It rings: 09:00 on its day, as every task with a day and no time.
    func testAMilestoneHasAnAlarm() {
        var n = note("")
        let task = n.addMilestone(named: "Launch", on: day("2027-02-01"))
        XCTAssertNotEqual(Alarms.shown(for: task, alarms: nil, now: Date(timeIntervalSince1970: 1_798_700_000)), .nothing)
    }

    /// A change keeps the rest of the line, also when the name says a day; a line gone is said.
    func testAChangeKeepsTheRestOfTheLine() throws {
        var n = note("\n## Milestones\n- [ ] Hull ready #milestone @who(Anna) ^t3fa2c1\n  - [ ] Paint\n")
        let task = try XCTUnwrap(Milestones.list(in: n.tasks).first)
        XCTAssertEqual(Milestones.timeText(task, today: today), "no day yet")
        XCTAssertTrue(Milestones.tasksWithout(n.tasks).contains { $0.isMilestone }, "its step would hang under nothing")
        XCTAssertTrue(n.changeMilestone(task, name: "Hull painted", day: day("2027-01-05")))
        let changed = try XCTUnwrap(Milestones.list(in: n.tasks).first)
        XCTAssertEqual(changed.title, "Hull painted #milestone")
        XCTAssertEqual(changed.id, "t3fa2c1")
        XCTAssertEqual(changed.who, "Anna")
        XCTAssertEqual(changed.dueDate, day("2027-01-05"))
        XCTAssertEqual(n.tasks.filter(\.isSubtask).count, 1)
        // A day in the name does not beat the day picked; what another device changed stays.
        XCTAssertTrue(n.changeMilestone(changed, name: "Ferry >2027-03-01", day: changed.dueDate))
        let ferry = try XCTUnwrap(Milestones.list(in: n.tasks).first)
        XCTAssertEqual([ferry.title, ferry.dueDate?.description], ["Ferry #milestone", "2027-01-05"])
        XCTAssertTrue(n.changeMilestone(changed, name: Milestones.name(of: changed), day: day("2027-01-20")))
        let both = try XCTUnwrap(Milestones.list(in: n.tasks).first)
        XCTAssertEqual([both.title, both.dueDate?.description], ["Ferry #milestone", "2027-01-20"])
        XCTAssertEqual(Milestones.withoutTag("Hull #Milestone, #milestones"), "Hull #Milestone, #milestones".replacingOccurrences(of: "#Milestone,", with: ","))
        n.removeTaskBlock(for: both)
        XCTAssertFalse(n.changeMilestone(changed, name: "x", day: nil))
    }

    func testTheWordsBesideAMilestone() throws {
        var n = note("")
        let late = n.addMilestone(named: "A", on: day("2026-12-28"))
        let now = n.addMilestone(named: "B", on: today)
        XCTAssertEqual(Milestones.timeText(late, today: today), "3 days over")
        XCTAssertTrue(Milestones.isLate(late, today: today))
        XCTAssertEqual(Milestones.timeText(now, today: today), "today")
        XCTAssertFalse(Milestones.isLate(now, today: today))
        n.complete(task: late, at: try XCTUnwrap(today.date()))
        let done = try XCTUnwrap(Milestones.list(in: n.tasks).first)
        XCTAssertEqual(Milestones.timeText(done, today: today), "reached 2026-12-31")
        XCTAssertFalse(Milestones.isLate(done, today: today))
    }

    /// Start to deadline; a day outside makes the line longer; no deadline, one day, 30 of them.
    func testTheLineOfTime() throws {
        var n = note("")
        XCTAssertNil(Milestones.line(tasks: n.tasks, created: day("2026-12-01"), deadline: day("2027-01-30"), today: today))
        n.addMilestone(named: "Half", on: day("2026-12-31"))
        let line = try XCTUnwrap(Milestones.line(tasks: n.tasks, created: day("2026-12-01"), deadline: day("2027-01-30"), today: today))
        XCTAssertEqual(line.points.map(\.at), [0.5])
        XCTAssertEqual(line.today, 0.5)
        XCTAssertEqual(line.deadline, 1)
        XCTAssertNil(Milestones.line(tasks: n.tasks, created: today, deadline: nil, today: today), "all on one day")
        XCTAssertNil(Milestones.afterDeadlineText(n.tasks, deadline: day("2027-01-30")))
        n.addMilestone(named: "Late one", on: day("2027-03-01"))
        n.addMilestone(named: "Early one", on: day("2026-11-01"))
        let long = try XCTUnwrap(Milestones.line(tasks: n.tasks, created: day("2026-12-01"), deadline: day("2027-01-30"), today: today))
        XCTAssertEqual([long.start, long.end], [day("2026-11-01"), day("2027-03-01")])
        XCTAssertTrue(long.points.allSatisfy { (0...1).contains($0.at) })
        XCTAssertEqual(Milestones.afterDeadlineText(n.tasks, deadline: day("2027-01-30")), "1 milestone is after the deadline.")
        XCTAssertNotNil(Milestones.line(tasks: n.tasks, created: nil, deadline: nil, today: today))
    }

    func testThirtyMilestonesShowTheNextOnes() {
        var n = note("")
        for i in 0..<30 { n.addMilestone(named: "M\(i)", on: today.adding(days: i - 5)) }
        for task in Milestones.list(in: n.tasks).prefix(5) { n.complete(task: task) }
        let all = Milestones.list(in: n.tasks)
        XCTAssertEqual(Milestones.shown(all).map(Milestones.name), (3..<11).map { "M\($0)" }, "the two reached last, the six next")
        for task in all.dropFirst(5).prefix(24) { n.complete(task: task) }
        XCTAssertEqual(Milestones.shown(Milestones.list(in: n.tasks)).count, 8)
        XCTAssertEqual(Milestones.shown(Array(all.prefix(8))).count, 8)
    }
}
