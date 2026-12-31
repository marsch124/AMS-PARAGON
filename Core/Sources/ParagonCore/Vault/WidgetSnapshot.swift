import Foundation

/// What the iPhone widget draws, written by the app and read by the widget.
///
/// **Build 174.** A widget is a separate process with no access to the vault: the folder is
/// reached through a security-scoped bookmark that only the app can resolve, and a widget is
/// given a few milliseconds and no user to ask. So the app writes a small file into the shared
/// App Group container whenever the vault is reloaded, and the widget reads only that.
///
/// **The widget never opens a note, never parses markdown and never writes anything.** That is
/// the whole design: one writer, one reader, one small file. If the file is missing or old the
/// widget says so rather than showing nothing — build 100's rule, on a home screen.
public struct WidgetSnapshot: Codable, Equatable, Sendable {
    /// One action on the widget.
    public struct Item: Codable, Equatable, Sendable, Identifiable {
        public var id: String
        public var title: String
        public var noteTitle: String
        /// `ParaKind.rawValue` of the note the task lives in, so the widget can draw its
        /// symbol and colour without a second table of its own.
        public var noteKind: String
        /// "today", "2 days over", "tomorrow" — already in words, because
        /// `DateOnly.timeLeftText(from:)` lives here and the widget must not invent a second
        /// wording (build 163).
        public var dueText: String?
        public var isOverdue: Bool
        /// The goal this action is in aid of, else the area. The chain, in one line — the
        /// same thing the planner's Actions column shows (build 149).
        public var serves: String?
        public var servesIsGoal: Bool
        /// `amspara://…`, so a tap opens the note in the app.
        public var url: String
        /// What a tick on the widget needs to find this task again (build 317, `WidgetTick`):
        /// its note, its `^t` id, its title exactly as the note has it, and its date. All
        /// optional, so a file written before build 317 still decodes — and its lines then
        /// have no tick circle.
        public var notePath: String?
        public var taskID: String?
        public var rawTitle: String?
        public var due: DateOnly?
        /// Build 425: this action is in the number **due today**, by its day or its deadline. Nil
        /// in a file from an earlier build.
        public var countsToday: Bool?

        public init(id: String, title: String, noteTitle: String, noteKind: String,
                    dueText: String?, isOverdue: Bool, serves: String?, servesIsGoal: Bool,
                    url: String, notePath: String? = nil, taskID: String? = nil,
                    rawTitle: String? = nil, due: DateOnly? = nil, countsToday: Bool? = nil) {
            self.countsToday = countsToday
            self.notePath = notePath
            self.taskID = taskID
            self.rawTitle = rawTitle
            self.due = due
            self.id = id
            self.title = title
            self.noteTitle = noteTitle
            self.noteKind = noteKind
            self.dueText = dueText
            self.isOverdue = isOverdue
            self.serves = serves
            self.servesIsGoal = servesIsGoal
            self.url = url
        }
    }

    /// One stretch of the day on the **Today's plan** widget (build 273): a plan block or a
    /// timed calendar event, in minutes since midnight and **already cut to the day** — an
    /// event that began yesterday starts at 0, one that ends tomorrow ends at 1440. The widget
    /// never works with dates, only with this, so the clock changing cannot move a box.
    ///
    /// The cut is made here, in `init`, so it is the type that promises it. A file written by
    /// hand can still hold anything, and the widget clips when it draws.
    public struct Span: Codable, Equatable, Sendable {
        public var title: String
        public var start: Int
        public var end: Int

        public init(title: String, start: Int, end: Int) {
            let first = min(max(start, 0), 24 * 60)
            self.title = title
            self.start = first
            self.end = min(max(end, first), 24 * 60)
        }
    }

    /// The day the app was standing on when it wrote this.
    public var day: DateOnly
    public var written: Date
    public var dueToday: Int
    public var overdue: Int
    public var inboxCount: Int
    /// Notes past their review rhythm (build 172).
    public var dueForReview: Int
    public var items: [Item]
    /// The day's plan blocks, earliest first (build 273). **Nil and empty are different
    /// answers.** Nil means the file was written by a build that did not know about plans,
    /// and the widget says "open PARAGON"; empty means the day has no plan, and the widget
    /// says so. Optional, so a file written before build 273 still decodes (the generated
    /// decoder uses `decodeIfPresent`).
    public var plan: [Span]?
    /// Today's timed calendar events (build 273). **Nil means the calendar is not shown** —
    /// no access, or switched off in Settings — and **never** "no events";
    /// an empty list is a day with no timed events (build 100's rule). All-day events are
    /// left out: they take no hours.
    public var events: [Span]?
    /// Build 340 (AMS Deck Mate, his pick 52): which shape this file has. AMS Deck Mate reads
    /// `day`, `inboxCount`, `items`, `dueText`, `plan` and `events`; **raise this whenever one of
    /// those is renamed or changes meaning**, and Deck Mate says "Update Deck Mate" instead of
    /// showing wrong numbers. Nil in a file written before build 340, which reads as 1.
    public var format: Int?
    public static let currentFormat = 1

