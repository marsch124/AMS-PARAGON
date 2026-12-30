import Foundation

/// **A version of a note that iCloud has put aside** (review round 2, hardening-09).
///
/// When the same note is changed on two devices before either has heard from the other, iCloud
/// keeps one as the file and parks the other out of sight. Nothing in the app ever asked for the
/// parked one, so what was typed on the losing device was simply gone from view. Now, after each
/// re-read, the notes that changed are asked about, and every parked version is written beside
/// its note as "<name> (conflict yyyy-MM-dd HHmm).md" — the same copy the editor makes for its
/// own conflicts — and only then taken off iCloud's list.
public struct ParkedVersion: Equatable, Sendable {
    public var text: String
    /// When that version was written, which is what the copy is named after.
    public var modifiedAt: Date?
    /// The device it was written on, as iCloud names it.
    public var device: String?
    /// The file itself, when its letters had to be guessed: it is kept byte for byte.
    public var bytes: Data?

    public init(text: String, modifiedAt: Date? = nil, device: String? = nil, bytes: Data? = nil) {
        self.bytes = bytes
        self.text = text
        self.modifiedAt = modifiedAt
        self.device = device
    }
}

/// What one look for parked versions did.
public struct ParkedVersionsFound: Equatable, Sendable {
    public struct Kept: Equatable, Sendable {
        /// The note the version belongs to, and what it is called.
        public var note: String
        public var noteTitle: String
        /// The copy written beside it.
        public var copy: String
        public var copyTitle: String
    }
    public var kept: [Kept] = []
    /// Notes with a parked version that could not be read yet. They are asked about again.
    public var notYet: [String] = []
    /// Build 426: notes that hold both versions now, by path and title. No copy was made.
    public struct Joined: Equatable, Sendable {
        public var note: String
        public var title: String
    }
    public var joined: [Joined] = []
    /// Build 426: a parked version whose records may still come (`NoteWriteLog.longestWait`).
    public var waiting: [String] = []
    /// The small shared lists the other version was put into (audit finding 47), by file name.
    public var listsJoined: [String] = []
    /// True when the settings had a second, different version; it is kept in a file of its own.
    public var settingsKept = false

    public init() {}

    /// Build 426: said for a short moment; nothing has to be done. `folder`: as in `message`.
    public func joinedMessage(hiding folder: String?) -> String? {
        let open = joined.filter { one in folder.map { !one.note.hasPrefix($0 + "/") } ?? true }
        guard let first = open.first else { return nil }
        if open.count == 1 { return "\u{201C}\(first.title)\u{201D} was changed on two devices. Both changes are in it." }
        return "\(open.count) notes were changed on two devices. Both changes are in them."
    }

    /// What the app tells him, in the editor's own words for a conflict. Nil when nothing was kept.
    public var message: String? { message(hiding: nil) }

    /// The same, without the title of a note in `folder`: the Work folder while Work is hidden.
    public func message(hiding folder: String?) -> String? {
        let settings = settingsKept
            ? "The settings of this notes folder were changed on two devices at the same time. One version is in use, so please look at them once; the other is kept in the folder." : nil
        guard let notes = messageForNotes(hiding: folder) else { return settings }
        return settings.map { "\(notes)\n\n\($0)" } ?? notes
    }

    private func messageForNotes(hiding folder: String?) -> String? {
        guard let first = kept.first else { return nil }
        let notes = Set(kept.map(\.note))
        if notes.count == 1, let folder, first.note.hasPrefix(folder + "/") {
            return "A note was changed on two devices at the same time. "
                + (kept.count == 1 ? "The other version is saved next to it." : "The \(kept.count) other versions are saved next to it.")
        }
        if kept.count == 1 {
            return "\"\(first.noteTitle)\" was changed on two devices at the same time. "
                + "The other version is saved as \"\(first.copyTitle)\" next to it."
        }
        if notes.count == 1 {
            return "\"\(first.noteTitle)\" was changed on several devices at the same time. "
                + "The \(kept.count) other versions are saved next to it, with \"(conflict …)\" in their names."
        }
        return "\(notes.count) notes were changed on two devices at the same time. "
            + "The other versions are saved next to them, with \"(conflict …)\" in their names."
    }
}

