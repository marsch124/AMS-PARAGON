import Foundation

/// How far out a goal reaches.
public enum GoalHorizon: String, CaseIterable, Codable, Sendable {
    case life
    case long
    case year

    public var label: String {
        switch self {
        case .life: return "Aspiration"
        case .long: return "Long term"
        case .year: return "This year"
        }
    }
}

/// A note's task lines, read once and kept (hardening 07). `Note.tasks` used to read the whole
/// body again on every call, and the sidebar asked every note several times per redraw: on
/// 5,000 notes that was most of a second per number. The box belongs to one body: `Note.body`'s
/// `didSet` hands the note a fresh, empty box, so a copy that is then edited never shares the
/// answer of the text it came from, and copies with the same text share one reading.
///
/// It is not part of what a note *is*: two notes are equal whatever their boxes hold.
final class ParsedTasks: @unchecked Sendable, Equatable {
    private let lock = NSLock()
    private var kept: [TaskItem]?

    func tasks(of body: String) -> [TaskItem] {
        lock.lock()
        defer { lock.unlock() }
        if let kept { return kept }
        let parsed = TaskParser.parse(text: body)
        kept = parsed
        return parsed
    }

    static func == (lhs: ParsedTasks, rhs: ParsedTasks) -> Bool { true }
}

/// A markdown note: optional YAML frontmatter followed by a body.
public struct Note: Equatable, Identifiable, Sendable {
    /// Path relative to the vault root, e.g. `Projects/Website relaunch.md`.
    public var relativePath: String
    public var kind: ParaKind
    public var frontmatter: Frontmatter
    /// **Every change of the body throws the read tasks away** — whoever writes it (`text`,
    /// `lines`, or a caller setting `body` itself). Keep it that way: a second way to change
    /// the words that does not pass here would leave `tasks` answering for the old text.
    public var body: String { didSet { parsedTasks = ParsedTasks() } }
    public var modifiedAt: Date?
    /// The file's lines end the Windows way (CR LF). In here every line ends with a plain line
    /// feed; `fileText` puts the endings back, so a save does not change every line of a note
    /// another program wrote (audit finding 46).
    public var hasWindowsLines = false
    /// The file starts with a byte-order mark (some Windows programs look for it). Not part of
    /// the text in here; `fileText` puts it back.
    public var hasByteOrderMark = false
    /// The file is not UTF-8 and was read by guessing its letters. It is shown, but never
    /// written: a wrong guess would be saved over the real letters (audit finding 46).
    public var isOnlyForReading = false
    private var parsedTasks = ParsedTasks()

    public var id: String { relativePath }

    public init(relativePath: String, kind: ParaKind, frontmatter: Frontmatter = Frontmatter(), body: String = "", modifiedAt: Date? = nil) {
        self.relativePath = relativePath
        self.kind = kind
        self.frontmatter = frontmatter
        self.body = body
        self.modifiedAt = modifiedAt
    }

    public init(relativePath: String, kind: ParaKind, text: String, modifiedAt: Date? = nil) {
        let parsed = Frontmatter.parse(text)
        self.init(relativePath: relativePath, kind: kind, frontmatter: parsed.frontmatter, body: parsed.body, modifiedAt: modifiedAt)
        hasWindowsLines = Self.endsLinesTheWindowsWay(text)
        hasByteOrderMark = text.unicodeScalars.first == "\u{FEFF}"
    }

    /// True when most line ends are CR LF.
    private static func endsLinesTheWindowsWay(_ text: String) -> Bool {
        guard text.utf8.contains(13) else { return false }
        var windows = 0, plain = 0
        var before: UInt8 = 0
        for byte in text.utf8 {
            if byte == 10 { if before == 13 { windows += 1 } else { plain += 1 } }
            before = byte
        }
        return windows > plain
    }

    /// What is written into the file: `text`, with the line ends and the byte-order mark the
    /// file had.
    public var fileText: String {
        (hasByteOrderMark ? "\u{FEFF}" : "") + (hasWindowsLines ? text.replacingOccurrences(of: "\n", with: "\r\n") : text)
    }

