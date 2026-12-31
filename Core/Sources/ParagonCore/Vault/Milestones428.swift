import Foundation

/// Build 421: the names a milestone goes by in a project file. Build 428: what the Milestones
/// panel of a project page shows.
///
/// A milestone is a **dated task line tagged `#milestone`**, normally under `## Milestones`, so
/// an older PARAGON sees a task with a day, and Apple Reminders rings for it like for any other.
/// It is known by its tag, not by the heading it stands under. It is in no "5 of 8" and never
/// the next task (`TaskCount`, `Note.nextThing`, since build 424).
public enum Milestones {
    public static let heading = "Milestones"
    public static let tag = "milestone"

    /// The words of a milestone without its tag, as every screen shows them.
    public static func name(of task: TaskItem) -> String { withoutTag(task.title) }

    /// The task parser's own shape of a tag, so "#milestones" and "#milestone-2" are left alone.
    private static let tagPattern = try! NSRegularExpression(
        pattern: "(?<!\\S)#\(tag)(?![\\p{L}\\p{N}_/\\-])", options: [.caseInsensitive])

    public static func withoutTag(_ title: String) -> String {
        let range = NSRange(location: 0, length: (title as NSString).length)
        return TaskParser.collapseWhitespace(tagPattern.stringByReplacingMatches(in: title, range: range, withTemplate: " "))
            .trimmingCharacters(in: .whitespaces)
    }

    /// The line's words with the tag at the end, once.
    public static func title(named name: String) -> String {
        let words = withoutTag(name.split(whereSeparator: \.isWhitespace).joined(separator: " "))
        return words.isEmpty ? "#" + tag : words + " #" + tag
    }

    /// All milestones of a note by their day; those without a day come last. Same day: in the
    /// order they stand in the note.
    public static func list(in tasks: [TaskItem]) -> [TaskItem] {
        tasks.filter(\.isMilestone).enumerated().sorted { a, b in
            switch (a.element.dueDate, b.element.dueDate) {
            case let (x?, y?) where x != y: return x < y
            case (_?, nil): return true
            case (nil, _?): return false
            default: return a.offset < b.offset
            }
        }.map(\.element)
    }

    /// The rows shown before "Show all": every one when they fit, else the next ones not reached
    /// yet, because those are what he looks for, with the ones reached last (two, more when
    /// there is room): a row just ticked stays, and can be opened again.
    public static func shown(_ all: [TaskItem], limit: Int = 8) -> [TaskItem] {
        guard all.count > limit else { return all }
        let open = all.filter { !$0.isDone }, reached = all.filter(\.isDone)
        let ahead = open.prefix(limit - min(2, reached.filter { $0.status == .done }.count))
        let last = reached.enumerated().sorted { ($0.element.doneStamp ?? "", $0.offset) > ($1.element.doneStamp ?? "", $1.offset) }
            .prefix(limit - ahead.count).map(\.element.lineIndex)
        let kept = Set(ahead.map(\.lineIndex) + last)
        return all.filter { kept.contains($0.lineIndex) }
    }

    /// The tasks a project page lists under Tasks: without the milestones, which have a panel of
    /// their own. One that has steps under it stays, or its steps would hang under nothing.
    public static func tasksWithout(_ tasks: [TaskItem]) -> [TaskItem] {
        let parents = Set(tasks.compactMap(\.parentLineIndex))
        return tasks.filter { !$0.isMilestone || parents.contains($0.lineIndex) }
    }

    /// "in 9 days", "today", "3 days over"; "reached 2026-12-12" once ticked; "called off".
    public static func timeText(_ task: TaskItem, today: DateOnly, calendar: Calendar = DateOnly.calendar) -> String {
        switch task.status {
        case .cancelled: return "called off"
        case .done: return task.doneDay.map { "reached " + DayWords.plain($0) } ?? "reached"
        default: return task.dueDate?.timeLeftText(from: today, calendar: calendar) ?? "no day yet"
        }
    }

