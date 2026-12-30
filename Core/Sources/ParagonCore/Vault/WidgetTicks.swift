import Foundation

/// A task ticked on a widget (build 317), waiting for the app to write it into its note.
///
/// **The widget never writes the vault.** The vault is a folder he picked, reached through a
/// security-scoped bookmark only the app can resolve, and often in iCloud Drive: a second
/// process writing a note there, with no knowledge of what the editor holds unsaved or what
/// iCloud is bringing in, is how a line is lost. So a tick on the widget is one line appended
/// to a small file in the shared App Group folder — the same shape as the share extension's
/// outbox — and **the app ticks the task itself, through `AppModel.toggle`, the path every
/// tick in the app takes**: at launch, when it comes to the front, and every ten seconds while
/// it is open. The widget draws the line ticked at once, from this file.
///
/// **A tick is tied to one task and to no other** (build 256's rule for the focus timer's
/// **Done**): its `^t` id when it has one, else its exact words and date. If that task is no
/// longer there and open — ticked in Reminders, reworded — the tick is dropped, and the app says
/// so unless the task is done already. It never lands on another task. A note that was renamed,
/// moved or archived since the press is found at its new place (`home`, audit finding 17).
public struct WidgetTick: Codable, Equatable, Sendable {
    /// `WidgetSnapshot.Item.id`: the line this tick was made on.
    public var key: String
    public var notePath: String
    /// The task's `^t` id, when it has one.
    public var taskID: String?
    /// The task's title exactly as the note has it (with `#next`, which the widget hides).
    public var title: String
    public var due: DateOnly?
    public var at: Date
    /// False when the tick was taken back on the widget before the app wrote it.
    public var ticked: Bool
    /// Since when the app has found this tick's note unreadable; nil while it can be read.
    public var unreadableSince: Date?
    /// Build 425: how many of this task were done in its note just before the app began to write
    /// this tick (`WidgetTickQueue.begin`). Nil for a tick the app has not begun.
    public var doneBefore: Int?

    public init(key: String, notePath: String, taskID: String?, title: String, due: DateOnly?,
                at: Date, ticked: Bool = true) {
        self.key = key
        self.notePath = notePath
        self.taskID = taskID
        self.title = title
        self.due = due
        self.at = at
        self.ticked = ticked
    }

    /// What the app does with a tick.
    public enum Outcome: Equatable, Sendable {
        /// Tick this task, as the note holds it now.
        case tick(TaskItem)
        /// The task is not there to tick any more: drop the tick.
        case gone
        /// Its note has not come from iCloud yet: keep the tick and try again later.
        case wait
    }

