import XCTest
@testable import ParagonCore

/// Build 408: the worked line names the note the time went into, and the minutes add up
/// through project → area and goal → aspiration.
final class TimeSpentTests: XCTestCase {
    private func note(_ path: String, _ kind: ParaKind, _ front: String = "", body: String = "") -> Note {
        Note(relativePath: path, kind: kind, text: front.isEmpty ? body : "---\n\(front)\n---\n\(body)")
    }

    private func day(_ file: String, _ lines: [String]) -> Note {
        note("Calendar/\(file).md", .daily, body: "# Day\n\n## Worked\n\n" + lines.joined(separator: "\n") + "\n")
    }

    func testTheLinkIsWrittenAndReadAndOldLinesStillRead() {
        let span = WorkedSpan(start: 482, end: 534, title: "Write the offer", place: "Garden shed")
        XCTAssertEqual(span.line, "- 08:02-08:54 Write the offer \u{B7} [[Garden shed]]")
        XCTAssertEqual(WorkLog.span(in: span.line), span)
        XCTAssertEqual(WorkLog.span(in: span.line)?.title, "Write the offer", "the title is kept without the link")

        let old = WorkLog.span(in: "- 08:02-08:54 Write the offer for the shed")
        XCTAssertEqual(old, WorkedSpan(start: 482, end: 534, title: "Write the offer for the shed"))
        XCTAssertNil(old?.place)
        XCTAssertEqual(old?.line, "- 08:02-08:54 Write the offer for the shed")

        // Typed by hand: a link in the middle counts, and the line is written back as it was.
        let typed = WorkLog.span(in: "09:00 – 10:00 Sorted the [[Garden shed|shed]] papers")
        XCTAssertNil(typed?.place)
        XCTAssertEqual(typed?.countedPlace, "Garden shed")
        XCTAssertEqual(typed?.title, "Sorted the [[Garden shed|shed]] papers")

        let shed = note("Projects/Garden shed.md", .project, "title: Garden shed")
        XCTAssertEqual(WorkLog.placeName(for: shed), "Garden shed")
        let run = FocusSession.Run(start: Date(timeIntervalSince1970: 0), end: Date(timeIntervalSince1970: 600))
        XCTAssertEqual(WorkLog.spans(from: [run], title: "Write", place: "Garden shed").first?.span.place, "Garden shed")
        XCTAssertNil(WorkLog.spans(from: [run], title: "Write").first?.span.place)
    }

    func testMinutesRollUpByWeekAndInAll() {
        let notes = [
            note("Goals/Live well.md", .goal, "title: Live well\nhorizon: life"),
            note("Goals/A tidy garden.md", .goal, "title: A tidy garden\ngoal: Live well"),
            note("Areas/Home.md", .area, "title: Home"),
            note("Projects/Garden shed.md", .project, "title: Garden shed\narea: Home\ngoal: A tidy garden"),
            note("Projects/Boat.md", .project, "title: Boat\nformer-paths:\n  - Projects/Old boat.md"),
            // A loop: each area is the other's parent.
            note("Areas/Ping.md", .area, "title: Ping\nparent: Pong"),
            note("Areas/Pong.md", .area, "title: Pong\nparent: Ping"),
            // Monday 14 December 2026 is in week 51; Monday 7 December in week 50.
            day("20261214", ["- 08:00-09:00 Write the offer \u{B7} [[Garden shed]]",
                             "- 09:00-09:45 Plain line, no link",
                             "- 10:00-10:30 Gone \u{B7} [[No such note]]",
                             "- 11:00-11:20 Loop \u{B7} [[Ping]]"]),
            day("20261207", ["- 08:00-09:10 Paint \u{B7} [[Garden shed]]",
                             "- 10:00-10:15 Sand \u{B7} [[Old boat]]",
                             "- 12:00-12:30 Typed [[Home]] by hand"]),
        ]
        let spent = TimeSpent(index: NoteIndex(notes: notes))
        let week = WeekRef(containing: DateOnly(year: 2026, month: 12, day: 14))

        XCTAssertEqual(spent.total(for: "Projects/Garden shed.md", week: week), .init(thisWeek: 60, inAll: 130))
        XCTAssertEqual(spent.total(for: "Areas/Home.md", week: week), .init(thisWeek: 60, inAll: 160), "the project's time and its own")
        XCTAssertEqual(spent.total(for: "Goals/A tidy garden.md", week: week), .init(thisWeek: 60, inAll: 130))
        XCTAssertEqual(spent.total(for: "Goals/Live well.md", week: week), .init(thisWeek: 60, inAll: 130), "up to the aspiration")
        XCTAssertEqual(spent.total(for: "Projects/Boat.md", week: week), .init(thisWeek: 0, inAll: 15), "a name it had before")
        XCTAssertEqual(spent.total(for: "Areas/Ping.md", week: week), .init(thisWeek: 20, inAll: 20), "a loop counts once")
        XCTAssertEqual(spent.total(for: "Areas/Pong.md", week: week), .init(thisWeek: 20, inAll: 20))
        XCTAssertNil(spent.total(for: "Projects/No such note.md", week: week))
        XCTAssertNil(TimeSpent(index: NoteIndex(notes: [])).total(for: "Areas/Home.md", week: week))
    }

    func testTheWords() {
        XCTAssertEqual(TimeSpent.words(minutes: 45), "45 min")
        XCTAssertEqual(TimeSpent.words(minutes: 60), "1 h")
        XCTAssertEqual(TimeSpent.words(minutes: 130), "2 h 10 min")
        XCTAssertEqual(TimeSpent.line(.init(thisWeek: 130, inAll: 845)), "Time spent: 2 h 10 min this week \u{B7} 14 h 5 min in all")
        XCTAssertEqual(TimeSpent.line(.init(thisWeek: 0, inAll: 845)), "Time spent: 14 h 5 min in all")
    }
}
