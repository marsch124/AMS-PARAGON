import Foundation
import CryptoKit

/// Build 423: **Undo after Make project** (his yes of 29 Dec 2026). For about ten seconds
/// the message "… is a project now." carries Undo: the project goes to Removed and the idea
/// is back in the Inbox exactly as it was.
///
/// **As safe as the making, in the other direction.** Two files cannot be written as one, so
/// the order is the one that cannot lose a word:
///
/// 1. an undo slip is written (`MakeProjectUndoSlips`, on this device only);
/// 2. the idea's lines go back into the Inbox **as it is on disk now** (they are added; an
///    old copy of the Inbox is never written over a newer one);
/// 3. only then the project is moved to Removed (never erased: Put back works);
/// 4. the slip goes.
///
/// Closed anywhere in between, the next open reads the slip (`Vault.settleUndo`):
///
/// - the project is gone: the undo was finished (step 3 is the last write), the slip goes;
/// - the project is there and the idea is back in the Inbox: both are on screen, so the undo
///   is finished now — the project goes to Removed;
/// - the project is there and the idea is NOT back: the undo never reached the Inbox. It is
///   **forgotten**, the project stays, as if Undo had not been pressed. (Finishing it would
///   mean writing into the Inbox and removing a project at a start nobody is watching.)
///
/// So what he sees is the idea or the project, never both and never neither.
///
/// **Never twice.** The idea counts as back when its line is in the Inbox again (one more
/// than stayed when it left, or a line with its hidden `^t` id): a second Undo, or the same
/// slip read again, adds nothing.
public extension MakeProject {
    /// How long the Undo stays on offer after a project was made, in seconds (the other
    /// offers stay `UndoWording.offerSeconds`).
    static let undoSeconds: Double = 10

    /// One line that left the Inbox: where it stood in the file's lines, and the line itself.
    struct TakenLine: Codable, Equatable, Sendable {
        public var index: Int
        public var line: String

        public init(index: Int, line: String) {
            self.index = index
            self.line = line
        }
    }

    /// Where the idea went back to.
    enum UndoPlace: String, Codable, Equatable, Sendable {
        /// The Inbox was byte for byte as the making left it: it is now as it was before.
        case exact
        /// The Inbox had changed; the lines on both sides were still side by side.
        case sameSpot
        /// Its old place had changed: where the app adds a new Inbox line of its kind.
        case added
    }

    /// What Undo needs to put a made project's idea back. Kept in memory while the offer is
    /// up, and written as a slip the moment Undo is pressed.
    struct UndoSlip: Codable, Equatable, Sendable {
        /// The key the project was made under (`made-from`).
        public var key: String
        public var projectPath: String
        public var projectID: String
        public var title: String
        /// The idea in a few words, for the messages.
        public var words: String
        /// The note the idea's lines left; nil when no line left (a recorded thought with no
        /// line in the Inbox): Undo then only takes the project away.
        public var inboxPath: String?
        /// The lines that left, in order, each with its place in the Inbox's text.
        public var taken: [TakenLine]
        /// A mark of the Inbox's whole text right after the lines left.
        public var afterMark: String
        /// How many lines exactly like the first one stayed in the Inbox when it left.
        public var sameLeft: Int
        /// The lines that stood before and after the gap.
        public var before: String?
        public var after: String?
        /// A line to sort (it goes back under Tasks), not a captured note (under Notes).
        public var isTask: Bool
        /// The line's hidden `^t` id, when it had one.
        public var taskID: String?
        public var at: Date

        public init(key: String, projectPath: String, projectID: String, title: String, words: String,
                    inboxPath: String? = nil, taken: [TakenLine] = [], afterMark: String = "", sameLeft: Int = 0,
                    before: String? = nil, after: String? = nil, isTask: Bool = false, taskID: String? = nil,
                    at: Date = Date()) {
            self.key = key
            self.projectPath = projectPath
            self.projectID = projectID
            self.title = title
            self.words = words
            self.inboxPath = inboxPath
            self.taken = taken
            self.afterMark = afterMark
            self.sameLeft = sameLeft
            self.before = before
            self.after = after
            self.isTask = isTask
            self.taskID = taskID
            self.at = at
        }

        /// True when Undo has lines to put back.
        public var hasLines: Bool { inboxPath != nil && !taken.isEmpty }
        /// What the slips file knows it by: the project's id (each project has its own).
        public var name: String { projectID.isEmpty ? "\(key)|\(projectPath)" : projectID }
    }

