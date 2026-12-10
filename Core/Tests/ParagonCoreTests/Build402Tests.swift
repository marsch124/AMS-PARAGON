import XCTest
@testable import ParagonCore

/// Build 402: meeting notes (Decisions + Actions, read whole) and a box per person beside Mine.
final class Build402Tests: XCTestCase {

    // MARK: Meetings

    func testAMeetingIsCutIntoPiecesWithNothingLostAndNothingTwice() {
        let sentence = "We talked about the garden shed and agreed on a green roof. "
        let long = String(repeating: sentence, count: 400)          // about 24,000 letters
        let pieces = VoiceThought.pieces(of: long, size: 5000)
        XCTAssertGreaterThan(pieces.count, 4)
        XCTAssertTrue(pieces.allSatisfy { $0.count <= 5000 })
        XCTAssertTrue(pieces.dropLast().allSatisfy { $0.hasSuffix(".") }, "each piece ends at a sentence")
        XCTAssertEqual(pieces.joined(separator: " "), VoiceThought.clean(long))
        XCTAssertEqual(VoiceThought.pieces(of: "Short one."), ["Short one."])
        XCTAssertEqual(VoiceThought.pieces(of: "   "), [])
    }

    func testOnlyThirtyMinutesAndMoreIsAMeetingAndTheLimitIsTwoHours() {
        XCTAssertEqual(VoiceThought.longest, 2 * 60 * 60)
        XCTAssertFalse(VoiceThought.isMeeting(duration: 29 * 60 + 59))
        XCTAssertTrue(VoiceThought.isMeeting(duration: 30 * 60))
        XCTAssertEqual(VoiceThought.inboxNoteLine(title: "Board", duration: 45 * 60 + 12), "- [[Board]] — meeting, 45:12")
        XCTAssertEqual(VoiceThought.inboxNoteLine(title: "Idea", duration: 42), "- [[Idea]] — voice note, 0:42")
    }

    func testAMeetingNoteHasDecisionsAndActions() {
        var meeting = VoiceThought(transcript: "We agreed on the green roof. Anna sends the offer.",
                                   title: "Shed meeting", summary: "The shed gets a green roof.",
                                   tasks: ["Send the offer"], recordedAt: Date(timeIntervalSince1970: 0), duration: 45 * 60)
        meeting.decisions = ["Green roof on the shed", " - green roof on the shed", ""]
        let text = meeting.noteText(today: DateOnly(year: 2026, month: 12, day: 10), timeZone: TimeZone(identifier: "UTC")!)
        XCTAssertTrue(text.contains("tags: [voice, meeting]"))
        XCTAssertTrue(text.contains("\nMeeting note · 1970-01-01 00:00 · 45:00\n"))
        XCTAssertTrue(text.contains("\n## Decisions\n\n- Green roof on the shed\n\n## Actions\n"), text)
        XCTAssertFalse(text.contains("## Tasks"))
        let summaryAt = text.range(of: "## Summary")!.lowerBound
        let fullAt = text.range(of: "## Full text")!.lowerBound
        XCTAssertLessThan(summaryAt, text.range(of: "## Decisions")!.lowerBound)
        XCTAssertLessThan(text.range(of: "## Actions")!.lowerBound, fullAt)

        // A short thought is exactly as before.
        let short = VoiceThought(transcript: "Buy milk.", title: "Milk", summary: "Milk.", tasks: ["Buy milk"],
                                 recordedAt: Date(timeIntervalSince1970: 0), duration: 60)
        let plain = short.noteText(today: DateOnly(year: 2026, month: 12, day: 10), timeZone: TimeZone(identifier: "UTC")!)
        XCTAssertTrue(plain.contains("tags: [voice]"))
        XCTAssertTrue(plain.contains("\nVoice note · "))
        XCTAssertTrue(plain.contains("\n## Tasks\n"))
        XCTAssertFalse(plain.contains("Decisions"))
    }

