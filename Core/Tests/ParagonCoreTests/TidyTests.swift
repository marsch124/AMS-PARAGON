import XCTest
@testable import ParagonCore

/// Audit findings 51 and 56: the crash guards, the fixed calendar and the unreadable messages.
final class TidyTests: XCTestCase {
    private func goal(_ value: String) -> Int? {
        let note = Note(relativePath: "Areas/Garden.md", kind: .area, text: "---\nweek-hours: \(value)\n---\n# Garden\n")
        return WeeklyTimeGoal.minutes(of: note)
    }

    func testAnEndlessNumberOfHoursIsNoGoal() {
        XCTAssertNil(goal("99999999999999999999"))
        XCTAssertNil(goal("169"))
        XCTAssertEqual(goal("2.5"), 150)
    }

    func testAChainOfMarksDoesNotHangTheDateReading() {
        let today = DateOnly(year: 2026, month: 11, day: 2)
        let chain = String(repeating: "#a", count: 60) + String(repeating: "!", count: 60)
        let started = Date()
        XCTAssertNil(PlainDate.read("Call on friday " + chain + " x", today: today)?.time)
        XCTAssertLessThan(Date().timeIntervalSince(started), 2)
        XCTAssertNotNil(PlainDate.read("Ring the plumber friday #home !! ~45m.", today: today))
    }

    func testADayTheMonthDoesNotHaveIsItsLastDay() {
        XCTAssertEqual(DateOnly("2026-02-31")?.description, "2026-02-28")
        XCTAssertEqual(DateOnly("2028-02-30")?.description, "2028-02-29")
        XCTAssertNil(DateOnly("2026-13-01"))
        XCTAssertNil(DateOnly("999999999999-01-01"))
        // The mark is kept when the line is written again.
        XCTAssertEqual(TaskParser.parse(line: "- [ ] Pay >2026-04-31")?.dueDate?.description, "2026-04-30")
        // Typed words that name no day stay words.
        XCTAssertNil(PlainDate.read("Pay 2026-02-31", today: DateOnly(year: 2026, month: 1, day: 5)))
    }

    func testDaysAreGregorianWhateverTheDeviceIsSetTo() {
        var device = Calendar(identifier: .buddhist)
        device.timeZone = TimeZone(identifier: "Europe/Stockholm")!
        let used = DateOnly.gregorian(from: device)
        XCTAssertEqual(used.identifier, .gregorian)
        XCTAssertEqual(used.timeZone, device.timeZone)
        XCTAssertEqual(DateOnly(Date(timeIntervalSince1970: 1_800_000_000), calendar: used).year, 2027)
    }

    func testAListInANewerFormIsNotRead() {
        var list = EventBridge.EventList(written: Date(), events: [])
        XCTAssertNotNil(StewardLink.readable(list))
        list.format = EventBridge.format + 1
        XCTAssertNil(StewardLink.readable(list))
    }

    func testAnUnreadableMessageIsSetAsideAfterAMonth() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let first = StewardLink.sortUnreadable(["a"], firstSeen: [:], now: now)
        XCTAssertEqual(first.setAside, [])
        XCTAssertEqual(first.firstSeen["a"], now)
        let later = now.addingTimeInterval(StewardLink.unreadableWait)
        let second = StewardLink.sortUnreadable(["a", "b"], firstSeen: first.firstSeen, now: later)
        XCTAssertEqual(second.setAside, ["a"])
        XCTAssertEqual(second.firstSeen, ["b": later])
        // One that has gone is forgotten.
        XCTAssertEqual(StewardLink.sortUnreadable([], firstSeen: second.firstSeen, now: later).firstSeen, [:])
    }

    func testTheRemovedPlaceSaysRemoved() {
        XCTAssertEqual(AllKeys.cards.flatMap(\.lines).first { $0.id == "delete" }?.title, "Remove this note")
    }
}