public extension Vault {
    /// Writes each parked version beside its note as a conflict copy and returns the copies.
    ///
    /// The rules, apart from iCloud so they can be tested:
    /// - a version that says exactly what the note says is not a second version: no copy;
    /// - nor is one that says what an earlier one in the same batch said;
    /// - a copy is named after the time its version was written, and **never written over
    ///   another copy**: a name already taken by different words gets " 2", " 3" …;
    /// - a name already taken by the very same words is that copy, kept on an earlier try that
    ///   was cut short before iCloud's list was cleared. It is counted, not written twice.
    @discardableResult
    func keepParkedCopies(of relativePath: String, versions: [ParkedVersion], now: Date = Date()) throws -> [Note] {
        let note = try loadNote(relativePath: relativePath)
        var seen: [String] = [note.text]
        var copies: [Note] = []
        var seenBytes: [Data] = []
        for version in versions {
            if let bytes = version.bytes {
                guard !seenBytes.contains(bytes) else { continue }
                seenBytes.append(bytes)
                if let copy = try keepAsItIs(bytes, besides: relativePath, at: version.modifiedAt ?? now) { copies.append(copy) }
                continue
            }
            var other = note
            other.isOnlyForReading = false  // this version can be written, whatever the note is
            other.text = version.text
            guard !seen.contains(other.text) else { continue }
            seen.append(other.text)
            let date = version.modifiedAt ?? now
            var number = 1
            while true {
                let path = Self.conflictCopyPath(for: relativePath, at: date, number: number)
                if !CloudFiles.exists(url(for: path)) {
                    var copy = other
                    copy.relativePath = path
                    copy.modifiedAt = nil
                    copies.append(try save(copy, force: true))
                    break
                }
                if let there = try? loadNote(relativePath: path), there.text == other.text {
                    copies.append(there)
                    break
                }
                number += 1
            }
        }
        return copies
    }

    /// A version whose letters cannot be told for sure, written as the very file it is. Nil when
    /// the note is that file already.
    private func keepAsItIs(_ bytes: Data, besides relativePath: String, at date: Date) throws -> Note? {
        if let own = try? CloudFiles.read(url(for: relativePath), waitingUpTo: 0), own == bytes { return nil }
        var number = 1
        while true {
            let path = Self.conflictCopyPath(for: relativePath, at: date, number: number)
            if !CloudFiles.exists(url(for: path)) {
                try writeFile(bytes, at: path)
                return try loadNote(relativePath: path)
            }
            if let there = try? CloudFiles.read(url(for: path), waitingUpTo: 0), there == bytes { return try loadNote(relativePath: path) }
            number += 1
        }
    }

