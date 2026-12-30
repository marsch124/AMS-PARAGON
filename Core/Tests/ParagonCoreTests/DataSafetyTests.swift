import XCTest
@testable import ParagonCore

/// The data-safety rules of build 414: one small test per rule. There is no iCloud in a test,
/// so "still coming from iCloud" is made the way iCloud itself makes it: a hidden placeholder
/// ".name.icloud" where the file belongs.
final class DataSafetyTests: XCTestCase {
    var vault: Vault!
    private let fm = FileManager.default

    override func setUpWithError() throws {
        vault = try makeTemporaryVault()
    }

    override func tearDown() {
        removeVault(vault)
    }

    /// Turns a file into "not on this device yet": the file goes, its placeholder stands.
    private func makeStillComing(_ url: URL) throws {
        try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? fm.removeItem(at: url)
        try Data().write(to: CloudFiles.placeholderURL(for: url))
    }

    private func arrive(_ url: URL, _ data: Data) throws {
        try? fm.removeItem(at: CloudFiles.placeholderURL(for: url))
        try data.write(to: url)
    }

    // MARK: The small shared lists

    func testSavedSearchesStillComingAreNeverWrittenOver() throws {
        let url = vault.stateFolderURL.appendingPathComponent("searches.json")
        try makeStillComing(url)
        // Shown as none, and at once — never a wait.
        XCTAssertEqual(vault.savedSearches(), [])
        XCTAssertThrowsError(try vault.addSavedSearch(name: "Overdue", query: "overdue")) { error in
            guard case VaultError.listNotHereYet = error else { return XCTFail("\(error)") }
        }
        XCTAssertFalse(fm.fileExists(atPath: url.path), "nothing was written into the other device's place")
        // The other device's list arrives; the new row joins it.
        try arrive(url, try JSONEncoder().encode([SavedSearch(name: "From the Mac", query: "tag:mac")]))
        let all = try vault.addSavedSearch(name: "Overdue", query: "overdue")
        XCTAssertEqual(all.map(\.name), ["From the Mac", "Overdue"])
    }

    func testTagsStillComingAreNeverWrittenOverAndItIsSaid() throws {
        try makeStillComing(vault.knownTagsURL)
        XCTAssertEqual(vault.knownTags(), [])
        XCTAssertThrowsError(try vault.rememberTag("someday"))
        XCTAssertThrowsError(try vault.forgetTag("someday"))
        XCTAssertFalse(fm.fileExists(atPath: vault.knownTagsURL.path))
        try arrive(vault.knownTagsURL, try JSONEncoder().encode(["waiting"]))
        try vault.rememberTag("someday")
        XCTAssertEqual(vault.knownTags(), ["waiting", "someday"])
        // Forgetting a tag that is not on the list writes nothing at all.
        let before = try fm.attributesOfItem(atPath: vault.knownTagsURL.path)[.modificationDate] as? Date
        try vault.forgetTag("never-made")
        let after = try fm.attributesOfItem(atPath: vault.knownTagsURL.path)[.modificationDate] as? Date
        XCTAssertEqual(before, after)
    }

    func testFirstPicksStillComingAreNeverWrittenOver() throws {
        try makeStillComing(vault.firstPicksURL)
        XCTAssertThrowsError(try vault.firstPicksForChange()) { error in
            guard case VaultError.listNotHereYet = error else { return XCTFail("\(error)") }
        }
        // No file at all is a first use, not an error.
        try fm.removeItem(at: CloudFiles.placeholderURL(for: vault.firstPicksURL))
        XCTAssertNoThrow(try vault.firstPicksForChange())
    }

    func testTheSmallSharedFilesAreAskedFor() throws {
        try makeStillComing(vault.knownTagsURL)
        try makeStillComing(vault.stateFolderURL.appendingPathComponent("searches.json"))
        XCTAssertEqual(Set(vault.fetchStateFiles()), ["tags.json", "searches.json"])
    }

    // MARK: Settings

