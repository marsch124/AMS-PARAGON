import Foundation

/// Build 299: the notes captured into the Inbox ("A note" in Capture). They are written as
/// plain `- ` lines under the Inbox note's **Notes** heading (`Vault.capture`), and the Inbox
/// screen lists them under the tasks so they are no longer out of sight.
public enum InboxNotes {
    /// One captured note: its line in the note's full text (0-based), and its words.
    public struct Line: Equatable, Hashable {
        public let index: Int
        public let text: String
        public init(index: Int, text: String) { self.index = index; self.text = text }
    }

    /// The plain `- ` lines under the Notes heading (any level), up to the next heading of the
    /// same or a higher level. Task lines (`- [ ]`) are not notes.
    public static func lines(in text: String) -> [Line] {
        let all = text.components(separatedBy: "\n")
        guard let heading = all.firstIndex(where: { Note.isHeading($0, titled: "Notes") }) else { return [] }
        let level = Note.headingLevel(all[heading])
        var result: [Line] = []
        var i = heading + 1
        while i < all.count {
            let l = Note.headingLevel(all[i])
            if l > 0 && l <= level { break }
            if let words = noteWords(all[i]) { result.append(Line(index: i, text: words)) }
            i += 1
        }
        return result
    }

    /// Make task: the note's line becomes an open task, which the Inbox then lists to sort.
    /// The text stays as it was when the line is not the note it was.
    public static func makingTask(_ text: String, line: Line) -> String {
        var all = text.components(separatedBy: "\n")
        guard line.index < all.count, noteWords(all[line.index]) == line.text else { return text }
        all[line.index] = "- [ ] " + line.text
        return all.joined(separator: "\n")
    }

    /// Delete: the note's line taken out. The text stays as it was when the line is not the note.
    public static func removing(_ text: String, line: Line) -> String {
        var all = text.components(separatedBy: "\n")
        guard line.index < all.count, noteWords(all[line.index]) == line.text else { return text }
        all.remove(at: line.index)
        return all.joined(separator: "\n")
    }

    /// A captured note that was removed, with enough of what was around it to put it back.
    public struct Removed: Equatable, Sendable {
        public let notePath: String
        public let words: String
        /// The line exactly as it was.
        let line: String
        let index: Int
        let before: String?
        let after: String?
        /// How many lines just like it stayed: the same words can be captured twice.
        let sameLeft: Int
    }

    /// Takes a captured note out of the Inbox note and says how to put it back. Nil when the
    /// line is not there any more. When lines have moved, the only line with these words is it.
    public static func remove(_ line: Line, from note: inout Note) -> Removed? {
        // The whole text, settings block included: that is what `Line.index` counts in.
        var all = note.text.components(separatedBy: "\n")
        let found = lines(in: note.text).filter { $0.text == line.text }
        guard let at = found.first(where: { $0.index == line.index }) ?? (found.count == 1 ? found[0] : nil)
        else { return nil }
        let raw = all.remove(at: at.index)
        note.text = all.joined(separator: "\n")
        return Removed(notePath: note.relativePath, words: at.text, line: raw, index: at.index,
                       before: at.index > 0 ? all[at.index - 1] : nil,
                       after: at.index < all.count ? all[at.index] : nil,
                       sameLeft: all.filter { $0 == raw }.count)
    }

    /// Undo: puts a removed note back **by adding its line**, so nothing written meanwhile is
    /// touched — at its old place, else beside the line it stood next to, else at the end of
    /// the notes. False when it is there already.
    public static func putBack(_ removed: Removed, into note: inout Note) -> Bool {
        var all = note.text.components(separatedBy: "\n")
        guard all.filter({ $0 == removed.line }).count <= removed.sameLeft else { return false }
        let i = removed.index
        let before: String? = i >= 1 && i <= all.count ? all[i - 1] : nil
        let after: String? = i < all.count ? all[i] : nil
        if i <= all.count, before == removed.before, after == removed.after {
            all.insert(removed.line, at: i)
        } else if let last = removed.before, noteWords(last) != nil, let at = all.firstIndex(of: last) {
            all.insert(removed.line, at: at + 1)
        } else if let next = removed.after, noteWords(next) != nil, let at = all.firstIndex(of: next) {
            all.insert(removed.line, at: at)
        } else {
            note.appendLine(removed.line, under: "Notes")
            return true
        }
        note.text = all.joined(separator: "\n")
        return true
    }

    /// The words of a `- ` or `* ` line that is not a task; nil for anything else.
    static func noteWords(_ line: String) -> String? {
        let t = line.trimmingCharacters(in: .whitespaces)
        guard t.hasPrefix("- ") || t.hasPrefix("* ") else { return nil }
        let words = String(t.dropFirst(2)).trimmingCharacters(in: .whitespaces)
        guard !words.isEmpty, !words.hasPrefix("[ ]"), !words.hasPrefix("[x]"), !words.hasPrefix("[X]"),
              !words.hasPrefix("[-]") else { return nil }
        return words
    }
}
