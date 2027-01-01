import Foundation
import EventKit
import SwiftUI
import ParagonCore

/// One event from Apple Calendar, as shown next to the day's tasks.
struct CalendarEvent: Identifiable, Equatable {
    var id: String
    /// EventKit's identifier, used to open the event in Calendar.
    var eventIdentifier: String
    var title: String
    var start: Date
    var end: Date
    var isAllDay: Bool
    var calendarTitle: String
    var color: Color
    var location: String?
    /// True for events PARAGON created in the Time Blocks section.
    var isTimeBlock: Bool = false
    /// Build 405: the people invited, by name, without the calendar's owner (**Record notes**).
    var people: [String] = []

    /// "All day", "09:00 – 10:30", or an arrow when the event runs past the day's edges.
    func timeLabel(on day: DateOnly, calendar: Calendar = .current) -> String {
        if isAllDay { return "All day" }
        guard let dayStart = day.date(calendar: calendar),
              let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else {
            return DayWords.time(start, calendar: calendar)
        }
        let from = start < dayStart ? "…" : DayWords.time(start, calendar: calendar)
        let to = end > dayEnd ? "…" : DayWords.time(end, calendar: calendar)
        return "\(from) – \(to)"
    }
}

/// One calendar in Apple Calendar, for the Settings pickers.
struct CalendarInfo: Identifiable, Equatable {
    var id: String
    var title: String
    var sourceTitle: String
    var color: Color
    var isWritable: Bool
}

/// A block of time PARAGON wrote to Apple Calendar. It is an ordinary event marked with
/// `amspara://timeblock` as its URL, so it shows up on every device and can be edited there too.
struct TimeBlock: Identifiable, Equatable {
    /// One day of a repeating event has its own (build 425), the same one as its `CalendarEvent`.
    var id: String
    /// EventKit's identifier. All days of a repeating event share it.
    var eventIdentifier: String
    var title: String
    var start: Date
    var end: Date
    var notes: String
    var calendarID: String
    var calendarTitle: String
    var color: Color

    var day: DateOnly { DateOnly(start) }
}

/// Apple Calendar through EventKit. Reads every calendar the user chose; writes only the
/// time blocks it created itself. Separate from the Reminders store so each keeps its own permission.
@MainActor
final class EventKitCalendarStore {
    static let timeBlockURL = URL(string: "amspara://timeblock")!
    static let timeBlockMarker = "ams-para:timeblock"
    private let eventStore = EKEventStore()
    private var observer: NSObjectProtocol?
    /// Called on the main queue whenever Calendar reports a change.
    var onChange: (() -> Void)?