    /// Full file contents.
    public var text: String {
        get { frontmatter.joined(with: body) }
        set {
            let parsed = Frontmatter.parse(newValue)
            frontmatter = parsed.frontmatter
            body = parsed.body
            // Text from the editor has plain line ends and says nothing about the file.
            if Self.endsLinesTheWindowsWay(newValue) { hasWindowsLines = true }
        }
    }

    public var fileName: String {
        let last = relativePath.split(separator: "/").last.map(String.init) ?? relativePath
        return last.hasSuffix(".md") ? String(last.dropLast(3)) : last
    }

    public var title: String { frontmatter.string("title") ?? fileName }
    public var status: String? { frontmatter.string("status")?.lowercased() }

    /// Where this note sits when the list is arranged by hand (`order: 20`). Notes without
    /// one follow the arranged ones, by title.
    public var sortOrder: Int? { frontmatter.string("order").flatMap { Int($0.trimmingCharacters(in: .whitespaces)) } }

    // MARK: Arranged, not changed (audit finding 32)

    static let arrangedKey = "arranged"

    /// This note, about to be saved with nothing but its place changed (the order of a list, its
    /// box on the Map). The save moves the file's date, as it must — the other devices see by it
    /// that there is something to read — so the day the note itself was last changed is written
    /// beside it: `arranged: <now> <last changed>`.
    public func markingArranged(at now: Date = Date()) -> Note {
        guard let changed = contentChangedAt else { return self }
        var copy = self
        copy.frontmatter.set(Self.arrangedKey, "\(now.ISO8601Format()) \(changed.ISO8601Format())")
        return copy
    }

    /// When the note itself was last changed: what "not changed for N days" goes by. That is
    /// the file's date, unless the file still has the date of a save that only arranged it. Any
    /// later save, here or in another app, has a later date and counts at once.
    public var contentChangedAt: Date? {
        guard let modifiedAt else { return nil }
        let parts = (frontmatter.string(Self.arrangedKey) ?? "").split(separator: " ")
        guard parts.count == 2, let saved = try? Date(String(parts[0]), strategy: .iso8601),
              let changed = try? Date(String(parts[1]), strategy: .iso8601), changed < modifiedAt,
              (-2...3).contains(modifiedAt.timeIntervalSince(saved)) else { return modifiedAt }
        return changed
    }

    /// Hand-arranged notes first in their order, then everything else by title.
    public static func byArrangedOrder(_ a: Note, _ b: Note) -> Bool {
        switch (a.sortOrder, b.sortOrder) {
        case let (x?, y?): return x == y ? a.title.localizedCaseInsensitiveCompare(b.title) == .orderedAscending : x < y
        case (_?, nil): return true
        case (nil, _?): return false
        case (nil, nil): return a.title.localizedCaseInsensitiveCompare(b.title) == .orderedAscending
        }
    }
    public var tags: [String] { frontmatter.list("tags") }
    public var related: [String] { frontmatter.list("related") }
    public var area: String? { frontmatter.string("area") }
    /// Where this note's box has been parked on the Map, written as `map: 320,180`: points
    /// from the top left at normal zoom. Nil means the app places it, which is the default.
    public var mapPosition: (x: Double, y: Double)? {
        guard let value = frontmatter.string("map") else { return nil }
        let parts = value.split(separator: ",").map { Double($0.trimmingCharacters(in: .whitespaces)) }
        guard parts.count == 2, let x = parts[0], let y = parts[1] else { return nil }
        return (x, y)
    }

    /// The area a sub-area sits under, written as `parent: Title`. Areas only, one level deep.
    public var parent: String? {
        guard kind == .area else { return nil }
        let parts = frontmatter.list("parent").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }

    /// The goal this note serves (projects, areas, or a dated goal pointing at an aspiration).
    /// Written as `goal: Title`; a value typed inside `[...]` is joined back into one title.
    public var goal: String? {
        let parts = frontmatter.list("goal").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }

    // MARK: Goal notes

    /// `life` is the aspiration: enduring direction, no date. `long` is 3 to 10 years, `year` 1 to 2.
    /// The stored value stays `life` — build 133 changed only the word shown, never the frontmatter.
    public var horizon: GoalHorizon? {
        guard kind == .goal else { return nil }
        return frontmatter.string("horizon").flatMap { GoalHorizon(rawValue: $0.lowercased()) } ?? .year
    }
    public var targetDate: DateOnly? { frontmatter.string("target").flatMap(DateOnly.init) }
    public var measure: String? { frontmatter.string("measure") }
    /// Reached what it was for. Only `done`: a goal that was missed or dropped is over,
    /// but it did not deliver (build 165).
    public var isAchieved: Bool { noteStatus == .done }
    public var dueDate: DateOnly? { frontmatter.string("due").flatMap(DateOnly.init) }

