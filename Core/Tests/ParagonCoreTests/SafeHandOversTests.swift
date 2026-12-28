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
    }

    /// Rule 2: PARAGON says in the app group which build it is and what it understands — in
    /// 420 nothing yet — and reads another app's file however new or old it is.
    func testAnAppSaysWhatItCanDoInTheGroupFolder() throws {
        let group = try tempFolder()
        defer { try? fm.removeItem(at: group) }
        let file = group.appendingPathComponent("abilities/paragon.json")
        XCTAssertEqual(Abilities.paragon, [], "a word goes in with the release that can do it")

        XCTAssertTrue(try Abilities(build: 420, can: Abilities.paragon).write(named: Abilities.paragonFile, inGroup: group))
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

        // Put back (an area remembers no former path): both the old and the later link open.
        let back = try vault.takeOutOfArchive(archived, backTo: note.relativePath, kind: .area, status: nil)
        XCTAssertEqual(pictures(try vault.loadNote(relativePath: back.relativePath)),
                       ["Pictures/Boat.png", "Pictures/Gone.png", "Pictures/Later.png"])
    }
}
