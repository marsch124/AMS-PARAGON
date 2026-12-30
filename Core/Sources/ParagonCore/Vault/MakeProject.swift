import Foundation
import CryptoKit

/// Build 422, **Make project** (release R3 of the plan "from idea to project"): an idea in the
/// Inbox becomes a project in one tap, with the few answers he gave on the page.
///
/// **The project is ONE write.** Its file holds the lot from the first byte: the hidden id, the
/// answers, the first task, the deadline and the line for its mind map. There is never a
/// project without its first task, or a task waiting for its project.
///
/// **The idea then leaves the Inbox, and a slip makes sure of it.** The idea's line is in
/// another file (the Inbox note), and two files cannot be written as one. So a small slip is
/// written first (`MakeProjectSlips`, on this device only), saying which idea becomes which
/// project. When the app is closed half-way, the next open reads the slip:
///
/// - the project is not there: nothing happened, the idea is still in the Inbox, the slip goes;
/// - the project is there: the idea's line is taken out now, then the slip goes.
///
/// So what he sees is either the idea or the project, never both and never neither. The order
/// (project first, line second) is the one that cannot lose anything.
///
/// **A second press never makes a second project.** The project carries `made-from: <key>`,
/// the key of the idea it was made from. Pressing Make project on that idea again (on this
/// device or another) finds the project, takes the line out and opens it.
public enum MakeProject {
    /// The frontmatter line that says which idea a project was made from.
    public static let fromKey = "made-from"
    /// The headings of the answers, as agreed between the apps (the plan, section 7).
    public static let ideaHeading = "Idea"
    public static let doneWhenHeading = "Done when"
    public static let whyHeading = "Why"
    public static let firstStepHeading = "First step"
    public static let obstaclesHeading = "What could stop it"
    /// The name of the mind map's line in Material.
    public static let mapTitle = "Mind map"

    /// Where the idea is.
    public enum Source: Equatable, Sendable {
        /// A captured note in the Inbox: a plain line under Notes.
        case inboxNote(words: String)
        /// A line to sort in the Inbox. `mark` is its hidden `^t` id when it has one; `block`
        /// its lines exactly as they stand (`Note.taskBlock`).
        case inboxTask(mark: String?, title: String, block: [String])
        /// A recorded thought: its note, and (when it is still there) its line in the Inbox.
        case voiceNote(title: String)
    }

    /// What he answered on the page.
    public struct Answers: Equatable, Sendable {
        public var name: String
        public var doneWhen: String
        public var why: String
        public var firstStep: String
        public var obstacles: String
        public var deadline: DateOnly?
        /// Who the project is shared with; empty for nobody.
        public var sharedWith: [String]

        public init(name: String, doneWhen: String = "", why: String = "", firstStep: String = "",
                    obstacles: String = "", deadline: DateOnly? = nil, sharedWith: [String] = []) {
            self.name = name
            self.doneWhen = doneWhen
            self.why = why
            self.firstStep = firstStep
            self.obstacles = obstacles
            self.deadline = deadline
            self.sharedWith = sharedWith
        }
    }

    // MARK: The key of an idea

    /// The key a project remembers its idea by. A line with a hidden id goes by that id, a
    /// recorded thought by its title (each has its own), plain words by the words themselves.
    public static func key(for source: Source) -> String {
        switch source {
        case .inboxNote(let words): return "n-" + hash(folded(words))
        case .inboxTask(let mark, let title, _):
            if let mark, !mark.isEmpty { return "t-" + mark }
            return "n-" + hash(folded(title))
        case .voiceNote(let title): return "v-" + hash(folded(title))
        }
    }

    /// Every key the idea may have been made under, the one to write first. A line to sort
    /// gets its hidden id from the sync, often after the page was opened: a project made
    /// before that carries the key of its words (second review, point 1).
    public static func keys(for source: Source) -> [String] {
        if case .inboxTask(let mark, let title, _) = source, let mark, !mark.isEmpty {
            return ["t-" + mark, "n-" + hash(folded(title))]
        }
        return [key(for: source)]
    }

