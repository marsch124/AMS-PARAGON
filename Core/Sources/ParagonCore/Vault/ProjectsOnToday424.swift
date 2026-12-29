import Foundation

// Build 424 — Projects on Today (release R5 of the plan "from idea to project").
//
// Four rules he reads on many screens, each in ONE place:
// `TaskCount` (every "X of Y" and "N open"), `Stalled` (the orange "Stalled 16 days"),
// `TodayProjects` (which projects Today lists, and in what order) and, in `SidebarCounts.swift`,
// `TodayTasks` (each task in one list of Today only).

/// **The ONE count** behind every "5 of 8" and every "3 open" in the app.
///
/// Counted: the tasks of a note that stand at the top level. Left out, from the first build
/// that has this rule, so no two builds ever disagree:
/// - a **subtask** (a step of a task, not a task of the project),
/// - a **cancelled** line (called off: neither done nor open),
/// - a **repeating** line, open or ticked (a task that comes back every week would make
///   "45 of 46" of a project with three real tasks),
/// - a line put aside with **`#someday`**,
/// - a **`#milestone`** line (a date to reach, not work to tick; its panel comes with a later build).
public struct TaskCount: Equatable, Sendable {
    public var done: Int
    public var total: Int
    public var open: Int { total - done }

    public init(done: Int = 0, total: Int = 0) {
        self.done = done
        self.total = total
    }

    public init(tasks: [TaskItem]) {
        var done = 0, total = 0
        for task in tasks where TaskCount.counts(task) {
            total += 1
            if task.status == .done { done += 1 }
        }
        self.init(done: done, total: total)
    }

    /// Whether this line is one of the counted tasks.
    public static func counts(_ task: TaskItem) -> Bool {
        !task.isSubtask && task.status != .cancelled && !task.repeats && !task.isSomeday && !task.isMilestone
    }

    /// "5 of 8".
    public var ofText: String { "\(done) of \(total)" }

    /// "3 open".
    public static func openText(_ open: Int) -> String { "\(open) open" }
}

public extension TaskItem {
    /// It comes back after it is ticked: a repeat this build reads, or one a newer build wrote.
    var repeats: Bool { repeatRule != nil || unreadRepeat != nil }

    /// A date to reach, tagged `#milestone` (build 421).
    var isMilestone: Bool { tags.contains { NoteIndex.normalized($0) == Milestones.tag } }
}

public extension Note {
    /// The ONE count of this note's tasks (`TaskCount`).
    var taskCount: TaskCount { TaskCount(tasks: tasks) }
}

/// **Stalled** (his rule, 28 December 2026): a running project in which **no task was finished
/// for 14 days**.
///
/// - Counted from the day the last task was ticked — any ticked line with a day, a step or a
///   repeating task too: ticking a step is work. A stamp in the future is not believed.
/// - Nothing was ever ticked: counted from the day the project was made (`created:`). No such
///   day either: never called stalled. A day is read, never guessed.
/// - Lines are ticked but none says when (ticked in another app, no `@done` day): never called
///   stalled, for the same reason.
/// - **Not** a project on hold (paused on purpose), not one that is over or archived, and not
///   one that only waits (every open line is in somebody else's hands).
///
/// It is a mark on the screen only. Nothing rings for it.
public enum Stalled {
    /// His number. The setting **Settings › Weekly review** may change it (3 to 90).
    public static let days = 14

