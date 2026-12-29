import SwiftUI
import ParagonCore

/// Build 421: what the Material panel on a project page asks the model to do. The lines live
/// in the project's `## Material` section (`Material`, in the Core); nothing is kept elsewhere.
extension AppModel {
    /// Adds one thing to the project's Material: `- [Title](address)`. An address that is
    /// already listed is not added a second time (the message says so). False when nothing was
    /// written; an error carries the words so they are not lost.
    @discardableResult
    func addMaterial(title: String, address: String, toProjectAt path: String) -> Bool {
        flushPendingEdits()
        let address = Material.cleanAddress(address)
        guard !address.isEmpty else { return false }
        guard var note = note(at: path) else {
            errorMessage = "The project is not here just now.\n\nNot added: \(address)"
            return false
        }
        let line = Material.line(title: title, address: address)
        guard Material.add(line: line, address: address, to: &note) else {
            flash("Already in Material.")
            return false
        }
        // The project's hidden id goes into the file with a write that happens anyway.
        note = note.withProjectIDWritten(taking: index.idToWrite(for: note))
        guard saveSettling(note) else {
            errorMessage = (errorMessage.map { $0 + "\n\n" } ?? "") + "Not added: \(address)"
            return false
        }
        flash("Added to Material.")
        return true
    }

    /// Takes one line out of the project's Material. The thing itself (the page, the file, the
    /// mail, the mind map) is not touched: only the line goes. Offers Undo.
    func removeMaterial(_ line: Material.Line, fromProjectAt path: String) {
        flushPendingEdits()
        guard var note = note(at: path) else { return }
        // The text of the very line that was taken out (second review: the panel's line number
        // is old once typing above the section was saved, and Undo put back a neighbour).
        guard let taken = Material.remove(line, from: &note) else { return }
        guard saveSettling(note) else { return }
        flash("\u{201C}\(line.title)\u{201D} taken out of Material.",
              offering: .material(line: taken.trimmingCharacters(in: .whitespaces), title: line.title, path: note.relativePath))
    }

    /// Undo of `removeMaterial`: the line goes back at the end of the section, unless a line
    /// with its address is there again meanwhile.
    func putMaterialBack(_ line: String, title: String, path: String) {
        guard var now = note(at: path) else {
            flash(UndoWording.noteMissing(title: title))
            return
        }
        let address = Material.lines(in: Note(relativePath: path, kind: .project, body: "## \(Material.heading)\n\(line)\n")).first?.address ?? ""
        guard Material.add(line: line, address: Material.cleanAddress(address), to: &now) else {
            flash("\u{201C}\(title)\u{201D} is in Material again already.")
            return
        }
        if saveSettling(now) { flash("\u{201C}\(title)\u{201D} put back.") }
    }

    /// True when the Seedboard on this device says it can open a project's mind map
    /// (`abilities/seedboard.json`, the word `projectMap`). Until then PARAGON offers no
    /// "Add mind map": a button must never hand something to a build that cannot take it.
    var seedboardOpensProjectMaps: Bool {
        let group = Self.outboxURL.deletingLastPathComponent()
        guard Abilities.read(named: Abilities.seedboardFile, inGroup: group)?.can("projectMap") ?? false else { return false }
        // The file is never taken back when an app is removed, so the system is asked as well
        // whether Seedboard is on this device.
        guard let link = URL(string: "seedboard://") else { return false }
        #if os(macOS)
        return NSWorkspace.shared.urlForApplication(toOpen: link) != nil
        #else
        return UIApplication.shared.canOpenURL(link)
        #endif
    }

    /// The link that opens (or makes) this project's mind map in Seedboard, as agreed between
    /// the apps: `seedboard://project?board=<uuid>&project=<id>&title=<title>&outline=<lines>`.
    /// His Project template's text when it is here now (never waits for iCloud), so the
    /// outline can leave the template's own lines out.
    private func projectTemplateText() -> String? {
        guard let vault, case .text(let text) = vault.projectTemplateForMake() else { return nil }
        return text
    }

    func mindMapLink(for note: Note, board: UUID = UUID()) -> URL? {
        guard let id = index.projectID(of: note) else { return nil }
        // Build 422: his answers (Done when, Why, First step, What could stop it, the deadline)
        // ride along as the map's outline, also for a map added after the project was made.
        return mindMapLink(projectID: id, title: note.displayTitle, outline: MakeProject.outline(of: note, template: projectTemplateText()), board: board)
    }
}
