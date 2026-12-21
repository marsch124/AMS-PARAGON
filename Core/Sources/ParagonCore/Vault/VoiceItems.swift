import Foundation

/// Build 371: **what was said, sorted** — the page after Stop lists each thing heard as an
/// **Action**, a **Meeting** or a **Note**, with a press to change the kind and **Create**.
///
/// His words, 2 December 2026: "The text gets analysed and divided into notes, actions,
/// meetings … For each of these items, I get the choice to create actions, meetings or notes."
/// The picture he approved ("this is how it's going to work") is kept in
/// `Obsidian/Claude Code/Pictures/PARAGON Record a Thought – after Stop.html`.
///
/// **Nothing is lost when he never looks:** the actions are filed in the Inbox at Stop, as
/// before (a locked phone, a page closed with Done). **Create** on an action that is already
/// in the Inbox only confirms it; changing it to a meeting or a note takes it out of the Inbox
/// when that is created. Meetings and notes are made only on **Create** (or **Create all**).
public struct VoiceItem: Equatable, Sendable, Identifiable {
    public enum Kind: String, CaseIterable, Sendable {
        case action, meeting, note

        public var title: String {
            switch self {
            case .action: return "Action"
            case .meeting: return "Meeting"
            case .note: return "Note"
            }
        }
    }

    public var id: Int
    /// The words of the item: the task, what the meeting is, the note's title.
    public var text: String
    public var kind: Kind
    /// For a meeting: when, in the words said ("Thursday at 10"). Empty when none was said.
    public var when: String
    /// It came as a task, so it is in the Inbox (or today's note) already.
    public var filedAsTask: Bool
    public var created: Bool
    /// Build 381 (his idea): **Skip** — not made, folded to one line, left out of Create all.
    /// An action that is already in the Inbox leaves it when the page closes.
    public var skipped: Bool = false
    /// Build 381: a small remark about the day ("slept 2 hours extra") — as a Note it goes as one
    /// line into today's daily note, not as a note of its own in Resources.
    public var diary: Bool = false
    /// Build 381: where the made thing is, for a press on its card: a note's path, or the day
    /// and time of a meeting.
    public var createdPath: String? = nil
    public var createdStart: Date? = nil

    public init(id: Int, text: String, kind: Kind, when: String = "", filedAsTask: Bool = false, created: Bool = false,
                diary: Bool = false) {
        self.id = id
        self.text = text
        self.kind = kind
        self.when = when
        self.filedAsTask = filedAsTask
        self.created = created
        self.diary = diary
    }

    /// Done with: made or skipped.
    public var settled: Bool { created || skipped }
}

public enum VoiceItems {
    /// The list for the page: the tasks filed first (in their order), then the meetings, then
    /// the notes. An item the model gave twice, or a meeting or note that only repeats a task,
    /// is shown once.
    public static func make(tasks: [String], meetings: [(what: String, when: String)], notes: [String],
                            diary: [String] = []) -> [VoiceItem] {
        var out: [VoiceItem] = []
        // A near repeat counts as seen too (2 Dec 2026, the first look: the model gave the task
        // "Water the plants" again as the meeting "water plants"): when the main words of one
        // are all among the main words of the other.
        func seen(_ text: String) -> Bool {
            let key = squeeze(text)
            if key.isEmpty { return true }
            let words = mainWords(text)
            return out.contains { item in
                if squeeze(item.text) == key { return true }
                let other = mainWords(item.text)
                guard !words.isEmpty, !other.isEmpty else { return false }
                return words.isSubset(of: other) || other.isSubset(of: words)
            }
        }
        // Build 375 (review): a task is hidden only when it is the same words as one before —
        // "Call Anna" and "Call Anna about the budget" are two tasks, both in the Inbox, so both
        // get a card.
        for task in tasks where !out.contains(where: { squeeze($0.text) == squeeze(task) }) && !squeeze(task).isEmpty {
            out.append(VoiceItem(id: out.count, text: clean(task), kind: .action, filedAsTask: true))
        }
        for meeting in meetings where !seen(meeting.what) {
            out.append(VoiceItem(id: out.count, text: clean(meeting.what), kind: .meeting,
                                 when: meeting.when.trimmingCharacters(in: .whitespacesAndNewlines)))
        }
        for note in notes where !seen(note) {
            out.append(VoiceItem(id: out.count, text: clean(note), kind: .note))
        }
        for line in diary where !seen(line) {
            out.append(VoiceItem(id: out.count, text: clean(line), kind: .note, diary: true))
        }
        return Array(out.prefix(15))
    }