    /// How many days nothing was finished, when that makes the project stalled; else nil.
    public static func days(of note: Note, tasks: [TaskItem]? = nil, today: DateOnly,
                            after limit: Int = Stalled.days,
                            calendar: Calendar = DateOnly.calendar) -> Int? {
        guard note.declaredKind == .project, !note.isArchived, note.noteStatus == .active else { return nil }
        let lines = tasks ?? note.tasks
        // Only waits: something is open, and nothing of it is his to do.
        let open = lines.filter { !$0.isDone }
        if !open.isEmpty, Note.nextThing(in: lines) == nil, open.contains(where: \.isWaiting) { return nil }
        var last: DateOnly?
        var tickedWithoutADay = false
        for task in lines where task.status == .done {
            guard let day = task.doneDay else { tickedWithoutADay = true; continue }
            guard day <= today else { continue }
            if last.map({ day > $0 }) ?? true { last = day }
        }
        // Ticked, and no tick says when (ticked in another app): the file cannot say how long
        // the project has been quiet, so it is not called stalled from its first day.
        if last == nil, tickedWithoutADay { return nil }
        guard let from = last ?? note.createdDate, from <= today else { return nil }
        let quiet = today.days(since: from, calendar: calendar)
        return quiet >= max(1, limit) ? quiet : nil
    }

    /// "Stalled 16 days".
    public static func text(days: Int) -> String {
        days == 1 ? "Stalled 1 day" : "Stalled \(days) days"
    }

    /// What a screen reader says, and the Mac's tooltip.
    public static func spoken(days: Int) -> String {
        "\(text(days: days)): no task was finished in this project for \(days) \(days == 1 ? "day" : "days")."
    }
}

/// **Projects on Today**: one row per running project, the ones that need him first.
public enum TodayProjects {
    /// The section's name, also the name its fold is remembered under.
    public static let title = "Projects"
    /// How many rows are drawn before **Show all N**.
    public static let shownFirst = 5

    /// A project is **running** when it is active: not on hold, not over, not archived. The one
    /// meaning of the word on Today, on the Projects page's rows and in its Board.
    public static func isRunning(_ line: ProjectLine) -> Bool {
        line.status == .active && !line.note.isArchived
    }

    /// The running projects in Today's order:
    /// 1. **late** first (`ProjectLine.isLate`: its deadline has passed, or a task's date has),
    /// 2. then **stalled**,
    /// 3. then the rest;
    /// inside each of the three the **fewest days left** to the deadline first, a project with
    /// no deadline after those with one, and equal ones in the order they were handed in (his
    /// own order). A full order, so it never depends on whether `sort` keeps ties in place.
    public static func ordered(_ lines: [ProjectLine]) -> [ProjectLine] {
        func rank(_ line: ProjectLine) -> Int {
            if line.isLate { return 0 }
            return line.stalledDays != nil ? 1 : 2
        }
        return lines.enumerated()
            .filter { isRunning($0.element) }
            .sorted { a, b in
                let ra = rank(a.element), rb = rank(b.element)
                if ra != rb { return ra < rb }
                switch (a.element.deadline, b.element.deadline) {
                case let (x?, y?) where x != y: return x < y
                case (_?, nil): return true
                case (nil, _?): return false
                default: return a.offset < b.offset
                }
            }
            .map(\.element)
    }

    /// The rows Today draws: the first five, or all of them after **Show all N**.
    public static func shown(_ ordered: [ProjectLine], showingAll: Bool) -> [ProjectLine] {
        showingAll ? ordered : Array(ordered.prefix(shownFirst))
    }

    /// "Show all 12", or nil when every project is already in sight.
    public static func showAllText(count: Int) -> String? {
        count > shownFirst ? "Show all \(count)" : nil
    }

    /// "Show the first 5", the way back.
    public static let showFewerText = "Show the first \(shownFirst)"

    /// The next task of each row that has one, as Today lists it.
    public static func nextTasks(of lines: [ProjectLine]) -> [TaskRef] {
        lines.compactMap { line in
            line.nextTask.map { TaskRef(notePath: line.note.relativePath, noteTitle: line.note.displayTitle, task: $0) }
        }
    }
}

public extension NoteIndex {
    /// Today's project rows, straight from the notes (the app reads the same lines from the
    /// Projects list it already keeps).
    func todayProjects(today: DateOnly = .today(), stalledAfter: Int = Stalled.days) -> [ProjectLine] {
        let projects = notes(kind: .project).sorted(by: Note.byArrangedOrder)
        return TodayProjects.ordered(projects.map {
            ProjectLine(note: $0, index: self, today: today, stalledAfter: stalledAfter)
        })
    }
}
