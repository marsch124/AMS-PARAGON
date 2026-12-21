import XCTest
@testable import ParagonCore

/// Build 408: his notes of early December — the iPad's Training line and the Record a Thought looks.
final class Build408Tests: XCTestCase {
    private let today = "2026-12-21"
    private let now = ISO8601DateFormatter().date(from: "2026-12-21T09:00:00Z")!

    private func note(_ state: String, written: String, day: String = "2026-12-21") -> Data {
        Data(#"{"v":1,"day":"\#(day)","written":"\#(written)","sessions":[{"key":"r","sport":"run","sportWord":"Run","title":"Easy run","minutes":45,"length":"45 min","state":"\#(state)","open":"amsworkoutsync://session/r"}]}"#.utf8)
    }

    /// The newest usable copy wins; a stale or other-day copy never hides a good one; none = no line.
    func testTheNewestCopyOfTheTrainingNoteWins() {
        let older = note("todo", written: "2026-12-21T06:00:00Z")
        let newer = note("done", written: "2026-12-21T08:30:00Z")
        let yesterday = note("todo", written: "2026-12-21T08:59:00Z", day: "2026-12-20")
        XCTAssertEqual(TrainingToday.line(fromCopies: [older, newer], today: today, now: now)?.words, "done")
        XCTAssertEqual(TrainingToday.line(fromCopies: [newer, older], today: today, now: now)?.words, "done")
        XCTAssertEqual(TrainingToday.line(fromCopies: [yesterday, older], today: today, now: now)?.words, "Run 45 min")
        XCTAssertNil(TrainingToday.line(fromCopies: [], today: today, now: now))
        XCTAssertNil(TrainingToday.line(fromCopies: [Data("x".utf8)], today: today, now: now))
    }

    /// A card's Create button says what it makes.
    func testTheCreateButtonSaysWhatItMakes() {
        XCTAssertEqual(VoiceItems.createWords(.action), "Create action")
        XCTAssertEqual(VoiceItems.createWords(.meeting), "Create meeting")
        XCTAssertEqual(VoiceItems.createWords(.note), "Create note")
    }
}
