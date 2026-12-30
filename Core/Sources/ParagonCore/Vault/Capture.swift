import Foundation

/// Where a quick capture lands.
public enum CaptureTarget: Codable, Equatable, Hashable, Sendable {
    case inbox
    case today
    case note(path: String)

    public var label: String {
        switch self {
        case .inbox: return "Inbox"
        case .today: return "Today's note"
        case .note(let path): return (path.split(separator: "/").last.map(String.init) ?? path).replacingOccurrences(of: ".md", with: "")
        }
    }

    /// `inbox`, `today` or a note path, as used in the URL scheme.
    public var queryValue: String {
        switch self {
        case .inbox: return "inbox"
        case .today: return "today"
        case .note(let path): return path
        }
    }

    public init(queryValue: String?) {
        switch queryValue?.lowercased() {
        case nil, "", "inbox": self = .inbox
        case "today": self = .today
        default: self = .note(path: queryValue ?? "")
        }
    }
}

/// One captured thought: text, an optional link, and where it should go.
public struct CaptureItem: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var text: String
    public var url: URL?
    public var target: CaptureTarget
    /// true: `- [ ] text` under Tasks. false: `- text` under Notes.
    public var asTask: Bool
    public var createdAt: Date
    /// Build 318: pictures and PDFs shared along, waiting beside the outbox — each a path from
    /// the `capture-files` folder (`SharedFiles`). Nil for every capture without files, and
    /// absent from the lines older builds wrote.
    public var files: [String]?
    /// Build 341: a line Seedboard writes when a box is ticked on a board — "tick the one open
    /// task with these words". Nil for every other capture. Such a line has no `id` and no
    /// `text` of its own, so a PARAGON older than 341 cannot read it and skips it: it is never
    /// filed as a new task. It is never filed as one here either (`Vault.tickSeedboardDone`).
    public var seedboardDone: SeedboardDone?
    /// Build 421: the hidden id of the project this belongs in (`ProjectID`, `p-` and twelve
    /// hex letters). Nil for every line without one. **An optional field on the old shape**:
    /// a PARAGON before 421 reads the line, files it where `target` says (writers put
    /// `"inbox"` there) and, when the line has to wait, hands it back with the field in it.
    public var targetID: String?
    /// Build 421: the line's own mark, so the same thing handed over twice (two devices, a
    /// press repeated) is added once. For a task it is the task's `^t` mark.
    public var key: String?
    /// Build 421: what the line becomes in its project: `task`, `milestone` or `material`
    /// (`CaptureAs`). Kept as the word that was written; a word this build does not know
    /// is filed the way `asTask` says.
    public var asWord: String?
    /// Build 421: this line was waiting in the unread file (`capture-unread.jsonl`) because an
    /// older build could not read it. Never written into a line; set when it is taken in.
    public var fromUnread = false

    public init(id: UUID = UUID(), text: String, url: URL? = nil, target: CaptureTarget = .inbox, asTask: Bool = true, createdAt: Date = Date(),
                files: [String]? = nil, seedboardDone: SeedboardDone? = nil,
                targetID: String? = nil, key: String? = nil, as asKind: CaptureAs? = nil) {
        self.targetID = targetID
        self.key = key
        self.asWord = asKind?.rawValue
        self.seedboardDone = seedboardDone
        self.files = files
        self.id = id
        self.text = text
        self.url = url
        self.target = target
        self.asTask = asTask
        self.createdAt = createdAt
    }

    /// Build 425: one share with several links becomes one item for each link, since an item (and
    /// a line of a project's material) holds one. The words and the files stay with the first.
    public func split(over links: [URL]) -> [CaptureItem] {
        var seen = Set<String>()
        let links = links.filter { seen.insert($0.absoluteString).inserted }
        var first = self
        first.url = links.first
        return [first] + links.dropFirst().map { link in
            CaptureItem(text: "", url: link, target: target, asTask: asTask, createdAt: createdAt,
                        targetID: targetID, as: targetID == nil ? nil : .material)
        }
    }

    public static let urlScheme = "amspara"

    private enum Keys: String, CodingKey {
        case id, text, url, target, asTask, createdAt, files
        case kind, words, board, place, path, when
        case targetID, key
        case asWord = "as"
    }

    /// Two lines are the same when they say the same; where one came from is not part of it.
    public static func == (a: CaptureItem, b: CaptureItem) -> Bool {
        a.id == b.id && a.text == b.text && a.url == b.url && a.target == b.target && a.asTask == b.asTask
            && a.createdAt == b.createdAt && a.files == b.files && a.seedboardDone == b.seedboardDone
            && a.targetID == b.targetID && a.key == b.key && a.asWord == b.asWord
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Keys.self)
        if let kind = try c.decodeIfPresent(String.self, forKey: .kind) {
            // A kind this build does not know is skipped, never filed as a task.
            guard kind == SeedboardDone.kind else {
                throw DecodingError.dataCorruptedError(forKey: .kind, in: c, debugDescription: "unknown kind")
            }
            let done = SeedboardDone(words: try c.decode(String.self, forKey: .words),
                                     board: try c.decodeIfPresent(String.self, forKey: .board) ?? "",
                                     place: try c.decodeIfPresent(String.self, forKey: .place) ?? "inbox",
                                     path: try c.decodeIfPresent(String.self, forKey: .path),
                                     targetID: (try? c.decodeIfPresent(String.self, forKey: .targetID)) ?? nil,
                                     key: (try? c.decodeIfPresent(String.self, forKey: .key)) ?? nil)
            let when = try c.decodeIfPresent(Date.self, forKey: .when)
            self.init(id: done.steadyID(when: when), text: done.words, target: .inbox, asTask: false,
                      createdAt: when ?? Date(), seedboardDone: done)
            return
        }
        self.init(id: try c.decode(UUID.self, forKey: .id), text: try c.decode(String.self, forKey: .text),
                  url: try c.decodeIfPresent(URL.self, forKey: .url),
                  // Build 425: also as a plain word (`"target":"inbox"`), as a link says it.
                  target: try (try? c.decode(String.self, forKey: .target)).map { CaptureTarget(queryValue: $0) }
                      ?? c.decode(CaptureTarget.self, forKey: .target),
                  asTask: try c.decode(Bool.self, forKey: .asTask), createdAt: try c.decode(Date.self, forKey: .createdAt),
                  files: try c.decodeIfPresent([String].self, forKey: .files))
        // Build 421: the three optional fields. A field of another shape than a word (a
        // newer writer's) is read as "not there": the line is still filed, never unread.
        targetID = (try? c.decodeIfPresent(String.self, forKey: .targetID)) ?? nil
        key = (try? c.decodeIfPresent(String.self, forKey: .key)) ?? nil
        asWord = (try? c.decodeIfPresent(String.self, forKey: .asWord)) ?? nil
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Keys.self)
        if let done = seedboardDone {
            try c.encode(SeedboardDone.kind, forKey: .kind)
            try c.encode(done.words, forKey: .words)
            try c.encode(done.board, forKey: .board)
            try c.encode(done.place, forKey: .place)
            try c.encodeIfPresent(done.path, forKey: .path)
            try c.encodeIfPresent(done.targetID, forKey: .targetID)
            try c.encodeIfPresent(done.key, forKey: .key)
            try c.encode(createdAt, forKey: .when)
            return
        }
        try c.encode(id, forKey: .id)
        try c.encode(text, forKey: .text)
        try c.encodeIfPresent(url, forKey: .url)
        try c.encode(target, forKey: .target)
        try c.encode(asTask, forKey: .asTask)
        try c.encode(createdAt, forKey: .createdAt)
        try c.encodeIfPresent(files, forKey: .files)
        try c.encodeIfPresent(targetID, forKey: .targetID)
        try c.encodeIfPresent(key, forKey: .key)
        try c.encodeIfPresent(asWord, forKey: .asWord)
    }

    /// Build 421: the second link name. It opens the same door; that it is registered tells
    /// an app outside PARAGON's app group "this PARAGON has the project chooser".
    public static let pickScheme = "amspara-pick"
    public static func isOurScheme(_ scheme: String?) -> Bool {
        let scheme = scheme?.lowercased()
        return scheme == urlScheme || scheme == pickScheme
    }

    /// Build 421: `…&pick=project` — the sender asks PARAGON to show its project chooser.
    public static func asksForProjectChooser(_ url: URL) -> Bool {
        guard isOurScheme(url.scheme), url.host?.lowercased() == "capture",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return false }
        return items.first { $0.name == "pick" }?.value?.lowercased() == "project"
    }

    /// Parses `amspara://capture?text=...&url=...&target=inbox|today|<note path>&note=1`,
    /// and since build 421 `&targetID=<project id>`, `&key=<mark>`, `&as=task|milestone|material`.
    public init?(url: URL) {
        guard Self.isOurScheme(url.scheme), url.host?.lowercased() == "capture",
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return nil }
        let items = components.queryItems ?? []
        func value(_ name: String) -> String? { items.first { $0.name == name }?.value }
        let text = (value("text") ?? value("title") ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        // Only web and mail links are kept; anything else (file:, javascript:) is dropped.
        let link = value("url").flatMap(URL.init(string:)).flatMap { url -> URL? in
            ["http", "https", "mailto"].contains(url.scheme?.lowercased() ?? "") ? url : nil
        }
        guard !text.isEmpty || link != nil else { return nil }
        let asNote = ["1", "true", "yes"].contains((value("note") ?? "").lowercased())
        self.init(text: text.isEmpty ? (link?.absoluteString ?? "") : text, url: link,
                  target: CaptureTarget(queryValue: value("target")), asTask: !asNote)
        // Build 421. Only a whole id counts; anything else is "no project named".
        targetID = ProjectID.cleaned(value("targetID"))
        key = value("key").flatMap { $0.isEmpty ? nil : String($0.prefix(80)) }
        asWord = value("as").flatMap { CaptureAs(rawValue: $0.lowercased())?.rawValue }
    }

    /// The URL that reproduces this capture, for Shortcuts and tests.
    public var captureURL: URL? {
        var components = URLComponents()
        components.scheme = Self.urlScheme
        components.host = "capture"
        var items = [URLQueryItem(name: "text", value: text), URLQueryItem(name: "target", value: target.queryValue)]
        if let url { items.append(URLQueryItem(name: "url", value: url.absoluteString)) }
        if !asTask { items.append(URLQueryItem(name: "note", value: "1")) }
        if let targetID { items.append(URLQueryItem(name: "targetID", value: targetID)) }
        if let key { items.append(URLQueryItem(name: "key", value: key)) }
        if let asWord { items.append(URLQueryItem(name: "as", value: asWord)) }
        components.queryItems = items
        return components.url
    }

    /// The markdown line body: the text plus the link when the text does not already contain it.
    public var lineText: String {
        let clean = text.replacingOccurrences(of: "\r", with: " ").replacingOccurrences(of: "\n", with: " ")
        guard let url else { return TaskParser.collapseWhitespace(clean) }
        if clean.contains(url.absoluteString) { return TaskParser.collapseWhitespace(clean) }
        if clean.isEmpty { return "[\(url.host ?? url.absoluteString)](\(url.absoluteString))" }
        return TaskParser.collapseWhitespace(clean) + " [\(url.host ?? "link")](\(url.absoluteString))"
    }
}

