import Foundation

/// Build 429: **a Pomodoro from a task.** PARAGON opens AMS PomoTimer with a task; when he keeps
/// the session there, PomoTimer writes one line into `worked/pomotimer.jsonl` in PARAGON's app
/// group, and PARAGON writes that time under `## Worked` like its own clock's.
///
/// The names in the link and the line are agreed between the apps (the plan "from idea to
/// project", section 7): change them there first. The file is PomoTimer's own; PARAGON only
/// reads it, and remembers which lines it has taken in a file beside it.
public enum Pomodoro {
    public static let scheme = "amspomotimer"
    /// The words PomoTimer's ability file must say before PARAGON offers the button.
    public static func canStart(_ abilities: Abilities?) -> Bool {
        abilities.map { $0.can("taskStart") && $0.can("report") } ?? false
    }

    /// The words a task goes by in PomoTimer: without `#next` and `#milestone`.
    public static func words(of task: TaskItem) -> String {
        let clean = WidgetSnapshot.widgetTitle(task.title)
        return clean.isEmpty ? task.title : clean
    }

    /// `amspomotimer://start?task=…&taskID=…&project=…&title=…`. `home`: the project, area or
    /// goal the task lives in; only a project has an id. No template: PomoTimer takes the last one.
    public static func link(for task: TaskItem, home: Note?, projectID: String?) -> URL? {
        var fields = [("task", String(words(of: task).prefix(300)))]
        if let mark = task.id { fields.append(("taskID", mark)) }
        if let home, [.project, .area, .goal].contains(home.declaredKind) {
            if let id = ProjectID.cleaned(projectID) { fields.append(("project", id)) }
            fields.append(("title", String(home.displayTitle.prefix(300))))
        }
        // Letters and digits only stay as they are: `&`, `+`, `#` and `=` in his words must not
        // end a field.
        let plain = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
        let query = fields.map { "\($0.0)=\($0.1.addingPercentEncoding(withAllowedCharacters: plain) ?? "")" }
        return URL(string: "\(scheme)://start?" + query.joined(separator: "&"))
    }
}

/// One kept session, as PomoTimer wrote it.
public struct PomodoroLine: Decodable, Equatable, Sendable {
    /// The session's id: a line with a key that was taken once is never taken again.
    public var key: String
    public var project: String?
    public var projectTitle: String?
    public var task: String?
    public var taskID: String?
    public var end: Date
    public var focusMinutes: Int
    /// The real stretches of focus (`"runs":[{"start":"…","end":"…"}]`), when PomoTimer sends
    /// them; 0.3 does not. Empty when it does not, or when they do not fit the rest of the line.
    public var realRuns: [FocusSession.Run] = []

    private enum Keys: String, CodingKey { case key, project, projectTitle, task, taskID, end, focusMinutes, runs }
    private struct Said: Decodable { var start: String; var end: String }

