import Foundation

/// Build 405: **Record notes** on a calendar event.
///
/// The recording page opens already knowing the meeting: its name, the people invited, a short
/// brief from earlier notes, and where the finished note goes. Everything that is decided about
/// that is here, so it can be tested without a calendar or a microphone.
public struct MeetingContext: Codable, Equatable, Sendable {
    /// The event's name in Apple Calendar.
    public var name: String
    /// The people invited, by name (never the owner of the calendar).
    public var people: [String]
    /// Up to three lines from earlier notes (`MeetingBrief.lines`); empty = nothing earlier.
    public var brief: [String]
    /// The project whose name matches the meeting (`MeetingProject.match`); nil = none.
    public var projectTitle: String?
    public var projectPath: String?

    public init(name: String, people: [String] = [], brief: [String] = [],
                projectTitle: String? = nil, projectPath: String? = nil) {
        self.name = name
        self.people = people
        self.brief = brief
        self.projectTitle = projectTitle
        self.projectPath = projectPath
    }

    /// The action on a calendar event.
    public static let action = "Record notes"
    /// Said under "Before" when no earlier note mentions the meeting.
    public static let nothingEarlier = "Nothing earlier about this meeting."
    /// The small heading over the brief.
    public static let briefHeading = "Earlier notes"

    /// "With Anna Berg, Lars Ek", at most four names and then "+ 2 more".
    public var peopleLine: String {
        let names = people.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard !names.isEmpty else { return "No one else is invited." }
        let shown = names.prefix(4).joined(separator: ", ")
        return names.count > 4 ? "With \(shown) + \(names.count - 4) more" : "With \(shown)"
    }

    /// "Goes to: Website relaunch", or where meeting notes go without a project.
    public var goesToLine: String { Self.goesToLine(project: projectTitle, intoToday: false) }

    /// `intoToday`: the recording was started (or is stopped) into today's note.
    public static func goesToLine(project: String?, intoToday: Bool) -> String {
        if let project, !project.isEmpty { return "Goes to: \(project)" }
        return intoToday ? "Goes to: Today" : "Goes to: Inbox"
    }

    /// The lines the page shows under the brief heading: the brief, or the one line that says
    /// there is none.
    public var briefLines: [String] { brief.isEmpty ? [Self.nothingEarlier] : brief }

    /// The line a meeting note carries under its first line: "With: Anna Berg, Lars Ek".
    public var noteLine: String? {
        let names = people.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        return names.isEmpty ? nil : "With: " + names.joined(separator: ", ")
    }
}

/// Build 405: which project a meeting belongs to, from its name alone.
public enum MeetingProject {
    /// Lower case, no accents, only letters and digits, one space between words.
    static func plain(_ text: String) -> String {
        let folded = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        let kept = folded.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? Character($0) : " " }
        return String(kept).split(separator: " ").joined(separator: " ")
    }

    /// True when `phrase` stands in `text` as whole words (both already `plain`).
    static func holds(_ text: String, phrase: String) -> Bool {
        (" " + text + " ").contains(" " + phrase + " ")
    }

    /// A name too short to match on ("1 1", "Go") finds nothing: at least four letters or digits.
    static func isUsable(_ plain: String) -> Bool { plain.filter { $0 != " " }.count >= 4 }

    /// The project a meeting's name matches, as an index into `projects`; nil = none.
    ///
    /// 1. The same name ("Website relaunch" = "website relaunch").
    /// 2. The project's name stands in the meeting's name as whole words ("Website relaunch:
    ///    weekly call"); the longest such project wins.
    /// 3. The meeting's name stands in a project's name ("Relaunch" in "Website relaunch"), but
    ///    only when exactly one project fits, so a guess never picks between two.
    public static func match(name: String, projects: [String]) -> Int? {
        let meeting = plain(name)
        guard isUsable(meeting) else { return nil }
        let titles = projects.map(plain)
        if let same = titles.firstIndex(of: meeting) { return same }
        let inside = titles.indices
            .filter { isUsable(titles[$0]) && holds(meeting, phrase: titles[$0]) }
            .max { titles[$0].count < titles[$1].count }
        if let inside { return inside }
        let around = titles.indices.filter { holds(titles[$0], phrase: meeting) }
        return around.count == 1 ? around[0] : nil
    }
}