/// Build 341: what Seedboard says when a box that became one of this note's tasks is ticked on a board.
public struct SeedboardDone: Equatable, Sendable {
    public static let kind = "seedboardDone"
    /// The task's words exactly as Seedboard sent them (without the box).
    public var words: String
    /// The board's title, for the log only.
    public var board: String
    /// "inbox", "note", or since build 425 "project" (by `targetID` and `key`).
    public var place: String
    /// For "note": the note's place in the folder, e.g. "Projects/Summer cabin.md".
    public var path: String?
    /// Build 425, for "project": the project's id and the task's key (`SeedboardTick425.swift`).
    public var targetID: String?
    public var key: String?

    public init(words: String, board: String, place: String, path: String? = nil, targetID: String? = nil, key: String? = nil) {
        self.targetID = targetID
        self.key = key
        self.words = words
        self.board = board
        self.place = place
        self.path = path
    }
}

public extension Vault {
    /// Ticks the ONE open task with exactly these words in the Inbox, or in the named note, the way
    /// PARAGON ticks tasks itself (`Note.complete`: `@done(day)`, and the next copy of a repeating one).
    /// Found 0 times, 2 or more times, already ticked, or no such note: nothing is changed and false
    /// comes back. It never creates a task. Throws only `notDownloadedYet` (the note is still coming
    /// from iCloud), so the line waits for a later try.
    @discardableResult
    /// Build 425: `notes`: when the named note is not at its place any more, the project that
    /// was there before it was renamed or moved (`former-paths`).
    func tickSeedboardDone(_ done: SeedboardDone, at date: Date = Date(), among notes: [Note] = []) throws -> Bool {
        var note: Note
        if done.place == "inbox" {
            guard CloudFiles.exists(url(for: config.inboxFile)) else { return false }
            note = try loadNote(relativePath: config.inboxFile)
        } else {
            guard done.place != SeedboardDone.projectPlace, var path = done.path, isNotePath(path) else { return false }
            if !CloudFiles.exists(url(for: path)) {
                // "Not there" may be "not listed yet": the line waits.
                if isArriving { throw VaultError.notDownloadedYet(path) }
                guard let now = notes.projectOnce(at: path)?.relativePath, CloudFiles.exists(url(for: now)) else { return false }
                path = now
            }
            note = try loadNote(relativePath: path)
        }
        // Build 425: never into an older copy while iCloud brings a newer one (`NewerCopyWait`).
        try stopWhileNewerCopyComes(note.relativePath)
        func key(_ task: TaskItem) -> String {
            var copy = task
            copy.id = nil
            copy.indent = ""
            copy.status = .open
            copy.doneStamp = nil
            return copy.serialized
        }
        let wanted = key(TaskParser.normalized(TaskItem(title: done.words)))
        let matches = note.tasks.filter { $0.status == .open && key($0) == wanted }
        guard matches.count == 1, let task = matches.first else { return false }
        _ = note.complete(task: task, at: date)
        // Round 352: a tick from outside the app follows the same rule as a tick in it.
        note.tickParentsWhenStepsDone(afterTicking: task, at: date)
        try save(note)
        return true
    }
}