    /// `sync: false` in the frontmatter keeps a note out of Reminders.
    /// So does a file that is only shown: the sync could not write its marks into it.
    public var isSyncEnabled: Bool { !isOnlyForReading && (frontmatter.bool("sync") ?? true) }
    /// `shared-with: [Anna]` (build 361): the people this note's Reminders list is shared with.
    public var sharedWith: [String] { frontmatter.list("shared-with").compactMap(SharedTasks.cleanName) }
    public var isShared: Bool { !sharedWith.isEmpty }

    /// The Reminders list that mirrors this note (frontmatter `reminders-list`, else the title).
    public var remindersListName: String { frontmatter.string("reminders-list") ?? title }

    /// A copy the app wrote beside a note because both sides had changed it:
    /// "<name> (conflict 2026-11-12 0930).md", with " 2", " 3" … after the time for more in the
    /// same minute. It carries the note's own `title:`, so the sync leaves it out — both would
    /// claim one Reminders list (review round 3). Renamed, it is an ordinary note again.
    public var isConflictCopy: Bool {
        let name = (relativePath as NSString).lastPathComponent
        return name.range(of: #" \(conflict \d{4}-\d{2}-\d{2} \d{4}( \d+)?\)\.md$"#, options: .regularExpression) != nil
    }

    public var isArchived: Bool { kind == .archive || status == "archived" }

    /// Date of the last review (frontmatter `reviewed: YYYY-MM-DD`).
    public var reviewedDate: DateOnly? { frontmatter.string("reviewed").flatMap(DateOnly.init) }

    // MARK: Daily notes

    /// The date of a daily note, parsed from its `YYYYMMDD` file name.
    public var dailyDate: DateOnly? {
        guard kind == .daily else { return nil }
        return Self.dailyDate(fromFileName: fileName)
    }

    /// The week of a weekly note, parsed from its `YYYY-Www` file name.
    public var weekRef: WeekRef? {
        guard kind == .daily else { return nil }
        return WeekRef(fileName)
    }

    public var isWeeklyNote: Bool { weekRef != nil }

    /// Title for lists: calendar notes show their date or week, everything else its title.
    public var displayTitle: String {
        if let dailyDate { return Self.dailyTitle(for: dailyDate) }
        if let weekRef { return DayWords.weekAndYear(weekRef) }
        return title
    }

    public static func dailyFileName(for date: DateOnly) -> String {
        String(format: "%04d%02d%02d", date.year, date.month, date.day)
    }

    public static func dailyDate(fromFileName name: String) -> DateOnly? {
        guard name.count == 8, name.allSatisfy(\.isNumber),
              let y = Int(name.prefix(4)), let m = Int(name.dropFirst(4).prefix(2)), let d = Int(name.suffix(2)) else { return nil }
        guard (1...12).contains(m), (1...31).contains(d) else { return nil }
        return DateOnly(year: y, month: m, day: d)
    }

    private static let dailyHeadingFormatter: DateFormatter = {
        let f = DateFormatter()
        f.setLocalizedDateFormatFromTemplate("EEEE d MMMM yyyy")
        return f
    }()

    /// The name the app shows for a daily note: "Thursday 2026-11-12", the one date style
    /// (`DayWords`). Display only — the file stays `20261112.md`.
    public static func dailyTitle(for date: DateOnly) -> String {
        DayWords.withWeekday(date)
    }

    /// The heading written into a **new** daily note's first line. This is the note's content,
    /// so it keeps the form it has always had; the one date style is for what the app shows.
    public static func dailyHeading(for date: DateOnly) -> String {
        guard let d = date.date() else { return date.description }
        return dailyHeadingFormatter.string(from: d)
    }

    // MARK: Tasks

    /// The body's task lines. Read on the first ask and kept until the body changes (see
    /// `ParsedTasks`), so asking is free and nothing has to be handed around to save a reading.
    public var tasks: [TaskItem] { parsedTasks.tasks(of: body) }

    public var openTasks: [TaskItem] { tasks.filter { !$0.isDone } }

    public var lines: [String] {
        get { body.split(separator: "\n", omittingEmptySubsequences: false).map(String.init) }
        set { body = newValue.joined(separator: "\n") }
    }

    /// Rewrites the line the task came from. The line must still hold the same task (same id,
    /// or the same title when it has no id); if lines moved, the task is found by its id or,
    /// for a task getting its first id, by its title. `previousID` names the id the line
    /// carried before, for the case where a task is given a fresh id.
    /// Returns false when the task is no longer in the note.
    ///
    /// **`previousTitle`** (build 330): the words the line carried before, when the change is
    /// to the words themselves — a rename, or a mark that lives in the title (`#next`,
    /// `#someday`). A task with no id is found by its title; asked for by its NEW title it was
    /// never found, so renaming a task that had not been synced yet, clearing its next-action
    /// mark or putting it aside did nothing and said nothing. Found by the first screen test
    /// of the loose tasks, whose test notes are never synced.
    @discardableResult
    public mutating func replace(task: TaskItem, previousID: String? = nil, previousTitle: String? = nil) -> Bool {
        var current = lines
        let wantedID = previousID ?? task.id
        let wantedTitle = previousTitle ?? task.title
        func matches(_ line: String) -> Bool {
            guard let existing = TaskParser.parse(line: line) else { return false }
            if let wantedID, let existingID = existing.id { return wantedID == existingID }
            return existing.title == wantedTitle
        }
        var index = task.lineIndex
        if !(index >= 0 && index < current.count && matches(current[index])) {
            let byID = wantedID.flatMap { id in current.firstIndex { TaskParser.parse(line: $0)?.id == id } }
            let byTitle = current.firstIndex {
                guard let existing = TaskParser.parse(line: $0), existing.id == nil else { return false }
                return existing.title == wantedTitle
            }
            guard let found = byID ?? (previousID == nil ? byTitle : nil) else { return false }
            index = found
        }
        // Build 316: a repeat that build 315 cannot read is written together with its id.
        let newLine = task.withIDForNewRepeat(avoiding: Set(tasks.compactMap(\.id)), in: relativePath).serialized
        guard current[index] != newLine else { return true }
        current[index] = newLine
        lines = current
        return true
    }

    /// Appends a task at the end of the `## Tasks` section (created if missing).
    /// Returns the task with its final `lineIndex`.
    @discardableResult
    public mutating func append(task: TaskItem, sectionHeading: String = "Tasks", fromLevel: Int = 1) -> TaskItem {
        var inserted = task.withIDForNewRepeat(avoiding: Set(tasks.compactMap(\.id)), in: relativePath)
        inserted.lineIndex = appendLine(inserted.serialized, under: sectionHeading, fromLevel: fromLevel)
        return inserted
    }

    /// Appends a line at the end of a `## Heading` section (created at the end of the note if missing).
    /// Returns the index of the inserted line.
    @discardableResult
    ///
    /// Build 421, `fromLevel`: the lowest heading level that counts as the section. Material
    /// and Milestones pass 2, so a project that is itself called "Material" (its title line is
    /// `# Material`) does not have its whole note taken for the section.
    public mutating func appendLine(_ line: String, under sectionHeading: String, fromLevel: Int = 1) -> Int {
        var current = lines
        let index: Int
        if let heading = current.firstIndex(where: { Self.isHeading($0, titled: sectionHeading) && Self.headingLevel($0) >= fromLevel }) {
            let level = Self.headingLevel(current[heading])
            var end = heading + 1
            while end < current.count {
                let l = Self.headingLevel(current[end])
                if l > 0 && l <= level { break }
                end += 1
            }
            var insertAt = end
            while insertAt > heading + 1, current[insertAt - 1].trimmingCharacters(in: .whitespaces).isEmpty {
                insertAt -= 1
            }
            index = insertAt
            current.insert(line, at: insertAt)
        } else {
            while let last = current.last, last.trimmingCharacters(in: .whitespaces).isEmpty {
                current.removeLast()
            }
            if !current.isEmpty { current.append("") }
            current.append("## \(sectionHeading)")
            index = current.count
            current.append(line)
            current.append("")
        }
        lines = current
        return index
    }

    /// Parent tasks of a subtask, outermost first.
    public func parentChain(of task: TaskItem) -> [TaskItem] {
        let byLine = Dictionary(tasks.map { ($0.lineIndex, $0) }, uniquingKeysWith: { a, _ in a })
        var chain: [TaskItem] = []
        var cursor = task.parentLineIndex
        while let index = cursor, let parent = byLine[index], chain.count < 20 {
            chain.insert(parent, at: 0)
            cursor = parent.parentLineIndex
        }
        return chain
    }

    /// `Parent › Child` prefix used for the reminder title of a subtask, nil for top-level tasks.
    public func parentPrefix(for task: TaskItem) -> String? {
        let chain = parentChain(of: task)
        return chain.isEmpty ? nil : chain.map(\.title).joined(separator: Self.subtaskSeparator)
    }

    /// The title a subtask carries in Apple Reminders: its parents' titles, then its own.
    public func syncTitle(for task: TaskItem) -> String {
        guard let prefix = parentPrefix(for: task) else { return task.title }
        return prefix + Self.subtaskSeparator + task.title
    }

    public static let subtaskSeparator = " › "

    public func subtasks(of task: TaskItem) -> [TaskItem] {
        tasks.filter { $0.parentLineIndex == task.lineIndex }
    }

    /// Opens a ticked (or crossed out) task again. When ticking it had made the line for next
    /// time and nobody has touched that line since, it is taken out again, so one task does not
    /// come back as two (audit finding 41). "Untouched" is: straight below, still open, and word
    /// for word what the tick wrote; the `^t` id a sync adds does not count.
    /// Returns nil when the task is not in the note, else whether that line was removed.
    @discardableResult
    public mutating func reopen(task: TaskItem, calendar: Calendar = DateOnly.calendar) -> Bool? {
        guard let live = liveTask(for: task), live.isDone else { return nil }
        var open = live
        open.markOpen()
        guard replace(task: open) else { return nil }
        var current = lines
        // Build 425: the line for next time stands after the task's steps and the text under it
        // (`lastLineOfBlock`). One a build before 425 wrote stands right under the task: its
        // steps then read as the new line's, so the task's own block ends at itself.
        let below = lastLineOfBlock(ofTaskAt: live.lineIndex) + 1
        guard below < current.count, live.madeNextTime(current[below], calendar: calendar) else { return false }
        current.remove(at: below)
        lines = current
        return true
    }

    /// Inserts a subtask after the parent's last descendant. Returns it with its final `lineIndex`.
    @discardableResult
    public mutating func appendSubtask(_ subtask: TaskItem, to parent: TaskItem) -> TaskItem {
        var current = lines
        let all = tasks
        var insertAt = parent.lineIndex + 1
        if let parentIndex = all.firstIndex(where: { $0.lineIndex == parent.lineIndex }) {
            var j = parentIndex + 1
            while j < all.count, all[j].indentLevel > parent.indentLevel {
                insertAt = all[j].lineIndex + 1
                j += 1
            }
        }
        var child = subtask.withIDForNewRepeat(avoiding: Set(all.compactMap(\.id)), in: relativePath)
        child.indent = parent.indent + "    "
        child.bullet = parent.bullet
        child.lineIndex = insertAt
        child.parentLineIndex = parent.lineIndex
        current.insert(child.serialized, at: min(insertAt, current.count))
        lines = current
        return child
    }

    public mutating func removeTask(at lineIndex: Int) {
        var current = lines
        guard lineIndex >= 0, lineIndex < current.count else { return }
        current.remove(at: lineIndex)
        lines = current
    }

    /// The tag that marks a project's next action.
    public static let nextActionTag = "next"

    /// Inserts a task line after another line, keeping the indent of the given task.
    ///
    /// Build 425: when that line is a task, **after everything that belongs to it** — its small
    /// steps and the text under it. Every caller puts a repeat's line for next time here; right
    /// under the ticked line it stood between the task and its steps, and the finished steps
    /// became the new copy's.
    @discardableResult
    public mutating func insert(task: TaskItem, afterLine lineIndex: Int) -> TaskItem {
        var current = lines
        var inserted = task.withIDForNewRepeat(avoiding: Set(tasks.compactMap(\.id)), in: relativePath)
        let at = min(max(lastLineOfBlock(ofTaskAt: lineIndex) + 1, 0), current.count)
        inserted.lineIndex = at
        current.insert(inserted.serialized, at: at)
        lines = current
        return inserted
    }

    /// Build 318 (review): true when the line this task stands for is **already ticked** in the
    /// note — found by its `^t` id, else by its line and title. A row that is fading out of a
    /// list (0.25 s since build 318) still holds the open task; a second press on it must not
    /// tick the task again, because for a repeating task every tick writes a next time.
    public func holdsDone(_ task: TaskItem) -> Bool {
        let all = tasks
        if let id = task.id, let same = all.first(where: { $0.id == id }) { return same.isDone }
        return all.first { $0.lineIndex == task.lineIndex && $0.title == task.title }?.isDone ?? false
    }

    /// Marks a task done and, when it repeats, adds the next occurrence right below it.
    /// Returns the new occurrence, if any.
    @discardableResult
    public mutating func complete(task: TaskItem, at date: Date = Date(), calendar: Calendar = DateOnly.calendar) -> TaskItem? {
        var done = task
        done.markDone(at: date)
        guard replace(task: done) else { return nil }
        guard let next = done.nextOccurrence(completedOn: DateOnly(date, calendar: calendar), calendar: calendar) else { return nil }
        let line = tasks.first { $0.id != nil && $0.id == done.id }?.lineIndex
            ?? tasks.first { $0.title == done.title && $0.status == .done }?.lineIndex
            ?? done.lineIndex
        return insert(task: next, afterLine: line)
    }

    /// The numbers of the lines that belong to a task, in order, its own first: its small steps
    /// at every depth, and what is indented under it (a text line, a bullet, a code block) with
    /// the blank lines between them. Nil when the task is not in the note.
    ///
    /// **They need not be one run.** A line that is not indented under the task but stands
    /// between it and a small step belongs to nobody here and is left out. Taking a run of as
    /// many lines as there were tasks is what removed such a line, and left the last small step
    /// behind (audit finding 5) — so whoever removes a block goes by these numbers.
    func taskBlockLines(for task: TaskItem) -> [Int]? {
        let all = tasks
        guard let start = all.firstIndex(where: { $0.lineIndex == task.lineIndex && $0.title == task.title }) else { return nil }
        let level = all[start].indentLevel
        var steps = Set<Int>()
        for other in all[(start + 1)...] {
            // No parent: a heading stands between them (`TaskParser.parse(text:)`).
            guard other.indentLevel > level, other.parentLineIndex != nil else { break }
            steps.insert(other.lineIndex)
        }
        let nextTask = all[(start + 1)...].first { !steps.contains($0.lineIndex) }?.lineIndex
        let current = lines
        let end = min(nextTask ?? current.count, current.count)
        var found = [task.lineIndex]
        var blanks: [Int] = []
        // False after a line that is not the task's own: what is indented there may belong to
        // that line. The next small step makes it true again.
        var belongs = true
        var i = task.lineIndex + 1
        while i < end {
            let line = current[i]
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty {
                blanks.append(i)
                i += 1
                continue
            }
            var last = i
            if trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~") {
                // A code block goes, or stays, whole. One that is never closed runs to the end of
                // the note, and that is not this task's.
                guard let close = current[(i + 1)..<end].firstIndex(where: Self.isFence) else { break }
                last = close
            } else if Self.isHeading(line) {
                break
            }
            let isStep = steps.contains(i)
            if isStep || (belongs && Self.indentLevel(of: line) > level) {
                if belongs { found += blanks }
                found += Array(i...last)
                belongs = true
            } else {
                belongs = false
            }
            blanks = []
            i = last + 1
        }
        return found
    }

