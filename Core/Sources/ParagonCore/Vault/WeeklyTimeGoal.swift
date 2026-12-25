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
        // Audit finding 56: a week has 168 hours; a longer number (twenty digits typed by hand)
        // is no goal, and would crash the conversion to whole minutes.
        guard let hours = Double(raw.replacingOccurrences(of: ",", with: ".")), hours > 0, hours <= 168 else { return nil }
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
/// rolled up).
///
/// Build 410: **one count** (H2) — the areas and "Not in an area" both come from the same scan
/// (`TimeSpent.areaMinutes`, `weekMinutes`), each stretch in one area at most, so they always
/// add up to what the clock wrote. And **this week against last week** (his pick 1): each row
/// knows the week before's minutes, for its arrow.
public struct WhereTimeWent: Equatable, Sendable {
    public struct Row: Equatable, Sendable, Identifiable {
        public var path: String
        public var title: String
        public var kind: ParaKind
        public var minutes: Int
        /// The weekly time goal, when one is set (`WeeklyTimeGoal`).
        public var goal: Int?
        /// Build 410: the minutes of the week before (areas only; 0 for goal rows).
        public var lastWeek: Int = 0
        public var id: String { path }
    }

    /// Build 410: how this week compares with the week before — the arrow beside the hours.
    public enum Change: Equatable, Sendable {
        case more, less, same

        public init(now: Int, before: Int) {
            self = now > before ? .more : (now < before ? .less : .same)
        }
    }

    /// Areas at the top (no area above them) that got time this week or the week before, most
    /// this week first.
    public var areas: [Row]
    /// Minutes of the week that belong to no area: a task in the Inbox, a project without an
    /// area, a block of the day's plan, a line typed by hand with no link.
    public var outside: Int
    /// Build 410: the same, the week before.
    public var outsideLastWeek: Int
    /// Every open project and area with a weekly time goal, the furthest behind first.
    public var goals: [Row]
    /// Review of 410: everything the clock wrote that week — the rows and "Not in an area" add
    /// up to it, and step 8's timer line says it, so the two never differ.
    public var total: Int

    public var isEmpty: Bool { areas.isEmpty && outside == 0 && outsideLastWeek == 0 && goals.isEmpty }
    /// Build 410: the clock wrote something this week (an area row may stand only for last week).
    public var hasTimeThisWeek: Bool { outside > 0 || areas.contains { $0.minutes > 0 } }

    public init(spent: TimeSpent, index: NoteIndex, week: WeekRef) {
        let before = week.adding(weeks: -1)
        let now = spent.areaMinutes(week)
        let then = spent.areaMinutes(before)
        var areas: [Row] = []
        for path in Set(now.keys).union(then.keys) {
            let minutes = now[path] ?? 0
            let last = then[path] ?? 0
            guard minutes > 0 || last > 0 else { continue }
            // Review of 410: an area renamed or moved since the count is found at its new place;
            // one that is gone keeps its row under its old name, so the rows still add up.
            let note = index.note(path: path) ?? index.note(nowAt: path)
            let title = note?.displayTitle ?? ((path as NSString).lastPathComponent as NSString).deletingPathExtension
            let at = note?.relativePath ?? path
            // Re-review of 410: an old and a new path of one renamed area make one row.
            if let i = areas.firstIndex(where: { $0.path == at }) {
                areas[i].minutes += minutes
                areas[i].lastWeek += last
                continue
            }
            areas.append(Row(path: at, title: title, kind: .area, minutes: minutes,
                             goal: note.flatMap { WeeklyTimeGoal.minutes(of: $0) }, lastWeek: last))
        }
        self.areas = areas.sorted {
            if $0.minutes != $1.minutes { return $0.minutes > $1.minutes }
            if $0.lastWeek != $1.lastWeek { return $0.lastWeek > $1.lastWeek }
            return $0.title < $1.title
        }
        // One count: whatever of the week went into no area. Never below zero, since each
        // stretch is in the week's whole and in one area at most.
        self.total = spent.weekMinutes(week)
        self.outside = max(0, total - now.values.reduce(0, +))
        self.outsideLastWeek = max(0, spent.weekMinutes(before) - then.values.reduce(0, +))

        var goals: [Row] = []
        for note in index.notes {
            let kind = note.declaredKind
            guard kind == .area || kind == .project, let goal = WeeklyTimeGoal.minutes(of: note),
                  !note.isArchived, !note.isEnded else { continue }
            // Review of 410: a top area's goal row shows the same figure as its row above it.
            let minutes = kind == .area ? (now[note.relativePath] ?? spent.minutes(for: note.relativePath, week: week))
                                        : spent.minutes(for: note.relativePath, week: week)
            goals.append(Row(path: note.relativePath, title: note.displayTitle, kind: kind,
                             minutes: minutes, goal: goal))
        }
        self.goals = goals.sorted {
            let a = WeeklyTimeGoal.share(spent: $0.minutes, goal: $0.goal ?? 1)
            let b = WeeklyTimeGoal.share(spent: $1.minutes, goal: $1.goal ?? 1)
            return a != b ? a < b : $0.title < $1.title
        }
    }

    /// Build 410: the few words after the arrow — "last week 3 h", "none last week". When the
    /// step shows an older week, its week before is "the week before".
    public static func lastWeekWords(_ minutes: Int, shownIsThisWeek: Bool = true) -> String {
        let name = shownIsThisWeek ? "last week" : "the week before"
        return minutes > 0 ? "\(name) \(TimeSpent.words(minutes: minutes))" : "none \(name)"
    }
}
