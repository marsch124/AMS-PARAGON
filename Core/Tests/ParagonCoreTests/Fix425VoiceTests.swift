import XCTest
@testable import ParagonCore

/// Build 425: the voice part of the reliability round of 30 Dec 2026. Invented words only.
final class Fix425VoiceTests: XCTestCase {
    private let zone = TimeZone(identifier: "Europe/Stockholm")!
    private let day = DateOnly("2026-12-30")!
    private let start = Date(timeIntervalSince1970: 1_798_600_000)

    private func thought(_ said: String) -> VoiceThought {
        var t = VoiceThought(transcript: said, recordedAt: start, duration: 6)
        t.readWords()
        return t
    }

    private func kept(_ words: String?, tries: Int? = nil, note: String? = nil) -> KeptRecording {
        KeptRecording(file: "s.caf", recordedAt: start, duration: 3600, locale: "en-US", words: words,
                      wordsComplete: false, state: .waiting, tries: tries, note: note)
    }

    func test1AThoughtThatIsOnlyATitleOrATagKeepsItsWords() {
        for said in ["Title insurance is due on Friday.", "Title: garden shed.", "Tag garden.", "Tagga ner.", "Titel Hemsidan."] {
            XCTAssertFalse(thought(said).isEmpty, said)
            XCTAssertTrue(VoiceKeeping.holds(said, in: thought(said).noteText(today: day, timeZone: zone)), said)
        }
        XCTAssertTrue(thought("Stop recording.").isEmpty)
        XCTAssertTrue(VoiceKeeping.saysNothing("Stop recording."))
        XCTAssertFalse(VoiceKeeping.saysNothing("Tag garden."))
        XCTAssertEqual(thought("Title shed. It needs a roof.").transcript, "It needs a roof.")
    }

    func test2APartIsFiledOnlyAfterTheLastTryAndSaysSo() {
        let k = kept("Only the first minute")
        XCTAssertEqual(VoiceWaiting.next(k, soundThere: true, read: .late, now: start), .wait(tries: 1))
        XCTAssertEqual(VoiceWaiting.next(kept("Only the first minute", tries: 2), soundThere: true, read: .late, now: start),
                       .file(words: "Only the first minute", keepSound: true))
        var t = thought("Only the first minute")
        t.remark = VoiceKeeping.partLine
        let text = t.noteText(today: day, timeZone: zone)
        XCTAssertTrue(text.contains(VoiceKeeping.partLine))
        t.remark = nil
        XCTAssertEqual(VoiceKeeping.withoutPartLine(text), t.noteText(today: day, timeZone: zone))
    }

    func test3AReadThatCouldNotRunIsNoTry() {
        XCTAssertEqual(VoiceWaiting.next(kept(nil, tries: 2), soundThere: true, read: .notNow, now: start), .wait(tries: 2))
        XCTAssertEqual(VoiceWaiting.next(kept("one"), soundThere: true, read: .notNow, now: start), .wait(tries: 0))
        XCTAssertEqual(VoiceWaiting.next(kept("one"), soundThere: true, read: .notNow, now: start.addingTimeInterval(3 * 86_400)),
                       .file(words: "one", keepSound: true))
        XCTAssertNil(VoiceWaiting.wordsAtStop(heard: "one", complete: false, read: .notNow))
    }

    func test4OutOfSightTheRecordingWaitsForHim() {
        typealias I = VoiceInterruption
        XCTAssertEqual(I.step(for: .restartFailed, away: false, failures: 4, outOfSight: true), .waitUntilOpen)
        XCTAssertEqual(I.step(for: .restartFailed, away: false, failures: 4), .stopAndFile)
        XCTAssertEqual(I.step(for: .restartFailed, away: false, failures: 1, outOfSight: true), .retry(after: 1))
    }

    func test5ARenamedNoteStillGetsItsSummary() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("fix425-voice-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let vault = try Vault(rootURL: root)
        try vault.bootstrap()
        var t = VoiceThought(transcript: "The shed needs a roof.", title: "Shed", recordedAt: start, duration: 60)
        t.summaryPending = true
        let filed = try vault.fileVoiceThoughtNote(t, today: day)
        let to = (filed.path as NSString).deletingLastPathComponent + "/Shed roof.md"
        try FileManager.default.moveItem(at: vault.url(for: filed.path), to: vault.url(for: to))
        XCTAssertFalse(try vault.addLateVoiceSummary(path: filed.path, summary: "A roof is needed.", tasks: [], intoDay: day))
        let moved = try vault.loadNote(relativePath: to)
        let found = VoiceKeeping.waitingNote(for: t.transcript, recordedAt: start, in: [moved])
        XCTAssertEqual(found?.relativePath, to)
        XCTAssertTrue(try vault.addLateVoiceSummary(path: to, summary: "A roof is needed.", tasks: [], intoDay: day))
        XCTAssertNil(VoiceKeeping.waitingNote(for: t.transcript, recordedAt: start, in: [try vault.loadNote(relativePath: to)]))
    }

    func test7PausesDoNotCountInTheTwoHours() {
        XCTAssertNil(VoiceKeeping.endsByItself(recorded: 3900, pausedFor: 3300))
        XCTAssertEqual(VoiceKeeping.endsByItself(recorded: 7200, pausedFor: nil), VoiceKeeping.limitWords)
        XCTAssertEqual(VoiceKeeping.endsByItself(recorded: 60, pausedFor: 7200), VoiceKeeping.pausedTooLongWords)
    }

    func test8OnlyAFinalAnswerOfTheModelEndsTheWait() {
        XCTAssertTrue(VoiceKeeping.isFinalModelError("guardrailViolation(Context(debugDescription: \"x\"))"))
        XCTAssertTrue(VoiceKeeping.isFinalModelError("LanguageModelError.refusal(x)"))
        XCTAssertFalse(VoiceKeeping.isFinalModelError("rateLimited(Context(debugDescription: \"refusal\"))"))
        XCTAssertFalse(VoiceKeeping.isFinalModelError("timeout"))
    }