/// The group folder the app, its widgets and its share extension meet in, where captures wait.
public enum AppGroup {
    /// On the Mac the name starts with the Team ID, and that is the only spelling the sandboxed
    /// Mac app is entitled to: the unprefixed folder is closed to it (audit finding 18).
    public static func name(onMac: Bool) -> String {
        let plain = "group.com.schabbauer.amspara"
        return onMac ? "D24ENP83QQ." + plain : plain
    }
}

/// A file that share extensions and other processes append to, drained by the app.
/// One JSON object per line so concurrent appends never corrupt earlier entries.
public struct CaptureOutbox: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    private static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    public func append(_ item: CaptureItem) throws {
        try append([item])
    }

    /// Several lines in one write (build 425): all of them are there, or none.
    public func append(_ items: [CaptureItem]) throws {
        guard !items.isEmpty else { return }
        try append(raw: Data(try items.map { try Self.encoder.encode($0) }.joined(separator: [0x0A])))
    }

    /// Items waiting in the outbox, oldest first. Lines that fail to decode are skipped
    /// here (this only looks); taking them in keeps them (`drain`).
    public func peek() -> [CaptureItem] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return Self.lines(in: data).read.map(\.item).sorted { $0.createdAt < $1.createdAt }
    }

    /// Returns the waiting items and empties the outbox. The file is renamed first, so an
    /// item the share extension appends meanwhile lands in a fresh outbox and is not lost.
    /// Build 420: a line this build cannot read goes into the unread file first; when that
    /// cannot be written, nothing is returned and the taken file stays for `drain(filing:)`.
    /// **The app uses `drain(filing:)`**; this and `requeue` are left for the tests of the
    /// outbox itself (`requeue` writes a line anew, so it must not be used for a line that
    /// came from another app).
    public func drain() -> [CaptureItem] {
        let taken = folder.appendingPathComponent("capture-outbox.\(UUID().uuidString).jsonl")
        guard (try? FileManager.default.moveItem(at: fileURL, to: taken)) != nil else { return [] }
        guard let data = try? Data(contentsOf: taken) else { return [] }
        let lines = Self.lines(in: data)
        guard keepUnread(lines.unread) else { return [] }   // the taken file stays for the next run
        try? FileManager.default.removeItem(at: taken)
        return lines.read.map(\.item).sorted { $0.createdAt < $1.createdAt }
    }

    /// Puts items back, e.g. ones that could not be filed yet.
    public func requeue(_ items: [CaptureItem]) {
        for item in items { try? append(item) }
    }

    /// Build 318 (review): files every waiting item through `file`, one at a time, and **never
    /// loses one when the app is stopped half-way**. `drain()` empties the outbox before a
    /// single item is filed, so an app that was closed while filing lost every line it had
    /// taken — and, for a share with pictures, left their waiting copies to be cleared away a
    /// day later.
    ///
    /// Here the taken lines stay in their own file (`capture-outbox.<id>.jsonl`) until each is
    /// dealt with: a filed item is struck from it, an item `file` throws for goes back into the
    /// outbox and is struck then. A file like that left by a run that was stopped is picked up
    /// first by the next run. At worst the one item being filed at that moment is filed twice;
    /// none is lost.
    ///
    /// **Build 420 — a line this build cannot read is kept, never thrown away.** Until then
    /// such a line (another app's newer shape, a line cut off half-way) was dropped when the
    /// taken file was written again or removed. Now it goes into `capture-unread.jsonl` beside
    /// the outbox, byte for byte, **before** the taken file is touched; when that file cannot be
    /// written the line stays in the taken file. At every run the unread file is looked at
    /// again: a line this build can read by now (PARAGON was updated) is taken in like any other.
    /// A line that goes back into the outbox goes back **as it was written**, so fields a newer
    /// writer added (`targetID`, `key`, `as`) are still there for a newer PARAGON.
    @discardableResult
    public func drain(filing file: (CaptureItem) throws -> Void) -> (filed: Int, kept: [CaptureItem]) {
        let fm = FileManager.default
        var batches = ((try? fm.contentsOfDirectory(atPath: folder.path)) ?? [])
            .filter { Self.isTakenFile($0) }.sorted()
            .map { folder.appendingPathComponent($0) }
        // Unread lines this build can read by now: the unread file becomes a taken file, so
        // they are filed below and the rest goes back into a new unread file.
        // Build 421: such a line is marked (`fromUnread`), so the app can tell a hand-over that
        // waited weeks for an update from one made a moment ago (`CaptureItem.lateForm`).
        // The taken file carries it in its name (second review): a look that was stopped
        // half-way leaves the file behind, and the next look must still know where it came from.
        if let unread = try? Data(contentsOf: unreadURL), !Self.lines(in: unread).read.isEmpty {
            let again = folder.appendingPathComponent("\(Self.fromUnreadPrefix)\(UUID().uuidString).jsonl")
            if (try? fm.moveItem(at: unreadURL, to: again)) != nil { batches.append(again) }
        }
        let taken = folder.appendingPathComponent("capture-outbox.\(UUID().uuidString).jsonl")
        if (try? fm.moveItem(at: fileURL, to: taken)) != nil { batches.append(taken) }
        var filed = 0
        var kept: [CaptureItem] = []
        for batch in batches {
            Self.waitForWriters(of: batch)
            guard var onDisk = try? Data(contentsOf: batch) else { continue }
            let first = Self.lines(in: onDisk)
            var waiting = first.read.sorted { $0.item.createdAt < $1.item.createdAt }
            // Unread lines that could not be put into the unread file: they stay in this file.
            var unreadHere: [Data] = keepUnread(first.unread) ? [] : first.unread
            // Could neither be filed nor put back into the outbox: they stay in this file.
            var stuck: [Line] = []
            // A writer that had this file open before it was taken may still add a line to
            // it: whatever stands after the bytes last seen is read as well.
            func takeWhatWasAdded() {
                // The size first: the file is read again only when it grew.
                guard let size = (try? fm.attributesOfItem(atPath: batch.path))?[.size] as? Int, size > onDisk.count,
                      let now = try? Data(contentsOf: batch), now.count > onDisk.count, now.starts(with: onDisk) else { return }
                let added = Self.lines(in: now.dropFirst(onDisk.count))
                waiting += added.read
                if !keepUnread(added.unread) { unreadHere += added.unread }
                onDisk = now
            }
            while !waiting.isEmpty {
                let line = waiting.removeFirst()
                do {
                    var item = line.item
                    item.fromUnread = Self.cameFromUnread(batch)
                    try file(item)
                    filed += 1
                } catch {
                    kept.append(line.item)
                    // Build 421: a line that came out of the unread file goes back there, not
                    // into the outbox, so it is still known as one that waited for an update.
                    let back: URL? = Self.cameFromUnread(batch) ? unreadURL : nil
                    if (try? append(raw: line.raw, to: back)) == nil { stuck.append(line) }
                }
                takeWhatWasAdded()
                var text = Data()
                for raw in stuck.map(\.raw) + waiting.map(\.raw) + unreadHere { text.append(raw); text.append(0x0A) }
                if (try? text.write(to: batch, options: .atomic)) != nil { onDisk = text }
            }
            takeWhatWasAdded()
            if waiting.isEmpty, stuck.isEmpty, unreadHere.isEmpty { try? fm.removeItem(at: batch) }
        }
        return (filed, kept)
    }

    // MARK: Lines this build cannot read (build 420)

    /// The file beside the outbox where lines this build cannot read are kept.
    public static let unreadFileName = "capture-unread.jsonl"
    public var unreadURL: URL { folder.appendingPathComponent(Self.unreadFileName) }
    private var folder: URL { fileURL.deletingLastPathComponent() }

    /// One line of the waiting list: what it says, and the bytes it was written with.
    struct Line {
        var item: CaptureItem
        var raw: Data
    }

    /// The lines of a waiting file: those this build can read, and the others as they stand.
    /// A blank line is nothing.
    static func lines(in data: Data) -> (read: [Line], unread: [Data]) {
        var read: [Line] = []
        var unread: [Data] = []
        for piece in data.split(separator: 0x0A) {
            // A writer on another system may end its lines with CR LF.
            var raw = Data(piece)
            while let last = raw.last, last == 0x0D || last == 0x20 || last == 0x09 { raw.removeLast() }
            guard !raw.isEmpty else { continue }
            if let item = try? decoder.decode(CaptureItem.self, from: raw) {
                read.append(Line(item: item, raw: raw))
            } else if let (half, line) = gluedLine(in: raw) {
                // Build 425: another app's whole line, glued onto one that was cut off.
                unread.append(half)
                read.append(line)
            } else {
                unread.append(raw)
            }
        }
        return (read, unread)
    }

    /// A whole line at the end of a damaged one: a writer was stopped half-way, and the next
    /// app added its line without a line break. The cut-off half, and the line. Nil when what
    /// follows is not a line this build reads from its first letter to the last.
    private static func gluedLine(in raw: Data) -> (half: Data, line: Line)? {
        // A whole object is a newer app's line, not two glued together.
        guard raw.first == 0x7B, (try? JSONSerialization.jsonObject(with: raw)) == nil else { return nil }
        let bytes = [UInt8](raw)
        guard bytes.count > 3 else { return nil }
        var tries = 0
        for at in stride(from: bytes.count - 2, to: 0, by: -1) where bytes[at] == 0x7B && bytes[at + 1] == 0x22 {
            tries += 1
            guard tries <= 20 else { return nil }
            let rest = Data(bytes[at...])
            if let item = try? decoder.decode(CaptureItem.self, from: rest) {
                return (Data(bytes[..<at]), Line(item: item, raw: rest))
            }
        }
        return nil
    }

    /// Puts lines into the unread file, each only once however often it is handed in (a run
    /// that was stopped hands the same line in again). False when the file could not be written.
    @discardableResult
    func keepUnread(_ lines: [Data]) -> Bool {
        guard !lines.isEmpty else { return true }
        var there = Set<Data>()
        if FileManager.default.fileExists(atPath: unreadURL.path) {
            guard let data = try? Data(contentsOf: unreadURL) else { return false }
            there = Set(Self.lines(in: data).unread)
        }
        for line in lines where there.insert(line).inserted {
            guard (try? append(raw: line, to: unreadURL)) != nil else { return false }
        }
        return true
    }

    /// How many lines are kept because this build cannot read them (Settings › Quick capture).
    public var unreadCount: Int { unread.kept }

    /// The kept lines, and how many of them are damaged: not a whole JSON object (cut off
    /// half-way, glued together), so no later build will read them either.
    public var unread: (kept: Int, damaged: Int) {
        guard let data = try? Data(contentsOf: unreadURL) else { return (0, 0) }
        let lines = Self.lines(in: data).unread
        let damaged = lines.filter { ((try? JSONSerialization.jsonObject(with: $0)) as? [String: Any]) == nil }.count
        return (lines.count, damaged)
    }

    /// Every item id that stands anywhere in the waiting files — the outbox, the taken files
    /// and the unread file — read from the bytes, so a line this build cannot read (or one cut
    /// off half-way) still keeps the pictures that wait for it (`SharedFiles.sweep`).
    public func idsNamedInWaitingFiles() -> Set<UUID> {
        let names = ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [])
            .filter { Self.isTakenFile($0) } + [fileURL.lastPathComponent, Self.unreadFileName]
        var ids = Set<UUID>()
        for name in names {
            guard let data = try? Data(contentsOf: folder.appendingPathComponent(name)) else { continue }
            let text = String(decoding: data, as: UTF8.self)
            let ns = text as NSString
            for m in Self.idPattern.matches(in: text, range: NSRange(location: 0, length: ns.length)) {
                if let id = UUID(uuidString: ns.substring(with: m.range)) { ids.insert(id) }
            }
        }
        return ids
    }

    private static let idPattern = try! NSRegularExpression(
        pattern: "[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}")

    /// One line at the end of a waiting file, as it stands, in one write: `O_APPEND` makes it
    /// land at the end even when the app and the share extension write at the same moment.
    /// When the file ends in the middle of a line (a writer was stopped, the disk was full),
    /// a line break goes first, so this line is not glued onto that half and lost with it.
    private func append(raw line: Data, to url: URL? = nil) throws {
        let url = url ?? fileURL
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        // Build 425: PARAGON may take the file (rename it) between the opening and the writing;
        // the line then went into a file nobody read again. So the file is held for the
        // writing, and when it is not the one at this place any more, the new one is opened.
        var fd: Int32 = -1
        for _ in 0..<20 {
            fd = open(url.path, O_WRONLY | O_APPEND | O_CREAT, 0o644)
            guard fd >= 0 else { throw CocoaError(.fileWriteUnknown) }
            Self.hold(fd, LOCK_SH)
            var mine = stat(), there = stat()
            if fstat(fd, &mine) == 0, stat(url.path, &there) == 0, mine.st_ino == there.st_ino { break }
            close(fd)
            fd = -1
        }
        guard fd >= 0 else { throw CocoaError(.fileWriteUnknown) }
        let handle = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        defer { try? handle.close() }   // lets go of it too
        var bytes = Data()
        if Self.endsInsideALine(url) { bytes.append(0x0A) }
        bytes.append(line)
        bytes.append(0x0A)
        try handle.write(contentsOf: bytes)
    }

    /// Never waits long: a moment at most, then it goes on as it did before build 425.
    @discardableResult
    private static func hold(_ fd: Int32, _ kind: Int32) -> Bool {
        for _ in 0..<100 {
            if flock(fd, kind | LOCK_NB) == 0 { return true }
            usleep(500)
        }
        return false
    }

    /// After a file was taken: a writer that is in the middle of its line finishes it first.
    private static func waitForWriters(of taken: URL) {
        let fd = open(taken.path, O_RDONLY)
        guard fd >= 0 else { return }
        hold(fd, LOCK_EX)
        close(fd)
    }

    /// True when the file has bytes and the last one is not a line break.
    static func endsInsideALine(_ url: URL) -> Bool {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return false }
        defer { try? handle.close() }
        guard let end = try? handle.seekToEnd(), end > 0, (try? handle.seek(toOffset: end - 1)) != nil,
              let last = try? handle.read(upToCount: 1) else { return false }
        return last.first != 0x0A
    }

    /// `capture-outbox.<id>.jsonl`: lines a run took out of the outbox and has not finished.
    /// Build 421: the name of a taken file that was the unread file (`capture-unread.jsonl`).
    static let fromUnreadPrefix = "capture-outbox.unread-"
    static func cameFromUnread(_ batch: URL) -> Bool { batch.lastPathComponent.hasPrefix(fromUnreadPrefix) }

    static func isTakenFile(_ name: String) -> Bool {
        name.hasPrefix("capture-outbox.") && name.hasSuffix(".jsonl") && name != "capture-outbox.jsonl"
    }
}

