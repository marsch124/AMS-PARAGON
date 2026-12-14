import XCTest
@testable import ParagonCore

/// Build 405: **Record notes** on a calendar event — the project, the brief, the words, the filing.
final class MeetingContextTests: XCTestCase {
    func testTheProjectIsFoundFromTheMeetingsName() {
        let projects = ["Run a 10k", "Website relaunch", "Website", "Garden shed"]
        XCTAssertEqual(MeetingProject.match(name: "website RELAUNCH", projects: projects), 1)
        // The project's name inside the meeting's name: the longest project wins.
        XCTAssertEqual(MeetingProject.match(name: "Website relaunch: weekly call", projects: projects), 1)
        XCTAssertEqual(MeetingProject.match(name: "Website check", projects: projects), 2)
        // The meeting's name inside one project's name only.
        XCTAssertEqual(MeetingProject.match(name: "Shed", projects: projects), 3)
        XCTAssertNil(MeetingProject.match(name: "Relaunch", projects: projects + ["Shop relaunch"]))
        // Whole words only, and never on a name too short to mean anything.
        XCTAssertNil(MeetingProject.match(name: "Websites of others", projects: ["Garden shed", "Run a 10k"]))
        XCTAssertNil(MeetingProject.match(name: "1:1", projects: projects))
        XCTAssertNil(MeetingProject.match(name: "Dentist", projects: projects))
    }

    func testTheBriefIsThreeLinesFromEarlierNotes() {
        func note(_ path: String, _ body: String, daysAgo: Double) -> Note {
            Note(relativePath: path, kind: .resource, body: body, modifiedAt: Date(timeIntervalSince1970: 1_000_000 - daysAgo * 86_400))
        }
        let notes = [
            note("Resources/Old call.md", "# Old call\n\n- [ ] Ask about the budget for the website relaunch\nSecond line on the Website Relaunch here\n", daysAgo: 9),
            note("Resources/Brand guide.md", "## Website relaunch\n\nThe [[Website relaunch]] keeps the old tone.\n", daysAgo: 2),
            note("Projects/Website relaunch.md", "# Website relaunch\n\nThe weekly call moved to Thursday.\nWebsite relaunch is on track.\n", daysAgo: 1),
            note("Resources/Other.md", "Nothing about it.\n", daysAgo: 0),
        ]
        let lines = MeetingBrief.lines(for: "Weekly call", project: "Website relaunch", in: notes)
        XCTAssertEqual(lines, [
            "Website relaunch: The weekly call moved to Thursday.",      // the project's own note: the meeting's name only
            "Brand guide: The Website relaunch keeps the old tone.",      // newest first, headings left out
            "Old call: Ask about the budget for the website relaunch",    // one line from each note first
        ])
        XCTAssertEqual(MeetingBrief.lines(for: "Dentist", in: notes), [])
        XCTAssertEqual(MeetingBrief.lines(for: "1:1", in: notes), [])
        let long = note("Resources/Long.md", "Dentist " + String(repeating: "word ", count: 60), daysAgo: 0)
        let cut = MeetingBrief.lines(for: "Dentist", in: [long])
        XCTAssertEqual(cut.count, 1)
        XCTAssertTrue(cut[0].hasSuffix("…"))
        XCTAssertLessThanOrEqual(cut[0].count, "Long: ".count + MeetingBrief.longest + 1)
    }

    func testTheWordsOnThePage() {
        var meeting = MeetingContext(name: "Weekly call")
        XCTAssertEqual(meeting.peopleLine, "No one else is invited.")
        XCTAssertEqual(meeting.briefLines, ["Nothing earlier about this meeting."])
        XCTAssertEqual(meeting.goesToLine, "Goes to: Inbox")
        XCTAssertNil(meeting.noteLine)
        meeting.people = ["Anna Berg", "Lars Ek", "Mia Holm", "Ola Lind", "Per Nyman", " "]
        meeting.projectTitle = "Website relaunch"
        meeting.brief = ["Old call: Ask about the budget"]
        XCTAssertEqual(meeting.peopleLine, "With Anna Berg, Lars Ek, Mia Holm, Ola Lind + 1 more")
        XCTAssertEqual(meeting.briefLines, ["Old call: Ask about the budget"])
        XCTAssertEqual(meeting.goesToLine, "Goes to: Website relaunch")
        XCTAssertEqual(MeetingContext.goesToLine(project: nil, intoToday: true), "Goes to: Today")
        XCTAssertEqual(VoiceCardWords.heading(.listening, project: "Website relaunch"), "Listening · Website relaunch")
        XCTAssertEqual(VoiceCardWords.heading(.saved, project: "Website relaunch"), "Saved to Website relaunch")
        XCTAssertEqual(VoiceCardWords.heading(.saved, intoToday: true, project: "Website relaunch"), "Saved to today's note")
        XCTAssertEqual(VoiceLivePage.recordedLine(length: "5:00", intoToday: false, project: "Website relaunch"),
                       "Recorded 5:00 · saved to Website relaunch")
    }

    func testAMeetingFromTheCalendarIsFiledInItsProject() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("paragon-meeting-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let vault = try Vault(rootURL: root)
        let folder = try XCTUnwrap(vault.config.folder(for: .project))
        let path = "\(folder)/Website relaunch.md"
        try vault.save(Note(relativePath: path, kind: .project,
                            text: "---\ntitle: Website relaunch\ntype: project\n---\n# Website relaunch\n\n## Tasks\n\n## Notes\n"))
        var thought = VoiceThought(transcript: "We agreed on the new hosting. Anna sends the quote on Friday.",
                                   title: "Weekly call", tasks: ["Send the quote"], recordedAt: Date(), duration: 300)
        thought.meeting = MeetingContext(name: "Weekly call", people: ["Anna Berg"], projectTitle: "Website relaunch", projectPath: path)
        XCTAssertTrue(thought.isMeeting, "five minutes, but recorded from the calendar")
        let filed = try vault.fileVoiceThoughtNote(thought, project: path)
        let text = try vault.loadNote(relativePath: filed.path).text
        XCTAssertTrue(text.contains("\nMeeting note · "))
        XCTAssertTrue(text.contains("\nWith: Anna Berg\n"))
        XCTAssertTrue(text.contains("related: [Website relaunch]"))
        XCTAssertTrue(text.contains("\n## Actions\n"))
        let project = try vault.loadNote(relativePath: path).text
        XCTAssertTrue(project.contains("Send the quote"))
        XCTAssertTrue(project.contains("[[Weekly call]] — meeting, 5:00"))
        XCTAssertFalse(try vault.inboxNote().text.contains("Weekly call"))
        // A project that is gone: the Inbox, as before.
        thought.title = "Second call"
        _ = try vault.fileVoiceThoughtNote(thought, project: "\(folder)/Gone.md")
        XCTAssertTrue(try vault.inboxNote().text.contains("[[Second call]]"))
    }
}
