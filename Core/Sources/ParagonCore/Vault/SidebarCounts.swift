import Foundation

/// The sidebar's numbers that come from reading every note, worked out **once per change of
/// the notes** and never while a row is drawn (hardening 07, the same rule as build 253's
/// `projectGroups`). Each used to be asked in the sidebar's body, per row, on every change the
/// model publishes; on 5,000 notes that was seconds per redraw.
///
/// Four of them compare against today, so the value carries the `day` it was counted for and
/// whoever keeps it works it out again once the date has moved (build 254's rule: a cache
/// built from today has to know which today).
public struct SidebarCounts: Equatable, Sendable {
    public var day: DateOnly
    /// Open tasks due today or earlier, archived notes left out: `openTasks(dueOnOrBefore: day)`.
    public var dueByToday = 0
    /// What Today shows for today: `dueByToday` and the rest of today's own note, each task once
    /// (`TodayTasks.count`).
    public var today = 0
    /// Every open task outside the archive: `openTasks(includeArchived: false)`.
    public var openTasks = 0
    /// Tasks ticked on `day`: `tasksCompleted(on: day)`.
    public var doneToday = 0
    /// `allTags.count`.
    public var tags = 0
    /// `review(config:).projectsNeedingAttention.count`.
    public var projectsNeedingAttention = 0
    public var aspirations = 0
    public var datedGoals = 0
    /// Projects that are live: running or on hold, so not ended and not archived (build 253).
    /// "Running" alone is `Note.isRunningProject` (build 424).
    public var liveProjects = 0
    /// Projects that are running (`Note.isRunningProject`, build 424): the ones Today's
    /// **Projects** lists. Every "N running" in the app says this number.
    public var runningProjects = 0
    public var notesByKind: [ParaKind: Int] = [:]

    public init(day: DateOnly = .today()) { self.day = day }
}

/// Today's task lists before he picks. **Every task stands in one of them only** (the once-only
/// rule): **Overdue** and **Due today** first, then **From today's note**, then **Important, no
/// date**. Overdue and Due today are always complete: every open task whose day has come is in
/// one of the two, whatever project it belongs to.
///
/// **A project's row on Today is not one of these lists** (build 424). It is the project's
/// summary and names the project's real next task, also when that task stands under Overdue or
/// Due today. So folding **Projects** away never hides a task that is due, the band's and the
/// headings' figures never depend on which rows are drawn, and "Move every overdue task" moves
/// every one.
///
/// **The number at Today** (`count`) counts every task for today once: Overdue, Due today and
/// From today's note. It is the same figure as `SidebarCounts.today`. Important ones without a
/// date, and a project's next task without a date, are suggestions and not in it.
public struct TodayTasks: Sendable {
    public let overdue: [TaskRef]
    public let dueToday: [TaskRef]
    public let fromTodayNote: [TaskRef]
    public let important: [TaskRef]

    public var count: Int { overdue.count + dueToday.count + fromTodayNote.count }

    /// The lines of today's note that no date puts in **Overdue** or **Due today**. One with a
    /// do-day later on is not for today.
    static func onlyFromItsNote(_ note: Note, today: DateOnly) -> [TaskItem] {
        guard !note.isArchived else { return [] }
        return note.openTasks.filter { task in
            task.dueDate == nil && !(task.pressingDay.map { $0 <= today } ?? false)
        }
    }

    public init(index: NoteIndex, today: DateOnly) {
        let dated = index.openTasks(dueOnOrBefore: today)
        // Build 325: by the earlier of do-day and deadline (`TaskItem.pressingDay`).
        overdue = dated.filter { $0.task.isOverdue(on: today) }
        dueToday = dated.filter { $0.task.isDue(on: today) }
        fromTodayNote = index.dailyNote(for: today).map { note in
            Self.onlyFromItsNote(note, today: today)
                .map { TaskRef(notePath: note.relativePath, noteTitle: "Today's note", task: $0) }
        } ?? []
        let shown = Set((dated + fromTodayNote).map(\.id))
        important = index.openTasks().filter {
            $0.task.dueDate == nil && $0.task.priority >= 2 && !shown.contains($0.id)
        }
    }

    /// Every task list of Today in the order it is drawn, for the once-only rule's test.
    public var allLists: [[TaskRef]] { [fromTodayNote, overdue, dueToday, important] }

    /// The section a task stands in, by its id: "Overdue", "Due today", "From today's note" or
    /// "Important, no date". A project's row uses it to say where its next task is listed.
    public var sectionByID: [String: String] {
        var out: [String: String] = [:]
        for (name, list) in [("From today's note", fromTodayNote), ("Overdue", overdue),
                             ("Due today", dueToday), ("Important, no date", important)] {
            for ref in list where out[ref.id] == nil { out[ref.id] = name }
        }
        return out
    }

    /// **While picking**: the next tasks of the project rows that no list holds, in the rows'
    /// order. Only these get **Pick** in a project's row; a next task that stands under Overdue
    /// or Due today is picked there, once.
    public func nextTasksOnlyInRows(of projects: [ProjectLine]) -> [TaskRef] {
        let listed = Set(allLists.flatMap { $0 }.map(\.id))
        return TodayProjects.nextTasks(of: projects).filter { !listed.contains($0.id) }
    }
}

public extension NoteIndex {
    /// One pass over the notes; each note's tasks are read once (`Note.tasks` keeps them).
    /// Every number is the count of the list its screen draws — `SidebarCountsTests` pins each
    /// against that list, so a rule changed there cannot leave the sidebar behind unnoticed.
    func sidebarCounts(today: DateOnly = .today(), config: VaultConfig, calendar: Calendar = DateOnly.calendar) -> SidebarCounts {
        var counts = SidebarCounts(day: today)
        var tags = Set<String>()
        for note in notes {
            counts.notesByKind[note.kind, default: 0] += 1
            note.tags.forEach { tags.insert($0) }
            let archived = note.isArchived
            for task in note.tasks {
                task.tags.forEach { tags.insert($0) }
                if task.doneDay == today { counts.doneToday += 1 }
                if !archived, !task.isDone {
                    counts.openTasks += 1
                    // `pressingDay`, as in `openTasks(dueOnOrBefore:)`: a deadline counts too.
                    if let due = task.pressingDay, due <= today { counts.dueByToday += 1 }
                }
            }
            switch note.kind {
            case .project where !archived && !note.isEnded:
                counts.liveProjects += 1
                if note.isRunningProject { counts.runningProjects += 1 }
                if health(of: note, today: today, config: config, calendar: calendar).needsAttention {
                    counts.projectsNeedingAttention += 1
                }
            case .goal where !archived && !note.isEnded:
                if (note.horizon ?? .year) == .life { counts.aspirations += 1 } else { counts.datedGoals += 1 }
            default: break
            }
        }
        counts.tags = tags.count
        let ownNote = dailyNote(for: today).map { TodayTasks.onlyFromItsNote($0, today: today).count } ?? 0
        counts.today = counts.dueByToday + ownNote
        return counts
    }
}
