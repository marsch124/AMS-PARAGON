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

    public init(oldTitle: String, newTitle: String, oldPath: String, at: Date) {
        self.oldTitle = oldTitle
        self.newTitle = newTitle
        self.oldPath = oldPath
        self.at = at
    }

    /// A slip older than this is let go: the notes have moved on.
    public static let keptFor: TimeInterval = 7 * 86_400

    public enum Standing: Equatable, Sendable {
        /// The note still has its old name: the rename never happened. Nothing to do.
        case neverHappened
        /// The note has its new name: the links that still say the old one are to be rewritten.
        case finish
        /// Not clear (too old, or a note goes by the old name again): the slip is let go and
        /// no link is touched.
        case letGo
    }

    /// What to do with the slip, going by the titles the notes have now.
    public func standing(titles: [String], oldPathIsThere: Bool, now: Date) -> Standing {
        func has(_ title: String) -> Bool { titles.contains { $0.caseInsensitiveCompare(title) == .orderedSame } }
        if now.timeIntervalSince(at) > Self.keptFor { return .letGo }
        if has(oldTitle) { return oldPathIsThere && !has(newTitle) ? .neverHappened : .letGo }
        return has(newTitle) ? .finish : .letGo
    }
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
        let slip = RenameSlip(oldTitle: note.displayTitle, newTitle: clean, oldPath: note.relativePath, at: now)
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

    /// Finishes the renames a closed app left half-way: the notes among `notes` that still name
    /// the old title are rewritten. Returns, per finished slip, how many notes were rewritten
    /// and which could not be. A slip whose rename never happened, or that is not clear any
    /// more, is taken away without touching a note.
    func finishRenames(_ slips: RenameSlips, notes: [Note], now: Date = Date())
        -> [(slip: RenameSlip, rewritten: Int, failed: [String])] {
        var done: [(slip: RenameSlip, rewritten: Int, failed: [String])] = []
        // No notes read yet says nothing about a rename: the slips wait for a full list.
        guard !notes.isEmpty else { return done }
        let titles = notes.filter { !$0.isConflictCopy }.map(\.displayTitle)
        for slip in slips.all() {
            let standing = slip.standing(titles: titles, oldPathIsThere: CloudFiles.exists(url(for: slip.oldPath)), now: now)
            if standing == .finish {
                let result = saveEach(notes) { $0.retargeting(slip.oldTitle, to: slip.newTitle) }
                if !result.saved.isEmpty || !result.failed.isEmpty {
                    done.append((slip, result.saved.count, result.failed))
                }
            }
            slips.remove(slip)
        }
        return done
    }
}
