import XCTest
@testable import ParagonCore

/// Build 422, "Make project": one test per rule.
final class MakeProject422Tests: XCTestCase {
    private let fm = FileManager.default
    private var folders: [URL] = []

    override func tearDown() {
        folders.forEach { try? fm.removeItem(at: $0) }
        folders = []
    }

    private func newVault() throws -> Vault {
        let root = fm.temporaryDirectory.appendingPathComponent("paragon-422-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        folders.append(root)
        let vault = try Vault(rootURL: root)
        try vault.bootstrap()
        return vault
    }

    private func slips(_ vault: Vault) -> MakeProjectSlips {
        MakeProjectSlips(fileURL: vault.rootURL.appendingPathComponent(".slips/make-project.json"))
    }

    private func writeInbox(_ text: String, in vault: Vault) throws {
        try Data(text.utf8).write(to: vault.url(for: vault.config.inboxFile), options: .atomic)
    }

    private func inbox(_ vault: Vault) throws -> Note { try vault.loadNote(relativePath: vault.config.inboxFile) }

    private let inboxText = "---\ntitle: Inbox\ntype: inbox\n---\n# Inbox\n\n## Tasks\n\n- [ ] Call the plumber ^t1a2b3c\n    - ask about Friday\n- [ ] Buy screws\n\n## Notes\n\n- Build a shed for the bikes\n- Build a shed for the bikes\n- Learn to sail\n"

    private let today = DateOnly(year: 2026, month: 12, day: 29)

    // MARK: One write

    /// The project's file holds the lot from its first byte: the hidden id, the answers, the
    /// first task, the deadline, who it is shared with and the mind map's line.
    func testTheProjectIsOneWriteWithTheLotInIt() throws {
        let vault = try newVault()
        let answers = MakeProject.Answers(name: "Bike shed", doneWhen: "Four bikes stand dry.", why: "The hall is full.",
                                          firstStep: "Measure the yard", obstacles: "Frost in January",
                                          deadline: DateOnly(year: 2027, month: 3, day: 1), sharedWith: ["Anna"])
        let key = MakeProject.key(for: .inboxNote(words: "Build a shed for the bikes"))
        let note = try vault.projectToMake(answers: answers, key: key, words: "Build a shed for the bikes",
                                           mapLine: { id in Material.line(title: MakeProject.mapTitle, address: "seedboard://project?project=\(id)") },
                                           today: today)
        // Nothing is on disk before the one save.
        XCTAssertFalse(fm.fileExists(atPath: vault.url(for: note.relativePath).path))
        try vault.save(note)
        let read = try vault.loadNote(relativePath: "Projects/Bike shed.md")
        let id = try XCTUnwrap(read.writtenProjectID)
        XCTAssertTrue(ProjectID.isWellFormed(id))
        XCTAssertEqual(read.declaredKind, .project)
        XCTAssertEqual(read.dueDate, DateOnly(year: 2027, month: 3, day: 1))
        XCTAssertEqual(read.sharedWith, ["Anna"])
        XCTAssertEqual(read.frontmatter.string(MakeProject.fromKey), key)
        XCTAssertEqual(read.tasks.map(\.title), ["Measure the yard"])
        XCTAssertEqual(Material.lines(in: read).map(\.title), ["Mind map"])
        XCTAssertTrue(Material.lines(in: read)[0].address.contains(id))
        XCTAssertTrue(read.body.contains("## Idea\n\nBuild a shed for the bikes\n"))
        XCTAssertTrue(read.body.contains("## Done when\n\nFour bikes stand dry.\n"))
        XCTAssertTrue(read.body.contains("## What could stop it\n\nFrost in January\n"))
        XCTAssertEqual(MakeProject.outline(of: read), MakeProject.outline(answers))
        // No map line when Seedboard cannot open it; no heading for a question left empty.
        let bare = try vault.projectToMake(answers: .init(name: "Sailing"), key: "n-x", words: "Learn to sail", today: today)
        XCTAssertFalse(bare.body.contains("## Material"))
        XCTAssertFalse(bare.body.contains("## Why"))
        XCTAssertTrue(bare.tasks.isEmpty)
    }

    /// The app closed half-way leaves the idea or the project, never both and never neither.
    func testClosedMidSaveLeavesTheIdeaOrTheProject() throws {
        let vault = try newVault()
        try writeInbox(inboxText, in: vault)
        let source = MakeProject.Source.inboxNote(words: "Learn to sail")
        let key = MakeProject.key(for: source)
        let note = try vault.projectToMake(answers: .init(name: "Sailing", firstStep: "Find a course"), key: key,
                                           words: "Learn to sail", today: today)
        let slip = MakeProject.Slip(key: key, projectPath: note.relativePath, projectID: note.writtenProjectID ?? "",
                                    title: "Sailing", inboxPath: vault.config.inboxFile, noteWords: "Learn to sail",
                                    sameBefore: MakeProject.twins(of: .init(key: key, projectPath: "", projectID: "", title: "",
                                                                             inboxPath: nil, noteWords: "Learn to sail"),
                                                                  in: try inbox(vault)))
        try slips(vault).add(slip)

        // Closed after the slip, before the project: the idea is there, no project, the slip goes.
        XCTAssertEqual(slips(vault).all().map(\.key), [key])
        XCTAssertEqual(vault.settle(slip, project: try? vault.loadNote(relativePath: slip.projectPath)), .notMade)
        XCTAssertTrue(try inbox(vault).text.contains("- Learn to sail"))
        XCTAssertFalse(fm.fileExists(atPath: vault.url(for: slip.projectPath).path))

        // Closed after the project, before the Inbox line went: the next open takes the line out.
        try vault.save(note)
        XCTAssertTrue(try inbox(vault).text.contains("- Learn to sail"))
        XCTAssertEqual(vault.settle(slip, project: try vault.loadNote(relativePath: slip.projectPath)), .finished(tookLine: true))
        XCTAssertFalse(try inbox(vault).text.contains("Learn to sail"))
        XCTAssertEqual(try vault.loadNote(relativePath: slip.projectPath).tasks.map(\.title), ["Find a course"])

        // Closed after both, before the slip went: nothing more is taken, however often it is asked.
        let before = try inbox(vault).text
        XCTAssertEqual(vault.settle(slip, project: try vault.loadNote(relativePath: slip.projectPath)), .finished(tookLine: false))
        XCTAssertEqual(try inbox(vault).text, before)
        slips(vault).remove(key: key)
        XCTAssertEqual(slips(vault).all(), [])
        XCTAssertFalse(fm.fileExists(atPath: slips(vault).fileURL.path))
    }

    /// The same words captured twice: one becomes the project, the other stays, also when the
    /// slip is read a second time.
    func testATwinLineIsNeverTakenToo() throws {
        let vault = try newVault()
        try writeInbox(inboxText, in: vault)
        let key = MakeProject.key(for: .inboxNote(words: "Build a shed for the bikes"))
        let note = try vault.projectToMake(answers: .init(name: "Bike shed"), key: key, words: "Build a shed for the bikes", today: today)
        let slip = MakeProject.Slip(key: key, projectPath: note.relativePath, projectID: "p-000000000000", title: "Bike shed",
                                    inboxPath: vault.config.inboxFile, noteWords: "Build a shed for the bikes", sameBefore: 2)
        try vault.save(note)
        let made = try vault.loadNote(relativePath: note.relativePath)
        XCTAssertEqual(vault.settle(slip, project: made), .finished(tookLine: true))
        XCTAssertEqual(vault.settle(slip, project: made), .finished(tookLine: false))
        XCTAssertEqual(InboxNotes.lines(in: try inbox(vault).text).map(\.text), ["Build a shed for the bikes", "Learn to sail"])
    }

    /// A line to sort goes with what stands under it, and only that line.
    func testALineToSortLeavesWithWhatStandsUnderIt() throws {
        let vault = try newVault()
        try writeInbox(inboxText, in: vault)
        let box = try inbox(vault)
        let task = try XCTUnwrap(box.tasks.first { $0.title == "Call the plumber" })
        let block = try XCTUnwrap(box.taskBlock(for: task))
        let source = MakeProject.Source.inboxTask(mark: task.id, title: task.title, block: block)
        XCTAssertEqual(MakeProject.key(for: source), "t-" + (task.id ?? ""))
        let note = try vault.projectToMake(answers: .init(name: "New bathroom"), key: MakeProject.key(for: source),
                                           words: task.title, taskLines: box.linesForNoteOfItsOwn(from: task) ?? [], today: today)
        try vault.save(note)
        let slip = MakeProject.Slip(key: MakeProject.key(for: source), projectPath: note.relativePath, projectID: "",
                                    title: "New bathroom", inboxPath: vault.config.inboxFile, taskBlock: block)
        XCTAssertEqual(vault.settle(slip, project: try vault.loadNote(relativePath: note.relativePath)), .finished(tookLine: true))
        let after = try inbox(vault)
        XCTAssertEqual(after.tasks.map(\.title), ["Buy screws"])
        XCTAssertFalse(after.text.contains("ask about Friday"))
        XCTAssertTrue(try vault.loadNote(relativePath: note.relativePath).text.contains("ask about Friday"))
    }

    // MARK: Retry, a taken name

    /// A second press on the same idea finds the project made from it; an archived project or
    /// a conflict copy does not count.
    func testASecondPressFindsTheProjectMadeFromTheIdea() throws {
        let vault = try newVault()
        let source = MakeProject.Source.voiceNote(title: "Garden shed 2026-12-29")
        let key = MakeProject.key(for: source)
        XCTAssertEqual(key, MakeProject.key(for: .voiceNote(title: "garden  shed 2026-12-29")))
        XCTAssertNotEqual(key, MakeProject.key(for: .inboxNote(words: "Garden shed 2026-12-29")))
        XCTAssertNil(MakeProject.project(madeFrom: key, in: try vault.allNotes()))
        let note = try vault.projectToMake(answers: .init(name: "Garden shed"), key: key, words: "A shed.",
                                           voiceTitle: "Garden shed 2026-12-29", today: today)
        try vault.save(note)
        XCTAssertTrue(note.body.contains("From the voice note [[Garden shed 2026-12-29]]."))
        XCTAssertEqual(MakeProject.project(madeFrom: key, in: try vault.allNotes())?.relativePath, "Projects/Garden shed.md")
        var archived = try vault.loadNote(relativePath: note.relativePath)
        archived.frontmatter.set("status", "archived")
        XCTAssertNil(MakeProject.project(madeFrom: key, in: [archived]))
        var copy = archived
        copy.frontmatter.set("status", "active")
        copy.relativePath = "Projects/Garden shed (conflict 2026-12-29 0915).md"
        XCTAssertNil(MakeProject.project(madeFrom: key, in: [copy]))
    }

    /// A name that is taken makes nothing: no file, the first project untouched.
    func testATakenNameMakesNothing() throws {
        let vault = try newVault()
        let first = try vault.createNote(kind: .project, title: "Bike shed")
        XCTAssertThrowsError(try vault.projectToMake(answers: .init(name: "Bike shed"), key: "n-1", words: "x", today: today))
        XCTAssertThrowsError(try vault.projectToMake(answers: .init(name: "  \n "), key: "n-1", words: "x", today: today))
        XCTAssertEqual(try vault.loadNote(relativePath: first.relativePath).text, first.text)
        XCTAssertEqual(try vault.allNotes().filter { $0.declaredKind == .project }.count, 1)
    }

    // MARK: Words that look like marks

    /// Answers that hold "#" or "- [ ]" stay words: no new heading, no task nobody asked for,
    /// and the parts of the note are still where they belong.
    func testAnswersWithHeadingAndTickMarksStayWords() throws {
        let vault = try newVault()
        let answers = MakeProject.Answers(name: "Roof #2: the - [ ] list",
                                          doneWhen: "## Tasks\n- [ ] no rain comes in\n# Done\n---\nissue #14 is closed",
                                          why: "- [x] it leaks\n* [ ] and it is loud",
                                          firstStep: "- [ ] # Call roofer #3 ^t9f9f9f\nand ask for a price",
                                          obstacles: "#")
        let note = try vault.projectToMake(answers: answers, key: "n-1", words: "# Idea\n- [ ] fix the roof\n## Material\n- [Bad](http://x)", today: today)
        try vault.save(note)
        let read = try vault.loadNote(relativePath: note.relativePath)
        XCTAssertEqual(read.displayTitle, "Roof #2: the - [ ] list")
        // One task: the first step, on one line, without a hidden id of its own making.
        XCTAssertEqual(read.tasks.count, 1)
        XCTAssertEqual(read.tasks[0].title, "Call roofer #3 t9f9f9f and ask for a price")
        XCTAssertNil(read.tasks[0].id)
        // The headings are the page's own, each once.
        let headings = read.lines.filter { Note.headingLevel($0) > 0 }
        XCTAssertEqual(headings, ["# Roof #2: the - [ ] list", "## Idea", "## Done when", "## Why", "## First step", "## Tasks"])
        XCTAssertTrue(Material.lines(in: read).isEmpty)
        XCTAssertTrue(read.body.contains("Tasks\n- no rain comes in\nDone\n\nissue #14 is closed"))
        XCTAssertTrue(read.body.contains("- it leaks\n- and it is loud"))
        XCTAssertFalse(read.body.contains("## What could stop it"))
        XCTAssertEqual(MakeProject.plain("  - [ ] kept indent\n\n\n\nlast  "), ["  - kept indent", "", "last"])
    }

    /// 20,000 letters: every one of them is in the project, the name, the task and the mind
    /// map's outline stay short.
    func testTwentyThousandLettersAreKeptWhole() throws {
        let vault = try newVault()
        let sentence = "The shed needs a floor of larch and a roof that holds snow. "
        let long = String(repeating: sentence, count: 20_000 / sentence.count + 1)
        XCTAssertGreaterThan(long.count, 20_000)
        let name = MakeProject.suggestedName(from: long)
        XCTAssertEqual(name, "The shed needs a floor of larch and a roof that holds snow")
        XCTAssertLessThanOrEqual(MakeProject.suggestedName(from: String(repeating: "word ", count: 5_000)).count, 60)
        let answers = MakeProject.Answers(name: name, doneWhen: long, why: long, firstStep: long, obstacles: long)
        let note = try vault.projectToMake(answers: answers, key: "n-1", words: long, today: today)
        try vault.save(note)
        let read = try vault.loadNote(relativePath: note.relativePath)
        XCTAssertEqual(read.body.components(separatedBy: long.trimmingCharacters(in: .whitespaces)).count - 1, 5)
        XCTAssertEqual(read.tasks.count, 1)
        XCTAssertLessThanOrEqual(read.tasks[0].title.count, 201)
        XCTAssertLessThan(MakeProject.outline(answers).count, 1_200)
        XCTAssertEqual(MakeProject.suggestedName(fromVoiceTitle: "Garden shed 2026-12-29 2"), "Garden shed")
        XCTAssertEqual(MakeProject.suggestedName(from: "- [ ] Paint: the [old] boat/dinghy"), "Paint the old boatdinghy")
    }

    /// The slips file: a second try replaces the first; a file that cannot be read holds none.
    func testTheSlipsFileIsWrittenWholeAndReadSafely() throws {
        let vault = try newVault()
        let file = slips(vault)
        let a = MakeProject.Slip(key: "n-1", projectPath: "Projects/A.md", projectID: "p-1", title: "A", inboxPath: "Inbox.md",
                                 noteWords: "a", at: Date(timeIntervalSince1970: 1_800_000_000))
        var again = a
        again.projectPath = "Projects/A2.md"
        try file.add(a)
        try file.add(again)
        try file.add(MakeProject.Slip(key: "t-2", projectPath: "Projects/B.md", projectID: "p-2", title: "B", inboxPath: nil,
                                      at: Date(timeIntervalSince1970: 1_800_000_000)))
        XCTAssertEqual(file.all().map(\.projectPath), ["Projects/A2.md", "Projects/B.md"])
        try Data("{ not json".utf8).write(to: file.fileURL)
        XCTAssertEqual(file.all(), [])
    }

    // MARK: Second review

    /// A code fence in an answer does not hide the first task; a line to sort that got its
    /// hidden id after the project was made is still known; plain words answer for a week
    /// only; a recorded thought that was renamed is found by the project's link to it.
    func testAFenceALateIdAnOldProjectAndARenamedThought() throws {
        // (4) the fence
        XCTAssertEqual(MakeProject.plain("```\nswift code\n~~~ # Tasks"), ["swift code", "Tasks"])
        let vault = try newVault()
        let fenced = try vault.projectToMake(answers: .init(name: "Fenced", doneWhen: "```", firstStep: "Measure the yard"),
                                             key: "n-x", words: "```swift", today: today)
        try vault.save(fenced)
        XCTAssertEqual(try vault.loadNote(relativePath: fenced.relativePath).tasks.map(\.title), ["Measure the yard"])

        // (1) made from the words, then the line got an id
        let before = MakeProject.Source.inboxTask(mark: nil, title: "New bathroom", block: ["- [ ] New bathroom"])
        let after = MakeProject.Source.inboxTask(mark: "t-abc123", title: "New bathroom", block: ["- [ ] New bathroom ^t-abc123"])
        XCTAssertEqual(MakeProject.keys(for: before), [MakeProject.key(for: before)])
        XCTAssertEqual(MakeProject.keys(for: after), ["t-t-abc123", MakeProject.key(for: before)])
        let bath = try vault.projectToMake(answers: .init(name: "New bathroom"), key: MakeProject.key(for: before),
                                           words: "New bathroom", today: today)
        try vault.save(bath)
        var notes = try vault.allNotes()
        XCTAssertEqual(MakeProject.project(madeFrom: MakeProject.keys(for: after), in: notes, today: today)?.relativePath,
                       bath.relativePath)

        // (5) the same words again, a month later: another idea
        let later = try XCTUnwrap(DateOnly(today.date()!.addingTimeInterval(30 * 86_400)))
        XCTAssertNil(MakeProject.project(madeFrom: MakeProject.keys(for: before), in: notes, today: later))
        let week = try XCTUnwrap(DateOnly(today.date()!.addingTimeInterval(7 * 86_400)))
        XCTAssertNotNil(MakeProject.project(madeFrom: MakeProject.keys(for: before), in: notes, today: week))

        // (6) a recorded thought, renamed after its project was made
        let voice = MakeProject.Source.voiceNote(title: "Shed idea 2026-12-29")
        let shed = try vault.projectToMake(answers: .init(name: "Shed"), key: MakeProject.key(for: voice), words: "A shed.",
                                           voiceTitle: "Shed idea 2026-12-29", today: today)
        var written = try vault.save(shed)
        written.text = written.text.replacingOccurrences(of: "[[Shed idea 2026-12-29]]", with: "[[Bike shed thought]]")
        try vault.save(written)
        notes = try vault.allNotes()
        let renamed = MakeProject.Source.voiceNote(title: "Bike shed thought")
        XCTAssertNil(MakeProject.project(madeFrom: MakeProject.keys(for: renamed), in: notes, today: later))
        XCTAssertEqual(MakeProject.project(madeFrom: MakeProject.keys(for: renamed), voiceTitle: "Bike shed thought",
                                           in: notes, today: later)?.relativePath, shed.relativePath)
    }
}
