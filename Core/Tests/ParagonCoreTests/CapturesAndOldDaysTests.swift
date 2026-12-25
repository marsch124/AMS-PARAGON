import XCTest
@testable import ParagonCore

/// Audit findings 18 and 19.
final class CapturesAndOldDaysTests: XCTestCase {
    private struct NotNow: Error {}

    /// 18: the Mac meets in the folder its entitlement names, and a waiting file moved there
    /// under a `capture-outbox.<id>.jsonl` name is filed once, and kept while filing fails.
    func testAMacCaptureWaitsInTheEntitledFolderAndIsFiledExactlyOnce() throws {
        let repo = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let entitlements = try String(contentsOf: repo.appendingPathComponent(
            "App/Config/Paragon/Paragon-macOS.entitlements"), encoding: .utf8)
        XCTAssertTrue(entitlements.contains("<string>\(AppGroup.name(onMac: true))</string>"))
        XCTAssertFalse(entitlements.contains("<string>\(AppGroup.name(onMac: false))</string>"))

        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        // A line as another app writes it: no url, no files.
        let line = #"{"id":"00000000-0000-0000-0000-000000000018","text":"Buy stamps","target":{"inbox":{}},"asTask":true,"createdAt":"2026-01-05T07:12:00Z"}"#
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data((line + "\n").utf8).write(to: folder.appendingPathComponent("capture-outbox.moved.jsonl"))
        let outbox = CaptureOutbox(fileURL: folder.appendingPathComponent("capture-outbox.jsonl"))

        let failed = outbox.drain { _ in throw NotNow() }
        XCTAssertEqual(failed.filed, 0)
        XCTAssertEqual(outbox.peek().map(\.text), ["Buy stamps"])

        var filed: [String] = []
        outbox.drain { filed.append($0.text) }
        outbox.drain { filed.append($0.text) }
        XCTAssertEqual(filed, ["Buy stamps"])
    }

    /// 19: a list from another day is not shown as today's, and there is an entry at midnight.
    func testAWidgetDropsYesterdaysListAtMidnight() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Stockholm"))
        let evening = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 3, day: 2, hour: 21)))
        let snapshot = WidgetSnapshot(day: DateOnly(evening, calendar: calendar), written: evening,
                                      dueToday: 1, overdue: 0, inboxCount: 0, dueForReview: 0, items: [])
        let dates = WidgetSnapshot.dayEntryDates(from: evening, calendar: calendar)
        XCTAssertEqual(dates.count, 2)
        XCTAssertEqual(dates.last, calendar.date(from: DateComponents(year: 2026, month: 3, day: 3)))
        XCTAssertNotNil(WidgetSnapshot.current(snapshot, at: dates[0], calendar: calendar))
        XCTAssertNil(WidgetSnapshot.current(snapshot, at: dates[1], calendar: calendar))
    }
}
