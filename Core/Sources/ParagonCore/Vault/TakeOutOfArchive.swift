import Foundation

public extension Vault {
    /// Build 393 (his pick 24): the way back for **Archive** — the other half of `archive(_:)`.
    /// The note goes to the place it had (or beside it when that name is taken again), loses the
    /// `archived:` day and the `sync: false` that archiving wrote, and gets back the status word
    /// it had before (nil: it had none). An ending (Done, Missed, Dropped) is left as it is.
    /// `syncWasOff`: the note had `sync: false` before it was archived, so the line stays and
    /// its tasks do not start going to Reminders because of a Put back.
    @discardableResult
    func takeOutOfArchive(_ note: Note, backTo originalPath: String, kind: ParaKind,
                          status: String?, syncWasOff: Bool = false) throws -> Note {
        guard note.kind == .archive, !originalPath.isEmpty else { return note }
        try stopIfNewerOnDisk(note)
        // Build 421: a project's id is written in this same write, from the place it had.
        var back = note.withProjectIDWritten()
        back.frontmatter.remove("archived")
        if !syncWasOff { back.frontmatter.remove("sync") }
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
        back = back.rememberingFormerPath(note.relativePath)  // build 407
        // Build 414: moved back, not written anew and removed (see `moveThenWrite`).
        return try moveThenWrite(back, from: note.relativePath)
    }
}
