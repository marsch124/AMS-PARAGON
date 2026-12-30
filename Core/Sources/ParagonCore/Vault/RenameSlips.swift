import Foundation

/// Build 425 (reliability check, VAULT-7): **a rename that was cut off is finished at the next
/// start.**
///
/// A rename gives the note its new name first and then rewrites, one by one, the notes that
/// link to it. With PARAGON closed in between, the notes not yet rewritten kept `[[Old name]]`,
/// which pointed nowhere, and nothing remembered it. Now a small slip is written before the
/// rename and taken away after the last link; a slip found at a start is finished.
public struct RenameSlip: Codable, Equatable, Sendable {
    public var oldTitle: String
    public var newTitle: String
    /// Where the note was before the rename.
    public var oldPath: String
    public var at: Date
    /// Where the note goes, so a stop between the file's move and the write of its new title
    /// is seen (second review). Nil when it could not be worked out.
    public var newPath: String?
    /// The project's id, to find it again when it was renamed once more elsewhere.
    public var projectID: String?

    public init(oldTitle: String, newTitle: String, oldPath: String, at: Date,
                newPath: String? = nil, projectID: String? = nil) {
        self.oldTitle = oldTitle
        self.newTitle = newTitle
        self.oldPath = oldPath
        self.at = at
        self.newPath = newPath
        self.projectID = projectID
    }

    /// A slip older than this is let go: the notes have moved on.
    public static let keptFor: TimeInterval = 7 * 86_400

    public enum Standing: Equatable, Sendable {
        /// The note still has its old name: the rename never happened. Nothing to do.
        case neverHappened
        /// The note has this name now: the links that still say the old one are to be rewritten.
        case finish(to: String)
        /// Not clear (too old, a note goes by the old name again, the note is not found): the
        /// slip is let go and no link is touched.
        case letGo
    }

    /// What to do with the slip, going by the titles the notes have now. `presentTitle`: what
    /// the project with the slip's id is called now, when it is found — it may have been
    /// renamed once more on another device.
    public func standing(titles: [String], oldPathIsThere: Bool, presentTitle: String? = nil, now: Date) -> Standing {
        func has(_ title: String) -> Bool { titles.contains { $0.caseInsensitiveCompare(title) == .orderedSame } }
        if now.timeIntervalSince(at) > Self.keptFor { return .letGo }
        if has(oldTitle) { return oldPathIsThere && !has(newTitle) ? .neverHappened : .letGo }
        if has(newTitle) { return .finish(to: newTitle) }
        if let presentTitle, !presentTitle.isEmpty, presentTitle.caseInsensitiveCompare(oldTitle) != .orderedSame {
            return .finish(to: presentTitle)
        }
        return .letGo
    }
}

/// What became of one slip at a start.
public struct RenameFinished: Equatable, Sendable {
    public var slip: RenameSlip
    /// The title the links say now.
    public var title: String
    public var rewritten = 0
    public var failed: [String] = []
    /// Nothing was touched, because it was not clear any more what the note is called.
    public var letGo = false
    /// The note's own title was written (the stop came between the file's move and that write).
    public var titlePutRight = false
}

/// The slips of renames under way, on this device only: one small file, written whole.
/// A file that is missing or cannot be read holds no slip.
public struct RenameSlips: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) { self.fileURL = fileURL }

    public func all() -> [RenameSlip] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return (try? JSONDecoder().decode([RenameSlip].self, from: data)) ?? []
    }

    public func add(_ slip: RenameSlip) {
        write(all().filter { $0.oldPath != slip.oldPath } + [slip])
    }

    public func remove(_ slip: RenameSlip) {
        write(all().filter { $0 != slip })
    }

    private func write(_ slips: [RenameSlip]) {
        guard !slips.isEmpty else {
            try? FileManager.default.removeItem(at: fileURL)
            return
        }
        try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? JSONEncoder().encode(slips).write(to: fileURL, options: .atomic)
    }
}