    /// The name `saveConflictCopy` gives, with a number after the time from the second one on.
    static func conflictCopyPath(for relativePath: String, at date: Date, number: Int = 1) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HHmm"
        let base = relativePath.hasSuffix(".md") ? String(relativePath.dropLast(3)) : relativePath
        let suffix = number > 1 ? " \(number)" : ""
        return "\(base) (conflict \(formatter.string(from: date))\(suffix)).md"
    }

    /// Asks iCloud whether it has parked versions of these notes, keeps each as a conflict copy,
    /// and only then marks it settled and removes it from iCloud's list.
    ///
    /// **Blocks the calling thread** — a parked version may have to be fetched first — so the app
    /// calls it on a background thread, on a `Vault` of its own. A version that cannot be read is
    /// left exactly as it was and its note is named in `notYet`.
    ///
    /// Build 426: a version that can be put into the note for certain is (`join`), without a copy.
    /// `mayWait` false: every version is settled now, for a folder about to be moved.
    func settleParkedVersions(of relativePaths: [String], mayWait: Bool = true) -> ParkedVersionsFound {
        var found = ParkedVersionsFound()
        for path in relativePaths {
            // A restore is writing the notes: which version is "the other one" is asked after it.
            if isHeldForRestore {
                found.notYet.append(path)
                continue
            }
            let fileURL = url(for: path)
            if isSharedStateFile(path) {
                settleParkedList(path, into: &found)
                continue
            }
            guard FileManager.default.fileExists(atPath: fileURL.path),
                  let parked = NSFileVersion.unresolvedConflictVersionsOfItem(at: fileURL), !parked.isEmpty else { continue }
            // The note itself has to be here and current: a copy is "the other version", and
            // which one is the other is only known once the winning one has arrived.
            guard CloudFiles.presence(of: fileURL) == .here, let note = try? loadNote(relativePath: path) else {
                found.notYet.append(path)
                continue
            }
            var readable: [(NSFileVersion, ParkedVersion)] = []
            var isJoined = false, waits = false, unread = false
            for version in parked {
                guard let data = try? CloudFiles.read(version.url, waitingUpTo: CloudFiles.longestWait),
                      let (text, guessed) = Self.decode(data) else { unread = true; continue }
                switch guessed ? .copy : join(parked: data, writtenAt: version.modificationDate, into: path, mayWait: mayWait) {
                case .joined, .nothingNew:
                    isJoined = isJoined || (try? loadNote(relativePath: path))?.text != note.text
                    // Only now, with everything it says in the note.
                    version.isResolved = true
                    try? version.remove()
                    continue
                case .wait:
                    waits = true
                    continue
                case .copy: break
                }
                readable.append((version, ParkedVersion(text: text, modifiedAt: version.modificationDate,
                                                        device: version.localizedNameOfSavingComputer,
                                                        bytes: guessed ? data : nil)))
            }
            if isJoined { found.joined.append(.init(note: path, title: note.displayTitle)) }
            if waits { found.waiting.append(path) }
            if unread { found.notYet.append(path) }
            guard !readable.isEmpty else { continue }
            guard
                  let copies = try? keepParkedCopies(of: path, versions: readable.map(\.1)) else {
                if !found.notYet.contains(path) { found.notYet.append(path) }
                continue
            }
            for copy in copies {
                found.kept.append(.init(note: path, noteTitle: note.displayTitle,
                                        copy: copy.relativePath, copyTitle: copy.fileName))
            }
            // Only now, with every readable version safely in a file of its own.
            for (version, _) in readable {
                version.isResolved = true
                try? version.remove()
            }
        }
        return found
    }
}

// MARK: Beyond the ordinary notes (audit finding 47)

public extension Vault {
    /// What the ten-minute look asks about besides the notes: work notes, templates, the
    /// settings and the small shared lists. Until audit finding 47 a second version of one of
    /// these stayed out of sight for good. Names only; no file is opened.
    func pathsBesidesNotes() -> [String] {
        let work = ((try? FileManager.default.contentsOfDirectory(atPath: workURL.path)) ?? [])
            .filter { !$0.hasPrefix(".") && $0.lowercased().hasSuffix(".md") }
            .map { "\(config.workFolder)/\($0)" }
        let templates = templateNames().filter { !$0.hasPrefix(".") }.map { "\(config.templatesFolder)/\($0).md" }
        return work.sorted() + templates + sharedStateFiles.map { "\(Vault.stateFolderName)/\($0.lastPathComponent)" }
    }

    private func isSharedStateFile(_ path: String) -> Bool {
        path.hasPrefix(Vault.stateFolderName + "/")
            && sharedStateFiles.contains { $0.lastPathComponent == (path as NSString).lastPathComponent }
    }

