import Foundation

/// One task line in a markdown note, NotePlan style:
/// `- [ ] Call the bank #finance !! >2026-09-10T14:30 @done(2026-09-05 10:00) ^t3fa2c1`
/// Indented task lines below another task are its subtasks.
public struct TaskItem: Equatable, Sendable {
    public enum Status: String, CaseIterable, Sendable {
        case open = " "
        case done = "x"
        case cancelled = "-"
        case scheduled = ">"
    }

    public var status: Status
    /// Task text with markers removed. `#tags` stay in the title on purpose so they round-trip.
    public var title: String
    public var dueDate: DateOnly?
    /// Optional time on the due date (`>2026-09-10T14:30`).
    public var dueTime: TimeOfDay?
    /// 0 = none, 1 = `!`, 2 = `!!`, 3 = `!!!`.
    public var priority: Int
    /// The raw content of `@done(...)`, e.g. `2026-09-05 10:00`.
    public var doneStamp: String?
    /// Tags found in the title, without `#`.
    public var tags: [String]
    /// `@repeat(weekly)`: when the task is completed, a new open copy is created for the next date.
    public var repeatRule: RepeatRule? {
        didSet {
            unreadRepeat = nil
            if repeatRule != oldValue { repeatDay = nil }
        }
    }
    /// The day of the month a monthly or yearly repeat really wants, when the month it is in is
    /// too short for it (audit finding 41): due 28 February, wanted the 31st. Written as a
    /// second mark behind the rule, `@repeat(monthly) @repeat(day 31)`, so the rule itself stays
    /// as he typed it, and a build that does not know the second mark reads the first as ever.
    /// Only true while the date stands on the last day of a too short month (`wantedRepeatDay`).
    public var repeatDay: Int?
    /// The words inside an `@repeat(…)` this build cannot read (a rule a newer build wrote).
    /// They are written back exactly as they were, so an older build never drops a newer
    /// build's repeat when it rewrites the line (build 316). Choosing a repeat, or
    /// **Does not repeat**, replaces them.
    public private(set) var unreadRepeat: String?
    /// `~45m`: how long the task takes, in minutes (build 248). Nil when no time is written.
    public var minutes: Int?
    /// `@since(2026-11-01)`: the day a waiting line started waiting (build 279). Nil when none is
    /// written. A task line has no creation date, so this is the only way to know "waited five
    /// days", and a guess would be a lie.
    public var since: DateOnly?
    /// `@deadline(2026-11-20)`: the day it must be finished by, besides the day he plans to do
    /// it (`dueDate`) (build 316). Moving the do-day never moves it. Not sent to Reminders; a mark a
    /// build 315 device left in a reminder's title is kept there (`SyncEngine.apply(task:to:)`).
    public var deadline: DateOnly?
    /// `@place(Home|59.3294,18.0686|arrive)`: a place the reminder rings at (round 350). Never
    /// part of a reminder's title; the sync writes it as a location alarm.
    public var place: ReminderPlace?
    /// A `@place(...)` this build cannot read, written back exactly as it was.
    public private(set) var unreadPlace: String?
    /// `@person(Anna Svensson)`: the person the task is about (round 350).
    public var person: String?
    /// `@who(Anna)`: who is responsible for the task in a shared project (build 361). Sent to
    /// Reminders as the first line of the reminder's notes, `Who: Anna`.
    public var who: String?
    /// `@moved(5)`: how many times the do-day was moved to a later day (round 350, pick 48). Nil
    /// when never. Counted by `settingDue`; never sent to Reminders, since it is not in the title.
    public var moved: Int?
    /// `@snooze(2026-11-24)`: an Inbox line put aside until that day (round 350). It is out of the
    /// Inbox list and its counts until the day comes. Not sent to Reminders.
    public var snooze: DateOnly?
    /// Stable id without the caret, e.g. `t3fa2c1`. Assigned on first sync.
    public var id: String?
    public var indent: String
    public var bullet: String
    /// Index of the line inside the note body (0-based).
    public var lineIndex: Int
    /// How many tasks with the same words stand above this one in its note: 0 for nearly every
    /// task. It tells two lines with the same words apart (`TaskRef.id`).
    public var twin = 0
    /// Line index of the parent task when this line is indented below another task.
    public var parentLineIndex: Int?

