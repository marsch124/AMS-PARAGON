import XCTest
@testable import ParagonCore

/// Build 393 (his pick 2): pinned notes — the line, the order, the limit of five.
final class PinRuleTests: XCTestCase {
    private func note(_ name: String, pinned: Bool = false) -> Note {
        Note(relativePath: "Resources/\(name).md", kind: .resource,
             text: "---\ntitle: \(name)\ntype: resource\n\(pinned ? "pinned: true\n" : "")---\n# \(name)\n")
    }

    /// A to Z; the limit of five stops a new pin, but a folder that holds more shows them all,
    /// so each can still be unpinned.
    func testPinnedAreAToZAndAtMostFive() {
        let names = ["Maps", "Car", "Boat", "Zinc", "Atlas", "Kungsleden", "Herbs"]
        let notes = names.map { note($0, pinned: true) } + [note("Loose")]
        XCTAssertEqual(PinRule.pinned(in: notes).map(\.title), ["Atlas", "Boat", "Car", "Herbs", "Kungsleden", "Maps", "Zinc"])
        XCTAssertFalse(PinRule.canPin(in: notes))
        XCTAssertTrue(PinRule.canPin(in: [note("Car", pinned: true), note("Loose")]))
    }

    func testTheLineIsWrittenAndRemovedAndNothingElseMoves() {
        let plain = note("Car")
        let pinned = PinRule.setting(true, on: plain)
        XCTAssertTrue(PinRule.isPinned(pinned))
        XCTAssertEqual(PinRule.setting(true, on: pinned), pinned)
        let back = PinRule.setting(false, on: pinned)
        XCTAssertFalse(PinRule.isPinned(back))
        XCTAssertEqual(back.frontmatter, plain.frontmatter)
    }
}
