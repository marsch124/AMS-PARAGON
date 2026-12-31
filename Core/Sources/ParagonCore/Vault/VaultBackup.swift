import Foundation

/// One saved copy of the vault, kept in `.ams-para/Backups/<yyyy-MM-dd HHmm>`.
/// Plain folders, not archives, so a single note can be dragged back in Finder.
public struct VaultBackup: Identifiable, Equatable, Sendable {
    public var folderName: String
    public var date: Date
    public var noteCount: Int
    /// What triggered it: "sync", "daily", "rename", "before restore" or "manual".
    public var reason: String
    /// Outside copies only (build 316): the vault's own sub-folder of "PARAGON Backups" the
    /// copy is in. Nil for a copy inside the vault, and for an outside copy in the old place,
    /// straight in "PARAGON Backups", where every copy went up to build 315.
    public var subfolder: String? = nil
    /// How many notes were not on the device when the copy was made, so they are not in it
    /// (audit finding 30a). Nil when the copy says some files are missing and its list cannot
    /// be read here yet.
    public var missingNotes: Int? = 0
    /// Build 425: whether the copy counts as whole **when copies are cleared out**: what its
    /// `skipped.txt` says alone, as up to build 424. `missingNotes` also counts files that
    /// have not reached this device yet, which differs from device to device; ranked by that,
    /// two devices would keep different copies and remove each other's. Nil: as `isWhole`.
    public var wholeWhenMade: Bool? = nil
    var countsAsWholeForKeeping: Bool { wholeWhenMade ?? isWhole }

    /// Every note was in it.
    public var isWhole: Bool { missingNotes == 0 }

    /// "3 notes missing", or nil for a whole copy.
    public var missingWords: String? {
        guard let missingNotes else { return "some notes may be missing" }
        return missingNotes == 0 ? nil : "\(missingNotes) note\(missingNotes == 1 ? "" : "s") missing"
    }

    public var id: String { subfolder.map { "\($0)/\(folderName)" } ?? folderName }

    public static let folderFormat = "yyyy-MM-dd HHmm"

    /// The date in a folder name. A second backup in the same minute is named "… 2~reason";
    /// without the trailing number it would not parse, and such a backup was invisible in the
    /// list and therefore never cleared out either.
    static func date(fromFolderPart part: String) -> Date? {
        if let date = formatter.date(from: part) { return date }
        guard let space = part.lastIndex(of: " "), Int(part[part.index(after: space)...]) != nil else { return nil }
        return formatter.date(from: String(part[part.startIndex..<space]))
    }

    /// How many before-sync copies are kept, newest first.
    public static let keptSyncCopies = 5
    /// How many copies of one kind (daily, rename, manual, before restore) are kept of today
    /// and of yesterday (audit finding 40). Until then all of them were, and an afternoon of
    /// renaming left a whole copy of the notes in iCloud for each name.
    public static let keptOfOneKindPerDay = 5
    /// A copy this young is never cleared out: the rename or the restore it was made for may
    /// still be at work.
    public static let alwaysKeptFor: TimeInterval = 600
    /// One copy per day is kept for this many days (today included).
    public static let keptDays = 14
    /// One copy per week is kept for this many days back.
    public static let keptWeeksSpan = 61

    /// The copies to clear out (build 307, hardening-06). Until then the ten newest of any kind
    /// were kept, so with automatic sync a few hours of before-sync copies pushed the daily ones
    /// out the same day. Kept now: the newest copy of all, and the newest whole one; the 5 newest
    /// before-sync copies; of today and yesterday the 5 newest of each other kind; the newest copy of each of the last 14 days; the newest copy of each week of the last two
    /// months; and anything named in `protecting`. Everything else goes.
    public static func toRemove(from backups: [VaultBackup], now: Date,
                                calendar: Calendar = DateOnly.calendar,
                                protecting: Set<String> = []) -> [VaultBackup] {
        let newestFirst = backups.sorted { $0.date > $1.date }
        var keep = protecting
        if let newest = newestFirst.first { keep.insert(newest.folderName) }
        // A copy with notes missing never takes the place of the last whole one.
        if let whole = newestFirst.first(where: \.countsAsWholeForKeeping) { keep.insert(whole.folderName) }
        for copy in newestFirst.filter({ $0.reason == "sync" }).prefix(keptSyncCopies) {
            keep.insert(copy.folderName)
        }
        let today = calendar.startOfDay(for: now)
        let dayLimit = calendar.date(byAdding: .day, value: -(keptDays - 1), to: today) ?? today
        let weekLimit = calendar.date(byAdding: .day, value: -keptWeeksSpan, to: today) ?? today
        // The copy made before a restore or a rename is the way back, so the last two days keep
        // more than one a day: the newest of each kind, so that ten renames cannot push out
        // the day's copy or one he made himself.
        let recentLimit = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        var ofOneKind: [String: Int] = [:]
        for copy in newestFirst where copy.reason != "sync" && copy.date >= recentLimit {
            let kind = "\(copy.date >= today ? "today" : "yesterday") \(copy.reason)"
            ofOneKind[kind, default: 0] += 1
            if ofOneKind[kind, default: 0] <= keptOfOneKindPerDay
                || now.timeIntervalSince(copy.date) < alwaysKeptFor { keep.insert(copy.folderName) }
        }
        // The first restore of a day saved the notes as they were before any of it; when he tries
        // several copies one after another, that one is the way back. It stays as long as a
        // day's copy does.
        var daysWithRestore: Set<Date> = []
        for copy in newestFirst.reversed() where copy.reason == "before restore" {
            let day = calendar.startOfDay(for: copy.date)
            if day >= dayLimit, daysWithRestore.insert(day).inserted { keep.insert(copy.folderName) }
        }
        var seenDays: Set<Date> = []
        var seenWeeks: Set<String> = []
        // The day's and the week's copy is one that is not a before-sync copy when there is one:
        // those have their own five places and must not stand in for the daily copy. But a whole
        // copy of any kind goes before one with notes missing.
        let byKind = newestFirst.filter { $0.reason != "sync" } + newestFirst.filter { $0.reason == "sync" }
        let ordered = byKind.filter(\.countsAsWholeForKeeping) + byKind.filter { !$0.countsAsWholeForKeeping }
        for copy in ordered {
            let day = calendar.startOfDay(for: copy.date)
            if day >= dayLimit, seenDays.insert(day).inserted { keep.insert(copy.folderName) }
            if day >= weekLimit {
                let parts = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: copy.date)
                let week = "\(parts.yearForWeekOfYear ?? 0)-\(parts.weekOfYear ?? 0)"
                if seenWeeks.insert(week).inserted { keep.insert(copy.folderName) }
            }
        }
        return newestFirst.filter { !keep.contains($0.folderName) }
    }

    static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = folderFormat
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()
}

