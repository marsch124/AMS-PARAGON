import Foundation

/// **Time spent** (build 408): how many minutes of the clock went into each project, area and
/// goal — his ask, *"a timing function that logs time spent on a specific task, project, area,
/// goal"*.
///
/// The clock already wrote each stretch under `## Worked` in the day's note. Since build 408
/// the line ends with the note the task lives in (`· [[Garden shed]]`), and this reads every
/// daily note's lines and adds the minutes up.
///
/// **Rolled up.** Minutes for a project also count for everything above it
/// (`PathRule.above`): its goal and its area, that area's parent and goal, the aspiration at
/// the top. Each note gets a stretch's minutes once, whatever number of ways lead to it, and a
/// loop ends where it closes.
///
/// **A link that finds no note counts for nothing**, upward or otherwise — unless a project
/// remembers that name as one it had before (`former-paths:`, build 407).
///
/// Kept per week, so "this week" is asked for at the moment it is shown and is right after
/// midnight on Sunday without anything being read again.
public struct TimeSpent: Equatable, Sendable {
    /// The two figures on a page.
    public struct Total: Equatable, Sendable {
        public var thisWeek: Int
        public var inAll: Int

        public init(thisWeek: Int, inAll: Int) {
            self.thisWeek = thisWeek
            self.inAll = inAll
        }
    }

    /// Note path → week → minutes.
    private var minutes: [String: [WeekRef: Int]] = [:]

    public init() {}

    /// `stop` is asked before every note (review of 408): a scan whose answer is no longer
    /// wanted ends there. What it holds then is not complete and must be thrown away.
    public init(index: NoteIndex, stop: () -> Bool = { false }) {
        var places = Places(index: index)
        for note in index.notes {
            if stop() { return }
            // `contains` first: most daily notes have no worked line with a link, and finding
            // the section splits the whole body.
            guard let day = note.dailyDate, note.body.contains(WorkLog.heading), note.body.contains("[[") else { continue }
            let week = WeekRef(containing: day)
            for span in note.workedSpans where span.minutes > 0 {
                // The place at the end of the line decides. A line typed by hand has none: then
                // the first link that is a project, an area or a goal counts, so a person or a
                // resource named first does not swallow the time.
                // Review 2 of 408: a tail link that is not a place (a person) falls back to the
                // line's own links.
                let names = (span.place.map { [$0] } ?? []) + WikiLinks.titles(in: span.title)
                guard let paths = names.lazy.map({ places.counted(for: $0) }).first(where: { !$0.isEmpty }) else { continue }
                for path in paths {
                    minutes[path, default: [:]][week, default: 0] += span.minutes
                }
            }
        }
    }

    /// The figures for a note, or nil when no time was ever written for it: then no line is
    /// shown, never an empty zero.
    public func total(for path: String, week: WeekRef = .current()) -> Total? {
        guard let weeks = minutes[path] else { return nil }
        let all = weeks.values.reduce(0, +)
        return all > 0 ? Total(thisWeek: weeks[week] ?? 0, inAll: all) : nil
    }

    /// Build 409: one note's minutes in one week (0 when none).
    public func minutes(for path: String, week: WeekRef = .current()) -> Int {
        minutes[path]?[week] ?? 0
    }

    /// "45 min", "1 h", "2 h 10 min".
    public static func words(minutes: Int) -> String {
        let m = max(0, minutes)
        if m < 60 { return "\(m) min" }
        return m % 60 == 0 ? "\(m / 60) h" : "\(m / 60) h \(m % 60) min"
    }

    /// "Time spent: 2 h 10 min this week · 14 h 5 min in all". A week with nothing in it is
    /// left out: "Time spent: 14 h 5 min in all".
    ///
    /// `stillCounting`: daily notes are still coming from iCloud, so the figures can only
    /// grow. The line says so (" · still counting") and never passes a too-low number off as final.
    public static func line(_ total: Total, stillCounting: Bool = false) -> String {
        let all = "\(words(minutes: total.inAll)) in all"
        let tail = stillCounting ? " \u{B7} still counting" : ""
        guard total.thisWeek > 0 else { return "Time spent: \(all)\(tail)" }
        return "Time spent: \(words(minutes: total.thisWeek)) this week \u{B7} \(all)\(tail)"
    }

    /// Finds the notes a link's minutes count for, each name looked up once.
    ///
    /// **Only a project, an area or a goal is a place.** When several notes carry the name, an
    /// open project wins, then an area, then a goal, then a project that is over or archived
    /// (then an archived area or goal). A resource, a day's note or the Inbox never is one,
    /// even when it is the first note of that name.
    private struct Places {
        let index: NoteIndex
        /// A lowercased title, shown title or file name → the best place of that name.
        let named: [String: Note]
        /// A name a project had before (its old file name, or the whole old path) → the project.
        let former: [String: Note]
        var known: [String: [String]] = [:]

        /// Lower is better; nil is no place at all.
        static func rank(_ note: Note) -> Int? {
            guard note.kind != .daily, note.kind != .inbox, note.kind != .resource else { return nil }
            switch note.declaredKind {
            case .project: return note.kind == .project && !note.isArchived && !note.isEnded ? 0 : 3
            case .area: return note.kind == .area ? 1 : 4
            case .goal: return note.kind == .goal ? 2 : 4
            default: return nil
            }
        }

        init(index: NoteIndex) {
            self.index = index
            var named: [String: (note: Note, rank: Int)] = [:]
            var former: [String: Note] = [:]
            for note in index.notes {
                guard let rank = Self.rank(note) else { continue }
                for name in Set([note.title, note.displayTitle, note.fileName].map { $0.lowercased() }) where !name.isEmpty {
                    if let held = named[name], held.rank <= rank { continue }
                    named[name] = (note, rank)
                }
                for old in note.formerPaths {
                    let path = old.lowercased()
                    let bare = path.hasSuffix(".md") ? String(path.dropLast(3)) : path
                    let stem = (bare as NSString).lastPathComponent
                    for key in [path, bare, stem] where former[key] == nil { former[key] = note }
                }
            }
            self.named = named.mapValues(\.note)
            self.former = former
        }

        /// The whole name first — a title may hold a "/" — then the part after the last slash,
        /// then a name a project had before.
        private func place(for name: String) -> Note? {
            let ref = name.trimmingCharacters(in: .whitespaces)
            if let exact = index.note(path: ref) ?? index.note(path: ref + ".md"), Self.rank(exact) != nil { return exact }
            let key = ref.lowercased()
            if let found = named[key] { return found }
            let last = key.split(separator: "/").last.map(String.init) ?? key
            return named[last] ?? former[key] ?? former[last]
        }

        mutating func counted(for name: String) -> [String] {
            let key = name.lowercased()
            if let paths = known[key] { return paths }
            var paths: [String] = []
            if let start = place(for: name) {
                var seen: Set<String> = [start.relativePath]
                var waiting = [start]
                while !waiting.isEmpty {
                    let note = waiting.removeFirst()
                    paths.append(note.relativePath)
                    for up in PathRule.above(note, in: index) where seen.insert(up.relativePath).inserted {
                        waiting.append(up)
                    }
                }
            }
            known[key] = paths
            return paths
        }
    }
}
