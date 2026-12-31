import XCTest
@testable import ParagonCore

/// Build 429, a Pomodoro from a task: one test per rule.
final class Pomodoro429Tests: XCTestCase {
    private var utc: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "UTC")!; return c }
    private func line(_ fields: String, end: String = "2026-12-31T10:00:00Z", minutes: Int = 25, key: String = "a") throws -> PomodoroLine {
        try XCTUnwrap(PomodoroLine.lines(in: Data("{\"key\":\"\(key)\",\"end\":\"\(end)\",\"focusMinutes\":\(minutes)\(fields)}\n".utf8)).first)
    }
    private func boat(_ body: String = "- [ ] Sand the hull #next ^t0123abcd\n") -> Note {
        Note(relativePath: "Projects/Boat.md", kind: .project, text: "---\ntitle: Boat\ntype: project\nid: p-0123456789ab\n---\n# Boat\n\n## Tasks\n" + body)
    }
    private func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("pomodoro-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    /// His words cannot end a field; the tag stays at home; an area has a name and no id.
    func testTheLink() throws {
        let note = boat("- [ ] Glue & screws + 50% #1 #next ^t0123abcd\n")
        let url = try XCTUnwrap(Pomodoro.link(for: note.tasks[0], home: note, projectID: "p-0123456789ab"))
        let items = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
        XCTAssertEqual(items.map(\.name), ["task", "taskID", "project", "title"])
        XCTAssertEqual(items.map(\.value), ["Glue & screws + 50% #1", "t0123abcd", "p-0123456789ab", "Boat"])
        XCTAssertTrue(url.absoluteString.contains("%2B"), "a + must not become a space")
        XCTAssertFalse(Pomodoro.canStart(Abilities(build: 3, can: ["report"])))
        XCTAssertTrue(Pomodoro.canStart(Abilities(build: 4, can: ["taskStart", "report"])))
        XCTAssertFalse(Pomodoro.canStart(nil))
    }

    /// A line that is no session is passed over; the same key is one session.
    func testWhatIsRead() {
        let text = """
        {"key":"a","end":"2026-12-31T10:00:00Z","focusMinutes":25}
        {"key":"a","end":"2026-12-31T10:00:00Z","focusMinutes":25}
        {"key":"b","end":"2026-12-31T10:00:00Z","focusMinutes":0}
        {"key":"c","end":"yesterday","focusMinutes":25}
        {"key":"d","end":"2026-12-31T10:00:00Z","focusMinutes":9000}
        {"key":"e","end":"2026-12-3
        """
        XCTAssertEqual(PomodoroLine.lines(in: Data(text.utf8)).map(\.key), ["a"])
    }

    /// Taken once, for longer than the line can stand in PomoTimer's file.
    func testALineIsTakenOnce() throws {
        let group = try folder()
        let box = PomodoroBox(group: group)
        XCTAssertEqual(try box.waiting(), [])
        let worked = group.appendingPathComponent("worked")
        try FileManager.default.createDirectory(at: worked, withIntermediateDirectories: true)
        let file = worked.appendingPathComponent("pomotimer.jsonl")
        try Data("{\"key\":\"a\",\"end\":\"2026-12-31T10:00:00Z\",\"focusMinutes\":25}\n{\"key\":\"b\",\"end\":\"2026-12-31T09:00:00Z\",\"focusMinutes\":5}\n".utf8).write(to: file)
        let before = try Data(contentsOf: file)
        let waiting = try box.waiting()
        XCTAssertEqual(waiting.map(\.key), ["b", "a"], "oldest first")
        let now = Date(timeIntervalSince1970: 1_798_700_000)
        try box.take(waiting[0], now: now)
        XCTAssertEqual(try box.waiting().map(\.key), ["a"])
        XCTAssertEqual(try Data(contentsOf: file), before, "PomoTimer's file is never changed")
        var taken = PomodoroTaken()
        taken.take("old", now: now, stillInFile: [])
        taken.take("new", now: now.addingTimeInterval(100 * 86_400), stillInFile: [])
        XCTAssertNotNil(taken.keys["old"])
        taken.take("later", now: now.addingTimeInterval(200 * 86_400), stillInFile: ["new"])
        XCTAssertEqual(Set(taken.keys.keys), ["new", "later"])
    }

    /// By the project's id, the task's mark, the name; the task's words of today.
    func testWhereTheTimeCounts() throws {
        let area = Note(relativePath: "Areas/House.md", kind: .area, text: "---\ntitle: House\ntype: area\n---\n# House\n\n- [ ] Clean the gutter ^t0000beef\n")
        let index = NoteIndex(notes: [boat(), area])
        let end = try line("").end
        let byID = try index.home(of: line(#","project":"p-0123456789ab","projectTitle":"Old name","task":"Old words","taskID":"t0123abcd""#), now: end)
        XCTAssertEqual(byID?.title, "Sand the hull")
        XCTAssertEqual(byID?.place, "Boat")
        XCTAssertEqual(try index.home(of: line(#","task":"Clean","taskID":"t0000beef""#), now: end)?.place, "House")
        XCTAssertEqual(try index.home(of: line(#","task":"Sweep","projectTitle":"House""#), now: end)?.place, "House")
        let gone = try line(#","project":"p-ffffffffffff","projectTitle":"Kite","task":"Sew""#)
        XCTAssertNil(index.home(of: gone, now: end), "it may still come from iCloud")
        let late = index.home(of: gone, now: end.addingTimeInterval(2 * 86_400))
        XCTAssertEqual(late?.title, "Sew")
        XCTAssertNil(late?.place)
        XCTAssertNil(index.home(of: gone, now: end.addingTimeInterval(2 * 86_400), arriving: true))
        XCTAssertNotNil(index.home(of: gone, now: end.addingTimeInterval(8 * 86_400), arriving: true), "not for ever")
    }

    /// Both clocks at once count once; what only one of them measured is kept.
    func testOnlyTheMissingMinutesAreWritten() {
        func s(_ a: Int, _ b: Int, _ title: String = "Sand", _ place: String? = "Boat") -> WorkedSpan { WorkedSpan(start: a, end: b, title: title, place: place) }
        XCTAssertEqual(WorkLog.uncovered(s(60, 85), by: []), [s(60, 85)])
        XCTAssertEqual(WorkLog.uncovered(s(60, 85), by: [s(40, 70, "Paint")]), [s(70, 85)])
        XCTAssertEqual(WorkLog.uncovered(s(60, 85), by: [s(75, 80), s(62, 70)]), [s(60, 62), s(70, 75), s(80, 85)])
        XCTAssertEqual(WorkLog.uncovered(s(60, 85), by: [s(50, 90)]), [])
        XCTAssertEqual(WorkLog.uncovered(s(60, 85), by: [s(50, 90, "Sand", "Kite")]), [s(60, 85)], "another project's time is its own")
        XCTAssertEqual(WorkLog.uncovered(s(60, 85, "Sand", nil), by: [s(50, 70, "sand", nil), s(70, 90, "Paint", nil)]), [s(70, 85, "Sand", nil)])
    }

    /// Only one of the two names a place, or the task was renamed: the same words are the same work.
    func testTheSameWordsWithoutAPlaceAreTheSameWork() {
        let mine = WorkedSpan(start: 60, end: 85, title: "Sand", place: "Boat")
        XCTAssertEqual(WorkLog.uncovered(mine, by: [WorkedSpan(start: 60, end: 85, title: "Sand")]), [])
        XCTAssertEqual(WorkLog.uncovered(mine, by: [WorkedSpan(start: 60, end: 85, title: "Paint")]), [mine])
        XCTAssertEqual(WorkLog.uncovered(mine, by: [WorkedSpan(start: 60, end: 85, title: "Old")], alsoCalled: "Old"), [])
    }

    /// Real stretches, when PomoTimer sends them, are written as they were; odd ones are not used.
    func testRealStretches() throws {
        let runs = #","runs":[{"start":"2026-12-31T09:00:00Z","end":"2026-12-31T09:25:00Z"},{"start":"2026-12-31T09:35:00Z","end":"2026-12-31T10:00:00Z"}]"#
        let two = try line(runs, end: "2026-12-31T12:00:00Z", minutes: 50)
        XCTAssertEqual(WorkLog.spans(from: two.runs, title: "Sand", calendar: utc).map(\.span.line), ["- 09:00-09:25 Sand", "- 09:35-10:00 Sand"])
        XCTAssertFalse(two.overlaps([.init(start: two.end.addingTimeInterval(-3600), end: two.end)]))
        XCTAssertTrue(two.overlaps([.init(start: two.end.addingTimeInterval(-3 * 3600), end: two.end)]))
        XCTAssertEqual(try line(runs, minutes: 90).runs.count, 1, "they do not add up")
        XCTAssertEqual(try line(#","runs":"x""#).runs.count, 1)
    }

    /// Written on the day it ran, split at midnight, and never twice.
    func testItIsWrittenUnderWorkedOnce() throws {
        let vault = try Vault(rootURL: folder())
        let session = try line("", end: "2027-01-01T00:10:00Z")
        XCTAssertEqual(try vault.writePomodoro(session, title: "Sand", place: "Boat", calendar: utc), 25)
        XCTAssertEqual(try vault.writePomodoro(session, title: "Sand", place: "Boat", calendar: utc), 0)
        XCTAssertEqual(try vault.dailyNote(for: DateOnly("2026-12-31")!).workedSpans.map(\.line), ["- 23:45-24:00 Sand \u{B7} [[Boat]]"])
        XCTAssertEqual(try vault.dailyNote(for: DateOnly("2027-01-01")!).workedSpans.map(\.line), ["- 00:00-00:10 Sand \u{B7} [[Boat]]"])
    }
}
