import Foundation

// What a screen does with words that are not saved yet (audit of 25 Dec 2026, findings 11, 14,
// 15 and 16). The rule in all of them: **a field is emptied, a page closed and an "unsaved"
// mark taken away only when the save answered yes.** The decisions are here so they can be
// tested; the screens only follow them.

/// The editors that are open now, each with the function that writes its unsaved text.
///
/// Until this there was one shared place for one editor. Any editor that closed emptied it,
/// also when another had taken it since (note to note on the iPhone; a note in the Plan or
/// Goals window on the Mac), and the save before quitting then did nothing. Each editor now
/// has its own entry and takes away only that.
public final class OpenEditors {
    private var entries: [(id: UUID, flush: () -> Void, unsavedPlace: () -> String?)] = []

    public init() {}

    public var count: Int { entries.count }

    /// An editor is on screen. Opening the same one again replaces its own entry.
    /// `unsavedPlace` answers the note's path while the editor holds words that are not saved.
    public func open(_ id: UUID, flush: @escaping () -> Void, unsavedPlace: @escaping () -> String? = { nil }) {
        close(id)
        entries.append((id, flush, unsavedPlace))
    }

    /// Whether an open editor still holds unsaved words of this note: after `flushAll`, words
    /// whose save was refused.
    public func holdsUnsaved(_ place: String) -> Bool {
        entries.contains { $0.unsavedPlace() == place }
    }

    /// This editor is gone; every other one stays.
    public func close(_ id: UUID) {
        entries.removeAll { $0.id == id }
    }

    /// Writes what every open editor still holds.
    public func flushAll() {
        for entry in entries { entry.flush() }
    }
}

/// Words whose editor has closed while their save was refused. Kept while the app is open, so
/// the editor finds them again and the app can go on trying.
public struct UnsavedWords: Equatable, Sendable {
    /// The note's path, or the template's name.
    public let place: String
    public let text: String
    /// The text the typing started from, so the next save can tell what else changed.
    public let startedFrom: String
    /// The notes folder it belongs to. Never saved into another one.
    public let root: String

    public init(place: String, text: String, startedFrom: String, root: String) {
        self.place = place
        self.text = text
        self.startedFrom = startedFrom
        self.root = root
    }
}

public struct UnsavedWordsShelf: Equatable, Sendable {
    private var kept: [UnsavedWords] = []

    public init() {}

    public var isEmpty: Bool { kept.isEmpty }

    public func holds(_ place: String, in root: String) -> Bool {
        kept.contains { $0.place == place && $0.root == root }
    }

    /// Two editors of one note may each leave something: both are kept, the same words once.
    public mutating func keep(_ words: UnsavedWords) {
        if !kept.contains(words) { kept.append(words) }
    }

    /// The newest words of this place, handed to the editor that shows them; no longer here.
    public mutating func take(_ place: String, in root: String) -> UnsavedWords? {
        guard let at = kept.lastIndex(where: { $0.place == place && $0.root == root }) else { return nil }
        return kept.remove(at: at)
    }

    /// Everything of this notes folder, oldest first, to try again. What is refused is kept again.
    public mutating func takeAll(in root: String) -> [UnsavedWords] {
        let mine = kept.filter { $0.root == root }
        kept.removeAll { $0.root == root }
        return mine
    }
}

/// The field a line is typed in.
public enum TypedField {
    /// A refused line goes back into its field, before anything typed there since.
    public static func puttingBack(_ refused: [String], typedSince: String, separator: String = "\n") -> String {
        let since = typedSince.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? [] : [typedSince]
        return (refused + since).joined(separator: separator)
    }

    /// Whether the capture screen may close itself a moment after a save: only when nothing was
    /// typed since, no other save is still under way and no question is open.
    public static func mayClose(text: String, underWay: Int, asking: Bool) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && underWay == 0 && !asking
    }
}

// MARK: Templates

/// What reading a template gave. "Not here yet" and "cannot be read" are never "empty".
public enum TemplateRead: Equatable, Sendable {
    case text(String)
    /// Still with iCloud; it has been asked for.
    case coming
    /// The file is here and cannot be read as text.
    case unreadable
    /// There is no such file.
    case none
}

/// What a save of a template did.
public enum TemplateSave: Equatable, Sendable {
    /// The file holds exactly these words.
    case saved
    /// The file had changed meanwhile: it now holds both changes.
    case merged(String)
    /// The two changes met. The typed words are a template of their own, `name`; the file
    /// keeps the other version, `now`.
    case copied(name: String, now: String)
}

public extension Vault {
    /// A template's words for its editor. **Never waits for iCloud.**
    func readTemplate(named name: String) -> TemplateRead {
        let url = templatesURL.appendingPathComponent("\(name).md")
        if Vault.contentsNotHere(url) {
            CloudFiles.startDownload(url)
            return .coming
        }
        guard FileManager.default.fileExists(atPath: url.path) else { return .none }
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { return .unreadable }
        return .text(text)
    }

    /// Saves what was typed in a template's editor, which started from `base`. Throws, and
    /// writes nothing, while iCloud still holds the file or a newer version of it, or when the
    /// file cannot be read. A version that changed meanwhile is never written over.
    func saveTemplate(named name: String, text: String, startedFrom base: String,
                      at date: Date = Date()) throws -> TemplateSave {
        let url = templatesURL.appendingPathComponent("\(name).md")
        let other: String
        switch readTemplate(named: name) {
        case .coming: throw VaultError.notDownloadedYet("The \(name) template")
        case .unreadable: throw VaultError.unreadable("The \(name) template")
        case .none: other = base
        case .text(let onDisk): other = onDisk
        }
        if CloudFiles.presence(of: url) == .stale {
            CloudFiles.startDownload(url)
            throw VaultError.notDownloadedYet("A newer version of the \(name) template")
        }
        if other == base || other == text {
            try saveTemplate(named: name, text: text)
            return .saved
        }
        if case .merged(let both) = TextMerge.threeWay(base: base, mine: text, theirs: other) {
            try saveTemplate(named: name, text: both)
            return both == text ? .saved : .merged(both)
        }
        var number = 1
        while true {
            let copy = String(Vault.conflictCopyPath(for: name, at: date, number: number).dropLast(3))
            switch readTemplate(named: copy) {
            case .none: try saveTemplate(named: copy, text: text)
            case .text(let there) where there == text: break
            default:
                number += 1
                continue
            }
            return .copied(name: copy, now: other)
        }
    }
}
