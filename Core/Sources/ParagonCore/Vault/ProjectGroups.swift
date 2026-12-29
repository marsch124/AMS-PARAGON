import Foundation

/// The Projects list, grouped under what each project works towards — build 253, the shape
/// drawn in https://claude.ai/artifact/4ByhCcS4cA5kYYNH41b6ap.
///
/// **Why it exists.** His words: *"The project list is a bit boring … I need to get inspired by
/// the app so that I feel like using it."* The list was one flat run of identical rows: seven of
/// his nine projects had every task ticked and were still Active, so each showed a full bar and
/// "1 of 1" and looked finished. Core already knew the truth — `ProjectHealth.noNextAction`,
/// `ChainProject.hasNothingToDo` — and the list never asked for it.
///
/// It lives in Core, with tests, because it decides two things he reads: **which group a project
/// is in**, and **what its box says it needs**. Both follow the chain the rest of the app uses
/// (`goal(matching:)`, `aspirations()`, `NoteStatus`), so the Projects list, the Goals rooms and
/// the review cannot give three answers to "what is this for?".
///
/// Nothing here writes. Every fact is read from frontmatter and task lines that already exist,
/// and every one of them already has a control that writes it.

/// One project, with what its box says.
public struct ProjectLine: Identifiable, Equatable, Sendable {
    /// What the project needs, in the order the box says it.
    public enum Need: Equatable, Sendable {
        /// Something open to do: `Note.nextThing` — the task tagged `#next`, else the first open
        /// top-level task, else the first open subtask under a ticked task. The same rule
        /// `ChainProject` and the planner use.
        case next(TaskItem)
        /// It has tasks and every one is finished. Two true facts at once: the work is done, and
        /// the project is still open. The box says both.
        case allFinished(count: Int)
        /// Nothing is left to do, but not because it is finished: every open line is one he is
        /// waiting on somebody else for (build 279). `count` is how many such lines there are.
        /// Without this case, once a waiting line stops being "next", a project of nothing but
        /// waiting lines would read "All 3 finished" while it has three open lines.
        case waitingOnly(count: Int)
        /// Not one task yet. Said in words, never as an empty bar (build 141).
        case noTasks
    }

    public var note: Note
    /// Read through `NoteStatus`, never the raw string (build 165).
    public var status: NoteStatus
    public var need: Need
    /// The ONE count (`TaskCount`, build 424): top-level tasks; cancelled, repeating, someday
    /// and `#milestone` lines stay out. The same figures `Note.taskCount` gives.
    public var done: Int
    public var total: Int
    public var openCount: Int
    /// Open tasks whose day has passed, steps included: `ProjectLate.overdueTasks`, the ONE
    /// rule (build 424). The do-day or the task's deadline, as Today's **Overdue** and the
    /// review count — until 423 this counted the do-day only.
    public var overdueCount: Int
    /// The note holds at least one task line of any kind (build 424). False: "No tasks yet".
    public var hasTaskLines: Bool
    /// The goal the `goal:` line resolves to. Nil when there is no line, or it names nothing.
    public var goal: Note?
    /// The `goal:` line names something that cannot be found. Drawn dashed: not connected.
    public var goalIsMissing: Bool
    /// Tasks finished in each of the last eight weeks, and when the last one was (build 255).
    public var weekly: WeeklyFinished
    /// The project's own `due:` date.
    public var deadline: DateOnly?
    public var deadlinePassed: Bool
    /// The deadline is later than the target date of the goal it is meant to deliver — the
    /// review's own `dueAfterGoal`.
    public var dueAfterGoal: Bool
    /// The day it ended, from its `ended:` line (build 262). Nil while it is still running —
    /// a line left behind on a project that was set active again by hand is not a fact about
    /// it — and nil for a project that ended before build 262 and so has no day. A day is
    /// read, never guessed (build 269).
    public var ended: DateOnly?
    /// Build 424: how many days no task was finished, when that makes it stalled (`Stalled`).
    /// Nil for a project that is not stalled, on hold, over, or only waiting.
    public var stalledDays: Int?

    public var id: String { note.relativePath }

    /// Build 424: a date has passed on a running project — its own deadline, or an open task's
    /// date. The one meaning of "late" for a project: its row's late colour, and first on Today.
    public var isLate: Bool { isRunning && (deadlinePassed || overdueCount > 0) }

    /// Running: active, not archived (`Note.isRunningProject`, the one meaning of the word).
    public var isRunning: Bool { status == .active && !note.isArchived }

    /// What a row says where the next task would stand, when there is none (build 424, ONE
    /// wording for Today, the List, the Cards and By goal): **"No tasks yet"** only when the
    /// note has no task line at all; **"No next action"** otherwise — a project whose only lines
    /// are for someday, repeat, are steps or milestones does have tasks.
    public var noNextText: String { hasTaskLines ? Self.noNextActionText : Self.noTasksYetText }
    public static let noNextActionText = "No next action"
    public static let noTasksYetText = "No tasks yet"

