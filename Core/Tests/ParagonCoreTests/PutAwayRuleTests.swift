import XCTest
@testable import ParagonCore

/// Build 393: the page Where did it go?
final class PutAwayRuleTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func moment(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    func testRowsAreNewestFirstAtMostTwentyWithTheirWords() {
        let now = moment(8, 16)
        let done = PutAwayEntry(when: moment(8, 14, 20), kind: .done, title: "Book the ferry", notePath: "Projects/Car.md", noteTitle: "Car")
        let someday = PutAwayEntry(when: moment(7, 9), kind: .someday, title: "Wax the roof", notePath: "Projects/Car.md", noteTitle: "Car")
        let archived = PutAwayEntry(when: moment(7, 8), kind: .archived, title: "Old garage", notePath: "Archive/Old garage.md", noteTitle: "Old garage")
        let deleted = PutAwayEntry(when: moment(5, 8), kind: .deleted, title: "Scrap", notePath: "Resources/Scrap.md", noteTitle: "Scrap")
        let rows = PutAwayRule.rows([deleted, done, archived, someday], now: now, calendar: calendar) { $0.kind != .deleted }
        XCTAssertEqual(rows.map(\.line), ["Done \u{00B7} today 14:20 \u{00B7} in Car", "Someday \u{00B7} yesterday \u{00B7} in Car",
                                          "Archived \u{00B7} yesterday", "Deleted \u{00B7} Saturday \u{00B7} kept 30 days"])
        XCTAssertEqual(rows.map(\.canPutBack), [true, true, true, false])

        var log: [PutAwayEntry] = []
        for n in 0..<60 {
            log = PutAwayRule.remembering(PutAwayEntry(when: moment(1, 8, n), kind: .done, title: "T\(n)", notePath: "a", noteTitle: "a"), in: log)
        }
        XCTAssertEqual(log.count, 50)
        XCTAssertEqual(PutAwayRule.rows(log, now: now, calendar: calendar) { _ in true }.count, 20)
    }
}
