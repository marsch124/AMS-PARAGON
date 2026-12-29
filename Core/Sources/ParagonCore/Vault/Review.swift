import Foundation

/// Health of one project or area, computed for the weekly review.
public struct ProjectHealth: Identifiable, Equatable, Sendable {
    public enum Flag: String, CaseIterable, Sendable {
        case noNextAction
        case overdueTasks
        case pastDue
        case dueAfterGoal
        case noGoal
        case stale
        /// Build 424: a project with no task finished for 14 days (`Stalled`). A project gets
        /// this in place of `stale`; an area keeps `stale`.
        case stalled
        case reviewDue
        case onHold

        public var label: String {
            switch self {
            case .noNextAction: return "No next action"
            case .overdueTasks: return "Overdue tasks"
            case .pastDue: return "Past its due date"
            case .dueAfterGoal: return "Due after its goal"
            case .noGoal: return "Not serving a goal"
            case .stale: return "No changes recently"
            // With the days, the row says `ProjectHealth.words(for:)`: "Stalled 16 days".
            case .stalled: return "Stalled"
            // The heading the Weekly review shows these notes under, word for word (build
            // REVIEW, his answer 3a): "Review due" and "Due for a look" were one thing.
            case .reviewDue: return "Due for a look"
            case .onHold: return "On hold"
            }
        }
    }

    public var note: Note
    public var openTaskCount: Int
    public var overdueTaskCount: Int
    public var completedLast7Days: Int
    public var daysSinceModified: Int?
    public var daysSinceReview: Int?
    /// Build 424: how many days no task was finished, when the project is stalled (`Stalled`).
    public var stalledDays: Int? = nil
    public var flags: [Flag]

    /// What a flag says on this row: its label, and for `stalled` the days too ("Stalled 16
    /// days"), the very words of the capsule on Today and in the Projects list.
    public func words(for flag: Flag) -> String {
        if flag == .stalled, let stalledDays { return Stalled.text(days: stalledDays) }
        return flag.label
    }

    public var id: String { note.relativePath }
    /// `onHold` and `noGoal` are deliberately not alarms. On hold is a decision already made,
    /// and "not serving a goal" is a question for the review — in a vault that predates the
    /// chain it would be true of nearly every project, and a review where everything is red
    /// says nothing. Both still show on the row; `ReviewReport.projectsWithoutGoal` counts
    /// the second so it can be asked once instead of once per project.
    public var needsAttention: Bool { flags.contains { $0 != .onHold && $0 != .noGoal } }
}

/// Health of one goal: what serves it and whether anything is moving.
public struct GoalHealth: Identifiable, Equatable, Sendable {
    public enum Flag: String, CaseIterable, Sendable {
        case nothingServing
        case noProjectYet
        case pastTarget
        case noRecentActivity
        case achieved

        public var label: String {
            switch self {
            case .nothingServing: return "No project or area serves this"
            case .noProjectYet: return "No project yet \u{2014} only an area serves this"
            case .pastTarget: return "Past its target date"
            case .noRecentActivity: return "Nothing moved in 30 days"
            // **"Done", not "Achieved"** (build 171). Build 165 settled the words the app
            // uses for an ending and this flag's label was missed, so the review alone said
            // a different word for the same state. The case keeps its name: it is read by
            // code, not by him, and renaming it would touch every call site for nothing.
            case .achieved: return "Done"
            }
        }
    }

    public var note: Note
    public var projects: [Note]
    public var areas: [Note]
    /// Dated goals that point at this (life) goal.
    public var subgoals: [Note]
    /// Projects that served this goal and are over. They are not in `projects`, which is the
    /// live work, but they are what the goal has already got done.
    /// Everything under the goal that is over, however it ended: done, missed or dropped
    /// (build 165). **Any kind** — an ended sub-goal is in here too, not in `subgoals`,
    /// which is the live work. Named `endedNotes` since 165 for exactly that reason: it held
    /// goals as well as projects and the old name hid it.
    public var endedNotes: [Note]
    /// How far the work under this goal has come.
    public var progress: GoalProgress
    public var openTaskCount: Int
    public var completedLast30Days: Int
    public var daysSinceActivity: Int?
    public var flags: [Flag]