    func testSettingsStillComingAreNeverReplacedByTheStandardOnes() throws {
        // A vault the Mac set up with its own folder names, opened on a phone that has only
        // the settings file's placeholder.
        let root = fm.temporaryDirectory.appendingPathComponent("ams-para-tests-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: root) }
        let configURL = root.appendingPathComponent(".ams-para/config.json")
        try makeStillComing(configURL)

        let opened = try Vault(rootURL: root)
        XCTAssertTrue(opened.configIsStandIn)
        try opened.bootstrap()
        XCTAssertFalse(fm.fileExists(atPath: root.appendingPathComponent("Projects").path),
                       "no standard folders beside a vault whose own names are not known yet")

        var changed = opened.config
        changed.inboxFile = "In.md"
        XCTAssertThrowsError(try opened.save(config: changed)) { error in
            guard case VaultError.settingsNotHereYet = error else { return XCTFail("\(error)") }
        }

        // The real settings arrive. A change made from the stand-in is refused once more and
        // the real ones are taken over; after that, changes are saved as always.
        var real = VaultConfig()
        real.projectsFolder = "1 Projects"
        try arrive(configURL, try JSONEncoder().encode(real))
        XCTAssertThrowsError(try opened.save(config: changed)) { error in
            guard case VaultError.settingsJustArrived = error else { return XCTFail("\(error)") }
        }
        XCTAssertEqual(opened.config.projectsFolder, "1 Projects")
        XCTAssertFalse(opened.configIsStandIn)
        var next = opened.config
        next.inboxFile = "In.md"
        try opened.save(config: next)
        XCTAssertEqual(try opened.loadConfig().projectsFolder, "1 Projects")
        XCTAssertEqual(try opened.loadConfig().inboxFile, "In.md")
    }

    // MARK: Saving a note

    func testAVersionWithAnOlderDateIsStillAnotherVersion() throws {
        var note = try vault.createNote(kind: .project, title: "Trip")
        // The other device's version arrives carrying an OLDER date (its clock runs behind).
        let url = vault.url(for: note.relativePath)
        try (note.text + "\nFrom the other device\n").write(to: url, atomically: true, encoding: .utf8)
        try fm.setAttributes([.modificationDate: Date(timeIntervalSinceNow: -3_600)], ofItemAtPath: url.path)

        note.text += "\nTyped here\n"
        XCTAssertThrowsError(try vault.save(note)) { error in
            guard case VaultError.modifiedOnDisk = error else { return XCTFail("\(error)") }
        }
        XCTAssertTrue(try String(contentsOf: url, encoding: .utf8).contains("From the other device"),
                      "the other device's words are still there")
        XCTAssertTrue(Vault.isAnotherVersion(onDisk: Date(timeIntervalSince1970: 100), loaded: Date(timeIntervalSince1970: 50)))
        XCTAssertTrue(Vault.isAnotherVersion(onDisk: Date(timeIntervalSince1970: 50), loaded: Date(timeIntervalSince1970: 100)))
        XCTAssertFalse(Vault.isAnotherVersion(onDisk: Date(timeIntervalSince1970: 100.4), loaded: Date(timeIntervalSince1970: 100)))
    }

    // MARK: Rename, archive, delete, put back: one file all the way

    func testRenameArchiveDeleteAndPutBackKeepOneFile() throws {
        func markdownFiles() -> [String] {
            let walker = fm.enumerator(at: vault.rootURL, includingPropertiesForKeys: nil)
            let rootName = vault.rootURL.lastPathComponent + "/"
            return (walker?.compactMap { $0 as? URL } ?? [])
                .filter { $0.pathExtension == "md" && $0.lastPathComponent.contains("Ferr") }
                // Whatever is under Deleted carries a date stamp before its name; it is counted, not named.
                .compactMap { $0.path.components(separatedBy: rootName).last }
        }
        var note = try vault.createNote(kind: .project, title: "Ferri")
        note.text += "\nBook the cabin\n"
        note = try vault.save(note)

        let renamed = try vault.rename(note, to: "Ferry")
        XCTAssertEqual(markdownFiles(), [renamed.relativePath])
        XCTAssertTrue(try vault.loadNote(relativePath: renamed.relativePath).text.contains("Book the cabin"))

        let archived = try vault.archive(try vault.loadNote(relativePath: renamed.relativePath))
        XCTAssertEqual(markdownFiles(), [archived.relativePath])
        XCTAssertTrue(archived.relativePath.hasPrefix(vault.config.archiveFolder + "/"))

        try vault.moveToDeleted(try vault.loadNote(relativePath: archived.relativePath))
        XCTAssertEqual(markdownFiles().count, 1)
        XCTAssertFalse(fm.fileExists(atPath: vault.url(for: archived.relativePath).path))
        let deleted = try XCTUnwrap(vault.deletedNotes().first)
        XCTAssertEqual(deleted.originalPath, archived.relativePath)

        let back = try vault.restore(deleted)
        XCTAssertEqual(back.relativePath, archived.relativePath)
        XCTAssertEqual(markdownFiles(), [archived.relativePath])
        XCTAssertTrue(back.text.contains("Book the cabin"))
        XCTAssertFalse(back.text.contains("deleted-from"))
        XCTAssertTrue(vault.deletedNotes().isEmpty)
    }

    func testPutBackNeverLandsOnANoteStillComing() throws {
        let note = try vault.createNote(kind: .resource, title: "Knots")
        let path = note.relativePath
        try vault.moveToDeleted(note)
        // Meanwhile another device made a note of that name; here it is only a placeholder.
        try makeStillComing(vault.url(for: path))
        let back = try vault.restore(try XCTUnwrap(vault.deletedNotes().first))
        XCTAssertNotEqual(back.relativePath, path)
        XCTAssertTrue(back.relativePath.contains("(restored)"))
        XCTAssertTrue(fm.fileExists(atPath: CloudFiles.placeholderURL(for: vault.url(for: path)).path),
                      "the note on its way was left alone")
    }

    func testADeletedNoteWithoutItsLineCountsFromTheDayInItsName() throws {
        // The app was stopped at the wrong moment, or the name reached this device before
        // the words: a file in Deleted without `deleted:`. Last edited two years ago.
        try fm.createDirectory(at: vault.deletedFolderURL, withIntermediateDirectories: true)
        let name = "2026-12-20 0915 Knots.md"
        let url = vault.deletedFolderURL.appendingPathComponent(name)
        try "---\ntitle: Knots\ntype: resource\n---\nBowline\n".write(to: url, atomically: true, encoding: .utf8)
        try fm.setAttributes([.modificationDate: Date(timeIntervalSinceNow: -2 * 365 * 86_400)], ofItemAtPath: url.path)

        let stamp = try XCTUnwrap(Vault.deletedStamp(inFileName: name))
        XCTAssertEqual(try XCTUnwrap(vault.deletedNotes().first).deletedAt, stamp)
        // Ten days after it was deleted, the 30-day clear-out leaves it alone.
        vault.purgeDeleted(olderThan: 30, now: stamp.addingTimeInterval(10 * 86_400))
        XCTAssertTrue(fm.fileExists(atPath: url.path))
        XCTAssertNil(Vault.deletedStamp(inFileName: "Knots.md"))
        // And a note deleted the ordinary way carries its two lines before it is moved.
        let note = try vault.createNote(kind: .resource, title: "Splices")
        try vault.moveToDeleted(note)
        let moved = try XCTUnwrap(vault.deletedNotes().first { $0.title == "Splices" })
        XCTAssertEqual(moved.originalPath, note.relativePath)
    }

    func testPutBackFromArchiveKeepsOneFile() throws {
        let note = try vault.createNote(kind: .project, title: "Regatta")
        let archived = try vault.archive(note)
        let back = try vault.takeOutOfArchive(try vault.loadNote(relativePath: archived.relativePath),
                                              backTo: note.relativePath, kind: .project, status: nil, syncWasOff: false)
        XCTAssertEqual(back.relativePath, note.relativePath)
        XCTAssertFalse(fm.fileExists(atPath: vault.url(for: archived.relativePath).path))
        XCTAssertTrue(fm.fileExists(atPath: vault.url(for: note.relativePath).path))
    }

    // MARK: Backups

    func testACopyCutOffHalfWayIsNotABackup() throws {
        _ = try vault.createNote(kind: .project, title: "Trip")
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let whole = try XCTUnwrap(vault.makeBackup(reason: "manual", now: now))
        XCTAssertFalse(fm.fileExists(atPath: vault.backupsURL.appendingPathComponent(whole.folderName)
            .appendingPathComponent(Vault.unfinishedFileName).path), "a whole copy carries no mark")

        // Two copies that were cut off: one an hour ago (another device may still be at it),
        // one three days ago.
        func cutOff(_ date: Date) throws -> URL {
            let folder = vault.backupsURL.appendingPathComponent("\(VaultBackup.formatter.string(from: date))~daily")
            try fm.createDirectory(at: folder.appendingPathComponent("Projects"), withIntermediateDirectories: true)
            try "half".write(to: folder.appendingPathComponent("Projects/Trip.md"), atomically: true, encoding: .utf8)
            try Data().write(to: folder.appendingPathComponent(Vault.unfinishedFileName))
            return folder
        }
        let recent = try cutOff(now.addingTimeInterval(-3_600))
        let old = try cutOff(now.addingTimeInterval(-3 * 86_400))
        XCTAssertEqual(vault.backups().map(\.folderName), [whole.folderName], "neither is listed or offered")

        // The next copy clears the old one away and leaves the recent one alone.
        _ = try vault.createNote(kind: .project, title: "Second trip")
        _ = try XCTUnwrap(vault.makeBackup(reason: "manual", prune: false, now: now.addingTimeInterval(60)))
        XCTAssertFalse(fm.fileExists(atPath: old.path))
        XCTAssertTrue(fm.fileExists(atPath: recent.path))
        XCTAssertEqual(vault.backups().count, 2)
    }

    // MARK: Widget ticks

    func testWidgetTicksStayOnDiskUntilTheyAreInTheNotes() throws {
        let folder = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? fm.removeItem(at: folder) }
        let queue = WidgetTickQueue(container: folder)
        let noon = Date(timeIntervalSince1970: 1_794_000_000)
        func tick(_ title: String, _ key: String) -> WidgetTick {
            WidgetTick(key: key, notePath: "Projects/Race.md", taskID: nil, title: title, due: nil, at: noon, ticked: true)
        }
        func files() -> [String] { ((try? fm.contentsOfDirectory(atPath: folder.path)) ?? []).sorted() }

        // Nothing waiting: the work is not called.
        queue.drain { _ in XCTFail("nothing to apply"); return [] }

        try queue.append(tick("Book the hotel", "a"))
        try queue.append(tick("Pack", "b"))
        var seenWhileApplying: [String] = []
        queue.drain { ticks in
            XCTAssertEqual(ticks.map(\.title).sorted(), ["Book the hotel", "Pack"])
            seenWhileApplying = files()
            return ticks.filter { $0.title == "Pack" }   // its note has not arrived: it waits
        }
        XCTAssertEqual(seenWhileApplying.count, 1, "the taken ticks are on disk while they are applied")
        XCTAssertEqual(queue.pending().map(\.title), ["Pack"])
        XCTAssertEqual(files(), [WidgetTickQueue.fileName], "and the taken file is gone when they are in")

        // A run that was stopped half-way left its taken file: the next run starts from it.
        try fm.moveItem(at: folder.appendingPathComponent(WidgetTickQueue.fileName),
                        to: folder.appendingPathComponent("widget-ticks.STOPPED.jsonl"))
        // Build 425: the widget still sees it (it saw nothing before, and drew the line open).
        XCTAssertEqual(queue.pending().map(\.title), ["Pack"])
        var again: [String] = []
        queue.drain { ticks in again = ticks.map(\.title); return [] }
        XCTAssertEqual(again, ["Pack"])
        XCTAssertEqual(files(), [])

        // A leftover is applied whatever its age (audit finding 17 b; it was thrown away
        // after a day before).
        try queue.append(tick("Book the hotel", "a"))
        let old = folder.appendingPathComponent("widget-ticks.OLD.jsonl")
        try fm.moveItem(at: folder.appendingPathComponent(WidgetTickQueue.fileName), to: old)
        try fm.setAttributes([.modificationDate: Date(timeIntervalSinceNow: -3 * 86_400)], ofItemAtPath: old.path)
        var late: [String] = []
        queue.drain { ticks in late = ticks.map(\.title); return [] }
        XCTAssertEqual(late, ["Book the hotel"])
        XCTAssertEqual(files(), [])
    }
}