    /// Days to the deadline, counted from `today` as it was handed in; negative once it has passed.
    public var daysLeft: Int?

    /// The task to do next, when there is one.
    public var nextTask: TaskItem? {
        guard case .next(let task) = need else { return nil }
        return task
    }

    /// Its title as the box shows it, with `#next` left out: the box shows the task *because*
    /// of that tag, so the word says nothing there — the widget's rule (build 174). His own
    /// tags stay, because those carry information.
    public var nextTitle: String? {
        nextTask.map { WidgetSnapshot.widgetTitle($0.title) }
    }

    init(note: Note, index: NoteIndex, today: DateOnly, stalledAfter: Int = Stalled.days) {
        self.note = note
        self.status = note.noteStatus
        // Parsed once: `Note.tasks` reads the whole body every time it is asked.
        let tasks = note.tasks
        let count = TaskCount(tasks: tasks)
        done = count.done
        total = count.total
        openCount = count.open
        // `Note.nextThing`, the one rule the Goals screen and the planner use too (build 254).
        // Its last step is new: an open subtask under a ticked task is still work, and without
        // it the box said "All 3 finished" and "No next action" beside "1 overdue".
        // A waiting line is never the next thing (build 279), so a project whose only open lines
        // are waiting lines has none — and must not read as finished.
        let waitingCount = tasks.filter { $0.isWaiting }.count
        if let next = Note.nextThing(in: tasks) {
            need = .next(next)
        } else if waitingCount > 0 {
            need = .waitingOnly(count: waitingCount)
        } else if total > 0 {
            need = .allFinished(count: total)
        } else {
            need = .noTasks
        }
        if case .waitingOnly = need {
            stalledDays = nil
        } else {
            stalledDays = Stalled.days(of: note, tasks: tasks, today: today, after: stalledAfter)
        }
        daysLeft = note.dueDate.map { $0.days(since: today) }
        weekly = WeeklyFinished(tasks: tasks, today: today)
        overdueCount = ProjectLate.overdueTasks(in: tasks, on: today).count
        hasTaskLines = !tasks.isEmpty
        if let reference = note.goal {
            let found = index.goal(matching: reference)
            goal = found
            goalIsMissing = found == nil
        } else {
            goal = nil
            goalIsMissing = false
        }
        deadline = note.dueDate
        deadlinePassed = ProjectLate.deadlinePassed(note, on: today)
        if let due = note.dueDate, let target = goal?.targetDate {
            dueAfterGoal = due > target
        } else {
            dueAfterGoal = false
        }
        let standing = note.noteStatus
        ended = (standing.isEnded || standing == .archived) ? note.endedDate : nil
    }

    /// Something about it is late or cannot work: an overdue task, a passed deadline, or a
    /// deadline after its goal's target. The same three the review counts as wanting attention
    /// for a date. **Not** "no next action": that is true of most of his projects today, and a
    /// list painted orange for it would read as a telling-off (build 132's rule).
    /// **Build 424: a stalled project needs a look too** (his rule).
    public var needsALook: Bool {
        guard !status.isEnded, status != .onHold, status != .archived else { return false }
        return overdueCount > 0 || deadlinePassed || dueAfterGoal || stalledDays != nil
    }

    // MARK: Wording — in Core because it decides what he reads, and two screens may say it

    /// "Its one task is finished" or "All 15 finished".
    public static func finishedText(count: Int) -> String {
        count == 1 ? "Its one task is finished" : "All \(count) finished"
    }

    /// "Its one open task is waiting for someone" or "All 3 open tasks are waiting for others" —
    /// the line a project shows when nothing is left that he can do himself (build 279).
    public static func waitingText(count: Int) -> String {
        count == 1 ? "Its one open task is waiting for someone" : "All \(count) open tasks are waiting for others"
    }

    /// "5 of 8 finished".
    public static func progressText(done: Int, total: Int) -> String {
        "\(done) of \(total) finished"
    }

    /// "Deadline today", "Deadline in 11 days", "Deadline 12 days over". The plain words of
    /// `timeLeftText`, never "Due in 5 d" (invented shorthand).
    ///
    /// **Build 424: the ONE wording of a project's date**, on every screen that says it (Today,
    /// the four views of Projects, an area's page, the note list, the Map, the project's own
    /// page), always behind the pennant mark. `withDay` adds the day itself, only where the
    /// date is set: "Deadline in 11 days · 9 January".
    public static func deadlineText(_ deadline: DateOnly, today: DateOnly, withDay: Bool = false,
                                    calendar: Calendar = DateOnly.calendar) -> String {
        let words = "Deadline " + deadline.timeLeftText(from: today, calendar: calendar)
        return withDay ? words + " \u{00B7} " + DayWords.plain(deadline) : words
    }

