import Foundation

/// The PARAGON half of the link to AMS Financial Steward (build 368). The contract is `EventBridge`
/// (the same file as in Steward). Everything here is a rule on notes, with no keychain and no screen,
/// so each rule has a small test.
///
/// The link on a project is one line in its frontmatter: `steward-event: <event id>`. After "Not now"
/// on the question "Mark the project done?" the project says `steward-asked: done`.
public extension Note {
    static let stewardEventKey = "steward-event"
    static let stewardAskedKey = "steward-asked"

    /// The Steward event this project is linked to.
    var stewardEvent: String? {
        guard let id = frontmatter.string(Note.stewardEventKey)?.trimmingCharacters(in: .whitespacesAndNewlines), !id.isEmpty else { return nil }
        return id
    }
    /// He said "Not now" to the question about marking this project done.
    var stewardAskedDone: Bool { frontmatter.string(Note.stewardAskedKey)?.lowercased() == "done" }

    /// Build 407: the paths this project had before a rename or a move, oldest first, so a Steward wish
    /// linked by path still finds it. Written on rename, archive and Put back.
    static let formerPathsKey = "former-paths"
    var formerPaths: [String] { frontmatter.list(Note.formerPathsKey) }

    /// This note, already given its new path, remembering `oldPath` as a former path
    /// (projects only; at most the last 10; no doubles; never its own path now).
    func rememberingFormerPath(_ oldPath: String) -> Note {
        guard isStewardProject, !oldPath.isEmpty, oldPath != relativePath else { return self }
        var paths = formerPaths.filter { $0 != oldPath && $0 != relativePath }
        paths.append(oldPath)
        var n = self
        n.frontmatter.set(Note.formerPathsKey, list: Array(paths.suffix(10)))
        return n
    }

    /// A project as far as the link is concerned: a project note, or an archived one that still says it was a project.
    var isStewardProject: Bool { kind == .project || frontmatter.string("type")?.lowercased() == "project" }
}

public extension Array where Element == Note {
    /// Build 425: the project that stood at `path` before it was renamed or moved. Nil when no
    /// live project did, or more than one.
    func projectOnce(at path: String) -> Note? {
        let found = filter { $0.isStewardProject && !$0.isArchived && !$0.isConflictCopy && $0.formerPaths.contains(path) }
        return found.count == 1 ? found[0] : nil
    }
}

public enum StewardLink {
    /// What one message does to the vault.
    public enum Outcome: Equatable {
        /// These notes changed (whole notes, ready to save). The message is deleted afterwards.
        case edit([Note])
        /// Make a new project with this title, deadline and link; then the message is deleted.
        case make(title: String, due: String?, event: String)
        /// Nothing to do (the project cannot be found, or it is already so): delete the message quietly.
        case discard
        /// Not for this app or not understood: leave it where it is.
        case leave
    }

    /// The project list PARAGON writes for Steward: every live project (active or on hold) and every project that
    /// carries a link, whatever its state. Sorted by title so an unchanged vault gives an unchanged list.
    public static func projectList(from notes: [Note]) -> [EventBridge.Project] {
        notes.filter { $0.isStewardProject && ($0.stewardEvent != nil || $0.noteStatus == .active || $0.noteStatus == .onHold
                                               || !$0.formerPaths.isEmpty) }
            .map { n in
                EventBridge.Project(path: n.relativePath, title: n.displayTitle, status: n.noteStatus.rawValue,
                                    due: n.dueDate?.description, event: n.stewardEvent,
                                    formerPaths: n.formerPaths.isEmpty ? nil : n.formerPaths)
            }
            .sorted { ($0.title, $0.path) < ($1.title, $1.path) }
    }

    /// Is this list the same as the one written last (ignoring the time it was written)?
    public static func sameProjects(_ a: [EventBridge.Project], _ b: [EventBridge.Project]?) -> Bool { a == b }

    // MARK: What cannot be read (audit finding 56)