    /// For how many days a project answers to the plain words it was made from. The same short
    /// words ("Call the plumber") can be captured again months later for another thing, and
    /// that new line must not vanish into the old project (second review, point 5). A hidden
    /// id and a recorded thought are one of a kind and have no such limit.
    public static let wordsKeyDays = 7

    /// The sentence a project made from a recorded thought links to it with.
    public static func voiceLine(_ title: String) -> String { "From the voice note [[\(title)]]." }

    /// The running project that was made from this idea, if there is one. An archived project,
    /// a conflict copy or a note of another kind never answers: the idea may be made again.
    /// `voiceTitle`: a recorded thought that was renamed after its project was made is found
    /// by the project's link to it, which a rename keeps pointed at the note.
    public static func project(madeFrom keys: [String], voiceTitle: String? = nil, in notes: [Note],
                               today: DateOnly = .today()) -> Note? {
        notes.first { note in
            guard note.declaredKind == .project, !note.isArchived, !note.isConflictCopy,
                  let made = note.frontmatter.string(fromKey), !made.isEmpty else { return false }
            if keys.contains(made) {
                return made.hasPrefix("n-") ? isYoung(note, today: today) : true
            }
            if made.hasPrefix("v-"), let voiceTitle, !voiceTitle.isEmpty {
                return note.text.range(of: voiceLine(voiceTitle), options: .caseInsensitive) != nil
            }
            return false
        }
    }

    public static func project(madeFrom key: String, in notes: [Note], today: DateOnly = .today()) -> Note? {
        project(madeFrom: [key], in: notes, today: today)
    }

    /// Made within the last `wordsKeyDays` days. A project with no readable day is not young.
    private static func isYoung(_ note: Note, today: DateOnly) -> Bool {
        guard let made = note.frontmatter.string("created").flatMap({ DateOnly($0) })?.date(),
              let now = today.date() else { return false }
        let days = now.timeIntervalSince(made) / 86_400
        return days > -1.5 && days < Double(wordsKeyDays) + 0.5
    }

    private static func folded(_ words: String) -> String {
        words.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ").lowercased()
    }

    private static func hash(_ words: String) -> String {
        SHA256.hash(data: Data(words.utf8)).prefix(6).map { String(format: "%02x", $0) }.joined()
    }

    // MARK: Words made safe

    /// An answer as plain lines for the project's file. What he says or pastes must stay words:
    /// a line that starts like a heading ("## Tasks") loses its `#` marks, so it cannot open or
    /// close a part of the note, and a tick box ("- [ ] …") becomes a plain bullet, so it is
    /// not a task nobody asked for. Nothing else is changed and nothing is cut.
    public static func plain(_ answer: String) -> [String] {
        var lines: [String] = []
        var blank = false
        let text = answer.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
        for raw in text.components(separatedBy: "\n") {
            var line = raw
            while let last = line.last, last == " " || last == "\t" { line.removeLast() }
            let indent = String(line.prefix { $0 == " " || $0 == "\t" })
            var words = String(line.dropFirst(indent.count))
            // A heading mark at the front of the line: the marks go, the words stay. The same
            // for a code fence: one alone would hide everything under it, the first task
            // included, from the reader of tasks (second review, point 4).
            var again = true
            while again {
                again = false
                if Note.headingLevel(words) > 0 {
                    words = String(words.drop { $0 == "#" }).trimmingCharacters(in: .whitespaces)
                    again = true
                }
                if words.hasPrefix("```") || words.hasPrefix("~~~") {
                    words = String(words.drop { $0 == "`" || $0 == "~" }).trimmingCharacters(in: .whitespaces)
                    again = true
                }
            }
            // A tick box, with or without its bullet: a plain bullet.
            if let box = Self.boxRegex.firstMatch(in: words, range: NSRange(location: 0, length: (words as NSString).length)) {
                words = "- " + (words as NSString).substring(from: box.range.length)
            }
            // The fence of a note's facts, alone on a line, would read as a rule or worse.
            if words.allSatisfy({ $0 == "-" }) && words.count >= 3 { words = "" }
            if words.trimmingCharacters(in: .whitespaces).isEmpty {
                blank = !lines.isEmpty
                continue
            }
            if blank { lines.append("") }
            blank = false
            lines.append(indent + words)
        }
        return lines
    }