    /// The rule. `note` is the note at `notePath` as the app holds it now, or nil when it has
    /// none; `notesStillArriving` is true while any note is still coming from iCloud — a missing
    /// note is then not proof of anything (build 100's rule), and the tick waits.
    ///
    /// `noteBeingUpdated` (review of build 317): the note is here, but as an older copy while
    /// iCloud holds a newer one. The other device may have ticked the task there already, so
    /// nothing is written into the old copy; the tick waits for the new one.
    ///
    /// `noteUnreadable`: the note's file is here but cannot be read. That may pass, so the tick
    /// waits, but for a day at most from the first time it was seen (`markingUnreadable`); a
    /// file that stays broken would keep it waiting for ever without a word.
    ///
    /// `listStillComing` (build 425): iCloud is still telling this device which notes there are.
    /// A tick whose open task is here is made at once; a task that is not here may stand in a
    /// note not listed yet, so its tick waits instead of being dropped.
    public func outcome(in note: Note?, notesStillArriving: Bool, noteBeingUpdated: Bool = false,
                        noteUnreadable: Bool = false, listStillComing: Bool = false, now: Date = Date()) -> Outcome {
        if listStillComing {
            let found = outcome(in: note, notesStillArriving: true, noteBeingUpdated: noteBeingUpdated,
                                noteUnreadable: noteUnreadable, now: now)
            return found == .gone && !isDone(in: note) ? .wait : found
        }
        guard let note else {
            if noteUnreadable {
                guard let since = unreadableSince else { return .wait }
                return now.timeIntervalSince(since) > 86_400 ? .gone : .wait
            }
            return notesStillArriving ? .wait : .gone
        }
        if noteBeingUpdated { return .wait }
        let open = note.tasks.filter { !$0.isDone }
        if let id = taskID {
            if let byID = open.first(where: { $0.id == id }) { return .tick(byID) }
            // The task with that id is there and already done: another task with the same
            // words must not be ticked in its place.
            if note.tasks.contains(where: { $0.id == id }) { return .gone }
        }
        // Build 425: the app had begun this very tick and was closed. One more is done since, so
        // it is in the note. The mark in the note holds the minute of the press now, so its time
        // no longer tells this press from an earlier one in the same minute; the number does.
        if let doneBefore, doneCount(in: note) > doneBefore { return .gone }
        // Ticked after this press: this line was meant, by this very press (an app closed right
        // after the save finds its tick again) or by a later one. For a repeating task with no
        // id and no date, the next time looks just like the one that was ticked. The mark holds
        // whole minutes, so a time after the press proves it; anything else does not.
        if note.tasks.contains(where: { isMine($0) && $0.isDone && ($0.doneDate.map { $0 > at } ?? false) }) { return .gone }
        let same = open.filter { $0.title == title && $0.dueDate == due }
        // Two open tasks with the same words and date cannot be told apart: neither is ticked.
        return same.count == 1 ? .tick(same[0]) : .gone
    }

    /// This tick as it goes back to wait: with the moment its note was first found unreadable,
    /// or without one when it waits for another reason.
    public func markingUnreadable(_ unreadable: Bool, now: Date = Date()) -> WidgetTick {
        var copy = self
        copy.unreadableSince = unreadable ? unreadableSince ?? now : nil
        return copy
    }

    private func isMine(_ task: TaskItem) -> Bool {
        if let taskID, task.id == taskID { return true }
        return task.title == title && task.dueDate == due
    }

    /// The note this tick's task is in now. `here` is the note at the path the press was made
    /// with; the task's id leads to it when it stands somewhere else since, and without one the
    /// note that remembers the old path (`NoteIndex.note(nowAt:)`).
    public func home(here: Note?, in index: NoteIndex) -> Note? {
        if let id = taskID {
            func holds(_ note: Note) -> Bool { note.tasks.contains { $0.id == id } }
            if let here, holds(here) { return here }
            let holders = index.notes.filter(holds)
            if holders.count == 1 { return holders[0] }
        }
        return here ?? index.note(nowAt: notePath)
    }

    /// Whether ticking put this tick into its note: one more of this task is done in `after`
    /// than in `before`. **Not** "the task is no longer open": a repeating task without an id or
    /// a date leaves a next time that looks just like it, and ticking that one too was finding
    /// 17 c. False means the save was refused.
    public func landed(before: Note, after: Note) -> Bool {
        doneCount(in: after) > doneCount(in: before)
    }

    /// How many of this tick's task are done in a note: the ones a repeat left behind too.
    public func doneCount(in note: Note) -> Int { note.tasks.filter { isMine($0) && $0.isDone }.count }

    /// Build 425: the moment written into the note: the press, not the moment the app found it.
    /// Never later than now, should the clock have been set back since.
    public func moment(now: Date = Date()) -> Date { min(at, now) }

    /// True when a tick that found nothing open is no loss: the task is done already.
    public func isDone(in note: Note?) -> Bool {
        note?.tasks.contains { isMine($0) && $0.isDone } ?? false
    }

