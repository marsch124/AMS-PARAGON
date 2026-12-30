import Foundation
import CryptoKit

/// Build 421: **a project is known by a hidden id, not by its title.**
///
/// Until now a link, a hand-over from another app and a Steward wish found a project by its
/// title or its place in the folder, and lost it when he renamed it. From this build every
/// project carries one line in its frontmatter:
///
///     id: p-3fa2c19b07de
///
/// - **Made at birth** (`Vault.createNote`), for every project.
/// - **A project from before this build has none written.** Its id is then worked out, the
///   same on every device and without writing anything: from its `created:` day and the first
///   place it is known to have had (`former-paths:`, oldest first, else where it is now). The
///   worked-out id is **written only together with a write that happens anyway**: inside a
///   rename, an archive, a Put back, or when something is handed into the project. Never as a
///   write of its own: a project that is only looked at is never changed.
/// - **A copy is not the project.** A conflict copy ("… (conflict 2026-12-28 0930).md")
///   carries the same line; it is never found by the id, and when it is renamed into a note
///   of its own it gets a new one.
/// - **Found by id:** a live project before an archived one; a written id before a
///   worked-out one. Notes in Deleted are not in the list at all.
///
/// In Swift the name is `projectID`, never `id`: `Note.id` is the note's place in the folder.
/// The names are shared with Seedboard, Mail Companion, WatchLater, File Mate and PomoTimer
/// (the plan "from idea to project", section 7): change them there first.
public enum ProjectID {
    /// The frontmatter key.
    public static let key = "id"
    public static let prefix = "p-"

    /// `p-` and twelve small hex letters.
    public static func isWellFormed(_ id: String) -> Bool {
        guard id.hasPrefix(prefix), id.utf8.count == prefix.utf8.count + 12 else { return false }
        return id.dropFirst(prefix.count).allSatisfy { $0.isASCII && $0.isHexDigit && !$0.isUppercase }
    }

    /// What a link or a hand-over line carried, made tidy: nil when it is not an id at all.
    public static func cleaned(_ text: String?) -> String? {
        guard let text else { return nil }
        let id = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return isWellFormed(id) ? id : nil
    }

    /// A new id, for a project that is being made.
    public static func make() -> String {
        var generator = SystemRandomNumberGenerator()
        return make(using: &generator)
    }

    static func make<G: RandomNumberGenerator>(using generator: inout G) -> String {
        let value = UInt64.random(in: 0..<(1 << 48), using: &generator)
        let hex = String(value, radix: 16)
        return prefix + String(repeating: "0", count: 12 - hex.count) + hex
    }

    /// The id of a project that has none written: the same answer on every device.
    /// `salt` tells apart a second project that would work out to the same id.
    public static func workedOut(created: String?, firstPath: String, salt: String = "") -> String {
        let words = "paragon-project\n" + (created ?? "").trimmingCharacters(in: .whitespaces) + "\n" + firstPath + "\n" + salt
        let digest = SHA256.hash(data: Data(words.utf8))
        return prefix + digest.prefix(6).map { String(format: "%02x", $0) }.joined()
    }
}

public extension Note {
    /// The id written in this note's frontmatter, when it is a project and the line is whole.
    var writtenProjectID: String? {
        guard isStewardProject else { return nil }
        return ProjectID.cleaned(frontmatter.string(ProjectID.key))
    }

    /// The id this project goes by on its own: the written one, else the worked-out one. Nil for
    /// a note that is not a project. Two notes can claim one id (a copy iCloud made, a restored
    /// backup): **ask `NoteIndex.projectID(of:)` for the id to hand out**, which settles that.
    var ownProjectID: String? {
        guard isStewardProject else { return nil }
        if let written = writtenProjectID { return written }
        return ProjectID.workedOut(created: frontmatter.string("created"), firstPath: formerPaths.first ?? relativePath)
    }