    /// The undo for a project just made. `left`: the Inbox note as it was read and as it was
    /// written when the idea's lines left it (`Vault.settle`'s `took`), nil when no line left.
    ///
    /// **Nil when lines left and it cannot be proven which**: then no Undo is offered, because
    /// an Undo that removes the project without bringing the idea back would leave neither.
    static func undoSlip(for slip: Slip, words: String, left: (before: Note, after: Note)?,
                         at: Date = Date()) -> UndoSlip? {
        let short = cut(words.split(whereSeparator: { $0.isWhitespace }).joined(separator: " "), to: 60)
        var undo = UndoSlip(key: slip.key, projectPath: slip.projectPath, projectID: slip.projectID,
                            title: slip.title, words: short, at: at)
        guard let left else { return undo }
        guard let inboxPath = slip.inboxPath else { return nil }
        let was = left.before.text.components(separatedBy: "\n")
        let now = left.after.text.components(separatedBy: "\n")
        func without(_ gone: [Int]) -> [String] {
            let set = Set(gone)
            return was.indices.filter { !set.contains($0) }.map { was[$0] }
        }
        // The lines Make project takes (`takingOut`), found the same way.
        var indexes: [Int] = []
        var task: TaskItem?
        if let words = slip.noteWords, let line = InboxNotes.lines(in: left.before.text).first(where: { $0.text == words }) {
            indexes = [line.index]
        } else if let block = slip.taskBlock,
                  let found = left.before.tasks.first(where: { left.before.taskBlock(for: $0) == block }),
                  let own = left.before.taskBlockLines(for: found) {
            let offset = was.count - left.before.lines.count
            indexes = own.map { $0 + offset }
            task = found
        }
        if indexes.isEmpty || without(indexes) != now {
            // Not what was expected. Whatever left, as long as only whole lines left.
            indexes = []
            var kept = 0
            for (index, line) in was.enumerated() {
                if kept < now.count, now[kept] == line { kept += 1 } else { indexes.append(index) }
            }
            guard kept == now.count else { return nil }
            task = nil
        }
        guard let first = indexes.first, without(indexes) == now else { return nil }
        let gone = Set(indexes)
        undo.inboxPath = inboxPath
        undo.taken = indexes.map { TakenLine(index: $0, line: was[$0]) }
        undo.afterMark = mark(of: left.after.text)
        undo.sameLeft = now.filter { $0 == was[first] }.count
        undo.before = first > 0 ? was[first - 1] : nil
        undo.after = was.indices.first { $0 > first && !gone.contains($0) }.map { was[$0] }
        undo.isTask = slip.taskBlock != nil
        undo.taskID = task?.id ?? TaskParser.parse(line: was[first])?.id
        return undo
    }

    /// A short mark of a whole text: the same text has the same mark.
    static func mark(of text: String) -> String {
        SHA256.hash(data: Data(text.utf8)).prefix(16).map { String(format: "%02x", $0) }.joined()
    }

    /// True when the idea is in the Inbox again (or never left): its line with its hidden id,
    /// or one more line exactly like it than stayed when it left.
    static func ideaIsBack(_ undo: UndoSlip, in inbox: Note) -> Bool {
        guard let first = undo.taken.first else { return true }
        if undo.isTask, let id = undo.taskID, inbox.tasks.contains(where: { $0.id == id }) { return true }
        return inbox.text.components(separatedBy: "\n").filter { $0 == first.line }.count > undo.sameLeft
    }

    /// The Inbox with the idea's lines back in it, and where they went. Nil when the idea is
    /// back already or there is nothing to put back. **Lines are only ever added.**
    static func puttingBack(_ undo: UndoSlip, into inbox: Note) -> (note: Note, place: UndoPlace)? {
        guard let first = undo.taken.first, !ideaIsBack(undo, in: inbox) else { return nil }
        var note = inbox
        var lines = inbox.text.components(separatedBy: "\n")
        // Nothing changed since the lines left: each goes back to the very place it had.
        if mark(of: inbox.text) == undo.afterMark {
            var whole = lines
            var fits = true
            for one in undo.taken where fits {
                if one.index <= whole.count { whole.insert(one.line, at: one.index) } else { fits = false }
            }
            if fits {
                note.text = whole.joined(separator: "\n")
                return (note, .exact)
            }
        }
        let block = undo.taken.map(\.line)
        // Changed since: between the two lines it stood between, when they are still side by side.
        if let at = spot(before: undo.before, after: undo.after, near: first.index, in: lines) {
            lines.insert(contentsOf: block, at: at)
            note.text = lines.joined(separator: "\n")
            return (note, .sameSpot)
        }
        // Else where the app adds a new line of its kind, at the edge of the page.
        let indent = String(first.line.prefix { $0 == " " || $0 == "\t" })
        let flat = block.map { $0.hasPrefix(indent) ? String($0.dropFirst(indent.count)) : $0 }
        if undo.isTask {
            note.appendTaskBlock(flat)
        } else {
            for line in flat { note.appendLine(line, under: "Notes") }
        }
        return (note, .added)
    }