public extension Vault {
    /// Appends a capture to its target note (falling back to the Inbox) and saves it.
    @discardableResult
    func capture(_ item: CaptureItem, today: DateOnly = .today(), filesRoot: URL? = nil) throws -> Note {
        var note: Note
        switch item.target {
        case .inbox:
            note = try inboxNote()
        case .today:
            note = try dailyNote(for: today, byItself: true)
        case .note(let path):
            // The path may come from a link another app opened: it has to be a note inside the vault.
            if isNotePath(path), CloudFiles.exists(url(for: path)) {
                // The note is there, perhaps still coming from iCloud. A capture aimed at it goes
                // into it or nowhere: `notDownloadedYet` keeps the item in the outbox for a later
                // try, where the Inbox would have filed it somewhere he did not ask (build 261 —
                // a single note is no longer waited for on the main thread).
                do {
                    note = try loadNote(relativePath: path)
                } catch {
                    if (error as? VaultError) == .notDownloadedYet(path) { throw error }
                    // Damaged, as before: the Inbox rather than losing the line.
                    note = try inboxNote()
                }
            } else {
                note = try inboxNote()
            }
        }
        // Build 425: never into an older copy while iCloud brings a newer one (`NewerCopyWait`):
        // the line stays in the waiting list, as for a note that is not here yet.
        try stopWhileNewerCopyComes(note.relativePath)
        // Build 318: a share with pictures or PDFs (`SharedFiles`).
        if let files = item.files, !files.isEmpty {
            return try fileShared(item, into: note, filesRoot: filesRoot)
        }
        // Build 421: a line with a key is never added twice, and its task carries the key as
        // its mark. A Material line that ends up here (its project was not found) is a plain
        // line with its link, never a task.
        if item.asKind == .material {
            // Not twice (second review): the same line standing in the note already is "there".
            let line = Material.line(text: item.text, url: item.url).line
            if note.lines.contains(line) { return note }
            note.appendLine(line, under: "Notes")
        } else if item.asTask {
            var task = TaskParser.normalized(TaskItem(title: item.lineText))
            if let mark = item.taskMark {
                if note.holdsTask(marked: mark) { return note }
                task.id = mark
            }
            note.append(task: task)
        } else {
            let line = "- " + item.lineText
            if item.key != nil, note.lines.contains(line) { return note }
            note.appendLine(line, under: "Notes")
        }
        try save(note)
        return note
    }

