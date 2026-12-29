import Foundation

/// Build 423, "Alarms you can trust" (release R4 of the plan "idea to project").
///
/// Apple Reminders carries every alarm: it is the only way one rings on all his devices with
/// PARAGON closed. PARAGON owns exactly ONE alarm on a reminder, its own: the due moment of a
/// task with a time, or 09:00 on the due day of a task without one. Every other alarm on the
/// reminder is his (set in Apple Reminders) and is never moved or removed.
///
/// What the screen says about an alarm is never worked out from the note: it is what Apple
/// Reminders gave back at the last sync (`TaskLink.alarms`, `DeadlineLink.alarms`).
public enum Alarms {
    /// The hour a day without a time rings.
    public static let hour = 9
    public static let nine = TimeOfDay(hour: Alarms.hour, minute: 0)

    /// The ONE Reminders list that holds the alarms before a project's deadline. No note is
    /// ever mapped to it (`SyncEngine` leaves a note with this name out and says so).
    public static let deadlineList = "PARAGON Deadlines"
    /// How many days before a project's deadline it rings.
    public static let daysBefore = [7, 1]
    /// The line in a deadline reminder's notes: `ams-para-deadline:p-0123456789ab|7`.
    public static let deadlinePrefix = "ams-para-deadline:"

    static func calendar(_ zone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return calendar
    }

    /// The moment PARAGON's own alarm rings for a day, with or without a time.
    public static func moment(on day: DateOnly, at time: TimeOfDay?, zone: TimeZone = .current) -> Date? {
        calendar(zone).date(from: day.dateComponents(at: time ?? nine))
    }

    /// The alarm an open task with a date wants. Nil for a task without a date and for one
    /// that is ticked or cancelled.
    public static func wanted(for task: TaskItem, zone: TimeZone = .current) -> Date? {
        guard !task.isDone, let day = task.dueDate else { return nil }
        return moment(on: day, at: task.dueTime, zone: zone)
    }

    /// Two alarm times that are the same alarm (Reminders keeps whole seconds).
    public static func same(_ a: Date, _ b: Date) -> Bool { abs(a.timeIntervalSince(b)) < 60 }

    /// Whether the reminder already rings for the task: a task with a time needs an alarm at
    /// that moment; a task without one is covered by any alarm on its day (his own 07:30 is
    /// as good as PARAGON's 09:00, and two devices in two time zones do not add one each).
    public static func isCovered(_ wanted: Date, timed: Bool, by alarms: [Date], zone: TimeZone = .current) -> Bool {
        if timed { return alarms.contains { same($0, wanted) } }
        let calendar = calendar(zone)
        return alarms.contains { calendar.isDate($0, inSameDayAs: wanted) }
    }

    /// The alarms a reminder carries after PARAGON has looked at it.
    ///
    /// - PARAGON's alarm for a day or time the task no longer has (`lastOwn`, what this device
    ///   last saw as PARAGON's) goes. Nothing else is ever removed.
    /// - An open task with a date that is not covered gets its alarm, but only when that
    ///   moment is still to come: an alarm in the past is never made.
    /// - A ticked or cancelled task is left exactly as it is.
    ///
    /// `alarms` are the reminder's alarms with a date of their own; only those are returned.
    /// `moving` are its alarms counted from the due time ("15 minutes before"), as they ring
    /// once the reminder has the task's date: they move by themselves, count as cover, and
    /// are never written as a fixed alarm.
    public static func settled(_ alarms: [Date], moving: [Date] = [], for task: TaskItem, lastOwn: Date?, now: Date,
                               zone: TimeZone = .current) -> [Date] {
        guard !task.isDone else { return alarms }
        let wanted = wanted(for: task, zone: zone)
        var result = alarms
        if let lastOwn, wanted.map({ !same($0, lastOwn) }) ?? true {
            result.removeAll { same($0, lastOwn) }
        }
        if let wanted, wanted > now, !isCovered(wanted, timed: task.dueTime != nil, by: result + moving, zone: zone) {
            result.append(wanted)
        }
        return result.sorted()
    }

    /// When alarms counted from the due time ring: from the task's time, or from the start
    /// of its day when it has no time. None for a task without a date.
    public static func moving(_ offsets: [TimeInterval], on day: DateOnly?, at time: TimeOfDay?, zone: TimeZone = .current) -> [Date] {
        guard !offsets.isEmpty, let day else { return [] }
        let base: Date? = time == nil ? calendar(zone).date(from: day.dateComponents(at: nil)) : moment(on: day, at: time, zone: zone)
        guard let base else { return [] }
        return offsets.map { base.addingTimeInterval($0) }.sorted()
    }

