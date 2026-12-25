import XCTest
@testable import ParagonCore

/// Audit findings 37, 38 and 39: the same answers, worked out once per change of the notes
/// instead of at every redraw. Each test sets the quick way beside the plain, slow way it
/// replaces and asks for the very same answer. All notes here are invented.
final class QuickerScreensTests: XCTestCase {

    // MARK: Invented notes

    /// A folder of invented notes: goals, projects, areas, resources and daily notes that
    /// point at each other, with tasks, tags and finished tasks.
    static func inventedNotes(_ count: Int) -> [Note] {
        var notes: [Note] = []
        let words = ["garden", "boat", "kitchen", "choir", "bicycle", "letter", "window", "harbour", "lamp", "orchard"]
        func word(_ i: Int) -> String { words[i % words.count] }
        func day(_ i: Int) -> String {
            String(format: "2026-%02d-%02d", 1 + (i / 28) % 12, 1 + i % 28)
        }
        let aspirations = 2, goals = max(4, count / 150), areas = max(3, count / 60), projects = max(6, count / 10)
        for i in 0..<aspirations {
            notes.append(Note(relativePath: "Goals/Aspiration \(i).md", kind: .goal,
                              text: "---\ntype: goal\nhorizon: life\n---\n# Aspiration \(i)\n\nA \(word(i)) life.\n"))
        }
        for i in 0..<goals {
            notes.append(Note(relativePath: "Goals/Goal \(i).md", kind: .goal,
                              text: "---\ntype: goal\nhorizon: year\ngoal: Aspiration \(i % aspirations)\ntarget: 2027-06-30\n---\n# Goal \(i)\n\nAbout the \(word(i)).\n"))
        }
        for i in 0..<areas {
            notes.append(Note(relativePath: "Areas/Area \(i).md", kind: .area,
                              text: "---\ntype: area\ngoal: Goal \(i % goals)\ntags: [\(word(i))]\n---\n# Area \(i)\n\n- [ ] Look after the \(word(i)) #\(word(i + 1))\n"))
        }
        for i in 0..<projects {
            var text = "---\ntype: project\narea: Area \(i % areas)\n"
            if i % 3 != 0 { text += "goal: Goal \(i % goals)\n" }
            if i % 7 == 0 { text += "related: [Resource \(i)]\n" }
            text += "---\n# Project \(i)\n\nSee [[Resource \(i + 1)]] and [[Area \(i % areas)|the area]].\n\n"
            text += "- [ ] Order the \(word(i)) >\(day(i)) #\(word(i + 2))\n"
            text += "- [ ] Paint the \(word(i + 3)) !!\n"
            text += "- [x] Measure the \(word(i + 4)) @done(\(day(i + 5)) 10:00)\n"
            notes.append(Note(relativePath: "Projects/Project \(i).md", kind: .project, text: text))
        }
        let dailies = count / 3
        for i in 0..<dailies {
            let name = String(format: "%04d-%02d-%02d", 2024 + i / 336, 1 + (i / 28) % 12, 1 + i % 28)
            var text = "# \(name)\n\nWorked on [[Project \(i % projects)]] by the \(word(i)).\n\n"
            text += "- [ ] Water the \(word(i + 1))\n- [x] Sweep the \(word(i + 2)) @done(\(name) 18:00)\n"
            notes.append(Note(relativePath: "Calendar/\(name).md", kind: .daily, text: text))
        }
        var i = 0
        while notes.count < count {
            let text = "---\ntype: resource\ntags: [\(word(i)), reading]\n---\n# Resource \(i)\n\n"
                + String(repeating: "A long page about the \(word(i)) and the \(word(i + 1)), with nothing to do in it. ", count: 12)
                + "\n\nBelongs to [[project \(i % projects)]] and [[Goal \(i % goals)#Why]]. Not written yet: [[Idea \(i)]].\n"
            notes.append(Note(relativePath: "Resources/Resource \(i).md", kind: .resource, text: text))
            i += 1
        }
        return notes
    }