/// What a restore managed to put back. `failed` names the files that could not be written,
/// which are the ones still holding whatever was in the vault before.
public struct RestoreResult: Equatable, Sendable {
    public let written: Int
    public let failed: [String]
    /// How many of the written files are notes (build 316), for "Restored 15 notes".
    public let notes: Int

    public var isComplete: Bool { failed.isEmpty }

    public init(written: Int, failed: [String], notes: Int = 0) {
        self.written = written
        self.failed = failed
        self.notes = notes
    }

    /// The one line that says what a restore did (build 316), for the message and for the
    /// line that stays in Settings: "Restored 15 notes from 2026-11-13 08:57". `stamp` is the
    /// day and time of the copy. "from", the day and the time are joined so that they never
    /// part at a line's end (round 9: the line broke as "2026-11-13 / 16:14"); on a narrow
    /// screen the second line is "from 2026-11-13 16:14", whole.
    public func line(stamp: String) -> String {
        func count(_ n: Int, _ word: String) -> String { "\(n) \(word)\(n == 1 ? "" : "s")" }
        let from = "from\u{00A0}" + stamp.replacingOccurrences(of: " ", with: "\u{00A0}")
        guard isComplete else {
            return "Restored \(written) of \(count(written + failed.count, "file")) \(from). "
                + "\(failed.count) could not be written."
        }
        if written == 0 { return "Nothing was put back \(from). Your notes are as they were." }
        let others = written - notes
        if notes == 0 { return "Restored \(count(written, "file")) \(from)" }
        if others == 0 { return "Restored \(count(notes, "note")) \(from)" }
        return "Restored \(count(notes, "note")) and \(count(others, "other file")) \(from)"
    }

    /// True for a line that says everything was put back: Settings draws a green tick before
    /// it. A line about files that could not be written, or about nothing put back, has none.
    public static func lineSaysAllWentWell(_ line: String) -> Bool {
        line.hasPrefix("Restored ") && !line.contains("could not be written")
    }
}

/// A vault's name and its lasting identity (review round 8): written into every outside copy,
/// so a copy of another vault is never offered for a restore into this one.
public struct VaultIdentity: Codable, Equatable, Sendable {
    public var id: String
    public var name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

/// An outside copy that may be put back into this vault (review round 8).
public struct OutsideCopy: Identifiable, Equatable, Sendable {
    public var backup: VaultBackup
    /// Nil for a copy marked as made of this vault. For a copy with no mark (made before build
    /// 315) the names of its top folders, so he can tell which vault it is of.
    public var unmarkedFolders: [String]?

    public var id: String { backup.id }
    public var isMarked: Bool { unmarkedFolders == nil }
    /// Saved by a restore, just before it put another copy back.
    public var isBeforeRestore: Bool { backup.reason == "before restore" }

    public init(backup: VaultBackup, unmarkedFolders: [String]?) {
        self.backup = backup
        self.unmarkedFolders = unmarkedFolders
    }

}

public extension Vault {
    var backupsURL: URL { stateFolderURL.appendingPathComponent("Backups", isDirectory: true) }

    /// The folder inside a place the user chose (or the device's own storage) that holds the
    /// outside copies. A folder of its own, so clearing out old copies can never touch anything
    /// else he keeps in the place he chose.
    static let outsideFolderName = "PARAGON Backups"

    /// Where the outside copies of this vault go inside `place` (build 308, hardening-13).
    static func outsideBackupsURL(in place: URL) -> URL {
        place.appendingPathComponent(outsideFolderName, isDirectory: true)
    }

    /// Saved copies, newest first. `folder` is where to look: the vault's own Backups folder
    /// when nil, otherwise a folder of outside copies — and there only a folder that holds a
    /// finished copy's `signature.txt` counts, so nothing else in it is ever listed or cleared.
    func backups(in folder: URL? = nil) -> [VaultBackup] {
        copies(in: folder, subfolder: nil)
    }

    /// Build 414: the file a copy holds while it is being made, taken off when it is whole.
    static let unfinishedFileName = "being-copied.txt"

    /// Build 414: removes copies that were cut off half-way **more than a day ago**. A day,
    /// because inside copies travel by iCloud: another device may be in the middle of making
    /// one, and its mark arrives here before its last file does.
    func clearUnfinishedCopies(in home: URL, now: Date, sparing spared: String) {
        let fm = FileManager.default
        guard let entries = try? fm.contentsOfDirectory(at: home, includingPropertiesForKeys: nil) else { return }
        for url in entries where url.lastPathComponent != spared {
            guard fm.fileExists(atPath: url.appendingPathComponent(Self.unfinishedFileName).path),
                  let part = url.lastPathComponent.split(separator: "~", maxSplits: 1).first,
                  let date = VaultBackup.date(fromFolderPart: String(part)),
                  now.timeIntervalSince(date) > 86_400 else { continue }
            try? fm.removeItem(at: url)
        }
    }