/// Build 405: the short brief before a meeting — what earlier notes say about it.
public enum MeetingBrief {
    /// The most lines a brief has.
    public static let most = 3
    /// A line longer than this is cut at a word, with "…".
    static let longest = 110

    /// Up to three lines from earlier notes that mention the meeting's name or its project's
    /// name. Plain text search, no model: the newest notes first, one line from each note
    /// before a second line from any, each line as "Note title: what it says".
    ///
    /// Left out: headings, the line that is only the name itself, notes of the Templates kind
    /// are the caller's to leave out, and the project's own note says its own name everywhere,
    /// so it is searched for the meeting's name only.
    public static func lines(for name: String, project: String? = nil, in notes: [Note]) -> [String] {
        let meeting = MeetingProject.plain(name)
        let projectPlain = project.map(MeetingProject.plain) ?? ""
        let needles = [meeting, projectPlain].filter(MeetingProject.isUsable)
        guard !needles.isEmpty else { return [] }
        let newest = notes.sorted { ($0.modifiedAt ?? .distantPast, $1.relativePath) > ($1.modifiedAt ?? .distantPast, $0.relativePath) }
        var found: [[String]] = []
        for note in newest {
            let own = MeetingProject.plain(note.title) == projectPlain && !projectPlain.isEmpty
            let wanted = own ? needles.filter { $0 != projectPlain } : needles
            guard !wanted.isEmpty else { continue }
            // A cheap look first: most notes say nothing about it.
            let whole = MeetingProject.plain(note.body)
            guard wanted.contains(where: { MeetingProject.holds(whole, phrase: $0) }) else { continue }
            var mine: [String] = []
            for raw in note.body.split(whereSeparator: \.isNewline) {
                guard let said = readable(String(raw)) else { continue }
                let plain = MeetingProject.plain(said)
                guard let needle = wanted.first(where: { MeetingProject.holds(plain, phrase: $0) }),
                      plain.count >= needle.count + 6 else { continue }
                let line = "\(note.title): \(cut(said))"
                if !mine.contains(line) { mine.append(line) }
                if mine.count == most { break }
            }
            if !mine.isEmpty { found.append(mine) }
        }
        var lines: [String] = []
        for round in 0..<most {
            for mine in found where round < mine.count && lines.count < most && !lines.contains(mine[round]) {
                lines.append(mine[round])
            }
        }
        return lines
    }

    /// A line of a note as plain words: no bullet, no tick box, no link brackets. Nil for a
    /// heading, a rule, a table line or an empty line.
    static func readable(_ raw: String) -> String? {
        var line = raw.trimmingCharacters(in: .whitespaces)
        guard !line.isEmpty, !line.hasPrefix("#"), !line.hasPrefix("---"), !line.hasPrefix("|"), !line.hasPrefix("```") else { return nil }
        for start in ["- [ ] ", "- [x] ", "- [X] ", "* [ ] ", "- ", "* ", "> "] where line.hasPrefix(start) {
            line = String(line.dropFirst(start.count))
            break
        }
        for mark in ["[[", "]]", "**"] { line = line.replacingOccurrences(of: mark, with: "") }
        line = line.trimmingCharacters(in: .whitespaces)
        return line.isEmpty ? nil : line
    }

    static func cut(_ line: String) -> String {
        guard line.count > longest else { return line }
        let head = String(line.prefix(longest))
        if let space = head.lastIndex(where: { $0.isWhitespace }) {
            return head[..<space].trimmingCharacters(in: .whitespaces) + "…"
        }
        return head + "…"
    }
}
