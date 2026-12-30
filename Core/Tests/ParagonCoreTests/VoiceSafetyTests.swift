import XCTest
@testable import ParagonCore

/// Build 415: release A of the audit of 25 Dec 2026. One test per finding, named by its number.
final class VoiceSafetyTests: XCTestCase {
    private var root: URL!
    private var vault: Vault!
    private let day = DateOnly("2026-12-25")!

    override func setUpWithError() throws {
        root = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("paragon-voicesafe-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        vault = try Vault(rootURL: root)
        try vault.bootstrap()
    }

    override func tearDown() { try? FileManager.default.removeItem(at: root) }

    private func kept(_ words: String? = nil, whole: Bool = false, note: String? = nil, tries: Int? = nil) -> KeptRecording {
        KeptRecording(file: "sound-1.caf", recordedAt: Date(timeIntervalSince1970: 0), duration: 600, locale: "sv-SE",
                      words: words, wordsComplete: whole, tries: tries, note: note)
    }

    func test1ARecordingWaitsWithItsWordsAndAnOldEntryStillReads() throws {
        let entry = kept("Call Anna tonight", whole: true)
        let back = try JSONDecoder().decode(KeptRecording.self, from: JSONEncoder().encode(entry))
        XCTAssertEqual(back, entry)
        XCTAssertEqual(VoiceWaiting.next(back, soundThere: true), .file(words: "Call Anna tonight", keepSound: false))
        XCTAssertEqual(VoiceWaiting.next(back, soundThere: false), .file(words: "Call Anna tonight", keepSound: false))
        var noFile = entry
        noFile.file = ""
        XCTAssertTrue(noFile.isSame(as: entry), "an entry that lost its sound is still the same recording")
        // Saved by build 414: five fields only.
        let old = Data(#"[{"file":"sound-9.caf","recordedAt":0,"duration":12,"locale":"en-US"}]"#.utf8)
        let read = try JSONDecoder().decode([KeptRecording].self, from: old)
        XCTAssertTrue(VoiceWaiting.isAutomatic(read[0]))
        XCTAssertEqual(VoiceWaiting.next(read[0], soundThere: true), .readSound)
    }

    func test2TheMicrophoneIsStartedAgainOrTheRecordingIsFiled() {
        typealias I = VoiceInterruption
        XCTAssertEqual(I.step(for: .taken, away: true), .wait)
        XCTAssertEqual(I.step(for: .givenBack, away: false), .restart)
        XCTAssertEqual(I.step(for: .soundChanged, away: false), .restart)
        XCTAssertEqual(I.step(for: .soundChanged, away: true), .wait)
        XCTAssertEqual(I.step(for: .givenBack, away: false, pausedByHim: true), .nothing)
        XCTAssertEqual(I.step(for: .taken, away: true, pausedByHim: true), .nothing)
        XCTAssertEqual(I.step(for: .restartFailed, away: true, failures: 9), .wait)
        XCTAssertEqual(I.step(for: .restartFailed, away: false, failures: 1), .retry(after: 1))
        XCTAssertEqual(I.step(for: .restartFailed, away: false, failures: 3), .retry(after: 4))
        XCTAssertEqual(I.step(for: .restartFailed, away: false, failures: 4), .stopAndFile)
        XCTAssertEqual(I.step(for: .restartWorked, away: false), .listen)
    }

    func test3QuickCaptureNeverSwitchesOffARecordingsSound() {
        XCTAssertTrue(VoiceSoundSession.mayHandBack(switchedOnHere: true, thoughtRecording: false))
        XCTAssertFalse(VoiceSoundSession.mayHandBack(switchedOnHere: true, thoughtRecording: true))
        XCTAssertFalse(VoiceSoundSession.mayHandBack(switchedOnHere: false, thoughtRecording: false))
    }

    func test8ATakenTitleGetsTheDayThenANumber() throws {
        func file() throws -> VoiceFiling {
            try vault.fileVoiceThoughtNote(VoiceThought(transcript: "We met again.", title: "Standup", recordedAt: Date(), duration: 60), today: day)
        }
        XCTAssertEqual(try file().title, "Standup")
        let second = try file()
        XCTAssertEqual(second.title, "Standup 2026-12-25")
        XCTAssertEqual(try file().title, "Standup 2026-12-25 2")
        XCTAssertEqual(try vault.loadNote(relativePath: second.path).title, "Standup 2026-12-25")
        XCTAssertTrue(try vault.inboxNote().text.contains("[[Standup 2026-12-25]]"))
        XCTAssertLessThanOrEqual(VoiceThought.datedTitle(String(repeating: "word ", count: 30), day: day, number: 12).count, 80)
    }

    func test9WordsCutShortAreWrittenFromTheSound() {
        XCTAssertEqual(VoiceWaiting.wordsAtStop(heard: "one two", complete: true, read: nil), "one two")
        XCTAssertNil(VoiceWaiting.wordsAtStop(heard: "one two", complete: false, read: .late))
        XCTAssertEqual(VoiceWaiting.wordsAtStop(heard: "one two", complete: false, read: .words("one two three")), "one two three")
        XCTAssertEqual(VoiceWaiting.wordsAtStop(heard: "one two three", complete: false, read: .words("one")), "one two three")
        XCTAssertEqual(VoiceWaiting.next(kept("one two", tries: 2), soundThere: true, read: .failed), .file(words: "one two", keepSound: true))
    }

    func test10KeptSoundsGetTimeAndAreNeverDeletedUnread() {
        XCTAssertEqual(VoiceWaiting.readLimit(duration: 10), 90)
        XCTAssertEqual(VoiceWaiting.readLimit(duration: 3600), 3600)
        XCTAssertEqual(VoiceWaiting.next(kept(), soundThere: true, read: .silent), .mark(.nothingHeard))
        XCTAssertEqual(VoiceWaiting.next(kept(), soundThere: true, read: .unreadable), .mark(.unreadable))
        XCTAssertEqual(VoiceWaiting.next(kept(), soundThere: true, read: .late), .wait(tries: 1))
        XCTAssertEqual(VoiceWaiting.next(kept(tries: 2), soundThere: true, read: .late), .mark(.stuck))
        XCTAssertEqual(VoiceWaiting.next(kept("one", note: "Resources/One.md"), soundThere: true, read: .failed), .mark(.wordsFiled))
        XCTAssertEqual(VoiceWaiting.next(kept("One two.", note: "Resources/One.md"), soundThere: true, read: .words("one two")), .remove)
        XCTAssertEqual(VoiceWaiting.next(kept("one"), soundThere: true, read: .part("one two")), .file(words: "one two", keepSound: true))
        XCTAssertNil(VoiceWaiting.wordsAtStop(heard: "one", complete: false, read: .part("one two")))
        var silent = kept()
        silent.state = .nothingHeard
        silent.stateSince = Date()
        XCTAssertFalse(VoiceWaiting.isAutomatic(silent))
        XCTAssertFalse(VoiceWaiting.goesByItself(silent))
        XCTAssertTrue(VoiceWaiting.goesByItself(silent, now: Date().addingTimeInterval(8 * 86_400)))
    }

    func test28SwedishNeverFallsBackToEnglishSilently() {
        XCTAssertEqual(VoiceWords.speechLocaleCandidates(chosen: "sv-SE", phone: "en_SE"), ["sv-SE"])
        XCTAssertEqual(VoiceWords.speechLastResort(chosen: "sv-SE", phone: "en_SE"), "en-US")
        XCTAssertNil(VoiceWords.speechLastResort(chosen: "", phone: "en_SE"))
        XCTAssertTrue(VoiceWords.sameLanguage("sv_FI", "sv-SE"))
        XCTAssertEqual(VoiceWords.fallbackWords(wanted: "sv-SE", used: "en-US", device: "iPhone"),
                       "Swedish cannot be written on this iPhone. Recording in English.")
        XCTAssertEqual(VoiceCardWords.heading(.listening, language: "Swedish"), "Listening · Inbox · Swedish")
    }

    func test29ALongThoughtIsReadWhole() {
        let long = String(repeating: "This is one more sentence. ", count: 600)
        XCTAssertFalse(VoiceThought.readsInPieces("short"))
        XCTAssertTrue(VoiceThought.readsInPieces(long))
        XCTAssertEqual(VoiceThought.pieces(of: long).joined(separator: " "), VoiceThought.clean(long))
        XCTAssertEqual(VoiceThought.catchUpLimit(for: "short"), 60)
        XCTAssertEqual(VoiceThought.catchUpLimit(for: long), Double(VoiceThought.pieces(of: long).count) * 60)
    }

    func test45TheNoteCountsAsSavedWhenOnlyTheInboxFailsAndRefusedPartsAreNamed() throws {
        // A folder where the Inbox file should be: it can be neither read nor written.
        let inbox = vault.url(for: try vault.inboxNote().relativePath)
        try? FileManager.default.removeItem(at: inbox)
        try FileManager.default.createDirectory(at: inbox.appendingPathComponent("x"), withIntermediateDirectories: true)
        let filed = try vault.fileVoiceThoughtNote(VoiceThought(transcript: "Buy milk.", title: "Milk", recordedAt: Date(), duration: 9), today: day)
        XCTAssertFalse(filed.listed)
        XCTAssertTrue(FileManager.default.fileExists(atPath: vault.url(for: filed.path).path))
        XCTAssertNil(VoiceThought.skippedLine(skipped: 0, of: 4))
        XCTAssertTrue(VoiceThought.skippedLine(skipped: 1, of: 4)!.hasPrefix("1 part of 4"))
        XCTAssertEqual(VoiceCardWords.heading(.nothing, kept: true), "Kept, not filed yet")
    }
}