    public init(day: DateOnly, written: Date, dueToday: Int, overdue: Int,
                inboxCount: Int, dueForReview: Int, items: [Item],
                plan: [Span]? = nil, events: [Span]? = nil) {
        self.day = day
        self.written = written
        self.dueToday = dueToday
        self.overdue = overdue
        self.inboxCount = inboxCount
        self.dueForReview = dueForReview
        self.items = items
        self.plan = plan
        self.events = events
        self.format = Self.currentFormat
    }

    /// The most actions any widget size shows. Writing more would make the file bigger for
    /// nothing; the widget is a glance, not a list.
    public static let maxItems = 8

    /// The file name inside the App Group container. One constant, so the app and the widget
    /// cannot look in two different places.
    public static let fileName = "widget-snapshot.json"

    /// Nothing to show, but the app has run. Told apart from "no file at all", which means the
    /// app has never been opened on this phone.
    public var isEmpty: Bool { items.isEmpty }

    /// True when the app has not written since yesterday. The widget says "opened yesterday"
    /// rather than drawing yesterday's list as if it were today's — an out-of-date answer
    /// presented as a current one is the fault build 100 is about.
    public func isStale(on today: DateOnly) -> Bool { day != today }

    /// What a widget says in place of a list from another day (audit finding 19).
    ///
    /// It speaks of the list, not of him: while notes are still coming from iCloud the app writes
    /// no new list, so he may well have opened PARAGON today.
    #if os(macOS)
    public static let oldDayText = "From an earlier day. Click to refresh."
    #else
    public static let oldDayText = "From an earlier day. Tap to refresh."
    #endif

    /// The snapshot if it is of the day `date` falls on, else nil. `date` is the timeline
    /// entry's moment, not the clock: WidgetKit draws an entry ahead of time.
    public static func current(_ snapshot: WidgetSnapshot?, at date: Date,
                               calendar: Calendar = DateOnly.calendar) -> WidgetSnapshot? {
        guard let snapshot, !snapshot.isStale(on: DateOnly(date, calendar: calendar)) else { return nil }
        return snapshot
    }

    /// The moments of a widget that only changes with the day: now, and the next midnight, so
    /// the old list goes away by itself even when the system reloads late.
    public static func dayEntryDates(from date: Date, calendar: Calendar = DateOnly.calendar) -> [Date] {
        guard let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: date)),
              midnight > date else { return [date] }
        return [date, midnight]
    }

    /// True when `other` says exactly what this snapshot says, **ignoring only `written`**.
    ///
    /// **Build 271.** The app now looks at its widgets after every change to the notes,
    /// including each save the editor makes while he types. Writing the file and asking the
    /// system to redraw every widget each time would be wasted work, so the app writes again
    /// only when this is false. `written` is the one field that is always different — it is
    /// the time of the write — so comparing it would make every snapshot look new.
    ///
    /// A nil `other` is never the same: with nothing written yet, the first snapshot has to be
    /// written. The day is compared like everything else, so a new day is always a change.
    public func sameContent(as other: WidgetSnapshot?) -> Bool {
        guard let other else { return false }
        var copy = self
        copy.written = other.written
        return copy == other
    }

    /// What **Settings › Widget** says about the Today's plan widget's part of the file
    /// (build 273): "3 blocks · 2 events", "3 blocks · Calendar not shown", "No blocks · No
    /// events". Nil when the file has no plan in it — written by an older build, or not at all
    /// — and Settings then says "Not written yet". **Never "0 blocks"** (build 141): a count of
    /// nothing is said in words.
    public var planSummary: String? {
        guard let plan else { return nil }
        let blocks: String
        if plan.isEmpty {
            blocks = "No blocks"
        } else {
            blocks = plan.count == 1 ? "1 block" : "\(plan.count) blocks"
        }
        let calendar: String
        if let events {
            if events.isEmpty {
                calendar = "No events"
            } else {
                calendar = events.count == 1 ? "1 event" : "\(events.count) events"
            }
        } else {
            calendar = "Calendar not shown"
        }
        return "\(blocks) \u{00B7} \(calendar)"
    }

    /// Where a click on the **Today's plan** widget goes (build 273): the Time Blocks screen,
    /// on today. **The existing scheme** (`amspara://` is one of the four identifiers the
    /// rename kept), with an empty host and the path `/plan`.
    public static let planLink = "amspara:///plan"

    /// Whether a link is `planLink`. **A note link always has the note's title as its host**
    /// (`link(toNoteTitled:)`), so this asks for an empty host as well as the path: a note
    /// called Plan (`amspara://Plan`) can never match, and neither can a capture link.
    public static func opensPlan(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == CaptureItem.urlScheme else { return false }
        let host = url.host ?? ""
        return host.isEmpty && url.path == "/plan"
    }
}

