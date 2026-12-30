import XCTest
@testable import ParagonCore

/// Build 425, the "life" round: what the app does by the clock. Invented values only.
final class Fix425LifeTests: XCTestCase {
    // MARK: LIFE-4

    func testTimeBlocksGoesOnToTheNewDayOnlyWhenItStoodOnTheOldToday() {
        let old = DateOnly(year: 2027, month: 3, day: 9)
        let new = DateOnly(year: 2027, month: 3, day: 10)
        // It stood on today: after midnight it shows the new today.
        XCTAssertEqual(DayTurn.plannerDay(shown: old, was: old, today: new), new)
        // He had chosen another day (next week, or last Friday): it stays.
        let chosen = DateOnly(year: 2027, month: 3, day: 16)
        XCTAssertEqual(DayTurn.plannerDay(shown: chosen, was: old, today: new), chosen)
        let earlier = DateOnly(year: 2027, month: 3, day: 5)
        XCTAssertEqual(DayTurn.plannerDay(shown: earlier, was: old, today: new), earlier)
        // A Mac that slept over several days: still from the old today to the new one.
        let later = DateOnly(year: 2027, month: 3, day: 13)
        XCTAssertEqual(DayTurn.plannerDay(shown: old, was: old, today: later), later)
    }

    // MARK: LIFE-3

    func testTheDaysBackupStartsOnceAfterTheDayTurnedAndNeverDuringASync() {
        XCTAssertTrue(DayTurn.startsDailyJobs(waiting: true, folderOpen: true, syncRunning: false))
        // A sync is running, or no folder is open: it keeps waiting for the next look.
        XCTAssertFalse(DayTurn.startsDailyJobs(waiting: true, folderOpen: true, syncRunning: true))
        XCTAssertFalse(DayTurn.startsDailyJobs(waiting: true, folderOpen: false, syncRunning: false))
        // The same day: nothing to start.
        XCTAssertFalse(DayTurn.startsDailyJobs(waiting: false, folderOpen: true, syncRunning: false))
    }

    // MARK: LIFE-6

    func testMakeProjectAfterARecordingStopsOnlyForTheRenamesOwnFailure() {
        // Nothing on screen: the page opens, renamed or not.
        XCTAssertEqual(MakeProjectAfterRename.step(wanted: "Garden shed", titleAtOldPlace: nil, messageUp: false), .open)
        XCTAssertEqual(MakeProjectAfterRename.step(wanted: nil, titleAtOldPlace: "Thought 14.05", messageUp: false), .open)
        // The new title was taken: the note still has its old one and the message says why.
        XCTAssertEqual(MakeProjectAfterRename.step(wanted: "Garden shed", titleAtOldPlace: "Thought 14.05", messageUp: true),
                       .stopRenameFailed)
        // Another message (a backup that failed) while no rename was asked for, or the rename
        // worked, or the title was the note's own already: the page waits for it to be closed.
        XCTAssertEqual(MakeProjectAfterRename.step(wanted: nil, titleAtOldPlace: "Thought 14.05", messageUp: true), .waitForMessage)
        XCTAssertEqual(MakeProjectAfterRename.step(wanted: "Garden shed", titleAtOldPlace: nil, messageUp: true), .waitForMessage)
        XCTAssertEqual(MakeProjectAfterRename.step(wanted: "Garden shed ", titleAtOldPlace: "Garden shed", messageUp: true),
                       .waitForMessage)
    }

    // MARK: LIFE-2

    private func note(_ lines: String, due: String? = nil) -> Note {
        let front = due.map { "---\ndue: \($0)\n---\n" } ?? ""
        return Note(relativePath: "1 Projects/Paint the fence.md", kind: .project, text: front + lines + "\n")
    }