    func inboxNote() throws -> Note {
        // `CloudFiles.exists`, not `fileExists`: an Inbox that is only an iCloud stub here is
        // still the Inbox, and a fresh one beside it would leave iCloud two to choose between
        // (build 95's rule, missed here until build 261).
        if !CloudFiles.exists(url(for: config.inboxFile)) {
            try stopIfHeld()
            // Audit finding 31: "not there" may be "not listed yet"; the line waits instead.
            if isArriving { throw VaultError.notDownloadedYet(config.inboxFile) }
            try Templates.inbox.write(to: url(for: config.inboxFile), atomically: true, encoding: .utf8)
        }
        return try loadNote(relativePath: config.inboxFile)
    }
}

/// What PARAGON will make of a line typed into Quick capture.
///
/// Build 158 shows this back to him as chips under the field, so a capture says what it
/// understood before it is saved. He chose that shape from a preview of three
/// (https://claude.ai/code/artifact/8e6a6105-6865-4fcd-a86e-e25c84733e49).
///
/// **It is read with the task parser itself**, over the very line the capture will write. That
/// is the whole point: a chip that came from a second, simpler parser could say one thing while
/// the vault stored another, and a read-back that can lie is worse than none.
public struct CaptureReading: Equatable, Sendable {
    /// The words left after the markers are taken out. Tags stay in, as they do in a task.
    public var title: String
    public var dueDate: DateOnly?
    public var dueTime: TimeOfDay?
    /// 0 = none, 1 = `!`, 2 = `!!`, 3 = `!!!`.
    public var priority: Int
    public var tags: [String]