    private static func isFence(_ line: String) -> Bool {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        return trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~")
    }

    /// `TaskItem.indentLevel`, for any line.
    private static func indentLevel(of line: String) -> Int {
        TaskItem(title: "", indent: String(line.prefix { $0 == " " || $0 == "\t" })).indentLevel
    }

    /// The task's line and the lines that belong to it (`taskBlockLines`), with the task itself
    /// at indent zero, for moving it to another note. Returns nil when the task is not in the
    /// note.
    public func taskBlock(for task: TaskItem) -> [String]? {
        guard let indexes = taskBlockLines(for: task) else { return nil }
        let current = lines
        let baseIndent = current[indexes[0]].prefix { $0 == " " || $0 == "\t" }
        return indexes.map { i in
            let line = current[i]
            return line.hasPrefix(baseIndent) ? String(line.dropFirst(baseIndent.count)) : line
        }
    }

    /// Removes a task with the lines that belong to it, and no other line. Returns the removed
    /// lines (see `taskBlock`).
    @discardableResult
    public mutating func removeTaskBlock(for task: TaskItem) -> [String]? {
        guard let block = taskBlock(for: task), let indexes = taskBlockLines(for: task) else { return nil }
        var current = lines
        for i in indexes.reversed() { current.remove(at: i) }
        lines = current
        return block
    }