    /// Throws for a line that is no kept session: no key, no end, under a minute or over a day.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Keys.self)
        key = try c.decode(String.self, forKey: .key)
        focusMinutes = try c.decode(Int.self, forKey: .focusMinutes)
        guard !key.isEmpty, (1...1440).contains(focusMinutes),
              let date = try? Date(try c.decode(String.self, forKey: .end), strategy: .iso8601) else {
            throw DecodingError.dataCorrupted(.init(codingPath: c.codingPath, debugDescription: "not a kept session"))
        }
        end = date
        project = ProjectID.cleaned(try? c.decode(String.self, forKey: .project))
        func said(_ k: Keys) -> String? {
            let text = (try? c.decode(String.self, forKey: k))?.components(separatedBy: .newlines)
                .joined(separator: " ").trimmingCharacters(in: .whitespaces)
            return text?.isEmpty == false ? text : nil
        }
        projectTitle = said(.projectTitle)
        task = said(.task)
        taskID = said(.taskID)
        let runs = ((try? c.decode([Said].self, forKey: .runs)) ?? []).compactMap { said -> FocusSession.Run? in
            guard let from = try? Date(said.start, strategy: .iso8601), let to = try? Date(said.end, strategy: .iso8601),
                  from < to, to <= date.addingTimeInterval(60) else { return nil }
            return FocusSession.Run(start: from, end: to)
        }.sorted { $0.start < $1.start }
        let total = runs.reduce(0) { $0 + $1.end.timeIntervalSince($1.start) } / 60
        let apart = zip(runs, runs.dropFirst()).allSatisfy { $0.end <= $1.start }
        if apart, abs(total - Double(focusMinutes)) <= Double(1 + runs.count) { realRuns = runs }
    }

    /// The lines of a file, a session once. What cannot be read is passed over: the file is
    /// PomoTimer's, and nothing in it is ever changed here.
    public static func lines(in data: Data) -> [PomodoroLine] {
        var seen = Set<String>()
        return data.split(separator: 0x0A).compactMap { try? JSONDecoder().decode(PomodoroLine.self, from: Data($0)) }
            .filter { seen.insert($0.key).inserted }
    }

    /// The stretches as they are written: the real ones, else the focus minutes ending when the
    /// session ended. Pauses and breaks are not in the minutes, so that start is worked out.
    public var runs: [FocusSession.Run] {
        realRuns.isEmpty ? [FocusSession.Run(start: end.addingTimeInterval(-Double(focusMinutes) * 60), end: end)] : realRuns
    }

    /// True when `other` stretches lie over this session's.
    public func overlaps(_ other: [FocusSession.Run]) -> Bool {
        runs.contains { mine in other.contains { $0.start < mine.end && mine.start < $0.end } }
    }
}

/// The keys of the lines taken, with the day each was taken: `worked/paragon-taken.json` beside
/// PomoTimer's file, so it lives exactly as long as that file does (PARAGON removed and put back).
public struct PomodoroTaken: Codable, Equatable, Sendable {
    public var keys: [String: Date] = [:]
    /// PomoTimer drops lines older than 60 days; a key stays longer than any line can.
    static let keptFor: TimeInterval = 180 * 86_400

    public init() {}

    public mutating func take(_ key: String, now: Date, stillInFile: Set<String>) {
        keys[key] = now
        keys = keys.filter { stillInFile.contains($0.key) || now.timeIntervalSince($0.value) < Self.keptFor }
    }
}

/// The two files in the app group.
public struct PomodoroBox: Sendable {
    public static let folderName = "worked"
    public static let fileName = "pomotimer.jsonl"
    public static let takenName = "paragon-taken.json"
    let folder: URL

    public init(group: URL) { folder = group.appendingPathComponent(Self.folderName, isDirectory: true) }

    private func read(_ name: String) throws -> Data? {
        let file = folder.appendingPathComponent(name)
        guard FileManager.default.fileExists(atPath: file.path) else { return nil }
        return try Data(contentsOf: file)
    }

    /// The lines not taken yet, oldest first. Throws when a file is there and cannot be read
    /// (locked phone): then nothing is taken, or a line could be taken twice.
    public func waiting() throws -> [PomodoroLine] {
        guard let data = try read(Self.fileName) else { return [] }
        let taken = try taken()
        return PomodoroLine.lines(in: data).filter { taken.keys[$0.key] == nil }.sorted { $0.end < $1.end }
    }

    /// A damaged memory starts afresh: a line taken before is in the day's note, and what stands
    /// there is never written again (`WorkLog.uncovered`).
    func taken() throws -> PomodoroTaken {
        guard let data = try read(Self.takenName) else { return PomodoroTaken() }
        return (try? JSONDecoder().decode(PomodoroTaken.self, from: data)) ?? PomodoroTaken()
    }

    public func take(_ line: PomodoroLine, now: Date = Date()) throws {
        var taken = try taken()
        let there = Set(PomodoroLine.lines(in: try read(Self.fileName) ?? Data()).map(\.key))
        taken.take(line.key, now: now, stillInFile: there)
        try JSONEncoder().encode(taken).write(to: folder.appendingPathComponent(Self.takenName), options: .atomic)
    }
}

