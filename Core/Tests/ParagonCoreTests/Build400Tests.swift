import XCTest

/// Build 400: Browse sign, bigger tab icons, Browse row tiles, Return saves a rename, Jump opens Settings.
final class Build400Tests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let u = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent(path)
        guard FileManager.default.fileExists(atPath: u.path) else { throw XCTSkip("Not next to the package") }
        return try String(contentsOf: u, encoding: .utf8)
    }

    func testTheFourAsks() throws {
        let phone = try source("App/Paragon/Views/PhoneRootView.swift")
        XCTAssertTrue(phone.contains(#"case .browse: return "browse""#))
        XCTAssertTrue(phone.contains("Marks.image(item.symbol, size: 28)"))
        XCTAssertTrue(phone.contains("struct BrowseRowIcon"))
        let inbox = try source("App/Paragon/Views/InboxView.swift")
        XCTAssertTrue(inbox.contains("!model.inboxRenaming"), "Return while renaming must reach the field, not start a new rename")
        let jump = try source("App/Paragon/AppModelJump393.swift")
        XCTAssertFalse(jump.contains("showSettingsWindow:"))
    }
}
