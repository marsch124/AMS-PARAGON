import XCTest
@testable import ParagonCore

/// Build 393: the Jump field.
final class JumpRuleTests: XCTestCase {
    private func note(_ title: String, _ kind: String = "Project") -> JumpRule.Target {
        JumpRule.Target(id: "Projects/\(title).md", title: title, kindWord: kind, isScreen: false)
    }

    private func screen(_ title: String) -> JumpRule.Target {
        JumpRule.Target(id: "screen:\(title)", title: title, kindWord: "Screen", isScreen: true)
    }

    func testJumpRanksAndLimits() {
        let screens = ["Today", "Inbox", "Map"].map(screen)
        let notes = [note("Tomato garden", "Area"), note("Car"), note("Sell the old boat"), note("Boat")]
        let recent = (1...7).map { note("Recent \($0)") }

        // Nothing typed: the five notes opened last.
        XCTAssertEqual(JumpRule.targets(typed: "  ", screens: screens, notes: notes, recent: recent).map(\.title),
                       ["Recent 1", "Recent 2", "Recent 3", "Recent 4", "Recent 5"])
        // A screen stands before a note when both begin with the word.
        XCTAssertEqual(JumpRule.targets(typed: "TO", screens: screens, notes: notes, recent: []).map(\.title),
                       ["Today", "Tomato garden"])
        // Every word must match; accents and capitals are ignored; a name that begins comes first.
        XCTAssertEqual(JumpRule.targets(typed: "oat", screens: screens, notes: notes, recent: []).map(\.title),
                       ["Sell the old boat", "Boat"])
        let sailing = [note("Sailboat"), note("Boat club")]
        XCTAssertEqual(JumpRule.targets(typed: "boat", screens: [], notes: sailing, recent: []).map(\.title),
                       ["Boat club", "Sailboat"])
        XCTAssertTrue(JumpRule.targets(typed: "boat house", screens: screens, notes: notes, recent: []).isEmpty)
        // At most eight.
        let many = (1...12).map { note("Trip \($0)") }
        XCTAssertEqual(JumpRule.targets(typed: "trip", screens: [], notes: many, recent: []).count, 8)
    }
}
