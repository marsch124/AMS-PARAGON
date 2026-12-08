import Foundation

/// Build 393 (his pick 24): **Where did it go?** One entry of the small log kept ON THIS DEVICE
/// (never in the notes folder): a thing he put away, when, and what is needed to put it back.
public struct PutAwayEntry: Codable, Equatable, Identifiable, Sendable {
    public enum Kind: String, Codable, Sendable {
        case done, someday, dropped, archived, deleted
    }

    public var id: String
    public var when: Date
    public var kind: Kind
    /// The task's words, or the note's title.
    public var title: String
    /// The note a task is in; for a note that was archived or deleted, the note's own old path.
    public var notePath: String
    public var noteTitle: String
    /// A task's `^t` id, when it had one.
    public var taskID: String?
    /// Archived: the path the note had before. Deleted: the same.
    public var originalPath: String?
    /// Archived: the kind the note had before (`ParaKind` raw value), and the status word it
    /// had (nil = none), so taking it out of the archive puts both back.
    public var originalKind: String?
    public var originalStatus: String?
    /// Archived: the note already had `sync: false` before (nil or false = it did not), so
    /// taking it out of the archive leaves that line alone and its tasks stay out of Reminders.
    public var originalSyncOff: Bool?

    public init(id: String = UUID().uuidString, when: Date, kind: Kind, title: String,
                notePath: String, noteTitle: String, taskID: String? = nil,
                originalPath: String? = nil, originalKind: String? = nil, originalStatus: String? = nil,
                originalSyncOff: Bool? = nil) {
        self.id = id
        self.when = when
        self.kind = kind
        self.title = title
        self.notePath = notePath
        self.noteTitle = noteTitle
        self.taskID = taskID
        self.originalPath = originalPath
        self.originalKind = originalKind
        self.originalStatus = originalStatus
        self.originalSyncOff = originalSyncOff
    }
}

/// What the page **Where did it go?** shows: newest first, at most 20 rows, the words of each.
public enum PutAwayRule {
    /// How many entries a device keeps, and how many the page shows.
    public static let kept = 50
    public static let shown = 20
    /// Deleted notes wait this long in Deleted.
    public static let deletedKeptDays = 30

    public struct Row: Equatable, Identifiable, Sendable {
        public let id: String
        public let kind: PutAwayEntry.Kind
        public let title: String
        /// "Done · today 14:20 · in Car"
        public let line: String
        public let canPutBack: Bool
    }

    /// The log after one more thing was put away: it first, no more than `kept` in all.
    public static func remembering(_ entry: PutAwayEntry, in log: [PutAwayEntry]) -> [PutAwayEntry] {
        Array(([entry] + log.filter { $0.id != entry.id }).prefix(kept))
    }

    public static func rows(_ log: [PutAwayEntry], now: Date, calendar: Calendar = DayWords.here,
                            canPutBack: (PutAwayEntry) -> Bool) -> [Row] {
        log.sorted { $0.when > $1.when }.prefix(shown).map { entry in
            Row(id: entry.id, kind: entry.kind, title: entry.title,
                line: line(for: entry, now: now, calendar: calendar), canPutBack: canPutBack(entry))
        }
    }

    public static func word(for kind: PutAwayEntry.Kind) -> String {
        switch kind {
        case .done: return "Done"
        case .someday: return "Someday"
        case .dropped: return "Dropped"
        case .archived: return "Archived"
        case .deleted: return "Deleted"
        }
    }

    /// "Done · today 14:20 · in Car", "Someday · yesterday · in Car", "Archived · Monday",
    /// "Deleted · Monday · kept 30 days".
    public static func line(for entry: PutAwayEntry, now: Date, calendar: Calendar = DayWords.here) -> String {
        var parts = [word(for: entry.kind), when(entry.when, now: now, calendar: calendar)]
        switch entry.kind {
        case .done, .someday, .dropped: parts.append("in \(entry.noteTitle)")
        case .deleted: parts.append("kept \(deletedKeptDays) days")
        case .archived: break
        }
        return parts.joined(separator: " \u{00B7} ")
    }

    /// "today 14:20", "yesterday", a weekday for the days before that this week, then the date.
    public static func when(_ date: Date, now: Date, calendar: Calendar = DayWords.here) -> String {
        let then = DateOnly(date, calendar: calendar)
        let today = DateOnly(now, calendar: calendar)
        let days = daysBetween(then, today, calendar: calendar)
        switch days {
        case ..<0, 0: return "today " + DayWords.time(date, calendar: calendar)
        case 1: return "yesterday"
        case 2...6: return DayWords.weekday(then)
        default: return DayWords.plain(then)
        }
    }

    private static func daysBetween(_ from: DateOnly, _ to: DateOnly, calendar: Calendar) -> Int {
        guard let a = from.date(calendar: calendar), let b = to.date(calendar: calendar) else { return 0 }
        return calendar.dateComponents([.day], from: a, to: b).day ?? 0
    }
}
