import XCTest
@testable import ParagonCore

/// The small points of the second reviewer on release E (25 December 2026), one test each
/// where there is a rule to test. Invented examples only.
final class SmallRepairsTests: XCTestCase {

    func testATagGluedToAMarkWithASpaceInItsBracketsStillClosesTheLine() {
        let today = DateOnly(year: 2026, month: 11, day: 2)
        XCTAssertTrue(PlainDate.isOnlyMarks(" #home@repeat(every week)"))
        XCTAssertTrue(PlainDate.isOnlyMarks(" #home@repeat(every week) !! ~45m."))
        XCTAssertTrue(PlainDate.isOnlyMarks(" #home@repeat(every week)."))
        XCTAssertTrue(PlainDate.isOnlyMarks(" #a@b(c)d"), "still one tag, as before")
        XCTAssertTrue(PlainDate.isOnlyMarks(" #home @repeat(every week) #garden"))
        XCTAssertFalse(PlainDate.isOnlyMarks(" #home@repeat(every week) and more"))
        XCTAssertFalse(PlainDate.isOnlyMarks(" #home@repeat(every week"))
        // A bare weekday is a day only as the last words of the line.
        XCTAssertNotNil(PlainDate.read("Ring the plumber friday #home@repeat(every week)", today: today))
        XCTAssertNil(PlainDate.read("Ring the plumber friday #home@repeat(every week) about the tap", today: today))

        // And the hang (audit finding 56) stays away with the new reading in place.
        let chain = String(repeating: "#a@b(c d)", count: 60) + String(repeating: "#a@", count: 60)
        let started = Date()
        XCTAssertFalse(PlainDate.isOnlyMarks(" " + chain + " x"))
        XCTAssertFalse(PlainDate.isOnlyMarks(" " + String(repeating: "#a@b(", count: 200) + " x"))
        XCTAssertLessThan(Date().timeIntervalSince(started), 2)
    }

    func testTheRehearsalCopyLeavesOutAFileThatIsGoneByItsTurn() throws {
        let vault = try makeTemporaryVault()
        defer { removeVault(vault) }
        let fm = FileManager.default
        try "# Boat\n".write(to: vault.url(for: "Projects/Boat.md"), atomically: true, encoding: .utf8)
        let copy = fm.temporaryDirectory.appendingPathComponent("ams-para-tests-copy-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: copy) }
        // "Projects/Gone.md" was in the list and is not there any more.
        try vault.copyContents(of: ["Projects/Boat.md", "Projects/Gone.md"], to: copy)
        XCTAssertTrue(fm.fileExists(atPath: copy.appendingPathComponent("Projects/Boat.md").path))
        XCTAssertFalse(fm.fileExists(atPath: copy.appendingPathComponent("Projects/Gone.md").path))
    }

    func testAListInANewerFormAsksForANewerParagon() throws {
        XCTAssertFalse(StewardLink.needsNewerParagon(format: nil))
        XCTAssertFalse(StewardLink.needsNewerParagon(format: EventBridge.format))
        XCTAssertTrue(StewardLink.needsNewerParagon(format: EventBridge.format + 1))
        // The number is read even from a list this build cannot read as a whole.
        let newer = Data(#"{"format": 7, "written": 12, "events": "other"}"#.utf8)
        XCTAssertNil(EventBridge.decode(EventBridge.EventList.self, from: newer))
        XCTAssertEqual(EventBridge.decode(EventBridge.FormatOnly.self, from: newer)?.format, 7)
    }
}
