import Foundation

public extension Vault {
    /// Build 393 (his pick 24): the way back for **Archive** — the other half of `archive(_:)`.
    /// The note goes to the place it had (or beside it when that name is taken again), loses the
    /// `archived:` day and the `sync: false` that archiving wrote, and gets back the status word
    /// it had before (nil: it had none). An ending (Done, Missed, Dropped) is left as it is.
    @discardableResult
    func takeOutOfArchive(_ note: Note, backTo originalPath: String, kind: ParaKind,
                          status: String?) throws -> Note {
        guard note.kind == .archive, !originalPath.isEmpty else { return note }
        try stopIfNewerOnDisk(note)
        var back = note
        back.frontmatter.remove("archived")
        back.frontmatter.remove("sync")
        if back.frontmatter.string("status") == NoteStatus.archived.rawValue {
            if let status { back.frontmatter.set("status", status) } else { back.frontmatter.remove("status") }
        }
        var target = originalPath
        if CloudFiles.exists(url(for: target)) {
            let base = String(target.dropLast(3))
            target = "\(base) (restored).md"
            var attempt = 2
            while CloudFiles.exists(url(for: target)) {
                target = "\(base) (restored \(attempt)).md"
                attempt += 1
            }
        }
        back.relativePath = target
        back.kind = kind
        back.modifiedAt = nil
        let saved = try save(back, force: true)
        try FileManager.default.removeItem(at: url(for: note.relativePath))
        return saved
    }
}
