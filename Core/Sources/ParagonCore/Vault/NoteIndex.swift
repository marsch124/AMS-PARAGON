import Foundation

/// A task together with the note it lives in.
public struct TaskRef: Identifiable, Equatable, Sendable {
    public var notePath: String
    public var noteTitle: String
    public var task: TaskItem

    /// The note, the words and, for lines with the same words, which of them (audit finding 46).
    /// Not the line's number: a line added above gave every row below it its neighbour's
    /// identity, and an open Rename field or date window then worked on the wrong task. Not the
    /// `^t` id either, or the first sync, which hands ids out, would close what is open.
    public var id: String { "\(notePath)#\(task.twin)#\(task.title)" }

    public init(notePath: String, noteTitle: String, task: TaskItem) {
        self.notePath = notePath
        self.noteTitle = noteTitle
        self.task = task
    }
}

/// In-memory index over all notes: lookup by title, backlinks, tags, tasks and search.
public struct NoteIndex: Sendable {
    public let notes: [Note]
    private let byLowercasedTitle: [String: Note]
    private let byPath: [String: Note]
    /// Build 421: which project each hidden id belongs to (`ProjectID`).
    let projectIDs: ProjectIDs
    /// Answers that depend on the notes alone, worked out once and kept (audit findings 37 to
    /// 39). **The notes of an index never change** — a changed note is a new index with nothing
    /// kept — so a kept answer can never be for older notes. Whatever else an answer depends
    /// on (a day, a name) is part of what it is kept under. Nil: nothing is kept.
    let kept: KeptAnswers?

    public init(notes: [Note]) {
        self.init(notes: notes, keeping: true)
    }

    /// `keeping: false` works every answer out anew each time, as before: the tests set the
    /// two side by side.
    init(notes: [Note], keeping: Bool) {
        self.notes = notes
        self.kept = keeping ? KeptAnswers() : nil
        var titles: [String: Note] = [:]
        var paths: [String: Note] = [:]
        for note in notes {
            paths[note.relativePath] = note
            titles[note.title.lowercased()] = titles[note.title.lowercased()] ?? note
            titles[note.fileName.lowercased()] = titles[note.fileName.lowercased()] ?? note
            // Build 309: a daily note is shown as "Thursday 2026-11-12"; a link or a time block
            // that carries that shown name must still find the note. A real title wins.
            let shown = note.displayTitle.lowercased()
            titles[shown] = titles[shown] ?? note
        }
        self.byLowercasedTitle = titles
        self.byPath = paths
        self.projectIDs = ProjectIDs(notes: notes)
    }

    public func note(path: String) -> Note? { byPath[path] }

    /// Resolves a wikilink or `related:` entry to a note, by relative path, path without extension, or title.
    public func note(matching reference: String) -> Note? {
        let ref = reference.trimmingCharacters(in: .whitespaces)
        if let n = byPath[ref] ?? byPath[ref + ".md"] { return n }
        // The whole name first (review of 408): a title may itself hold a "/".
        let last = ref.split(separator: "/").last.map(String.init) ?? ref
        return byLowercasedTitle[ref.lowercased()] ?? byLowercasedTitle[last.lowercased()]
    }

    /// The note that is at `path` now: the note there, else the project that remembers `path`
    /// as one it had before (`former-paths:`, build 407) — it was renamed, moved or archived
    /// since. The running clock holds a path from when it was started.
    public func note(nowAt path: String) -> Note? {
        byPath[path] ?? notes.first { $0.formerPaths.contains(path) }
    }

    public func notes(kind: ParaKind) -> [Note] {
        notes.filter { $0.kind == kind }
    }

    public func dailyNote(for date: DateOnly) -> Note? {
        notes.first { $0.kind == .daily && $0.dailyDate == date }
    }

    /// Daily and weekly notes, newest first (a weekly note sorts before the daily note of its Monday).
    public var dailyNotes: [Note] {
        notes(kind: .daily).sorted { a, b in
            let da = a.dailyDate ?? a.weekRef?.monday ?? DateOnly(year: 0, month: 1, day: 1)
            let db = b.dailyDate ?? b.weekRef?.monday ?? DateOnly(year: 0, month: 1, day: 1)
            if da != db { return da > db }
            return a.isWeeklyNote && !b.isWeeklyNote
        }
    }