    /// PARAGON's own alarm among those a reminder carries: the one at the task's own moment.
    public static func own(in alarms: [Date], for task: TaskItem, zone: TimeZone = .current) -> Date? {
        guard let wanted = wanted(for: task, zone: zone) else { return nil }
        return alarms.first { same($0, wanted) }
    }

    /// The next alarm still to come, for the bell. Nil when none is: no bell.
    public static func next(in alarms: [Date]?, after now: Date) -> Date? {
        (alarms ?? []).filter { $0 > now }.min()
    }

    /// A reminder of a task WITHOUT a time whose due time reads 09:00: PARAGON's own alarm
    /// come back as a due time (Apple Reminders may fold the two). It is read as the day
    /// alone, so the 09:00 never lands in his note as a time of day — also when he moved the
    /// day in Reminders (second review). The price, said in the spec: a time of exactly
    /// 09:00 that he sets in Reminders on a task without a time is not taken into the note.
    static func withoutOwnNine(_ reminder: ReminderRecord, for task: TaskItem) -> ReminderRecord {
        guard task.dueTime == nil, task.dueDate != nil, reminder.dueDate != nil, reminder.dueTime == nine else { return reminder }
        var seen = reminder
        seen.dueTime = nil
        seen.dueMoment = nil
        return seen
    }

    // MARK: What the screen says

    /// What a dated, open task shows about its alarm.
    public enum Shown: Equatable, Sendable {
        /// A real alarm in the future, as Apple Reminders gave it back: the bell.
        case rings(Date)
        /// The task's own moment is still to come and Reminders holds no alarm for it.
        case noAlarmYet
        /// Nothing to say: no date, ticked, or the moment has passed.
        case nothing
    }

    public static func shown(for task: TaskItem, alarms: [Date]?, now: Date, zone: TimeZone = .current) -> Shown {
        guard !task.isDone, task.dueDate != nil else { return .nothing }
        if let next = next(in: alarms, after: now) { return .rings(next) }
        guard let wanted = wanted(for: task, zone: zone), wanted > now else { return .nothing }
        // His own alarm on that day has rung already: PARAGON adds none beside it, so
        // "No alarm yet" would promise one that never comes (second review).
        if let alarms, task.dueTime == nil, isCovered(wanted, timed: false, by: alarms, zone: zone) { return .nothing }
        return .noAlarmYet
    }

