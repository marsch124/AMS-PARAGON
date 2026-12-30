import Foundation

/// A note that was deleted and can still be put back. It lives as a file in the vault's
/// hidden `Deleted` folder, carrying `deleted:` and `deleted-from:` in its frontmatter,
/// where nothing scans it and nothing syncs it.
public struct DeletedNote: Identifiable, Equatable, Sendable {
    /// The file's name inside the Deleted folder, which is also its identity.
    public let fileName: String
    public let title: String
    public let kind: ParaKind
    /// Where it was when it was deleted, so "Put back" knows where back is.
    public let originalPath: String
    public let deletedAt: Date

    public var id: String { fileName }

    public init(fileName: String, title: String, kind: ParaKind, originalPath: String, deletedAt: Date) {
        self.fileName = fileName
        self.title = title
        self.kind = kind
        self.originalPath = originalPath
        self.deletedAt = deletedAt
    }
}

public extension Vault {
    var deletedFolderURL: URL { stateFolderURL.appendingPathComponent("Deleted", isDirectory: true) }

    static var deletedStampFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }

    /// Build 330 (the advisors' speed finding): the names in Deleted, in order. A file there is
    /// written once and never changed, so the same names mean the same list — the app reads
    /// the files again only when this differs from last time, not at every re-read of the notes.
    ///
    /// Build 414: each name with its file's date, and without the files whose contents are
    /// not on this device — exactly the ones `deletedNotes()` reads. So a file that arrives,
    /// or whose words arrive after its name, is read; and a file that is not here does not
    /// make the app read the whole folder again at every look.
    func deletedFileNames() -> [String] {
        ((try? FileManager.default.contentsOfDirectory(atPath: deletedFolderURL.path)) ?? [])
            .filter { $0.hasSuffix(".md") }.sorted()
            .compactMap { name -> String? in
                // One question per file: this runs with every re-read of the notes.
                let values = try? deletedFolderURL.appendingPathComponent(name).resourceValues(
                    forKeys: [.contentModificationDateKey, .isUbiquitousItemKey, .ubiquitousItemDownloadingStatusKey])
                guard CloudFiles.presence(isUbiquitous: values?.isUbiquitousItem,
                                          status: values?.ubiquitousItemDownloadingStatus) != .away else { return nil }
                return "\(name)\t\(values?.contentModificationDate?.timeIntervalSince1970 ?? 0)"
            }
    }

    /// Build 414: the moment a file went into Deleted, read from its own name
    /// ("2026-12-25 1731 Title.md"). The name is given once and never changes, so this holds
    /// even for a file whose `deleted:` line is missing — the app was stopped before it was
    /// written, or the file's name reached this device before its words. Without it such a
    /// note counted from the day it was last *edited* and could be cleared out years early.
    static func deletedStamp(inFileName name: String) -> Date? {
        guard name.count >= 15 else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HHmm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.date(from: String(name.prefix(15)))
    }

    /// Build 425: the ids of the projects in Deleted, of the files whose words are here.
    /// Reads every file there: keep the answer until `deletedFileNames()` changes.
    func deletedProjectIDs() -> Set<String> {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: deletedFolderURL.path)) ?? []
        return Set(names.filter { $0.hasSuffix(".md") }.compactMap { name -> String? in
            let file = deletedFolderURL.appendingPathComponent(name)
            guard !Vault.contentsNotHere(file), let data = try? Data(contentsOf: file), let (text, _) = Vault.decode(data) else { return nil }
            let front = Frontmatter.parse(text).frontmatter
            guard front.string("type") == ParaKind.project.frontmatterType else { return nil }
            return Note(relativePath: front.string("deleted-from") ?? "", kind: .project, text: text).ownProjectID
        })
    }

    /// Deleted notes, most recently deleted first.
    func deletedNotes() -> [DeletedNote] {
        let formatter = Vault.deletedStampFormatter
        let names = (try? FileManager.default.contentsOfDirectory(atPath: deletedFolderURL.path)) ?? []
        return names.filter { $0.hasSuffix(".md") }.compactMap { name -> DeletedNote? in
            let fileURL = deletedFolderURL.appendingPathComponent(name)
            // Build 414: never waits for iCloud. A deleted note this device once held and
            // iCloud has taken off it again is asked for and listed when it is back (the app
            // reads the folder again while the count differs).
            if CloudFiles.presence(of: fileURL) == .away {
                CloudFiles.startDownload(fileURL)
                return nil
            }
            guard let data = try? Data(contentsOf: fileURL), let (text, guessed) = Vault.decode(data) else { return nil }
            if guessed {
                // Moved here as it is, so where it came from stands beside it (`MovedAsItIs`).
                let slip = movedAsItIs(name)
                return DeletedNote(fileName: name,
                                   title: slip.map { (($0.from as NSString).lastPathComponent as NSString).deletingPathExtension }
                                       ?? String(name.dropFirst(16).dropLast(3)),
                                   kind: slip.flatMap { self.kind(forRelativePath: $0.from) } ?? .resource,
                                   originalPath: slip?.from ?? "",
                                   deletedAt: slip?.at ?? Vault.deletedStamp(inFileName: name) ?? Date())
            }
            // Build 330: a note in Deleted whose `deleted:` line cannot be read (edited by hand,
            // or cut short) used to count as deleted "long ago" and went at the next clear-out.
            // It now counts from the day its file was last written, so it gets its 30 days too.
            let written = (try? fileURL.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
            let front = Frontmatter.parse(text).frontmatter
            let path = front.string("deleted-from") ?? ""
            let kind = front.string("type").flatMap(ParaKind.init(rawValue:)) ?? .resource
            return DeletedNote(fileName: name,
                               title: front.string("title") ?? String(name.dropLast(3)),
                               kind: kind,
                               originalPath: path,
                               deletedAt: front.string("deleted").flatMap { formatter.date(from: $0) }
                                   ?? Vault.deletedStamp(inFileName: name) ?? written ?? Date())
        }
        .sorted { $0.deletedAt > $1.deletedAt }
    }

    /// Moves a note into the Deleted folder. The file keeps its text; two keys are added so
    /// it knows when it went and where it came from.
    ///
    /// A note that is only shown (its letters had to be guessed) is moved as the file it is;
    /// the two facts go into a small file beside it.
    func moveToDeleted(_ note: Note, at date: Date = Date()) throws {
        // Build 330: never the older copy into Deleted while a newer one is removed.
        try stopIfNewerOnDisk(note)
        let manager = FileManager.default
        try manager.createDirectory(at: deletedFolderURL, withIntermediateDirectories: true)
        var deleted = note
        deleted.frontmatter.set("deleted", Vault.deletedStampFormatter.string(from: date))
        deleted.frontmatter.set("deleted-from", note.relativePath)

        let stamp = Vault.sanitizeFileName(Vault.deletedStampFormatter.string(from: date).replacingOccurrences(of: ":", with: ""))
        var name = "\(stamp) \(note.fileName).md"
        var attempt = 2
        while CloudFiles.exists(deletedFolderURL.appendingPathComponent(name)) {
            name = "\(stamp) \(note.fileName) \(attempt).md"
            attempt += 1
        }
        // Build 414: one file all the way — the note itself goes into Deleted, by a move.
        // Until then a new file was written there and the note's own removed, which iCloud
        // sees as a delete: a change made to the note on another device while it was offline
        // brought it back.
        //
        // **The two lines are written first, where the note is, and then it is moved** (the
        // review of 414): a file in Deleted without its `deleted:` line must never exist.
        // Stopped between the two steps, the note is still in its place, whole, carrying two
        // lines that mean nothing there. When the move fails the note gets its own words back.
        let from = url(for: note.relativePath)
        let to = deletedFolderURL.appendingPathComponent(name)
        // Renamed or removed a moment ago (another device, or a rename that finished while
        // the question was up): writing here would make a second note out of the old words.
        guard manager.fileExists(atPath: from.path) else { throw VaultError.noteNotFound(note.relativePath) }
        if note.isOnlyForReading {
            let slip = slipURL(for: name)
            try JSONEncoder().encode(MovedAsItIs(from: note.relativePath, at: date)).write(to: slip, options: .atomic)
            do {
                try manager.moveItem(at: from, to: to)
            } catch {
                try? manager.removeItem(at: slip)
                throw error
            }
            return
        }
        try deleted.fileText.write(to: from, atomically: true, encoding: .utf8)
        do {
            try manager.moveItem(at: from, to: to)
        } catch {
            try? note.fileText.write(to: from, atomically: true, encoding: .utf8)
            throw error
        }
    }

    /// What stands beside a note in Deleted that was moved there as it is.
    private struct MovedAsItIs: Codable {
        var from: String
        var at: Date
    }

    private func slipURL(for fileName: String) -> URL { deletedFolderURL.appendingPathComponent("\(fileName).json") }

    private func movedAsItIs(_ fileName: String) -> MovedAsItIs? {
        readStateFile(slipURL(for: fileName), as: MovedAsItIs.self).shown
    }

    /// Puts a deleted note back where it was, or beside it when that name is taken again.
    @discardableResult
    func restore(_ deleted: DeletedNote, at moment: Date = Date()) throws -> Note {
        try stopIfHeld()
        let source = deletedFolderURL.appendingPathComponent(deleted.fileName)
        // Build 414: never waits for iCloud here (this runs on the main thread).
        if Vault.contentsNotHere(source) {
            CloudFiles.startDownload(source)
            throw VaultError.notDownloadedYet("\u{201C}\(deleted.title)\u{201D}")
        }
        let data = try Data(contentsOf: source)
        guard let (text, guessed) = Vault.decode(data) else {
            throw VaultError.unreadable("\u{201C}\(deleted.title)\u{201D}")
        }
        var note = Note(relativePath: deleted.originalPath, kind: deleted.kind, text: text)
        note.hasByteOrderMark = Vault.startsWithByteOrderMark(data)
        note.frontmatter.remove("deleted")
        note.frontmatter.remove("deleted-from")
        // Build 425: the reminders of these tasks may have gone with it.
        note = note.saysPutBack(note.openTasks.compactMap(\.id), at: moment)

        var target = deleted.originalPath
        if target.isEmpty {
            let folder = config.folder(for: deleted.kind) ?? config.resourcesFolder
            target = "\(folder)/\(Vault.sanitizeFileName(deleted.title)).md"
        }
        // Build 414: `CloudFiles.exists`, as everywhere else — a note of that name still on
        // its way from iCloud is there too, and writing into its place made the two collide.
        if CloudFiles.exists(url(for: target)) {
            let base = String(target.dropLast(3))
            var candidate = "\(base) (restored).md"
            var attempt = 2
            while CloudFiles.exists(url(for: candidate)) {
                candidate = "\(base) (restored \(attempt)).md"
                attempt += 1
            }
            target = candidate
        }
        note.relativePath = target
        note.modifiedAt = nil
        // Build 414: moved back and then written, so it is one file all the way; when the
        // write fails it goes back into Deleted.
        let destination = url(for: target)
        try FileManager.default.createDirectory(at: destination.deletingLastPathComponent(), withIntermediateDirectories: true)
        try FileManager.default.moveItem(at: source, to: destination)
        if guessed {
            try? FileManager.default.removeItem(at: slipURL(for: deleted.fileName))
            return try loadNote(relativePath: target)
        }
        do {
            return try save(note, force: true)
        } catch {
            try? FileManager.default.moveItem(at: destination, to: source)
            throw error
        }
    }

    /// Removes one deleted note for good.
    func purge(_ deleted: DeletedNote) throws {
        try stopIfHeld()
        try FileManager.default.removeItem(at: deletedFolderURL.appendingPathComponent(deleted.fileName))
        try? FileManager.default.removeItem(at: slipURL(for: deleted.fileName))
        // Build 426: its earlier texts on this device too, unless a new note stands there now.
        if !CloudFiles.exists(url(for: deleted.originalPath)) { NoteWriteLog.log(for: rootURL)?.forgetTexts(of: deleted.originalPath) }
    }

    /// Removes exactly these for good and hands back the ones that are still there. One that
    /// was gone already (another device removed it) is no failure.
    func purge(_ list: [DeletedNote]) -> [DeletedNote] {
        list.filter { deleted in
            do {
                try purge(deleted)
                return false
            } catch {
                return CloudFiles.exists(deletedFolderURL.appendingPathComponent(deleted.fileName))
            }
        }
    }

    /// Clears out everything deleted longer ago than this, so the folder does not grow forever.
    func purgeDeleted(olderThan days: Int, now: Date = Date()) {
        let cutoff = now.addingTimeInterval(-Double(days) * 86_400)
        for deleted in deletedNotes() where deleted.deletedAt < cutoff {
            try? purge(deleted)
        }
    }
}