    private static let boxRegex = try! NSRegularExpression(pattern: #"^(?:[-*+]\s+)?\[[ xX>\-]\]\s*"#)

    /// The first task, made from the First step answer: one line, without list marks, at most
    /// 200 letters (the whole answer stands under **First step**). Nil for an empty answer.
    public static func firstTask(from answer: String) -> String? {
        let pieces = answer.components(separatedBy: .newlines).compactMap { CaptureLines.cleaned(line: $0) }
        var words = pieces.joined(separator: " ")
        while Note.headingLevel(words) > 0 {
            words = String(words.drop { $0 == "#" }).trimmingCharacters(in: .whitespaces)
        }
        // A `^t…` id typed or pasted into the answer would pass for the task's hidden id.
        words = words.replacingOccurrences(of: "^", with: "")
        guard !words.isEmpty else { return nil }
        return cut(words, to: 200)
    }

    /// The name the page starts with: the idea's first sentence, at most 60 letters, cut
    /// between two words, without the signs a note's name cannot carry well.
    public static func suggestedName(from words: String) -> String {
        let first = words.components(separatedBy: .newlines)
            .compactMap { CaptureLines.cleaned(line: $0) }.first ?? ""
        var name = first
        for bad in ["[", "]", "|", "#", "^", "/", "\\", ":", "\"", "*"] { name = name.replacingOccurrences(of: bad, with: "") }
        name = name.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        // Up to the end of the first sentence, when that leaves a name worth having.
        for end in [". ", "? ", "! "] {
            if let at = name.range(of: end), name.distance(from: name.startIndex, to: at.lowerBound) >= 12 {
                name = String(name[..<at.lowerBound])
            }
        }
        name = cut(name, to: 60, dots: false)
        while let last = name.last, ".,;!?".contains(last) { name.removeLast() }
        return name.trimmingCharacters(in: .whitespaces)
    }

    /// The name suggested for a recorded thought: its title without the day a second recording
    /// of the same name was given ("Garden shed 2026-12-29 2" is "Garden shed").
    public static func suggestedName(fromVoiceTitle title: String) -> String {
        let name = title.replacingOccurrences(of: #" \d{4}-\d{2}-\d{2}( \d+)?$"#, with: "", options: .regularExpression)
        return suggestedName(from: name.isEmpty ? title : name)
    }

    static func cut(_ words: String, to limit: Int, dots: Bool = true) -> String {
        guard words.count > limit else { return words }
        var short = String(words.prefix(limit))
        if let space = short.lastIndex(of: " "), short.distance(from: short.startIndex, to: space) > limit / 2 {
            short = String(short[..<space])
        }
        return short.trimmingCharacters(in: .whitespaces) + (dots ? "\u{2026}" : "")
    }

    // MARK: The project's file

    /// The project as it is written: one text with the lot in it.
    ///
    /// - `words`: the idea in his own words, kept whole under **Idea**.
    /// - `voiceTitle`: the recorded thought it came from, linked above the words.
    /// - `taskLines`: what stood under the Inbox line (`Note.linesForNoteOfItsOwn`).
    /// - `mapLine`: the mind map's line for Material, only when Seedboard can open it.
    public static func note(at relativePath: String, id: String, key: String, answers: Answers,
                            words: String, voiceTitle: String? = nil, taskLines: [String] = [],
                            mapLine: String? = nil, today: DateOnly) -> Note {
        let title = Frontmatter.oneLine(answers.name.trimmingCharacters(in: .whitespacesAndNewlines))
        var body: [String] = ["# \(title)", ""]
        for chapter in chapters(answers: answers, words: words, voiceTitle: voiceTitle, taskLines: taskLines, mapLine: mapLine) {
            body += ["## \(chapter.heading)", ""]
            if !chapter.lines.isEmpty { body += chapter.lines + [""] }
        }
        var note = Note(relativePath: relativePath, kind: .project,
                        text: (facts(today: today) + body).joined(separator: "\n"), modifiedAt: nil)
        setFacts(on: &note, title: title, id: id, key: key, answers: answers)
        return note
    }

    /// One part of the project's file as PARAGON writes it: its heading and the lines under it.
    struct Chapter: Equatable {
        var heading: String
        var lines: [String]
    }

    /// The parts PARAGON writes, in the order build 422 writes them. A question left empty has
    /// no part; **Tasks** is always among them, also with nothing in it. Everything he wrote
    /// has been through `plain` here, so whoever places these lines places plain words.
    static func chapters(answers: Answers, words: String, voiceTitle: String?, taskLines: [String],
                         mapLine: String?) -> [Chapter] {
        var parts: [Chapter] = []
        let idea = plain(words)
        if let voiceTitle {
            parts.append(Chapter(heading: ideaHeading, lines: [voiceLine(voiceTitle)] + (idea.isEmpty ? [] : [""] + idea)))
        } else if !idea.isEmpty {
            parts.append(Chapter(heading: ideaHeading, lines: idea))
        }
        for (heading, answer) in [(doneWhenHeading, answers.doneWhen), (whyHeading, answers.why),
                                  (firstStepHeading, answers.firstStep), (obstaclesHeading, answers.obstacles)] {
            let lines = plain(answer)
            if !lines.isEmpty { parts.append(Chapter(heading: heading, lines: lines)) }
        }
        var tasks: [String] = []
        if let first = firstTask(from: answers.firstStep) { tasks.append("- [ ] " + first) }
        tasks += taskLines
        parts.append(Chapter(heading: tasksHeading, lines: tasks))
        if let mapLine, !mapLine.isEmpty { parts.append(Chapter(heading: Material.heading, lines: [mapLine])) }
        return parts
    }

    static let tasksHeading = "Tasks"

    /// The facts a made project starts with when no template gives them.
    static func facts(today: DateOnly) -> [String] {
        ["---", "title: x", "type: project", "status: active", "area:", "due:",
         "created: \(today.description)", "tags: []", "related: []", "---"]
    }

    /// The project's own facts, written over whatever stood there.
    static func setFacts(on note: inout Note, title: String, id: String, key: String, answers: Answers) {
        note.frontmatter.set("title", title)
        if let deadline = answers.deadline { note.frontmatter.set("due", deadline.description) }
        note.frontmatter.set(ProjectID.key, id)
        note.frontmatter.set(fromKey, key)
        let people = answers.sharedWith.compactMap(SharedTasks.cleanName)
        if !people.isEmpty { note.frontmatter.set("shared-with", list: people) }
    }

    // MARK: The mind map's outline

    /// His answers as a short outline for Seedboard's link (`&outline=`): one line per thing, a
    /// tab in front for one level deeper. Each answer is one line of at most 240 letters, so
    /// the link stays a link; the whole answers are in the project's file.
    public static func outline(_ answers: Answers) -> String {
        var lines: [String] = []
        for (heading, answer) in [(doneWhenHeading, answers.doneWhen), (whyHeading, answers.why),
                                  (firstStepHeading, answers.firstStep), (obstaclesHeading, answers.obstacles)] {
            let words = plain(answer).map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }.joined(separator: " ")
            guard !words.isEmpty else { continue }
            lines += [heading, "\t" + cut(words, to: 240)]
        }
        if let deadline = answers.deadline { lines += ["Deadline", "\t" + deadline.description] }
        return lines.joined(separator: "\n")
    }

    /// The same outline read back from a project's file, for a mind map added later.
    ///
    /// `template` is his Project template's text when it is at hand: the lines the template
    /// itself has under a heading (its question "What does done look like?") are not his
    /// answer and are left out (second review of 423).
    public static func outline(of note: Note, template: String? = nil) -> String {
        let templateLines = (template ?? "").components(separatedBy: "\n")
        func own(_ heading: String, in all: [String]) -> [String]? {
            let names = [heading] + (otherNames[heading] ?? [])
            guard let at = names.lazy.compactMap({ name in
                all.firstIndex(where: { Note.isHeading($0, titled: name) && Note.headingLevel($0) >= 2 })
            }).first else { return nil }
            let level = Note.headingLevel(all[at])
            var found: [String] = []
            for line in all[(at + 1)...] {
                let l = Note.headingLevel(line)
                if l > 0 && l <= level { break }
                found.append(line)
            }
            return found
        }
        func part(_ heading: String) -> String {
            guard var found = own(heading, in: note.lines) else { return "" }
            let theirs = Set((own(heading, in: templateLines) ?? []).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty })
            if !theirs.isEmpty { found.removeAll { theirs.contains($0.trimmingCharacters(in: .whitespaces)) } }
            return found.joined(separator: "\n")
        }
        return outline(Answers(name: note.displayTitle, doneWhen: part(doneWhenHeading), why: part(whyHeading),
                               firstStep: part(firstStepHeading), obstacles: part(obstaclesHeading),
                               deadline: note.dueDate))
    }