    public var id: String { note.relativePath }
    public var needsAttention: Bool { !flags.isEmpty && flags != [.achieved] }
}

/// Everything the weekly review screen needs.
public struct ReviewReport: Equatable, Sendable {
    public var today: DateOnly
    public var inboxOpenTasks: Int
    public var projects: [ProjectHealth]
    public var areas: [ProjectHealth]
    public var goals: [GoalHealth]
    public var completedLast7Days: Int
    public var overdueTasks: [TaskRef]

    public var projectsNeedingAttention: [ProjectHealth] { projects.filter(\.needsAttention) }
    /// Projects with no `goal:` — the weekly review's "hobby or homeless?" question.
    public var projectsWithoutGoal: [ProjectHealth] { projects.filter { $0.flags.contains(.noGoal) } }
    public var goalsNeedingAttention: [GoalHealth] { goals.filter(\.needsAttention) }
}

public extension NoteIndex {
    /// Tasks completed on or after a date, judged by their `@done(...)` stamp.
    func tasksCompleted(since start: DateOnly) -> [TaskRef] {
        var refs: [TaskRef] = []
        for note in notes {
            for task in note.tasks where task.status == .done {
                guard let day = task.doneDay, day >= start else { continue }
                refs.append(TaskRef(notePath: note.relativePath, noteTitle: note.displayTitle, task: task))
            }
        }
        return refs
    }

    func health(of note: Note, today: DateOnly, config: VaultConfig, calendar: Calendar = DateOnly.calendar) -> ProjectHealth {
        let open = note.openTasks
        // Build 424: `ProjectLate`, the one rule the Projects rows and Today use too.
        let overdue = ProjectLate.overdueTasks(in: open, on: today)
        // Build 424: "N open" is the ONE count (`TaskCount`), on this row as everywhere.
        let openCount = note.taskCount.open
        // Build 424: a project is "stalled" by his rule; an area is still "not changed".
        let stalledDays = Stalled.days(of: note, today: today, after: config.staleProjectDays, calendar: calendar)
        // Today and the six days before it: seven days, not eight (review of 263).
        let weekAgo = today.adding(days: -6, calendar: calendar)
        let completed = note.tasks.filter { task in
            guard let day = task.doneDay else { return false }
            return day >= weekAgo
        }.count
        let daysSinceModified = note.contentChangedAt.map { today.days(since: DateOnly($0, calendar: calendar), calendar: calendar) }
        let daysSinceReview = note.reviewedDate.map { today.days(since: $0, calendar: calendar) }

        var flags: [ProjectHealth.Flag] = []
        if note.noteStatus.isOnHold {
            flags.append(.onHold)
        } else {
            if hasNoNextAction(note, open: open) { flags.append(.noNextAction) }
            if !overdue.isEmpty { flags.append(.overdueTasks) }
            if ProjectLate.deadlinePassed(note, on: today) { flags.append(.pastDue) }
            // A project is the only thing that has to serve a goal: an area is a standing
            // responsibility and is allowed to serve nothing. Allowed but flagged, so the
            // weekly review asks the question rather than the app refusing the note.
            if note.kind == .project, note.goal == nil { flags.append(.noGoal) }
            // A project cannot legitimately finish after the goal it is meant to deliver.
            if note.kind == .project,
               let due = note.dueDate,
               let served = note.goal.flatMap({ self.goal(matching: $0) }),
               let target = served.targetDate,
               due > target {
                flags.append(.dueAfterGoal)
            }
            if note.declaredKind == .project {
                if stalledDays != nil { flags.append(.stalled) }
            } else if let days = daysSinceModified, days >= config.staleProjectDays {
                flags.append(.stale)
            }
            // The note's own rhythm (review of build 270): an area gets a look every month,
            // not every week. Since build 172 this used the project rhythm for areas too, so an
            // area looked at 10 days ago carried the flag "Due for a look" while the review's
            // part of that name and the Looked at box on its page both said it was not due.
            let level: ReviewLevel = reviewLevel(of: note) ?? .project
            let every: Int = ReviewRhythm(config: config).days(for: level)
            if let days = daysSinceReview {
                if days >= every { flags.append(.reviewDue) }
            } else {
                flags.append(.reviewDue)
            }
        }
        return ProjectHealth(note: note, openTaskCount: openCount, overdueTaskCount: overdue.count,
                             completedLast7Days: completed, daysSinceModified: daysSinceModified,
                             daysSinceReview: daysSinceReview,
                             stalledDays: flags.contains(.stalled) ? stalledDays : nil, flags: flags)
    }

