import XCTest
@testable import ParagonCore

/// Build 427, "A folder per project": one test per rule.
final class ProjectFiles427Tests: XCTestCase {
    private let fm = FileManager.default
    private var folders: [URL] = []

    override func tearDown() {
        folders.forEach { try? fm.removeItem(at: $0) }
        folders = []
    }

    private func newFolder() throws -> URL {
        let root = fm.temporaryDirectory.appendingPathComponent("paragon-427-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        folders.append(root)
        return root
    }

    private func newVault() throws -> Vault {
        let vault = try Vault(rootURL: try newFolder())
        try vault.bootstrap()
        return vault
    }

    private func write(_ text: String, _ path: String, in vault: Vault) throws {
        let url = vault.url(for: path)
        try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(text.utf8).write(to: url)
    }

    /// Settled once, kept through rename, archive, put back and Deleted; no other project,
    /// not even a removed one, loses its folder to a new project of the same title.
    func testTheFolderIsNamedOnceAndKept() throws {
        let vault = try newVault()
        var a = try vault.createNote(kind: .project, title: "Boat shed: roof (new) #2")
        let place = try XCTUnwrap(vault.projectFilesPlace(for: a, among: try vault.allNotes()))
        XCTAssertEqual(place, "Project Files/Boat shed roof (new) #2")
        a = try vault.save(a.withProjectFilesPlace(place))
        XCTAssertEqual(try vault.loadNote(relativePath: a.relativePath).projectFilesPlace, place, "read back from the file")
        a = try vault.rename(a, to: "Garage")
        XCTAssertEqual(a.projectFilesPlace, place)
        XCTAssertEqual(a.withProjectFilesPlace("Project Files/Other").projectFilesPlace, place)
        a = try vault.archive(a)
        XCTAssertEqual(try vault.loadNote(relativePath: a.relativePath).projectFilesPlace, place)

        let b = try vault.createNote(kind: .project, title: "Boat shed: roof (new) #2")
        XCTAssertEqual(vault.projectFilesPlace(for: b, among: try vault.allNotes()), place + " 2")
        try vault.trash(a)
        XCTAssertEqual(vault.projectFilesPlace(for: b, among: try vault.allNotes()), place + " 2", "the removed project keeps its folder")
    }

    /// A folder nobody claims is this project's, made on the other device. While notes are still
    /// coming that cannot be known, and the name is left alone.
    func testAFolderNobodyClaimsIsTakenOverOnlyWhenNew() throws {
        let vault = try newVault()
        try write("x", "Project Files/Roof/Offer.pdf", in: vault)
        let roof = try vault.createNote(kind: .project, title: "Roof")
        XCTAssertEqual(vault.projectFilesPlace(for: roof, among: []), "Project Files/Roof")
        XCTAssertEqual(vault.projectFilesPlace(for: roof, among: [], now: Date().addingTimeInterval(200_000)), "Project Files/Roof 2",
                       "the files of a project that is gone are not handed on")
        let there: Set<String> = ["Kitchen"]
        XCTAssertEqual(ProjectFiles.newPlace(title: "kitchen", claimed: [], onDisk: []), "Project Files/kitchen")
        XCTAssertEqual(ProjectFiles.newPlace(title: "kitchen", claimed: [], onDisk: there), "Project Files/kitchen 2")
        XCTAssertEqual(ProjectFiles.newPlace(title: "Kitchen", claimed: ["Project Files/KITCHEN"], onDisk: []), "Project Files/Kitchen 2")
        XCTAssertEqual(ProjectFiles.newPlace(title: "../..", claimed: [], onDisk: []), "Project Files/Project")
    }

    /// Only a place PARAGON wrote is one; his own `files:` line is never touched or followed.
    func testAForeignFilesLineIsLeftAlone() throws {
        for bad in ["../secret", "Project Files/../Projects", "Project Files/a/b", "/etc", "Projects/x", "Project Files/", "Project Files/..", "drawings"] {
            XCTAssertNil(ProjectFiles.cleaned(bad), bad)
        }
        let vault = try newVault()
        try write("---\ntitle: Pier\ntype: project\nfiles: in the blue binder\n---\n# Pier\n", "Projects/Pier.md", in: vault)
        let note = try vault.loadNote(relativePath: "Projects/Pier.md")
        XCTAssertNil(vault.projectFilesPlace(for: note, among: []) as String?)
        XCTAssertEqual(note.withProjectFilesPlace("Project Files/Pier").text, note.text)
    }

    /// A markdown file in the folder is a file: no note, not counted, not in an inside copy; an
    /// outside copy holds it with the pictures and PDFs, and not the other kinds.
    func testFilesAreNoNotesAndOnlyInOutsideCopies() throws {
        let vault = try newVault()
        let before = try vault.allNotes().count
        for name in ["Readme.md", "Plan.pdf", "Film.mov", "List.txt"] { try write("x \(name)", "Project Files/Pier/\(name)", in: vault) }
        XCTAssertEqual(try vault.allNotes().count, before)
        XCTAssertFalse(vault.isNotePath("Project Files/Pier/Readme.md"))
        XCTAssertEqual(FolderLook.look(at: vault.rootURL).noteCount, before)

        let inside = try XCTUnwrap(try vault.makeBackup(reason: "manual"))
        XCTAssertFalse(fm.fileExists(atPath: vault.backupsURL.appendingPathComponent(inside.folderName + "/Project Files").path))
        let place = try newFolder()
        _ = try vault.makeOutsideCopy(in: place, reason: "manual")
        let copied = (fm.enumerator(atPath: place.path)?.compactMap { $0 as? String } ?? []).filter { $0.contains("Project Files/Pier/") }
        XCTAssertEqual(Set(copied.map { ($0 as NSString).lastPathComponent }), ["Readme.md", "Plan.pdf", "List.txt"])
        for name in ["Readme.md", "Plan.pdf", "List.txt"] { XCTAssertTrue(ProjectFiles.isInBackups(name)) }
        XCTAssertFalse(ProjectFiles.isInBackups("Film.mov"))
        try write("x", "Project Files/Pier/Films/Two.mov", in: vault)
        XCTAssertEqual(ProjectFiles.notInBackups(at: "Project Files/Pier", root: vault.rootURL), 2)
        // A note inside a package is in no copy, and does not make the copy look short.
        try write("x", "Project Files/Pier/Text.textbundle/text.md", in: vault)
        let check = vault.checkNewestOutsideCopy(in: place)
        XCTAssertGreaterThanOrEqual(check.notes, before)
        XCTAssertEqual(check.notes, check.expectedNotes)
    }

    /// Files still in iCloud: listed as such, never in the list that holds back writes, and never
    /// written over by a file of the same name.
    func testAFileStillInICloudIsListedAndNeverWrittenOver() throws {
        let vault = try newVault()
        try write("stub", "Project Files/Pier/.Plan.pdf.icloud", in: vault)
        try write("half", "Project Files/Pier/\(ProjectFiles.unfinishedPrefix)1.tmp", in: vault)
        let items = ProjectFiles.items(at: "Project Files/Pier", root: vault.rootURL)
        XCTAssertEqual(items.map(\.name), ["Plan.pdf"])
        XCTAssertEqual(items.first?.isHere, false)
        XCTAssertEqual(vault.downloadCloudFiles(), [])

        let source = try newFolder().appendingPathComponent("Plan.pdf")
        try Data("new".utf8).write(to: source)
        XCTAssertEqual(try ProjectFiles.add(source, to: "Project Files/Pier", root: vault.rootURL), "Plan 2.pdf")
        XCTAssertEqual(try ProjectFiles.add(source, to: "Project Files/Pier", root: vault.rootURL), "Plan 3.pdf")
        let inIt = vault.url(for: "Project Files/Pier/Plan 2.pdf")
        XCTAssertEqual(try ProjectFiles.add(inIt, to: "Project Files/Pier", root: vault.rootURL), "Plan 2.pdf", "it is there already")
        XCTAssertThrowsError(try ProjectFiles.add(source.appendingPathExtension("gone"), to: "Project Files/Pier", root: vault.rootURL))
        XCTAssertEqual(ProjectFiles.items(at: "Project Files/Pier", root: vault.rootURL).count, 3)
    }

    /// A PDF shared into a project lies in its folder, and its line opens it, also with
    /// brackets in the folder's name and after the project was archived.
    func testASharedFileGoesIntoTheProjectsFolder() throws {
        let vault = try newVault()
        let note = try vault.createNote(kind: .project, title: "Pier (north) #1")
        let waiting = try newFolder()
        let source = try newFolder().appendingPathComponent("Offer.pdf")
        try Data("%PDF".utf8).write(to: source)
        let id = UUID()
        let staged = try SharedFiles.stage(source, named: "Offer.pdf", itemID: id, index: 0, root: waiting)
        var item = CaptureItem(text: "", asTask: false)
        item.id = id
        item.files = [staged]
        let place = try XCTUnwrap(vault.projectFilesPlace(for: note, among: []))
        var filed = try vault.hand(item, intoProjectAt: note.relativePath, filesRoot: waiting, filesPlace: place).note
        let path = place + "/Offer.pdf"
        XCTAssertTrue(fm.fileExists(atPath: vault.url(for: path).path))
        XCTAssertEqual(filed.projectFilesPlace, place)
        func opens(_ note: Note) -> String? {
            Material.lines(in: note).first.flatMap {
                SharedFiles.attachment(inLine: "![file](\($0.address))", notePath: note.relativePath, places: vault.linkPlaces(for: note))?.path
            }
        }
        XCTAssertEqual(opens(filed), path)
        filed = try vault.archive(filed)
        XCTAssertEqual(opens(filed), path)
    }

    func testALongEndingIsKeptWhole() {
        XCTAssertEqual(ProjectFiles.safeName("My page.webarchive"), "My page.webarchive")
        XCTAssertEqual(ProjectFiles.safeName("Map: north.excalidraw"), "Map north.excalidraw")
        XCTAssertEqual(ProjectFiles.safeName("Letter v1. last draft"), "Letter v1. last draft")
        XCTAssertEqual(ProjectFiles.safeName("Plan.PDF"), "Plan.pdf")
    }

    func testAScansName() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        XCTAssertEqual(ProjectFiles.scanName(at: Date(timeIntervalSince1970: 1_798_731_060), calendar: calendar), "Scan 2026-12-31 1531.pdf")
    }
}