    /// The lines a note made from this task starts with under its **Tasks** (audit finding 6).
    ///
    /// The note carries the task's words as its name. When the line says nothing more than
    /// that, only what stood under it comes along, moved up to the edge; when it says more (a
    /// date, a repeat, a place, a tick …) the line itself comes too, so nothing is lost.
    /// Empty for a plain line with nothing under it. Nil when the task is not in the note.
    public func linesForNoteOfItsOwn(from task: TaskItem) -> [String]? {
        guard let block = taskBlock(for: task), let first = block.first,
              let parsed = TaskParser.parse(line: first) else { return nil }
        var words = first
        if let id = parsed.id { words = words.replacingOccurrences(of: "^" + id, with: "") }
        let plain = "\(parsed.bullet) [ ] \(parsed.title)"
        guard TaskParser.collapseWhitespace(words) == TaskParser.collapseWhitespace(plain) else { return block }
        let rest = Array(block.dropFirst().drop { $0.trimmingCharacters(in: .whitespaces).isEmpty })
        func width(_ line: String) -> Int {
            line.prefix { $0 == " " || $0 == "\t" }.reduce(0) { $0 + ($1 == "\t" ? 4 : 1) }
        }
        let edge = rest.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.map(width).min() ?? 0
        return rest.map { line in
            var left = edge
            return String(line.drop { ch in
                guard left > 0, ch == " " || ch == "\t" else { return false }
                left -= ch == "\t" ? 4 : 1
                return true
            })
        }
    }

