import XCTest
@testable import ParagonCore

/// Build 420, "Safe hand-overs": one test per rule, named by what it guards.
final class SafeHandOversTests: XCTestCase {
    private struct NotNow: Error {}
    private let fm = FileManager.default

    private func tempFolder() throws -> URL {
        let folder = fm.temporaryDirectory.appendingPathComponent("ams-para-tests-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    private func lines(_ url: URL) -> [String] {
        ((try? String(contentsOf: url, encoding: .utf8)) ?? "").split(separator: "\n").map(String.init)
    }

    // The waiting-list line as the other apps write it today (Seedboard, Packing, Beast Mode,
    // SimCard Menu, the share sheet), and the same with fields a later build adds.
    private let plain = #"{"id":"00000000-0000-0000-0000-000000000001","text":"Buy stamps","target":{"inbox":{}},"asTask":true,"createdAt":"2026-01-05T07:12:00Z"}"#
    private let withMore = #"{"id":"00000000-0000-0000-0000-000000000002","text":"Book the ferry","target":{"inbox":{}},"asTask":true,"createdAt":"2026-01-05T07:13:00Z","targetID":"p-0123456789ab","key":"a1b2c3d4e5f6","as":"milestone"}"#
    private let newKind = #"{"kind":"something-later","words":"Not known yet","when":"2026-01-05T07:14:00Z"}"#
    private let cutOff = #"{"id":"00000000-0000-0000-0000-000000000042","text":"Half a li"#

    /// Rule 1: a line this build cannot read is kept in a file of its own, byte for byte,
    /// counted, never doubled, and taken in once it can be read. The lines it can read are
    /// filed as before, and one that goes back into the outbox keeps every field it came with.
    func testALineThisBuildCannotReadIsKeptAndCounted() throws {
        let folder = try tempFolder()
        defer { try? fm.removeItem(at: folder) }
        let outbox = CaptureOutbox(fileURL: folder.appendingPathComponent("capture-outbox.jsonl"))
        try Data(([plain, newKind, withMore, "", cutOff].joined(separator: "\r\n") + "\n").utf8).write(to: outbox.fileURL)

        // The newer line is read (its extra fields are passed over) but cannot be filed now.
        var filed: [String] = []
        let first = outbox.drain { item in
            if item.text == "Book the ferry" { throw NotNow() }
            filed.append(item.text)
        }
        XCTAssertEqual(filed, ["Buy stamps"])
        XCTAssertEqual(first.kept.map(\.text), ["Book the ferry"])
        XCTAssertEqual(lines(outbox.unreadURL), [newKind, cutOff], "kept as they were written")
        XCTAssertEqual(outbox.unreadCount, 2)
        XCTAssertEqual(lines(outbox.fileURL), [withMore], "back in the outbox with targetID, key and as")
        XCTAssertEqual((try fm.contentsOfDirectory(atPath: folder.path)).filter { CaptureOutbox.isTakenFile($0) }, [])
        // The pictures that wait for a line nobody can read yet are not cleared away.
        XCTAssertTrue(outbox.idsNamedInWaitingFiles().contains(UUID(uuidString: "00000000-0000-0000-0000-000000000042")!))

        // The app was closed half-way: the taken file still holds a line that is already kept.
        try Data((newKind + "\n").utf8).write(to: folder.appendingPathComponent("capture-outbox.stopped.jsonl"))
        outbox.drain { filed.append($0.text) }
        XCTAssertEqual(filed, ["Buy stamps", "Book the ferry"])
        XCTAssertEqual(lines(outbox.unreadURL), [newKind, cutOff], "never twice")

        // After an update a kept line can be read: it is filed, the rest stays kept.
        try Data(([newKind, plain.replacingOccurrences(of: "Buy stamps", with: "Read at last"), cutOff]
            .joined(separator: "\n") + "\n").utf8).write(to: outbox.unreadURL)
        outbox.drain { filed.append($0.text) }
        XCTAssertEqual(filed.last, "Read at last")
        XCTAssertEqual(lines(outbox.unreadURL), [newKind, cutOff])
        XCTAssertEqual(UnreadHandOvers.value(outbox.unreadCount), "2 kept")
        XCTAssertEqual(UnreadHandOvers.value(0), "None")
        // The cut-off line is damaged: the words do not promise that an update will read it.
        XCTAssertEqual(outbox.unread.damaged, 1)
        XCTAssertTrue(UnreadHandOvers.hint(2, damaged: 1).contains("1 is damaged"))
        XCTAssertFalse(UnreadHandOvers.hint(1, damaged: 1).contains("update"))

        // Another app writes into the taken file while PARAGON is filing from it (it had the
        // outbox open before it was taken): its line is filed too, not removed with the file.
        try Data((plain + "\n").utf8).write(to: outbox.fileURL)
        var late: [String] = []
        outbox.drain { item in
            late.append(item.text)
            guard item.text == "Buy stamps" else { return }
            let taken = try XCTUnwrap(try self.fm.contentsOfDirectory(atPath: folder.path).first { CaptureOutbox.isTakenFile($0) })
            let handle = try FileHandle(forWritingTo: folder.appendingPathComponent(taken))
            try handle.seekToEnd()
            try handle.write(contentsOf: Data((self.withMore + "\n").utf8))
            try handle.close()
        }
        XCTAssertEqual(late, ["Buy stamps", "Book the ferry"])

        // A file that ends in the middle of a line: the next line is not glued onto the half.
        try Data(cutOff.utf8).write(to: outbox.fileURL)
        try outbox.append(CaptureItem(text: "Whole line"))
        XCTAssertEqual(outbox.peek().map(\.text), ["Whole line"])

        // The unread file cannot be written: the line stays in its taken file, which stays.
        try fm.removeItem(at: outbox.unreadURL)
        try fm.createDirectory(at: outbox.unreadURL, withIntermediateDirectories: true)
        try fm.removeItem(at: outbox.fileURL)
        try Data((newKind + "\n").utf8).write(to: outbox.fileURL)
        outbox.drain { _ in }
        let left = try fm.contentsOfDirectory(atPath: folder.path).filter { CaptureOutbox.isTakenFile($0) }
        XCTAssertEqual(left.count, 1)
        XCTAssertEqual(lines(folder.appendingPathComponent(try XCTUnwrap(left.first))), [newKind])
    }

    /// Rule 2: PARAGON says in the app group which build it is and what it understands — in
    /// 420 nothing yet — and reads another app's file however new or old it is.
    func testAnAppSaysWhatItCanDoInTheGroupFolder() throws {
        let group = try tempFolder()
        defer { try? fm.removeItem(at: group) }
        let file = group.appendingPathComponent("abilities/paragon.json")
        XCTAssertEqual(Abilities.paragon, ["targetID", "key", "pickProject", "doneByKey", "worked"], "a word goes in with the release that can do it (421, 425, 429)")

        XCTAssertTrue(try Abilities(build: 420, can: []).write(named: Abilities.paragonFile, inGroup: group))
        XCTAssertEqual(try String(contentsOf: file, encoding: .utf8), #"{"build":420,"can":[]}"#)
        XCTAssertFalse(try Abilities(build: 420, can: []).write(named: Abilities.paragonFile, inGroup: group), "not written again")
        XCTAssertTrue(try Abilities(build: 421, can: ["targetID"]).write(named: Abilities.paragonFile, inGroup: group))
        XCTAssertEqual(Abilities.read(named: Abilities.paragonFile, inGroup: group), Abilities(build: 421, can: ["targetID"]))

        let other = group.appendingPathComponent("abilities/seedboard.json")
        try Data(#"{"build":"24","can":["projectMap","tied"],"later":{"x":1}}"#.utf8).write(to: other)
        let seedboard = try XCTUnwrap(Abilities.read(named: Abilities.seedboardFile, inGroup: group))
        XCTAssertEqual(seedboard.build, 24)
        XCTAssertTrue(seedboard.can("tied"))
        XCTAssertFalse(seedboard.can("milestone"))
        try Data(#"{"build":2"#.utf8).write(to: other)
        XCTAssertNil(Abilities.read(named: Abilities.seedboardFile, inGroup: group), "half a file can do nothing")
        XCTAssertNil(Abilities.read(named: Abilities.pomoTimerFile, inGroup: group))
    }

    /// Rule 3: a line break in a value is one space, so the block stays the note's facts.
    func testALineBreakInAValueNeverLosesTheNotesFacts() throws {
        var note = Note(relativePath: "Projects/Trip.md", kind: .project,
                        text: "---\ntitle: Trip\ntype: project\ndue: 2027-03-01\n---\n\n# Trip\n")
        note.frontmatter.set("title", "Trip \r\n to Rome\u{2028}in March\n")
        note.frontmatter.set("tags", list: ["one\ntwo", "three"])
        XCTAssertEqual(note.frontmatter.string("title"), "Trip to Rome in March")
        let again = Note(relativePath: note.relativePath, kind: .project, text: note.text)
        XCTAssertEqual(again.title, "Trip to Rome in March")
        XCTAssertEqual(again.frontmatter.string("due"), "2027-03-01")
        XCTAssertEqual(again.frontmatter.string("type"), "project")
        XCTAssertEqual(again.frontmatter.list("tags"), ["one two", "three"])
        XCTAssertEqual(again.frontmatter, note.frontmatter, "what is held is what is read back")

        // A title a build before 420 wrote over two lines is healed when it is read — plain,
        // or in quotes with a colon on its second line — and the note's next save writes it on
        // one line, so the older build reads it again too.
        func read(_ block: String) -> Note {
            Note(relativePath: "Projects/Old.md", kind: .project, text: "---\n" + block + "\n---\nBody\n")
        }
        let plain = read("title: Trip\nto Rome\nin March\ntype: project\ndue: 2027-03-01")
        XCTAssertEqual(plain.title, "Trip to Rome in March")
        XCTAssertEqual(plain.frontmatter.string("due"), "2027-03-01")
        XCTAssertTrue(plain.text.hasPrefix("---\ntitle: Trip to Rome in March\ntype: project\ndue: 2027-03-01\n---\n"))
        let quoted = read("title: \"Trip\nRome: day 1, \\\"old\\\" town\"\ndue: 2027-03-01")
        XCTAssertEqual(quoted.title, "Trip Rome: day 1, \"old\" town")
        XCTAssertEqual(quoted.frontmatter.keys, ["title", "due"])
        XCTAssertEqual(read(quoted.frontmatter.serialized().dropFirst(4).dropLast(5).description).title, quoted.title)
        // What was read correctly before is read the same way.
        XCTAssertEqual(read("title: \"Trip: one\"\ndue: 2027-03-01").title, "Trip: one")
        XCTAssertEqual(read("title: Trip\n# a comment\ndue: 2027-03-01").frontmatter.string("due"), "2027-03-01")
        // Not a title: a task under it, words after a title in quotes, prose between two rules.
        XCTAssertTrue(read("title: Today\n- [ ] Call Anna").frontmatter.isEmpty)
        XCTAssertTrue(read("title: \"Trip\"\nmore words").frontmatter.isEmpty)
        XCTAssertTrue(read("Note: a draft\nmore words").frontmatter.isEmpty)

        // A new note and a rename: the title is one line before it reaches the file.
        let root = try tempFolder()
        defer { try? fm.removeItem(at: root) }
        let vault = try Vault(rootURL: root)
        try vault.bootstrap()
        let made = try vault.createNote(kind: .project, title: "Book\nthe ferry", extraFrontmatter: [("due", "2027-04-02")])
        let read = try vault.loadNote(relativePath: made.relativePath)
        XCTAssertEqual(read.title, "Book the ferry")
        XCTAssertEqual(read.frontmatter.string("due"), "2027-04-02")
        XCTAssertEqual(read.kind, .project)
        let renamed = try vault.rename(read, to: "Book the\nnight ferry")
        let reread = try vault.loadNote(relativePath: renamed.relativePath)
        XCTAssertEqual(reread.title, "Book the night ferry")
        XCTAssertEqual(reread.frontmatter.string("due"), "2027-04-02")
    }

    /// Rule 4: a picture and a PDF still open after their note is archived and after it is put
    /// back — also one added while it was archived — and the note's words are not rewritten.
    func testAFileLinkStillOpensAfterItsNoteIsArchived() throws {
        let root = try tempFolder()
        defer { try? fm.removeItem(at: root) }
        let vault = try Vault(rootURL: root)
        try vault.bootstrap()
        for file in ["Pictures/Boat.png", "Pictures/Later.png", "Attachments/Ticket.pdf"] {
            try fm.createDirectory(at: vault.url(for: file).deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data("x".utf8).write(to: vault.url(for: file))
        }
        var note = try vault.createNote(kind: .area, title: "Sailing")
        let words = "![Boat](../Pictures/Boat.png)\n[Ticket](../Attachments/Ticket.pdf)\n![Gone](../Pictures/Gone.png)\n"
        note.body += words
        note = try vault.save(note)
        func pictures(_ n: Note, old: Bool = false) -> [String] {
            Pictures.matches(in: n.body, notePath: n.relativePath, places: old ? nil : vault.linkPlaces(for: n)).map(\.path)
        }
        func pdfs(_ n: Note) -> [String] {
            SharedFiles.pdfMatches(in: n.body, notePath: n.relativePath, places: vault.linkPlaces(for: n)).map(\.path)
        }
        XCTAssertEqual(pictures(note), ["Pictures/Boat.png", "Pictures/Gone.png"])

        var archived = try vault.loadNote(relativePath: try vault.archive(note).relativePath)
        XCTAssertTrue(archived.body.hasSuffix(words), "the links are read differently, not rewritten")
        XCTAssertEqual(pictures(archived, old: true).first, "Archive/Pictures/Boat.png", "what build 419 made of it")
        XCTAssertEqual(pictures(archived), ["Pictures/Boat.png", "Archive/Pictures/Gone.png"],
                       "a file that is nowhere reads as written, as before")
        XCTAssertEqual(pdfs(archived), ["Attachments/Ticket.pdf"])
        XCTAssertEqual(SharedFiles.attachment(inLine: "[Ticket](../Attachments/Ticket.pdf)", notePath: archived.relativePath,
                                              places: vault.linkPlaces(for: archived))?.path, "Attachments/Ticket.pdf")

        // A picture added while the note is archived is written from where it is now.
        archived.body += SharedFiles.link(toFile: "Later.png", fromNote: archived.relativePath) + "\n"
        archived = try vault.save(archived)
        XCTAssertEqual(pictures(archived), ["Pictures/Boat.png", "Archive/Pictures/Gone.png", "Pictures/Later.png"])

        // A former path is words in a note: one that climbs out of the notes folder is not used.
        var climbing = archived
        climbing.frontmatter.set(Note.formerPathsKey, list: ["../../outside/Note.md", "/tmp/Note.md", "Areas/Sailing.md"])
        XCTAssertEqual(LinkPlaces.formerPlaces(of: climbing, archiveFolder: "Archive"), ["Areas/Sailing.md"])

        // Put back (an area remembers no former path): both the old and the later link open.
        let back = try vault.takeOutOfArchive(archived, backTo: note.relativePath, kind: .area, status: nil)
        XCTAssertEqual(pictures(try vault.loadNote(relativePath: back.relativePath)),
                       ["Pictures/Boat.png", "Pictures/Gone.png", "Pictures/Later.png"])
    }
}
