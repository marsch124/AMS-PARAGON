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
        // After a minute and a half: still never under the message; once it is closed, one line
        // says where Make project is.
        XCTAssertEqual(MakeProjectAfterRename.step(wanted: nil, titleAtOldPlace: "Thought 14.05", messageUp: true, waitedOut: true),
                       .waitForMessage)
        XCTAssertEqual(MakeProjectAfterRename.step(wanted: nil, titleAtOldPlace: "Thought 14.05", messageUp: false, waitedOut: true),
                       .hint)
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

        // Not before a set moment (the brake, or the wait after a sync that failed).
        XCTAssertEqual(QuietSyncAfterChange.plan(due: first, syncRunning: false, timedSyncOn: true, hasAccess: true,
                                                 notBefore: t.addingTimeInterval(60)), .run(at: t.addingTimeInterval(60)))
        XCTAssertEqual(QuietSyncAfterChange.plan(due: first, syncRunning: false, timedSyncOn: true, hasAccess: true,
                                                 notBefore: t.addingTimeInterval(-300)), .run(at: first))
    }

    func testANoteThatWasNotThereCountsWhenItComesWithADate() {
        // A capture into a new note, a new project with a deadline.
        XCTAssertTrue(QuietSyncAfterChange.alarmsDiffer(before: nil, after: note("- [ ] Call Bo >2027-03-10T09:00")))
        XCTAssertTrue(QuietSyncAfterChange.alarmsDiffer(before: nil, after: note("Plans.", due: "2027-04-01")))
        XCTAssertFalse(QuietSyncAfterChange.alarmsDiffer(before: nil, after: note("- [ ] Call Bo some day")))
        // A captured line with a date, added to the Inbox as it stood.
        let inbox = note("- [ ] Buy paint ^t1")
        XCTAssertTrue(QuietSyncAfterChange.alarmsDiffer(before: inbox, after: note("- [ ] Buy paint ^t1\n- [ ] Call Bo >2027-03-10T09:00")))
        XCTAssertFalse(QuietSyncAfterChange.alarmsDiffer(before: inbox, after: note("- [ ] Buy paint ^t1\n- [ ] Call Bo")))
    }

    func testWhatWaitsAfterASyncIsDecidedForEveryWayItEnds() {
        let now = Date(timeIntervalSince1970: 5_000)
        let due = now.addingTimeInterval(-1)
        let gap = now.addingTimeInterval(60)
        func next(_ end: QuietSyncAfterChange.End, due: Date? = due, changes: Int = 3, atStart: Int = 3,
                  used: Bool = false) -> QuietSyncAfterChange.Next {
            QuietSyncAfterChange.next(after: end, due: due, notBefore: nil, changes: changes, changesAtStart: atStart,
                                      followUpUsed: used, now: now)
        }
        // Finished, and it had read the last change: settled.
        XCTAssertNil(next(.finished(changesRead: 3, notedForNextRun: 0)).due)
        // A change made while it ran keeps its own quiet sync.
        XCTAssertEqual(next(.finished(changesRead: 3, notedForNextRun: 0), changes: 4).due, due)
        // It only noted a marked line: one more run shortly, so the reminder is made. Once.
        XCTAssertEqual(next(.finished(changesRead: 3, notedForNextRun: 1)),
                       .init(due: now.addingTimeInterval(3), notBefore: nil, followUpUsed: true))
        XCTAssertEqual(next(.finished(changesRead: 3, notedForNextRun: 1), used: true),
                       .init(due: nil, notBefore: nil, followUpUsed: false))
        // A timed sync with no change waiting plans nothing.
        XCTAssertNil(next(.finished(changesRead: 3, notedForNextRun: 2), due: nil).due)
        // It failed, or was held still: one more try after the gap, then the timed sync.
        for end in [QuietSyncAfterChange.End.failed, .heldTooLong] {
            XCTAssertEqual(next(end), .init(due: due, notBefore: gap, followUpUsed: true))
            XCTAssertEqual(next(end, used: true), .init(due: nil, notBefore: gap, followUpUsed: false))
            // Nothing waited: nothing is started by a failure.
            XCTAssertNil(next(end, due: nil).due)
            // A change made since counts afresh.
            XCTAssertEqual(next(end, changes: 4, used: true), .init(due: due, notBefore: gap, followUpUsed: false))
        }
        // The run that follows a noted line fails: that was the one follow-up, no chain.
        XCTAssertNil(next(.failed, used: true).due)
        // It stopped to ask: not again by itself, except for a change made since.
        XCTAssertEqual(next(.askedFirst), .init(due: nil, notBefore: gap, followUpUsed: false))
        XCTAssertEqual(next(.askedFirst, changes: 4).due, due)
        // Told to stop by iOS: what waited still waits, not at once.
        XCTAssertEqual(next(.toldToStop, used: true), .init(due: due, notBefore: gap, followUpUsed: true))
        // Notes still coming, or the folder has moved: nothing is tried again by itself.
        XCTAssertNil(next(.held).due)
        // Another sync was running: this call changes nothing.
        XCTAssertEqual(next(.notRun, used: true), .init(due: due, notBefore: nil, followUpUsed: true))
    }

    func testTheRemovalsQuietSyncAfterEachEndAndWhatWaitsAfterAHold() {
        let now = Date(timeIntervalSince1970: 5_000)
        let due = now.addingTimeInterval(-1)
        let later = now.addingTimeInterval(12)
        XCTAssertTrue(QuietSyncAfterChange.plansRemovalAgain(after: .finished(changesRead: 0, notedForNextRun: 0), dueAtStart: nil, dueNow: nil))
        // After a failure only for a task removed while it ran.
        XCTAssertFalse(QuietSyncAfterChange.plansRemovalAgain(after: .failed, dueAtStart: due, dueNow: due))
        XCTAssertTrue(QuietSyncAfterChange.plansRemovalAgain(after: .failed, dueAtStart: due, dueNow: later))
        // Told to stop by iOS: whatever waits is planned again.
        XCTAssertTrue(QuietSyncAfterChange.plansRemovalAgain(after: .toldToStop, dueAtStart: due, dueNow: due))
        XCTAssertFalse(QuietSyncAfterChange.plansRemovalAgain(after: .toldToStop, dueAtStart: nil, dueNow: nil))
        XCTAssertFalse(QuietSyncAfterChange.plansRemovalAgain(after: .notRun, dueAtStart: nil, dueNow: later))

        // After a stop by iOS, a restore, a move or a rehearsal: planned again, not at once.
        XCTAssertEqual(QuietSyncAfterChange.notAtOnce(due, now: now), now.addingTimeInterval(60))
        XCTAssertEqual(QuietSyncAfterChange.notAtOnce(now.addingTimeInterval(90), now: now), now.addingTimeInterval(90))
        XCTAssertNil(QuietSyncAfterChange.notAtOnce(nil, now: now))

        // A sync iOS stopped starts once more when the app is in front again.
        XCTAssertTrue(QuietSyncAfterChange.startsOnReturn(oneWasStopped: true, syncRunning: false, hasAccess: true))
        XCTAssertFalse(QuietSyncAfterChange.startsOnReturn(oneWasStopped: false, syncRunning: false, hasAccess: true))
        XCTAssertFalse(QuietSyncAfterChange.startsOnReturn(oneWasStopped: true, syncRunning: true, hasAccess: true))
        XCTAssertFalse(QuietSyncAfterChange.startsOnReturn(oneWasStopped: true, syncRunning: false, hasAccess: false))

        // A failing copy before a quiet sync is said once; before a pressed sync always.
        XCTAssertTrue(QuietSyncAfterChange.saysCopyFailed(quiet: true, saidAlready: false))
        XCTAssertFalse(QuietSyncAfterChange.saysCopyFailed(quiet: true, saidAlready: true))
        XCTAssertTrue(QuietSyncAfterChange.saysCopyFailed(quiet: false, saidAlready: true))
    }

    /// The engine's own count: a line that came with a mark is only noted by the first run
    /// and gets its reminder in the second; a line without a mark gets both in one run.
    func testAMarkedLineIsNotedFirstAndGetsItsReminderInTheNextRun() async throws {
        let vault = try makeTemporaryVault()
        defer { removeVault(vault) }
        let store = InMemoryRemindersStore(lists: ["Reminders"])
        let engine = SyncEngine(vault: vault, store: store, deviceID: "mac")
        engine.goneGrace = 0
        engine.listsWait = 0
        var marked = try vault.createNote(kind: .project, title: "Paint the fence")
        marked.body = "- [ ] Call Bo >2027-03-11 ^tb0b123\n"
        _ = try vault.save(marked)
        var plain = try vault.createNote(kind: .project, title: "Mend the gate")
        plain.body = "- [ ] Buy hinges >2027-03-10\n"
        _ = try vault.save(plain)

        guard case .finished(let first) = try await engine.sync() else { return XCTFail("the first run did not finish") }
        XCTAssertEqual(first.tasksNotedForNextRun, 1, "the marked line is only noted")
        XCTAssertEqual(first.idsAssigned, 1, "the line without a mark gets one")
        XCTAssertEqual(first.remindersCreated, 1, "and its reminder in the same run")

        guard case .finished(let second) = try await engine.sync() else { return XCTFail("the second run did not finish") }
        XCTAssertEqual(second.tasksNotedForNextRun, 0)
        XCTAssertEqual(second.remindersCreated, 1, "the marked line's reminder")
    }

    func testLeavingTakesTimeForARunningSyncAndRunsAtMostTwice() {
        // A sync is running: waited for, whether a change waits or not.
        XCTAssertEqual(QuietSyncAfterChange.leavingStep(syncRunning: true, waits: false, runsDone: 0), .wait)
        // Nothing runs and nothing waits: no time is asked for.
        XCTAssertEqual(QuietSyncAfterChange.leavingStep(syncRunning: false, waits: false, runsDone: 0), .end)
        // A change waits: run; once more when something still waits; then the time goes back.
        XCTAssertEqual(QuietSyncAfterChange.leavingStep(syncRunning: false, waits: true, runsDone: 0), .run)
        XCTAssertEqual(QuietSyncAfterChange.leavingStep(syncRunning: false, waits: true, runsDone: 1), .run)
        XCTAssertEqual(QuietSyncAfterChange.leavingStep(syncRunning: false, waits: true, runsDone: 2), .end)
        // He is back in the app: the usual plan takes over.
        XCTAssertEqual(QuietSyncAfterChange.leavingStep(syncRunning: false, waits: true, runsDone: 0, inFront: true), .end)
    }

    func testTheCopyBeforeAQuietSyncAndTheStopFlagAndTimeAwake() {
        let now = Date(timeIntervalSince1970: 9_000)
        // No copy, an old one, or one dated in the future: the copy is made first.
        XCTAssertTrue(QuietSyncAfterChange.makesCopyFirst(newestWholeCopy: nil, now: now))
        XCTAssertTrue(QuietSyncAfterChange.makesCopyFirst(newestWholeCopy: now.addingTimeInterval(-3_700), now: now))
        XCTAssertTrue(QuietSyncAfterChange.makesCopyFirst(newestWholeCopy: now.addingTimeInterval(50), now: now))
        XCTAssertFalse(QuietSyncAfterChange.makesCopyFirst(newestWholeCopy: now.addingTimeInterval(-600), now: now))

        // "No further" reaches the sync's own rule, and is cleared for the next run.
        let flag = SyncStopFlag()
        XCTAssertNil(SyncRunLimit.stop(readAt: now, now: now, longest: 300, mayGoOn: flag.mayGoOn))
        flag.stop()
        XCTAssertEqual(SyncRunLimit.stop(readAt: now, now: now, longest: 300, mayGoOn: flag.mayGoOn), .toldToStop)
        flag.clear()
        XCTAssertTrue(flag.mayGoOn)

        // Thirty seconds awake count; a slice the device slept through (hours) counts nothing.
        XCTAssertEqual(QuietSyncAfterChange.awake(soFar: 270, sliceSet: 30, sliceTook: 30.2), 300.2, accuracy: 0.001)
        XCTAssertEqual(QuietSyncAfterChange.awake(soFar: 270, sliceSet: 30, sliceTook: 7_200), 270)
    }
}