    /// What is said, once, about the ticks that could not be made.
    public static func notMadeMessage(_ titles: [String]) -> String? {
        guard let first = titles.first else { return nil }
        if titles.count == 1 {
            return "\u{201C}\(first)\u{201D} was ticked on the widget, but PARAGON could not find that open task for certain. Please tick it here."
        }
        let names = titles.prefix(3).map { "\u{201C}\($0)\u{201D}" }.joined(separator: ", ")
        let more = titles.count > 3 ? " and \(titles.count - 3) more" : ""
        return "\(titles.count) tasks were ticked on the widget, but PARAGON could not find them open for certain: \(names)\(more). Please tick them here."
    }
}

/// The file the ticks wait in: one JSON line per press, appended, never rewritten in place.
public struct WidgetTickQueue: Sendable {
    public static let fileName = "widget-ticks.jsonl"

    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public init(container: URL) {
        self.fileURL = container.appendingPathComponent(Self.fileName)
    }

    private static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    /// Adds one press. `O_APPEND`, so a line lands whole at the end even when the widget and
    /// the app write at the same moment (the capture outbox's way).
    public func append(_ tick: WidgetTick) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(),
                                                withIntermediateDirectories: true)
        try Self.add(tick, to: fileURL)
    }

    /// One line at the end of a file, in one write. Build 425: when the file ends in the middle
    /// of a line (a writer was stopped, the disk was full) a line break goes first, so this
    /// press is not glued onto that half and lost with it (the capture outbox's way).
    private static func add(_ tick: WidgetTick, to url: URL) throws {
        var line = Data()
        if CaptureOutbox.endsInsideALine(url) { line.append(0x0A) }
        line.append(try encoder.encode(tick))
        line.append(0x0A)
        let fd = open(url.path, O_WRONLY | O_APPEND | O_CREAT, 0o644)
        guard fd >= 0 else { throw CocoaError(.fileWriteUnknown) }
        let handle = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        defer { try? handle.close() }
        try handle.write(contentsOf: line)
    }

    /// The ticks that are waiting, oldest first. Nothing is changed.
    ///
    /// Build 425: also the ones the app has taken and not finished. An app closed in the middle
    /// left them in their own file, and the widget drew those lines open again.
    public func pending() -> [WidgetTick] {
        var ticks: [WidgetTick] = []
        for file in takenFiles() + [fileURL] {
            if let data = try? Data(contentsOf: file) { ticks += Self.lines(in: data) }
        }
        return Self.settle(Self.inOrder(ticks))
    }

    /// The files a run took and has not finished, whatever their age.
    private func takenFiles() -> [URL] {
        let folder = fileURL.deletingLastPathComponent()
        return ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [])
            .filter { Self.isTakenFile($0) }.sorted().map { folder.appendingPathComponent($0) }
    }

    /// By the moment of the press. Of two lines about one press, the one that knows the app had
    /// begun it (`doneBefore`) comes last, and so counts.
    private static func inOrder(_ ticks: [WidgetTick]) -> [WidgetTick] {
        ticks.enumerated().sorted { a, b in
            if a.element.at != b.element.at { return a.element.at < b.element.at }
            let begun = (a.element.doneBefore != nil, b.element.doneBefore != nil)
            if begun.0 != begun.1 { return begun.1 }
            return a.offset < b.offset
        }.map(\.element)
    }

    /// Takes the waiting ticks and empties the file. The file is renamed first, so a press
    /// made meanwhile lands in a fresh file and is not lost.
    public func drain() -> [WidgetTick] {
        let taken = fileURL.deletingLastPathComponent()
            .appendingPathComponent("widget-ticks.\(UUID().uuidString).jsonl")
        // Asked first: this runs every ten seconds, and nearly always there is no file.
        guard FileManager.default.fileExists(atPath: fileURL.path),
              (try? FileManager.default.moveItem(at: fileURL, to: taken)) != nil else { return [] }
        defer { try? FileManager.default.removeItem(at: taken) }
        guard let data = try? Data(contentsOf: taken) else { return [] }
        return Self.settle(Self.lines(in: data))
    }

    /// Puts ticks back: the ones whose note has not arrived yet.
    public func requeue(_ ticks: [WidgetTick]) {
        for tick in ticks { try? append(tick) }
    }

    /// Build 414: hands the waiting ticks to `apply` and **keeps them on disk until it is
    /// done**, the way the capture outbox has done since build 318.
    ///
    /// `drain()` empties the file before a single tick is written into its note, so an app
    /// that was closed in that moment lost every tick it had taken. Here the taken lines stay
    /// in their own file (`widget-ticks.<id>.jsonl`) until `apply` has returned and the ticks
    /// it hands back — the ones that must wait — are in the queue again. A file like that left
    /// by a run that was stopped is picked up first by the next run. A tick applied twice does
    /// no harm: it only ever lands on its own task while that task is open
    /// (`WidgetTick.outcome`).
    ///
    /// `apply` is not called when nothing waits. A tick that can neither be applied nor put
    /// back stays in its taken file for the next run.
    public func drain(applying apply: ([WidgetTick]) -> [WidgetTick]) {
        let taken = take()
        guard !taken.ticks.isEmpty else { return finish(taken, waiting: []) }
        finish(taken, waiting: apply(taken.ticks))
    }

    /// Ticks taken out of the queue and still on disk, in `files`, until `finish`.
    public struct Taken: Sendable {
        public let ticks: [WidgetTick]
        let files: [URL]
        /// Where `begin` writes. Removed last of all.
        let begun: URL
    }

    /// Build 425: **called just before a tick is written into its note.** Leaves on disk how many
    /// of its task are done now, so an app closed between that save and `finish` finds the tick
    /// again and sees that it is in the note already. False when it could not be written; the
    /// tick must then wait.
    public func begin(_ tick: WidgetTick, in note: Note, of taken: Taken) -> Bool {
        var copy = tick
        copy.doneBefore = tick.doneCount(in: note)
        return (try? Self.add(copy, to: taken.begun)) != nil
    }

    /// The first half of `drain(applying:)`, for a caller that cannot hand its work over as a
    /// closure (the app's is bound to the main actor): the waiting ticks, with the files they
    /// stay in. **Always followed by `finish`**, also when there are none.
    public func take() -> Taken {
        let fm = FileManager.default
        let folder = fileURL.deletingLastPathComponent()
        // A file left by a run that was stopped comes first, **whatever its age** (audit
        // finding 17 b): a tick is something he did, and it only ever lands on its own task
        // while that is open. Until then one older than a day was thrown away without a word.
        var batches = takenFiles()
        if fm.fileExists(atPath: fileURL.path) {
            let taken = folder.appendingPathComponent("widget-ticks.\(UUID().uuidString).jsonl")
            if (try? fm.moveItem(at: fileURL, to: taken)) != nil { batches.append(taken) }
        }
        var ticks: [WidgetTick] = []
        for batch in batches {
            if let data = try? Data(contentsOf: batch) { ticks += Self.lines(in: data) }
        }
        // By the moment of the press, whatever file it came from: `settle` lets the last
        // press on a line count, and the files' names say nothing about time.
        // The notes of `begin` go last in the list: `finish` removes the files in this order, and
        // a press without its note could be written twice.
        let notes = batches.filter { $0.lastPathComponent.hasPrefix(Self.begunPrefix) }
        return Taken(ticks: Self.settle(Self.inOrder(ticks)), files: batches.filter { !notes.contains($0) } + notes,
                     begun: folder.appendingPathComponent("\(Self.begunPrefix)\(UUID().uuidString).jsonl"))
    }

    /// The second half: `waiting` goes back into the queue, and only then are the taken files
    /// removed. A tick that cannot be put back leaves them standing for the next run.
    public func finish(_ taken: Taken, waiting: [WidgetTick]) {
        var stuck = false
        for tick in waiting where (try? append(tick)) == nil { stuck = true }
        guard !stuck else { return }
        for file in taken.files where FileManager.default.fileExists(atPath: file.path) {
            // Build 425: a file that will not go keeps the notes about its presses with it.
            guard (try? FileManager.default.removeItem(at: file)) != nil else { return }
        }
        try? FileManager.default.removeItem(at: taken.begun)
    }

    /// The name of a file `begin` writes. A taken file like the others, so the next run reads it.
    private static let begunPrefix = "widget-ticks.begun-"

    /// `widget-ticks.<id>.jsonl`: lines a run took out of the queue and has not finished.
    static func isTakenFile(_ name: String) -> Bool {
        name.hasPrefix("widget-ticks.") && name.hasSuffix(".jsonl") && name != fileName
    }

    private static func lines(in data: Data) -> [WidgetTick] {
        data.split(separator: 0x0A).compactMap { try? decoder.decode(WidgetTick.self, from: $0) }
    }

    /// **The last press on a line is the one that counts.** A tick taken back leaves nothing
    /// waiting; a tick, taken back, and made again is one tick. Lines the file cannot decode
    /// are skipped. Oldest first.
    static func settle(_ presses: [WidgetTick]) -> [WidgetTick] {
        var last: [String: WidgetTick] = [:]
        for press in presses { last[press.key + "\u{1F}" + press.title] = press }
        return last.values.filter(\.ticked).sorted { ($0.at, $0.key) < ($1.at, $1.key) }
    }
}

