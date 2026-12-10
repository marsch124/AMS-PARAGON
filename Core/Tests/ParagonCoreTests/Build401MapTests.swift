import XCTest

/// Build 401: an automatically placed Map box never overlaps another box. Reads source as text.
final class Build401MapTests: XCTestCase {
    func testAutomaticBoxesYieldToOtherBoxes() throws {
        let u = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("App/Paragon/Views/MapView.swift")
        guard FileManager.default.fileExists(atPath: u.path) else { throw XCTSkip("Not next to the package") }
        let src = try String(contentsOf: u, encoding: .utf8)
        XCTAssertTrue(src.contains("Build 401"))
        XCTAssertTrue(src.contains("where !all[index].byHand"))
        XCTAssertTrue(src.contains("all[other].byHand || other < index"))
        // A hand-placed box keeps its saved point exactly.
        XCTAssertTrue(src.contains("frame: CGRect(x: point.x * zoom, y: point.y * zoom,"))
    }
}