public extension NoteIndex {
    /// What a kept session is called in the day's note, and where its time counts. Nil while the
    /// project it names is not here yet: it may be on its way from another device, so the line
    /// waits up to a day (`handOverWait`).
    ///
    /// The project by its id; else the note that holds the task by its mark; else the project,
    /// area or goal of that name. The task's words are the ones it has now, when it is found.
    func home(of line: PomodoroLine, now: Date = Date(), arriving: Bool = false) -> (title: String, place: String?)? {
        let kinds: [ParaKind] = [.project, .area, .goal]
        let live = notes.filter { !$0.isConflictCopy }
        let holder = line.taskID.flatMap { mark in
            live.first { !$0.isArchived && $0.holdsTask(marked: mark) } ?? live.first { $0.holdsTask(marked: mark) }
        }
        var home = project(withID: line.project)
        if home == nil, let holder, kinds.contains(holder.declaredKind) { home = holder }
        if home == nil, let name = line.projectTitle {
            home = live.first { kinds.contains($0.declaredKind) && !$0.isArchived && ($0.displayTitle == name || $0.title == name) }
        }
        // Not for ever: one note that never comes must not hold the time back (`handOverCloudWait`).
        let age = now.timeIntervalSince(line.end)
        if home == nil, line.project != nil, age < Self.handOverWait || (arriving && age < Self.handOverCloudWait) { return nil }
        let found = line.taskID.flatMap { mark in (holder ?? home)?.tasks.first { $0.id == mark } }
            ?? home?.tasks.first { Pomodoro.words(of: $0) == line.task }
        let title = found?.planTitle ?? line.task ?? home?.displayTitle ?? line.projectTitle ?? "Pomodoro"
        return (title, home.flatMap(WorkLog.placeName(for:)))
    }
}

public extension WorkLog {
    /// `span` without the minutes that already stand in `written` for the same place, or for the
    /// same words when one of the two names no place (`alsoCalled`: the words the task had
    /// before): both clocks at once count once, and what only one of them measured is kept.
    static func uncovered(_ span: WorkedSpan, by written: [WorkedSpan], alsoCalled: String? = nil) -> [WorkedSpan] {
        let names = Set([span.title, alsoCalled].compactMap { $0?.lowercased() })
        let same = written.filter { other in
            if let place = span.place, let its = other.countedPlace { return its.lowercased() == place.lowercased() }
            return names.contains(other.title.lowercased())
        }.sorted { $0.start < $1.start }
        var left: [WorkedSpan] = []
        var at = span.start
        for other in same where other.end > at && other.start < span.end {
            if other.start > at { left.append(WorkedSpan(start: at, end: other.start, title: span.title, place: span.place)) }
            at = max(at, other.end)
        }
        if at < span.end { left.append(WorkedSpan(start: at, end: span.end, title: span.title, place: span.place)) }
        return left
    }
}

public extension Vault {
    /// Writes a kept session under `## Worked` of the day or days it ran on. Returns the minutes
    /// added: 0 when they all stood there already. Throws when a day's note cannot be written or
    /// a newer copy of it is coming; the line then waits, and trying again adds only what is missing.
    func writePomodoro(_ line: PomodoroLine, title: String, place: String?, calendar: Calendar = DateOnly.calendar) throws -> Int {
        let dated = WorkLog.spans(from: line.runs, title: title, place: place, calendar: calendar)
        for day in Set(dated.map(\.day)) { try stopWhileNewerCopyComes(dailyNotePath(for: day)) }
        var added = 0
        for part in dated {
            var note = try dailyNote(for: part.day, byItself: true)
            for attempt in 0..<2 {
                let fresh = WorkLog.uncovered(part.span, by: note.workedSpans, alsoCalled: line.task)
                guard !fresh.isEmpty else { break }
                do {
                    try save(note.addingWorkedSpans(fresh))
                    added += fresh.reduce(0) { $0 + $1.minutes }
                    break
                } catch VaultError.modifiedOnDisk where attempt == 0 {
                    note = try loadNote(relativePath: note.relativePath)
                }
            }
        }
        return added
    }
}
