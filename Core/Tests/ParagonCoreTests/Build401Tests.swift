import XCTest

/// Build 401: aligned Mac keys, bigger Today pills' marks, menu marks, … button, search field.
final class Build401Tests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let u = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent(path)
        guard FileManager.default.fileExists(atPath: u.path) else { throw XCTSkip("Not next to the package") }
        return try String(contentsOf: u, encoding: .utf8)
    }

    func testTheAsks() throws {
        let side = try source("App/Paragon/Views/ContentView.swift")
        XCTAssertTrue(side.contains(".frame(width: 26, alignment: .trailing)"), "keys in one column")
        XCTAssertTrue(side.contains(".frame(minWidth: 30, alignment: .center)"), "counts in one column")
        let marks = try source("App/Paragon/Views/Marks.swift")
        XCTAssertTrue(marks.contains("static let menu: CGFloat? = 32"))
        XCTAssertTrue(marks.contains("\"pin\": .init(kind: .drawn"))
        XCTAssertTrue(marks.contains("\"more.dots\""))
        XCTAssertTrue(try source("App/Paragon/Views/TaskActions.swift").contains(".menuMarks()"))
        let note = try source("App/Paragon/Views/NoteEditorView.swift")
        XCTAssertTrue(note.contains(".menuMarks()"))
        XCTAssertTrue(note.contains("\"more.dots\", size: 30"))
        let search = try source("App/Paragon/Views/SettingsSearchViews.swift")
        XCTAssertFalse(search.contains("width: 36, height: 36"), "the x must not make the field taller")
        XCTAssertTrue(try source("App/Paragon/Views/TodayView.swift").contains("MarkImage(markName, size: Marks.bar)"))
    }
}
