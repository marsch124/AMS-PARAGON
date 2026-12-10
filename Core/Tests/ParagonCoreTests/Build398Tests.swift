import XCTest

/// Build 398: R and Return rename the picked Inbox line; the File it title has a menu.
/// Reads InboxView.swift as text.
final class Build398Tests: XCTestCase {
    private func inboxSource() throws -> String {
        let u = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("App/Paragon/Views/InboxView.swift")
        guard FileManager.default.fileExists(atPath: u.path) else { throw XCTSkip("Not next to the package") }
        return try String(contentsOf: u, encoding: .utf8)
    }

    func testRAndReturnRenameAndTheTitleHasAMenu() throws {
        let s = try inboxSource()
        XCTAssertTrue(s.contains(#".onKeyPress(KeyEquivalent("r")) { renameSelected() }"#))
        XCTAssertTrue(s.contains(".onKeyPress(.return) { renameSelected() }"))
        XCTAssertTrue(s.contains("R rename"))
        let title = try XCTUnwrap(s.range(of: "inbox.fileIt.title"))
        let before = s[s.index(title.lowerBound, offsetBy: -600)..<title.lowerBound]
        XCTAssertTrue(before.contains(".contextMenu"))
        XCTAssertTrue(before.contains("model.inboxRenameRequest = ref.triageID"))
    }
}
