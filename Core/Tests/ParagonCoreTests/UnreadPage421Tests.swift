import XCTest
@testable import ParagonCore

/// Build 421, Settings › Quick capture › Hand-overs not read › Show.
final class UnreadPage421Tests: XCTestCase {
    /// A removed line is gone from `capture-unread.jsonl` with the pictures only it waits for;
    /// the others stay byte for byte, also one that was added while the page was open.
    func testARemovedLineIsGoneAndTheOthersStayByteForByte() throws {
        let fm = FileManager.default
        let folder = fm.temporaryDirectory.appendingPathComponent("ams-para-tests-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: folder) }
        let outbox = CaptureOutbox(fileURL: folder.appendingPathComponent("capture-outbox.jsonl"))
        let own = "00000000-0000-0000-0000-0000000000A1", shared = "00000000-0000-0000-0000-0000000000A2"
        for id in [own, shared] {
            let place = outbox.filesURL.appendingPathComponent("\(id)/0", isDirectory: true)
            try fm.createDirectory(at: place, withIntermediateDirectories: true)
            try Data("x".utf8).write(to: place.appendingPathComponent("Boat.png"))
        }

        let tick = #"{"kind":"seedboardLater","words":"Paint the fence","when":"2026-01-05T12:00:00Z"}"#
        let withPicture = #"{"kind":"later","id":"\#(own)","also":"\#(shared)","app":"Mail Companion","text":"Old boat"}"#
        let sameID = #"{"kind":"later","id":"\#(shared)"}"#
        let cutOff = #"{"id":"00000000-0000-0000-0000-0000000000A3","text":"Half a l\u00"#
        // CR LF, spaces, a blank line, and no line break at the end.
        let before = tick + "\r\n" + withPicture + "  \r\n\n", after = sameID + "\n" + cutOff
        try Data((before + after).utf8).write(to: outbox.unreadURL)

        let list = outbox.unreadLines()
        XCTAssertEqual(list.map(\.app), ["Seedboard", "Mail Companion", nil, nil])
        XCTAssertEqual(list.map(\.words), ["Paint the fence", "Old boat", "", "Half a l"])
        XCTAssertEqual(list.map(\.isDamaged), [false, false, false, true])
        XCTAssertEqual(list[0].dayWords(timeZone: .gmt), "5 Jan 2026")
        XCTAssertNil(list[1].day)
        XCTAssertEqual(UnreadRemoval.message(files: outbox.waitingFiles(of: list[1])),
                       "It cannot be brought back, and its picture is removed too.")
        XCTAssertEqual(UnreadRemoval.message(files: outbox.waitingFiles(of: list[0])), "It cannot be brought back.")

        // A line comes in while the page is open.
        let late = #"{"kind":"later","words":"Just in"}"#
        XCTAssertTrue(outbox.keepUnread([Data(late.utf8)]))
        try outbox.removeUnread(list[1])
        let left = tick + "\r\n\n" + after + "\n" + late + "\n"
        XCTAssertEqual(try Data(contentsOf: outbox.unreadURL), Data(left.utf8))
        XCTAssertFalse(fm.fileExists(atPath: outbox.filesURL.appendingPathComponent(own).path))
        XCTAssertTrue(fm.fileExists(atPath: outbox.filesURL.appendingPathComponent(shared).path), "another line waits for it")

        // Removed already: nothing changes.
        try outbox.removeUnread(list[1])
        XCTAssertEqual(try Data(contentsOf: outbox.unreadURL), Data(left.utf8))

        // The last one takes the file with it.
        for line in outbox.unreadLines() { try outbox.removeUnread(line) }
        XCTAssertFalse(fm.fileExists(atPath: outbox.unreadURL.path))
    }
}
