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
    private var entries: [(id: UUID, flush: () -> Void)] = []

    public init() {}

    public var count: Int { entries.count }

    /// An editor is on screen. Opening the same one again replaces its own entry.
    public func open(_ id: UUID, flush: @escaping () -> Void) {
        close(id)
        entries.append((id, flush))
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

/// A capture that waits a moment for something nice to have (the name of the place), and is
/// filed **exactly once** (audit finding 48): with the place when it is found, without it when
/// the time is up — or at once when the app writes what is still open, because it is closing.
public final class WaitingCapture {
    private var file: ((String?) -> Void)?

    public init(file: @escaping (String?) -> Void) { self.file = file }

    public var isWaiting: Bool { file != nil }

    public func finish(at place: String?) {
        guard let file else { return }
        self.file = nil
        file(place)
    }
}

/// Where notes went that were renamed, archived or taken out of the Archive while a screen still
/// holds their old path (audit finding 43).
public struct NoteMoves: Equatable, Sendable {
    private var moves: [String: String] = [:]

    public init() {}

    public mutating func record(from old: String, to new: String) {
        guard old != new else { return }
        moves[old] = new
        moves[new] = nil
    }

    /// The path the note has now. A path that still leads to a note is never changed, and one
    /// whose trail ends nowhere stays as it is.
    public func current(_ path: String, exists: (String) -> Bool) -> String {
        var now = path
        for _ in 0...moves.count {
            if exists(now) { return now }
            guard let next = moves[now] else { break }
            now = next
        }
        return path
    }
}

/// Which cards of a day stand side by side (audit finding 48).
public enum ScheduleLanes {
    public struct Place: Equatable, Sendable {
        public let lane: Int
        public let lanes: Int
    }

    /// One place for each span, in the order given (earliest start first). A card is never drawn
    /// shorter than `shortest`, so that is how long it takes room, however short the event is.
    public static func places(for spans: [(start: Date, end: Date)], shortest: TimeInterval) -> [Place] {
        var result: [Place] = []
        var cluster: [Int] = []
        var laneEnds: [Date] = []
        func close() {
            result += cluster.map { Place(lane: $0, lanes: max(1, laneEnds.count)) }
            cluster = []
            laneEnds = []
        }
        for span in spans {
            if let latest = laneEnds.max(), span.start >= latest { close() }
            let end = max(span.end, span.start.addingTimeInterval(shortest))
            if let free = laneEnds.firstIndex(where: { $0 <= span.start }) {
                laneEnds[free] = end
                cluster.append(free)
            } else {
                laneEnds.append(end)
                cluster.append(laneEnds.count - 1)
            }
        }
        close()
        return result
    }
}

// MARK: The second look of 25 December 2026

/// Follows rows whose words changed (`TaskRef.id` holds the words): renaming the picked Inbox
/// line, or giving it an energy or `#next`, must not lose the pick.
public enum RowIdentity {
    /// Old identity → new identity, only for the rows whose identity changed. By the `^t` id
    /// first; then by place: the lines before and after the changed part, and inside it line by
    /// line when it kept its length. A row whose words still stand there keeps its identity.
    public static func changes(from before: Note, to after: Note) -> [String: String] {
        guard before.text != after.text else { return [:] }
        let old = before.lines, new = after.lines
        let shorter = min(old.count, new.count)
        var head = 0
        while head < shorter, old[head] == new[head] { head += 1 }
        var tail = 0
        while tail < shorter - head, old[old.count - 1 - tail] == new[new.count - 1 - tail] { tail += 1 }
        let sameLength = old.count == new.count

        let afterTasks = after.tasks
        var byLine: [Int: TaskItem] = [:]
        var byMark: [String: TaskItem] = [:]
        for task in afterTasks {
            byLine[task.lineIndex] = task
            if let mark = task.id { byMark[mark] = task }
        }
        func countOfWords(_ tasks: [TaskItem]) -> [String: Int] {
            tasks.reduce(into: [:]) { $0[$1.title, default: 0] += 1 }
        }
        let beforeTasks = before.tasks
        let wordsBefore = countOfWords(beforeTasks), wordsAfter = countOfWords(afterTasks)

        var result: [String: String] = [:]
        for task in beforeTasks {
            let line = task.lineIndex
            let now: TaskItem?
            if let mark = task.id, let marked = byMark[mark] {
                now = marked
            } else if line < head {
                now = byLine[line]
            } else if line >= old.count - tail {
                now = byLine[line + new.count - old.count]
            } else if wordsBefore[task.title] == wordsAfter[task.title] {
                now = nil
            } else {
                now = sameLength ? byLine[line] : nil
            }
            guard let now else { continue }
            let was = TaskRef(notePath: before.relativePath, noteTitle: "", task: task).id
            let new = TaskRef(notePath: after.relativePath, noteTitle: "", task: now).id
            if was != new { result[was] = new }
        }
        return result
    }
}

public extension NoteIndex {
    /// The open task a stored Shortcut means: `t:` and the `^t` id, or `l:` and `TaskRef.id` for
    /// a task that had no id then. The second is found also when the first sync has given it an
    /// id since, and when it was stored by an older build with the line's number in the middle —
    /// then by its note and words, when only one open task has them.
    func openTask(storedAs identity: String) -> TaskRef? {
        let open = openTasks()
        if identity.hasPrefix("t:") {
            let mark = String(identity.dropFirst(2))
            return open.first { $0.task.id == mark }
        }
        guard identity.hasPrefix("l:") else { return nil }
        let row = String(identity.dropFirst(2))
        if let exact = open.first(where: { $0.id == row }) { return exact }
        let same = open.filter {
            guard row.hasPrefix($0.notePath + "#"), row.hasSuffix("#" + $0.task.title) else { return false }
            let middle = row.dropFirst($0.notePath.count + 1).dropLast($0.task.title.count + 1)
            return !middle.isEmpty && middle.allSatisfy(\.isNumber)
        }
        return same.count == 1 ? same[0] : nil
    }
}

/// What **Move to…** says: only what was really moved, and the reason when nothing was.
public enum MovedWords {
    public static func message(moved: Int, alreadyThere: Int, notFound: Int, custom: String? = nil) -> String {
        guard moved > 0 else {
            if alreadyThere > 0 {
                return alreadyThere == 1 ? "Nothing was moved: the task is on that day already."
                    : "Nothing was moved: the tasks are on that day already."
            }
            return notFound == 1 ? "Not moved: the task was changed or is no longer in its note."
                : "Not moved: the tasks were changed or are no longer in their notes."
        }
        let base = custom ?? (moved == 1 ? "1 task moved." : "\(moved) tasks moved.")
        guard notFound > 0 else { return base }
        return base + (notFound == 1 ? " 1 was not found." : " \(notFound) were not found.")
    }
}

/// Where a restore stands, and what the cover over the notes says and offers.
public enum RestoreStage: Equatable, Sendable {
    /// A backup is still being made; nothing has been touched yet.
    case waitingForBackup
    case copying
    /// The copying has had `longCopy` and is not done.
    case takingLong

    /// Longer than a notes folder with many pictures needs.
    public static let longCopy: TimeInterval = 180

    /// Only before the first file is written.
    public var mayCancel: Bool { self == .waitingForBackup }

    public var headline: String {
        switch self {
        case .waitingForBackup: return "Waiting for a backup to finish\u{2026}"
        case .copying: return "Putting your backup back\u{2026}"
        case .takingLong: return "This is taking longer than usual"
        }
    }

    /// `quits`: this device can offer a Quit button (the Mac).
    public func detail(quits: Bool) -> String {
        switch self {
        case .waitingForBackup:
            return "Nothing has been put back yet. It starts by itself when the backup is done."
        case .copying:
            return "Your notes can be changed again when it is done. No note is removed."
        case .takingLong:
            let how = quits ? "quit PARAGON and open it again"
                : "close PARAGON in the app switcher and open it again"
            return "It may still finish, so you can keep waiting. If nothing happens, \(how): it then tells you how to finish or go back. No note is removed."
        }
    }
}
