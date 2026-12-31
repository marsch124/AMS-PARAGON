import Foundation

/// Build 421: what a hand-over line becomes in its project (the line's optional `as` field).
public enum CaptureAs: String, CaseIterable, Sendable {
    /// A task under Tasks.
    case task
    /// A dated task tagged `#milestone` under Milestones. An older PARAGON, and Anna's, see a
    /// dated task.
    case milestone
    /// A line under Material.
    case material
}

public extension CaptureItem {
    /// What the line asks to become; nil when it does not say, or says a word this build does
    /// not know (it is then filed the way `asTask` says).
    var asKind: CaptureAs? { asWord.flatMap { CaptureAs(rawValue: $0.lowercased()) } }

    /// The `^t` mark a task made from this line carries, worked out from `key`: the key itself
    /// when it is one (`t` and 4 to 12 hex letters, or the hex letters alone), else a mark made
    /// from the key's words — the same one every time, on every device.
    var taskMark: String? {
        guard let key = key?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), !key.isEmpty else { return nil }
        func isHex(_ s: Substring) -> Bool { (4...12).contains(s.count) && s.allSatisfy { $0.isASCII && $0.isHexDigit } }
        if key.hasPrefix("t"), isHex(key.dropFirst()) { return key }
        if isHex(key[...]) { return "t" + key }
        return "t" + ProjectID.workedOut(created: nil, firstPath: key, salt: "key").dropFirst(ProjectID.prefix.count)
    }

    // MARK: A line that waited for an update (review of build 420, point a)

    /// How old a line out of the unread file may be and still be filed as if it had just come.
    static let lateAfter: TimeInterval = 7 * 24 * 3600

    /// True for a line that waited in the unread file for more than a week: an older build
    /// could not read it, and by now nobody remembers handing it over.
    func isLate(now: Date = Date()) -> Bool {
        fromUnread && now.timeIntervalSince(createdAt) > Self.lateAfter
    }

    /// **The age rule.** A line that is read only after more than a week is not acted on as if
    /// it were new: it does not go into a project by itself and it ticks nothing. It is put
    /// into the Inbox as a plain line that says when it was handed over, so he sees it and
    /// decides. Its files, link and key ride along.
    func lateForm() -> CaptureItem {
        var late = self
        let day = DateOnly(createdAt).description
        if let done = seedboardDone {
            late.seedboardDone = nil
            late.text = "Ticked in Seedboard on \(day), read only now: \(done.words)"
        } else {
            late.text = "Handed over on \(day), read only now: \(text)"
        }
        late.target = .inbox
        late.targetID = nil
        late.asWord = nil
        late.asTask = false
        return late
    }
}

/// Where a hand-over line goes (build 421).
public enum HandOverPlace: Equatable, Sendable {
    /// It names no project: filed as before, where `target` says.
    case asItSays
    /// Into this project.
    case project(path: String, title: String)
    /// Its project is not on this device yet: the line waits.
    case wait
    /// Into the Inbox, and why.
    case inbox(HandOverDetour)
}

public enum HandOverDetour: Equatable, Sendable {
    /// The project is in the Archive: nothing is added to a project that was put away.
    case archived(title: String)
    /// No project with this id is here, and it has been waited for.
    case notFound

    /// The words shown once the line is in the Inbox.
    public var message: String {
        switch self {
        case .archived(let title): return "Filed in the Inbox: \u{201C}\(title)\u{201D} is in the Archive."
        case .notFound: return "Filed in the Inbox: its project is not on this device."
        }
    }
}

public extension NoteIndex {
    /// How long a line waits for a project this device has not seen, counted from when the
    /// line was written.
    static let handOverWait: TimeInterval = 24 * 3600
    /// And at least this long from the first look that did not find it (`firstMiss`): a
    /// project made on another device a minute ago is on its way.
    static let handOverSecondLook: TimeInterval = 5 * 60

    /// Build 425: how long a line waits while some notes are listed and not downloaded: its
    /// project may be one of them. Not for ever, for a file may never come.
    static let handOverCloudWait: TimeInterval = 7 * 24 * 3600

    /// Whether a project that is "not here" may still be on its way.
    static func projectMayArrive(for item: CaptureItem, arriving: Bool, notesWaiting: Int, now: Date = Date()) -> Bool {
        arriving || (notesWaiting > 0 && now.timeIntervalSince(item.createdAt) < handOverCloudWait)
    }

    /// Where the line goes.
    /// - `arriving`: the folder is still coming from iCloud; a project that is "not here" may
    ///   only be not listed yet, so the line waits.
    /// - `firstMiss`: when this device first looked for the line's project and did not find it.
    func place(for item: CaptureItem, now: Date = Date(), arriving: Bool = false, firstMiss: Date? = nil) -> HandOverPlace {
        guard let id = ProjectID.cleaned(item.targetID) else { return .asItSays }
        if let project = project(withID: id) {
            if project.isArchived { return .inbox(.archived(title: project.displayTitle)) }
            return .project(path: project.relativePath, title: project.displayTitle)
        }
        if arriving { return .wait }
        if now.timeIntervalSince(item.createdAt) < Self.handOverWait { return .wait }
        guard let firstMiss else { return .wait }
        return now.timeIntervalSince(firstMiss) < Self.handOverSecondLook ? .wait : .inbox(.notFound)
    }