public extension WidgetSnapshot.Item {
    /// The press on this line, or nil for a line written by a build that could not tick
    /// (it carries no note path, and the widget then draws no tick circle).
    func tick(at date: Date, ticked: Bool = true) -> WidgetTick? {
        guard let notePath else { return nil }
        return WidgetTick(key: id, notePath: notePath, taskID: taskID, title: rawTitle ?? title,
                          due: due, at: date, ticked: ticked)
    }
}

public extension WidgetSnapshot {
    /// The lines the widget draws ticked: those with a waiting tick made on the same line with
    /// the same words. (A line's id is its place in its note, and places move.)
    func tickedIDs(_ ticks: [WidgetTick]) -> Set<String> {
        var result = Set<String>()
        for item in items where ticks.contains(where: { $0.key == item.id && $0.title == (item.rawTitle ?? item.title) }) {
            result.insert(item.id)
        }
        return result
    }

    /// The summary as it will be once the app has written the waiting ticks: those lines gone
    /// and the numbers lower. The Lock Screen widgets draw this, so a task ticked on the Home
    /// Screen is not still counted beside the clock.
    func settled(_ ticks: [WidgetTick]) -> WidgetSnapshot {
        let ticked = tickedIDs(ticks)
        guard !ticked.isEmpty else { return self }
        var copy = self
        for item in items where ticked.contains(item.id) {
            if item.isOverdue {
                copy.overdue = max(0, copy.overdue - 1)
            } else if item.countsToday ?? (item.due == day) {
                copy.dueToday = max(0, copy.dueToday - 1)
            }
        }
        copy.items = items.filter { !ticked.contains($0.id) }
        return copy
    }
}

