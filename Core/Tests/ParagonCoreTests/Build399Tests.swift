import XCTest

/// Build 399: icon-only buttons draw their mark big on the iPhone (22 pt). Reads source as text.
final class Build399Tests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let u = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent(path)
        guard FileManager.default.fileExists(atPath: u.path) else { throw XCTSkip("Not next to the package") }
        return try String(contentsOf: u, encoding: .utf8)
    }

    func testIconOnlyButtonsAreBigOnTheIPhone() throws {
        let marks = try source("App/Paragon/Views/Marks.swift")
        XCTAssertTrue(marks.contains("static let bar: CGFloat = 22"))
        XCTAssertTrue(marks.contains("static let tap: CGFloat = 22"))
        let search = try source("App/Paragon/Views/SettingsSearchViews.swift")
        XCTAssertTrue(search.contains(#"MarkImage("xmark.circle", size: 26)"#)) // build 401: 26
        XCTAssertFalse(search.contains(#"MarkImage("xmark.circle", text: .footnote)"#))
        let map = try source("App/Paragon/Views/MapView.swift")
        XCTAssertFalse(map.contains(#""plus.magnifyingglass", size: 16"#))
    }
}