    /// A list written in a newer form than this build knows is not read: a field could mean
    /// something else in it (`EventBridge.format`).
    public static func readable(_ list: EventBridge.EventList?) -> EventBridge.EventList? {
        guard let list, list.format <= EventBridge.format else { return nil }
        return list
    }

    /// Steward's list is there, written in a newer form than this build reads: PARAGON is the
    /// one to update. Not "open Steward once" — it has been opened, and opening it again
    /// changes nothing. `format`: the list's own number, nil when there is no list or no number.
    public static func needsNewerParagon(format: Int?) -> Bool {
        (format ?? 0) > EventBridge.format
    }

    /// How long a message nobody can read stays in its box: an update of PARAGON may read it.
    public static let unreadableWait: TimeInterval = 30 * 86_400
    /// How many set-aside messages are kept on the device, newest last.
    public static let setAsideKept = 20

    /// The messages that cannot be read, as they stand now: since when each has been seen, and
    /// which have waited long enough to be set aside. One that has gone is forgotten.
    public static func sortUnreadable(_ ids: [String], firstSeen: [String: Date], now: Date)
        -> (setAside: [String], firstSeen: [String: Date]) {
        var seen: [String: Date] = [:]
        var aside: [String] = []
        for id in ids {
            // A date in the future (the device's clock was wrong) starts again from now.
            let since = min(firstSeen[id] ?? now, now)
            if now.timeIntervalSince(since) >= unreadableWait { aside.append(id) } else { seen[id] = since }
        }
        return (aside, seen)
    }

    // MARK: A project that is not here (build 425)

    /// What to do with a message before `apply`.
    public enum Turn: Equatable {
        /// Its project is here, or it needs none.
        case now
        /// Its project is not here yet: the message stays where it is.
        case wait
        /// Waited for a day: the task's words go into the Inbox instead of being lost.
        case inbox(CaptureItem)
    }

    /// The messages of one event, in the order they were sent. While a "link" waits for its
    /// project, the tasks and days sent after it wait too: they are meant for that project.
    /// A later link, unlink or new project **replaces** the link that waits: it is taken now,
    /// and the older one goes. Not for ever: a message older than `projectWait` holds none.
    public struct Order {
        private var links: [String: [EventBridge.Message]] = [:]
        private var heldTasks: Set<String> = []
        private var heldAll: Set<String> = []
        public init() {}

        public func mayTake(_ m: EventBridge.Message) -> Bool {
            if heldAll.contains(m.event) { return false }
            return m.known == .addTask || m.known == .setDue ? !heldTasks.contains(m.event) : true
        }
        /// The waiting links that this message, taken now, makes void.
        public mutating func replaced(by m: EventBridge.Message) -> [EventBridge.Message] {
            guard [.link, .unlink, .makeProject].contains(m.known), let old = links.removeValue(forKey: m.event) else { return [] }
            heldTasks.remove(m.event)
            return old
        }
        /// This message could not be done now and stays.
        public mutating func stays(_ m: EventBridge.Message, now: Date = Date()) {
            if m.known == .link { links[m.event, default: []].append(m) }
            guard now.timeIntervalSince(m.sent) < projectWait else { return }
            switch m.known {
            case .link, .addTask, .setDue: heldTasks.insert(m.event)
            // Not written just now: nothing may pass it.
            case .unlink, .makeProject: heldAll.insert(m.event)
            default: break
            }
        }
    }

    /// How long a message waits for its project, like a hand-over line.
    public static let projectWait: TimeInterval = 24 * 3600

