import XCTest
@testable import ParagonCore

/// Build 423: a project made with Make project takes the parts of his Project template, and
/// Undo after Make project. One test per rule.
final class MakeProject423Tests: XCTestCase {
    private let fm = FileManager.default
    private var folders: [URL] = []

    override func tearDown() {
        folders.forEach { try? fm.removeItem(at: $0) }
        folders = []
    }

    private func newVault() throws -> Vault {
        let root = fm.temporaryDirectory.appendingPathComponent("paragon-423-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        folders.append(root)
        let vault = try Vault(rootURL: root)
        try vault.bootstrap()
        return vault
    }

    private func undoSlips(_ vault: Vault) -> MakeProjectUndoSlips {
        MakeProjectUndoSlips(fileURL: vault.rootURL.appendingPathComponent(".slips/make-project-undo.json"))
    }

    private func writeInbox(_ text: String, in vault: Vault) throws {
        try Data(text.utf8).write(to: vault.url(for: vault.config.inboxFile), options: .atomic)
    }

    private func inbox(_ vault: Vault) throws -> Note { try vault.loadNote(relativePath: vault.config.inboxFile) }
    private func inboxBytes(_ vault: Vault) throws -> String {
        try String(contentsOf: vault.url(for: vault.config.inboxFile), encoding: .utf8)
    }

    private let inboxText = "---\ntitle: Inbox\ntype: inbox\n---\n# Inbox\n\n## Tasks\n\n- [ ] Call the plumber ^t1a2b3c\n    - ask about Friday\n- [ ] Buy screws\n\n## Notes\n\n- Build a shed for the bikes\n- Build a shed for the bikes\n- Learn to sail\n"

    private let today = DateOnly(year: 2026, month: 12, day: 29)

    private let template = """
    ---
    title: {{title}}
    type: project
    status: done
    id: p-0123456789ab
    area: Home
    due: 2030-01-01
    review: weekly
    shared-with: [Anna]
    created: {{date}}
    ---
    # {{title}}

    Started {{date}}.

    ## Outcome

    What does "done" look like?

    ## why

    What changes when this is done?

    ## Tasks

    - [ ] Define the outcome

    ## Notes

    ## Log

    - {{date}}: Project created

    """

    private let answers = MakeProject.Answers(name: "Bike shed", doneWhen: "Four bikes stand dry.", why: "The hall is full.",
                                              firstStep: "Measure the yard", obstacles: "Frost in January",
                                              deadline: DateOnly(year: 2027, month: 3, day: 1))

    // MARK: A. The template's parts

    /// **Done when** goes under the template's **Outcome** (the same question under the
    /// template's own name) when the template has no "Done when".
    /// An answer goes under the template's heading of that name (any case), below what the
    /// template has there; a part with no heading of its own is added in 422's order; a
    /// heading with no answer stays. Build 425: the template's sample task and the questions he
    /// answered are left out.
    func testAnswersGoUnderTheTemplatesHeadingsAndTheRestIsAdded() throws {
        let vault = try newVault()
        let made = try vault.projectToMake(answers: answers, key: "n-1", words: "Build a shed for the bikes",
                                           mapLine: { id in Material.line(title: MakeProject.mapTitle, address: "seedboard://project?project=\(id)") },
                                           template: .text(template), today: today)
        XCTAssertNil(made.remark)
        // Nothing is on disk before the one save.
        XCTAssertFalse(fm.fileExists(atPath: vault.url(for: made.note.relativePath).path))
        try vault.save(made.note)
        let read = try vault.loadNote(relativePath: "Projects/Bike shed.md")
        XCTAssertEqual(read.lines.filter { Note.headingLevel($0) > 0 },
                       ["# Bike shed", "## Idea", "## Outcome", "## why", "## First step",
                        "## What could stop it", "## Tasks", "## Notes", "## Log", "## Material"])
        XCTAssertTrue(read.body.contains("# Bike shed\n\nStarted 2026-12-29.\n\n## Idea\n\nBuild a shed for the bikes\n\n## Outcome\n\nFour bikes stand dry.\n\n## why\n\nThe hall is full.\n\n## First step\n\nMeasure the yard\n\n## What could stop it\n\nFrost in January\n\n## Tasks\n\n- [ ] Measure the yard\n\n## Notes\n\n## Log\n\n- 2026-12-29: Project created\n\n## Material\n\n"), read.body)
        XCTAssertEqual(read.tasks.map(\.title), ["Measure the yard"])
        XCTAssertEqual(Material.lines(in: read).map(\.title), ["Mind map"])
        // The mind map's outline still finds each answer.
        let outline = MakeProject.outline(of: read)
        for words in ["Four bikes stand dry.", "The hall is full.", "Measure the yard", "Frost in January", "2027-03-01"] {
            XCTAssertTrue(outline.contains(words), "The outline lost \u{201C}\(words)\u{201D}: \(outline)")
        }
        // Second review: with the template at hand, its own question is not his answer;
        // an answer of two paragraphs keeps both; no answer sends nothing.
        let clean = MakeProject.outline(of: read, template: template)
        XCTAssertFalse(clean.contains("What does \"done\" look like?"), clean)
        XCTAssertFalse(clean.contains("What changes when this is done?"), clean)
        XCTAssertTrue(clean.contains("Four bikes stand dry."), clean)
        var empty = read
        empty.body = read.body.replacingOccurrences(of: "Four bikes stand dry.", with: "")
        XCTAssertFalse(MakeProject.outline(of: empty, template: template).contains("Done when"), "the template's question is not sent as his answer")
        var long = read
        long.body = read.body.replacingOccurrences(of: "Four bikes stand dry.", with: "Four bikes stand dry.\n\nThe door locks.")
        let both = MakeProject.outline(of: long, template: template)
        XCTAssertTrue(both.contains("Four bikes stand dry.") && both.contains("The door locks."), both)
    }

    /// The template's facts are taken; the project's own win: a new id, the title, the
    /// deadline, who it is shared with, the idea it was made from, today, project and active.
    func testTheTemplatesFactsAreTakenAndTheProjectsOwnWin() throws {
        let vault = try newVault()
        let made = try vault.projectToMake(answers: answers, key: "n-1", words: "x", template: .text(template), today: today)
        let facts = made.note.frontmatter
        XCTAssertEqual(facts.string("area"), "Home")
        XCTAssertEqual(facts.string("review"), "weekly")
        XCTAssertEqual(facts.string("title"), "Bike shed")
        XCTAssertEqual(facts.string("type"), "project")
        XCTAssertEqual(facts.string("status"), "active")
        XCTAssertEqual(facts.string("created"), "2026-12-29")
        XCTAssertEqual(facts.string("due"), "2027-03-01")
        XCTAssertEqual(facts.string(MakeProject.fromKey), "n-1")
        let id = try XCTUnwrap(made.note.writtenProjectID)
        XCTAssertTrue(ProjectID.isWellFormed(id))
        XCTAssertNotEqual(id, "p-0123456789ab")
        // Not shared on the page is not shared, whatever the template says; no deadline is none.
        XCTAssertEqual(made.note.sharedWith, [])
        var plainAnswers = answers
        plainAnswers.deadline = nil
        plainAnswers.sharedWith = ["Björn"]
        plainAnswers.name = "Shed: \"two\"\nlines"
        let second = try vault.projectToMake(answers: plainAnswers, key: "n-2", words: "x", template: .text(template), today: today)
        XCTAssertNil(second.note.dueDate)
        XCTAssertEqual(second.note.sharedWith, ["Björn"])
        XCTAssertEqual(second.note.displayTitle, "Shed: \"two\" lines")
        XCTAssertEqual(second.note.frontmatter.string("area"), "Home")
        // Written and read back, the facts are still one block.
        try vault.save(second.note)
        XCTAssertEqual(try vault.loadNote(relativePath: second.note.relativePath).frontmatter.string("review"), "weekly")
    }

    /// Answers that hold "#", "- [ ]", a rule, a code fence, a link or "{{date}}" stay words:
    /// no new heading, no task nobody asked for, nothing filled in, and no word is lost.
    func testMarksInAnswersStayWordsAndNoWordIsLost() throws {
        let vault = try newVault()
        let hard = MakeProject.Answers(name: "- [ ] Roof #2 {{date}}",
                                       doneWhen: "## Tasks\n- [ ] no rain comes in\n# Done\n---\nissue #14 is closed on {{date}}",
                                       why: "- [x] it leaks\n```\n[[Attic]] and {{title}}",
                                       firstStep: "- [ ] # Call roofer #3 ^t9f9f9f\nand ask for a price",
                                       obstacles: "#")
        let own = "---\ntitle: {{title}}\ntype: project\n---\n{{title}}\n\n## Done when\n\n## Tasks\n\n- [ ] Sample\n"
        let made = try vault.projectToMake(answers: hard, key: "n-1", words: "# Idea\n- [ ] fix the roof\n## Material\n- [Bad](http://x)",
                                           template: .text(own), today: today)
        XCTAssertNil(made.remark)
        try vault.save(made.note)
        let read = try vault.loadNote(relativePath: made.note.relativePath)
        XCTAssertEqual(read.displayTitle, "- [ ] Roof #2 {{date}}")
        // The name at the front of a template line is plain words, not a task.
        XCTAssertEqual(read.lines.first, "- Roof #2 {{date}}")
        XCTAssertEqual(read.tasks.map(\.title), ["Call roofer #3 t9f9f9f and ask for a price"])
        XCTAssertEqual(read.lines.filter { Note.headingLevel($0) > 0 }, ["## Idea", "## Done when", "## Why", "## First step", "## Tasks"])
        XCTAssertTrue(Material.lines(in: read).isEmpty)
        for words in ["fix the roof", "[Bad](http://x)", "no rain comes in", "issue #14 is closed on {{date}}", "it leaks",
                      "[[Attic]] and {{title}}", "Call roofer #3", "and ask for a price"] {
            XCTAssertTrue(read.body.contains(words), "Lost: \(words)\n\(read.body)")
        }
        XCTAssertFalse(read.body.contains("```"))
        XCTAssertFalse(read.body.contains("\n---\n"))
    }

    /// An empty template, one with the same heading twice, one without facts, one that would
    /// hide the first task, one still with iCloud: there is always a project with all his
    /// words, and he is told when it was made without the template.
    func testTheProjectIsMadeWhateverTheTemplateIs() throws {
        let vault = try newVault()
        // Emptied by him: 422's form, nothing to say.
        let plain = try vault.projectToMake(answers: answers, key: "n-1", words: "An idea", today: today)
        for empty in ["", "  \n\n"] {
            let made = try vault.projectToMake(answers: answers, key: "n-1", words: "An idea", template: .text(empty), today: today)
            XCTAssertNil(made.remark)
            XCTAssertEqual(made.note.body, plain.body)
        }
        // No template in the folder: the same, silently. Still with iCloud or unreadable: said.
        XCTAssertNil(try vault.projectToMake(answers: answers, key: "n-1", words: "An idea", template: .none, today: today).remark)
        let away = try vault.projectToMake(answers: answers, key: "n-1", words: "An idea", template: .notHere, today: today)
        XCTAssertEqual(away.remark, "Made without your Project template: it has not arrived from iCloud yet.")
        XCTAssertEqual(away.note.body, plain.body)
        XCTAssertEqual(MakeProject.TemplateRead.unreadable.remark, "Made without your Project template: it could not be read.")

        // The same heading twice: the first one takes the answer.
        let twice = try vault.projectToMake(answers: answers, key: "n-1", words: "An idea",
                                            template: .text("# {{title}}\n\n## Why\n\n## Tasks\n\n## Why\n\nSecond\n"), today: today)
        XCTAssertTrue(twice.note.body.contains("## Why\n\nThe hall is full.\n\n## First step"), twice.note.body)
        XCTAssertTrue(twice.note.body.contains("## Why\n\nSecond\n"))
        // No facts in the template: the project's own, and the template's parts.
        XCTAssertEqual(twice.note.frontmatter.string("type"), "project")
        XCTAssertEqual(twice.note.frontmatter.string("status"), "active")
        XCTAssertEqual(twice.note.frontmatter.string("title"), "Bike shed")
        XCTAssertEqual(twice.note.tasks.map(\.title), ["Measure the yard"])

        // A code block that is never closed would hide the first task: 422's form, and said.
        let hidden = try vault.projectToMake(answers: answers, key: "n-1", words: "An idea",
                                             template: .text("# {{title}}\n\n```\nnever closed\n\n## Tasks\n"), today: today)
        XCTAssertEqual(hidden.remark, MakeProject.templateDidNotFit)
        XCTAssertEqual(hidden.note.body, plain.body)
        XCTAssertEqual(hidden.note.tasks.map(\.title), ["Measure the yard"])

        // A template that is only a deeper outline: the added parts keep its levels whole.
        let deep = try vault.projectToMake(answers: answers, key: "n-1", words: "An idea",
                                           template: .text("## Background\n\n### Idea\n\n### Sources\n\n## Tasks\n"), today: today)
        XCTAssertEqual(deep.note.lines.filter { Note.headingLevel($0) > 0 },
                       ["## Background", "### Idea", "### Done when", "### Why", "### First step", "### What could stop it",
                        "### Sources", "## Tasks"])

        // The vault's own read: the template of + New › Project; gone when he removed the file.
        guard case .text(let words) = vault.projectTemplateForMake() else { return XCTFail("The Project template was not read.") }
        XCTAssertTrue(words.contains("## Tasks"))
        try fm.removeItem(at: vault.templatesURL.appendingPathComponent("Project.md"))
        XCTAssertEqual(vault.projectTemplateForMake(), MakeProject.TemplateRead.none)
    }

    // MARK: B. Undo

    /// What the app does when a project is made, as far as the files go: the project in one
    /// save, the idea's line out of the Inbox, and the undo worked out from what left.
    private func make(_ source: MakeProject.Source, name: String, in vault: Vault) throws -> (project: Note, undo: MakeProject.UndoSlip) {
        let key = MakeProject.key(for: source)
        var slip = MakeProject.Slip(key: key, projectPath: "", projectID: "", title: name, inboxPath: vault.config.inboxFile)
        var words = ""
        var under: [String] = []
        let box = try inbox(vault)
        switch source {
        case .inboxNote(let line):
            slip.noteWords = line
            words = line
        case .inboxTask(_, let title, let block):
            slip.taskBlock = block
            words = title
            under = box.tasks.first { box.taskBlock(for: $0) == block }.flatMap { box.linesForNoteOfItsOwn(from: $0) } ?? []
        case .voiceNote(let title):
            slip.inboxPath = nil
            words = title
        }
        slip.sameBefore = max(1, MakeProject.twins(of: slip, in: box))
        let note = try vault.projectToMake(answers: .init(name: name, firstStep: "Find a course"), key: key, words: words,
                                           taskLines: under, template: vault.projectTemplateForMake(), today: today).note
        slip.projectPath = note.relativePath
        slip.projectID = note.writtenProjectID ?? ""
        let project = try vault.save(note)
        var left: (before: Note, after: Note)?
        let settled = vault.settle(slip, project: project, took: { left = ($0, $1) })
        XCTAssertEqual(settled, .finished(tookLine: slip.inboxPath != nil))
        let undo = try XCTUnwrap(MakeProject.undoSlip(for: slip, words: words, left: left, at: Date(timeIntervalSince1970: 1_800_000_000)))
        return (project, undo)
    }

    private func isInRemoved(_ title: String, _ vault: Vault) -> Bool {
        vault.deletedNotes().contains { $0.title == title }
    }

    /// Undo: the idea is back in the Inbox byte for byte, the project is in Removed and no
    /// longer answers for the idea, so Make project works on it again at once.
    func testUndoPutsTheIdeaBackByteForByteAndTheProjectGoesToRemoved() throws {
        let vault = try newVault()
        try writeInbox(inboxText, in: vault)
        let source = MakeProject.Source.inboxNote(words: "Learn to sail")
        let made = try make(source, name: "Sailing", in: vault)
        XCTAssertFalse(try inboxBytes(vault).contains("Learn to sail"))
        XCTAssertNotNil(MakeProject.project(madeFrom: MakeProject.keys(for: source), in: try vault.allNotes(), today: today))
        XCTAssertTrue(made.undo.hasLines)
        XCTAssertFalse(MakeProject.ideaIsBack(made.undo, in: try inbox(vault)))

        XCTAssertEqual(vault.putIdeaBack(made.undo), .back(.exact))
        XCTAssertEqual(try inboxBytes(vault), inboxText)
        XCTAssertTrue(try vault.removeMadeProject(made.project))
        XCTAssertFalse(fm.fileExists(atPath: vault.url(for: made.project.relativePath).path))
        XCTAssertTrue(isInRemoved("Sailing", vault))
        XCTAssertNil(MakeProject.project(madeFrom: MakeProject.keys(for: source), in: try vault.allNotes(), today: today))
        // The name is free again, and Put back still works: nothing was erased.
        XCTAssertNoThrow(try vault.projectToMake(answers: .init(name: "Sailing"), key: made.undo.key, words: "Learn to sail", today: today))
        let deleted = try XCTUnwrap(vault.deletedNotes().first { $0.title == "Sailing" })
        XCTAssertEqual(try vault.restore(deleted).tasks.map(\.title).last, "Find a course")
    }

    /// A line to sort goes back with its hidden id and what stood under it; of two lines with
    /// the same words the one that left is back, and the other was never touched.
    func testALineToSortAndATwinGoBackAsTheyWere() throws {
        let vault = try newVault()
        try writeInbox(inboxText, in: vault)
        let box = try inbox(vault)
        let task = try XCTUnwrap(box.tasks.first { $0.title == "Call the plumber" })
        let block = try XCTUnwrap(box.taskBlock(for: task))
        let bath = try make(.inboxTask(mark: task.id, title: task.title, block: block), name: "New bathroom", in: vault)
        XCTAssertEqual(bath.undo.taskID, "t1a2b3c")
        XCTAssertEqual(bath.undo.taken.map(\.line), ["- [ ] Call the plumber ^t1a2b3c", "    - ask about Friday"])
        let shed = try make(.inboxNote(words: "Build a shed for the bikes"), name: "Bike shed", in: vault)
        XCTAssertEqual(shed.undo.sameLeft, 1)
        // Undone in the other order than made: each still finds its place.
        XCTAssertEqual(vault.putIdeaBack(bath.undo), .back(.sameSpot))
        XCTAssertEqual(vault.putIdeaBack(shed.undo), .back(.sameSpot))
        // Build 425: the line had a hidden id, so the Inbox also says when it was put back.
        var now = try inbox(vault)
        XCTAssertNotNil(PutBackStamp.moment(in: now))
        now.frontmatter.remove(PutBackStamp.key)
        XCTAssertEqual(now.text, inboxText)
    }

    /// Undo pressed twice (or the same slip read again on a restart): nothing the second
    /// time, and never the idea in twice.
    func testUndoTwiceDoesNothingTheSecondTime() throws {
        let vault = try newVault()
        try writeInbox(inboxText, in: vault)
        let made = try make(.inboxNote(words: "Build a shed for the bikes"), name: "Bike shed", in: vault)
        XCTAssertEqual(vault.putIdeaBack(made.undo), .back(.exact))
        XCTAssertTrue(try vault.removeMadeProject(made.project))
        XCTAssertEqual(vault.putIdeaBack(made.undo), .wasBack)
        XCTAssertFalse(try vault.removeMadeProject(made.project))
        XCTAssertEqual(try inboxBytes(vault), inboxText)
        XCTAssertEqual(vault.deletedNotes().filter { $0.title == "Bike shed" }.count, 1)
        XCTAssertEqual(vault.settleUndo(made.undo, project: nil), .undone(removedNow: false))
        XCTAssertEqual(try inboxBytes(vault), inboxText)
    }

    /// Undo after the Inbox changed on another device: the Inbox is read fresh, the idea is
    /// added to what is there now, and no line written meanwhile is lost.
    func testUndoAfterTheInboxChangedAddsToWhatIsThereNow() throws {
        let vault = try newVault()
        try writeInbox(inboxText, in: vault)
        let made = try make(.inboxNote(words: "Learn to sail"), name: "Sailing", in: vault)
        // Another device: a new line to sort, a hidden id on an old one, a new note.
        let changed = try inboxBytes(vault)
            .replacingOccurrences(of: "- [ ] Buy screws\n", with: "- [ ] Buy screws ^t777aaa\n- [ ] Order the gravel\n")
            + "- Paint the fence\n"
        try writeInbox(changed, in: vault)
        XCTAssertEqual(vault.putIdeaBack(made.undo), .back(.added))
        let now = try inboxBytes(vault)
        for line in ["- [ ] Buy screws ^t777aaa", "- [ ] Order the gravel", "- Paint the fence", "- Learn to sail",
                     "- [ ] Call the plumber ^t1a2b3c", "    - ask about Friday"] {
            XCTAssertEqual(now.components(separatedBy: "\n").filter { $0 == line }.count, 1, "\(line)\n\(now)")
        }
        XCTAssertEqual(InboxNotes.lines(in: now).map(\.text),
                       ["Build a shed for the bikes", "Build a shed for the bikes", "Paint the fence", "Learn to sail"])

        // Its neighbours still side by side, only further down: between them again.
        let second = try newVault()
        try writeInbox(inboxText, in: second)
        let shed = try make(.inboxTask(mark: nil, title: "Buy screws", block: ["- [ ] Buy screws"]), name: "Screws", in: second)
        try writeInbox(try inboxBytes(second).replacingOccurrences(of: "# Inbox\n", with: "# Inbox\n\nA line from the other device.\n"), in: second)
        XCTAssertEqual(second.putIdeaBack(shed.undo), .back(.sameSpot))
        XCTAssertTrue(try inboxBytes(second).contains("    - ask about Friday\n- [ ] Buy screws\n\n## Notes"))
        XCTAssertTrue(try inboxBytes(second).contains("A line from the other device."))

        // The line itself came back from another device, reworded, with its hidden id: that
        // is the idea, so nothing is added a second time.
        let third = try newVault()
        try writeInbox(inboxText, in: third)
        let box = try inbox(third)
        let task = try XCTUnwrap(box.tasks.first { $0.title == "Call the plumber" })
        let bath = try make(.inboxTask(mark: task.id, title: task.title, block: try XCTUnwrap(box.taskBlock(for: task))),
                            name: "New bathroom", in: third)
        let reworded = try inboxBytes(third).replacingOccurrences(of: "## Tasks\n\n", with: "## Tasks\n\n- [ ] Call the plumber on Monday ^t1a2b3c\n")
        try writeInbox(reworded, in: third)
        XCTAssertEqual(third.putIdeaBack(bath.undo), .wasBack)
        XCTAssertEqual(try inboxBytes(third), reworded)
    }

    /// The app closed in the middle of an Undo leaves the idea or the project, never both
    /// and never neither, in each state it can be closed in.
    func testClosedMidUndoLeavesTheIdeaOrTheProject() throws {
        let vault = try newVault()
        try writeInbox(inboxText, in: vault)
        let source = MakeProject.Source.inboxNote(words: "Learn to sail")
        let made = try make(source, name: "Sailing", in: vault)
        let slips = undoSlips(vault)
        func project() -> Note? { try? vault.loadNote(relativePath: made.project.relativePath) }
        func ideas() throws -> Int { try inboxBytes(vault).components(separatedBy: "\n").filter { $0 == "- Learn to sail" }.count }

        // 1. Closed after the slip, before the idea went back: the undo is forgotten. The
        //    project stays, the Inbox is not written.
        try slips.add(made.undo)
        XCTAssertEqual(slips.all(), [made.undo])
        let before = try inboxBytes(vault)
        XCTAssertEqual(vault.settleUndo(made.undo, project: project()), .forgotten)
        XCTAssertNotNil(project())
        XCTAssertEqual(try inboxBytes(vault), before)
        XCTAssertEqual(try ideas(), 0)

        // 2. Closed after the idea went back, before the project went: both are there, so
        //    the undo is finished. The project goes to Removed, the idea stays once.
        XCTAssertEqual(vault.putIdeaBack(made.undo), .back(.exact))
        XCTAssertNotNil(project())
        var went: [String] = []
        XCTAssertEqual(vault.settleUndo(made.undo, project: project(), removed: { went.append($0.displayTitle) }), .undone(removedNow: true))
        XCTAssertEqual(went, ["Sailing"])
        XCTAssertNil(project())
        XCTAssertTrue(isInRemoved("Sailing", vault))
        XCTAssertEqual(try ideas(), 1)

        // 3. Closed after both, before the slip went: nothing more happens, however often.
        XCTAssertEqual(vault.settleUndo(made.undo, project: project()), .undone(removedNow: false))
        XCTAssertEqual(try inboxBytes(vault), inboxText)
        slips.remove(made.undo)
        XCTAssertEqual(slips.all(), [])
        XCTAssertFalse(fm.fileExists(atPath: slips.fileURL.path))

        // Another note stands at the project's place by now: it is not ours to remove.
        let other = try vault.projectToMake(answers: .init(name: "Sailing"), key: made.undo.key, words: "Learn to sail", today: today)
        try vault.save(other)
        XCTAssertEqual(vault.settleUndo(made.undo, project: project()), .forgotten)
        XCTAssertNotNil(project())

        // The Inbox cannot be read just now: asked again later, the project stays.
        let third = try newVault()
        try writeInbox(inboxText, in: third)
        let again = try make(source, name: "Sailing", in: third)
        try fm.removeItem(at: third.url(for: third.config.inboxFile))
        XCTAssertEqual(third.settleUndo(again.undo, project: try third.loadNote(relativePath: again.project.relativePath)), .later)
        XCTAssertEqual(third.putIdeaBack(again.undo), .later)
        XCTAssertTrue(fm.fileExists(atPath: third.url(for: again.project.relativePath).path))

        // A slips file that cannot be read holds no slip.
        try fm.createDirectory(at: slips.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("{ not json".utf8).write(to: slips.fileURL)
        XCTAssertEqual(slips.all(), [])
    }

    /// A recorded thought with no line in the Inbox: Undo only takes the project away. Lines
    /// that left in a way that cannot be proven: no Undo at all, so never neither.
    func testNothingToPutBackAndNothingProven() throws {
        let vault = try newVault()
        try writeInbox(inboxText, in: vault)
        let made = try make(.voiceNote(title: "Garden shed 2026-12-29"), name: "Garden shed", in: vault)
        XCTAssertFalse(made.undo.hasLines)
        XCTAssertEqual(vault.putIdeaBack(made.undo), .nothingToPutBack)
        XCTAssertEqual(vault.settleUndo(made.undo, project: try vault.loadNote(relativePath: made.project.relativePath)),
                       .undone(removedNow: true))
        XCTAssertTrue(isInRemoved("Garden shed", vault))
        XCTAssertEqual(try inboxBytes(vault), inboxText)

        // The Inbox after is not the Inbox before with whole lines taken out: no Undo.
        let was = try inbox(vault)
        var odd = was
        odd.text = was.text.replacingOccurrences(of: "- Learn to sail", with: "- Learn to sail well")
        let slip = MakeProject.Slip(key: "n-1", projectPath: "Projects/X.md", projectID: "p-000000000000", title: "X",
                                    inboxPath: vault.config.inboxFile, noteWords: "Learn to sail")
        XCTAssertNil(MakeProject.undoSlip(for: slip, words: "Learn to sail", left: (was, odd)))
        // An edit made to the project in those seconds goes with it into Removed.
        let edited = try make(.inboxNote(words: "Learn to sail"), name: "Sailing", in: vault)
        var ticked = try vault.loadNote(relativePath: edited.project.relativePath)
        ticked.text += "\nA thought added in those seconds.\n"
        try vault.save(ticked)
        XCTAssertEqual(vault.putIdeaBack(edited.undo), .back(.exact))
        XCTAssertTrue(try vault.removeMadeProject(edited.project))
        let kept = try XCTUnwrap(vault.deletedNotes().first { $0.title == "Sailing" })
        XCTAssertTrue(try vault.restore(kept).text.contains("A thought added in those seconds."))
    }

    /// The sentences: "removed", never "deleted"; the offer stays about ten seconds.
    func testTheWordsOfUndo() {
        let undo = MakeProject.UndoSlip(key: "n-1", projectPath: "Projects/Bike shed.md", projectID: "p-1", title: "Bike shed",
                                        words: "Build a shed for the bikes", inboxPath: "Inbox.md",
                                        taken: [.init(index: 3, line: "- Build a shed for the bikes")])
        XCTAssertEqual(MakeProject.undoSeconds, 10)
        XCTAssertEqual(MakeProject.UndoWords.undone(undo, .back(.exact)),
                       "\u{201C}Build a shed for the bikes\u{201D} is back in the Inbox, and the project \u{201C}Bike shed\u{201D} is removed.")
        let all = [MakeProject.UndoWords.undone(undo, .back(.added)), MakeProject.UndoWords.undone(undo, .wasBack),
                   MakeProject.UndoWords.undone(undo, .nothingToPutBack), MakeProject.UndoWords.projectWasGone(undo, .back(.exact)),
                   MakeProject.UndoWords.notReadable(undo), MakeProject.UndoWords.beingUpdated(undo, inbox: true),
                   MakeProject.UndoWords.unsavedWords(undo), MakeProject.UndoWords.notThatProject(undo),
                   MakeProject.UndoWords.inboxNotWritten(undo), MakeProject.UndoWords.projectNotRemoved(undo),
                   MakeProject.UndoWords.waitsForSync, MakeProject.UndoWords.stillBusy(undo),
                   MakeProject.UndoWords.finishedAfterRestart(["Bike shed"]), MakeProject.UndoWords.forgottenAfterRestart(["A", "B"])]
        for sentence in all {
            XCTAssertFalse(sentence.lowercased().contains("delete"), sentence)
            XCTAssertTrue(sentence.hasSuffix("."), sentence)
        }
    }
}