    /// Appends lines from `taskBlock` at the end of the Tasks section.
    public mutating func appendTaskBlock(_ block: [String], sectionHeading: String = "Tasks") {
        guard let first = block.first else { return }
        let at = appendLine(first, under: sectionHeading)
        var current = lines
        current.insert(contentsOf: block.dropFirst(), at: min(at + 1, current.count))
        lines = current
    }

    /// Makes this task the note's next action: it gets `#next`, every other task loses it.
    /// Returns false when the task is not in the note, or is a waiting line.
    @discardableResult
    public mutating func setNextAction(_ task: TaskItem) -> Bool {
        // Build 279: a waiting line is never the next thing (`nextThing` skips it, even with
        // `#next`). Marking one would take `#next` off the real next action and put it on a line
        // nothing reads, so the note is left exactly as it is.
        guard !task.isWaiting else { return false }
        var current = lines
        var found = false
        for var t in tasks {
            let isTarget = t.lineIndex == task.lineIndex && t.title == task.title
            let has = t.tags.contains(Self.nextActionTag)
            if isTarget { found = true }
            if isTarget && !has {
                t.title = t.title + " #" + Self.nextActionTag
                current[t.lineIndex] = t.serialized
            } else if !isTarget && has {
                t.title = Self.removingTag(Self.nextActionTag, from: t.title)
                current[t.lineIndex] = t.serialized
            }
        }
        guard found else { return false }
        lines = current
        return true
    }