    public init(status: Status = .open,
                title: String,
                dueDate: DateOnly? = nil,
                dueTime: TimeOfDay? = nil,
                priority: Int = 0,
                doneStamp: String? = nil,
                tags: [String] = [],
                repeatRule: RepeatRule? = nil,
                minutes: Int? = nil,
                id: String? = nil,
                indent: String = "",
                bullet: String = "-",
                lineIndex: Int = -1,
                parentLineIndex: Int? = nil,
                since: DateOnly? = nil,
                deadline: DateOnly? = nil,
                place: ReminderPlace? = nil,
                person: String? = nil,
                moved: Int? = nil,
                snooze: DateOnly? = nil,
                who: String? = nil) {
        self.status = status
        self.title = title
        self.dueDate = dueDate
        self.dueTime = dueTime
        self.priority = min(max(priority, 0), 3)
        self.doneStamp = doneStamp
        self.tags = tags
        self.repeatRule = repeatRule
        self.minutes = minutes.flatMap { $0 > 0 ? $0 : nil }
        self.id = id
        self.indent = indent
        self.bullet = bullet
        self.lineIndex = lineIndex
        self.parentLineIndex = parentLineIndex
        self.since = since
        self.deadline = deadline
        self.place = place
        self.person = person
        self.who = who
        self.moved = moved.flatMap { $0 > 0 ? $0 : nil }
        self.snooze = snooze
    }

    public var isDone: Bool { status == .done || status == .cancelled }

    public var isSubtask: Bool { parentLineIndex != nil }

    /// Nesting depth from the indentation: two spaces (or a tab, counted as four) per level.
    public var indentLevel: Int {
        var width = 0
        for ch in indent { width += ch == "\t" ? 4 : 1 }
        return width / 2
    }

    /// The due moment as a Date, when a date is set.
    public func dueMoment(calendar: Calendar = DateOnly.calendar) -> Date? {
        dueDate?.date(at: dueTime, calendar: calendar)
    }

    public var doneDate: Date? {
        guard let doneStamp else { return nil }
        return DoneStamp.date(from: doneStamp)
    }

    public mutating func markDone(at date: Date = Date()) {
        status = .done
        doneStamp = DoneStamp.string(from: date)
    }

    public mutating func markOpen() {
        status = .open
        doneStamp = nil
    }

    public mutating func markCancelled() {
        status = .cancelled
        doneStamp = nil
    }

    /// For a repeating task that was just completed: the next open copy, without an id, due on
    /// the next date after the old due date (or after the completion day when it had none).
    ///
    /// Build 316: a rule that **counts from the day it is finished** starts at the completion
    /// day, whatever date the task had. A **deadline** keeps its distance to the do-day (do on
    /// Tuesday, in by Friday stays so); a task with a deadline and no do-day gets the next
    /// deadline and still no do-day.
    public func nextOccurrence(completedOn day: DateOnly, calendar: Calendar = DateOnly.calendar) -> TaskItem? {
        guard let rule = repeatRule else { return nil }
        func following(_ start: DateOnly) -> DateOnly {
            // Audit finding 41: a month too short for the wanted day does not change the wish.
            let wanted = rule.keepsDayOfMonth ? (wantedRepeatDay ?? start.day) : nil
            func step(_ from: DateOnly) -> DateOnly {
                let next = rule.next(after: from, calendar: calendar)
                guard let wanted else { return next }
                return DateOnly(year: next.year, month: next.month,
                                day: min(wanted, RepeatRule.daysIn(month: next.month, year: next.year)))
            }
            var next = step(start)
            var guardCount = 0
            while next <= day && guardCount < 400 {
                next = step(next)
                guardCount += 1
            }
            wantedDay = wanted
            return next
        }
        var wantedDay: Int?
        var copy = self
        copy.twin = 0
        copy.status = .open
        copy.doneStamp = nil
        copy.id = nil
        if let deadline, dueDate == nil {
            copy.deadline = following(rule.afterDone ? day : deadline)
        } else {
            let next = following(rule.afterDone ? day : (dueDate ?? day))
            copy.dueDate = next
            if let deadline, let dueDate {
                copy.deadline = next.adding(days: max(0, dueDate.days(until: deadline, calendar: calendar)), calendar: calendar)
            }
        }
        // Written only when the new date is too short for it (`wantedRepeatDay`).
        copy.repeatDay = wantedDay
        copy.repeatDay = copy.wantedRepeatDay
        // A new copy has not started waiting (build 279).
        copy.since = nil
        copy.moved = nil
        copy.snooze = nil
        copy.lineIndex = -1
        return copy
    }

    /// True when `line` is the line for next time exactly as ticking this task wrote it.
    func madeNextTime(_ line: String, calendar: Calendar = DateOnly.calendar) -> Bool {
        guard status == .done, let doneDate, var there = TaskParser.parse(line: line), !there.isDone,
              var next = nextOccurrence(completedOn: DateOnly(doneDate, calendar: calendar), calendar: calendar) else { return false }
        there.id = nil
        next.id = nil
        return there.serialized == next.serialized
    }