    /// Its day has passed and it is not reached. On the day itself it is not late.
    public static func isLate(_ task: TaskItem, today: DateOnly) -> Bool {
        !task.isDone && (task.dueDate.map { $0 < today } ?? false)
    }

    /// How many milestones not reached yet lie after the project's deadline: the plan does not
    /// fit. Nil when it does, or when there is no deadline.
    public static func afterDeadlineText(_ tasks: [TaskItem], deadline: DateOnly?) -> String? {
        guard let deadline else { return nil }
        let count = tasks.filter { $0.isMilestone && !$0.isDone && ($0.dueDate.map { $0 > deadline } ?? false) }.count
        guard count > 0 else { return nil }
        return count == 1 ? "1 milestone is after the deadline." : "\(count) milestones are after the deadline."
    }

    /// The thin line of time: where each mark stands, from 0 (left end) to 1 (right end).
    public struct Line: Equatable, Sendable {
        public struct Point: Equatable, Sendable, Identifiable {
            public var id: Int
            public var at: Double
            public var isReached: Bool
            public var isLate: Bool
        }
        public var start: DateOnly
        public var end: DateOnly
        public var points: [Point]
        /// Nil when the project has no deadline.
        public var deadline: Double?
        /// Nil when today is outside the line.
        public var today: Double?
    }

    /// From the day the project was made to its deadline. A day outside those two makes the line
    /// longer, so nothing is ever drawn at a wrong day. Without a deadline it ends at the last
    /// milestone. Nil when there is no milestone with a day, or everything is on one day.
    public static func line(tasks: [TaskItem], created: DateOnly?, deadline: DateOnly?, today: DateOnly,
                            calendar: Calendar = DateOnly.calendar) -> Line? {
        let dated = list(in: tasks).filter { $0.status != .cancelled && $0.dueDate != nil }
        guard let first = dated.first?.dueDate, let last = dated.last?.dueDate else { return nil }
        // Made after the first milestone, or no day known: from the first day there is.
        let start = min(created ?? min(today, first), first, deadline ?? first)
        let end = max(deadline ?? last, last)
        let length = end.days(since: start, calendar: calendar)
        guard length > 0 else { return nil }
        func at(_ day: DateOnly) -> Double { Double(day.days(since: start, calendar: calendar)) / Double(length) }
        let points = dated.compactMap { task in
            task.dueDate.map { Line.Point(id: task.lineIndex, at: at($0), isReached: task.isDone, isLate: isLate(task, today: today)) }
        }
        return Line(start: start, end: end, points: points, deadline: deadline.map(at),
                    today: today >= start && today <= end ? at(today) : nil)
    }
}

public extension TaskItem {
    /// The words to show where no diamond stands beside them: without `#milestone`.
    var shownTitle: String { isMilestone ? Milestones.withoutTag(title) : title }
}

public extension Note {
    /// Adds a milestone under Milestones. The day chosen wins over a day written in the name.
    @discardableResult
    mutating func addMilestone(named name: String, on day: DateOnly?) -> TaskItem {
        var task = TaskParser.normalized(TaskItem(title: Milestones.title(named: name)))
        task.dueDate = day ?? task.dueDate
        return append(task: task, sectionHeading: Milestones.heading, fromLevel: 2)
    }

    /// Changes a milestone's name and day and keeps all else of its line: its id, time of day,
    /// repeat, person and steps. False when the line is gone.
    mutating func changeMilestone(_ task: TaskItem, name: String, day: DateOnly?) -> Bool {
        guard let live = liveTask(for: task) else { return false }
        var changed = live
        // Only what he changed in the window: the rest may have been changed on another device
        // while it was open. A day or mark typed in the name is not a second one on the line.
        if name != Milestones.name(of: task) {
            changed.title = TaskParser.normalized(TaskItem(title: Milestones.title(named: name))).title
        }
        if day != task.dueDate { changed = changed.settingDueDate(day) }
        return replace(task: changed, previousTitle: live.title)
    }
}