    /// True when the line is only words: nothing to show back.
    public var isPlain: Bool { dueDate == nil && priority == 0 && tags.isEmpty }

    /// Reads the line the way the note will. `- [ ] ` is prepended because that is what a
    /// captured task becomes, and `TaskParser` needs a real task line to work on.
    public init(line: String) {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let task = TaskParser.parse(line: "- [ ] " + trimmed) else {
            self.init(title: trimmed, dueDate: nil, dueTime: nil, priority: 0, tags: [])
            return
        }
        self.init(title: task.title, dueDate: task.dueDate, dueTime: task.dueTime,
                  priority: task.priority, tags: task.tags)
    }

    public init(title: String, dueDate: DateOnly?, dueTime: TimeOfDay?, priority: Int, tags: [String]) {
        self.title = title
        self.dueDate = dueDate
        self.dueTime = dueTime
        self.priority = priority
        self.tags = tags
    }

    /// Where the due date falls relative to a day, so the chip can say "Today" rather than a
    /// date he has to work out. The words themselves are the view's; the decision is here,
    /// where it can be tested.
    public enum Nearness: Equatable, Sendable { case yesterday, today, tomorrow, other }

    public func nearness(to today: DateOnly, calendar: Calendar = DateOnly.calendar) -> Nearness? {
        guard let dueDate else { return nil }
        if dueDate == today { return .today }
        if dueDate == today.adding(days: 1, calendar: calendar) { return .tomorrow }
        if dueDate == today.adding(days: -1, calendar: calendar) { return .yesterday }
        return .other
    }