    // MARK: The slip

    /// "This idea is becoming this project": written before the project, taken away when the
    /// idea's line is out of the Inbox.
    public struct Slip: Codable, Equatable, Sendable {
        public var key: String
        public var projectPath: String
        public var projectID: String
        public var title: String
        /// The note that holds the idea's line; nil when there is no line to take out.
        public var inboxPath: String?
        /// A captured note's words, as its line says them.
        public var noteWords: String?
        /// A line to sort, with what stands under it, exactly as copied.
        public var taskBlock: [String]?
        /// How many lines just like it stood in the Inbox before: the same words can be
        /// captured twice, and only one of them became the project.
        public var sameBefore: Int
        public var at: Date
        /// Build 425: `sameBefore` counted a line with and without its hidden mark as the same.
        /// Nil in a slip of an older build: then only the very line counts.
        public var marksPassedOver: Bool?

        public init(key: String, projectPath: String, projectID: String, title: String, inboxPath: String?,
                    noteWords: String? = nil, taskBlock: [String]? = nil, sameBefore: Int = 1, at: Date = Date()) {
            self.key = key
            self.projectPath = projectPath
            self.projectID = projectID
            self.title = title
            self.inboxPath = inboxPath
            self.noteWords = noteWords
            self.taskBlock = taskBlock
            self.sameBefore = sameBefore
            self.at = at
            self.marksPassedOver = true
        }
    }

