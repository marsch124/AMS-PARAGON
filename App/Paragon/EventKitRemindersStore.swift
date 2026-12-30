import Foundation
import EventKit
import CoreLocation
import ParagonCore

/// Apple Reminders through EventKit. Each Reminders list is a "calendar" of type `.reminder`.
final class EventKitRemindersStore: RemindersStore {
    private let eventStore = EKEventStore()

    func requestAccess() async throws -> Bool {
        switch EKEventStore.authorizationStatus(for: .reminder) {
        case .fullAccess:
            return true
        case .denied, .restricted, .writeOnly:
            return false
        default:
            return try await eventStore.requestFullAccessToReminders()
        }
    }

    /// The list with this name. Two lists may share a name: the one with `id` wins when it is
    /// among them, so a new reminder goes into the list PARAGON is linked to.
    private func calendar(named name: String, id: String = "") -> EKCalendar? {
        let named = eventStore.calendars(for: .reminder).filter { $0.title == name }
        return named.first { $0.calendarIdentifier == id } ?? named.first
    }

    func lists() async throws -> [ReminderList] {
        eventStore.calendars(for: .reminder).map { ReminderList(id: $0.calendarIdentifier, name: $0.title) }
    }

    func listNames() async throws -> [String] {
        eventStore.calendars(for: .reminder).map(\.title)
    }

    func ensureList(named name: String) async throws {
        guard calendar(named: name) == nil else { return }
        let calendar = EKCalendar(for: .reminder, eventStore: eventStore)
        calendar.title = name
        guard let source = eventStore.defaultCalendarForNewReminders()?.source
            ?? eventStore.sources.first(where: { $0.sourceType == .calDAV })
            ?? eventStore.sources.first(where: { $0.sourceType == .local }) else {
            throw RemindersStoreError.underlying("No Reminders account is available to create the list \"\(name)\".")
        }
        calendar.source = source
        try orForget { try eventStore.saveCalendar(calendar, commit: true) }
    }

    /// A write Reminders refused must not stay behind in this store: the next write that is
    /// committed would take it along, and a read would show it as if it had been made. This store
    /// is used by the sync only, which keeps no EventKit object from one call to the next.
    private func orForget(_ write: () throws -> Void) throws {
        do { try write() } catch {
            eventStore.reset()
            throw error
        }
    }

    /// Audit 23: the list keeps its identity, its reminders and the people it is shared with.
    func renameList(id: String, from old: String, to new: String) async throws {
        guard let list = eventStore.calendars(for: .reminder).first(where: { $0.calendarIdentifier == id && $0.title == old }),
              !list.isImmutable else { throw RemindersStoreError.listNotFound(old) }
        list.title = new
        try orForget { try eventStore.saveCalendar(list, commit: true) }
    }

    /// Every list with this name: two lists may share one, and the reminders may be in either.
    /// A missing list or a fetch that gives no answer throws, so neither is ever read as
    /// "the list is empty" and from there as "everything was deleted".
    func reminders(inList name: String) async throws -> [ReminderRecord] {
        let calendars = eventStore.calendars(for: .reminder).filter { $0.title == name }
        guard !calendars.isEmpty else { throw RemindersStoreError.listNotFound(name) }
        return try await fetch(in: calendars, failure: "The Reminders list \"\(name)\" could not be read. Nothing was changed in it.")
            .map(record(from:))
    }

    private func fetch(in calendars: [EKCalendar]?, failure: String) async throws -> [EKReminder] {
        let predicate = eventStore.predicateForReminders(in: calendars)
        let items: [EKReminder]? = await withCheckedContinuation { continuation in
            eventStore.fetchReminders(matching: predicate) { continuation.resume(returning: $0) }
        }
        guard let items else { throw RemindersStoreError.underlying(failure) }
        return items
    }

    func findReminders(_ wanted: [ReminderLookup]) async throws -> [String: ReminderRecord] {
        var found: [String: ReminderRecord] = [:]
        var byMark: [ReminderLookup] = []
        for lookup in wanted {
            if !lookup.identifier.isEmpty,
               let reminder = eventStore.calendarItem(withIdentifier: lookup.identifier) as? EKReminder,
               [nil, lookup.taskID].contains(SyncEngine.markerTaskID(in: reminder.notes)) {
                found[lookup.taskID] = record(from: reminder)
            } else {
                byMark.append(lookup)
            }
        }
        guard !byMark.isEmpty else { return found }
        let all = try await fetch(in: nil, failure: "Apple Reminders could not be read. Nothing was changed.")
        var marked: [String: EKReminder] = [:]
        for reminder in all {
            if let taskID = SyncEngine.markerTaskID(in: reminder.notes), marked[taskID] == nil { marked[taskID] = reminder }
        }
        for lookup in byMark {
            if let reminder = marked[lookup.taskID] { found[lookup.taskID] = record(from: reminder) }
        }
        return found
    }

