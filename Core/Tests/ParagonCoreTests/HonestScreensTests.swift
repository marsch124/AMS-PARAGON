import XCTest
@testable import ParagonCore

/// The audit findings of the lane "honest screens" (25 December 2026): 26, 27, 32, 41, 43, 46
/// and 48. One small test for each rule.
final class HonestScreensTests: XCTestCase {
    private var utc: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    private func day(_ text: String) -> DateOnly { DateOnly(text)! }
    private func moment(_ text: String) -> Date { ISO8601DateFormatter().date(from: text)! }
    private func project(_ body: String) -> Note {
        Note(relativePath: "Projects/Boat.md", kind: .project, text: "---\ntitle: Boat\n---\n" + body)
    }

    // MARK: 26

    func testDueByTodayCountsADeadlineLikeTheListDoes() {
        let today = day("2026-03-10")
        let index = NoteIndex(notes: [project("""
        - [ ] Send the form @deadline(2026-03-10)
        - [ ] Paint the hull >2026-03-20 @deadline(2026-03-09)
        - [ ] Buy rope >2026-03-11
        """)])
        XCTAssertEqual(index.sidebarCounts(today: today, config: VaultConfig()).dueByToday, 2)
        XCTAssertEqual(index.openTasks(dueOnOrBefore: today).count, 2)
    }

    // MARK: 27

    func testNextFreeTimeSaysNothingWhenThePlanWasNotSaved() {
        let slot = DayPlan.FreeSlot(start: 600, endsAfterWorkday: false)
        XCTAssertNil(DayPlan.nextFreeMessage(slot, written: false, workdayEnds: 1020))
        XCTAssertEqual(DayPlan.nextFreeMessage(slot, written: true, workdayEnds: 1020), "Added to your plan at 10:00.")
        XCTAssertNotNil(DayPlan.nextFreeMessage(nil, written: false, workdayEnds: 1020), "no room is still said")
    }

    // MARK: 32

    func testArrangingANoteDoesNotMakeItLookChanged() {
        let changed = moment("2026-01-01T08:00:00Z")
        var note = project("Words\n")
        note.modifiedAt = changed

        var arranged = note.markingArranged(at: moment("2026-03-01T10:00:00Z"))
        arranged.modifiedAt = moment("2026-03-01T10:00:01Z")   // what the save gives the file
        XCTAssertEqual(arranged.contentChangedAt, changed)

        // Read again from the file, and arranged a second time: still the first day.
        var again = Note(relativePath: note.relativePath, kind: .project, text: arranged.text, modifiedAt: arranged.modifiedAt)
            .markingArranged(at: moment("2026-03-05T10:00:00Z"))
        again.modifiedAt = moment("2026-03-05T10:00:00Z")
        XCTAssertEqual(again.contentChangedAt, changed)
        let health = NoteIndex(notes: [again]).health(of: again, today: day("2026-03-06"), config: VaultConfig(), calendar: utc)
        XCTAssertEqual(health.daysSinceModified, 64)

        // A real change, by anyone, has a later date and counts at once.
        again.modifiedAt = moment("2026-03-05T10:01:00Z")
        XCTAssertEqual(again.contentChangedAt, again.modifiedAt)
    }

    // MARK: 41

