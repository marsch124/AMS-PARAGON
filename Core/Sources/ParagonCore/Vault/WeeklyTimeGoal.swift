import Foundation

/// **Weekly time goal** (build 409, his pick): how many hours a week he means to give a project
/// or an area. Written in the note as `week-hours: 5` (hours, a half allowed: `2.5`), so it reads
/// plainly in Obsidian too. The page's time line then says "2 h 10 min of 5 h this week", and
/// the Weekly review's **Where my time went** lists every goal against its hours.
///
/// Picked from a list, never typed (his "pick, don't type" rule): `choices`.
public enum WeeklyTimeGoal {
    public static let key = "week-hours"

    /// The goals offered, in minutes: 30 min to 20 h.
    public static let choices = [30, 60, 120, 180, 240, 300, 360, 480, 600, 720, 900, 1200]

    /// The goal in minutes, or nil when none is set (or the line holds no number above zero).
    /// "5", "2.5", "2,5" and "5 h" are all read.
    public static func minutes(of note: Note) -> Int? {
        guard var raw = note.frontmatter.string(key)?.trimmingCharacters(in: .whitespaces).lowercased(),
              !raw.isEmpty else { return nil }
        if raw.hasSuffix("h") { raw = String(raw.dropLast()).trimmingCharacters(in: .whitespaces) }
        guard let hours = Double(raw.replacingOccurrences(of: ",", with: ".")), hours > 0, hours.isFinite else { return nil }
        let minutes = Int((hours * 60).rounded())
        return minutes > 0 ? minutes : nil
    }

    /// The note with its goal set, or taken away with nil. Whole hours are written without a
    /// point ("5"), a half hour as "0.5" / "2.5".
    public static func setting(_ minutes: Int?, on note: Note) -> Note {
        var updated = note
        if let minutes, minutes > 0 {
            let value = minutes % 60 == 0 ? "\(minutes / 60)" : String(format: "%g", Double(minutes) / 60)
            updated.frontmatter.set(key, value)
        } else {
            updated.frontmatter.remove(key)
        }
        return updated
    }

    /// "5 h a week" — the chip on the page.
    public static func perWeek(_ goal: Int) -> String {
        "\(TimeSpent.words(minutes: goal)) a week"
    }

    /// "2 h 10 min of 5 h this week" — the time line's first half when a goal is set.
    public static func progress(spent: Int, goal: Int) -> String {
        "\(TimeSpent.words(minutes: spent)) of \(TimeSpent.words(minutes: goal)) this week"
    }

    /// 0…1 for the bar; full once the goal is reached.
    public static func share(spent: Int, goal: Int) -> Double {
        guard goal > 0 else { return 0 }
        return min(1, Double(max(0, spent)) / Double(goal))
    }
}

/// **Where my time went** (build 409, his pick 6b of build 408): the focus clock's time of one
/// week, per area, in the Weekly review's step 8. Read from `TimeSpent` (the `## Worked` lines,
/// rolled up), so it always agrees with the "Time spent" line on each area's page.
public struct WhereTimeWent: Equatable, Sendable {
    public struct Row: Equatable, Sendable, Identifiable {
        public var path: String
        public var title: String
        public var kind: ParaKind
        public var minutes: Int
        /// The weekly time goal, when one is set (`WeeklyTimeGoal`).
        public var goal: Int?
        public var id: String { path }
    }

    /// Areas at the top (no area above them) that got time this week, most first.
    public var areas: [Row]
    /// Minutes of the week that belong to no area: a task in the Inbox, a project without an
    /// area, a block of the day's plan.
    public var outside: Int
    /// Every open project and area with a weekly time goal, the furthest behind first.
    public var goals: [Row]

    public var isEmpty: Bool { areas.isEmpty && outside == 0 && goals.isEmpty }

    /// `workedMinutes`: everything the clock wrote that week (`WeekLook.workedMinutes`), so the
    /// part outside any area is what is left over.
    public init(spent: TimeSpent, index: NoteIndex, week: WeekRef, workedMinutes: Int) {
        var areas: [Row] = []
        var goals: [Row] = []
        for note in index.notes {
            let kind = note.declaredKind
            guard kind == .area || kind == .project else { continue }
            let minutes = spent.minutes(for: note.relativePath, week: week)
            let goal = WeeklyTimeGoal.minutes(of: note)
            let row = Row(path: note.relativePath, title: note.displayTitle, kind: kind,
                          minutes: minutes, goal: goal)
            if kind == .area, minutes > 0,
               !PathRule.above(note, in: index).contains(where: { $0.declaredKind == .area }) {
                areas.append(row)
            }
            if goal != nil, !note.isArchived, !note.isEnded {
                goals.append(row)
            }
        }
        self.areas = areas.sorted { $0.minutes != $1.minutes ? $0.minutes > $1.minutes : $0.title < $1.title }
        self.outside = max(0, workedMinutes - areas.reduce(0) { $0 + $1.minutes })
        self.goals = goals.sorted {
            let a = WeeklyTimeGoal.share(spent: $0.minutes, goal: $0.goal ?? 1)
            let b = WeeklyTimeGoal.share(spent: $1.minutes, goal: $1.goal ?? 1)
            return a != b ? a < b : $0.title < $1.title
        }
    }
}