    /// One next action per active project: `Note.nextThing` — the `#next` task, else the first
    /// open top-level task, else the first open subtask under a ticked task (build 254).
    public func nextActions() -> [TaskRef] {
        notes(kind: .project)
            .filter { !$0.isArchived && !$0.isEnded && !$0.noteStatus.isOnHold }
            .compactMap { note in
                let task = note.nextThing
                return task.map { TaskRef(notePath: note.relativePath, noteTitle: note.displayTitle, task: $0) }
            }
    }

    /// Open tasks due on exactly this date, across the vault.
    public func openTasks(dueOn date: DateOnly) -> [TaskRef] {
        openTasks().filter { $0.task.dueDate == date }
    }

    /// Notes that reference the given note through `related`, `area` or a wikilink.
    public func backlinks(to target: Note) -> [Note] {
        notes.filter { candidate in
            candidate.relativePath != target.relativePath &&
            candidate.outgoingReferences.contains { note(matching: $0)?.relativePath == target.relativePath }
        }
    }

    /// Reference material that supports a project or area.
    public func resources(for target: Note) -> [Note] {
        backlinks(to: target).filter { $0.kind == .resource }
            + target.outgoingReferences.compactMap(note(matching:)).filter { $0.kind == .resource && $0.relativePath != target.relativePath }
    }

    /// The area a sub-area sits under, or nil when it stands on its own.
    /// Areas nest one level only, so an area that already has a parent cannot be one;
    /// that also keeps a pair pointing at each other from dropping out of the list.
    public func parentArea(of note: Note) -> Note? {
        guard note.kind == .area, let name = note.parent,
              let found = self.note(matching: name), found.kind == .area,
              found.relativePath != note.relativePath else { return nil }
        if let grandparent = found.parent, let above = self.note(matching: grandparent),
           above.kind == .area, above.relativePath != found.relativePath { return nil }
        return found
    }

    /// The areas that sit under this one, in list order.
    public func subAreas(of area: Note) -> [Note] {
        guard area.kind == .area else { return [] }
        return notes(kind: .area)
            .filter { parentArea(of: $0)?.relativePath == area.relativePath }
            .sorted(by: Note.byArrangedOrder)
    }

    /// Every area with its sub-areas, in list order: what the Areas list and the Map draw.
    public func areaTree() -> [AreaBranch] {
        notes(kind: .area)
            .filter { parentArea(of: $0) == nil }
            .sorted(by: Note.byArrangedOrder)
            .map { AreaBranch(area: $0, subAreas: subAreas(of: $0)) }
    }

    /// Areas flattened back into one list, each parent followed by its sub-areas.
    public func areasInFamilyOrder() -> [Note] {
        areaTree().flatMap { [$0.area] + $0.subAreas }
    }