    /// `!`, `!!` or `!!!`, or nil when the line asked for none.
    public var priorityMarks: String? {
        guard priority > 0 else { return nil }
        return String(repeating: "!", count: min(priority, 3))
    }
}

public extension CaptureReading {
    /// The same line carrying exactly these tags: every `#tag` taken out, the chosen ones put
    /// back at the end.
    ///
    /// **A capture's tags live in the words, as `#tag`** — a capture becomes a task line, and
    /// `#tag` is the only place a task can carry one. A note's `tags:` line is a different
    /// thing in a different place. That is why the two looked like two features and why the
    /// capture screen was left without a tag list in build 187; they are one thing to him.
    ///
    /// It strips with `TaskParser`'s own pattern, so what is taken out is exactly what the
    /// parser would have read: `#travelling` is not `#travel`, and a `#` glued to a word is
    /// not a tag (build 145's rule).
    static func line(_ line: String, settingTags tags: [String]) -> String {
        let ns = line as NSString
        var rest = TaskParser.tagRegex.stringByReplacingMatches(
            in: line, options: [], range: NSRange(location: 0, length: ns.length), withTemplate: "")
        while rest.contains("  ") { rest = rest.replacingOccurrences(of: "  ", with: " ") }
        rest = rest.trimmingCharacters(in: .whitespaces)
        let wanted = TagName.cleaned(tags)
        guard !wanted.isEmpty else { return rest }
        let suffix = wanted.map { "#\($0)" }.joined(separator: " ")
        return rest.isEmpty ? suffix : rest + " " + suffix
    }
}