    func testARepeatOnThe31stComesBackToThe31st() throws {
        var task = try XCTUnwrap(TaskParser.parse(line: "- [ ] Pay rent >2026-01-31 @repeat(monthly)"))
        var lines: [String] = []
        for done in ["2026-01-31", "2026-02-28", "2026-03-31", "2026-04-30"] {
            let next = try XCTUnwrap(task.nextOccurrence(completedOn: day(done), calendar: utc))
            lines.append(next.serialized)
            task = try XCTUnwrap(TaskParser.parse(line: next.serialized))
        }
        XCTAssertEqual(lines, [
            "- [ ] Pay rent >2026-02-28 @repeat(monthly) @repeat(day 31)",
            "- [ ] Pay rent >2026-03-31 @repeat(monthly)",
            "- [ ] Pay rent >2026-04-30 @repeat(monthly) @repeat(day 31)",
            "- [ ] Pay rent >2026-05-31 @repeat(monthly)",
        ])
        let short = try XCTUnwrap(TaskParser.parse(line: lines[0]))
        XCTAssertEqual(short.title, "Pay rent", "the title, which Reminders gets, knows nothing of it")
        // Moved by hand, or given another rule, the old wish is gone.
        var moved = short
        moved.dueDate = day("2026-03-02")
        XCTAssertEqual(moved.serialized, "- [ ] Pay rent >2026-03-02 @repeat(monthly)")
        var weekly = short
        weekly.repeatRule = RepeatRule("weekly")
        XCTAssertEqual(weekly.serialized, "- [ ] Pay rent >2026-02-28 @repeat(weekly)")

        // 29 February, and a rule that is only wrongly typed stays as typed.
        task = try XCTUnwrap(TaskParser.parse(line: "- [ ] Leap >2028-02-29 @repeat(yearly)"))
        for year in 2028...2031 {
            task = try XCTUnwrap(task.nextOccurrence(completedOn: day("\(year)-03-01"), calendar: utc))
            task = try XCTUnwrap(TaskParser.parse(line: task.serialized))
        }
        XCTAssertEqual(task.dueDate, day("2032-02-29"))
        XCTAssertEqual(TaskParser.parse(line: "- [ ] Odd @repeat(day 31)")?.serialized, "- [ ] Odd @repeat(day 31)")
    }

    func testUndoOfAMoveGivesTheWantedDayBack() throws {
        let note = project("- [ ] Pay rent >2026-02-28 @repeat(monthly) @repeat(day 31)\n")
        let ref = TaskRef(notePath: note.relativePath, noteTitle: note.title, task: note.tasks[0])
        var moved = note
        moved.replace(task: ref.task.settingDueDate(day("2026-03-05")))
        XCTAssertFalse(moved.body.contains("day 31"))
        XCTAssertEqual(moved.undoingDateMoves([MovedTask(ref: ref, to: day("2026-03-05"))]).note.body, note.body)
    }

    func testOpeningATickedRepeatAgainTakesOnlyTheUntouchedNextLineOut() throws {
        let start = project("- [ ] Water the plants >2026-03-01 @repeat(weekly)\n    - [ ] Balcony\n- [ ] Other\n")
        var note = start
        let when = Date()
        note.complete(task: note.tasks[0], at: when)
        let ticked = note
        XCTAssertEqual(note.tasks.filter { $0.title == "Water the plants" }.count, 2)
        XCTAssertEqual(note.reopen(task: note.tasks[0]), true)
        XCTAssertEqual(note.body, start.body)

        // The same from the box in the text.
        XCTAssertEqual(TaskBox.toggled(ticked.body, at: 3), start.body)

        // A sync gave the next line an id: still untouched. He changed it: it stays.
        var synced = ticked
        synced.lines[2] += " ^t0a1b2c"   // build 425: it stands after the step
        XCTAssertEqual(synced.reopen(task: synced.tasks[0]), true)
        var touched = ticked
        touched.lines[2] += " @person(Anna)"
        XCTAssertEqual(touched.reopen(task: touched.tasks[0]), false)
        XCTAssertEqual(touched.tasks.filter { $0.title == "Water the plants" }.count, 2)
    }

    // MARK: 43

    func testAMovedNoteIsFoundUnderItsNewPath() {
        var moves = NoteMoves()
        moves.record(from: "Projects/A.md", to: "Projects/B.md")
        moves.record(from: "Projects/B.md", to: "Archive/Projects/B.md")
        XCTAssertEqual(moves.current("Projects/A.md") { $0 == "Archive/Projects/B.md" }, "Archive/Projects/B.md")
        XCTAssertEqual(moves.current("Projects/A.md") { _ in true }, "Projects/A.md", "a new note took the old name")
        XCTAssertEqual(moves.current("Projects/A.md") { _ in false }, "Projects/A.md")
        // Renamed back again: no circle.
        moves.record(from: "Archive/Projects/B.md", to: "Projects/A.md")
        XCTAssertEqual(moves.current("Projects/B.md") { $0 == "Projects/A.md" }, "Projects/A.md")
    }

    // MARK: 46

