import XCTest
@testable import ParagonCore

/// Audit release B, findings 4, 5, 6 and 17: a change to a note never takes other words with
/// it. One test per rule, named by what it guards.
final class NotesKeepWordsTests: XCTestCase {
    private var vault: Vault!

    override func setUpWithError() throws { vault = try makeTemporaryVault() }
    override func tearDown() { removeVault(vault) }

    private func daily(_ body: String) -> Note {
        Note(relativePath: "Calendar/20261228.md", kind: .daily, text: "---\ntype: daily\n---\n" + body)
    }

    private func project(_ body: String, path: String = "Projects/Garden.md") -> Note {
        Note(relativePath: path, kind: .project, text: "---\ntype: project\n---\n" + body)
    }

    private func block(_ start: Int, _ end: Int, _ title: String) -> PlanBlock {
        PlanBlock(start: start * 60, end: end * 60, title: title)
    }

    private func task(_ title: String, in note: Note) throws -> TaskItem {
        try XCTUnwrap(note.tasks.first { $0.title == title })
    }

    // MARK: 4 — the plan

    func testAPlanWriteKeepsEveryOtherLineUnderThePlan() {
        // An own template without another "## " heading, Windows line ends, no last line break.
        let start = daily("""
        # Monday

        ## Plan
        Keep it light.

        TB: 09:00-10:00 Dig
        Bring the spade
        - 13:00-14:00 Plant

        ```
        TB: 07:00-08:00 An example, not a block
        ```
        - [ ] Buy bulbs
        # Evening
        Last line
        """.replacingOccurrences(of: "\n", with: "\r\n"))
        XCTAssertEqual(start.planBlocks.map(\.title), ["Dig", "Plant"])

        // Added, and the first one moved behind the others: its own line goes along.
        let added = start.addingPlanBlock(block(11, 12, "Rest"))
        XCTAssertEqual(added.body, """
        # Monday

        ## Plan

        Keep it light.

        TB: 09:00-10:00 Dig
        Bring the spade

        TB: 11:00-12:00 Rest

        TB: 13:00-14:00 Plant

        ```
        TB: 07:00-08:00 An example, not a block
        ```
        - [ ] Buy bulbs
        # Evening
        Last line
        """)
        XCTAssertEqual(added.settingPlanBlocks(added.planBlocks).body, added.body, "writing it again changes nothing")
        let moved = added.settingPlanBlocks([block(15, 16, "Dig"), block(11, 12, "Rest"), block(13, 14, "Plant")])
        XCTAssertTrue(moved.body.contains("TB: 13:00-14:00 Plant\n\nTB: 15:00-16:00 Dig\nBring the spade\n\n```\n"))

        // Every block taken out: only the block lines are gone, each other line is there once.
        let empty = added.settingPlanBlocks([])
        XCTAssertTrue(empty.planBlocks.isEmpty)
        func words(_ note: Note) -> [String] { note.lines.filter { !$0.isEmpty } }
        XCTAssertEqual(words(empty), words(start).filter { DayPlan.block(in: $0) == nil || $0.contains("example") })
        XCTAssertEqual(words(empty.addingPlanBlock(block(9, 10, "Dig"))).count, words(empty).count + 1)
    }

    // MARK: 5 — moving a task

    private let garden = """
    ## Tasks

    - [ ] Fence >2026-12-30 ^tabc123
        Ask the neighbour first
    A line of its own
        - [ ] Posts

        ```
        - [ ] not a task
        ```
            - [ ] Concrete
    - [ ] Shed
    """

    func testATaskLeavesWithItsOwnLinesAndNoOther() throws {
        let note = project(garden)
        let fence = try task("Fence", in: note)
        var source = note
        let block = try XCTUnwrap(source.removeTaskBlock(for: fence))
        XCTAssertEqual(block, ["- [ ] Fence >2026-12-30 ^tabc123", "    Ask the neighbour first", "    - [ ] Posts", "",
                               "    ```", "    - [ ] not a task", "    ```", "        - [ ] Concrete"])
        XCTAssertEqual(source.body, "## Tasks\n\nA line of its own\n- [ ] Shed", "nothing else goes, no small step stays")

        // Undo: every line is back, once, and the small steps are the task's again.
        let taken = try XCTUnwrap(note.removingTaskBlock(for: fence))
        XCTAssertEqual(taken.note.body, source.body)
        var back = taken.note
        XCTAssertEqual(back.putBack(taken.record), .sameSpot)
        XCTAssertEqual(back.lines.sorted(), note.lines.sorted())
        XCTAssertEqual(back.subtasks(of: try task("Fence", in: back)).map(\.title), ["Posts"])

        // The next heading ends it, and so does a code block that is never closed.
        var open = project("- [ ] A\n    ```\nall the rest\n## Notes\n    text")
        XCTAssertEqual(open.removeTaskBlock(for: open.tasks[0]), ["- [ ] A"])
    }

