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
    /// Projects still running: not ended, not archived (build 253).
    public var liveProjects = 0
    public var notesByKind: [ParaKind: Int] = [:]

    public init(day: DateOnly = .today()) { self.day = day }
}

/// Today's lists before he picks: every task stands in one of them only. The number at **Today**
/// counts the three that are for today; next actions and important ones without a date are
/// suggestions.
public struct TodayTasks: Sendable {
    public let overdue: [TaskRef]
    public let dueToday: [TaskRef]
    public let fromTodayNote: [TaskRef]
    public let important: [TaskRef]
    public let nextActions: [TaskRef]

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
        var shown = Set((dated + fromTodayNote).map(\.id))
        important = index.openTasks().filter {
            $0.task.dueDate == nil && $0.task.priority >= 2 && !shown.contains($0.id)
        }
        shown.formUnion(important.map(\.id))
        nextActions = index.nextActions().filter { !shown.contains($0.id) }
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