    func testALateMeetingSummaryBringsDecisionsAndActions() {
        var meeting = VoiceThought(transcript: "We agreed on the green roof.", recordedAt: Date(timeIntervalSince1970: 0),
                                   duration: 40 * 60)
        meeting.summaryPending = true
        meeting.keyPoints = ["Green roof"]
        let filed = meeting.noteText(today: DateOnly(year: 2026, month: 12, day: 10))
        let done = VoiceThought.enriched(filed, summary: "The shed gets a green roof.", tasks: ["Order the roof plants"],
                                         decisions: ["Green roof on the shed"])!
        XCTAssertTrue(done.contains("The shed gets a green roof."))
        XCTAssertFalse(done.contains(VoiceThought.pendingLine))
        XCTAssertTrue(done.contains("\n## Decisions\n\n- Green roof on the shed\n"), done)
        XCTAssertTrue(done.contains("\n## Actions\n\n- Order the roof plants"), done)
        XCTAssertLessThan(done.range(of: "## Decisions")!.lowerBound, done.range(of: "## Actions")!.lowerBound)
        XCTAssertLessThan(done.range(of: "## Actions")!.lowerBound, done.range(of: "## Full text")!.lowerBound)
        // Once filled, the note no longer waits: a second late answer changes nothing.
        XCTAssertNil(VoiceThought.enriched(done, summary: "Other", tasks: ["X"], decisions: ["Y"]))
    }

    func testTheVoiceToolsReadAMeetingsActions() {
        var meeting = VoiceThought(transcript: "We agreed. Anna sends the offer.", title: "Shed", summary: "Done.",
                                   tasks: ["Send the offer"], recordedAt: Date(timeIntervalSince1970: 0), duration: 31 * 60)
        meeting.decisions = ["Green roof"]
        let text = meeting.noteText(today: DateOnly(year: 2026, month: 12, day: 10), timeZone: TimeZone(identifier: "UTC")!)
        XCTAssertTrue(VoiceNoteText.isMeeting(text))
        XCTAssertEqual(VoiceNoteText.tasksListed(in: text), ["Send the offer"])
        let more = VoiceNoteText.addingTasks(["Send the offer", "Order the plants"], to: text)
        XCTAssertEqual(more.added, ["Order the plants"])
        XCTAssertFalse(more.text.contains("## Tasks"), "never a second tasks part")
        XCTAssertEqual(VoiceNoteText.tasksListed(in: more.text), ["Send the offer", "Order the plants"])
        XCTAssertEqual(VoiceNoteText.tasksListed(in: VoiceNoteText.removingTasks(["Send the offer"], from: more.text)),
                       ["Order the plants"])
        XCTAssertEqual(VoiceNoteList.stamp(in: text).length, "31:00")
        XCTAssertEqual(VoiceThought.takingTurns([["a1", "a2", "a3"], ["b1"], ["c1", "c2"]]), ["a1", "b1", "c1", "a2", "c2", "a3"])
    }

    // MARK: A box per person

    private func ref(_ title: String, who: String?) -> TaskRef {
        var task = TaskItem(title: title)
        task.who = who
        return TaskRef(notePath: "Projects/Shed.md", noteTitle: "Shed", task: task)
    }

    func testEveryoneHeSharesWithGetsABoxAndHeDoesNot() {
        let refs = [ref("Paint", who: "anna"), ref("Saw", who: "Martin"), ref("Glue", who: nil), ref("Dig", who: "Erik")]
        XCTAssertEqual(ActionFilter.people(among: refs, sharedWith: ["Anna"], me: "martin"), ["Anna", "Erik"])
        XCTAssertEqual(SharedTasks.possessive("Anna"), "Anna\u{2019}s")
        XCTAssertEqual(SharedTasks.possessive("Lars"), "Lars\u{2019}")
    }

    func testAPersonBoxKeepsOnlyThatPersonsActions() {
        let refs = [ref("Paint", who: "Anna"), ref("Sand", who: "anna"), ref("Saw", who: "Martin"), ref("Glue", who: nil)]
        var filter = ActionFilter()
        XCTAssertEqual(filter.personCount("Anna", among: refs, today: .today()), 2)
        filter.person = "Anna"
        XCTAssertEqual(filter.apply(to: refs, today: .today()).map(\.task.title), ["Paint", "Sand"])
        XCTAssertFalse(filter.isEmpty)
        XCTAssertEqual(filter.summary, "Anna\u{2019}s")
        // Mine's number is worked out with the person box off, like the page does on a tick.
        XCTAssertEqual(filter.mineCount(among: refs, me: "Martin", today: .today()), 2)
    }
}