    /// `repeatDay` while it means something: the rule goes by the day of the month, and the date
    /// is the last day of a month that does not have that day. A date moved by hand ends it.
    var wantedRepeatDay: Int? {
        guard let repeatDay, repeatDay <= 31, let repeatRule, repeatRule.keepsDayOfMonth,
              let date = dueDate ?? deadline, date.day < repeatDay,
              date.day == RepeatRule.daysIn(month: date.month, year: date.year) else { return nil }
        return repeatDay
    }

    /// The canonical markdown line for this task.
    public var serialized: String {
        // Build 425: a task is one line. A line break in pasted words cut it in two, and the
        // date and the `^t` id went to the second half.
        let breaks = CharacterSet(charactersIn: "\n\r")
        let words = title.rangeOfCharacter(from: breaks) == nil ? title
            : title.components(separatedBy: breaks).map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }.joined(separator: " ")
        var parts: [String] = [words.trimmingCharacters(in: .whitespaces)]
        if priority > 0 { parts.append(String(repeating: "!", count: priority)) }
        if let minutes, let token = TaskTime.token(minutes) { parts.append(token) }
        if let dueDate { parts.append(">\(dueDate)" + (dueTime.map { "T\($0)" } ?? "")) }
        if let repeatRule {
            parts.append("@repeat(\(repeatRule))")
            if let day = wantedRepeatDay { parts.append("@repeat(day \(day))") }
        } else if let unreadRepeat {
            parts.append("@repeat(\(unreadRepeat))")
        }
        if let since { parts.append("@since(\(since))") }
        if let deadline { parts.append("@deadline(\(deadline))") }
        if let place {
            parts.append("@place(\(place.markerText))")
        } else if let unreadPlace {
            parts.append("@place(\(unreadPlace))")
        }
        if let person { parts.append("@person(\(person))") }
        if let who { parts.append("@who(\(who))") }
        if let moved, moved > 0 { parts.append("@moved(\(moved))") }
        if let snooze { parts.append("@snooze(\(snooze))") }
        if let doneStamp { parts.append("@done(\(doneStamp))") }
        if let id { parts.append("^\(id)") }
        return "\(indent)\(bullet) [\(status.rawValue)] \(parts.joined(separator: " "))"
    }

    public static func makeID() -> String {
        let hex = "0123456789abcdef"
        var out = "t"
        for _ in 0..<6 { out.append(hex.randomElement()!) }
        return out
    }

    /// **The same id on every device** (build 342). When two devices sync the same minute and both
    /// find a task without an id, a random id made each write a different line, iCloud saw two
    /// versions of the note, and he got "was changed on two devices" with nothing really changed
    /// (Inbox, 20 Nov 2026). This id comes from `key` (the note's path and the task's words), so
    /// both devices write the very same line. Taken ids are stepped past the same way everywhere.
    public static func steadyID(for key: String, avoiding taken: Set<String>) -> String {
        var round = 0
        while true {
            let seed = round == 0 ? key : "\(key)\n#\(round)"
            var hash: UInt64 = 0xcbf29ce484222325
            for byte in seed.utf8 {
                hash ^= UInt64(byte)
                hash = hash &* 0x100000001b3
            }
            let id = "t" + String(format: "%06x", Int(hash & 0xffffff))
            if !taken.contains(id) { return id }
            round += 1
        }
    }

    /// This task with the words of a repeat this build cannot read, kept for writing back.
    func keepingUnreadPlace(_ words: String?) -> TaskItem {
        var copy = self
        copy.unreadPlace = words.flatMap { $0.trimmingCharacters(in: .whitespaces).isEmpty ? nil : $0 }
        return copy
    }

    func wantingRepeatDay(_ day: Int?) -> TaskItem {
        var copy = self
        copy.repeatDay = day
        copy.repeatDay = copy.wantedRepeatDay
        return copy
    }

    func keepingUnreadRepeat(_ words: String?) -> TaskItem {
        var copy = self
        copy.unreadRepeat = words.flatMap { $0.trimmingCharacters(in: .whitespaces).isEmpty ? nil : $0 }
        return copy
    }

    /// **A task with a repeat that build 315 cannot read gets its `^id` at once** (build 316).
    ///
    /// A device still on 315 reads `@repeat(mon,wed,fri)`, `weekdays`, `monthend` and
    /// `… after done` as no repeat. Its sync gives every task without an id one, and rewrites
    /// the line to do so — without the repeat. A line that already carries an id is not
    /// rewritten by that step, so the id is written together with the repeat.
    /// `taken` are the ids already in use, so the new one is no copy of another.
    ///
    /// Build 425: `place` is the note the line is written into. With it the id is worked out
    /// from the note, the words and the date (`steadyID`), so two devices that write the same
    /// next line (both saw the same tick in Reminders) write the very same line. Without it
    /// the id is a random one, as before. Either is an ordinary `^t` id to builds 419–424.
    public func withIDForNewRepeat(avoiding taken: @autoclosure () -> Set<String> = [], in place: String? = nil) -> TaskItem {
        guard id == nil, let rule = repeatRule, rule.isNewInBuild316 else { return self }
        let used = taken()
        var copy = self
        if let place {
            let day = (dueDate ?? deadline)?.description ?? ""
            // One Unicode form: a Mac and an iPhone may spell "é" in a path in two ways.
            let key = "\(place)\n\(title)\n\(day)\nrepeat".precomposedStringWithCanonicalMapping
            copy.id = TaskItem.steadyID(for: key, avoiding: used)
            return copy
        }
        var fresh = TaskItem.makeID()
        while used.contains(fresh) { fresh = TaskItem.makeID() }
        copy.id = fresh
        return copy
    }
}