/// The four lists a number on the **What is waiting** widget opens (review round 8, build 315).
public enum WidgetList: String, CaseIterable, Sendable {
    case today, overdue, inbox, review
}

public extension WidgetSnapshot {
    /// `amspara:///list/<name>`: the existing scheme with an empty host, like `planLink`, so a
    /// note called "list" (`amspara://list`) can never be taken for one.
    static func link(toList list: WidgetList) -> String {
        "amspara:///list/\(list.rawValue)"
    }

    /// The list a link asks for, or nil for every other link.
    static func list(for url: URL) -> WidgetList? {
        guard url.scheme?.lowercased() == CaptureItem.urlScheme, (url.host ?? "").isEmpty else { return nil }
        let parts = url.path.split(separator: "/").map(String.init)
        guard parts.count == 2, parts[0] == "list" else { return nil }
        return WidgetList(rawValue: parts[1].lowercased())
    }

    /// A small widget can open one place only (Apple's rule: no separate links on that size).
    /// It opens the first list that has something in it, in the order the numbers are drawn.
    var firstWaitingList: WidgetList {
        if dueToday > 0 { return .today }
        if overdue > 0 { return .overdue }
        if inboxCount > 0 { return .inbox }
        if dueForReview > 0 { return .review }
        return .today
    }
}

public extension WidgetSnapshot {
    /// Reads the snapshot from a container folder. **Every failure reads as nil**, never as an
    /// empty snapshot: "the app has not written yet" and "it wrote nothing to do" are different
    /// answers and the widget draws them differently.
    static func read(fromContainer container: URL) -> WidgetSnapshot? {
        let url = container.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }

    /// Writes it. Atomic, because the widget can be reading while the app writes.
    func write(toContainer container: URL) throws {
        try FileManager.default.createDirectory(at: container, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        try encoder.encode(self)
            .write(to: container.appendingPathComponent(WidgetSnapshot.fileName), options: .atomic)
    }
}

public extension NoteIndex {
    /// The actions worth doing on a day: everything due then or earlier, then the next actions.
    ///
    /// **Moved here in build 174** from `AppModel`, so the planner's Actions column and the
    /// widget ask one question once. Two lists called "today's actions" that could answer
    /// differently is the fault this project keeps finding (the Map, the review and the goal
    /// dashboard before build 162).
    func actionsForPlanning(on day: DateOnly) -> [TaskRef] {
        var seen = Set<String>()
        var result: [TaskRef] = []
        for ref in openTasks(dueOnOrBefore: day) where seen.insert(ref.id).inserted {
            result.append(ref)
        }
        for ref in nextActions() where seen.insert(ref.id).inserted {
            result.append(ref)
        }
        return result
    }

    /// What an action is in aid of: the goal its note serves, else the area it sits in.
    /// The chain, in one line — the same answer the planner's Actions column draws.
    func serves(_ ref: TaskRef) -> (title: String, isGoal: Bool)? {
        guard let note = self.note(path: ref.notePath) else { return nil }
        if let goal = note.goal {
            return (self.goal(matching: goal)?.displayTitle ?? goal, true)
        }
        if let area = note.area {
            return (self.area(named: area)?.displayTitle ?? area, false)
        }
        return nil
    }

    /// The day's plan blocks as the widget carries them: earliest first, in the order
    /// `DayPlan` holds them, so a block's place in the list is its `PlanBlock.index` and the
    /// widget's tie-breaks match **Today**'s (build 266). Empty when the day has no daily note.
    func planSpans(on day: DateOnly) -> [WidgetSnapshot.Span] {
        (dailyNote(for: day)?.planBlocks ?? []).map { block in
            WidgetSnapshot.Span(title: block.title, start: block.start, end: block.end)
        }
    }