    /// How many lines just like the idea's stand in the Inbox note now.
    public static func twins(of slip: Slip, in inbox: Note) -> Int {
        if let words = slip.noteWords {
            return InboxNotes.lines(in: inbox.text).filter { $0.text == words }.count
        }
        if let block = slip.taskBlock {
            return inbox.tasks.filter { says(inbox.taskBlock(for: $0), block, slip) }.count
        }
        return 0
    }

    /// Whether these lines are the idea's. A sync (of another device) can give a line its
    /// hidden `^t` mark between the project and this look: a mark the slip did not know is
    /// passed over (build 425). Every other letter has to be the same.
    static func says(_ lines: [String]?, _ block: [String], _ slip: Slip) -> Bool {
        guard let lines else { return false }
        if lines == block { return true }
        guard slip.marksPassedOver == true, lines.count == block.count else { return false }
        return zip(lines, block).allSatisfy { now, was in
            if now == was { return true }
            guard TaskParser.parse(line: was)?.id == nil, let id = TaskParser.parse(line: now)?.id else { return false }
            return now.replacingOccurrences(of: " ^" + id, with: "") == was
        }
    }

    /// The Inbox note without the idea's line; nil when the line is out already (fewer lines
    /// like it than before) or is not there. A line that only looks the same and was there
    /// all along is never taken.
    public static func takingOut(_ slip: Slip, from inbox: Note) -> Note? {
        let now = twins(of: slip, in: inbox)
        guard now > 0, now >= slip.sameBefore else { return nil }
        var changed = inbox
        if let words = slip.noteWords {
            guard let line = InboxNotes.lines(in: inbox.text).first(where: { $0.text == words }),
                  InboxNotes.remove(line, from: &changed) != nil else { return nil }
            return changed
        }
        if let block = slip.taskBlock,
           let task = inbox.tasks.first(where: { inbox.taskBlock(for: $0) == block })
               ?? inbox.tasks.first(where: { says(inbox.taskBlock(for: $0), block, slip) }),
           changed.removeTaskBlock(for: task) != nil {
            return changed
        }
        return nil
    }