    /// This project with its id written into the frontmatter, for a write that happens anyway.
    /// - A project that has one keeps it.
    /// - A conflict copy that is becoming a note of its own (`asNewNote`) gets a new one.
    /// - `taking`: the id the list settled on (`NoteIndex.idToWrite(for:)`), when the caller has it.
    /// Not a project: unchanged.
    /// **An `id:` line that is not PARAGON's is never touched** (review of the fix round): a
    /// Zettelkasten number, a value with a comment, a list. Such a project goes by its
    /// worked-out id.
    func withProjectIDWritten(asNewNote: Bool = false, taking settled: String? = nil) -> Note {
        guard isStewardProject else { return self }
        if frontmatter[ProjectID.key] != nil, writtenProjectID == nil, !(frontmatter.string(ProjectID.key) ?? "x").isEmpty { return self }
        let id: String
        if asNewNote {
            id = ProjectID.make()
        } else if let settled = ProjectID.cleaned(settled) {
            id = settled
        } else if let own = ownProjectID {
            id = own
        } else {
            return self
        }
        guard frontmatter.string(ProjectID.key) != id else { return self }
        var note = self
        note.frontmatter.set(ProjectID.key, id)
        return note
    }
}

/// Which project each id belongs to, settled once for a list of notes.
public struct ProjectIDs: Sendable {
    private var byID: [String: String] = [:]     // id -> note path
    private var byPath: [String: String] = [:]   // note path -> the id to hand out
    private var losers: Set<String> = []         // paths whose own id went to another note

    public init(notes: [Note]) {
        var claims: [String: [Note]] = [:]
        for note in notes where note.isStewardProject && !note.isConflictCopy {
            guard let id = note.ownProjectID else { continue }
            claims[id, default: []].append(note)
        }
        for (id, claimants) in claims {
            let ordered = claimants.sorted(by: Self.comesFirst)
            byID[id] = ordered[0].relativePath
            byPath[ordered[0].relativePath] = id
            for other in ordered.dropFirst() { losers.insert(other.relativePath) }
        }
        // A project whose id went to another note still needs a name the other apps can use:
        // worked out from where it is now, the same on every device, until its next write
        // gives it an id of its own.
        for note in notes where losers.contains(note.relativePath) {
            let id = ProjectID.workedOut(created: note.frontmatter.string("created"), firstPath: note.relativePath, salt: "second")
            guard byID[id] == nil else { continue }
            byID[id] = note.relativePath
            byPath[note.relativePath] = id
        }
    }

    /// Of two notes that claim one id: the live one before the archived one, the one that has
    /// it written before the one it was worked out for, the older one, the one renamed more often, then by place.
    static func comesFirst(_ a: Note, _ b: Note) -> Bool {
        if a.isArchived != b.isArchived { return !a.isArchived }
        let aWritten = a.writtenProjectID != nil, bWritten = b.writtenProjectID != nil
        if aWritten != bWritten { return aWritten }
        let aMade = a.frontmatter.string("created") ?? "9999", bMade = b.frontmatter.string("created") ?? "9999"
        if aMade != bMade { return aMade < bMade }
        // Build 425: the one that was renamed or moved here is the original, not the copy that
        // was made beside it in Finder (a copy that is renamed here gets an id of its own).
        let aMoves = a.formerPaths.count, bMoves = b.formerPaths.count
        if aMoves != bMoves { return aMoves > bMoves }
        if a.relativePath.count != b.relativePath.count { return a.relativePath.count < b.relativePath.count }
        return a.relativePath < b.relativePath
    }

    public func path(for id: String) -> String? { byID[id] }
    public func id(forPath path: String) -> String? { byPath[path] }
    /// True when this note's own id belongs to another note: its next write gives it a new one.
    public func mustChange(_ path: String) -> Bool { losers.contains(path) }
    public var count: Int { byID.count }
}

public extension NoteIndex {
    /// The project with this id, live or archived; nil when none here has it (yet).
    func project(withID id: String?) -> Note? {
        guard let id = ProjectID.cleaned(id), let path = projectIDs.path(for: id) else { return nil }
        return note(path: path)
    }

    /// The id to hand to another app, a link or the share sheet for this project.
    func projectID(of note: Note) -> String? { projectIDs.id(forPath: note.relativePath) }

    /// The id to write into this project at its next write: its own, or the second one the
    /// list worked out for it when its own belongs to another note.
    func idToWrite(for note: Note) -> String? {
        guard note.isStewardProject else { return nil }
        // A copy that claimed another note's id is given the id the list settled on for it:
        // the same on every device and at every call (second review: a random one here was
        // different per line and per device, so two devices wrote two ids into one file).
        if projectIDs.mustChange(note.relativePath) { return projectIDs.id(forPath: note.relativePath) ?? ProjectID.make() }
        return note.ownProjectID
    }
}
