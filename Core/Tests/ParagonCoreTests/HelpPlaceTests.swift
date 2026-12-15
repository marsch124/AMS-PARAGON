import XCTest
@testable import ParagonCore

/// Build 393: every screen's key leads to a real part of Docs/Guide.md.
final class HelpPlaceTests: XCTestCase {
    func testEachScreenFindsItsPartInTheRealGuide() throws {
        // Core/Tests/ParagonCoreTests/<this file> -> the repository root.
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let text = try String(contentsOf: root.appendingPathComponent("Docs/Guide.md"), encoding: .utf8)
        let titles = text.split(separator: "\n").filter { $0.hasPrefix("## ") }.map { String($0.dropFirst(3)) }
        XCTAssertFalse(titles.isEmpty)
        for key in ["Inbox", "Today", "Time Blocks", "All actions", "Projects", "Goals", "Weekly review",
                    "Map", "Search", "Calendar", "Done", "Deleted", "Reminders sync", "Settings"] {
            XCTAssertNotNil(HelpPlace.heading(forKey: key, in: titles), "\(key) has no part in the Guide")
        }
        XCTAssertEqual(HelpPlace.heading(forKey: "Today", in: titles), "5. Today")
        XCTAssertEqual(HelpPlace.heading(forKey: "Weekly review", in: titles), "15. Weekly review")
        XCTAssertNil(HelpPlace.heading(forKey: "Nowhere", in: titles))
    }
}