/// Audit 49: a press on a widget's tick circle that could not be written down. The widget says
/// so for two minutes; until then the circle stayed empty and nothing said why. Kept in the
/// widget's own settings, since the shared folder is what may be out of reach.
public enum WidgetPressTrouble {
    static let key = "widget.pressNotSavedAt"
    public static let lasts: TimeInterval = 120
    public static let words = "Not ticked. Open PARAGON to tick it."

    public static func note(at date: Date = Date(), in defaults: UserDefaults = .standard) {
        defaults.set(date.timeIntervalSince1970, forKey: key)
    }

    public static func clear(in defaults: UserDefaults = .standard) { defaults.removeObject(forKey: key) }

    /// When the words go away again, or nil when there is nothing to say.
    public static func shownUntil(at date: Date = Date(), in defaults: UserDefaults = .standard) -> Date? {
        let noted = defaults.double(forKey: key)
        guard noted > 0 else { return nil }
        let end = Date(timeIntervalSince1970: noted).addingTimeInterval(lasts)
        return end > date && noted <= date.timeIntervalSince1970 ? end : nil
    }
}

// MARK: - The Lock Screen's words

/// What the three Lock Screen widgets say (build 317). Decided here and tested, so the widget
/// only draws. `nil` stands for "no file": the app has not been opened on this iPhone.
public enum LockGlance {
    /// Said when there is no file, or the file is from another day: a number from yesterday
    /// beside today's clock would be an old answer shown as a new one (build 100).
    public static let openText = "Open PARAGON"