    /// "1 overdue", "3 overdue".
    public static func overdueText(_ count: Int) -> String {
        "\(count) overdue"
    }
}

/// One group in the Projects list.
public struct ProjectGroup: Identifiable, Equatable, Sendable {
    public enum Heading: Equatable, Sendable {
        /// The aspiration its projects work towards, directly or through a goal with a date.
        case aspiration(Note)
        /// They serve a goal, but there is no aspiration above it, or the goal cannot be found.
        case notLinked
        /// No `goal:` line at all. The review's own words for them (build 140).
        case noGoal
        /// Over: done, missed or dropped — one group each, never one for all three (build
        /// 165) — or, rarely, archived while still in the Projects folder.
        case ended(NoteStatus)
    }

    public var heading: Heading
    /// In the order they were handed in, which is his own hand order. In Done, Missed, Dropped
    /// and Archived the newest ending comes first instead (build 269, `newestFirst`).
    public var lines: [ProjectLine]

    public var id: String {
        switch heading {
        case .aspiration(let note): return "aspiration:" + note.relativePath
        case .notLinked: return "notLinked"
        case .noGoal: return "noGoal"
        case .ended(let status): return "ended:" + status.rawValue
        }
    }

    /// The heading's words. Each is true of every project under it.
    public var title: String {
        switch heading {
        case .aspiration(let note): return note.title
        case .notLinked: return ProjectGroup.notLinkedTitle
        case .noGoal: return ProjectGroup.noGoalTitle
        case .ended(let status): return status.label
        }
    }

    public var isEnded: Bool {
        if case .ended = heading { return true }
        return false
    }

    /// How many of its projects want a look. Shown on the heading, so a folded group still says.
    public var needsALookCount: Int { lines.filter(\.needsALook).count }

    /// The whole list's weekly bars, for the band at its top (build 255).
    public static func weekly(of groups: [ProjectGroup]) -> WeeklyFinished {
        WeeklyFinished.combined(groups.flatMap(\.lines).map(\.weekly))
    }

    /// How many projects in the whole list want a look, for the same band.
    public static func needsALookCount(of groups: [ProjectGroup]) -> Int {
        groups.reduce(0) { $0 + $1.needsALookCount }
    }

    // MARK: Endings, newest first (build 269)

    /// How many of its projects ended in today's calendar year, 1 January to 31 December — a
    /// calendar year, as the weekly bars use calendar weeks (build 255). Only a written
    /// `ended:` day counts: a project that ended before build 262 has no day and is never
    /// guessed into this year.
    public func endedThisYear(today: DateOnly) -> Int {
        lines.filter { $0.ended?.year == today.year }.count
    }

    /// "4 this year". Nil for none: "0 this year" would read as an answer (build 141).
    public static func thisYearText(_ count: Int) -> String? {
        count > 0 ? "\(count) this year" : nil
    }

    /// What the heading says after its count: "4 this year" on **Done** alone, nil on every
    /// other heading. A count of missed or dropped projects would read as a telling-off — the
    /// lesson of build 199's "Nothing serves these yet" — so those two get the order and the
    /// day on each box, and no count.
    public func thisYearCaption(today: DateOnly) -> String? {
        guard case .ended(.done) = heading else { return nil }
        return ProjectGroup.thisYearText(endedThisYear(today: today))
    }

    /// An ended group's projects with the newest ending on top, then the ones with no day in
    /// the order they were handed in (his hand order). Two lists put together, and the dated
    /// ones in a **full** order — the later day first, on the same day the hand order — so the
    /// result never depends on whether `sort` keeps ties in place, which Swift does not promise
    /// (build 225).
    static func newestFirst(_ lines: [ProjectLine]) -> [ProjectLine] {
        var dated: [(day: DateOnly, place: Int)] = []
        var undated: [ProjectLine] = []
        for (place, line) in lines.enumerated() {
            if let day = line.ended {
                dated.append((day: day, place: place))
            } else {
                undated.append(line)
            }
        }
        dated.sort { $0.day != $1.day ? $0.day > $1.day : $0.place < $1.place }
        return dated.map { lines[$0.place] } + undated
    }

    public static let notLinkedTitle = "Not linked to an aspiration"
    public static let noGoalTitle = "Projects with no goal"
}