    public static func removingTag(_ tag: String, from title: String) -> String {
        title.split(separator: " ").filter { $0 != "#" + tag }.joined(separator: " ")
    }

    /// The open top-level task tagged `#next`, else nil.
    public var nextAction: TaskItem? {
        tasks.first { !$0.isDone && !$0.isSubtask && $0.tags.contains(Self.nextActionTag) }
    }

    /// What to do next in this note: the open top-level task tagged `#next`, else the first open
    /// top-level task, else — when every top-level task is ticked — the first open subtask under
    /// a **ticked** one. Nil when there is nothing open to do.
    ///
    /// **One rule for every screen that asks** (build 254): the Projects list, the chain on the
    /// Goals and Aspirations screens, and the planner's next actions. Before it the Projects list
    /// alone learned the subtask step, and the same project read "Next: Pay the invoice" there
    /// and an orange "No next action" on the Goals screen. A subtask under a *cancelled* task is
    /// left out: that branch was called off.
    ///
    /// **A line he is waiting on somebody for is never the next thing** (build 279): "Waiting for
    /// Anna: the quote" is not something he can do, so it is skipped at every step — even when it
    /// carries `#next`. A note whose only open lines are waiting lines has no next thing.
    public var nextThing: TaskItem? { Self.nextThing(in: tasks) }

