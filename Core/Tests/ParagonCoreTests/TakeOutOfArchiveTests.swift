import XCTest
@testable import ParagonCore

/// Build 393 (pick 24, "Where did it go?"): **Put back** on an archived note is the other half
/// of `Vault.archive`. It moves a real file, so it is tested through the real `Vault`.
final class TakeOutOfArchiveTests: XCTestCase {
    var vault: Vault!

    override func setUpWithError() throws {
        vault = try makeTemporaryVault()
    }

    override func tearDown() {
        removeVault(vault)
    }

    private func project(_ title: String, extra: [(String, String)] = []) throws -> Note {
        var note = try vault.createNote(kind: .project, title: title, extraFrontmatter: extra)
        note.body = "- [ ] Pick the laces\n\nSize 44, the wide ones.\n"
        return try vault.save(note)
    }

    func testANoteComesBackToItsPlaceWithItsWordsAndItsStatus() throws {
        let note = try project("Buy the boots", extra: [("status", "on-hold")])
        let before = note.relativePath
        let archived = try vault.archive(note)
        XCTAssertFalse(FileManager.default.fileExists(atPath: vault.url(for: before).path))

        let back = try vault.takeOutOfArchive(archived, backTo: before, kind: .project, status: "on-hold")

        XCTAssertEqual(back.relativePath, before)
        XCTAssertTrue(FileManager.default.fileExists(atPath: vault.url(for: before).path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: vault.url(for: archived.relativePath).path))
        let read = try XCTUnwrap(vault.allNotes().first { $0.relativePath == before })
        XCTAssertEqual(read.kind, .project)
        XCTAssertEqual(read.frontmatter.string("status"), "on-hold")
        XCTAssertNil(read.frontmatter.string("archived"))
        XCTAssertNil(read.frontmatter.string("sync"))
        XCTAssertTrue(read.body.contains("- [ ] Pick the laces"))
        XCTAssertTrue(read.body.contains("Size 44, the wide ones."))
    }

    func testANameTakenAgainIsNeverWrittenOver() throws {
        let note = try project("Buy the boots")
        let before = note.relativePath
        let archived = try vault.archive(note)
        var newer = try vault.createNote(kind: .project, title: "Buy the boots")
        newer.body = "The newer note.\n"
        newer = try vault.save(newer)
        XCTAssertEqual(newer.relativePath, before)

        let back = try vault.takeOutOfArchive(archived, backTo: before, kind: .project, status: nil)

        XCTAssertNotEqual(back.relativePath, before)
        XCTAssertTrue(back.relativePath.hasSuffix("(restored).md"))
        let kept = try XCTUnwrap(vault.allNotes().first { $0.relativePath == before })
        XCTAssertTrue(kept.body.contains("The newer note."))
    }

    func testSyncThatWasOffBeforeStaysOff() throws {
        let note = try project("Private list", extra: [("sync", "false")])
        let before = note.relativePath
        let archived = try vault.archive(note)
        let back = try vault.takeOutOfArchive(archived, backTo: before, kind: .project, status: nil,
                                              syncWasOff: true)
        XCTAssertEqual(back.frontmatter.string("sync"), "false")
    }

    func testANoteThatIsNotInTheArchiveIsLeftAlone() throws {
        let note = try project("Buy the boots")
        let same = try vault.takeOutOfArchive(note, backTo: "Projects/Elsewhere.md", kind: .project, status: nil)
        XCTAssertEqual(same.relativePath, note.relativePath)
        XCTAssertTrue(FileManager.default.fileExists(atPath: vault.url(for: note.relativePath).path))
    }
}
