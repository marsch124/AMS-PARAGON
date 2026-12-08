import Foundation

/// Build 393 (his pick 2): **Pinned notes** — a short shelf that stays where he put it, where
/// Recent changes by itself. A note is pinned by one line in its own settings block,
/// `pinned: true`, so the pin follows the note to every device through the notes folder.
///
/// Core decides which notes are pinned, in which order, how many, and what is written.
public enum PinRule {
    /// The settings line.
    public static let key = "pinned"
    /// At most this many notes are pinned.
    public static let limit = 5

    /// Whether the note carries the line `pinned: true`.
    public static func isPinned(_ note: Note) -> Bool {
        note.frontmatter.bool(key) == true
    }

    /// The pinned notes, A to Z by title. All of them: the limit only stops a NEW pin. A folder
    /// edited by hand (or two devices pinning in the same minute) can hold more than five, and
    /// a pinned note that is not listed could never be unpinned.
    public static func pinned(in notes: [Note]) -> [Note] {
        notes.filter(isPinned)
            .sorted { $0.displayTitle.localizedCaseInsensitiveCompare($1.displayTitle) == .orderedAscending }
    }

    /// Whether one more note may be pinned: fewer than `limit` are pinned now.
    public static func canPin(in notes: [Note]) -> Bool {
        notes.filter(isPinned).count < limit
    }

    /// The note with the line written (`pinned: true`) or taken away. The same state again
    /// returns the note as it was, so nothing is saved for nothing.
    public static func setting(_ pinned: Bool, on note: Note) -> Note {
        var updated = note
        if pinned { updated.frontmatter.set(key, "true") } else { updated.frontmatter.remove(key) }
        return updated.frontmatter == note.frontmatter ? note : updated
    }
}