    /// Build 425: every reminder, open or completed, that carries one of these marks.
    func remindersMarked(_ taskIDs: Set<String>) async throws -> [String: [ReminderRecord]] {
        var found: [String: [ReminderRecord]] = [:]
        for reminder in try await fetch(in: nil, failure: "Apple Reminders could not be read. Nothing was changed.") {
            if let id = SyncEngine.markerTaskID(in: reminder.notes), taskIDs.contains(id) { found[id, default: []].append(record(from: reminder)) }
        }
        return found
    }

    func create(_ draft: ReminderRecord) async throws -> ReminderRecord {
        try await ensureList(named: draft.listName)
        guard let calendar = calendar(named: draft.listName, id: draft.listID) else {
            throw RemindersStoreError.listNotFound(draft.listName)
        }
        let reminder = EKReminder(eventStore: eventStore)
        reminder.calendar = calendar
        apply(draft, to: reminder)
        try orForget { try eventStore.save(reminder, commit: true) }
        return record(from: reminder)
    }

    @discardableResult
    func update(_ record: ReminderRecord) async throws -> ReminderRecord {
        guard let reminder = eventStore.calendarItem(withIdentifier: record.identifier) as? EKReminder else {
            throw RemindersStoreError.reminderNotFound(record.identifier)
        }
        if reminder.calendar?.title != record.listName {
            try await ensureList(named: record.listName)
            if let calendar = calendar(named: record.listName, id: record.listID) {
                reminder.calendar = calendar
            }
        }
        apply(record, to: reminder)
        try orForget { try eventStore.save(reminder, commit: true) }
        // Build 423: as Reminders holds it now, so the bell says what is there.
        return self.record(from: reminder)
    }

    func delete(identifier: String) async throws {
        guard let reminder = eventStore.calendarItem(withIdentifier: identifier) as? EKReminder else { return }
        try orForget { try eventStore.remove(reminder, commit: true) }
    }

    // MARK: Mapping

    private func apply(_ record: ReminderRecord, to reminder: EKReminder) {
        reminder.title = record.title
        reminder.notes = record.notes
        reminder.priority = Self.ekPriority(from: record.priority)
        if let due = record.dueDate {
            var components = due.dateComponents(at: record.dueTime)
            components.calendar = Calendar.current
            reminder.dueDateComponents = components
        } else {
            reminder.dueDateComponents = nil
        }
        // Build 423: which dated alarms the reminder carries is decided by the sync
        // (`Alarms.settled`): PARAGON's own one for the day or the time, and every alarm he
        // set himself. Until this build the first alarm was moved to the due time and every
        // dated alarm of a day without a time was taken off, his own included.
        applyAlarms(record.alarms, to: reminder)
        applyPlace(record.place, to: reminder)
        if record.isCompleted {
            reminder.completionDate = record.completedAt ?? reminder.completionDate ?? Date()
        } else {
            reminder.isCompleted = false
        }
    }

    /// Build 423: the reminder's dated alarms become `wanted`. One that is already there is
    /// not touched. Place alarms belong to `applyPlace`; an alarm counted from the due time
    /// (a relative one) moves by itself and is never added twice or removed here.
    private func applyAlarms(_ wanted: [Date], to reminder: EKReminder) {
        let timed: [EKAlarm] = (reminder.alarms ?? []).filter { $0.structuredLocation == nil }
        let dated: [EKAlarm] = timed.filter { $0.absoluteDate != nil }
        let counted: [Date] = timed.filter { $0.absoluteDate == nil }.compactMap { Self.moment(of: $0, in: reminder) }
        for alarm in dated {
            guard let date = alarm.absoluteDate, !wanted.contains(where: { Alarms.same($0, date) }) else { continue }
            reminder.removeAlarm(alarm)
        }
        for moment in wanted {
            let there = dated.contains { alarm in alarm.absoluteDate.map { Alarms.same($0, moment) } ?? false }
                || counted.contains { Alarms.same($0, moment) }
            if !there { reminder.addAlarm(EKAlarm(absoluteDate: moment)) }
        }
    }