    /// The way the app found "linked from" before: every note's lines and links read again,
    /// twice, for every question.
    static func linkedFromThePlainWay(_ target: Note, in index: NoteIndex) -> [Note] {
        let title = target.displayTitle
        var result = index.backlinks(to: target)
        for candidate in index.notes where !result.contains(where: { $0.relativePath == candidate.relativePath }) {
            guard candidate.relativePath != target.relativePath,
                  WikiLinks.titles(in: candidate.text).contains(where: { $0.localizedCaseInsensitiveCompare(title) == .orderedSame })
            else { continue }
            result.append(candidate)
        }
        return result
    }

    private func seconds(_ work: () -> Void) -> Double {
        let start = Date()
        work()
        return Date().timeIntervalSince(start)
    }

    // MARK: Finding 37 — typing

    func testLinkedFromIsTheSameListWorkedOutOnce() {
        let index = NoteIndex(notes: Self.inventedNotes(400))
        for path in ["Projects/Project 3.md", "Areas/Area 1.md", "Goals/Goal 2.md", "Resources/Resource 8.md",
                     "Calendar/2024-01-05.md"] {
            let target = index.note(path: path)!
            XCTAssertEqual(index.linkedFrom(target).map(\.relativePath),
                           Self.linkedFromThePlainWay(target, in: index).map(\.relativePath), path)
        }
        XCTAssertFalse(index.linkedFrom(index.note(path: "Projects/Project 3.md")!).isEmpty)

        // A changed note is a new index: the kept list never answers for the old words.
        var notes = index.notes
        let at = notes.firstIndex { $0.relativePath == "Resources/Resource 8.md" }!
        notes[at].text = "# Resource 8\n\nNow about [[Project 3]] and nothing else.\n"
        let after = NoteIndex(notes: notes)
        let project = after.note(path: "Projects/Project 3.md")!
        XCTAssertTrue(after.linkedFrom(project).contains { $0.relativePath == "Resources/Resource 8.md" })
        XCTAssertEqual(after.linkedFrom(project).map(\.relativePath),
                       Self.linkedFromThePlainWay(project, in: after).map(\.relativePath))
    }

    func testTheSearchPauseNeverLosesTheLastLetter() {
        var pause = SearchPause()
        // Arriving from elsewhere, a ticked box, an emptied field: at once.
        XCTAssertEqual(pause.take("#travel", onSearchPage: false), .now)
        XCTAssertEqual(pause.searched, "#travel")
        XCTAssertEqual(pause.take("#travel is:open", onSearchPage: true), .now)
        XCTAssertEqual(pause.take("", onSearchPage: true), .now)
        // Typed letters wait, each one taking the place of the one before.
        XCTAssertEqual(pause.take("g", onSearchPage: true), .wait(1))
        XCTAssertEqual(pause.take("ga", onSearchPage: true), .wait(2))
        XCTAssertEqual(pause.take("gar", onSearchPage: true), .wait(3))
        XCTAssertEqual(pause.searched, "")
        // An older wait that ends changes nothing; the newest brings every letter.
        XCTAssertFalse(pause.waitEnded(1))
        XCTAssertEqual(pause.searched, "")
        XCTAssertTrue(pause.waitEnded(3))
        XCTAssertEqual(pause.searched, "gar")
        // Return, or anything that needs the answer now, does not wait.
        XCTAssertEqual(pause.take("gard", onSearchPage: true), .wait(4))
        XCTAssertTrue(pause.catchUp())
        XCTAssertEqual(pause.searched, "gard")
        XCTAssertFalse(pause.waitEnded(4))
        XCTAssertFalse(pause.catchUp())
    }

    // MARK: Finding 38 — every tick and every ten seconds