    /// Builds what the widget should draw.
    ///
    /// `dueForReview` is handed in rather than worked out here: the rhythm lives in
    /// `VaultConfig`, which the index does not carry, and a snapshot that guessed the default
    /// rhythm would disagree with the review screen beside it.
    ///
    /// **Build 273: the day's plan is in it** (`plan`), read from the day's daily note. No daily
    /// note really does mean nothing planned: a note still coming from iCloud never gets this
    /// far, because the app writes no snapshot while notes are waiting (build 261). `events`
    /// is handed in, because the calendar is the app's to read; **nil means the calendar is
    /// not shown**, never "no events".
    func widgetSnapshot(on day: DateOnly = .today(), inboxCount: Int, dueForReview: Int,
                        written: Date = Date(), limit: Int = WidgetSnapshot.maxItems,
                        events: [WidgetSnapshot.Span]? = nil) -> WidgetSnapshot {
        let actions = actionsForPlanning(on: day)
        let items = actions.prefix(limit).map { ref -> WidgetSnapshot.Item in
            let due = ref.task.dueDate
            let serves = self.serves(ref)
            return WidgetSnapshot.Item(
                id: ref.id,
                title: WidgetSnapshot.widgetTitle(ref.task.title),
                noteTitle: ref.noteTitle,
                noteKind: (self.note(path: ref.notePath)?.declaredKind ?? .project).rawValue,
                dueText: ref.task.pressingDay.map { $0.timeLeftText(from: day) },
                isOverdue: ref.task.isOverdue(on: day),
                serves: serves?.title,
                servesIsGoal: serves?.isGoal ?? false,
                url: WidgetSnapshot.link(toNoteTitled: ref.noteTitle),
                notePath: ref.notePath,
                taskID: ref.task.id,
                rawTitle: ref.task.title,
                due: due,
                countsToday: ref.task.isDue(on: day)
            )
        }
        return WidgetSnapshot(
            day: day,
            written: written,
            dueToday: openTasks(dueOnOrBefore: day).filter { $0.task.isDue(on: day) }.count,
            overdue: actions.filter { $0.task.isOverdue(on: day) }.count,
            inboxCount: inboxCount,
            dueForReview: dueForReview,
            items: Array(items),
            plan: planSpans(on: day),
            events: events
        )
    }
}

public extension WidgetSnapshot {
    /// The task's title with **`#next` taken off, and nothing else**.
    ///
    /// The parser keeps `#tags` in a title on purpose, so a task round-trips through the app
    /// and back to the file unchanged, and every screen in the app shows them. On a Home Screen
    /// widget three lines long that is worth one exception: `#next` is the app's own marker for
    /// "this is the next action", and the widget is showing the task *because* of it, so the
    /// word says nothing there. His own tags stay — those carry information. Nothing is written
    /// back, so the file is untouched either way.
    ///
    /// **A test caught this**, not a screenshot: the widget would have read
    /// "Order the saddle #next" on his phone. Same family as build 153's grey page badge.
    static func widgetTitle(_ title: String) -> String {
        // Build 428: nor does `#milestone`.
        let title = Milestones.withoutTag(title)
        // The task parser's own pattern, so "#nextweek" and "#next-year" are left alone.
        let pattern = "(?<!\\S)#\(Note.nextActionTag)(?![\\p{L}\\p{N}_/\\-])"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return title
        }
        let range = NSRange(title.startIndex..., in: title)
        let stripped = regex.stringByReplacingMatches(in: title, range: range, withTemplate: "")
        return stripped
            .replacingOccurrences(of: "  +", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)
    }

    /// `amspara://<note title>`, which `AppModel.handle(url:)` has opened since build 39.
    /// **The existing scheme, never a new one**: `amspara://` is one of the four identifiers
    /// the rename deliberately kept, and his Shortcuts already use it.
    static func link(toNoteTitled title: String) -> String {
        let allowed = CharacterSet.urlHostAllowed
        let encoded = title.addingPercentEncoding(withAllowedCharacters: allowed) ?? title
        // Build 425: a note called "Mail" or "Capture" says that it is a note; the bare link is a
        // command. Only these few titles: every other link stays as it always was.
        let mark = commandHosts.contains(title.lowercased()) ? "?open=note" : ""
        return "amspara://\(encoded)\(mark)"
    }

    /// The names that are commands when they stand alone in a link.
    private static let commandHosts: Set<String> = ["capture", "record", "mail", "timeblock"]

    /// The same link with a project's hidden id, which still opens it after a rename (build 421).
    static func link(toNoteTitled title: String, projectID: String) -> String {
        let plain = link(toNoteTitled: title)
        return plain + (plain.contains("?") ? "&" : "?") + "id=" + projectID
    }

    /// Build 425: true when a link says itself that it is about a note, whatever the title. A
    /// link with something to capture never is.
    static func namesANote(_ url: URL) -> Bool {
        guard CaptureItem.isOurScheme(url.scheme), CaptureItem(url: url) == nil,
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return false }
        return items.contains { ($0.name == "open" && $0.value == "note") || ($0.name == "id" && $0.value?.isEmpty == false) }
    }

    /// The title a note link carries, read back **once**. Taking the percent signs out a second
    /// time turned "50% done" into nothing (build 425).
    static func title(inLink url: URL) -> String? {
        guard let host = url.host(percentEncoded: false), !host.isEmpty else { return nil }
        return host
    }
}