    func testAFileThatIsNotUTF8IsShownButNeverWritten() throws {
        let vault = try makeTemporaryVault()
        defer { removeVault(vault) }
        let url = vault.url(for: "Projects/Old.md")
        let bytes = Data("# Old\nK".utf8) + Data([0xF6]) + Data("p\n".utf8)
        try bytes.write(to: url)
        let note = try vault.loadNote(relativePath: "Projects/Old.md")
        XCTAssertTrue(note.body.contains("Köp"))
        XCTAssertTrue(note.isOnlyForReading)
        XCTAssertFalse(note.isSyncEnabled)
        XCTAssertThrowsError(try vault.save(note, force: true))
        XCTAssertThrowsError(try vault.archive(note))
        XCTAssertThrowsError(try vault.rename(note, to: "New"))
        XCTAssertEqual(try Data(contentsOf: url), bytes)
    }

    func testFrontMatterKeepsEveryLineNobodyChanged() {
        let head = """
        ---
        title: 'Boat'
        summary: |
          First line: with a colon

            second line
        tags:
          # the ones that matter
          - sea
          - "summer"
        status: active
        goal: One
        goal: Two
        people:
          - name: Anna
            role: skipper
        ---

        """
        var (front, body) = Frontmatter.parse(head + "Body")
        XCTAssertEqual(front.serialized() + body, head + "Body")
        XCTAssertEqual(front.string("summary"), "First line: with a colon second line")
        XCTAssertEqual(front.string("goal"), "Two")
        XCTAssertEqual(front.list("tags"), ["sea", "summer"])

        // Only what is changed is written anew; the comment in the list stays.
        front.set("status", "done")
        front.set("title", "Boat")
        XCTAssertEqual(front.serialized(), head.replacingOccurrences(of: "status: active", with: "status: done"))
        front.set("tags", list: ["sea"])
        XCTAssertTrue(front.serialized().contains("\ntags: [sea]\n  # the ones that matter\nstatus: done\n"))
        front.remove("goal")
        XCTAssertFalse(front.serialized().contains("goal:"), "no earlier line comes back to life")

        let empty = "---\n---\nBody"
        XCTAssertEqual(Note(relativePath: "Projects/E.md", kind: .project, text: empty).text, empty)
    }

    func testWindowsLineEndsStay() throws {
        let vault = try makeTemporaryVault()
        defer { removeVault(vault) }
        let url = vault.url(for: "Projects/Win.md")
        try Data("---\r\ntitle: Win\r\n---\r\n- [ ] One\r\n".utf8).write(to: url)
        var note = try vault.loadNote(relativePath: "Projects/Win.md")
        XCTAssertFalse(note.text.contains("\r\n"))
        note.text = note.text + "- [ ] Two\n"   // as the editor hands it in
        try vault.save(note)
        XCTAssertEqual(try Data(contentsOf: url), Data("---\r\ntitle: Win\r\n---\r\n- [ ] One\r\n- [ ] Two\r\n".utf8))
    }

    func testARowKeepsItsIdentityWhenALineIsAddedAbove() {
        func ids(_ body: String) -> [String: String] {
            let note = project(body)
            return Dictionary(uniqueKeysWithValues: note.tasks.map {
                ("\($0.title)/\($0.dueDate?.description ?? "")", TaskRef(notePath: note.relativePath, noteTitle: "", task: $0).id)
            })
        }
        let before = ids("- [ ] Rope\n- [ ] Call >2026-03-01\n- [ ] Call >2026-03-02\n")
        let after = ids("- [ ] New\n- [ ] Rope ^t0a1b2c\n- [ ] Call >2026-03-01\n- [ ] Call >2026-03-02\n")
        XCTAssertEqual(Set(before.values).count, 3)
        for (key, id) in before { XCTAssertEqual(after[key], id) }
    }

    // MARK: 48

    func testAWaitingCaptureIsFiledExactlyOnce() {
        var filed: [String?] = []
        let editors = OpenEditors()
        let id = UUID()
        let capture = WaitingCapture { place in
            editors.close(id)
            editors.flushAll()   // filing writes the open editors itself
            filed.append(place)
        }
        editors.open(id) { capture.finish(at: nil) }
        editors.flushAll()                // the app goes to the background
        capture.finish(at: "Harbour")     // the place comes too late
        XCTAssertEqual(filed, [nil])
        XCTAssertEqual(editors.count, 0)
    }