    init() {
        observer = NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: eventStore, queue: .main) { _ in
            Task { @MainActor [weak self] in self?.onChange?() }
        }
    }

    deinit {
        if let observer { NotificationCenter.default.removeObserver(observer) }
    }

    var hasAccess: Bool {
        EKEventStore.authorizationStatus(for: .event) == .fullAccess
    }

    var isDenied: Bool {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .denied, .restricted, .writeOnly: return true
        default: return false
        }
    }

    func requestAccess() async -> Bool {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess:
            return true
        case .denied, .restricted, .writeOnly:
            return false
        default:
            return (try? await eventStore.requestFullAccessToEvents()) ?? false
        }
    }

    // MARK: Calendars

    func calendars() -> [CalendarInfo] {
        eventStore.calendars(for: .event)
            .map { CalendarInfo(id: $0.calendarIdentifier,
                                title: $0.title,
                                sourceTitle: $0.source?.title ?? "",
                                color: $0.cgColor.map { Color(cgColor: $0) } ?? .accentColor,
                                isWritable: $0.allowsContentModifications) }
            .sorted { a, b in
                if a.sourceTitle != b.sourceTitle { return a.sourceTitle.localizedCaseInsensitiveCompare(b.sourceTitle) == .orderedAscending }
                return a.title.localizedCaseInsensitiveCompare(b.title) == .orderedAscending
            }
    }

    var defaultCalendarID: String? {
        eventStore.defaultCalendarForNewEvents?.calendarIdentifier
    }

    private func ekCalendars(for ids: Set<String>?) -> [EKCalendar]? {
        guard let ids else { return nil }
        return eventStore.calendars(for: .event).filter { ids.contains($0.calendarIdentifier) }
    }

    /// Build 425: permission has come since this store was made; it reads everything afresh.
    func startAgain() { eventStore.reset() }

    private static func occurrenceID(_ identifier: String, _ start: Date) -> String {
        "\(identifier)@\(start.timeIntervalSince1970)"
    }

    private static func isTimeBlock(_ event: EKEvent) -> Bool {
        // Build 425: PARAGON's own mark only. An event with a link to a note is not one of these.
        event.url?.absoluteString.lowercased() == timeBlockURL.absoluteString || event.notes?.contains(timeBlockMarker) == true
    }

    // MARK: Reading

    /// Events touching a day, all-day ones first, then by start time. `calendarIDs` nil means every calendar.
    func events(on day: DateOnly, calendarIDs: Set<String>? = nil, calendar: Calendar = .current) -> [CalendarEvent] {
        guard let start = day.date(calendar: calendar),
              let end = calendar.date(byAdding: .day, value: 1, to: start) else { return [] }
        let chosen = ekCalendars(for: calendarIDs)
        // Every calendar is switched off: no events. EventKit would take an empty list for "all".
        if let chosen, chosen.isEmpty { return [] }
        let predicate = eventStore.predicateForEvents(withStart: start, end: end, calendars: chosen)
        return eventStore.events(matching: predicate)
            .sorted { a, b in
                if a.isAllDay != b.isAllDay { return a.isAllDay }
                if a.startDate != b.startDate { return a.startDate < b.startDate }
                return (a.title ?? "").localizedCaseInsensitiveCompare(b.title ?? "") == .orderedAscending
            }
            .map { event in
                let base = event.eventIdentifier ?? event.calendarItemIdentifier
                return CalendarEvent(id: Self.occurrenceID(base, event.startDate),
                                     eventIdentifier: base,
                                     title: event.title ?? "Untitled",
                                     start: event.startDate,
                                     end: event.endDate,
                                     isAllDay: event.isAllDay,
                                     calendarTitle: event.calendar?.title ?? "",
                                     color: event.calendar?.cgColor.map { Color(cgColor: $0) } ?? .accentColor,
                                     location: event.location?.isEmpty == false ? event.location : nil,
                                     isTimeBlock: Self.isTimeBlock(event),
                                     people: Self.people(of: event))
            }
    }

    /// Build 405: the names of the people invited, without him. An invitation without a name
    /// gives the part of its mail address before the @.
    private static func people(of event: EKEvent) -> [String] {
        var names: [String] = []
        for person in event.attendees ?? [] where !person.isCurrentUser && person.participantType != .room && person.participantType != .resource {
            var name = (person.name ?? "").trimmingCharacters(in: .whitespaces)
            if name.isEmpty || name.contains("@") {
                let address = name.isEmpty ? person.url.absoluteString.replacingOccurrences(of: "mailto:", with: "") : name
                name = String(address.split(separator: "@").first ?? "")
            }
            if !name.isEmpty, !names.contains(name) { names.append(name) }
        }
        return names
    }

    // MARK: Time blocks

    private func timeBlock(from event: EKEvent) -> TimeBlock {
        let notes = (event.notes ?? "")
            .replacingOccurrences(of: Self.timeBlockMarker, with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let identifier = event.eventIdentifier ?? event.calendarItemIdentifier
        return TimeBlock(id: Self.occurrenceID(identifier, event.startDate),
                         eventIdentifier: identifier,
                         title: event.title ?? "Untitled",
                         start: event.startDate,
                         end: event.endDate,
                         notes: notes,
                         calendarID: event.calendar?.calendarIdentifier ?? "",
                         calendarTitle: event.calendar?.title ?? "",
                         color: event.calendar?.cgColor.map { Color(cgColor: $0) } ?? .accentColor)
    }

    /// The blocks PARAGON created on one day, in **any** calendar and whether or not that
    /// calendar is one he has chosen to see. The planner asks this to know which of its own
    /// blocks he has put into Apple Calendar, and a hidden calendar must not make one look
    /// absent (build 100's rule).
    func timeBlocks(on day: DateOnly, calendar: Calendar = .current) -> [TimeBlock] {
        guard let start = day.date(calendar: calendar),
              let end = calendar.date(byAdding: .day, value: 1, to: start) else { return [] }
        return timeBlocks(from: start, to: end)
    }

    /// The blocks PARAGON created, in any calendar, between two dates.
    func timeBlocks(from: Date, to: Date) -> [TimeBlock] {
        let predicate = eventStore.predicateForEvents(withStart: from, end: to, calendars: nil)
        return eventStore.events(matching: predicate)
            .filter(Self.isTimeBlock)
            .sorted { $0.startDate < $1.startDate }
            .map(timeBlock(from:))
    }

    /// The event of a block, as Calendar has it now (build 425).
    ///
    /// `event(withIdentifier:)` hands back the **first** day of a repeating event, so a change to
    /// next week's block was written into the first one. The day itself is looked for first, by
    /// identifier and start. An event that does not repeat is the same one wherever it was moved
    /// to. And one whose identifier Calendar has changed is known by the plan block in its notes.
    private func event(of block: TimeBlock) -> EKEvent? {
        func events(from: Date, to: Date) -> [EKEvent] {
            eventStore.events(matching: eventStore.predicateForEvents(withStart: from, end: to, calendars: nil))
        }
        if let day = events(from: block.start.addingTimeInterval(-60), to: max(block.end, block.start).addingTimeInterval(60))
            .first(where: { ($0.eventIdentifier ?? $0.calendarItemIdentifier) == block.eventIdentifier
                && abs($0.startDate.timeIntervalSince(block.start)) < 1 }) { return day }
        if let single = eventStore.event(withIdentifier: block.eventIdentifier), !single.hasRecurrenceRules { return single }
        guard let key = PlanBlockLink.key(inNotes: block.notes), let start = block.day.date(),
              let end = Calendar.current.date(byAdding: .day, value: 1, to: start) else { return nil }
        let same = events(from: start, to: end).filter { Self.isTimeBlock($0) && PlanBlockLink.key(inNotes: $0.notes ?? "") == key }
        return same.count == 1 ? same[0] : nil
    }

    @discardableResult
    func saveTimeBlock(replacing old: TimeBlock?, title: String, start: Date, end: Date, notes: String, calendarID: String?) throws -> TimeBlock {
        let event: EKEvent
        if let old, let existing = self.event(of: old) {
            event = existing
        } else if let old, eventStore.event(withIdentifier: old.eventIdentifier) != nil {
            // The repeating event is there and this day of it is not: moved or removed in
            // Calendar meanwhile. A new event would stand beside the moved one.
            throw CalendarError.dayChanged
        } else {
            event = EKEvent(eventStore: eventStore)
        }
        if let calendarID, let calendar = eventStore.calendar(withIdentifier: calendarID), calendar.allowsContentModifications {
            event.calendar = calendar
        } else if event.calendar == nil {
            guard let fallback = eventStore.defaultCalendarForNewEvents else {
                throw CalendarError.noWritableCalendar
            }
            event.calendar = fallback
        }
        event.title = title
        event.startDate = start
        event.endDate = end
        event.isAllDay = false
        event.url = Self.timeBlockURL
        // Build 431: the mark is the calendar's, never shown in the Notes box; one copy of it.
        let body = notes.replacingOccurrences(of: Self.timeBlockMarker, with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        event.notes = body.isEmpty ? Self.timeBlockMarker : body + "\n\n" + Self.timeBlockMarker
        try eventStore.save(event, span: .thisEvent, commit: true)
        return timeBlock(from: event)
    }

    /// Build 371: a meeting heard in a recorded thought — a plain event, not a time block.
    func saveMeeting(title: String, start: Date, end: Date, allDay: Bool, calendarID: String?) throws {
        let event = EKEvent(eventStore: eventStore)
        if let calendarID, let calendar = eventStore.calendar(withIdentifier: calendarID), calendar.allowsContentModifications {
            event.calendar = calendar
        } else {
            guard let fallback = eventStore.defaultCalendarForNewEvents else { throw CalendarError.noWritableCalendar }
            event.calendar = fallback
        }
        event.title = title
        event.startDate = start
        event.endDate = end
        event.isAllDay = allDay
        try eventStore.save(event, span: .thisEvent, commit: true)
    }

    /// False when the event is not there.
    func deleteTimeBlock(_ block: TimeBlock) throws -> Bool {
        guard let event = event(of: block) else { return false }
        try eventStore.remove(event, span: .thisEvent, commit: true)
        return true
    }

    enum CalendarError: LocalizedError {
        case noWritableCalendar
        case dayChanged
        var errorDescription: String? {
            switch self {
            case .noWritableCalendar: return "No calendar accepts new events. Pick one under Settings › Apple Calendar › Time blocks go to."
            case .dayChanged: return "This day was moved or removed in Apple Calendar. Nothing was saved."
            }
        }
    }
}
