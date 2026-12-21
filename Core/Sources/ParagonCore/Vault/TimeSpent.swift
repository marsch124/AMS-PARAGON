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

    public init(index: NoteIndex) {
        var places = Places(index: index)
        for note in index.notes {
            // `contains` first: most daily notes have no worked line with a link, and finding
            // the section splits the whole body.
            guard let day = note.dailyDate, note.body.contains(WorkLog.heading), note.body.contains("[[") else { continue }
            let week = WeekRef(containing: day)
            for span in note.workedSpans where span.minutes > 0 {
                guard let name = span.countedPlace else { continue }
                for path in places.counted(for: name) {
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

    /// "45 min", "1 h", "2 h 10 min".
    public static func words(minutes: Int) -> String {
        let m = max(0, minutes)
        if m < 60 { return "\(m) min" }
        return m % 60 == 0 ? "\(m / 60) h" : "\(m / 60) h \(m % 60) min"
    }

    /// "Time spent: 2 h 10 min this week · 14 h 5 min in all". A week with nothing in it is
    /// left out: "Time spent: 14 h 5 min in all".
    public static func line(_ total: Total) -> String {
        let all = "\(words(minutes: total.inAll)) in all"
        guard total.thisWeek > 0 else { return "Time spent: \(all)" }
        return "Time spent: \(words(minutes: total.thisWeek)) this week \u{B7} \(all)"
    }

    /// Finds the notes a link's minutes count for, each name looked up once.
    private struct Places {
        let index: NoteIndex
        /// A name a project had before (its old file name, or the whole old path) → the project.
        let former: [String: Note]
        var known: [String: [String]] = [:]

        init(index: NoteIndex) {
            self.index = index
            var former: [String: Note] = [:]
            for note in index.notes where !note.formerPaths.isEmpty {
                for old in note.formerPaths {
                    let path = old.lowercased()
                    let file = (path as NSString).lastPathComponent
                    let stem = file.hasSuffix(".md") ? String(file.dropLast(3)) : file
                    for key in [path, stem] where former[key] == nil { former[key] = note }
                }
            }
            self.former = former
        }

        mutating func counted(for name: String) -> [String] {
            let key = name.lowercased()
            if let paths = known[key] { return paths }
            var paths: [String] = []
            // A day's own note is no place to spend time in.
            if let start = index.note(matching: name) ?? former[key], start.kind != .daily {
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