    /// The copies straight inside one folder. `subfolder` is only written into each result.
    private func copies(in folder: URL?, subfolder: String?) -> [VaultBackup] {
        let fm = FileManager.default
        let home = folder ?? backupsURL
        guard let entries = try? fm.contentsOfDirectory(at: home, includingPropertiesForKeys: nil) else { return [] }
        return entries.compactMap { url -> VaultBackup? in
            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue else { return nil }
            if folder != nil, !fm.fileExists(atPath: url.appendingPathComponent("signature.txt").path) { return nil }
            // Build 414: a copy that was cut off half-way (the app closed, the disk full) still
            // carries its "being copied" mark. It is not a backup: never listed, never offered
            // for a restore, never the one kept for its day.
            if CloudFiles.exists(url.appendingPathComponent(Self.unfinishedFileName)) { return nil }
            let name = url.lastPathComponent
            let parts = name.split(separator: "~", maxSplits: 1).map(String.init)
            guard let date = VaultBackup.date(fromFolderPart: parts[0]) else { return nil }
            // Build 425 (VAULT-2, VAULT-8): counted from the copy's own list, and checked
            // against it (`CopyCheck`). A copy without its list is counted the old way.
            let facts = CopyCheck.facts(of: url)
            let count = facts?.notes ?? (fm.enumerator(at: url, includingPropertiesForKeys: nil)?
                .compactMap { $0 as? URL }
                .filter { $0.pathExtension.lowercased() == "md" }
                .count) ?? 0
            // Whichever says more: a note the copy left out is named in both by older builds.
            let skipped = Self.missingNotes(in: url)
            return VaultBackup(folderName: name, date: date, noteCount: count,
                               reason: parts.count > 1 ? parts[1] : "manual", subfolder: subfolder,
                               missingNotes: facts.flatMap { found in skipped.map { max($0, found.notesNotThere + found.notesLeftOut) } },
                               wholeWhenMade: skipped == 0)
        }
        .sorted { $0.date > $1.date }
    }

    /// The file in a copy that names what could not be copied into it.
    static let skippedFileName = "skipped.txt"

    /// How many notes a copy says it does not hold (audit finding 30a). Never waits for iCloud:
    /// nil while the list itself is not here.
    private static func missingNotes(in copy: URL) -> Int? {
        let list = copy.appendingPathComponent(skippedFileName)
        guard CloudFiles.exists(list) else { return 0 }
        if contentsNotHere(list) {
            CloudFiles.startDownload(list)
            return nil
        }
        guard let text = try? String(contentsOf: list, encoding: .utf8) else { return nil }
        return countOfNotes(in: text.split(separator: "\n").map(String.init))
    }

    /// The notes among `paths`. Old removed notes and the app's own small files are not counted.
    private static func countOfNotes(in paths: [String]) -> Int {
        paths.filter { $0.lowercased().hasSuffix(".md") && !$0.hasPrefix(stateFolderName + "/") }.count
    }

    /// Whether a file's contents are still with iCloud, under its own name or as a placeholder.
    private static func isStillInCloud(_ url: URL) -> Bool {
        CloudFiles.presence(of: url) == .away
            || (!FileManager.default.fileExists(atPath: url.path) && CloudFiles.exists(url))
    }

    /// Copies every note and the vault's settings into a new backup folder. Returns nil when
    /// nothing changed since the last backup, so repeated syncs do not pile up copies.
    @discardableResult
    ///
    /// `prune: false` keeps every older copy (a restore clears out old ones only once it is done,
    /// so the copy being restored can never be the one that makes room — build 307).
    func makeBackup(reason: String = "manual", prune: Bool = true, now: Date = Date()) throws -> VaultBackup? {
        try makeCopy(outsideIn: nil, reason: reason, prune: prune, now: now)
    }

    /// A second copy **outside the vault** (build 308, hardening-13): in `place` — a folder the
    /// user chose once, or the device's own storage — under "PARAGON Backups". Until then every
    /// copy sat in `.ams-para/Backups` inside the vault, so losing the vault folder (deleted,
    /// an iCloud mishap) lost the notes and every backup of them together.
    ///
    /// Unlike the copies inside the vault, these hold the **pictures and sketches** too. A
    /// picture that has not changed since the last outside copy is taken from that copy, which
    /// on an Apple disk costs no extra room; the same tiers decide which copies are kept.
    /// Returns nil when nothing changed since the last outside copy.
    @discardableResult
    func makeOutsideCopy(in place: URL, reason: String = "daily", now: Date = Date()) throws -> VaultBackup? {
        try makeCopy(outsideIn: place, reason: reason, prune: true, now: now)
    }

    /// The outside copies in `place` that can be this vault's, newest first (build 316): the
    /// ones in this vault's own sub-folders, and every copy in the old place, straight in
    /// "PARAGON Backups" (whose copy each of those is, its mark says). Another vault's
    /// sub-folder is never looked into.
    func outsideCopies(in place: URL) -> [VaultBackup] {
        let home = Self.outsideBackupsURL(in: place)
        var found = copies(in: home, subfolder: nil)
        for name in outsideSubfolders(in: place, of: knownIdentities().all) {
            found += copies(in: home.appendingPathComponent(name, isDirectory: true), subfolder: name)
        }
        return found.sorted { $0.date > $1.date }
    }

    /// Where one outside copy is.
    func outsideCopyURL(_ backup: VaultBackup, in place: URL) -> URL {
        var home = Self.outsideBackupsURL(in: place)
        if let sub = backup.subfolder { home.appendPathComponent(sub, isDirectory: true) }
        return home.appendingPathComponent(backup.folderName, isDirectory: true)
    }

    // MARK: One sub-folder per vault (round 9, build 316)

    /// The name of a new sub-folder for a vault's copies: the vault's name, then its identity.
    /// The identity is what counts; the name is there for a person looking in Finder.
    static func outsideSubfolderName(for identity: VaultIdentity) -> String {
        "\(identity.name) \(identity.id)"
    }

    /// The sub-folders of "PARAGON Backups" that belong to one of `ids`: named exactly as the
    /// identity, or ending in a space and the identity (the vault may have been renamed since).
    func outsideSubfolders(in place: URL, of ids: Set<String>) -> [String] {
        let ids = ids.filter(VaultIDs.isWellFormed)
        guard !ids.isEmpty else { return [] }
        let home = Self.outsideBackupsURL(in: place)
        let entries = (try? FileManager.default.contentsOfDirectory(at: home, includingPropertiesForKeys: [.isDirectoryKey])) ?? []
        return entries
            .filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true }
            .map(\.lastPathComponent)
            .filter { name in ids.contains { name == $0 || name.hasSuffix(" \($0)") } }
            .sorted()
    }