/// How often a task comes back: every N days, weeks, months or years — and, since build 316,
/// on chosen weekdays, on the last day of the month, or counted from the day it is finished.
///
/// In the file it is one word in `@repeat(…)`:
/// `daily`, `weekly`, `2w`, `3m` (as before), `mon,wed,fri`, `weekdays` (Monday to Friday),
/// `monthend`, and `10d after done` for a rule that counts from the day the task is ticked.
public struct RepeatRule: Equatable, Sendable, CustomStringConvertible {
    public enum Unit: String, Sendable, CaseIterable {
        case day = "d", week = "w", month = "m", year = "y"
    }

    public var count: Int
    public var unit: Unit
    /// The chosen weekdays, 1 = Monday … 7 = Sunday, in order. Empty for every other rule.
    /// With days chosen, `count` is 1 and `unit` is `.week`.
    public private(set) var weekdays: [Int] = []
    /// True for "the last day of the month". `count` is 1 and `unit` is `.month`.
    public private(set) var monthEnd = false
    /// "Count from the day I finish it": the next date is counted from the day the task was
    /// ticked, not from the date it had. Only for the every-N rules.
    public var afterDone = false {
        didSet { if !weekdays.isEmpty || monthEnd { afterDone = false } }
    }

    public init(count: Int = 1, unit: Unit, afterDone: Bool = false) {
        self.count = max(1, count)
        self.unit = unit
        self.afterDone = afterDone
    }

    /// On these weekdays (1 = Monday … 7 = Sunday). Nil when none is valid. All seven is
    /// simply every day.
    public init?(weekdays: [Int]) {
        let days = Array(Set(weekdays.filter { (1...7).contains($0) })).sorted()
        guard !days.isEmpty else { return nil }
        if days.count == 7 {
            self.init(unit: .day)
        } else {
            self.init(unit: .week)
            self.weekdays = days
        }
    }

    /// The last day of every month.
    public static var lastDayOfMonth: RepeatRule {
        var rule = RepeatRule(unit: .month)
        rule.monthEnd = true
        return rule
    }

    /// Monday to Friday.
    public static var workingDays: RepeatRule { RepeatRule(weekdays: [1, 2, 3, 4, 5])! }

    /// True for the rules build 315 reads as "no repeat": chosen weekdays, the month's last
    /// day, and counting from the day of finishing.
    public var isNewInBuild316: Bool { !weekdays.isEmpty || monthEnd || afterDone }

    /// True for the every-N rules, the only ones that can count from the day of finishing.
    public var canCountFromDone: Bool { weekdays.isEmpty && !monthEnd }

    /// True for the rules that go by the day of the month: every N months or years.
    var keepsDayOfMonth: Bool { canCountFromDone && !afterDone && (unit == .month || unit == .year) }

    static func daysIn(month: Int, year: Int) -> Int {
        switch month {
        case 2: return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 ? 29 : 28
        case 4, 6, 9, 11: return 30
        default: return 31
        }
    }

    static let dayNames = ["mon", "tue", "wed", "thu", "fri", "sat", "sun"]
    /// "Mon" … "Sun", for buttons; index 0 is Monday.
    public static let dayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    private static let dayWords: [String: Int] = [
        "mon": 1, "monday": 1, "tue": 2, "tues": 2, "tuesday": 2, "wed": 3, "wednesday": 3,
        "thu": 4, "thur": 4, "thurs": 4, "thursday": 4, "fri": 5, "friday": 5,
        "sat": 6, "saturday": 6, "sun": 7, "sunday": 7,
    ]

