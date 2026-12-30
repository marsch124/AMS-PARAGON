import XCTest
@testable import ParagonCore

/// Build 425, the reliability check of the notes folder (findings VAULT-2, 3, 5, 7, 8).
final class Fix425VaultTests: XCTestCase {
    private var vault: Vault!

    override func setUpWithError() throws { vault = try makeTemporaryVault() }
    override func tearDown() { removeVault(vault); vault = nil }

    // MARK: VAULT-3 — a line written by itself waits for the newer copy

    func testTheRuleWaitsOnlyForANewerCopyAndNeverForEver() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(NewerCopyWait.waits(presence: .here, firstSeen: nil, now: start))
        XCTAssertFalse(NewerCopyWait.waits(presence: .away, firstSeen: nil, now: start), "a note not here has its own rule")
        XCTAssertTrue(NewerCopyWait.waits(presence: .stale, firstSeen: nil, now: start))
        XCTAssertTrue(NewerCopyWait.waits(presence: .stale, firstSeen: start, now: start.addingTimeInterval(119)))
        XCTAssertFalse(NewerCopyWait.waits(presence: .stale, firstSeen: start, now: start.addingTimeInterval(120)))
        XCTAssertFalse(NewerCopyWait.waits(presence: .stale, firstSeen: start, now: start.addingTimeInterval(-5)), "a clock set back")
        XCTAssertEqual(NewerCopyWait.pause(awayFor: nil, inCloud: true), 0)
        XCTAssertEqual(NewerCopyWait.pause(awayFor: 10, inCloud: true), 0)
        XCTAssertEqual(NewerCopyWait.pause(awayFor: 300, inCloud: false), 0)
        XCTAssertEqual(NewerCopyWait.pause(awayFor: 300, inCloud: true), NewerCopyWait.pauseAtFront)
    }

    func testACapturedLineWaitsWhileANewerInboxIsComingAndIsFiledAfterwards() throws {
        var presence = CloudFiles.Presence.stale
        vault.presenceForNewerCopy = { _ in presence }
        let before = try vault.loadNote(relativePath: "Inbox.md").text
        let item = CaptureItem(text: "Buy screws")
        XCTAssertThrowsError(try vault.capture(item)) { XCTAssertEqual($0 as? VaultError, .notDownloadedYet("Inbox.md")) }
        XCTAssertEqual(try vault.loadNote(relativePath: "Inbox.md").text, before, "written into the older copy")
        XCTAssertTrue(vault.hasLinesWaitingForNewerCopy)
        XCTAssertFalse(vault.takeEndedNewerCopyWaits(), "the newer copy is still coming")
        // The newer copy is here: the look is due once, and the line goes in.
        presence = .here
        XCTAssertTrue(vault.takeEndedNewerCopyWaits())
        XCTAssertFalse(vault.takeEndedNewerCopyWaits(), "said once")
        try vault.capture(item)
        XCTAssertTrue(try vault.loadNote(relativePath: "Inbox.md").text.contains("Buy screws"))
    }

    func testOfflineTheLineIsFiledAfterTheLimitAsBefore() throws {
        vault.presenceForNewerCopy = { _ in .stale }
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertThrowsError(try vault.stopWhileNewerCopyComes("Inbox.md", now: start))
        XCTAssertThrowsError(try vault.stopWhileNewerCopyComes("Inbox.md", now: start.addingTimeInterval(60)))
        XCTAssertFalse(vault.takeEndedNewerCopyWaits(now: start.addingTimeInterval(60)))
        XCTAssertTrue(vault.takeEndedNewerCopyWaits(now: start.addingTimeInterval(121)))
        XCTAssertNoThrow(try vault.stopWhileNewerCopyComes("Inbox.md", now: start.addingTimeInterval(121)))
        // Still offline a little later: no second wait.
        XCTAssertNoThrow(try vault.stopWhileNewerCopyComes("Inbox.md", now: start.addingTimeInterval(300)))
        // Much later it is another newer copy: one more wait, again with an end.
        XCTAssertThrowsError(try vault.stopWhileNewerCopyComes("Inbox.md", now: start.addingTimeInterval(1000)))
        XCTAssertNoThrow(try vault.stopWhileNewerCopyComes("Inbox.md", now: start.addingTimeInterval(1121)))
    }

    func testASeedboardTickAndAVoiceLineWaitToo() throws {
        var inbox = try vault.loadNote(relativePath: "Inbox.md")
        inbox.append(task: TaskItem(title: "Oil the worktop"))
        try vault.save(inbox)
        vault.presenceForNewerCopy = { $0 == "Inbox.md" ? .stale : .here }
        XCTAssertThrowsError(try vault.tickSeedboardDone(SeedboardDone(words: "Oil the worktop", board: "b", place: "inbox", path: nil)))
        let before = try vault.loadNote(relativePath: "Inbox.md").text
        let thought = VoiceThought(transcript: "An idea about the shed", tasks: [], recordedAt: Date(timeIntervalSince1970: 1_800_000_000), duration: 12)
        let filed = try vault.fileVoiceThoughtNote(thought, today: DateOnly(year: 2026, month: 12, day: 30))
        XCTAssertFalse(filed.listed, "the voice note is saved; its line goes by the waiting list")
        XCTAssertTrue(CloudFiles.exists(vault.url(for: filed.path)))
        XCTAssertEqual(try vault.loadNote(relativePath: "Inbox.md").text, before)
    }
}