    /// The outside copies that are **surely this vault's**: marked, the mark readable here,
    /// and naming one of the vault's identities. Only these are ever cleared out, and only
    /// these decide whether the vault changed since the last copy.
    func ownMarkedOutsideCopies(in place: URL) -> [VaultBackup] {
        let ids = knownIdentities().all
        guard !ids.isEmpty else { return [] }
        return outsideCopies(in: place).filter { backup in
            let mark = outsideCopyURL(backup, in: place).appendingPathComponent(Self.ownerFileName)
            guard FileManager.default.fileExists(atPath: mark.path), CloudFiles.presence(of: mark) != .away,
                  !CloudFiles.isDataless(mark),
                  let data = try? Data(contentsOf: mark),
                  let owner = try? JSONDecoder().decode(VaultIdentity.self, from: data) else { return false }
            return ids.contains(owner.id)
        }
    }

    /// Clears out old outside copies by the same tiers as inside the vault — **this vault's
    /// own marked copies only** (build 316). A copy of another vault, a copy with no mark, a
    /// copy whose mark cannot be read here, and anything else in the folder are never touched.
    /// Until build 315 the tiers ran over every copy in the folder, so two vaults sharing one
    /// folder thinned out each other's.
    func pruneOutsideCopies(in place: URL, now: Date = Date(), protecting: Set<String> = []) {
        let own = ownMarkedOutsideCopies(in: place)
        // The tiers go by folder name. Two copies of the same name in two places both stay.
        for old in VaultBackup.toRemove(from: own, now: now, protecting: protecting) {
            try? FileManager.default.removeItem(at: outsideCopyURL(old, in: place))
        }
    }

    // MARK: Whose copy it is (review round 8)

    /// The file in an outside copy that names the vault it was made of.
    static let ownerFileName = "paragon-copy-of.json"

    /// Where the vault keeps its own identity: one line, made once, travelling with the vault.
    var identityURL: URL { stateFolderURL.appendingPathComponent("vault-id.txt") }

    /// The folder with one small file per identity this vault has had (`VaultIDs`).
    var identityRecordsURL: URL { stateFolderURL.appendingPathComponent(VaultIDs.folderName, isDirectory: true) }