    func testOnlyAChangeAnAlarmGoesByAsksForTheQuietSync() {
        let before = note("- [ ] Buy paint >2027-03-10 ^t1\n- [ ] Sand the posts ^t2")
        XCTAssertEqual(before.tasks.count, 2)
        XCTAssertEqual(before.tasks.first?.dueDate, DateOnly(year: 2027, month: 3, day: 10))
        // Another day, a day for a task that had none, a date taken off, a task ticked off.
        XCTAssertTrue(QuietSyncAfterChange.alarmsDiffer(before: before, after: note("- [ ] Buy paint >2027-03-12 ^t1\n- [ ] Sand the posts ^t2")))
        XCTAssertTrue(QuietSyncAfterChange.alarmsDiffer(before: before, after: note("- [ ] Buy paint >2027-03-10 ^t1\n- [ ] Sand the posts >2027-03-11 ^t2")))
        XCTAssertTrue(QuietSyncAfterChange.alarmsDiffer(before: before, after: note("- [ ] Buy paint ^t1\n- [ ] Sand the posts ^t2")))
        XCTAssertTrue(QuietSyncAfterChange.alarmsDiffer(before: before, after: note("- [x] Buy paint >2027-03-10 ^t1\n- [ ] Sand the posts ^t2")))
        // A time on the same day.
        XCTAssertTrue(QuietSyncAfterChange.alarmsDiffer(before: before, after: note("- [ ] Buy paint >2027-03-10T14:30 ^t1\n- [ ] Sand the posts ^t2")))
        // The project's own deadline.
        XCTAssertTrue(QuietSyncAfterChange.alarmsDiffer(before: before, after: note("- [ ] Buy paint >2027-03-10 ^t1\n- [ ] Sand the posts ^t2", due: "2027-04-01")))
        // Other words, another order, a task without a date ticked off: no alarm goes by those.
        XCTAssertFalse(QuietSyncAfterChange.alarmsDiffer(before: before, after: note("- [ ] Sand all the posts ^t2\n- [ ] Buy paint >2027-03-10 ^t1\n\nA line of notes.")))
        XCTAssertFalse(QuietSyncAfterChange.alarmsDiffer(before: before, after: note("- [ ] Buy paint >2027-03-10 ^t1\n- [x] Sand the posts ^t2")))
    }

    func testTheQuietSyncAfterAChangeKeepsTheGatesOfTheOneAfterARemoval() {
        let t = Date(timeIntervalSince1970: 2_000)
        // Many changes make one sync: each pushes it back; typing waits a minute.
        let first = QuietSyncAfterChange.due(changeAt: t, byTyping: false, plannedFor: nil)
        XCTAssertEqual(first, t.addingTimeInterval(12))
        XCTAssertEqual(QuietSyncAfterChange.due(changeAt: t.addingTimeInterval(4), byTyping: false, plannedFor: first), t.addingTimeInterval(16))
        XCTAssertEqual(QuietSyncAfterChange.due(changeAt: t, byTyping: true, plannedFor: first), t.addingTimeInterval(60))
        // The folder opened: half a minute on, and never earlier than a change planned.
        XCTAssertEqual(QuietSyncAfterChange.due(openedAt: t, plannedFor: nil), t.addingTimeInterval(30))
        XCTAssertEqual(QuietSyncAfterChange.due(openedAt: t, plannedFor: t.addingTimeInterval(60)), t.addingTimeInterval(60))

        XCTAssertEqual(QuietSyncAfterChange.plan(due: first, syncRunning: false, timedSyncOn: true, hasAccess: true), .run(at: first))
        // Never while a sync runs: once after it.
        XCTAssertEqual(QuietSyncAfterChange.plan(due: first, syncRunning: true, timedSyncOn: true, hasAccess: true), .afterRunningSync)
        // The timed sync is off, or Reminders access is missing: nothing, running or not.
        XCTAssertEqual(QuietSyncAfterChange.plan(due: first, syncRunning: false, timedSyncOn: false, hasAccess: true), .none)
        XCTAssertEqual(QuietSyncAfterChange.plan(due: first, syncRunning: true, timedSyncOn: true, hasAccess: false), .none)
        XCTAssertEqual(QuietSyncAfterChange.plan(due: nil, syncRunning: false, timedSyncOn: true, hasAccess: true), .none)

        // The brake: never sooner than a minute after the last of these syncs started.
        XCTAssertEqual(QuietSyncAfterChange.plan(due: first, syncRunning: false, timedSyncOn: true, hasAccess: true,
                                                 lastStarted: t), .run(at: t.addingTimeInterval(60)))
        XCTAssertEqual(QuietSyncAfterChange.plan(due: first, syncRunning: false, timedSyncOn: true, hasAccess: true,
                                                 lastStarted: t.addingTimeInterval(-300)), .run(at: first))

        // A sync that read the notes after the last change settles it; a change made while
        // it ran keeps its own.
        XCTAssertNil(QuietSyncAfterChange.stillDue(first, changes: 3, changesWhenSyncRead: 3))
        XCTAssertEqual(QuietSyncAfterChange.stillDue(first, changes: 4, changesWhenSyncRead: 3), first)
    }
}
