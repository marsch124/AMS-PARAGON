import XCTest
@testable import ParagonCore

/// Build 396: the "+" New button is off five screens (Where did it go?, Weekly review, Done,
/// Deleted, Recent). Reads the source as text.
final class Build396Tests: XCTestCase {
    private var repositoryRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    private func source(_ relativePath: String) throws -> String {
        let u = repositoryRoot.appendingPathComponent(relativePath)
        guard FileManager.default.fileExists(atPath: u.path) else {
            throw XCTSkip("Not next to the package: \(u.path)")
        }
        return try String(contentsOf: u, encoding: .utf8)
    }

    func testWithoutNewButtonHoldsFiveScreens() throws {
        let model = try source("App/Paragon/AppModel.swift")
        guard let line = model.components(separatedBy: "\n")
            .first(where: { $0.contains("withoutNewButton") && $0.contains("[") }) else {
            return XCTFail("SidebarSection.withoutNewButton is gone")
        }
        for name in [".putAway", ".review", ".done", ".deleted", ".recent"] {
            XCTAssertTrue(line.contains(name), "withoutNewButton misses \(name)")
        }
    }

    func testNewButtonIsGuardedByTheList() throws {
        let lines = try source("App/Paragon/Views/ContentView.swift").components(separatedBy: "\n")
        guard let at = lines.firstIndex(where: { $0.contains("list.newNote") && $0.contains("capture.open") }) else {
            return XCTFail("The list.newNote toolbar item is gone")
        }
        let guardLine = lines[max(0, at - 40)...at].last { $0.contains("SidebarSection.withoutNewButton") }
        XCTAssertNotNil(guardLine, "The + New toolbar item no longer uses SidebarSection.withoutNewButton")
    }
}