    /// The place between `before` and `after` that lies nearest to where the gap was. Two
    /// empty lines say nothing about a place, so one of the two must hold words.
    private static func spot(before: String?, after: String?, near index: Int, in lines: [String]) -> Int? {
        func says(_ line: String?) -> Bool { !(line ?? "").trimmingCharacters(in: .whitespaces).isEmpty }
        guard says(before) || says(after) else { return nil }
        func fits(_ at: Int) -> Bool {
            (at > 0 ? lines[at - 1] : nil) == before && (at < lines.count ? lines[at] : nil) == after
        }
        return (0...lines.count).filter(fits).min { abs($0 - index) < abs($1 - index) }
    }

    /// What became of step one, the idea going back.
    enum IdeaBack: Equatable, Sendable {
        /// No line left the Inbox when the project was made: nothing to put back.
        case nothingToPutBack
        /// The idea is in the Inbox already: nothing was written.
        case wasBack
        /// Its lines were written back.
        case back(UndoPlace)
        /// The Inbox could not be read or written just now.
        case later
    }

    /// What became of an undo slip found after a restart.
    enum UndoSettled: Equatable, Sendable {
        /// The idea is in the Inbox and the project is in Removed (`removedNow`: moved there
        /// by this call; false when it was gone already).
        case undone(removedNow: Bool)
        /// The idea never went back: the project stays, as if Undo had not been pressed.
        case forgotten
        /// The Inbox or the project could not be read or written just now: ask again.
        case later
    }

    /// The sentences Undo says, here so a test can pin each one.
    enum UndoWords {
        private static func quoted(_ words: String) -> String { "\u{201C}\(words)\u{201D}" }

        /// The project is in Removed and the idea is where `back` says.
        public static func undone(_ undo: UndoSlip, _ back: IdeaBack) -> String {
            switch back {
            case .back(.added):
                return "\(quoted(undo.words)) is back in the Inbox, at the end of its list because its old place had changed. The project \(quoted(undo.title)) is removed."
            case .back:
                return "\(quoted(undo.words)) is back in the Inbox, and the project \(quoted(undo.title)) is removed."
            case .wasBack:
                return "\(quoted(undo.words)) is in the Inbox already. The project \(quoted(undo.title)) is removed."
            case .nothingToPutBack, .later:
                return "The project \(quoted(undo.title)) is removed. The idea it was made from is where it was."
            }
        }

        /// The project was removed by hand before Undo was pressed.
        public static func projectWasGone(_ undo: UndoSlip, _ back: IdeaBack) -> String {
            switch back {
            case .back: return "\(quoted(undo.words)) is back in the Inbox. The project \(quoted(undo.title)) was removed already."
            case .wasBack: return "\(quoted(undo.words)) is in the Inbox already, and the project \(quoted(undo.title)) was removed already."
            case .nothingToPutBack, .later: return "The project \(quoted(undo.title)) was removed already."
            }
        }

        public static func notReadable(_ undo: UndoSlip) -> String {
            "\(quoted(undo.title)) cannot be read just now (it may still be arriving from iCloud), so nothing was undone. Try again in a moment."
        }
        public static func beingUpdated(_ undo: UndoSlip, inbox: Bool) -> String {
            "\(inbox ? "The Inbox" : quoted(undo.title)) is being updated from iCloud, so nothing was undone. Try again in a moment."
        }
        public static func unsavedWords(_ undo: UndoSlip) -> String {
            "\(quoted(undo.title)) has words that are not saved yet, so nothing was undone. The project stays."
        }
        public static func notThatProject(_ undo: UndoSlip) -> String {
            "\(quoted(undo.title)) is no longer the project that was made, so nothing was undone."
        }
        public static func inboxNotWritten(_ undo: UndoSlip) -> String {
            "The Inbox could not be written just now, so nothing was undone. The project \(quoted(undo.title)) stays."
        }
        public static func projectNotRemoved(_ undo: UndoSlip) -> String {
            "\(quoted(undo.words)) is back in the Inbox, but the project \(quoted(undo.title)) could not be removed just now. PARAGON tries again the next time it opens."
        }
        public static let waitsForSync = "Undo runs as soon as PARAGON has finished what it is doing."
        public static func stillBusy(_ undo: UndoSlip) -> String {
            "PARAGON is still busy (a sync, a restore or a folder move), so nothing was undone. The project \(quoted(undo.title)) stays."
        }
        public static func deviceNotWritten(_ reason: String) -> String {
            "PARAGON could not write on this device, so nothing was undone: \(reason)"
        }
        /// After a restart: the undo was finished now.
        public static func finishedAfterRestart(_ titles: [String]) -> String {
            titles.count == 1
                ? "The Undo of \(quoted(titles[0])) was finished: PARAGON closed in the middle of it. Its idea is in the Inbox and the project is removed."
                : "\(titles.count) Undos were finished: PARAGON closed in the middle of them. Their ideas are in the Inbox and the projects are removed."
        }
        /// After a restart: the undo was forgotten.
        public static func forgottenAfterRestart(_ titles: [String]) -> String {
            titles.count == 1
                ? "The Undo of \(quoted(titles[0])) had not reached the Inbox when PARAGON closed, so nothing was undone. The project is still there."
                : "\(titles.count) Undos had not reached the Inbox when PARAGON closed, so nothing was undone. The projects are still there."
        }
    }
}