    private static func fresh(_ snapshot: WidgetSnapshot?, on today: DateOnly) -> WidgetSnapshot? {
        guard let snapshot, !snapshot.isStale(on: today) else { return nil }
        return snapshot
    }

    /// The number in the round widget: everything open that is due today or earlier. Nil when
    /// there is nothing to count from.
    public static func count(_ snapshot: WidgetSnapshot?, on today: DateOnly) -> Int? {
        fresh(snapshot, on: today).map { $0.dueToday + $0.overdue }
    }

    /// The line above the clock: "3 due today", "3 due today, 1 overdue", "2 overdue",
    /// "Nothing due today".
    public static func inline(_ snapshot: WidgetSnapshot?, on today: DateOnly) -> String {
        guard let s = fresh(snapshot, on: today) else { return openText }
        switch (s.dueToday, s.overdue) {
        case (0, 0): return "Nothing due today"
        case (let due, 0): return "\(due) due today"
        case (0, let over): return "\(over) overdue"
        case (let due, let over): return "\(due) due today, \(over) overdue"
        }
    }

    /// The heading of the wide widget. The same as the line above the clock, but with both
    /// numbers it says "3 due, 1 overdue": the wide widget is about 16 letters wide, and
    /// "3 due today, 1 overdue" was cut to "3 due today, 1 ove…" (designer, build 317).
    public static func heading(_ snapshot: WidgetSnapshot?, on today: DateOnly) -> String {
        guard let s = fresh(snapshot, on: today), s.dueToday > 0, s.overdue > 0 else {
            return inline(snapshot, on: today)
        }
        return "\(s.dueToday) due, \(s.overdue) overdue"
    }

    /// The lines of the wide widget: the next two actions, in the order of **Today's actions**.
    /// Empty when nothing is due and nothing is next.
    public static func lines(_ snapshot: WidgetSnapshot?, on today: DateOnly, limit: Int = 2) -> [String] {
        guard let s = fresh(snapshot, on: today) else { return [] }
        return s.items.prefix(limit).map(\.title)
    }

    /// What the wide widget says in place of lines.
    public static func emptyText(_ snapshot: WidgetSnapshot?, on today: DateOnly) -> String {
        fresh(snapshot, on: today) == nil ? openText : "Nothing due, nothing waiting"
    }
}

/// How many lines the **Today's actions** widget draws, and how tall each is (build 317).
///
/// The medium size holds the heading, the foot and about 85 points between them: four lines of
/// one row each, or two lines with what they serve under them. Before, it drew up to four
/// two-row lines, which was more than its height, and the heading and the foot were cut off.
public enum WidgetRows {
    public enum Size: Sendable { case small, medium, large }

    public struct Plan: Equatable, Sendable {
        /// How many of the actions are drawn.
        public var rows: Int
        /// Whether each line has its second row: the goal or area it serves.
        public var showsServes: Bool
        /// How many actions are left out ("and 2 more").
        public var more: Int
    }

    public static func plan(size: Size, count: Int) -> Plan {
        let count = max(0, count)
        switch size {
        case .small:
            let rows = min(count, 3)
            return Plan(rows: rows, showsServes: false, more: count - rows)
        case .medium:
            if count <= 2 { return Plan(rows: count, showsServes: true, more: 0) }
            let rows = min(count, 4)
            return Plan(rows: rows, showsServes: false, more: count - rows)
        case .large:
            let rows = min(count, 7)
            return Plan(rows: rows, showsServes: true, more: count - rows)
        }
    }
}