    /// Accepts `daily`, `weekly`, `monthly`, `yearly`, `2w`, `3 months`, `every 2 weeks` (as
    /// always), and `mon,wed,fri`, `weekdays`, `monthend`, each every-N form followed by
    /// ` after done`. Typed after weekdays or `monthend`, ` after done` means nothing and is
    /// left out; the rule itself is kept.
    public init?(_ text: String) {
        var t = text.lowercased().trimmingCharacters(in: .whitespaces)
        if t.hasPrefix("every ") { t = String(t.dropFirst(6)) }
        var afterDone = false
        for suffix in [" after done", " after-done", " afterdone"] where t.hasSuffix(suffix) {
            t = String(t.dropLast(suffix.count)).trimmingCharacters(in: .whitespaces)
            afterDone = true
        }
        switch t {
        case "daily", "day", "days": self.init(unit: .day, afterDone: afterDone); return
        case "weekly", "week", "weeks": self.init(unit: .week, afterDone: afterDone); return
        case "monthly", "month", "months": self.init(unit: .month, afterDone: afterDone); return
        case "yearly", "annually", "year", "years": self.init(unit: .year, afterDone: afterDone); return
        default: break
        }
        switch t {
        case "weekdays", "workdays", "working days":
            self = .workingDays; return
        case "monthend", "month-end", "month end", "last day of month", "last day of the month", "eom":
            self = .lastDayOfMonth; return
        default: break
        }
        let words = t.split(whereSeparator: { $0 == "," || $0 == " " || $0 == "+" }).map(String.init)
        let days = words.compactMap { Self.dayWords[$0] }
        if !words.isEmpty, days.count == words.count, let rule = RepeatRule(weekdays: days) {
            self = rule; return
        }
        let digits = t.prefix { $0.isNumber }
        let rest = t.dropFirst(digits.count).trimmingCharacters(in: .whitespaces)
        guard let n = Int(digits), n > 0 else { return nil }
        let unit: Unit?
        switch rest {
        case "d", "day", "days": unit = .day
        case "w", "wk", "week", "weeks": unit = .week
        case "m", "mo", "month", "months": unit = .month
        case "y", "yr", "year", "years": unit = .year
        default: unit = nil
        }
        guard let unit else { return nil }
        self.init(count: n, unit: unit, afterDone: afterDone)
    }

    public var description: String {
        if monthEnd { return "monthend" }
        if weekdays == [1, 2, 3, 4, 5] { return "weekdays" }
        if !weekdays.isEmpty { return weekdays.map { Self.dayNames[$0 - 1] }.joined(separator: ",") }
        var base = "\(count)\(unit.rawValue)"
        if count == 1 {
            switch unit {
            case .day: base = "daily"
            case .week: base = "weekly"
            case .month: base = "monthly"
            case .year: base = "yearly"
            }
        }
        return afterDone ? base + " after done" : base
    }

    /// "Every 2 weeks", for menus.
    public var label: String {
        if monthEnd { return "Last day of the month" }
        if weekdays == [1, 2, 3, 4, 5] { return "Every working day" }
        if !weekdays.isEmpty { return "Every " + weekdays.map { Self.dayLabels[$0 - 1] }.joined(separator: ", ") }
        if afterDone {
            let word: String
            switch unit {
            case .day: word = "day"
            case .week: word = "week"
            case .month: word = "month"
            case .year: word = "year"
            }
            return "\(count) \(word)\(count == 1 ? "" : "s") after it is done"
        }
        switch (count, unit) {
        case (1, .day): return "Every day"
        case (1, .week): return "Every week"
        case (1, .month): return "Every month"
        case (1, .year): return "Every year"
        case (let n, .day): return "Every \(n) days"
        case (let n, .week): return "Every \(n) weeks"
        case (let n, .month): return "Every \(n) months"
        case (let n, .year): return "Every \(n) years"
        }
    }

    public func next(after date: DateOnly, calendar: Calendar = DateOnly.calendar) -> DateOnly {
        if !weekdays.isEmpty {
            // The next chosen weekday strictly after the date.
            var day = date
            for _ in 0..<7 {
                day = day.adding(days: 1, calendar: calendar)
                if weekdays.contains(PlainDate.isoWeekday(day, calendar)) { return day }
            }
            return day
        }
        if monthEnd {
            // The end of this month when the date is before it, else the end of the next.
            let thisEnd = Self.lastDay(year: date.year, month: date.month, calendar: calendar)
            if date < thisEnd { return thisEnd }
            let month = date.month == 12 ? 1 : date.month + 1
            return Self.lastDay(year: date.month == 12 ? date.year + 1 : date.year, month: month, calendar: calendar)
        }
        let component: Calendar.Component
        switch unit {
        case .day: component = .day
        case .week: component = .weekOfYear
        case .month: component = .month
        case .year: component = .year
        }
        guard let base = date.date(calendar: calendar),
              let shifted = calendar.date(byAdding: component, value: count, to: base) else { return date }
        return DateOnly(shifted, calendar: calendar)
    }