/// The undo slips of Make project, on this device only: one small file, written whole in one
/// step. A file that is missing or cannot be read holds no slip.
public struct MakeProjectUndoSlips: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) { self.fileURL = fileURL }

    public func all() -> [MakeProject.UndoSlip] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([MakeProject.UndoSlip].self, from: data)) ?? []
    }

    /// Adds a slip; one for the same project is replaced.
    public func add(_ slip: MakeProject.UndoSlip) throws {
        try write(all().filter { $0.name != slip.name } + [slip])
    }

    public func remove(_ slip: MakeProject.UndoSlip) {
        let left = all().filter { $0.name != slip.name }
        if left.isEmpty {
            try? FileManager.default.removeItem(at: fileURL)
        } else {
            try? write(left)
        }
    }

    private func write(_ slips: [MakeProject.UndoSlip]) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try encoder.encode(slips).write(to: fileURL, options: .atomic)
    }
}

public extension Vault {
    /// True when the note is the project the undo is about: made from that idea, with that id.
    func isProject(_ note: Note, of undo: MakeProject.UndoSlip) -> Bool {
        guard note.frontmatter.string(MakeProject.fromKey) == undo.key else { return false }
        return undo.projectID.isEmpty || note.writtenProjectID == undo.projectID
    }

    /// Step two of Undo: the idea's lines go back into the Inbox **as it is on disk now**.
    /// `wrote` is handed the Inbox as it was read and as it was written (for the sync's books).
    /// Build 425: an idea with a hidden mark may have lost its reminder; the Inbox says so.
    func putIdeaBack(_ undo: MakeProject.UndoSlip, at moment: Date = Date(),
                     wrote: ((_ before: Note, _ after: Note) -> Void)? = nil) -> MakeProject.IdeaBack {
        guard let path = undo.inboxPath, !undo.taken.isEmpty else { return .nothingToPutBack }
        let marks = undo.taken.compactMap { TaskParser.parse(line: $0.line)?.id }
        // Twice: a note changed on disk between the read and the write is read again.
        for _ in 0..<2 {
            guard let inbox = try? loadNote(relativePath: path) else { return .later }
            guard let change = MakeProject.puttingBack(undo, into: inbox) else { return .wasBack }
            if let saved = try? save(marks.isEmpty ? change.note : change.note.saysPutBack(marks, at: moment)) {
                wrote?(inbox, saved)
                return .back(change.place)
            }
        }
        return .later
    }

    /// Step three of Undo: the project goes to Removed, as it is on disk now (an edit made in
    /// those seconds goes with it; nothing is erased). False when it was not there any more.
    @discardableResult
    func removeMadeProject(_ project: Note) throws -> Bool {
        for attempt in 0..<2 {
            let fresh: Note
            do {
                fresh = try loadNote(relativePath: project.relativePath)
            } catch VaultError.noteNotFound {
                return false
            }
            do {
                try trash(fresh)
                return true
            } catch VaultError.noteNotFound {
                return false
            } catch VaultError.modifiedOnDisk where attempt == 0 {
                continue
            }
        }
        return false
    }

    /// Finishes or forgets what an undo slip says, against what is on disk now (see the top
    /// of this file for the three states). `project` is the project the slip names, as the
    /// caller found it (by its place, else by its id); nil when it is not there. Safe to call
    /// any number of times. `removed` is handed the project as it stood when it went.
    func settleUndo(_ undo: MakeProject.UndoSlip, project: Note?,
                    removed: ((_ project: Note) -> Void)? = nil) -> MakeProject.UndoSettled {
        // Gone already: moving it was the last write of the undo, so the idea is back.
        guard let project else { return .undone(removedNow: false) }
        // Another note stands there now: not ours to remove.
        guard isProject(project, of: undo) else { return .forgotten }
        if undo.hasLines, let path = undo.inboxPath {
            guard let inbox = try? loadNote(relativePath: path) else { return .later }
            guard MakeProject.ideaIsBack(undo, in: inbox) else { return .forgotten }
        }
        do {
            let went = try removeMadeProject(project)
            if went { removed?(project) }
            return .undone(removedNow: went)
        } catch {
            return .later
        }
    }
}