    /// When a meeting starts, read from the words said with the same reader as the capture
    /// screens ("tomorrow 14:00", "Thursday at 10", "13 Dec 9:00"). Nil when no day was said:
    /// it is then put on today, as an all-day event, and the page says so before **Create**.
    public static func meetingStart(_ item: VoiceItem, today: DateOnly) -> PlainDate? {
        let words = item.when.isEmpty ? item.text : item.when
        // "at 10" alone is no time for PlainDate; "on Thursday at 10" is read whole.
        return PlainDate.read(words.hasPrefix("on ") || words.hasPrefix("next ") ? words : "on " + words, today: today)
            ?? PlainDate.read(words, today: today)
    }

    /// The small grey words beside the kind: where it goes, or when.
    ///
    /// Build 405: `project` = the project a meeting recorded from the calendar was filed in; an
    /// action already filed there says so.
    public static func whereLine(_ item: VoiceItem, today: DateOnly, intoToday: Bool, project: String? = nil) -> String {
        if item.created { return "Created" }
        if item.skipped { return "Skipped" }
        switch item.kind {
        case .action:
            if !intoToday, item.filedAsTask, let project, !project.isEmpty { return project }
            return intoToday ? "Today's note" : "Inbox"
        case .note:
            return item.diary ? "Today's note" : "Resources"
        case .meeting:
            guard let start = meetingStart(item, today: today) else { return "No day heard · today, all day" }
            let day = dayWords(start.date, today: today)
            return start.time.map { "\(day) · \($0.description)" } ?? "\(day) · all day"
        }
    }

    /// "Today", "Tomorrow", "Thu 4 Dec".
    public static func dayWords(_ date: DateOnly, today: DateOnly) -> String {
        if date == today { return "Today" }
        if date == today.adding(days: 1) { return "Tomorrow" }
        guard let d = date.date(calendar: WeekRef.calendar) else { return date.description }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_GB")
        f.calendar = WeekRef.calendar
        f.dateFormat = "EEE d MMM"
        return f.string(from: d)
    }

    /// The big button's words: "Create all 3"; nil when nothing is left to create.
    public static func createAllTitle(_ items: [VoiceItem]) -> String? {
        let left = items.filter { !$0.settled }.count
        return left == 0 ? nil : "Create all \(left)"
    }

    /// Build 408 (his pick): a card's Create button says what it makes.
    public static func createWords(_ kind: VoiceItem.Kind) -> String {
        "Create " + kind.title.lowercased()
    }

    /// Build 381 (his video: "Pick out the garbage and remind me to make the laundry" was ONE
    /// action): one task that names two things to do becomes two. Only at the plain joins people
    /// use for that; "Call Anna and Peter" stays one.
    public static func splitTasks(_ tasks: [String]) -> [String] {
        // Review of 381: only "… and remind me to …"; "and also" / "and then" split real
        // sentences wrongly ("Email Anna and also Peter about the trip").
        let joins = [", and remind me to ", " and remind me to "]
        var out: [String] = []
        for task in tasks {
            var parts = [task]
            for join in joins {
                parts = parts.flatMap { part -> [String] in
                    guard let r = part.range(of: join, options: .caseInsensitive) else { return [part] }
                    let first = String(part[..<r.lowerBound])
                    let second = String(part[r.upperBound...])
                    guard first.split(separator: " ").count >= 2, second.split(separator: " ").count >= 2 else { return [part] }
                    return [first, second]
                }
            }
            out += parts.map { part in
                let p = part.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: ",.")))
                return p.prefix(1).uppercased() + p.dropFirst()
            }
        }
        return out
    }

    /// The heading over the list: "What I heard · 4".
    public static func heading(_ items: [VoiceItem]) -> String {
        "What I heard · \(items.count)"
    }

    /// A note's title from its words: the first line, at most 60 letters, no characters a file
    /// name cannot hold.
    public static func noteTitle(_ text: String) -> String {
        let first = text.split(whereSeparator: \.isNewline).first.map(String.init) ?? text
        let safe = first.replacingOccurrences(of: "[/\\\\:#^\\[\\]|]", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
        guard safe.count > 60 else { return safe }
        return String(safe.prefix(60)).trimmingCharacters(in: .whitespaces)
    }

    static func clean(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static let smallWords: Set<String> = ["the", "a", "an", "to", "for", "of", "and", "my", "with", "at", "on", "in",
                                          "about", "some", "new", "den", "det", "en", "ett", "och", "att", "med", "till", "för", "på", "i"]

    /// The words that carry the meaning, lower case, without the small ones.
    static func mainWords(_ text: String) -> Set<String> {
        Set(text.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init).filter { !smallWords.contains($0) })
    }

    static func squeeze(_ text: String) -> String {
        text.lowercased().filter { $0.isLetter || $0.isNumber }
    }
}