    /// Whether the weekly review should say **No next action** about a project or an area.
    ///
    /// **A project** is judged by its own open tasks, as it always was. **An area is not**
    /// (build 276). An area's work normally lives in its projects, so judging it by the area
    /// note's own text flagged nearly every area, in orange, in step 6: the fault of
    /// "Projects with no goal" (build 132), a check that is true of most of the notes is not an
    /// alarm. An area is flagged only when **nothing is waiting anywhere in its reach**: not in
    /// its own note, not in a live project in it (running or on hold — an on-hold project is
    /// still the area's), and not in a sub-area's note or live projects (a parent area's work
    /// is in its sub-areas; the area page lists them as rows). "Something waiting" is
    /// `Note.nextThing`, the one rule every screen uses (build 254), **or an open line he is
    /// waiting on somebody else for** (build 279). A waiting line is never the next thing, but
    /// a project of nothing else is not flagged here (it has open tasks), so an area whose only
    /// work is such a project must not be flagged either: one question, one answer.
    ///
    /// Done, missed, dropped and archived projects do not count: they are over.
    private func hasNoNextAction(_ note: Note, open: [TaskItem]) -> Bool {
        // Build 424: a `#milestone` line is not a thing to do (`Note.nextThing`), so a project
        // whose only open lines are milestones has no next action here either, as on Today.
        guard note.kind == .area else { return open.allSatisfy(\.isMilestone) }
        if holdsSomethingToDo(note) { return false }
        for sub in subAreas(of: note) where holdsSomethingToDo(sub) { return false }
        return true
    }

    /// An area's own note, or one of its live projects, has a next thing to do, or an open line
    /// that waits for somebody else.
    private func holdsSomethingToDo(_ area: Note) -> Bool {
        if area.nextThing != nil || area.hasWaitingLine { return true }
        return projects(in: area).contains { project in
            AreaOverview.isLive(project) && (project.nextThing != nil || project.hasWaitingLine)
        }
    }

    // MARK: Goals

    /// The live notes whose `goal:` key resolves to this goal, split by kind. Archived and
    /// finished notes are left out here; `linked(to:)` is the whole set.
    func serving(_ goal: Note) -> (projects: [Note], areas: [Note], subgoals: [Note]) {
        // Build 165: **ended** here, not just archived. A project marked missed or dropped is
        // over; leaving it in this list drew it under its goal as live work, which a test
        // caught before it shipped.
        let live = linked(to: goal).filter { !$0.isArchived && !$0.isEnded }
        // `live` has already dropped everything that ended, so this and `endedNotes`
        // can never both claim the same note and hand a ForEach two rows with one id.
        return (live.filter { $0.kind == .project && !$0.isFinishedProject },
                live.filter { $0.kind == .area },
                live.filter { $0.kind == .goal })
    }