    /// What became of a slip.
    public enum Settled: Equatable, Sendable {
        /// The project was never written: the idea is still in the Inbox, nothing to do.
        case notMade
        /// The project is there and the idea's line is out of the Inbox (`tookLine`: just now).
        case finished(tookLine: Bool)
        /// The Inbox note could not be read or written just now: try again later.
        case later
    }
}

/// The slips of Make project, on this device only: one small file, written whole in one step.
/// A file that is missing or cannot be read holds no slip.
public struct MakeProjectSlips: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) { self.fileURL = fileURL }

    public func all() -> [MakeProject.Slip] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([MakeProject.Slip].self, from: data)) ?? []
    }

    /// Adds a slip; one for the same idea is replaced (a second try after a failed first).
    public func add(_ slip: MakeProject.Slip) throws {
        try write(all().filter { $0.key != slip.key } + [slip])
    }

    public func remove(key: String) {
        let left = all().filter { $0.key != key }
        if left.isEmpty {
            try? FileManager.default.removeItem(at: fileURL)
        } else {
            try? write(left)
        }
    }

    private func write(_ slips: [MakeProject.Slip]) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try encoder.encode(slips).write(to: fileURL, options: .atomic)
    }
}

public extension Vault {
    /// The project Make project is about to write, **not written yet**: its place is free (a
    /// taken name throws `noteAlreadyExists`, an empty one `invalidTitle`) and it carries a new
    /// id. Writing it is one `save`.
    func projectToMake(answers: MakeProject.Answers, key: String, words: String, voiceTitle: String? = nil,
                       taskLines: [String] = [], mapLine: ((_ id: String) -> String?)? = nil,
                       today: DateOnly = .today()) throws -> Note {
        let title = Frontmatter.oneLine(answers.name.trimmingCharacters(in: .whitespacesAndNewlines))
        guard !title.isEmpty, let folder = config.folder(for: .project) else { throw VaultError.invalidTitle }
        let fileName = try freeFileName(forTitle: title, inFolder: folder)
        let id = ProjectID.make()
        return MakeProject.note(at: "\(folder)/\(fileName).md", id: id, key: key, answers: answers, words: words,
                                voiceTitle: voiceTitle, taskLines: taskLines, mapLine: mapLine?(id), today: today)
    }

    /// Finishes what a slip says, against what is on disk now. `project` is the project the
    /// slip names, as the caller found it (by its place, else by its id); nil when it is not
    /// there. Safe to call any number of times.
    /// `took` is handed the Inbox note as it was read and as it was written, when the line
    /// left: who keeps books on removed lines needs exactly these two (second review).
    func settle(_ slip: MakeProject.Slip, project: Note?,
                took: ((_ before: Note, _ after: Note) -> Void)? = nil) -> MakeProject.Settled {
        guard let project, project.frontmatter.string(MakeProject.fromKey) == slip.key else { return .notMade }
        guard let inboxPath = slip.inboxPath else { return .finished(tookLine: false) }
        // Twice: a note changed on disk between the read and the write is read again.
        for _ in 0..<2 {
            guard let inbox = try? loadNote(relativePath: inboxPath) else { return .later }
            guard let changed = MakeProject.takingOut(slip, from: inbox) else { return .finished(tookLine: false) }
            if let saved = try? save(changed) {
                took?(inbox, saved)
                return .finished(tookLine: true)
            }
        }
        return .later
    }
}