    /// `nextThing` over tasks already parsed, for a caller that has them in hand.
    public static func nextThing(in tasks: [TaskItem]) -> TaskItem? {
        // Build 330: a task put aside with `#someday` is never the next thing either.
        // Build 424: nor is a `#milestone` line — it marks a point reached, it is not a thing
        // to do, and the ONE count leaves it out too (`TaskCount`).
        let open = tasks.filter { !$0.isDone && !$0.isSubtask && !$0.isWaiting && !$0.isSomeday && !$0.isMilestone }
        if let tagged = open.first(where: { $0.tags.contains(nextActionTag) }) { return tagged }
        if let first = open.first { return first }
        let ticked = Set(tasks.filter { $0.status == .done }.map(\.lineIndex))
        return tasks.first { task in
            guard task.isSubtask, !task.isDone, !task.isWaiting, !task.isSomeday, !task.isMilestone,
                  let parent = task.parentLineIndex else { return false }
            return ticked.contains(parent)
        }
    }

    /// Done and total, by the ONE count (`TaskCount`, build 424): top-level tasks; cancelled,
    /// repeating, someday and `#milestone` lines stay out.
    public var progress: (done: Int, total: Int) {
        let count = taskCount
        return (count.done, count.total)
    }

    // MARK: Links

    static let wikilinkRegex = try! NSRegularExpression(pattern: #"\[\[([^\]\|#]+)(?:#[^\]\|]*)?(?:\|[^\]]*)?\]\]"#)

    /// Targets of `[[Title]]`, `[[Title|alias]]` and `[[Title#heading]]` links in the body.
    public var wikilinks: [String] {
        let ns = body as NSString
        let matches = Self.wikilinkRegex.matches(in: body, range: NSRange(location: 0, length: ns.length))
        var seen = Set<String>()
        var out: [String] = []
        for m in matches {
            let target = ns.substring(with: m.range(at: 1)).trimmingCharacters(in: .whitespaces)
            if seen.insert(target.lowercased()).inserted { out.append(target) }
        }
        return out
    }

    /// Everything this note points at: frontmatter `related`, `area`, `parent`, `goal`, and wikilinks.
    public var outgoingReferences: [String] {
        var refs = related
        if let area { refs.append(area) }
        if let parent { refs.append(parent) }
        if let goal { refs.append(goal) }
        refs.append(contentsOf: wikilinks)
        return refs
    }

    // MARK: Helpers

    /// Whether this line is a heading that ends what stood above it: one to six `#` and a space,
    /// at the edge. "#idea think" is text with a tag, and an indented line belongs to the task
    /// above it.
    static func isHeading(_ line: String) -> Bool {
        indentLevel(of: line) == 0 && headingLevel(line.trimmingCharacters(in: .whitespaces)) > 0
    }

    static func headingLevel(_ line: String) -> Int {
        var count = 0
        for ch in line {
            if ch == "#" { count += 1 } else { break }
        }
        guard count > 0, count <= 6 else { return 0 }
        let after = line.dropFirst(count)
        return after.first == " " || after.isEmpty ? count : 0
    }

    static func isHeading(_ line: String, titled title: String) -> Bool {
        let level = headingLevel(line)
        guard level > 0 else { return false }
        let text = line.dropFirst(level).trimmingCharacters(in: .whitespaces)
        return text.caseInsensitiveCompare(title) == .orderedSame
    }
}