public extension NoteIndex {
    /// The aspiration a project works towards: its goal, when that goal is an aspiration, or
    /// the aspiration above its goal with a date. Nil when the chain stops before one.
    func aspiration(above project: Note) -> Note? {
        guard let reference = project.goal, let served = goal(matching: reference) else { return nil }
        if (served.horizon ?? .year) == .life { return served }
        guard let upper = served.goal,
              let top = goal(matching: upper),
              top.relativePath != served.relativePath,
              (top.horizon ?? .year) == .life else { return nil }
        return top
    }

    /// The Projects list in groups (build 253).
    ///
    /// - One group per aspiration that has a live project under it, in the order of the
    ///   **Aspirations** room (`aspirations()`, by title), so the two screens agree. An
    ///   aspiration that has itself ended but still has live projects under it comes after the
    ///   live ones, by title — the projects are still work and must not vanish (build 100).
    /// - **Not linked to an aspiration**, then **Projects with no goal**.
    /// - **Done**, **Missed**, **Dropped**, then **Archived** for the rare note whose status says
    ///   archived but which still sits in the Projects folder.
    ///
    /// Inside a live group the projects keep the order they were handed in, which is his own
    /// hand order. Inside Done, Missed, Dropped and Archived the newest ending is on top, and
    /// the projects with no `ended:` day sit at the bottom in his hand order (build 269):
    /// nothing is arranged by hand there, and what ended last is what he looks for. Groups
    /// with nothing in them are left out. Every project lands in exactly one group, so no list
    /// ever draws it twice (builds 71–74).
    func projectGroups(_ projects: [Note], today: DateOnly = .today(), stalledAfter: Int = Stalled.days) -> [ProjectGroup] {
        var underAspiration: [String: [ProjectLine]] = [:]
        var aspirationNotes: [String: Note] = [:]
        var notLinked: [ProjectLine] = []
        var noGoal: [ProjectLine] = []
        var ended: [NoteStatus: [ProjectLine]] = [:]
        for project in projects {
            let line = ProjectLine(note: project, index: self, today: today, stalledAfter: stalledAfter)
            if line.status.isEnded || line.status == .archived {
                ended[line.status, default: []].append(line)
            } else if project.goal == nil {
                noGoal.append(line)
            } else if let top = aspiration(above: project) {
                underAspiration[top.relativePath, default: []].append(line)
                aspirationNotes[top.relativePath] = top
            } else {
                notLinked.append(line)
            }
        }
        let live = aspirations()
        let livePaths = Set(live.map(\.relativePath))
        let others = aspirationNotes.values
            .filter { !livePaths.contains($0.relativePath) }
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        var groups: [ProjectGroup] = []
        for top in live + others {
            guard let lines = underAspiration[top.relativePath], !lines.isEmpty else { continue }
            groups.append(ProjectGroup(heading: .aspiration(top), lines: lines))
        }
        if !notLinked.isEmpty { groups.append(ProjectGroup(heading: .notLinked, lines: notLinked)) }
        if !noGoal.isEmpty { groups.append(ProjectGroup(heading: .noGoal, lines: noGoal)) }
        for status in NoteStatus.endings + [.archived] {
            if let lines = ended[status], !lines.isEmpty {
                groups.append(ProjectGroup(heading: .ended(status), lines: ProjectGroup.newestFirst(lines)))
            }
        }
        return groups
    }
}

/// His own order, inside a grouped list.
public enum ProjectOrder {
    /// A drag inside one group, mapped back onto the whole list of projects.
    ///
    /// **The group's projects keep the slots they already hold in `whole`.** Numbering one group
    /// on its own from 10 would collide with the next group's numbers, and every other place that
    /// lists projects in this order — the Inbox's **File it** column, the task's **Move to**
    /// menu — would come out interleaved. So the projects outside the group never move, and
    /// the ones inside it trade places among themselves.
    ///
    /// `source` and `destination` mean what SwiftUI's `onMove` means by them: offsets in
    /// `group`, with `destination` counted before anything is taken out.
    public static func moving(_ group: [Note], within whole: [Note], from source: IndexSet, to destination: Int) -> [Note] {
        let arranged = moved(group, from: source, to: destination)
        let members = Set(group.map(\.relativePath))
        var next = arranged.makeIterator()
        return whole.map { note in
            guard members.contains(note.relativePath) else { return note }
            return next.next() ?? note
        }
    }

    /// `Array.move(fromOffsets:toOffset:)`, which lives in SwiftUI and so not here.
    static func moved(_ items: [Note], from source: IndexSet, to destination: Int) -> [Note] {
        let picked = source.sorted().filter { items.indices.contains($0) }
        guard !picked.isEmpty else { return items }
        var rest = items
        let moving = picked.map { items[$0] }
        for index in picked.reversed() { rest.remove(at: index) }
        let before = picked.filter { $0 < destination }.count
        let at = max(0, min(rest.count, destination - before))
        rest.insert(contentsOf: moving, at: at)
        return rest
    }
}