    /// When a time alarm rings: its own date, or the due time moved by its offset (from the
    /// start of the day when the reminder has no time). Nil for a place alarm and for an
    /// offset on a reminder without a date.
    private static func moment(of alarm: EKAlarm, in reminder: EKReminder) -> Date? {
        guard alarm.structuredLocation == nil else { return nil }
        if let date = alarm.absoluteDate { return date }
        guard let parts = reminder.dueDateComponents, let day = DateOnly(components: parts) else { return nil }
        return Alarms.moving([alarm.relativeOffset], on: day, at: TimeOfDay(components: parts)).first
    }

    /// Round 350: a place alarm. Apple Reminders watches the place itself, so PARAGON needs no
    /// location permission for it. Any place alarm already there is replaced by the wanted one,
    /// and left alone when it already says the same.
    private func applyPlace(_ place: ReminderPlace?, to reminder: EKReminder) {
        // Review of build 350: only place alarms PARAGON can read are ever touched; a car alarm
        // or any other kind he set in Reminders stays. With no place on the task, a readable
        // place alarm is removed only when it is the one alone (the one the note would carry).
        let readable: [EKAlarm] = (reminder.alarms ?? []).filter { Self.place(from: $0) != nil }
        if readable.count == 1, let current = Self.place(from: readable[0]), current.fingerprint == place?.fingerprint {
            return
        }
        guard let place else {
            if readable.count == 1 { reminder.removeAlarm(readable[0]) }
            return
        }
        for alarm in readable { reminder.removeAlarm(alarm) }
        let location = EKStructuredLocation(title: place.name)
        location.geoLocation = CLLocation(latitude: place.latitude, longitude: place.longitude)
        location.radius = ReminderPlace.radius
        let alarm = EKAlarm()
        alarm.structuredLocation = location
        alarm.proximity = place.arriving ? .enter : .leave
        reminder.addAlarm(alarm)
    }

    /// The place a location alarm holds, or nil when it is not one PARAGON can read.
    static func place(from alarm: EKAlarm) -> ReminderPlace? {
        guard let location = alarm.structuredLocation, let geo = location.geoLocation else { return nil }
        let name: String = location.title ?? ""
        let cleaned: String = name.isEmpty ? "Place" : name
        switch alarm.proximity {
        case .enter: return ReminderPlace(name: cleaned, latitude: geo.coordinate.latitude, longitude: geo.coordinate.longitude, arriving: true)
        case .leave: return ReminderPlace(name: cleaned, latitude: geo.coordinate.latitude, longitude: geo.coordinate.longitude, arriving: false)
        default: return nil
        }
    }

    private func record(from reminder: EKReminder) -> ReminderRecord {
        ReminderRecord(identifier: reminder.calendarItemIdentifier,
                       listName: reminder.calendar?.title ?? "",
                       listID: reminder.calendar?.calendarIdentifier ?? "",
                       title: reminder.title ?? "",
                       isCompleted: reminder.isCompleted,
                       completedAt: reminder.completionDate,
                       dueDate: reminder.dueDateComponents.flatMap { DateOnly(components: $0) },
                       dueTime: reminder.dueDateComponents.flatMap { TimeOfDay(components: $0) },
                       priority: Self.priority(fromEK: reminder.priority),
                       notes: reminder.notes,
                       lastModified: reminder.lastModifiedDate,
                       createdAt: reminder.creationDate,
                       place: (reminder.alarms ?? []).compactMap { Self.place(from: $0) }.first,
                       repeats: reminder.hasRecurrenceRules,
                       dueMoment: ReminderRecord.dueMoment(of: reminder.dueDateComponents),
                       alarms: (reminder.alarms ?? []).filter { $0.structuredLocation == nil }.compactMap(\.absoluteDate),
                       alarmOffsets: (reminder.alarms ?? []).filter { $0.structuredLocation == nil && $0.absoluteDate == nil }.map(\.relativeOffset))
    }

    /// EventKit: 0 none, 1 high … 9 low. Notes: 0 none, 1 `!` … 3 `!!!`.
    static func priority(fromEK value: Int) -> Int {
        switch value {
        case 0: return 0
        case 1...4: return 3
        case 5: return 2
        default: return 1
        }
    }

    static func ekPriority(from priority: Int) -> Int {
        switch priority {
        case 3: return 1
        case 2: return 5
        case 1: return 9
        default: return 0
        }
    }
}