    func testAFolderLookedAtElsewhereIsComparedWithWhatWasHeldThen() {
        // Nothing held yet: the first look is kept, nothing is read again.
        XCTAssertEqual(OutsideLook.answer(found: "a@1", heldAtStart: nil, heldNow: nil), .keep)
        // Something was read meanwhile: it has its own fingerprint, which stays.
        XCTAssertEqual(OutsideLook.answer(found: "a@1", heldAtStart: nil, heldNow: "a@2"), .nothing)
        XCTAssertEqual(OutsideLook.answer(found: "a@1", heldAtStart: "a@1", heldNow: "a@1"), .nothing)
        // Another device changed a note: read again.
        XCTAssertEqual(OutsideLook.answer(found: "a@2", heldAtStart: "a@1", heldNow: "a@1"), .readAgain)
        // A note was saved here while the look was under way: the look is older than the
        // screen, but what it saw differs from what was held then, so it reads again rather
        // than sign off a change it cannot tell apart.
        XCTAssertEqual(OutsideLook.answer(found: "a@2", heldAtStart: "a@1", heldNow: "a@3"), .readAgain)
        XCTAssertEqual(OutsideLook.answer(found: "a@1", heldAtStart: "a@1", heldNow: "a@3"), .nothing)
        // While looks are left, a look that a save here overtook is taken once more against the
        // newer fingerprint instead of reading every note again.
        XCTAssertEqual(OutsideLook.answer(found: "a@2", heldAtStart: "a@1", heldNow: "a@3", looksAgainLeft: 2), .lookAgain)
        XCTAssertEqual(OutsideLook.answer(found: "a@3", heldAtStart: "a@3", heldNow: "a@3", looksAgainLeft: 1), .nothing)
        // Steady typing uses them up: then it reads again, so an outside change is never hidden.
        XCTAssertEqual(OutsideLook.answer(found: "a@2", heldAtStart: "a@1", heldNow: "a@3", looksAgainLeft: 0), .readAgain)
        // Nothing was saved here: another device's change is read at once, looks left or not.
        XCTAssertEqual(OutsideLook.answer(found: "a@2", heldAtStart: "a@1", heldNow: "a@1", looksAgainLeft: 3), .readAgain)
        XCTAssertGreaterThan(OutsideLook.looksAgain, 0)
    }

    func testAGoalIsFoundTheSameWayEveryTime() {
        let index = NoteIndex(notes: Self.inventedNotes(300))
        for reference in ["Goal 1", "goal 1", "  Goal-1 ", "Aspiration 0", "Goal", "No such goal", "", "1"] {
            let plain = NoteIndex(notes: index.notes, keeping: false).goal(matching: reference)?.relativePath
            XCTAssertEqual(index.goal(matching: reference)?.relativePath, plain, reference)
            // Asked again, from what was kept.
            XCTAssertEqual(index.goal(matching: reference)?.relativePath, plain, reference)
        }
        // What serves a goal, and so every line of the Goals rooms and the Projects list.
        let plain = NoteIndex(notes: index.notes, keeping: false)
        for goal in index.notes(kind: .goal) {
            XCTAssertEqual(index.linked(to: goal).map(\.relativePath), plain.linked(to: goal).map(\.relativePath))
            XCTAssertEqual(index.progress(of: goal), plain.progress(of: goal))
        }
        XCTAssertFalse(index.linked(to: index.note(path: "Goals/Goal 1.md")!).isEmpty)
        XCTAssertEqual(index.projectGroups(index.notes(kind: .project)), plain.projectGroups(plain.notes(kind: .project)))
        XCTAssertEqual(index.aspirationChains().map(\.progress), plain.aspirationChains().map(\.progress))
    }

    // MARK: Finding 39 — screens

    func testAMonthInOneWalkIsTheMonthDayByDay() {
        let index = NoteIndex(notes: Self.inventedNotes(400))
        for month in [MonthRef(year: 2026, month: 1), MonthRef(year: 2024, month: 1), MonthRef(year: 2030, month: 2)] {
            let plain = MonthOverview(month: month, days: month.days.map(index.dayOverview(for:)))
            XCTAssertEqual(index.monthOverview(for: month), plain)
        }
        XCTAssertGreaterThan(index.monthOverview(for: MonthRef(year: 2026, month: 1)).dueCount, 0)
        XCTAssertGreaterThan(index.monthOverview(for: MonthRef(year: 2024, month: 1)).completedCount, 0)
    }

    func testOpenTasksAndTagsAreKeptPerIndexAndNeverAcrossAChange() {
        let notes = Self.inventedNotes(300)
        let index = NoteIndex(notes: notes)
        let plain = NoteIndex(notes: notes, keeping: false)
        let day = DateOnly(year: 2026, month: 6, day: 15)
        for _ in 0..<2 {
            XCTAssertEqual(index.openTasks(), plain.openTasks())
            XCTAssertEqual(index.openTasks(dueOnOrBefore: day), plain.openTasks(dueOnOrBefore: day))
            XCTAssertEqual(index.openTasks(dueOnOrBefore: day, byDeadlineToo: false),
                           plain.openTasks(dueOnOrBefore: day, byDeadlineToo: false))
            XCTAssertEqual(index.openTasks(includeArchived: true), plain.openTasks(includeArchived: true))
            XCTAssertEqual(index.tagUses(), plain.tagUses())
        }
        XCTAssertLessThan(index.openTasks(dueOnOrBefore: day).count, index.openTasks().count)

        var changed = notes
        changed[changed.firstIndex { $0.kind == .project }!].body += "- [ ] Mend the gate #gate\n"
        let after = NoteIndex(notes: changed)
        XCTAssertEqual(after.openTasks().count, index.openTasks().count + 1)
        XCTAssertTrue(after.tagUses().contains { $0.tag == "gate" })
        XCTAssertFalse(index.tagUses().contains { $0.tag == "gate" })
    }