    func goalHealth(of goal: Note, today: DateOnly, calendar: Calendar = DateOnly.calendar) -> GoalHealth {
        let (projects, areas, subgoals) = serving(goal)
        let servingNotes = projects + areas + subgoals
        // Everything under the goal that is over, however it ended — so a project you dropped
        // is still visible beneath its goal rather than vanishing (build 100's rule).
        let finished = linked(to: goal).filter(\.isEnded)
        let monthAgo = today.adding(days: -30, calendar: calendar)
        var open = 0
        var completed = 0
        var lastActivity: DateOnly? = goal.contentChangedAt.map { DateOnly($0, calendar: calendar) }
        for note in servingNotes {
            // Build 424: the ONE count (`TaskCount`).
            open += note.taskCount.open
            for task in note.tasks where task.status == .done {
                guard let day = task.doneDay else { continue }
                if day >= monthAgo { completed += 1 }
                if lastActivity.map({ day > $0 }) ?? true { lastActivity = day }
            }
            if let modified = note.contentChangedAt.map({ DateOnly($0, calendar: calendar) }), lastActivity.map({ modified > $0 }) ?? true {
                lastActivity = modified
            }
        }
        let daysSinceActivity = lastActivity.map { today.days(since: $0, calendar: calendar) }

        var flags: [GoalHealth.Flag] = []
        if goal.isAchieved {
            flags.append(.achieved)
        } else {
            if servingNotes.isEmpty, finished.isEmpty {
                flags.append(.nothingServing)
            } else if goal.horizon != .life, projects.isEmpty, subgoals.isEmpty, finished.isEmpty {
                // A *dated* goal served only by an area has no way of being reached: an area is
                // a standard you keep up, not a path to an outcome on a date. Three things are
                // deliberately not this case. A goal reached through dated sub-goals — those
                // carry the projects. A goal whose projects are all finished, which has been
                // served, not neglected. And an aspiration, whose whole job is to sit inside an
                // area and say who you are becoming there; it is reached through dated goals,
                // and having none yet is a question for the yearly review, not a fault.
                flags.append(.noProjectYet)
            }
            if let target = goal.targetDate, target < today { flags.append(.pastTarget) }
            if let days = daysSinceActivity, days >= 30 { flags.append(.noRecentActivity) }
        }
        return GoalHealth(note: goal, projects: projects, areas: areas, subgoals: subgoals,
                          endedNotes: finished, progress: progress(of: goal),
                          openTaskCount: open, completedLast30Days: completed,
                          daysSinceActivity: daysSinceActivity, flags: flags)
    }

    func review(today: DateOnly = .today(), config: VaultConfig, calendar: Calendar = DateOnly.calendar) -> ReviewReport {
        // Anything that has ended is out of the review, whichever way it ended (build 165).
        let active = { (note: Note) in !note.isArchived && !note.isEnded }
        let projects = notes(kind: .project).filter(active).map { health(of: $0, today: today, config: config, calendar: calendar) }
            .sorted { a, b in
                if a.needsAttention != b.needsAttention { return a.needsAttention }
                return a.note.title.localizedCaseInsensitiveCompare(b.note.title) == .orderedAscending
            }
        let areas = notes(kind: .area).filter(active).map { health(of: $0, today: today, config: config, calendar: calendar) }
        let inbox = notes(kind: .inbox).first?.awaitingTasks(on: today).count ?? 0
        // "In the last 7 days" is today and the six days before it (review of 263).
        let completed = tasksCompleted(since: today.adding(days: -6, calendar: calendar)).count
        let overdue = openTasks(dueOnOrBefore: today.adding(days: -1, calendar: calendar))
        let goals = notes(kind: .goal).filter { !$0.isArchived }
            .map { goalHealth(of: $0, today: today, calendar: calendar) }
            .sorted { a, b in
                if a.needsAttention != b.needsAttention { return a.needsAttention }
                let ha = a.note.horizon ?? .year, hb = b.note.horizon ?? .year
                if ha != hb { return ha == .life }
                return a.note.title.localizedCaseInsensitiveCompare(b.note.title) == .orderedAscending
            }
        return ReviewReport(today: today, inboxOpenTasks: inbox, projects: projects, areas: areas, goals: goals,
                            completedLast7Days: completed, overdueTasks: overdue)
    }
}

public extension DateOnly {
    func adding(days: Int, calendar: Calendar = DateOnly.calendar) -> DateOnly {
        guard let base = date(calendar: calendar), let shifted = calendar.date(byAdding: .day, value: days, to: base) else { return self }
        return DateOnly(shifted, calendar: calendar)
    }

    /// Whole days from `other` to `self` (positive when `self` is later).
    func days(since other: DateOnly, calendar: Calendar = DateOnly.calendar) -> Int {
        guard let a = other.date(calendar: calendar), let b = date(calendar: calendar) else { return 0 }
        return calendar.dateComponents([.day], from: a, to: b).day ?? 0
    }
}