    private func settleParkedList(_ path: String, into found: inout ParkedVersionsFound) {
        let fileURL = url(for: path)
        guard FileManager.default.fileExists(atPath: fileURL.path),
              let parked = NSFileVersion.unresolvedConflictVersionsOfItem(at: fileURL), !parked.isEmpty else { return }
        guard CloudFiles.presence(of: fileURL) == .here else {
            found.notYet.append(path)
            return
        }
        for version in parked {
            // Only a version that is safely in the file, or in one of its own, is let go.
            guard let data = try? CloudFiles.read(version.url, waitingUpTo: CloudFiles.longestWait),
                  let outcome = try? takeInOtherVersion(data, of: fileURL.lastPathComponent,
                                                        at: version.modificationDate ?? Date()) else {
                if !found.notYet.contains(path) { found.notYet.append(path) }
                continue
            }
            switch outcome {
            case .nothingNew: break
            case .joined: found.listsJoined.append(fileURL.lastPathComponent)
            case .keptBeside: found.settingsKept = true
            }
            version.isResolved = true
            try? version.remove()
        }
    }
}

enum OtherVersionOutcome: Equatable { case nothingNew, joined, keptBeside }

extension Vault {
    /// Another device's version of one small shared file. A list gets what only the other
    /// version had: a row he removed on one device may come back, a row is never lost. The
    /// settings cannot be put together, so a different version is kept in a file beside them.
    /// The same goes for a version that cannot be read as what it should be.
    func takeInOtherVersion(_ data: Data, of name: String, at date: Date) throws -> OtherVersionOutcome {
        try stopIfHeld()
        let decoder = JSONDecoder()
        switch name {
        case "searches.json":
            guard let theirs = try? decoder.decode([SavedSearch].self, from: data) else { break }
            let before = try savedSearchesForChange()
            let after = SavedSearch.joined(before, with: theirs)
            guard after != before else { return .nothingNew }
            try save(searches: after)
            return .joined
        case "tags.json":
            guard let theirs = try? decoder.decode([String].self, from: data) else { break }
            let before = Set(knownTags().map { $0.lowercased() })
            let fresh = theirs.filter { !before.contains($0.lowercased()) }
            for tag in fresh { try rememberTag(tag) }
            return fresh.isEmpty ? .nothingNew : .joined
        case "first.json":
            guard let theirs = try? decoder.decode(FirstPicks.self, from: data) else { break }
            let before = try firstPicksForChange()
            var after = before
            for (day, picks) in theirs.byDay {
                let here = after.byDay[day] ?? []
                let all = here + picks.filter { !here.contains($0) }
                if !all.isEmpty { after.byDay[day] = all }
            }
            guard after != before else { return .nothingNew }
            try saveFirstPicks(after)
            return .joined
        default:
            if let theirs = try? decoder.decode(VaultConfig.self, from: data), theirs == configOnDisk() { return .nothingNew }
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HHmmss"
        let base = (name as NSString).deletingPathExtension
        let aside = stateFolderURL.appendingPathComponent("\(base) (other version \(formatter.string(from: date))).json")
        try data.write(to: aside, options: .atomic)
        return name == configURL.lastPathComponent ? .keptBeside : .nothingNew
    }
}

extension SavedSearch {
    /// `here`, and after it what only `there` has. One name with two different searches gets
    /// both, the second as "Name 2".
    static func joined(_ here: [SavedSearch], with there: [SavedSearch]) -> [SavedSearch] {
        var all = here
        for other in there {
            let same = all.filter { $0.id == other.id || sameName($0.name, other.name) }
            if same.contains(where: { $0.query == other.query }) { continue }
            var name = other.name
            var number = 2
            while all.contains(where: { sameName($0.name, name) }) {
                name = "\(other.name) \(number)"
                number += 1
            }
            let id = all.contains { $0.id == other.id } ? UUID().uuidString : other.id
            if all.contains(where: { $0.name.hasPrefix(other.name) && $0.query == other.query }) { continue }
            all.append(SavedSearch(id: id, name: name, query: other.query))
        }
        return all
    }
}