    private static func lastDay(year: Int, month: Int, calendar: Calendar) -> DateOnly {
        let first = DateOnly(year: year, month: month, day: 1)
        guard let date = first.date(calendar: calendar),
              let range = calendar.range(of: .day, in: .month, for: date) else { return first }
        return DateOnly(year: year, month: month, day: range.count)
    }
}

/// A task's deadline in words (build 316): how far away it is from a day.
public enum TaskDeadline {
    /// Days from `today` to the deadline: 0 on the day, negative when it has passed.
    public static func daysLeft(until deadline: DateOnly, from today: DateOnly, calendar: Calendar = DateOnly.calendar) -> Int {
        today.days(until: deadline, calendar: calendar)
    }

    /// "3 days left", "1 day left", "Due today", "1 day late", "4 days late".
    public static func words(until deadline: DateOnly, from today: DateOnly, calendar: Calendar = DateOnly.calendar) -> String {
        let left = daysLeft(until: deadline, from: today, calendar: calendar)
        if left == 0 { return "Due today" }
        let n = abs(left)
        return "\(n) day\(n == 1 ? "" : "s") \(left > 0 ? "left" : "late")"
    }

    /// True on the deadline's own day and after it: the task stands on Today.
    public static func isPressing(_ deadline: DateOnly, on today: DateOnly) -> Bool { deadline <= today }

    /// **Late means passed** (build 424, one rule for a task and a project): true from the day
    /// after the deadline. On the day itself nothing is late yet, so "Due today" keeps the
    /// plain colour, as a project's "Deadline today" does.
    public static func hasPassed(_ deadline: DateOnly, on today: DateOnly) -> Bool { deadline < today }
}

public extension TaskItem {
    /// **The day that presses first** (build 325, his yes 2026-11-16): the do-day or the
    /// deadline, whichever is earlier. Overdue, **Due today**, the widgets, the weekly review
    /// and the shortcut answers all go by this day, so a passed deadline makes a task overdue
    /// even when its do-day is later, and a deadline today puts it under **Due today**.
    var pressingDay: DateOnly? {
        switch (dueDate, deadline) {
        case let (day?, last?): return min(day, last)
        case let (day?, nil): return day
        case let (nil, last?): return last
        default: return nil
        }
    }

    /// Overdue on `today`: the do-day or the deadline has passed.
    func isOverdue(on today: DateOnly) -> Bool { pressingDay.map { $0 < today } ?? false }

    /// Due on `day` itself (and not before): the earlier of do-day and deadline is that day.
    func isDue(on day: DateOnly) -> Bool { pressingDay == day }
}

public extension TaskItem {
    /// This task with another deadline, or none. The do-day and everything else stay.
    func settingDeadline(_ day: DateOnly?) -> TaskItem {
        var copy = self
        copy.deadline = day
        return copy
    }
}

public extension DateOnly {
    /// Whole days from this date to `other`; negative when `other` is earlier.
    func days(until other: DateOnly, calendar: Calendar = DateOnly.calendar) -> Int {
        // Build 425: counted from noon to noon. Where the clocks go forward at midnight a day
        // starts at one o'clock, and "tomorrow" counted from midnight came out as 0 days.
        guard let a = date(calendar: calendar), let b = other.date(calendar: calendar),
              let from = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: a),
              let to = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: b) else { return 0 }
        return calendar.dateComponents([.day], from: from, to: to).day ?? 0
    }
}