    func testShortCardsCloseTogetherStandSideBySide() {
        let nine = moment("2026-03-01T09:00:00Z")
        func span(_ from: Double, _ to: Double) -> (start: Date, end: Date) {
            (nine.addingTimeInterval(from * 60), nine.addingTimeInterval(to * 60))
        }
        let places = ScheduleLanes.places(for: [span(0, 5), span(10, 40), span(60, 90)], shortest: 26 * 60)
        XCTAssertEqual(places.map(\.lane), [0, 1, 0])
        XCTAssertEqual(places.map(\.lanes), [2, 2, 1])
    }

    func testARemovedStandardTemplateStaysRemoved() throws {
        let vault = try makeTemporaryVault()
        defer { removeVault(vault) }
        let name = try XCTUnwrap(Templates.defaults.first).0
        let url = vault.templatesURL.appendingPathComponent("\(name).md")
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path), "a new folder gets them")
        try FileManager.default.removeItem(at: url)
        try Vault(rootURL: vault.rootURL).bootstrap()
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }

    // MARK: The second look

    private func inbox(_ body: String) -> Note {
        Note(relativePath: "Inbox.md", kind: .inbox, text: "# Inbox\n\n" + body)
    }
    private func row(_ note: Note, _ at: Int) -> String {
        TaskRef(notePath: note.relativePath, noteTitle: "", task: note.tasks[at]).id
    }

    func testAPickFollowsALineWhoseWordsChange() {
        let before = inbox("- [ ] Buy milk\n- [ ] Buy rope\n- [ ] Buy milk\n")
        let renamed = inbox("- [ ] Buy oats\n- [ ] Buy rope\n- [ ] Buy milk\n")
        let moves = RowIdentity.changes(from: before, to: renamed)
        XCTAssertEqual(moves[row(before, 0)], row(renamed, 0))
        XCTAssertNil(moves[row(before, 1)], "an untouched line keeps its identity")
        XCTAssertEqual(moves[row(before, 2)], row(renamed, 2), "the twin is now the only one with its words")

        // Tagged, with a new line above it at the same time: found by its id.
        let marked = inbox("- [ ] Call Kim ^tabc123\n")
        let tagged = inbox("- [ ] New line\n- [ ] Call Kim #next ^tabc123\n")
        XCTAssertEqual(RowIdentity.changes(from: marked, to: tagged)[row(marked, 0)], row(tagged, 1))

        // Two lines that changed places are the same two lines.
        let swapped = inbox("- [ ] Buy rope\n- [ ] Buy milk\n- [ ] Buy milk\n")
        XCTAssertNil(RowIdentity.changes(from: before, to: swapped)[row(before, 1)])
    }

    func testAStoredShortcutStillFindsItsTask() {
        let index = NoteIndex(notes: [project("- [ ] Paint the hull ^tabc123\n- [ ] Buy rope\n- [ ] Buy rope\n")])
        XCTAssertEqual(index.openTask(storedAs: "t:tabc123")?.task.title, "Paint the hull")
        XCTAssertEqual(index.openTask(storedAs: "l:Projects/Boat.md#0#Paint the hull")?.task.id, "tabc123",
                       "stored before the first sync gave it an id")
        XCTAssertNotNil(index.openTask(storedAs: "l:Projects/Boat.md#14#Paint the hull"), "an older build's line number")
        XCTAssertNil(index.openTask(storedAs: "l:Projects/Boat.md#14#Buy rope"), "two of them: never a guess")
    }

    func testTodayShowsAndCountsEachTaskOnce() {
        let today = day("2026-03-10")
        let daily = Note(relativePath: "Calendar/20260310.md", kind: .daily, text: """
        # 2026-03-10
        - [ ] Plain line
        - [ ] !! Important line
        - [ ] Due today >2026-03-10
        - [ ] Send the form @deadline(2026-03-10)
        - [ ] Later >2026-03-20
        """)
        let index = NoteIndex(notes: [daily, project("- [ ] !! Late form @deadline(2026-03-09)\n- [ ] Buy rope #next\n")])
        // Build 424: the task lists, without Next actions (a project's row is its summary).
        let lists = TodayTasks(index: index, today: today)
        let all = lists.allLists.flatMap { $0 }
        XCTAssertEqual(Set(all.map(\.id)).count, all.count, "no task twice")
        XCTAssertEqual(lists.fromTodayNote.count, 2)
        XCTAssertEqual(lists.count, 5)
        XCTAssertEqual(index.sidebarCounts(today: today, config: VaultConfig()).today, lists.count)
    }

    func testSmallStepsAreNotCountedAsInboxLines() {
        XCTAssertEqual(inbox("- [ ] Plan the trip\n    - [ ] Book the boat\n- [ ] Buy rope\n").awaitingTasks().count, 2)
    }

    func testOnlyMovedTasksAreCountedAndNoneGivesTheReason() {
        XCTAssertEqual(MovedWords.message(moved: 2, alreadyThere: 1, notFound: 0), "2 tasks moved.")
        XCTAssertEqual(MovedWords.message(moved: 1, alreadyThere: 0, notFound: 1, custom: "Moved to tomorrow."),
                       "Moved to tomorrow. 1 was not found.")
        XCTAssertTrue(MovedWords.message(moved: 0, alreadyThere: 1, notFound: 0, custom: "Moved to tomorrow.").hasPrefix("Nothing was moved"))
        XCTAssertTrue(MovedWords.message(moved: 0, alreadyThere: 0, notFound: 1).hasPrefix("Not moved"))
    }

    func testARestoreCanBeCancelledOnlyBeforeItCopies() {
        XCTAssertTrue(RestoreStage.waitingForBackup.mayCancel)
        XCTAssertFalse(RestoreStage.copying.mayCancel)
        XCTAssertFalse(RestoreStage.takingLong.mayCancel)
        XCTAssertTrue(RestoreStage.takingLong.detail(quits: true).contains("quit PARAGON and open it again"))
    }

    // MARK: The last review of 416

    func testOnlyEditorsWithRefusedWordsTryAgain() {
        let editors = OpenEditors()
        var shelf = UnsavedWordsShelf()
        let refused = UUID(), typing = UUID()
        var wrote: [String] = []
        editors.open(refused, flush: { wrote.append("refused") })
        editors.open(typing, flush: { wrote.append("typing") })
        shelf.hold(UnsavedWords(place: "Projects/Boat.md", text: "b", startedFrom: "a", root: "/notes"), by: refused)
        XCTAssertEqual(shelf.holders(in: "/notes"), [refused: "Projects/Boat.md"])
        XCTAssertTrue(shelf.holders(in: "/other").isEmpty)
        editors.flush(Set(shelf.holders(in: "/notes").keys))
        XCTAssertEqual(wrote, ["refused"])
        shelf.release(refused)
        XCTAssertTrue(shelf.holders(in: "/notes").isEmpty)
    }

    func testThePageDrawsOnlyTheBlocksThatPlanCounts() {
        let note = Note(relativePath: "Calendar/20260310.md", kind: .daily, text: """
        ---
        title: A day
        ---
        # Tuesday
        - 07:00-07:30 Not under the plan
        ## Plan
        TB: 09:00-10:00 Write the offer
        10:00-11:00 Call Kim

        A line of the journal.
        - 14:00-15:00 Lunch by the harbour
        ## Worked
        - 09:02-09:54 Write the offer
        """)
        let drawn = DayPlan.blocksByLine(in: note)
        XCTAssertEqual(drawn.sorted { $0.key < $1.key }.map(\.value.title), ["Write the offer", "Call Kim"])
        XCTAssertEqual(drawn.count, DayPlan.blocks(in: note).count)
        for (line, block) in drawn { XCTAssertTrue(note.lines[line].hasSuffix(block.title)) }
    }

    func testWaitingCountsOnlyWhileTheAppIsInFront() {
        var patience = FrontPatience(limit: 2)
        patience.waited(1, inFront: true)
        patience.waited(600, inFront: false)
        XCTAssertFalse(patience.isOver, "a locked iPhone is not a restore that takes long")
        patience.waited(1, inFront: true)
        XCTAssertTrue(patience.isOver)
    }
}