    /// The identities noted in `.ams-para/vault-ids`. Only the file names are read, so a
    /// record that is still in iCloud counts as well.
    func identityRecords() -> [VaultIDRecord] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: identityRecordsURL.path)) ?? []
        return names.compactMap { VaultIDs.record(fromFileName: CloudFiles.realName(ofPlaceholder: $0) ?? $0) }
    }

    /// What `vault-id.txt` says. `.unknown` when it cannot be read here (still in iCloud).
    private enum IdentityFile { case none, unknown, id(String) }

    private func identityFile() -> IdentityFile {
        let fm = FileManager.default
        let url = identityURL
        if fm.fileExists(atPath: CloudFiles.placeholderURL(for: url).path) { return .unknown }
        guard fm.fileExists(atPath: url.path) else { return .none }
        guard CloudFiles.presence(of: url) != .away,
              let text = try? String(contentsOf: url, encoding: .utf8) else { return .unknown }
        let id = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return id.isEmpty ? .unknown : .id(id)
    }

    /// The vault's identity and every identity it has had (build 316): the one in
    /// `vault-id.txt` and the ones noted in `.ams-para/vault-ids`. `current` is the oldest of
    /// them (`VaultIDs.winner`); nil while `vault-id.txt` cannot be read. Reads only.
    func knownIdentities() -> (current: String?, all: Set<String>) {
        var records = identityRecords()
        var all = Set(records.map(\.id))
        switch identityFile() {
        case .unknown:
            return (nil, all)
        case .none:
            return (VaultIDs.winner(of: records), all)
        case .id(let id):
            all.insert(id)
            if !records.contains(where: { $0.id == id }) {
                records.append(VaultIDRecord(id: id, created: VaultIDs.unrecordedCreated))
            }
            // An identity that is not shaped like PARAGON's own was put there by hand: it is
            // kept as it is, and no other one replaces it.
            guard VaultIDs.isWellFormed(id) else { return (id, all) }
            return (VaultIDs.winner(of: records) ?? id, all)
        }
    }

    /// Notes one identity in `.ams-para/vault-ids`, unless it is noted already.
    private func noteIdentity(_ id: String, created: Date) {
        guard VaultIDs.isWellFormed(id), !identityRecords().contains(where: { $0.id == id }) else { return }
        let fm = FileManager.default
        let url = identityRecordsURL.appendingPathComponent(VaultIDs.fileName(for: VaultIDRecord(id: id, created: created)))
        try? fm.createDirectory(at: identityRecordsURL, withIntermediateDirectories: true)
        try? VaultIDs.fileText.write(to: url, atomically: true, encoding: .utf8)
    }

    /// This vault's name (its folder's) and its lasting identity. `creating` writes a new
    /// identity when the vault has none yet. Nil when there is none and none may be made, or
    /// when the file is still in iCloud: a second identity must never be made beside it.
    ///
    /// **Build 316: two identities become one.** When two devices each made one before iCloud
    /// had brought the file across, the vault keeps the older (`VaultIDs.winner`). With
    /// `creating`, every identity seen is noted in `.ams-para/vault-ids` — the one in
    /// `vault-id.txt`, and the ones in versions of that file iCloud set aside — and
    /// `vault-id.txt` is rewritten when it holds a younger one. Without `creating` nothing is
    /// written, and the answer is the same.
    func identity(creating: Bool = false) -> VaultIdentity? {
        let fm = FileManager.default
        let name = rootURL.lastPathComponent
        let file = identityFile()
        if case .unknown = file { return nil }
        guard creating else {
            return knownIdentities().current.map { VaultIdentity(id: $0, name: name) }
        }
        if case .id(let id) = file {
            noteIdentity(id, created: VaultIDs.unrecordedCreated)
            guard VaultIDs.isWellFormed(id) else { return VaultIdentity(id: id, name: name) }
            // The other device's identity, when iCloud kept its file as a set-aside version.
            // Read only; the version itself is left as it is.
            for version in NSFileVersion.unresolvedConflictVersionsOfItem(at: identityURL) ?? []
            where version.hasLocalContents {
                if let text = try? String(contentsOf: version.url, encoding: .utf8) {
                    noteIdentity(text.trimmingCharacters(in: .whitespacesAndNewlines), created: VaultIDs.unrecordedCreated)
                }
            }
        }
        if let winner = knownIdentities().current {
            if case .id(let id) = file, id == winner { return VaultIdentity(id: winner, name: name) }
            // No file, or a younger identity in it: the older one is written. A failed write
            // changes nothing about the answer; the next copy tries again.
            try? fm.createDirectory(at: stateFolderURL, withIntermediateDirectories: true)
            try? winner.write(to: identityURL, atomically: true, encoding: .utf8)
            return VaultIdentity(id: winner, name: name)
        }
        let id = UUID().uuidString
        do {
            try fm.createDirectory(at: stateFolderURL, withIntermediateDirectories: true)
            try id.write(to: identityURL, atomically: true, encoding: .utf8)
        } catch { return nil }
        noteIdentity(id, created: Date())
        return VaultIdentity(id: id, name: name)
    }

    /// The outside copies in `place` that may be put back into **this** vault, newest first:
    /// the ones marked as made of it, and the ones with no mark at all (made before build 315),
    /// which come with their top folders' names so he can tell what they are. A copy marked
    /// as another vault's is never offered.
    func outsideCopiesForRestore(in place: URL) -> [OutsideCopy] {
        let fm = FileManager.default
        let own = knownIdentities().all
        return outsideCopies(in: place).compactMap { backup -> OutsideCopy? in
            let folder = outsideCopyURL(backup, in: place)
            let mark = folder.appendingPathComponent(Self.ownerFileName)
            if fm.fileExists(atPath: mark.path) || fm.fileExists(atPath: CloudFiles.placeholderURL(for: mark).path) {
                // Marked: offered only when the mark can be read and names this vault.
                // Build 316: an older identity of this vault counts as well.
                guard CloudFiles.presence(of: mark) != .away,
                      let data = try? Data(contentsOf: mark),
                      let owner = try? JSONDecoder().decode(VaultIdentity.self, from: data),
                      own.contains(owner.id) else { return nil }
                return OutsideCopy(backup: backup, unmarkedFolders: nil)
            }
            let folders = ((try? fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.isDirectoryKey],
                                                        options: [.skipsHiddenFiles])) ?? [])
                .filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true }
                .map(\.lastPathComponent)
                .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
            return OutsideCopy(backup: backup, unmarkedFolders: folders)
        }
    }

    /// One copy, inside the vault (`place` nil: notes and settings) or outside it (`place`
    /// given: pictures and sketches as well).
    ///
    /// **Build 316: an outside copy goes into the vault's own sub-folder** of "PARAGON
    /// Backups", so two vaults that share one folder keep their copies apart. A vault with no
    /// identity that can be used (it cannot be read or written just now) still gets its copy:
    /// in the old place, with no mark, and nothing is cleared out that time.
    private func makeCopy(outsideIn place: URL?, reason: String, prune: Bool, now: Date) throws -> VaultBackup? {
        let fm = FileManager.default
        let withPictures = place != nil
        // Before the signature is taken: a vault given its identity here must not look changed
        // to the next copy because of it.
        let owner = withPictures ? identity(creating: true) : nil
        var subfolder: String?
        var home = backupsURL
        if let place {
            home = Self.outsideBackupsURL(in: place)
            if let owner, VaultIDs.isWellFormed(owner.id) {
                let name = outsideSubfolders(in: place, of: [owner.id]).first ?? Self.outsideSubfolderName(for: owner)
                subfolder = name
                home.appendPathComponent(name, isDirectory: true)
            }
        }
        let signature = try contentSignature(withPictures: withPictures)
        // The newest copy that is surely of this vault, wherever it is: in the sub-folder, or
        // in the old place with this vault's mark.
        let last: (backup: VaultBackup, url: URL)?
        if let place {
            let own = owner != nil ? ownMarkedOutsideCopies(in: place) : copies(in: home, subfolder: nil)
            last = own.first.map { ($0, outsideCopyURL($0, in: place)) }
        } else {
            last = backups().first.map { ($0, home.appendingPathComponent($0.folderName, isDirectory: true)) }
        }
        if let last,
           let lastSignature = try? String(contentsOf: last.url.appendingPathComponent("signature.txt"), encoding: .utf8),
           CopyCheck.saysUnchanged(last: lastSignature, now: signature, lastMade: last.backup.date, at: now, reason: reason) {
            // Unchanged: nothing to copy. Not yet tried again (a copy with files left out, less
            // than six hours old): that copy is handed back, so the day is not taken for done.
            return lastSignature == signature ? nil : last.backup
        }
        // The last copy's folder, to take unchanged pictures from (outside copies only).
        let previous = withPictures ? last?.url : nil

        var name = "\(VaultBackup.formatter.string(from: now))~\(reason)"
        var target = home.appendingPathComponent(name, isDirectory: true)
        var n = 2
        while fm.fileExists(atPath: target.path) {
            name = "\(VaultBackup.formatter.string(from: now)) \(n)~\(reason)"
            target = home.appendingPathComponent(name, isDirectory: true)
            n += 1
        }
        try fm.createDirectory(at: target, withIntermediateDirectories: true)
        // Build 414: marked "being copied" until the last file is in (see `copies(in:)`).
        let unfinished = target.appendingPathComponent(Self.unfinishedFileName)
        try Data().write(to: unfinished)
        clearUnfinishedCopies(in: home, now: now, sparing: name)

        var copied = 0
        var skipped: [String] = []
        let wanted = try backedUpPaths(withPictures: withPictures)
        for relativePath in wanted {
            let source = url(for: relativePath)
            // A picture the last outside copy already holds unchanged (same size, same date) is
            // taken from there: no wait for iCloud, and no second helping of disk room.
            if let previous, Self.isPicture(relativePath),
               Self.sameFile(source, previous.appendingPathComponent(relativePath)) {
                let destination = target.appendingPathComponent(relativePath)
                try? fm.createDirectory(at: destination.deletingLastPathComponent(), withIntermediateDirectories: true)
                if (try? fm.copyItem(at: previous.appendingPathComponent(relativePath), to: destination)) != nil { continue }
            }
            // Never waits for iCloud (build 261): copying a file whose contents are not on this
            // device would wait until they came, on the main thread. It is left out and named in
            // skipped.txt; the signature marks it, so the next backup runs once it has arrived.
            if Self.isStillInCloud(source) {
                skipped.append(relativePath)
                continue
            }
            let destination = target.appendingPathComponent(relativePath)
            do {
                try fm.createDirectory(at: destination.deletingLastPathComponent(), withIntermediateDirectories: true)
                try? fm.removeItem(at: destination)
                try fm.copyItem(at: source, to: destination)
            } catch {
                // A file that has just been deleted, or that this device cannot read, must not
                // cost every other note its backup.
                skipped.append(relativePath)
                continue
            }
            if relativePath.lowercased().hasSuffix(".md") { copied += 1 }
        }
        // A backup of nothing is not a backup; better to fail loudly than to leave an empty
        // folder looking like a safe copy.
        if copied == 0, wanted.contains(where: { $0.lowercased().hasSuffix(".md") }) {
            try? fm.removeItem(at: target)
            throw VaultError.backupFailed(skipped.count)
        }
        // Build 425 (VAULT-5): a file that could not be copied (the disk was full) is marked in
        // the copy's own list, so the next copy does not take the notes for unchanged.
        try CopyCheck.marking(skipped: skipped, in: signature)
            .write(to: target.appendingPathComponent("signature.txt"), atomically: true, encoding: .utf8)
        if let owner, let data = try? JSONEncoder().encode(owner) {
            // Which vault this outside copy is of (round 8): a place can hold the copies of
            // more than one vault, and only this vault's are offered for a restore.
            try? data.write(to: target.appendingPathComponent(Self.ownerFileName), options: .atomic)
        }
        if !skipped.isEmpty {
            // Written beside the notes so it is plain, later, what this copy does not hold.
            try? skipped.joined(separator: "\n").write(to: target.appendingPathComponent(Self.skippedFileName),
                                                       atomically: true, encoding: .utf8)
        }
        // The copy is whole: the mark comes off. A mark that cannot be taken off leaves the
        // copy unlisted, which is the safe side, so this is not swallowed.
        try fm.removeItem(at: unfinished)

        if prune {
            if let place {
                // Only with an identity: without one there is no telling whose the copies are.
                if owner != nil { pruneOutsideCopies(in: place, now: now, protecting: [name]) }
            } else {
                pruneBackups(now: now)
            }
        }
        return VaultBackup(folderName: name, date: now, noteCount: copied, reason: reason, subfolder: subfolder,
                           missingNotes: Self.countOfNotes(in: skipped))
    }

    /// Puts the notes from a backup back into the vault, after saving the current state as a
    /// backup of its own. Notes created since the backup are left where they are.
    @discardableResult
    ///
    /// `deviceID` is this device's own (audit finding 30b): of the sync memories in the copy
    /// only that one is put back.
    func restore(_ backup: VaultBackup, deviceID: String? = nil, now: Date = Date()) throws -> RestoreResult {
        try restore(backup, outsideIn: nil, deviceID: deviceID, now: now)
    }

    /// Puts an **outside copy** back into the vault (build 315): its notes, settings, pictures
    /// and sketches. Two fresh copies of what is in the vault now are made first, and without
    /// them nothing is restored: one inside the vault ("before restore", so it is in the list
    /// in Settings) and one outside, beside the copy being restored, because only an outside
    /// copy holds the pictures. Nothing is deleted: files made since the copy stay where they
    /// are, and neither the copy restored from nor the two fresh ones are cleared out.
    @discardableResult
    func restoreOutsideCopy(_ backup: VaultBackup, in place: URL, deviceID: String? = nil,
                            now: Date = Date()) throws -> RestoreResult {
        try restore(backup, outsideIn: place, deviceID: deviceID, now: now)
    }

    /// Files of a copy that are never put back (audit finding 30b): what **another device**
    /// remembers of its last sync and its line in the list of devices — an old memory makes
    /// that device take what it did since for changes to undo — and notes that had been
    /// removed when the copy was made. All of them stay in the copy.
    func staysInTheCopy(_ relativePath: String, deviceID: String?) -> Bool {
        let state = Self.stateFolderName + "/"
        guard relativePath.hasPrefix(state) else { return false }
        var path = String(relativePath.dropFirst(state.count))
        if let real = CloudFiles.realName(ofPlaceholder: (path as NSString).lastPathComponent) {
            let folder = (path as NSString).deletingLastPathComponent
            path = folder.isEmpty ? real : "\(folder)/\(real)"
        }
        if path == Self.lastRestoreFileName { return true }
        if path.hasPrefix(VaultDevices.folderName + "/") || path.hasPrefix(NoteWriteLog.folderName + "/") { return true }
        if path.hasPrefix(deletedFolderURL.lastPathComponent + "/") { return true }
        guard path.hasPrefix("sync-state-") else { return false }
        return path != deviceID.map { syncStateURL(deviceID: $0).lastPathComponent }
    }

    /// Takes away the half-written files a restore leaves when the app is closed in the middle
    /// of it. Only files with the name a restore gives them; walks the folder, so never on the
    /// main thread.
    func clearRestoreLeftovers() {
        guard let walker = FileManager.default.enumerator(at: rootURL, includingPropertiesForKeys: nil) else { return }
        for case let url as URL in walker {
            if url.lastPathComponent == backupsURL.lastPathComponent,
               url.deletingLastPathComponent().lastPathComponent == Self.stateFolderName {
                walker.skipDescendants()
            } else if url.lastPathComponent.hasPrefix(Self.restoreTempPrefix), url.pathExtension == "tmp" {
                try? FileManager.default.removeItem(at: url)
            }
        }
    }

    /// One restore, from the vault's own Backups folder (`folder` nil) or from a folder of
    /// outside copies.
    private func restore(_ backup: VaultBackup, outsideIn place: URL?, deviceID: String?, now: Date) throws -> RestoreResult {
        let fm = FileManager.default
        let source = place.map { outsideCopyURL(backup, in: $0) }
            ?? backupsURL.appendingPathComponent(backup.folderName, isDirectory: true)
        guard fm.fileExists(atPath: source.path) else { throw VaultError.noteNotFound(backup.folderName) }
        // Not cleared out here: with a full list, making room would delete the very copy being
        // restored before a single file was read from it (build 307, hardening-02).
        try makeBackup(reason: "before restore", prune: false, now: now)
        // An inside copy being restored is kept whatever its age; the outside copies are not
        // cleared out here at all (the next daily copy does that, by the same tiers).
        defer { pruneBackups(now: now, protecting: place == nil ? [backup.folderName] : []) }
        if let place {
            // The pictures are only in an outside copy, so the way back needs one too. Nil
            // means the newest outside copy already is the vault as it stands.
            _ = try makeCopy(outsideIn: place, reason: "before restore", prune: false, now: now)
        }

        var written = 0
        var notes = 0
        var failed: [String] = []
        let sourceComponents = source.standardizedFileURL.pathComponents
        guard let walker = fm.enumerator(at: source, includingPropertiesForKeys: [.isRegularFileKey]) else {
            return RestoreResult(written: 0, failed: [])
        }
        // This device's sync memory first (audit finding 30b): a restore cut off half-way must
        // not leave older notes beside a newer memory, which would read the actions that are
        // not in them as removed.
        let ownState = deviceID.map { syncStateURL(deviceID: $0).lastPathComponent }
        let files = walker.compactMap { $0 as? URL }
        // Before the first file: from here on the notes win at the next sync of every device,
        // also when the restore is cut off (`LastRestore`). Without this mark nothing is restored.
        try noteRestore(LastRestore(at: now, deviceID: deviceID))
        // Not in the copy, or not readable: the newer memory must not stand beside older notes.
        var memoryIsSettled = false
        for fileURL in files.filter({ $0.lastPathComponent == ownState }) + files.filter({ $0.lastPathComponent != ownState }) {
            if fileURL.lastPathComponent != ownState, !memoryIsSettled, let deviceID {
                setSyncMemoryAside(deviceID: deviceID, now: now)
                memoryIsSettled = true
            }
            guard (try? fileURL.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true else { continue }
            // From path components, so a symlinked or oddly spelled path cannot turn into a
            // relative path that escapes the vault.
            let components = fileURL.standardizedFileURL.pathComponents
            guard components.count > sourceComponents.count,
                  Array(components.prefix(sourceComponents.count)) == sourceComponents else { continue }
            let relative = components.dropFirst(sourceComponents.count).joined(separator: "/")
            guard relative != "signature.txt", relative != Self.skippedFileName, relative != Self.ownerFileName,
                  !relative.isEmpty else { continue }
            // What is left of a restore that was cut off: never a file of the vault.
            guard !fileURL.lastPathComponent.hasPrefix(Self.restoreTempPrefix) else { continue }
            // Review of build 319: a move's markers say what THIS folder is. A copy made in
            // another folder (or before a move back) carries other ones; restored, they would
            // tell every device that the notes are somewhere else. Never restored.
            guard !VaultMove.isMoveOwn(relative) else { continue }
            guard !staysInTheCopy(relative, deviceID: deviceID) else { continue }
            // A file of the backup that is itself only an iCloud stub here — a backup made on the
            // other device — cannot be restored from this one; copied, it would put a stub into
            // the vault (build 261).
            if let real = CloudFiles.realName(ofPlaceholder: fileURL.lastPathComponent) {
                let folder = (relative as NSString).deletingLastPathComponent
                failed.append(folder.isEmpty ? real : "\(folder)/\(real)")
                continue
            }
            // A file of the copy whose contents are not on this device (the copy is in iCloud
            // or Dropbox and was not brought down, or the Mac is offline) cannot be read here:
            // it counts as not written, before anything in the vault is touched (round 8).
            if CloudFiles.presence(of: fileURL) == .away || CloudFiles.isDataless(fileURL) {
                failed.append(relative)
                continue
            }
            let destination = url(for: relative)
            // Never written over: a vault file whose contents are not on this device. The
            // before-restore backup leaves such a file out (it never waits for iCloud), so its
            // current version would be lost with no copy anywhere; and writing beside a stub
            // would leave iCloud two versions to choose between (build 261's review).
            if CloudFiles.presence(of: destination) == .away
                || fm.fileExists(atPath: CloudFiles.placeholderURL(for: destination).path) {
                failed.append(relative)
                continue
            }
            // A picture the vault already holds exactly as the copy does is left as it is
            // (outside copies; build 315): nothing to put back, and no second write of it.
            if place != nil, Self.isPicture(relative), Self.sameFile(fileURL, destination) { continue }
            // Never taken out first (review round 8): the copy is written beside the vault file
            // under another name, and only a finished copy takes the file's place. A copy that
            // fails — the disk is full, the source went away — leaves the vault file as it was.
            if Self.putBack(fileURL, over: destination) {
                written += 1
                if fileURL.lastPathComponent == ownState { memoryIsSettled = true }
                if relative.lowercased().hasSuffix(".md") { notes += 1 }
            } else {
                // Half a restore is worse than a reported one: keep going and name the rest.
                failed.append(relative)
            }
        }
        // Build 425 (VAULT-2): what the copy's own list names and the copy does not hold — a
        // copy of another device that has only partly arrived — counts as not put back.
        for path in CopyCheck.namedAndNotThere(in: source)
        where !failed.contains(path) && !VaultMove.isMoveOwn(path) && !staysInTheCopy(path, deviceID: deviceID) {
            failed.append(path)
        }
        reloadConfig()
        return RestoreResult(written: written, failed: failed, notes: notes)
    }

    /// The start of the name a file carries while a restore writes it beside its place.
    static let restoreTempPrefix = ".paragon-restore-"

    /// Writes `source` to `destination` without ever leaving the place empty: copied beside it
    /// under another name first, then moved into place in one step (`replaceItemAt`). False
    /// when the copy could not be made; the file at `destination` is then exactly as it was.
    static func putBack(_ source: URL, over destination: URL) -> Bool {
        let fm = FileManager.default
        let folder = destination.deletingLastPathComponent()
        let temporary = folder.appendingPathComponent("\(restoreTempPrefix)\(UUID().uuidString).tmp")
        do {
            try fm.createDirectory(at: folder, withIntermediateDirectories: true)
            try fm.copyItem(at: source, to: temporary)
            if fm.fileExists(atPath: destination.path) {
                _ = try fm.replaceItemAt(destination, withItemAt: temporary)
            } else {
                try fm.moveItem(at: temporary, to: destination)
            }
            return true
        } catch {
            try? fm.removeItem(at: temporary)
            return false
        }
    }

    /// Clears out the copies `VaultBackup.toRemove` no longer wants. `protecting` names folders
    /// that stay whatever their age (the copy just restored from).
    func pruneBackups(in folder: URL? = nil, now: Date = Date(), protecting: Set<String> = []) {
        let home = folder ?? backupsURL
        for old in VaultBackup.toRemove(from: backups(in: folder), now: now, protecting: protecting) {
            try? FileManager.default.removeItem(at: home.appendingPathComponent(old.folderName))
        }
    }

    /// Pictures and sketches: what an outside copy holds on top of the notes. Build 318: PDFs
    /// too (the `Attachments` folder), kept the same way.
    static let pictureExtensions: Set<String> = Pictures.extensions.union(["drawing", "pdf"])

    static func isPicture(_ relativePath: String) -> Bool {
        pictureExtensions.contains((relativePath as NSString).pathExtension.lowercased())
    }

    /// Same size and same modification date: the copy already holds this file as it is now.
    private static func sameFile(_ a: URL, _ b: URL) -> Bool {
        guard let va = try? a.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey]),
              let vb = try? b.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey]),
              let da = va.contentModificationDate, let db = vb.contentModificationDate,
              let sa = va.fileSize, let sb = vb.fileSize else { return false }
        return sa == sb && abs(da.timeIntervalSince(db)) < 1
    }

    /// Copies the vault into an empty folder elsewhere, for the sync preview.
    func copyContents(to destination: URL) throws {
        try copyContents(of: try backedUpPaths(), to: destination)
    }

    /// `paths`: the files as they were listed a moment ago. The copy runs on another thread
    /// while the app is in use, so a file may be gone by its turn — a note removed, renamed or
    /// filed meanwhile. That one is left out, as it would be had the list been made a moment
    /// later; any other failure stops the rehearsal.
    func copyContents(of paths: [String], to destination: URL) throws {
        let fm = FileManager.default
        try fm.createDirectory(at: destination, withIntermediateDirectories: true)
        for relativePath in paths {
            let source = url(for: relativePath)
            // A rehearsal never waits for iCloud (build 261). A **note** not on this device would
            // make it rehearse part of the vault, so it refuses; any other file (an old deleted
            // note, the other device's sync state) is left out, as a backup leaves it out.
            if Self.isStillInCloud(source) {
                if relativePath.lowercased().hasSuffix(".md"), kind(forRelativePath: relativePath) != nil {
                    throw VaultError.notDownloadedYet(relativePath)
                }
                continue
            }
            let target = destination.appendingPathComponent(relativePath)
            try fm.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
            try? fm.removeItem(at: target)
            do {
                try fm.copyItem(at: source, to: target)
            } catch {
                if !fm.fileExists(atPath: source.path), !Self.isStillInCloud(source) { continue }
                throw error
            }
        }
        // The rehearsal has to know of a restore too, or it would foretell another sync.
        if case .value(let restore) = lastRestore() { try Vault(rootURL: destination, config: config).noteRestore(restore) }
    }

    /// Every file worth copying: the notes, the config and the sync state. Backups are skipped.
    /// `withPictures` adds the pictures and sketches (outside copies).
    private func backedUpPaths(withPictures: Bool = false) throws -> [String] {
        let fm = FileManager.default
        var paths: [String] = []
        guard let walker = fm.enumerator(at: rootURL, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsPackageDescendants]) else { return [] }
        for case let fileURL as URL in walker {
            let standardized = fileURL.standardizedFileURL.path
            if standardized.hasPrefix(backupsURL.standardizedFileURL.path) {
                walker.skipDescendants()
                continue
            }
            // Build 427: the projects' files are not in the inside copies; not even walked through.
            if !withPictures, fileURL.lastPathComponent == ProjectFiles.rootFolder, relativePath(for: fileURL) == ProjectFiles.rootFolder {
                walker.skipDescendants()
                continue
            }
            guard (try? fileURL.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true,
                  var relative = relativePath(for: fileURL) else { continue }
            // A placeholder stands for a file that is still in iCloud. Until audit finding 30a
            // it was passed over without a word, and the copy looked whole.
            if let real = CloudFiles.realName(ofPlaceholder: fileURL.lastPathComponent) {
                let folder = (relative as NSString).deletingLastPathComponent
                relative = folder.isEmpty ? real : "\(folder)/\(real)"
                if fm.fileExists(atPath: url(for: relative).path) { continue }
            }
            // Build 427: the projects' files are in the outside copies only, like the pictures, and
            // only those that are on this device: a film he never opened here is not "missing".
            if ProjectFiles.holds(relative) {
                guard withPictures, !Self.isStillInCloud(url(for: relative)) else { continue }
            }
            let ext = (relative as NSString).pathExtension.lowercased()
            guard ext == "md" || ext == "json" || ext == "txt"
                    || (withPictures && Self.pictureExtensions.contains(ext)) else { continue }
            // Review of build 319: a move's markers belong to the folder, not to the notes.
            guard !VaultMove.isMoveOwn(relative) else { continue }
            // Build 426: nor do the devices' lists of what they wrote.
            guard !relative.hasPrefix("\(Self.stateFolderName)/\(NoteWriteLog.folderName)/") else { continue }
            // So does the mark of the last restore.
            guard relative != "\(Self.stateFolderName)/\(Self.lastRestoreFileName)" else { continue }
            paths.append(relative)
        }
        return paths.sorted()
    }

    /// Path and modification date of everything that would be backed up, so an unchanged
    /// vault is not copied twice.
    /// A file whose contents are not on this device is marked (build 261): it is left out of the
    /// backup, and bringing it down leaves its date alone (build 102), so without the mark the
    /// next backup would match this one and never be made.
    private func contentSignature(withPictures: Bool = false) throws -> String {
        try backedUpPaths(withPictures: withPictures).map { path in
            let source = url(for: path)
            let values = try? source.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey])
            let stamp = values?.contentModificationDate?.timeIntervalSince1970 ?? 0
            let size = values?.fileSize ?? 0
            let away = Self.isStillInCloud(source) ? "@away" : ""
            return "\(path)@\(stamp)@\(size)\(away)"
        }.joined(separator: "\n")
    }
}