public enum TaskParser {
    static let lineRegex = try! NSRegularExpression(pattern: #"^(\s*)([-*+])\s+\[([ xX>\-])\](?:\s+(.*))?$"#)
    static let idRegex = try! NSRegularExpression(pattern: #"(?<!\S)\^(t[0-9a-f]{4,12})(?!\S)"#)
    static let doneRegex = try! NSRegularExpression(pattern: #"(?<!\S)@done\(([^)]*)\)"#)
    static let dueRegex = try! NSRegularExpression(pattern: #"(?<!\S)>(\d{4}-\d{2}-\d{2})(?:T(\d{1,2}:\d{2}))?(?!\S)"#)
    static let priorityRegex = try! NSRegularExpression(pattern: #"(?<!\S)(!{1,3})(?!\S)"#)
    static let repeatRegex = try! NSRegularExpression(pattern: #"(?<!\S)@repeat\(([^)]*)\)"#)
    /// `@since(2026-11-01)` (build 279), written like `@done(...)`.
    static let sinceRegex = try! NSRegularExpression(pattern: #"(?<!\S)@since\((\d{4}-\d{2}-\d{2})\)"#)
    /// `@deadline(2026-11-20)` (build 316), written like `@since(...)`.
    static let deadlineRegex = try! NSRegularExpression(pattern: #"(?<!\S)@deadline\((\d{4}-\d{2}-\d{2})\)"#)
    /// `@place(Name|lat,lon|arrive)` (round 350).
    static let placeRegex = try! NSRegularExpression(pattern: #"(?<!\S)@place\(([^)]*)\)"#)
    /// `@person(Anna Svensson)` (round 350).
    static let personRegex = try! NSRegularExpression(pattern: #"(?<!\S)@person\(([^)]*)\)"#)
    /// `@who(Anna)` (build 361).
    static let whoRegex = try! NSRegularExpression(pattern: #"(?<!\S)@who\(([^)]*)\)"#)
    /// `@moved(5)` (round 350), written like `@since(...)`.
    static let movedRegex = try! NSRegularExpression(pattern: #"(?<!\S)@moved\((\d{1,3})\)"#)
    /// `@snooze(2026-11-24)` (round 350), written like `@since(...)`.
    static let snoozeRegex = try! NSRegularExpression(pattern: #"(?<!\S)@snooze\((\d{4}-\d{2}-\d{2})\)"#)
    static let tagRegex = try! NSRegularExpression(pattern: #"(?<!\S)#([\p{L}\p{N}_/\-]+)"#)

    /// Parses a single line. Returns nil when the line is not a task.
    public static func parse(line: String, lineIndex: Int = -1) -> TaskItem? {
        let ns = line as NSString
        guard let m = lineRegex.firstMatch(in: line, range: NSRange(location: 0, length: ns.length)) else { return nil }
        let indent = ns.substring(with: m.range(at: 1))
        let bullet = ns.substring(with: m.range(at: 2))
        let mark = ns.substring(with: m.range(at: 3)).lowercased()
        var rest = m.range(at: 4).location == NSNotFound ? "" : ns.substring(with: m.range(at: 4))
        let status = TaskItem.Status(rawValue: mark) ?? .open

        var id: String?
        var doneStamp: String?
        var dueDate: DateOnly?
        var dueTime: TimeOfDay?
        var priority = 0
        var repeatRule: RepeatRule?
        var unreadRepeat: String?
        var minutes: Int?
        var since: DateOnly?
        var deadline: DateOnly?
        var place: ReminderPlace?
        var unreadPlace: String?
        var person: String?
        var who: String?
        var moved: Int?
        var snooze: DateOnly?

        rest = extract(idRegex, from: rest) { id = $0 }
        rest = extract(doneRegex, from: rest) { doneStamp = $0.trimmingCharacters(in: .whitespaces) }
        // The first one written counts. Words this build cannot read are kept as they are.
        // Behind the rule there may be the day it really wants (audit finding 41).
        // or before it: he may type the two in either order. `extract` goes from the last to the first.
        var repeatDay: Int?
        var loneDay: String?
        rest = extract(repeatRegex, from: rest) {
            if let day = wantedDay(in: $0) {
                repeatDay = day
                loneDay = $0
                return
            }
            repeatRule = RepeatRule($0)
            unreadRepeat = repeatRule == nil ? $0 : nil
        }
        if repeatRule == nil, unreadRepeat == nil { unreadRepeat = loneDay }
        rest = extract(sinceRegex, from: rest) { since = DateOnly($0) }
        rest = extract(deadlineRegex, from: rest) { deadline = DateOnly($0) ?? deadline }
        rest = extract(placeRegex, from: rest) {
            place = ReminderPlace(marker: $0)
            unreadPlace = place == nil ? $0 : nil
        }
        rest = extract(personRegex, from: rest) { person = PersonName.clean($0) ?? person }
        rest = extract(whoRegex, from: rest) { who = SharedTasks.cleanName($0) ?? who }
        rest = extract(movedRegex, from: rest) { moved = Int($0) ?? moved }
        rest = extract(snoozeRegex, from: rest) { snooze = DateOnly($0) ?? snooze }
        let restNS = rest as NSString
        // Build 425: with two dates on the line, the LAST one is the task's day, and the other
        // stays among the words. A rewrite puts the day after the words, so the first one
        // (builds up to 424) changed places with the other at every rewrite, and the task's
        // day with it. A date that is no day (`>2026-13-01`) stays a word too.
        if let due = dueRegex.matches(in: rest, range: NSRange(location: 0, length: restNS.length))
            .last(where: { DateOnly(restNS.substring(with: $0.range(at: 1))) != nil }) {
            dueDate = DateOnly(restNS.substring(with: due.range(at: 1)))
            if due.range(at: 2).location != NSNotFound {
                dueTime = TimeOfDay(restNS.substring(with: due.range(at: 2)))
            }
            rest = restNS.replacingCharacters(in: due.range, with: " ")
        }
        rest = extract(priorityRegex, from: rest) { priority = max(priority, $0.count) }
        rest = extractTime(from: rest) { minutes = minutes ?? $0 }

        let title = collapseWhitespace(rest)
        let tags = allCaptures(tagRegex, in: title)
        return TaskItem(status: status, title: title, dueDate: dueDate, dueTime: dueTime, priority: priority,
                        doneStamp: doneStamp, tags: tags, repeatRule: repeatRule, minutes: minutes, id: id,
                        indent: indent, bullet: bullet, lineIndex: lineIndex, since: since, deadline: deadline,
                        place: place, person: person, moved: moved, snooze: snooze, who: who)
            .keepingUnreadRepeat(unreadRepeat)
            .keepingUnreadPlace(unreadPlace)
            .wantingRepeatDay(repeatDay)
    }

    /// 31 out of "day 31"; nil for any other words.
    private static func wantedDay(in words: String?) -> Int? {
        guard let words = words?.trimmingCharacters(in: .whitespaces).lowercased(), words.hasPrefix("day "), let day = Int(words.dropFirst(4).trimmingCharacters(in: .whitespaces)), (29...31).contains(day) else { return nil }
        return day
    }

    /// Parses every task line in a body, ignoring fenced code blocks. Indented tasks below another
    /// task get that task as `parentLineIndex`; a heading ends the nesting.
    public static func parse(text: String) -> [TaskItem] {
        var result: [TaskItem] = []
        var inFence = false
        var stack: [(level: Int, lineIndex: Int)] = []
        var sameWords: [String: Int] = [:]
        for (i, line) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~") {
                inFence.toggle()
                continue
            }
            if inFence { continue }
            if trimmed.hasPrefix("#"), Note.isHeading(String(line)) {
                stack.removeAll()
                continue
            }
            guard var task = parse(line: String(line), lineIndex: i) else { continue }
            let level = task.indentLevel
            while let top = stack.last, top.level >= level { stack.removeLast() }
            task.parentLineIndex = stack.last?.lineIndex
            stack.append((level, i))
            task.twin = sameWords[task.title, default: 0]
            sameWords[task.title] = task.twin + 1
            result.append(task)
        }
        return result
    }

    /// Re-parses a serialized task so derived fields (tags, title) are consistent.
    public static func normalized(_ task: TaskItem) -> TaskItem {
        parse(line: task.serialized, lineIndex: task.lineIndex) ?? task
    }

    // MARK: Helpers

    private static func extract(_ regex: NSRegularExpression, from text: String, _ found: (String) -> Void) -> String {
        let ns = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        guard !matches.isEmpty else { return text }
        var out = ns
        for m in matches.reversed() {
            found(ns.substring(with: m.range(at: 1)))
            out = out.replacingCharacters(in: m.range, with: " ") as NSString
        }
        return out as String
    }

    /// Lifts every `~45m` out of the text. The first one counts; a second is dropped rather
    /// than left in the title, the way a second date would be. A bare `~` is left alone.
    private static func extractTime(from text: String, _ found: (Int) -> Void) -> String {
        let ns = text as NSString
        let matches = TaskTime.regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        var out = ns
        var values: [Int] = []
        for m in matches.reversed() {
            guard let value = TaskTime.minutes(inMatch: m, of: ns) else { continue }
            values.append(value)
            out = out.replacingCharacters(in: m.range, with: " ") as NSString
        }
        if let first = values.last { found(first) }
        return out as String
    }

    private static func allCaptures(_ regex: NSRegularExpression, in text: String) -> [String] {
        let ns = text as NSString
        return regex.matches(in: text, range: NSRange(location: 0, length: ns.length)).map { ns.substring(with: $0.range(at: 1)) }
    }

    static func collapseWhitespace(_ s: String) -> String {
        s.split(whereSeparator: { $0 == " " || $0 == "\t" }).joined(separator: " ")
    }
}
