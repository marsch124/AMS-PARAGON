import XCTest
@testable import ParagonCore

/// Build 421, "Project identity, Material, Share into a project": one test per rule.
final class Build421Tests: XCTestCase {
    private let fm = FileManager.default
    private var folders: [URL] = []

    override func tearDown() {
        folders.forEach { try? fm.removeItem(at: $0) }
        folders = []
    }

    private func newVault() throws -> Vault {
        let root = fm.temporaryDirectory.appendingPathComponent("paragon-421-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        folders.append(root)
        let vault = try Vault(rootURL: root)
        try vault.bootstrap()
        return vault
    }

    private func write(_ text: String, _ path: String, in vault: Vault) throws {
        let url = vault.url(for: path)
        try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(text.utf8).write(to: url, options: .atomic)
    }

    private func index(_ vault: Vault) throws -> NoteIndex { NoteIndex(notes: try vault.allNotes()) }

    private let oldProject = "---\ntitle: Boat shed\ntype: project\ncreated: 2026-03-01\n---\n# Boat shed\n\n## Tasks\n- [ ] Order timber\n"

    // MARK: The id

    /// A project is born with an id; a note of another kind has none; a template's `id:` line
    /// is never handed to every project made from it.
    func testAProjectIsBornWithItsOwnID() throws {
        let vault = try newVault()
        try write("---\ntitle: {{title}}\ntype: project\nid: p-aaaaaaaaaaaa\n---\n# {{title}}\n", "Templates/Project.md", in: vault)
        let a = try vault.createNote(kind: .project, title: "Summer cabin")
        let b = try vault.createNote(kind: .project, title: "Winter cabin")
        let area = try vault.createNote(kind: .area, title: "Home")
        let idA = try XCTUnwrap(a.writtenProjectID), idB = try XCTUnwrap(b.writtenProjectID)
        XCTAssertTrue(ProjectID.isWellFormed(idA))
        XCTAssertNotEqual(idA, idB)
        XCTAssertNotEqual(idA, "p-aaaaaaaaaaaa")
        XCTAssertNil(area.ownProjectID)
        XCTAssertNil(area.frontmatter.string(ProjectID.key))
        XCTAssertEqual(try index(vault).project(withID: idA)?.relativePath, a.relativePath)
        XCTAssertFalse(ProjectID.isWellFormed("p-ABCDEF012345"))
        XCTAssertEqual(ProjectID.cleaned(" P-ABCDEF012345 "), "p-abcdef012345")
        XCTAssertNil(ProjectID.cleaned("Projects/Summer cabin.md"))
    }

    /// An old project has no id written; the one worked out for it is the same before and after
    /// a rename (also a rename by an older build, which only writes `former-paths:`), and the
    /// rename's own write puts it into the file. Looking at a project writes nothing.
    func testAnOldProjectKeepsOneIDThroughARename() throws {
        let vault = try newVault()
        try write(oldProject, "Projects/Boat shed.md", in: vault)
        let before = try vault.loadNote(relativePath: "Projects/Boat shed.md")
        XCTAssertNil(before.writtenProjectID)
        let id = try XCTUnwrap(try index(vault).projectID(of: before))
        XCTAssertEqual(try String(contentsOf: vault.url(for: "Projects/Boat shed.md"), encoding: .utf8), oldProject, "only looked at")

        // Build 420 on another device renames it: the place changes, the id is still not written.
        let by420 = "---\ntitle: Boat house\ntype: project\ncreated: 2026-03-01\nformer-paths:\n  - Projects/Boat shed.md\n---\n# Boat house\n"
        XCTAssertEqual(Note(relativePath: "Projects/Boat house.md", kind: .project, text: by420).ownProjectID, id)

        // This build renames it: the id goes into the file with the rename.
        let renamed = try vault.rename(before, to: "Boat house")
        XCTAssertEqual(renamed.relativePath, "Projects/Boat house.md")
        XCTAssertEqual(renamed.writtenProjectID, id)
        let again = try index(vault)
        XCTAssertEqual(again.project(withID: id)?.relativePath, "Projects/Boat house.md", "a link by id survives the rename")
        XCTAssertEqual(try vault.rename(try vault.loadNote(relativePath: renamed.relativePath), to: "Boat hall").writtenProjectID, id)
    }

    /// Archive and Put back keep the id; a live project comes before an archived one that
    /// claims the same id; an archived project is never a place for a hand-over.
    func testArchiveKeepsTheIDAndALiveProjectComesFirst() throws {
        let vault = try newVault()
        try write(oldProject, "Projects/Boat shed.md", in: vault)
        let note = try vault.loadNote(relativePath: "Projects/Boat shed.md")
        let id = try XCTUnwrap(note.ownProjectID)
        let archived = try vault.archive(note)
        XCTAssertEqual(try vault.loadNote(relativePath: archived.relativePath).writtenProjectID, id)
        var all = try index(vault)
        XCTAssertEqual(all.project(withID: id)?.relativePath, archived.relativePath)
        let item = CaptureItem(text: "Paint", targetID: id, as: .task)
        XCTAssertEqual(all.place(for: item), .inbox(.archived(title: "Boat shed")))

        // A live project with the same id written (a restored backup beside the archived one).
        try write("---\ntitle: Boat shed\ntype: project\ncreated: 2026-03-01\nid: \(id)\n---\n# Boat shed\n", "Projects/Boat shed.md", in: vault)
        all = try index(vault)
        XCTAssertEqual(all.project(withID: id)?.relativePath, "Projects/Boat shed.md")
        XCTAssertEqual(all.place(for: item), .project(path: "Projects/Boat shed.md", title: "Boat shed"))
        // The archived one still has a name the other apps could use, and its next write changes its id.
        let second = try XCTUnwrap(all.note(path: archived.relativePath))
        XCTAssertNotNil(all.projectID(of: second))
        XCTAssertNotEqual(all.projectID(of: second), id)
        XCTAssertNotEqual(all.idToWrite(for: second), id)
    }

    /// A conflict copy carries the project's id line and is never found by it; renamed into a
    /// note of its own it gets a new id.
    func testAConflictCopyIsNotTheProject() throws {
        let vault = try newVault()
        let project = try vault.createNote(kind: .project, title: "Summer cabin")
        let id = try XCTUnwrap(project.writtenProjectID)
        var typed = project
        typed.body += "\nTyped on the phone\n"
        let copy = try vault.saveConflictCopy(of: typed, at: Date(timeIntervalSince1970: 1_800_000_000))
        XCTAssertTrue(copy.isConflictCopy)
        XCTAssertEqual(copy.frontmatter.string(ProjectID.key), id, "the copy carries the line")
        var all = try index(vault)
        XCTAssertEqual(all.project(withID: id)?.relativePath, project.relativePath)
        XCTAssertNil(all.projectID(of: copy), "a copy has no id to hand out")
        XCTAssertFalse(ShareProjects.projects(in: all).contains { $0.title.contains("conflict") })

        let own = try vault.rename(try vault.loadNote(relativePath: copy.relativePath), to: "Summer cabin, phone copy")
        let newID = try XCTUnwrap(own.writtenProjectID)
        XCTAssertNotEqual(newID, id)
        all = try index(vault)
        XCTAssertEqual(all.project(withID: id)?.relativePath, project.relativePath)
        XCTAssertEqual(all.project(withID: newID)?.relativePath, own.relativePath)
    }

    /// A thousand projects: every one has an id of its own and is found by it.
    func testAThousandProjectsEachHaveAnID() throws {
        var notes: [Note] = []
        for n in 0..<1000 {
            notes.append(Note(relativePath: "Projects/P\(n).md", kind: .project,
                              text: "---\ntitle: P\(n)\ntype: project\ncreated: 2026-01-01\n---\n# P\(n)\n"))
        }
        let all = NoteIndex(notes: notes)
        let ids = Set(notes.compactMap { all.projectID(of: $0) })
        XCTAssertEqual(ids.count, 1000)
        XCTAssertEqual(all.project(withID: all.projectID(of: notes[777]))?.relativePath, "Projects/P777.md")
        XCTAssertEqual(ShareProjects.projects(in: all).count, 1000)
        XCTAssertEqual(ShareProjects.matching("p77", in: ShareProjects.projects(in: all)).count, 11)
    }

    // MARK: Straight in by id

    /// A line with `targetID` goes into that project, as what `as` says, and writes the
    /// project's id with it. The same line shape without the new fields is filed as before.
    func testALineGoesStraightIntoItsProjectByID() throws {
        let vault = try newVault()
        try write(oldProject, "Projects/Boat shed.md", in: vault)
        let all = try index(vault)
        let project = try XCTUnwrap(all.note(path: "Projects/Boat shed.md"))
        let id = try XCTUnwrap(all.projectID(of: project))

        // The line as another app writes it: today's shape plus the optional fields.
        let line = #"{"id":"00000000-0000-0000-0000-000000000007","text":"Call the joiner","target":{"inbox":{}},"asTask":true,"createdAt":"2026-12-28T10:00:00Z","targetID":"\#(id)","key":"a1b2c3d4e5f6","as":"task"}"#
        let read = try XCTUnwrap(CaptureOutbox.lines(in: Data(line.utf8)).read.first?.item)
        XCTAssertEqual(read.targetID, id)
        XCTAssertEqual(read.asKind, .task)
        XCTAssertEqual(read.taskMark, "ta1b2c3d4e5f6")
        guard case .project(let path, let title) = all.place(for: read) else { return XCTFail("not placed in the project") }
        XCTAssertEqual(title, "Boat shed")
        let result = try vault.hand(read, intoProjectAt: path, idToWrite: all.idToWrite(for: project))
        guard case .added(let saved) = result else { return XCTFail("not added") }
        XCTAssertEqual(saved.writtenProjectID, id, "the id is written with the hand-over")
        XCTAssertEqual(saved.tasks.map(\.title), ["Order timber", "Call the joiner"])
        XCTAssertEqual(saved.tasks.last?.id, "ta1b2c3d4e5f6")

        // A milestone and a Material line.
        _ = try vault.hand(CaptureItem(text: "Roof on >2027-05-01", targetID: id, as: .milestone), intoProjectAt: path)
        _ = try vault.hand(CaptureItem(text: "Timber prices", url: URL(string: "https://example.com/timber?a=(1)"), targetID: id, as: .material), intoProjectAt: path)
        let now = try vault.loadNote(relativePath: path)
        let milestone = try XCTUnwrap(now.tasks.first { $0.tags.contains("milestone") })
        XCTAssertEqual(milestone.dueDate, DateOnly(year: 2027, month: 5, day: 1))
        XCTAssertTrue(now.body.contains("## Milestones"))
        XCTAssertEqual(Material.lines(in: now).map(\.title), ["Timber prices"])
        XCTAssertEqual(Material.lines(in: now).first?.kind, .page)
        XCTAssertEqual(Material.lines(in: now).first?.url?.host, "example.com")

        // The old shape still works: no new fields, into the Inbox.
        let old = #"{"id":"00000000-0000-0000-0000-000000000008","text":"Buy stamps","target":{"inbox":{}},"asTask":true,"createdAt":"2026-12-28T10:01:00Z"}"#
        let plain = try XCTUnwrap(CaptureOutbox.lines(in: Data(old.utf8)).read.first?.item)
        XCTAssertEqual(all.place(for: plain), .asItSays)
        XCTAssertEqual(try vault.capture(plain).openTasks.map(\.title), ["Buy stamps"])

        // The same by link, and the question for the chooser.
        let link = URL(string: "amspara://capture?text=Sand%20the%20door&targetID=\(id)&as=task&key=ffee0011")!
        let fromLink = try XCTUnwrap(CaptureItem(url: link))
        XCTAssertEqual(fromLink.targetID, id)
        XCTAssertEqual(fromLink.taskMark, "tffee0011")
        XCTAssertFalse(CaptureItem.asksForProjectChooser(link))
        XCTAssertTrue(CaptureItem.asksForProjectChooser(URL(string: "amspara-pick://capture?text=A%20mail&pick=project&note=1")!))
        XCTAssertNotNil(CaptureItem(url: URL(string: "amspara-pick://capture?text=A%20mail&pick=project&note=1")!))
        XCTAssertNil(CaptureItem(url: URL(string: "amspara://capture?text=x&targetID=../../etc")!)?.targetID)
    }

    /// A project that is not on this device yet: the line waits (a project made a minute ago on
    /// another device), and only goes to the Inbox when it is a day old and a second look found
    /// nothing either. While the folder is still coming from iCloud it always waits.
    func testALineWaitsForAProjectThatIsNotHereYet() throws {
        let all = NoteIndex(notes: [])
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let fresh = CaptureItem(text: "x", createdAt: now.addingTimeInterval(-60), targetID: "p-0123456789ab", as: .task)
        let old = CaptureItem(text: "x", createdAt: now.addingTimeInterval(-3 * 86_400), targetID: "p-0123456789ab", as: .task)
        XCTAssertEqual(all.place(for: fresh, now: now), .wait)
        XCTAssertEqual(all.place(for: fresh, now: now, firstMiss: now.addingTimeInterval(-3600)), .wait)
        XCTAssertEqual(all.place(for: old, now: now, arriving: true, firstMiss: now.addingTimeInterval(-3600)), .wait)
        XCTAssertEqual(all.place(for: old, now: now), .wait, "the first look only notes the miss")
        XCTAssertEqual(all.place(for: old, now: now, firstMiss: now.addingTimeInterval(-60)), .wait)
        XCTAssertEqual(all.place(for: old, now: now, firstMiss: now.addingTimeInterval(-600)), .inbox(.notFound))
    }

    // MARK: The key

    /// The same key is never added twice: not into the project, not anywhere else it has been
    /// moved to, and not into the Inbox.
    func testAKeyIsNeverAddedTwice() throws {
        let vault = try newVault()
        let project = try vault.createNote(kind: .project, title: "Summer cabin")
        let id = try XCTUnwrap(project.writtenProjectID)
        let item = CaptureItem(text: "Book the ferry", targetID: id, key: "a1b2c3d4e5f6", as: .task)
        guard case .added = try vault.hand(item, intoProjectAt: project.relativePath) else { return XCTFail("first time") }
        // The other device sends the same idea again, the words changed meanwhile.
        var again = item
        again.id = UUID()
        again.text = "Book the ferry to Gotland"
        guard case .alreadyThere = try vault.hand(again, intoProjectAt: project.relativePath) else { return XCTFail("added twice") }
        XCTAssertEqual(try vault.loadNote(relativePath: project.relativePath).tasks.filter { $0.title.contains("ferry") }.count, 1)

        // He moved the task into another note: the key is still known there.
        let all = try index(vault)
        XCTAssertTrue(all.holdsTask(marked: item.taskMark))
        XCTAssertFalse(all.holdsTask(marked: "ta1b2c3"), "a shorter mark is another mark")
        XCTAssertFalse(all.holdsTask(marked: nil))

        // A key that is not a mark gives the same mark every time.
        let odd = CaptureItem(text: "x", key: "Board 7 / idea 12")
        XCTAssertEqual(odd.taskMark, CaptureItem(text: "y", key: "board 7 / idea 12").taskMark)
        XCTAssertEqual(odd.taskMark?.count, 13)

        // Into the Inbox: once.
        let inbox = CaptureItem(text: "Buy stamps", key: "00ff00ff")
        XCTAssertEqual(try vault.capture(inbox).openTasks.count, 1)
        XCTAssertEqual(try vault.capture(inbox).openTasks.count, 1)

        // A Material line with the same address is one line.
        let page = CaptureItem(text: "Ferry times", url: URL(string: "https://example.com/ferry"), targetID: id, as: .material)
        guard case .added = try vault.hand(page, intoProjectAt: project.relativePath) else { return XCTFail("material") }
        var twice = page
        twice.text = "Ferry timetable"
        guard case .alreadyThere = try vault.hand(twice, intoProjectAt: project.relativePath) else { return XCTFail("material twice") }
    }

    // MARK: Material

    /// The section's lines, their groups, and what a hand-over's words become.
    func testMaterialLinesAndGroups() throws {
        let body = """
        # Cabin

        ## Material
        - [Ideas](seedboard://project?board=1234&project=p-0123456789ab)
        - [Offer](../Attachments/Offer%20joiner.pdf)
        - ![Sketch](../Pictures/sketch.png)
        - [Oiling a worktop](https://www.example.com/worktop)
        - Invoice — from Anna [Open the mail](amsmailcompanion://m?id=42)
        - Ask at the hardware shop

        ## Tasks
        - [ ] [Not material](https://example.com)
        """
        let note = Note(relativePath: "Projects/Cabin.md", kind: .project, body: body)
        let lines = Material.lines(in: note)
        XCTAssertEqual(lines.map(\.kind), [.mindMap, .file, .file, .page, .mail, .other])
        XCTAssertEqual(lines.map(\.title), ["Ideas", "Offer", "Sketch", "Oiling a worktop", "Invoice — from Anna · Open the mail", "Ask at the hardware shop"])
        XCTAssertNil(lines[1].url, "a file in the folder is no link for another app")
        XCTAssertTrue(lines[2].isPicture)
        XCTAssertEqual(Material.groups(in: note).map(\.kind), [.mindMap, .file, .page, .mail, .other])
        XCTAssertEqual(Material.Kind.page.title, "Pages and videos")

        // What comes in: a ready line, words with a link beside, a link inside the words, words only.
        XCTAssertEqual(Material.line(text: "[Open the mail](amsmailcompanion://m?id=42)", url: nil).line, "- [Open the mail](amsmailcompanion://m?id=42)")
        XCTAssertEqual(Material.line(text: "A [great] page", url: URL(string: "https://example.com/a_(b)")).line, "- [A (great) page](https://example.com/a_%28b%29)")
        XCTAssertEqual(Material.line(text: "", url: URL(string: "https://www.example.com/x")).line, "- [example.com](https://www.example.com/x)")
        XCTAssertEqual(Material.line(text: "Watch this https://example.com/v?id=1.", url: nil).line, "- [Watch this .](https://example.com/v?id=1)".replacingOccurrences(of: " .]", with: " .]"))
        XCTAssertEqual(Material.line(text: "Ask at the shop", url: nil).line, "- Ask at the shop")
        XCTAssertEqual(Material.line(text: "x", url: nil).address, "")

        // Add, not twice, and take out.
        var changed = note
        XCTAssertFalse(Material.add(line: "- [Again](https://www.example.com/worktop)", address: "https://www.example.com/worktop", to: &changed))
        XCTAssertTrue(Material.add(line: "- [New](https://example.com/new)", address: "https://example.com/new", to: &changed))
        XCTAssertEqual(Material.lines(in: changed).count, 7)
        XCTAssertTrue(changed.body.contains("- [New](https://example.com/new)\n\n## Tasks"), "at the end of its section")
        // It gives back the very line it took out (for Undo), also when the panel's line
        // number is old because lines were typed above the section meanwhile.
        var typedAbove = changed
        typedAbove.body = "A line typed above.\n" + typedAbove.body
        XCTAssertEqual(Material.remove(lines[3], from: &typedAbove), changed.lines[lines[3].lineIndex])
        XCTAssertNotNil(Material.remove(lines[3], from: &changed))
        XCTAssertFalse(Material.lines(in: changed).contains { $0.title == "Oiling a worktop" })
        XCTAssertNil(Material.remove(lines[3], from: &changed), "gone is gone")
    }

    /// Two copies that both added Material lines are put together. A line that one copy took
    /// out is never brought back by the other: that stays a conflict.
    func testTwoCopiesThatBothAddMaterialArePutTogether() throws {
        let base = "# Cabin\n\n## Material\n- [A](https://a.example)\n\n## Tasks\n- [ ] One\n"
        let mine = "# Cabin\n\n## Material\n- [A](https://a.example)\n- [Mine](https://mine.example)\n\n## Tasks\n- [ ] One\n"
        let theirs = "# Cabin\n\n## Material\n- [A](https://a.example)\n- [Theirs](https://theirs.example)\n\n## Tasks\n- [x] One\n"
        XCTAssertEqual(TextMerge.threeWayKeepingTaskMarks(base: base, mine: mine, theirs: theirs), .conflict, "the plain merge gives up")
        XCTAssertEqual(Material.threeWay(base: base, mine: mine, theirs: theirs),
                       .merged("# Cabin\n\n## Material\n- [A](https://a.example)\n- [Theirs](https://theirs.example)\n- [Mine](https://mine.example)\n\n## Tasks\n- [x] One\n"))

        // One copy took A out, the other added a line: never put together.
        let removed = "# Cabin\n\n## Material\n- [Theirs](https://theirs.example)\n\n## Tasks\n- [ ] One\n"
        XCTAssertEqual(Material.threeWay(base: base, mine: mine, theirs: removed), .conflict)
        XCTAssertEqual(Material.threeWay(base: base, mine: removed, theirs: mine), .conflict)
        // One copy changed A's title: the same.
        let retitled = "# Cabin\n\n## Material\n- [A better name](https://a.example)\n- [X](https://x.example)\n\n## Tasks\n- [ ] One\n"
        XCTAssertEqual(Material.threeWay(base: base, mine: mine, theirs: retitled), .conflict)

        // Both copies made the section: the lines of both.
        let bare = "# Cabin\n\n## Tasks\n- [ ] One\n"
        let m2 = "# Cabin\n\n## Tasks\n- [ ] One\n\n## Material\n- [Mine](https://mine.example)\n"
        let t2 = "# Cabin\n\n## Tasks\n- [ ] One\n\n## Material\n- [Theirs](https://theirs.example)\n"
        XCTAssertEqual(Material.threeWay(base: bare, mine: m2, theirs: t2),
                       .merged("# Cabin\n\n## Tasks\n- [ ] One\n\n## Material\n- [Theirs](https://theirs.example)\n- [Mine](https://mine.example)\n"))
        // What the plain merge can do, it still does alone.
        XCTAssertEqual(Material.threeWay(base: base, mine: base, theirs: theirs), .merged(theirs))
    }

    // MARK: Old lines, the list for the share sheet

    /// The age rule: a line that waited in the unread file for more than a week goes to the
    /// Inbox with its day, into no project, and ticks nothing. A line that could not be filed
    /// goes back into the unread file, so it is still known as one that waited.
    func testALineThatWaitedForAnUpdateIsNotActedOnAsNew() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        var old = CaptureItem(text: "Book the ferry", createdAt: now.addingTimeInterval(-20 * 86_400), targetID: "p-0123456789ab", as: .task)
        XCTAssertFalse(old.isLate(now: now), "only a line out of the unread file")
        old.fromUnread = true
        XCTAssertTrue(old.isLate(now: now))
        let late = old.lateForm()
        XCTAssertEqual(late.target, .inbox)
        XCTAssertNil(late.targetID)
        XCTAssertFalse(late.asTask)
        XCTAssertTrue(late.text.hasPrefix("Handed over on "))
        XCTAssertTrue(late.text.hasSuffix(": Book the ferry"))
        var fresh = CaptureItem(text: "x", createdAt: now.addingTimeInterval(-3600))
        fresh.fromUnread = true
        XCTAssertFalse(fresh.isLate(now: now))
        var tick = CaptureItem(text: "Paint", createdAt: now.addingTimeInterval(-9 * 86_400), seedboardDone: SeedboardDone(words: "Paint", board: "B", place: "inbox"))
        tick.fromUnread = true
        XCTAssertNil(tick.lateForm().seedboardDone)
        XCTAssertTrue(tick.lateForm().text.hasPrefix("Ticked in Seedboard on "))

        // Out of the unread file it is marked; when it cannot be filed it goes back there.
        let folder = fm.temporaryDirectory.appendingPathComponent("paragon-421-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        folders.append(folder)
        let outbox = CaptureOutbox(fileURL: folder.appendingPathComponent("capture-outbox.jsonl"))
        let line = #"{"id":"00000000-0000-0000-0000-000000000009","text":"Read at last","target":{"inbox":{}},"asTask":true,"createdAt":"2026-01-05T07:12:00Z"}"#
        try Data((line + "\n").utf8).write(to: outbox.unreadURL)
        struct NotNow: Error {}
        var seen: [Bool] = []
        outbox.drain { item in seen.append(item.fromUnread); throw NotNow() }
        XCTAssertEqual(seen, [true])
        XCTAssertEqual(try String(contentsOf: outbox.unreadURL, encoding: .utf8), line + "\n")
        XCTAssertFalse(fm.fileExists(atPath: outbox.fileURL.path))
        outbox.drain { item in seen.append(item.fromUnread) }
        XCTAssertEqual(seen, [true, true])
        XCTAssertFalse(fm.fileExists(atPath: outbox.unreadURL.path))
    }

    // MARK: What the second reviewer found

    /// What is handed over is kept to the last letter; a project that is itself called
    /// "Material" does not have its whole note taken for the section.
    func testNothingIsCutAndAProjectCalledMaterialKeepsItsTasks() throws {
        let long = String(repeating: "Three paragraphs about the ferry. ", count: 400)
        let made = Material.line(text: long, url: URL(string: "https://example.com/ferry"))
        XCTAssertTrue(made.line.contains(long.trimmingCharacters(in: .whitespaces)), "nothing cut")
        XCTAssertEqual(Material.cleanTitle(long).count, 300, "only a name he types is held short")

        let vault = try newVault()
        try write("---\ntitle: Material\ntype: project\n---\n# Material\n\n## Tasks\n- [ ] Buy wood\n", "Projects/Material.md", in: vault)
        var note = try vault.loadNote(relativePath: "Projects/Material.md")
        XCTAssertTrue(Material.lines(in: note).isEmpty, "the title line is not the section")
        XCTAssertTrue(Material.add(line: "- [Wood](https://example.com/wood)", address: "https://example.com/wood", to: &note))
        XCTAssertEqual(Material.lines(in: note).map(\.title), ["Wood"])
        XCTAssertTrue(note.body.contains("## Material\n- [Wood](https://example.com/wood)"))
        XCTAssertEqual(note.tasks.map(\.title), ["Buy wood"])
    }

    /// A copy that claimed another project's id is given one settled id at its next write, the
    /// same at every call; a keyed line of notes is not added twice; the marks of all notes are
    /// read in one pass; a taken file that was the unread file still says so by its name.
    func testACopyGetsOneSettledIDAndAKeyedNoteIsNotTwice() throws {
        let vault = try newVault()
        let text = "---\ntitle: Trip\ntype: project\ncreated: 2026-03-01\nid: p-0123456789ab\n---\n# Trip\n\n## Tasks\n- [ ] Pack ^t00aa11\n"
        try write(text, "Projects/Trip.md", in: vault)
        try write(text, "Projects/Trip 2.md", in: vault)
        let all = try index(vault)
        let copy = try XCTUnwrap(all.note(path: "Projects/Trip 2.md"))
        let first = try XCTUnwrap(all.idToWrite(for: copy))
        XCTAssertNotEqual(first, "p-0123456789ab")
        XCTAssertEqual(all.idToWrite(for: copy), first, "the same at every call")
        XCTAssertEqual(all.projectID(of: copy), first, "and the one handed out for it")
        XCTAssertEqual(all.taskMarks(), ["t00aa11"])

        // An `id:` line that is not PARAGON's is never written over; such a project goes by
        // its worked-out id. Only plain hex letters make a key a mark.
        try write("---\ntitle: Zettel\ntype: project\ncreated: 2026-03-02\nid: 202612281230\n---\n# Zettel\n", "Projects/Zettel.md", in: vault)
        let zettel = try vault.loadNote(relativePath: "Projects/Zettel.md")
        XCTAssertEqual(zettel.withProjectIDWritten().frontmatter.string(ProjectID.key), "202612281230")
        XCTAssertEqual(try vault.rename(zettel, to: "Zettel two").frontmatter.string(ProjectID.key), "202612281230")
        XCTAssertTrue(ProjectID.isWellFormed(try XCTUnwrap(zettel.ownProjectID)))
        XCTAssertEqual(CaptureItem(text: "x", key: "abcd").taskMark, "tabcd")
        XCTAssertNotEqual(CaptureItem(text: "x", key: "\u{FF41}\u{FF42}\u{FF43}\u{FF44}").taskMark, "t\u{FF41}\u{FF42}\u{FF43}\u{FF44}")

        let item = CaptureItem(text: "Tide table is on the fridge", asTask: false, targetID: "p-0123456789ab", key: "tide-note")
        XCTAssertEqual(try vault.hand(item, intoProjectAt: "Projects/Trip.md"), .added(try vault.loadNote(relativePath: "Projects/Trip.md")))
        guard case .alreadyThere = try vault.hand(item, intoProjectAt: "Projects/Trip.md") else { return XCTFail("added twice") }

        let folder = fm.temporaryDirectory.appendingPathComponent("paragon-421-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        folders.append(folder)
        let outbox = CaptureOutbox(fileURL: folder.appendingPathComponent("capture-outbox.jsonl"))
        let line = #"{"id":"00000000-0000-0000-0000-000000000010","text":"Left from a stopped look","target":{"inbox":{}},"asTask":true,"createdAt":"2026-01-05T07:12:00Z"}"#
        try Data((line + "\n").utf8).write(to: folder.appendingPathComponent(CaptureOutbox.fromUnreadPrefix + "LEFT.jsonl"))
        var seen: [Bool] = []
        outbox.drain { item in seen.append(item.fromUnread) }
        XCTAssertEqual(seen, [true])
    }

    /// The list for the share sheet: live projects only, the one changed last first, written
    /// once for one state.
    func testTheShareSheetsProjectList() throws {
        let vault = try newVault()
        let cabin = try vault.createNote(kind: .project, title: "Summer cabin")
        _ = try vault.createNote(kind: .project, title: "Boat")
        let done = try vault.createNote(kind: .project, title: "Old shed", extraFrontmatter: [("status", "done")])
        _ = try vault.archive(try vault.createNote(kind: .project, title: "Put away"))
        let all = try index(vault)
        let list = ShareProjects.projects(in: all)
        XCTAssertEqual(Set(list.map(\.title)), ["Summer cabin", "Boat"])
        XCTAssertEqual(list.first { $0.title == "Summer cabin" }?.id, cabin.writtenProjectID)
        XCTAssertNotNil(done.writtenProjectID)
        let group = vault.rootURL.appendingPathComponent("group", isDirectory: true)
        XCTAssertTrue(try ShareProjects(build: 421, projects: list).write(inGroup: group))
        XCTAssertFalse(try ShareProjects(build: 421, projects: list).write(inGroup: group))
        XCTAssertEqual(ShareProjects.read(inGroup: group)?.projects, list)
        XCTAssertNil(ShareProjects.read(inGroup: vault.rootURL.appendingPathComponent("nothing")))
    }
}