    /// A link made on another device a minute ago, or a note still on its way, is not "gone".
    public static func turn(of m: EventBridge.Message, notes: [Note], now: Date = Date()) -> Turn {
        guard let kind = m.known, kind.box == .toParagon else { return .now }
        let isHere: Bool
        switch kind {
        case .addTask, .setDue: isHere = notes.contains { $0.isStewardProject && $0.stewardEvent == m.event }
        case .link: isHere = m.path.map { path in notes.contains { $0.isStewardProject && $0.relativePath == path } || notes.projectOnce(at: path) != nil } ?? true
        case .makeProject, .unlink, .moveDays: isHere = true
        }
        if isHere { return .now }
        let age = now.timeIntervalSince(m.sent)
        if age < projectWait, age > -projectWait { return .wait }
        let words = (m.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard kind == .addTask, !words.isEmpty else { return .now }
        // The message's own id is the key: stopped before the message was deleted, never twice.
        return .inbox(CaptureItem(text: words, target: .inbox, asTask: true, createdAt: now, key: "steward-" + m.id))
    }

    /// The list for Steward while some notes are still in iCloud only: what was written before
    /// about those stays in it, or Steward would call their projects gone.
    public static func keeping(_ before: [EventBridge.Project], in list: [EventBridge.Project], waiting: [String]) -> [EventBridge.Project] {
        guard !waiting.isEmpty, !before.isEmpty else { return list }
        let away = Set(waiting), here = Set(list.map(\.path))
        let kept = before.filter { away.contains($0.path) && !here.contains($0.path) }
        return kept.isEmpty ? list : (list + kept).sorted { ($0.title, $0.path) < ($1.title, $1.path) }
    }

    /// What a message does. `notes` is every note in the vault.
    public static func apply(_ m: EventBridge.Message, to notes: [Note]) -> Outcome {
        guard let kind = m.known, kind.box == .toParagon else { return .leave }
        let carrying = notes.filter { $0.isStewardProject && $0.stewardEvent == m.event }
        switch kind {
        case .makeProject:
            // Already made (or linked): never a second one.
            if !carrying.isEmpty { return .discard }
            let title = (m.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !title.isEmpty else { return .discard }
            if var same = notes.first(where: { $0.isStewardProject && $0.noteStatus.isLive && $0.stewardEvent == nil
                                                && $0.displayTitle.compare(title, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame }) {
                same.frontmatter.set(Note.stewardEventKey, m.event)
                return .edit([same])
            }
            return .make(title: title, due: m.day.flatMap { DateOnly($0) }?.description, event: m.event)
        case .link:
            // Build 425: also a project that was renamed or moved since Steward read its list.
            guard let wanted = m.path, var target = notes.first(where: { $0.relativePath == wanted && $0.isStewardProject })
                    ?? notes.projectOnce(at: wanted) else { return .discard }
            let path = target.relativePath
            var changed: [Note] = []
            for var other in carrying where other.relativePath != path {
                other.frontmatter.remove(Note.stewardEventKey)
                other.frontmatter.remove(Note.stewardAskedKey)
                changed.append(other)
            }
            if target.stewardEvent != m.event {
                target.frontmatter.set(Note.stewardEventKey, m.event)
                target.frontmatter.remove(Note.stewardAskedKey)
                changed.append(target)
            }
            return changed.isEmpty ? .discard : .edit(changed)
        case .unlink:
            let changed = carrying.map { n -> Note in
                var n = n
                n.frontmatter.remove(Note.stewardEventKey)
                n.frontmatter.remove(Note.stewardAskedKey)
                return n
            }
            return changed.isEmpty ? .discard : .edit(changed)
        case .setDue:
            guard let day = m.day.flatMap({ DateOnly($0) }) else { return .discard }
            let changed = carrying.filter { $0.dueDate != day }.map { n -> Note in
                var n = n
                n.frontmatter.set("due", day.description)
                return n
            }
            return changed.isEmpty ? .discard : .edit(changed)
        case .addTask:
            let words = (m.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !words.isEmpty, var project = carrying.first(where: { !$0.isArchived }) ?? carrying.first else { return .discard }
            // The same words are never added twice (a message handled, then the app stopped before deleting it).
            // Build 425: the whole task, not one that only begins with the same words.
            let task = TaskParser.normalized(TaskItem(title: words))
            if project.tasks.contains(where: { $0.title == task.title }) { return .discard }
            _ = project.append(task: task)
            return .edit([project])
        case .moveDays:
            return .leave
        }
    }

    /// The project PARAGON asks about ("Mark the project done?"): live, linked to a finished event, not asked before.
    public static func doneQuestion(notes: [Note], events: [EventBridge.Event]) -> (note: Note, event: EventBridge.Event)? {
        let projects = projectList(from: notes)
        for p in projects {
            guard let event = EventBridge.eventIsFinished(for: p, in: events),
                  let note = notes.first(where: { $0.relativePath == p.path }), !note.stewardAskedDone else { continue }
            return (note, event)
        }
        return nil
    }

    /// The note with "Not now" written on it.
    public static func askedDone(_ note: Note) -> Note {
        var n = note
        n.frontmatter.set(Note.stewardAskedKey, "done")
        return n
    }

    /// The link a project's menu opens: its event in Steward, or a new event filled in from the project.
    public static func stewardURL(for note: Note) -> URL? {
        if let id = note.stewardEvent {
            return URL(string: "amsfinancialsteward://event/" + (id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id))
        }
        var c = URLComponents()
        c.scheme = "amsfinancialsteward"
        c.host = "new-event"
        var items = [URLQueryItem(name: "project", value: note.relativePath), URLQueryItem(name: "title", value: note.displayTitle)]
        if let due = note.dueDate { items.append(URLQueryItem(name: "due", value: due.description)) }
        c.queryItems = items
        return c.url
    }

    /// The question after he changes a linked project's deadline: only when it really moved to another day than the event's first.
    public static func shouldAskToMoveEvent(project: Note, newDue: DateOnly?, events: [EventBridge.Event]) -> EventBridge.Event? {
        guard let id = project.stewardEvent, let newDue,
              let event = events.first(where: { $0.id == id }), event.finished == nil, event.from != newDue.description else { return nil }
        return event
    }

    /// When an event is: "On now, until 2027-03-14", "Starts tomorrow" or "Starts in 25 days".
    public static func whenWords(_ e: EventBridge.Event, today: String) -> String {
        guard let n = EventBridge.days(from: today, to: e.from) else { return e.from }
        if n <= 0 { return "On now, until \(e.to)" }
        if n == 1 { return "Starts tomorrow" }
        return "Starts in \(n) days"
    }

    /// "Planned 9 800 kr · spent 6 400 kr"; build 411: "Spent 6 400 kr" when nothing is planned
    /// (Steward's events have no plan since its 1.13, so it sends 0).
    public static func moneyLine(_ e: EventBridge.Event) -> String {
        if e.planned == 0 { return "Spent \(EventBridge.kronor(e.spent))" }
        return "Planned \(EventBridge.kronor(e.planned)) · spent \(EventBridge.kronor(e.spent))"
    }

    /// Build 407: opens Steward at a wish in "Thinking about it".
    public static func wishURL(id: String) -> URL? {
        URL(string: "amsfinancialsteward://thinking/" + (id.addingPercentEncoding(withAllowedCharacters: unreserved) ?? id))
    }
    /// Letters, digits and - . _ ~ stay; a slash, space or ? in an id is encoded.
    private static var unreserved: CharacterSet {
        CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
    }

    /// The wishes linked to this project, by its path now or any path it had before.
    public static func wishes(for note: Note, in list: EventBridge.EventList?) -> [EventBridge.Wish] {
        guard note.isStewardProject else { return [] }
        return EventBridge.wishes(for: note.relativePath, in: list, formerPaths: note.formerPaths)
    }

    /// Build 407: "Thinking about it in Steward · New tent · 4 500 kr" (whole kronor; no amount when 0).
    /// A planned wish says "Planned in Steward · …". A name longer than 28 letters is cut with "…".
    public static func wishWords(_ w: EventBridge.Wish) -> String {
        let name = w.name.count > 28 ? String(w.name.prefix(27)).trimmingCharacters(in: .whitespaces) + "\u{2026}" : w.name
        let lead = w.state == "planned" ? "Planned in Steward" : "Thinking about it in Steward"
        var words = "\(lead) \u{00B7} \(name)"
        if w.amount >= 50 { words += " \u{00B7} \(EventBridge.kronor(w.amount))" }
        return words
    }
}

private extension NoteStatus {
    var isLive: Bool { self == .active || self == .onHold }
}
