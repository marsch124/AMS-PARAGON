import XCTest
@testable import ParagonCore

/// Build 393: Back and Forward through screens.
final class ScreenVisitRuleTests: XCTestCase {
    func testScreensCountOnlyWhenNoNoteIsOpenAndNotOnThePhone() {
        XCTAssertTrue(ScreenVisitRule.counts(sectionKey: "Map", previousKey: "Today", noteOpen: false, onPhone: false))
        // Build 394: a note open beside the list no longer stops a screen change from counting.
        XCTAssertTrue(ScreenVisitRule.counts(sectionKey: "Map", previousKey: "Today", noteOpen: true, onPhone: false))
        XCTAssertFalse(ScreenVisitRule.counts(sectionKey: "Map", previousKey: "Today", noteOpen: false, onPhone: true))
        XCTAssertFalse(ScreenVisitRule.counts(sectionKey: "Map", previousKey: "Map", noteOpen: false, onPhone: false))
        XCTAssertFalse(ScreenVisitRule.counts(sectionKey: "Work", previousKey: "Today", noteOpen: false, onPhone: false))
        XCTAssertTrue(ScreenVisitRule.isAMove(toSectionKey: "Today", toNote: nil, nowSectionKey: "Map", nowNote: nil))
        XCTAssertTrue(ScreenVisitRule.isAMove(toSectionKey: "Map", toNote: nil, nowSectionKey: "Map", nowNote: "a.md"))
        XCTAssertFalse(ScreenVisitRule.isAMove(toSectionKey: "Map", toNote: nil, nowSectionKey: "Map", nowNote: nil))
        XCTAssertTrue(ScreenVisitRule.isAMove(toSectionKey: "Map", toNote: "a.md", nowSectionKey: "Today", nowNote: "a.md"))
        XCTAssertFalse(ScreenVisitRule.isAMove(toSectionKey: "Map", toNote: "a.md", nowSectionKey: "Map", nowNote: "a.md"))
    }
}
