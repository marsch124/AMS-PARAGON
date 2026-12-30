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
}