    // MARK: How long it takes (printed, never asserted: a slow machine must not fail this)

    /// Only when asked for — `PARAGON_TIMING=1 swift test --filter QuickerScreensTests` — since
    /// the plain way through the Goals rooms alone takes most of a minute in a test build.
    func testHowLongThreeThousandNotesTake() throws {
        guard ProcessInfo.processInfo.environment["PARAGON_TIMING"] != nil else {
            throw XCTSkip("Timing is measured on request: set PARAGON_TIMING=1.")
        }
        let notes = Self.inventedNotes(3_000)
        // `plain` keeps nothing: every answer worked out anew, as before this change.
        let plain = NoteIndex(notes: notes, keeping: false)
        var index = NoteIndex(notes: notes)
        // Each note's tasks are read once and kept by the note itself, as in the app.
        _ = plain.openTasks()
        let project = index.note(path: "Projects/Project 3.md")!
        func line(_ name: String, _ before: Double, _ first: Double, _ again: Double) {
            print(String(format: "QUICKER %@: before %.1f ms, now %.1f ms the first time, %.2f ms after",
                         name, before * 1000, first * 1000, again * 1000))
        }
        func goalsPage(_ index: NoteIndex) {
            _ = index.aspirationChains()
            for goal in index.datedGoals() { _ = index.chainGoal(of: goal) }
            _ = index.goalsOutsideAnyAspiration()
        }
        let month = MonthRef(year: 2026, month: 1)
        line("linked from (per redraw of a note)",
             seconds { _ = Self.linkedFromThePlainWay(project, in: plain) },
             seconds { _ = index.linkedFrom(project) }, seconds { _ = index.linkedFrom(project) })
        index = NoteIndex(notes: notes)
        line("goals page (chains + every dated goal)",
             seconds { goalsPage(plain) }, seconds { goalsPage(index) }, seconds { goalsPage(index) })
        index = NoteIndex(notes: notes)
        line("project groups (every save and tick)",
             seconds { _ = plain.projectGroups(plain.notes(kind: .project)) },
             seconds { _ = index.projectGroups(index.notes(kind: .project)) },
             seconds { _ = index.projectGroups(index.notes(kind: .project)) })
        index = NoteIndex(notes: notes)
        line("month grid",
             seconds { _ = MonthOverview(month: month, days: month.days.map(plain.dayOverview(for:))) },
             seconds { _ = index.monthOverview(for: month) }, seconds { _ = index.monthOverview(for: month) })
        index = NoteIndex(notes: notes)
        line("all actions (open tasks, asked three times per redraw)",
             seconds { for _ in 0..<3 { _ = plain.openTasks() } },
             seconds { for _ in 0..<3 { _ = index.openTasks() } }, seconds { for _ in 0..<3 { _ = index.openTasks() } })
        index = NoteIndex(notes: notes)
        line("tags",
             seconds { _ = plain.tagUses() }, seconds { _ = index.tagUses() }, seconds { _ = index.tagUses() })
        var query = SearchQuery()
        query.terms = ["garden"]
        let search = seconds { _ = index.search(query) }
        print(String(format: "QUICKER search, one letter typed: %.1f ms each time (unchanged; the pause saves the letters in between)", search * 1000))
        let path = notes[notes.count - 1].relativePath
        line("a note by its path, 50 times",
             seconds { for _ in 0..<50 { _ = notes.first { $0.relativePath == path } } },
             seconds { for _ in 0..<50 { _ = index.note(path: path) } },
             seconds { for _ in 0..<50 { _ = index.note(path: path) } })
    }
}
