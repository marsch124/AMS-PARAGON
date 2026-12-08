import XCTest
@testable import ParagonCore

/// Build 393: the search field in Settings keeps the blocks that hold every typed word.
final class SettingsFinderTests: XCTestCase {
    func testEveryTypedWordMustBeInTheBlockAndCapitalsDoNotMatter() {
        XCTAssertEqual(SettingsFinder.found("").count, SettingsFinder.blocks.count)
        XCTAssertEqual(SettingsFinder.found("BACKUP").map(\.id), ["safety", "backups"])
        XCTAssertEqual(SettingsFinder.found("second COPY").map(\.id), ["backups"])
        XCTAssertTrue(SettingsFinder.found("sync xylophone").isEmpty)
        XCTAssertTrue(SettingsFinder.shows("tasks", query: "  finished   TASKS "))
        XCTAssertFalse(SettingsFinder.shows("tasks", query: "morning"))
        let ids = SettingsFinder.blocks.map(\.id)
        XCTAssertEqual(ids.count, Set(ids).count)
    }
}