    /// Every `^t…` mark that stands in the notes here, read in one pass. For a look at the
    /// waiting list with many keyed lines (a tied Seedboard board): asking `holdsTask` for each
    /// line reads all notes again each time (second review: 250 ms a line at 5,000 notes).
    func taskMarks() -> Set<String> {
        var marks: Set<String> = []
        for note in notes where note.body.contains("^t") {
            let ns = note.body as NSString
            for m in Self.markRegex.matches(in: note.body, range: NSRange(location: 0, length: ns.length)) {
                marks.insert(ns.substring(with: m.range(at: 1)))
            }
        }
        return marks
    }

    private static let markRegex = try! NSRegularExpression(pattern: #"(?<=\s)\^(t[0-9a-f]{4,12})(?=\s|$)"#,
                                                            options: [.anchorsMatchLines])

    /// True when a task with this `^t` mark stands in any note here.
    func holdsTask(marked mark: String?) -> Bool {
        guard let mark, !mark.isEmpty else { return false }
        return notes.contains { $0.holdsTask(marked: mark) }
    }
}

public extension Note {
    /// True when a line of this note ends in the mark `^<mark>` (or carries it before a space).
    func holdsTask(marked mark: String) -> Bool {
        let wanted = "^" + mark
        var from = body.startIndex
        while let found = body.range(of: wanted, range: from..<body.endIndex) {
            let before = found.lowerBound == body.startIndex ? " " : body[body.index(before: found.lowerBound)]
            let after = found.upperBound == body.endIndex ? "\n" : body[found.upperBound]
            if before.isWhitespace, after.isWhitespace { return true }
            from = found.upperBound
        }
        return false
    }
}

/// What handing a line into a project did.
public enum HandOverResult: Equatable, Sendable {
    /// Written into the project.
    case added(Note)
    /// It was there already (the same key, the same address): nothing was written.
    case alreadyThere(Note)

    public var note: Note {
        switch self {
        case .added(let note), .alreadyThere(let note): return note
        }
    }
}

public extension Vault {
    /// Files a hand-over line into the project at `path` (build 421): a task under Tasks, a
    /// milestone under Milestones, a line under Material, or a plain line under Notes, as the
    /// line says. **Never twice**: a task whose mark already stands in the project, or a
    /// Material line with an address that is already listed, writes nothing.
    ///
    /// The project is read from the file at this moment, so what another device or the editor
    /// wrote a second ago is kept. Its hidden id is written in the same write when it had none
    /// (`idToWrite`: `NoteIndex.idToWrite(for:)`).
    ///
    /// Throws `notDownloadedYet` while the project is still coming from iCloud (the line then
    /// waits) and whatever `save` throws.
    /// `filesPlace` (build 427): the folder for this project's files when none is written yet.
    func hand(_ item: CaptureItem, intoProjectAt path: String, idToWrite: String? = nil,
              filesRoot: URL? = nil, filesPlace: String? = nil) throws -> HandOverResult {
        guard isNotePath(path), CloudFiles.exists(url(for: path)) else { throw VaultError.notDownloadedYet(path) }
        // Build 425: never into an older copy while iCloud brings a newer one (`NewerCopyWait`).
        try stopWhileNewerCopyComes(path)
        var note = try loadNote(relativePath: path)
        let mark = item.taskMark
        if let mark, note.holdsTask(marked: mark) { return .alreadyThere(note) }
        note = note.withProjectIDWritten(taking: idToWrite)

        if let files = item.files, !files.isEmpty {
            note = note.withProjectFilesPlace(filesPlace)
            let before = note.text
            let filed = try fileShared(item, into: note, filesRoot: filesRoot, under: Material.heading)
            return filed.text == before ? .alreadyThere(filed) : .added(filed)
        }
        switch item.asKind {
        case .material:
            let made = Material.line(text: item.text, url: item.url)
            guard Material.add(line: made.line, address: made.address, to: &note) else { return .alreadyThere(note) }
        case .milestone:
            var task = TaskParser.normalized(TaskItem(title: item.lineText))
            if !task.tags.contains(where: { $0.caseInsensitiveCompare(Milestones.tag) == .orderedSame }) {
                task = TaskParser.normalized(TaskItem(title: item.lineText + " #" + Milestones.tag))
            }
            task.id = mark
            note.append(task: task, sectionHeading: Milestones.heading, fromLevel: 2)
        case .task:
            var task = TaskParser.normalized(TaskItem(title: item.lineText))
            task.id = mark
            note.append(task: task)
        case nil:
            if item.asTask {
                var task = TaskParser.normalized(TaskItem(title: item.lineText))
                task.id = mark
                note.append(task: task)
            } else {
                // A keyed line of notes has no mark to be known by: the same line standing in
                // the project already is "there" (second review, finding 7).
                let line = "- " + item.lineText
                if item.key != nil, note.lines.contains(line) { return .alreadyThere(note) }
                note.appendLine(line, under: "Notes")
            }
        }
        return .added(try save(note))
    }
}

/// Build 421: the names a milestone goes by in a project file. The Milestones panel itself
/// comes with a later build; from this one a hand-over can already bring a milestone in.
public enum Milestones {
    public static let heading = "Milestones"
    public static let tag = "milestone"
}