    /// "09:00" on the task's own day, "Tue 29 Dec 09:00" on another: the words beside the bell.
    public static func words(for alarm: Date, due: DateOnly?, zone: TimeZone = .current) -> String {
        let calendar = calendar(zone)
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: alarm)
        let time = String(format: "%02d:%02d", parts.hour ?? 0, parts.minute ?? 0)
        guard let day = DateOnly(components: parts), day != due else { return time }
        return "\(dayWords(day, zone: zone)) \(time)"
    }

    /// "Tue 29 Dec": one wording for an alarm's day, in English like the rest of the app.
    public static func dayWords(_ day: DateOnly, zone: TimeZone = .current) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_GB")
        formatter.calendar = calendar(zone)
        formatter.timeZone = zone
        formatter.dateFormat = "EEE d MMM"
        return day.date(calendar: calendar(zone)).map(formatter.string(from:)) ?? day.description
    }

    // MARK: A project's deadline

    /// One alarm before a project's deadline.
    public struct Deadline: Equatable, Sendable {
        public var projectID: String
        public var title: String
        public var deadline: DateOnly
        public var daysBefore: Int
        /// The day it rings.
        public var day: DateOnly
        public var moment: Date

        /// `p-0123456789ab|7`: the same on every device, whatever the project is called.
        public var key: String { Alarms.deadlineKey(projectID, daysBefore) }

        /// The reminder's title: "Garden shed: deadline in 7 days (Thu 14 Jan)".
        public func reminderTitle(zone: TimeZone = .current) -> String {
            let when = daysBefore == 1 ? "tomorrow" : "in \(daysBefore) days"
            return "\(title): deadline \(when) (\(Alarms.dayWords(deadline, zone: zone)))"
        }
    }

    public static func deadlineKey(_ projectID: String, _ daysBefore: Int) -> String { "\(projectID)|\(daysBefore)" }

    /// The project and the days before, from a reminder's notes. Nil for any other reminder.
    public static func deadlineKey(inNotes notes: String?) -> String? {
        guard let notes else { return nil }
        for line in notes.split(separator: "\n") {
            let text = line.trimmingCharacters(in: .whitespaces)
            guard text.hasPrefix(deadlinePrefix) else { continue }
            let key = String(text.dropFirst(deadlinePrefix.count)).trimmingCharacters(in: .whitespaces)
            let parts = key.split(separator: "|")
            guard parts.count == 2, ProjectID.isWellFormed(String(parts[0])), Int(parts[1]) != nil else { continue }
            return key
        }
        return nil
    }

    static func projectID(ofKey key: String) -> String { String(key.split(separator: "|").first ?? "") }

    /// His own words in a deadline reminder's notes are kept; exactly one mark line is in it.
    static func notes(_ existing: String?, withDeadlineKey key: String, ownTick: Bool = false) -> String {
        let keep = (existing ?? "").split(separator: "\n", omittingEmptySubsequences: false)
            .filter { line in
                // Only PARAGON's own lines go; words he wrote beside them stay.
                let text = line.trimmingCharacters(in: .whitespaces)
                return !text.hasPrefix(deadlinePrefix) && text != ownTickMark
            }
            .joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        let mark = deadlinePrefix + key + (ownTick ? "\n" + ownTickMark : "")
        return keep.isEmpty ? mark : keep + "\n\n" + mark
    }

    /// Written into a deadline reminder's notes when PARAGON ticks it itself (the deadline
    /// went, the project ended, its day was over). It is in the reminder, so EVERY device
    /// knows the tick is PARAGON's and may open it again when the deadline comes back; a
    /// tick without it is his and is never undone (re-review of 423).
    static let ownTickMark = "ams-para-ticked"

    static func isOwnTick(_ reminder: ReminderRecord) -> Bool {
        reminder.isCompleted && (reminder.notes ?? "").split(separator: "\n").contains { $0.trimmingCharacters(in: .whitespaces) == ownTickMark }
    }

    /// Whether a project's deadline rings at all: a live project of his own that syncs.
    public static func deadlineRings(for note: Note) -> Bool {
        note.kind == .project && note.dueDate != nil && !note.isArchived && !note.isConflictCopy
            && !note.noteStatus.isEnded && note.isSyncEnabled
    }

    /// The alarms the projects' deadlines want: 7 days and 1 day before, at 09:00, and only
    /// those still to come. One per project and distance; sorted by moment, then key.
    public static func deadlines(for notes: [Note], ids: ProjectIDs? = nil, now: Date, zone: TimeZone = .current) -> [Deadline] {
        let ids = ids ?? ProjectIDs(notes: notes)
        var result: [Deadline] = []
        for note in notes where deadlineRings(for: note) {
            guard let deadline = note.dueDate, let id = ids.id(forPath: note.relativePath) else { continue }
            for days in daysBefore {
                let day = deadline.adding(days: -days)
                guard let moment = moment(on: day, at: nil, zone: zone), moment > now else { continue }
                result.append(Deadline(projectID: id, title: note.displayTitle, deadline: deadline,
                                       daysBefore: days, day: day, moment: moment))
            }
        }
        return result.sorted { ($0.moment, $0.key) < ($1.moment, $1.key) }
    }

    /// What a project's page says about its deadline alarms.
    public static func deadlineShown(projectID: String?, links: [String: DeadlineLink], now: Date) -> [Date] {
        guard let projectID else { return [] }
        return daysBefore.compactMap { links[deadlineKey(projectID, $0)] }
            .compactMap { next(in: $0.alarms, after: now) }.sorted()
    }

    // MARK: A device on an older build

    /// The first build that keeps an alarm it did not set. An older PARAGON takes the alarm off
    /// a reminder whenever it writes that reminder.
    public static let firstBuild = 423

    /// The other devices that used this folder in the last 60 days with an older build, by name.
    public static func olderDevices(_ devices: [VaultDevice], thisDeviceID: String, now: Date = Date()) -> [VaultDevice] {
        let limit = now.addingTimeInterval(-Double(VaultDevices.recentDays) * 86_400)
        var newest: [String: VaultDevice] = [:]
        for device in devices where device.deviceID != thisDeviceID {
            if let known = newest[device.deviceID], known.seenAt >= device.seenAt { continue }
            newest[device.deviceID] = device
        }
        return newest.values.filter { $0.build < firstBuild && $0.seenAt >= limit }
            .sorted { ($0.name, $0.deviceID) < ($1.name, $1.deviceID) }
    }

    /// Whether this device is the one that makes the list "PARAGON Deadlines" first: the one
    /// whose id sorts first among the devices on build 423 or newer seen in the last 7 days.
    /// A folder without device lines (one device, a test) says yes.
    ///
    /// `syncing` are the devices whose sync memory was written in the last day: a device
    /// that said "Not now" (or may not use Reminders) never makes the list, and nobody
    /// waits for it. Nil = not known, every device counts.
    public static func makesDeadlineListFirst(_ devices: [VaultDevice], thisDeviceID: String, syncing: Set<String>? = nil,
                                              now: Date = Date()) -> Bool {
        let limit = now.addingTimeInterval(-7 * 86_400)
        let others = devices.filter {
            $0.deviceID != thisDeviceID && $0.build >= firstBuild && $0.seenAt >= limit && (syncing?.contains($0.deviceID) ?? true)
        }
        return !others.contains { $0.deviceID < thisDeviceID }
    }

    /// "iPad mini is on PARAGON 422: an alarm can be lost when it syncs. This device puts it
    /// back at each sync." Names the device and what differs; asks for nothing.
    public static func olderDeviceWords(_ devices: [VaultDevice]) -> String? {
        guard let first = devices.first else { return nil }
        if devices.count == 1 {
            return "\(first.name) is on PARAGON \(first.build): an alarm can be lost when it syncs. This device puts it back at each sync."
        }
        let names = devices.map { "\($0.name) (\($0.build))" }.joined(separator: ", ")
        return "\(names) are on an older PARAGON: an alarm can be lost when they sync. This device puts it back at each sync."
    }

    // MARK: Asked once on each device

    /// Whether this device keeps Reminders in step by itself, and how it came to that.
    public enum Choice: Equatable, Sendable {
        /// Never chosen on this device and never asked: the question is due.
        case neverChosen
        /// He turned it on (the minutes between two syncs).
        case on(minutes: Int)
        /// He said no, here: in the question or in Settings.
        case off

        /// `minutes`: the stored value, nil when the key was never written. `asked`: the
        /// answer to the question of build 423, nil when it was never asked.
        public static func from(minutes: Int?, asked: String?) -> Choice {
            if let minutes, minutes > 0 { return .on(minutes: minutes) }
            if minutes != nil || asked != nil { return .off }
            return .neverChosen
        }

        public var isOn: Bool { if case .on = self { return true } else { return false } }
    }

    /// The minutes between two syncs that "Turn on" sets.
    public static let standardMinutes = 15

    /// The line under the picker in Settings.
    public static func settingsWords(_ choice: Choice, device: String, hasAccess: Bool) -> String {
        switch choice {
        case .on(let minutes):
            if !hasAccess { return "On, but PARAGON may not use Reminders on this \(device): no alarm is made from here until you allow it." }
            return "On this \(device), every \(minutes == 60 ? "hour" : "\(minutes) minutes"): a task with a date rings at 09:00 or at its time, a project's deadline 7 days and 1 day before."
        case .off:
            return "Off on this \(device), as you chose: alarms are set from here only when you press Sync now."
        case .neverChosen:
            return "Not chosen yet on this \(device): alarms are set from here only when you press Sync now."
        }
    }
}

/// One alarm before a project's deadline as this device last saw it in Apple Reminders.
public struct DeadlineLink: Codable, Equatable, Sendable {
    public var reminderID: String
    /// The day it was made for; when the deadline moves, the reminder moves with it.
    public var day: DateOnly
    /// The time alarms Apple Reminders gave back for it.
    public var alarms: [Date]
    /// PARAGON on this device ticked it off (the project ended, the deadline went, its day
    /// was over). A deadline that comes back un-ticks it; a tick of his own is never undone.
    public var tickedHere: Bool?
    /// The list it is in. When that list is gone from Reminders, the alarm is made again.
    public var listID: String?

    public init(reminderID: String, day: DateOnly, alarms: [Date], tickedHere: Bool? = nil, listID: String? = nil) {
        self.reminderID = reminderID
        self.day = day
        self.alarms = alarms
        self.tickedHere = tickedHere
        self.listID = listID
    }
}