    func test12AThoughtFiledWholeIsNotFiledTwice() throws {
        var k = kept("One two.", note: "Resources/One.md")
        k.filedWhole = true
        XCTAssertEqual(VoiceWaiting.next(k, soundThere: true, now: start), .remove)
        // Without the mark (a note in another language than he spoke) the sound is read.
        k.filedWhole = nil
        XCTAssertEqual(VoiceWaiting.next(k, soundThere: true, now: start), .readSound)
        // An entry of build 424 still reads.
        let old = Data(#"[{"file":"s.caf","recordedAt":0,"duration":12,"locale":"en-US","words":"a","state":"wordsFiled"}]"#.utf8)
        XCTAssertNil(try JSONDecoder().decode([KeptRecording].self, from: old)[0].filedWhole)
    }

    func testASoundGoesOnlyWhenTheNoteHoldsEveryWord() {
        var t = thought("We met Lars at the garden shed. The roof is green. Mark this one.")
        t.linkTitles = ["Garden shed"]
        t.marks = [40]
        let text = t.noteText(today: day, timeZone: zone)
        XCTAssertTrue(text.contains("[[Garden shed|garden shed]]"))
        XCTAssertTrue(VoiceKeeping.holds(t.transcript, in: text))
        XCTAssertFalse(VoiceKeeping.holds(t.transcript + " And more.", in: text))
        XCTAssertFalse(VoiceKeeping.holds("", in: text))
        t.chapters = [VoiceChapter(heading: "Meeting", text: "We met Lars at the garden shed."),
                      VoiceChapter(heading: "Roof", text: "The roof is green. Mark this one.")]
        XCTAssertTrue(VoiceKeeping.holds(t.transcript, in: t.noteText(today: day, timeZone: zone)))
    }

    // MARK: The reviewer's findings of 30 Dec

    func testTheSameWordsOfAnotherTimeAreAnotherNote() {
        var older = thought("Buy milk.")
        older.recordedAt = start.addingTimeInterval(-86_400)
        older.summaryPending = true
        let note = Note(relativePath: "Resources/Buy milk.md", kind: .resource, text: older.noteText(today: day, timeZone: zone))
        XCTAssertNil(VoiceKeeping.waitingNote(for: "Buy milk.", recordedAt: start, in: [note], timeZone: zone))
        XCTAssertNotNil(VoiceKeeping.waitingNote(for: "Buy milk.", recordedAt: older.recordedAt, in: [note], timeZone: zone))
        // An entry of an older build has no time: only a single match counts.
        XCTAssertNotNil(VoiceKeeping.waitingNote(for: "Buy milk.", recordedAt: nil, in: [note], timeZone: zone))
        XCTAssertNil(VoiceKeeping.waitingNote(for: "Buy milk.", recordedAt: nil, in: [note, note], timeZone: zone))
    }

    func testANoteFiledInAnotherTimeZoneIsStillFound() throws {
        func note(_ at: Date, _ place: TimeZone, _ name: String) -> Note {
            var t = thought("Buy milk.")
            t.recordedAt = at
            t.summaryPending = true
            return Note(relativePath: name, kind: .resource, text: t.noteText(today: day, timeZone: place))
        }
        func found(_ notes: [Note]) -> String? {
            VoiceKeeping.waitingNote(for: "Buy milk.", recordedAt: start, in: notes, timeZone: zone)?.relativePath
        }
        let tokyo = TimeZone(identifier: "Asia/Tokyo")!, nepal = TimeZone(identifier: "Asia/Kathmandu")!
        XCTAssertEqual(found([note(start, tokyo, "A.md")]), "A.md")
        XCTAssertEqual(found([note(start, nepal, "A.md")]), "A.md")
        // The clock has changed: written in summer time (+2), the present zone is winter time (+1).
        XCTAssertEqual(found([note(start, TimeZone(secondsFromGMT: 7200)!, "A.md")]), "A.md")
        // An hour apart: the exact one wins, in any order; without an exact one, none.
        let hour = note(start.addingTimeInterval(-3600), zone, "B.md")
        XCTAssertEqual(found([hour, note(start, zone, "A.md")]), "A.md")
        XCTAssertNil(found([hour, note(start, tokyo, "A.md")]))
        XCTAssertNil(found([note(start, zone, "A.md"), note(start, zone, "C.md")]))
        // Its own note has its summary already: the other one does not get it.
        var done = note(start, zone, "A.md")
        done.text = done.text.replacingOccurrences(of: VoiceThought.pendingLine, with: "Milk is needed.")
        XCTAssertNil(found([hour, done]))
        // Seven minutes later is no time zone.
        XCTAssertNil(found([note(start.addingTimeInterval(420), zone, "A.md")]))
    }

    func testNothingWaitsForEver() {
        let day: TimeInterval = 86_400
        XCTAssertFalse(VoiceKeeping.summaryGivesUp(tries: 0, since: start, now: start.addingTimeInterval(13 * day)))
        XCTAssertTrue(VoiceKeeping.summaryGivesUp(tries: 0, since: start, now: start.addingTimeInterval(15 * day)))
        XCTAssertTrue(VoiceKeeping.summaryGivesUp(tries: 10, since: start, now: start))
        XCTAssertTrue(VoiceKeeping.modelMayStillCome(recordedAt: start, now: start.addingTimeInterval(6 * day)))
        XCTAssertFalse(VoiceKeeping.modelMayStillCome(recordedAt: start, now: start.addingTimeInterval(8 * day)))
    }
}