public extension Vault {
    /// `rename(_:to:updating:)` with a slip kept while it runs. A slip that cannot be written
    /// never stops the rename.
    func rename(_ note: Note, to newTitle: String, updating others: [Note], slips: RenameSlips?,
                now: Date = Date()) throws -> NoteRenameResult {
        let clean = Frontmatter.oneLine(newTitle.trimmingCharacters(in: .whitespacesAndNewlines))
        let folder = (note.relativePath as NSString).deletingLastPathComponent
        let name = try? freeFileName(forTitle: clean, inFolder: folder, replacing: note.relativePath)
        let slip = RenameSlip(oldTitle: note.displayTitle, newTitle: clean, oldPath: note.relativePath, at: now,
                              newPath: name.map { folder.isEmpty ? "\($0).md" : "\(folder)/\($0).md" },
                              projectID: note.ownProjectID)
        slips?.add(slip)
        do {
            let result = try rename(note, to: newTitle, updating: others)
            slips?.remove(slip)
            return result
        } catch {
            slips?.remove(slip)
            throw error
        }
    }

    /// Finishes the renames a closed app left half-way.
    /// - Stopped between the file's move and the write of its title: the note at the new place
    ///   still carries the old title. Its title and heading are written first.
    /// - Then the notes among `notes` that still name the old title are rewritten.
    /// - A rename that never happened is taken away without touching a note. One that is not
    ///   clear any more comes back with `letGo`, so it can be said.
    func finishRenames(_ slips: RenameSlips, notes: [Note], now: Date = Date()) -> [RenameFinished] {
        var done: [RenameFinished] = []
        // No notes read yet says nothing about a rename: the slips wait for a full list.
        guard !notes.isEmpty else { return done }
        var notes = notes
        for slip in slips.all() {
            let oldThere = CloudFiles.exists(url(for: slip.oldPath))
            var repaired = false
            if !oldThere, let newPath = slip.newPath, newPath != slip.oldPath, now.timeIntervalSince(slip.at) <= RenameSlip.keptFor,
               let index = notes.firstIndex(where: { $0.relativePath == newPath }),
               notes[index].displayTitle.caseInsensitiveCompare(slip.oldTitle) == .orderedSame,
               // Only when the write really never happened: the file is as old as before the
               // rename (a move keeps its date) and does not remember its old place yet. A
               // note changed since, here or elsewhere, was given its old title on purpose.
               (notes[index].modifiedAt ?? .distantFuture) <= slip.at,
               !notes[index].formerPaths.contains(slip.oldPath) {
                // The file has its new name and its old words: the write that was cut off.
                var titled = notes[index].headingRenamed(from: slip.oldTitle, to: slip.newTitle)
                titled.frontmatter.set("title", slip.newTitle)
                titled = titled.rememberingFormerPath(slip.oldPath)
                // Not written now (still coming, changed meanwhile): the slip waits.
                guard let saved = try? save(titled) else { continue }
                notes[index] = saved
                repaired = true
            }
            let titles = notes.filter { !$0.isConflictCopy }.map(\.displayTitle)
            let present = slip.projectID.flatMap { id in notes.first { !$0.isConflictCopy && $0.ownProjectID == id } }?.displayTitle
            switch slip.standing(titles: titles, oldPathIsThere: oldThere, presentTitle: present, now: now) {
            case .finish(let title):
                let result = saveEach(notes) { $0.retargeting(slip.oldTitle, to: title) }
                if repaired || !result.saved.isEmpty || !result.failed.isEmpty {
                    done.append(RenameFinished(slip: slip, title: title, rewritten: result.saved.count, failed: result.failed,
                                               titlePutRight: repaired))
                }
            case .letGo:
                // Said only when a link still names the old title: otherwise nothing is amiss.
                if notes.contains(where: { $0.retargeting(slip.oldTitle, to: slip.newTitle) != nil }) {
                    done.append(RenameFinished(slip: slip, title: slip.newTitle, letGo: true))
                }
            case .neverHappened:
                break
            }
            slips.remove(slip)
        }
        return done
    }
}