    /// The area a name points at. **The one place an `area:` line is resolved** (build 269):
    /// the Map, the Aspirations chain, the planner's serves line, the widget and the
    /// **In area…** button all ask here, so they cannot give different answers.
    ///
    /// An area note whose title, shown title or file name is the name, ignoring case, comes
    /// first. Only then is the name looked up as any link would be, and the answer counts only
    /// when it is an area: a project or a resource that happens to carry an area's name is
    /// never the area.
    public func area(named reference: String) -> Note? {
        let name = reference.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return nil }
        func same(_ candidate: String) -> Bool {
            candidate.localizedCaseInsensitiveCompare(name) == .orderedSame
        }
        if let exact = notes(kind: .area).first(where: { same($0.title) || same($0.displayTitle) || same($0.fileName) }) {
            return exact
        }
        guard let found = note(matching: name), found.kind == .area else { return nil }
        return found
    }

    /// The area a note is in: its `area:` line, resolved through `area(named:)`. **Only that
    /// line decides** (build 269, his answer): a `[[Health]]` in the text, or Health in
    /// `related:`, links the two notes but does not put the note in Health. Never the note
    /// itself. Works for any note, so an archived project — in the Archive folder, but still
    /// `type: project` — still knows the area it was in.
    public func area(of note: Note) -> Note? {
        guard let name = note.area, let found = area(named: name),
              found.relativePath != note.relativePath else { return nil }
        return found
    }

    /// The projects in an area: every note that says it is a project (archived ones too) whose
    /// `area:` line names this area, in list order. A sub-area's projects are its own, not its
    /// parent's.
    public func projects(in target: Note) -> [Note] {
        notes.filter { candidate in
            candidate.declaredKind == .project && self.area(of: candidate)?.relativePath == target.relativePath
        }
        .sorted(by: Note.byArrangedOrder)
    }

    public func notes(tagged tag: String) -> [Note] {
        let t = tag.lowercased().trimmingCharacters(in: .init(charactersIn: "#"))
        return notes.filter { note in
            note.tags.contains { $0.lowercased() == t } || note.tasks.contains { $0.tags.contains { $0.lowercased() == t } }
        }
    }

    public var allTags: [String] {
        var set = Set<String>()
        for note in notes {
            note.tags.forEach { set.insert($0) }
            note.tasks.forEach { $0.tags.forEach { set.insert($0) } }
        }
        return set.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    public func search(_ query: String) -> [Note] {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return notes }
        return notes.filter { $0.title.localizedCaseInsensitiveContains(q) || $0.body.localizedCaseInsensitiveContains(q) }
    }

    /// Open tasks across the vault, optionally limited to those due on or before a date.
    ///
    /// **Build 325: by the day that presses first** (`TaskItem.pressingDay`, the earlier of
    /// do-day and deadline), so a task whose deadline has come is in, whatever its do-day.
    /// `byDeadlineToo: false` asks for the do-day alone: **Close the day** moves do-days, and a
    /// task it cannot clear by moving (its deadline has passed) must not come back every evening.
    /// The order is by the same day.
    public func openTasks(dueOnOrBefore limit: DateOnly? = nil, includeArchived: Bool = false,
                          byDeadlineToo: Bool = true) -> [TaskRef] {
        // Audit finding 39: All actions, the week and the month each asked for this list
        // several times per redraw, and each time every note's tasks were listed and sorted.
        guard let kept else {
            return openTasksWorkedOut(dueOnOrBefore: limit, includeArchived: includeArchived, byDeadlineToo: byDeadlineToo)
        }
        return kept.answer(.openTasks(limit: limit, archived: includeArchived, byDeadline: byDeadlineToo)) {
            openTasksWorkedOut(dueOnOrBefore: limit, includeArchived: includeArchived, byDeadlineToo: byDeadlineToo)
        }
    }

    private func openTasksWorkedOut(dueOnOrBefore limit: DateOnly?, includeArchived: Bool,
                                    byDeadlineToo: Bool) -> [TaskRef] {
        var refs: [TaskRef] = []
        for note in notes where includeArchived || !note.isArchived {
            for task in note.openTasks {
                if let limit {
                    guard let due = byDeadlineToo ? task.pressingDay : task.dueDate, due <= limit else { continue }
                }
                refs.append(TaskRef(notePath: note.relativePath, noteTitle: note.displayTitle, task: task))
            }
        }
        return refs.sorted { a, b in
            switch (byDeadlineToo ? a.task.pressingDay : a.task.dueDate, byDeadlineToo ? b.task.pressingDay : b.task.dueDate) {
            case let (x?, y?):
                if x != y { return x < y }
                switch (a.task.dueTime, b.task.dueTime) {
                case let (s?, t?) where s != t: return s < t
                case (nil, _?): return false
                case (_?, nil): return true
                default: break
                }
            case (nil, _?): return false
            case (_?, nil): return true
            default: break
            }
            if a.task.priority != b.task.priority { return a.task.priority > b.task.priority }
            return a.noteTitle.localizedCaseInsensitiveCompare(b.noteTitle) == .orderedAscending
        }
    }
}

/// An area together with the areas that sit under it.
public struct AreaBranch: Sendable, Identifiable {
    public let area: Note
    public let subAreas: [Note]

    public init(area: Note, subAreas: [Note]) {
        self.area = area
        self.subAreas = subAreas
    }

    public var id: String { area.relativePath }
    /// The whole branch as one list: the area, then its sub-areas.
    public var all: [Note] { [area] + subAreas }
}
