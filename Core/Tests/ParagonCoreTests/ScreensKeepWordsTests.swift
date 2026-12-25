import XCTest
@testable import ParagonCore

/// Audit of 25 Dec 2026, findings 7, 11, 14, 15, 16 and 34: a screen never loses words, and one
/// slip has a way back. One small test per finding.
final class ScreensKeepWordsTests: XCTestCase {
    var vault: Vault!
    private let fm = FileManager.default

    override func setUpWithError() throws { vault = try makeTemporaryVault() }
    override func tearDown() { removeVault(vault) }

    // MARK: 7 — Deleted

    func testRemoveTakesExactlyTheListedNotesAndNamesWhatStayed() throws {
        for title in ["Garden", "Garage", "Boat"] {
            try vault.moveToDeleted(try vault.createNote(kind: .project, title: title))
        }
        let listed = vault.deletedNotes().filter { $0.title.hasPrefix("Gar") }
        XCTAssertEqual(listed.count, 2)
        // One of them was removed on another device a moment ago: no failure.
        try vault.purge(listed[0])
        XCTAssertEqual(vault.purge(listed), [])
        XCTAssertEqual(vault.deletedNotes().map(\.title), ["Boat"], "what was not listed stays")

        let boat = vault.deletedNotes()
        try fm.setAttributes([.posixPermissions: 0o555], ofItemAtPath: vault.deletedFolderURL.path)
        defer { try? fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: vault.deletedFolderURL.path) }
        XCTAssertEqual(vault.purge(boat), boat, "a refused removal is handed back, not swallowed")
    }

    // MARK: 11 — Quick capture

    func testCaptureClosesOnlyWhenNothingIsLeftInIt() {
        XCTAssertTrue(TypedField.mayClose(text: " \n", underWay: 0, asking: false))
        XCTAssertFalse(TypedField.mayClose(text: "Buy", underWay: 0, asking: false), "typing the next one")
        XCTAssertFalse(TypedField.mayClose(text: "", underWay: 1, asking: false), "the first still files")
        XCTAssertFalse(TypedField.mayClose(text: "", underWay: 0, asking: true), "a question is open")
    }

    // MARK: 14 — templates

    func testATemplateNotHereIsNeverEmptyAndNeverWrittenOver() throws {
        let url = vault.templatesURL.appendingPathComponent("Boat trip.md")
        let stub = CloudFiles.placeholderURL(for: url)
        try fm.createDirectory(at: vault.templatesURL, withIntermediateDirectories: true)
        XCTAssertEqual(vault.readTemplate(named: "Boat trip"), .none)
        try Data().write(to: stub)
        XCTAssertEqual(vault.readTemplate(named: "Boat trip"), .coming)
        XCTAssertThrowsError(try vault.saveTemplate(named: "Boat trip", text: "x", startedFrom: ""))
        XCTAssertFalse(fm.fileExists(atPath: url.path))

        try fm.removeItem(at: stub)
        try Data([0xFF, 0xFE, 0xC3]).write(to: url)
        XCTAssertEqual(vault.readTemplate(named: "Boat trip"), .unreadable)
        XCTAssertThrowsError(try vault.saveTemplate(named: "Boat trip", text: "x", startedFrom: ""))

        let base = "one\ntwo\nthree\nfour"
        try vault.saveTemplate(named: "Boat trip", text: base)
        XCTAssertEqual(vault.readTemplate(named: "Boat trip"), .text(base))
        XCTAssertEqual(try vault.saveTemplate(named: "Boat trip", text: base + "\nfive", startedFrom: base), .saved)
    }

    func testATemplateChangedMeanwhileKeepsBothVersions() throws {
        let base = "one\ntwo\nthree\nfour"
        let theirs = "ONE\ntwo\nthree\nfour"
        try vault.saveTemplate(named: "Trip", text: theirs)
        XCTAssertEqual(try vault.saveTemplate(named: "Trip", text: "one\ntwo\nthree\nFOUR", startedFrom: base),
                       .merged("ONE\ntwo\nthree\nFOUR"))

        try vault.saveTemplate(named: "Trip", text: theirs)
        let mine = "uno\ntwo\nthree\nfour"
        guard case .copied(let copy, let now) = try vault.saveTemplate(named: "Trip", text: mine, startedFrom: base)
        else { return XCTFail("the same line changed twice is a copy") }
        XCTAssertEqual(now, theirs)
        XCTAssertEqual(vault.readTemplate(named: "Trip"), .text(theirs))
        XCTAssertEqual(vault.readTemplate(named: copy), .text(mine))
        XCTAssertTrue(vault.templateNames().contains(copy))
    }

    // MARK: 15 — the note editor

    func testAClosingEditorTakesAwayOnlyItsOwnEntry() {
        let editors = OpenEditors()
        let first = UUID(), second = UUID()
        var written: [String] = []
        editors.open(first) { written.append("first") }
        editors.open(second) { written.append("second") }
        editors.close(first)   // note to note: the old one leaves after the new one came
        editors.flushAll()
        XCTAssertEqual(written, ["second"])
        editors.open(first) { written.append("first") }
        editors.open(first) { written.append("first again") }
        editors.flushAll()
        XCTAssertEqual(written, ["second", "second", "first again"], "two open at once are both written")
    }

    func testRefusedWordsWaitForTheirEditorAndTheirFolder() {
        var shelf = UnsavedWordsShelf()
        let a = UnsavedWords(place: "Projects/Boat.md", text: "mine", startedFrom: "old", root: "/A")
        let b = UnsavedWords(place: "Projects/Boat.md", text: "also mine", startedFrom: "old", root: "/A")
        shelf.keep(a); shelf.keep(b); shelf.keep(a)
        XCTAssertNil(shelf.take("Projects/Boat.md", in: "/B"), "never into another notes folder")
        XCTAssertTrue(shelf.takeAll(in: "/B").isEmpty)
        XCTAssertEqual(shelf.take("Projects/Boat.md", in: "/A"), b, "the newest comes back on screen")
        XCTAssertEqual(shelf.takeAll(in: "/A"), [a], "the other is still there to try again")
        XCTAssertTrue(shelf.isEmpty)
    }

    // MARK: 16 — a refused line

    func testARefusedLineGoesBackInFrontOfWhatWasTypedSince() {
        XCTAssertEqual(TypedField.puttingBack(["Buy rope"], typedSince: " "), "Buy rope")
        XCTAssertEqual(TypedField.puttingBack(["Buy rope"], typedSince: "Call the yard"), "Buy rope\nCall the yard")
        XCTAssertEqual(TypedField.puttingBack(["Buy rope"], typedSince: "Call", separator: " "), "Buy rope Call")
    }

    // MARK: 34 — one slip

    func testARemovedCapturedNoteComesBackWhereItWas() throws {
        let text = "---\ntype: inbox\n---\n# Inbox\n\n## Tasks\n- [ ] Call\n\n## Notes\n- One\n- Two\n- Three\n"
        let start = Note(relativePath: "Inbox.md", kind: .inbox, text: text)
        let two = InboxNotes.lines(in: start.text)[1]
        var note = start
        let removed = try XCTUnwrap(InboxNotes.remove(two, from: &note))
        XCTAssertEqual(InboxNotes.lines(in: note.text).map(\.text), ["One", "Three"])

        var plain = note
        XCTAssertTrue(InboxNotes.putBack(removed, into: &plain))
        XCTAssertEqual(plain.text, start.text)
        XCTAssertFalse(InboxNotes.putBack(removed, into: &plain), "a second Undo adds nothing")

        // A task was captured and the neighbours went meanwhile: nothing of that is touched.
        var changed = note
        changed.text = "# Inbox\n\n## Tasks\n- [ ] Call\n- [ ] Sail\n\n## Notes\n- New\n"
        XCTAssertTrue(InboxNotes.putBack(removed, into: &changed))
        XCTAssertEqual(InboxNotes.lines(in: changed.text).map(\.text), ["New", "Two"])
        XCTAssertTrue(changed.text.contains("- [ ] Sail"))
    }

    func testReturnFilesOnlyWhenWordsWereTyped() {
        let first = FilingOrder.Place(path: "Projects/Boat.md", title: "Boat")
        XCTAssertNil(FilingOrder.placeForReturn(first, query: "  "))
        XCTAssertEqual(FilingOrder.placeForReturn(first, query: "bo"), first)
        XCTAssertNil(FilingOrder.placeForReturn(nil, query: "xyz"))
    }
}