public extension CaptureReading {
    /// The line with a due date of `day` added, **unless it already names a date** (build 235,
    /// the **+** on **Start the day**).
    ///
    /// Something typed in the morning is meant for today, so the screen dates it — which is also
    /// what puts it into the list under **Due today** where it can be picked. A date he typed
    /// himself (`>2026-10-02`) wins and is left alone. Read with the task parser, like
    /// everything else here, so "already has a date" means what the note will mean by it.
    static func line(_ line: String, datedIfUndated day: DateOnly) -> String {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, CaptureReading(line: trimmed).dueDate == nil else { return trimmed }
        return trimmed + " >" + day.description
    }
}

public extension CaptureReading {
    /// The line with its date set to `day`, and `time` when one is given (round 8, build 315,
    /// the date window in Quick capture). **A date already written is replaced, never joined
    /// by a second one**: the window opened on that date, so **Set** is a change of it. The
    /// marker is the task line's own: `>2026-11-14` or `>2026-11-14T14:00`.
    static func line(_ line: String, dated day: DateOnly, at time: TimeOfDay?) -> String {
        let marker = ">" + day.description + (time.map { "T" + $0.description } ?? "")
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        let old = #"(^|\s)>\d{4}-\d{2}-\d{2}(T\d{1,2}:\d{2})?(?=\s|$)"#
        if let found = trimmed.range(of: old, options: .regularExpression) {
            let lead = trimmed[found].hasPrefix(">") ? "" : String(trimmed[found].prefix(1))
            return trimmed.replacingCharacters(in: found, with: lead + marker)
        }
        return trimmed.isEmpty ? marker : trimmed + " " + marker
    }
}

public extension CaptureItem {
    /// This capture read back, exactly as the note will read it.
    var reading: CaptureReading { CaptureReading(line: lineText) }
}
