import XCTest
@testable import ParagonCore

/// Build 425: found by the random tests.
final class Fix425FuzzTests: XCTestCase {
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