    func testARefusedMoveNeverRemovesAStepThatWasNotCopied() throws {
        let source = try vault.save(project("## Tasks\n\n- [ ] Fence\n    - [ ] Posts\n"))
        let target = try vault.createNote(kind: .project, title: "Spring")
        // The other device adds a small step before the source is written.
        let url = vault.url(for: source.relativePath)
        let text = try String(contentsOf: url, encoding: .utf8) + "    - [ ] Paint\n"
        try text.write(to: url, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSinceNow: 60)], ofItemAtPath: url.path)

        let move = try vault.move(task: try task("Fence", in: source), from: source, to: target)
        XCTAssertTrue(move.leftInSource)
        XCTAssertEqual(try vault.loadNote(relativePath: source.relativePath).tasks.map(\.title), ["Fence", "Posts", "Paint"])
        XCTAssertTrue(move.target.tasks.map(\.title).contains("Posts"))
    }

    // MARK: 6 — a line that becomes a note

    func testALineTurnedIntoANoteTakesItsDateAndStepsAlong() throws {
        let inbox = project("""
        - [ ] Build a pond >2026-12-30 ^tabc123
            - [ ] Dig
        - [ ] Paint the shed #next ^tabc124

            Two coats
            - [ ] Buy paint
                - [ ] Pick a colour
        - [ ] Sweep ^tabc125
        """, path: "Inbox.md")
        func lines(_ title: String) throws -> [String] {
            try XCTUnwrap(inbox.linesForNoteOfItsOwn(from: try task(title, in: inbox)))
        }
        // It says more than its words: the line itself comes too.
        XCTAssertEqual(try lines("Build a pond"), ["- [ ] Build a pond >2026-12-30 ^tabc123", "    - [ ] Dig"])
        // Only words: they are the note's name, and what stood under them moves up.
        XCTAssertEqual(try lines("Paint the shed #next"), ["Two coats", "- [ ] Buy paint", "    - [ ] Pick a colour"])
        XCTAssertEqual(try lines("Sweep"), [])

        for kind in [ParaKind.project, .resource, .goal] {   // with and without "## Tasks" in the template
            let made = try vault.createNote(kind: kind, title: "Build a pond", taskLines: try lines("Build a pond"))
            let read = try vault.loadNote(relativePath: made.relativePath)
            XCTAssertEqual(read.tasks.suffix(2).map(\.title), ["Build a pond", "Dig"])
            XCTAssertEqual(read.tasks.suffix(2).first?.dueDate, DateOnly(year: 2026, month: 12, day: 30))
        }
        // The name is taken: it throws, and the note that has it is not touched.
        XCTAssertThrowsError(try vault.createNote(kind: .project, title: "Build a pond", taskLines: ["- [ ] Other"]))
        XCTAssertFalse(try vault.loadNote(relativePath: "Projects/Build a pond.md").body.contains("Other"))
    }

    // MARK: 17 — ticks from the widget

    private let noon = Date(timeIntervalSince1970: 1_798_000_000)

    private func tick(_ title: String, id: String? = nil) -> WidgetTick {
        WidgetTick(key: "k", notePath: "Projects/Garden.md", taskID: id, title: title, due: nil, at: noon)
    }

    func testAWidgetTickFindsItsNoteAfterARename() {
        let area = Note(relativePath: "Areas/Outdoors.md", kind: .area, text: "- [ ] Rake ^tabc123\n")
        let renamed = project("- [ ] Dig\n", path: "Projects/Yard.md").rememberingFormerPath("Projects/Garden.md")
        let index = NoteIndex(notes: [area, renamed])
        // By the task's id wherever it is, else by the path the project remembers.
        XCTAssertEqual(tick("Rake", id: "tabc123").home(here: nil, in: index)?.relativePath, "Areas/Outdoors.md")
        XCTAssertEqual(tick("Dig").home(here: nil, in: index)?.relativePath, "Projects/Yard.md")
        XCTAssertNil(WidgetTick.notMadeMessage([]))
        XCTAssertTrue(WidgetTick.notMadeMessage(["Rake"])?.contains("\u{201C}Rake\u{201D}") ?? false)
    }

    func testARepeatingTaskWithOnlyADeadlineIsTickedOnce() throws {
        let before = project("- [ ] Water @repeat(weekly) @deadline(2026-12-28)\n")
        let press = tick("Water")
        XCTAssertFalse(press.landed(before: before, after: before), "a refused save: try again")
        var after = before
        _ = after.complete(task: after.tasks[0], at: noon.addingTimeInterval(120))
        XCTAssertEqual(after.tasks.filter { !$0.isDone }.count, 1, "the next time looks just like it")
        XCTAssertTrue(press.landed(before: before, after: after))
        // The app was closed before the tick was cleared: it finds the task done and is quiet.
        XCTAssertEqual(press.outcome(in: after, notesStillArriving: false), .gone)
        XCTAssertTrue(press.isDone(in: after))
        // A press made after that is for the next time.
        var later = press
        later.at = noon.addingTimeInterval(600)
        guard case .tick = later.outcome(in: after, notesStillArriving: false) else { return XCTFail("the next time can be ticked") }
    }

    // MARK: Second review of 416

    func testALineWithATagIsNoHeading() throws {
        let note = project("- [ ] Fence\n  #idea think\n  # not a heading here\n  - [ ] Posts\n# Later\n  - [ ] Other\n")
        XCTAssertEqual(note.taskBlock(for: note.tasks[0]),
                       ["- [ ] Fence", "  #idea think", "  # not a heading here", "  - [ ] Posts"])
        XCTAssertEqual(note.subtasks(of: note.tasks[0]).map(\.title), ["Posts"])
        XCTAssertNil(try task("Other", in: note).parentLineIndex, "a real heading still ends it")
    }

    func testHisOwnLinesWithATimeStayHisText() {
        let start = daily("""
        ## Plan
        - 09:00-10:00 Dig
        Bring the spade
            - 09:30-09:45 Tea
        13:00 - 14:00 Plant

        - [ ] Call
            - 10:00-11:00 Anna
        - 16:00-17:00 Talked to Ben
        ### Journal
        - 14:00-15:00 Lunch
        TB: 18:00-19:00 Rake
        """)
        XCTAssertEqual(start.planBlocks.map(\.title), ["Dig", "Plant", "Rake"])
        let his = ["Bring the spade", "    - 09:30-09:45 Tea", "- [ ] Call", "    - 10:00-11:00 Anna",
                   "- 16:00-17:00 Talked to Ben", "### Journal", "- 14:00-15:00 Lunch"]
        // Every kind of plan write: what is read back is what was asked for, and his lines are
        // there once, whatever moves or goes.
        let dig = block(9, 10, "Dig"), plant = block(13, 14, "Plant"), rake = block(18, 19, "Rake")
        for wanted in [[dig, plant, rake], [dig, plant], [plant, rake], [dig], [], [dig, block(20, 21, "Plant"), rake],
                       [block(22, 23, "Dig"), plant, rake], [dig, plant, rake, block(7, 8, "New")]] {
            var note = start
            for _ in 0..<2 {
                note = note.settingPlanBlocks(wanted)
                XCTAssertEqual(note.planBlocks.map(\.title), wanted.sorted { $0.start < $1.start }.map(\.title))
                let text = note.lines.filter { !$0.isEmpty && $0 != "## Plan" && !$0.hasPrefix("TB:") }
                XCTAssertEqual(text.sorted(), his.sorted())
            }
            // And when the plan is emptied after that, no line of his turns into a block.
            XCTAssertEqual(note.settingPlanBlocks([]).planBlocks, [])
        }
    }

    func testATickOnABrokenNoteGivesUpAfterADayAndAnArrivingOneWaits() {
        let press = tick("Rake")
        let late = noon.addingTimeInterval(5 * 86_400)
        XCTAssertEqual(press.outcome(in: nil, notesStillArriving: false, noteUnreadable: true, now: late), .wait,
                       "the day counts from the first failed read, not from the press")
        let marked = press.markingUnreadable(true, now: late).markingUnreadable(true, now: late.addingTimeInterval(90_000))
        XCTAssertEqual(marked.unreadableSince, late)
        XCTAssertEqual(marked.outcome(in: nil, notesStillArriving: true, noteUnreadable: true, now: late.addingTimeInterval(80_000)), .wait)
        XCTAssertEqual(marked.outcome(in: nil, notesStillArriving: true, noteUnreadable: true, now: late.addingTimeInterval(90_000)), .gone)
        XCTAssertEqual(marked.outcome(in: nil, notesStillArriving: true, now: late.addingTimeInterval(90_000)), .wait)
        XCTAssertNil(marked.markingUnreadable(false).unreadableSince)
    }

    func testUndoOfANewNoteSeesWordsThatAreNotSaved() {
        let editors = OpenEditors()
        var unsaved = true
        editors.open(UUID(), flush: {}, unsavedPlace: { unsaved ? "Projects/Pond.md" : nil })
        XCTAssertTrue(editors.holdsUnsaved("Projects/Pond.md"))
        XCTAssertFalse(editors.holdsUnsaved("Projects/Other.md"))
        unsaved = false
        XCTAssertFalse(editors.holdsUnsaved("Projects/Pond.md"))
        var shelf = UnsavedWordsShelf()
        shelf.keep(UnsavedWords(place: "Projects/Pond.md", text: "a", startedFrom: "", root: "/notes"))
        XCTAssertTrue(shelf.holds("Projects/Pond.md", in: "/notes"))
        XCTAssertFalse(shelf.holds("Projects/Pond.md", in: "/other"))
        XCTAssertEqual(UndoWording.noteUnmade(title: "Pond", backIn: "Inbox"),
                       "\u{201C}Pond\u{201D} is back in \u{201C}Inbox\u{201D}, and its own note is removed.")
    }
}
