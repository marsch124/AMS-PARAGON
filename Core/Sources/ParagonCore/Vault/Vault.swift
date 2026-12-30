import Foundation

public enum VaultError: Error, LocalizedError, Equatable {
    case notADirectory(String)
    case noteNotFound(String)
    case noteAlreadyExists(String)
    case invalidTitle
    case outsideVault(String)
    case modifiedOnDisk(String)
    case unreadable(String)
    case notDownloadedYet(String)
    case taskNotFound(String)
    case backupFailed(Int)
    /// A name that is empty once the spaces are taken off (build 173, saved searches).
    case invalidName
    /// Something in the same list already goes by this name.
    case nameInUse(String)
    /// Build 414: a small shared list (saved searches, tags, first picks) is still with iCloud.
    case listNotHereYet(String)
    /// Build 414: the settings file is still with iCloud; the standard settings stand in.
    case settingsNotHereYet
    /// Build 414: the settings arrived while the standard ones stood in; they are taken over
    /// and the change has to be made again, on the real settings.
    case settingsJustArrived
    /// A backup is being put back (audit finding 30b): nothing else is written meanwhile.
    case restoreUnderWay
    /// The file is not UTF-8: it is shown, never written (audit finding 46).
    case onlyForReading(String)

    public var errorDescription: String? {
        switch self {
        case .notADirectory(let p): return "\(p) is not a folder."
        case .noteNotFound(let p): return "Note not found: \(p)"
        case .noteAlreadyExists(let p): return "A note already exists at \(p)"
        case .invalidTitle: return "The title is empty or contains only invalid characters."
        case .outsideVault(let p): return "\(p) is not inside your notes folder."
        case .modifiedOnDisk(let p): return "\(p) was changed by something else since it was opened."
        case .unreadable(let p): return "\(p) could not be read as text."
        case .notDownloadedYet(let p): return "\(p) is still coming from iCloud. Try again in a moment."
        case .taskNotFound(let t): return "\u{201C}\(t)\u{201D} is no longer where it was; the note may have changed."
        case .backupFailed(let n): return "The backup could not be made: \(n) file(s) could not be copied."
        case .invalidName: return "The name is empty."
        case .nameInUse(let n): return "\u{201C}\(n)\u{201D} is already taken. Pick another name."
        case .listNotHereYet(let n): return "\(n) are still coming from iCloud, so nothing was changed. Try again in a moment."
        case .settingsNotHereYet: return "The settings of this notes folder are still coming from iCloud, so the change was not saved. Try again in a moment."
        case .onlyForReading(let n): return "\u{201C}\(n)\u{201D} was saved by another app in an older way of writing letters, so some may look wrong here. PARAGON shows it but does not change it, so nothing is lost."
        case .settingsJustArrived: return "The settings of this notes folder arrived from iCloud just now. Please make the change again."
        case .restoreUnderWay: return "PARAGON is putting a backup back, so this was not saved. Try again in a moment."
        }
    }
}

/// The notes folders a restore is writing into right now, for every `Vault` in the app.
private enum RestoreHold {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var held: Set<String> = []

    static func isHeld(_ path: String) -> Bool { lock.withLock { held.contains(path) } }
    static func set(_ on: Bool, _ path: String) {
        lock.withLock { if on { held.insert(path) } else { held.remove(path) } }
    }
}

/// A folder of markdown notes laid out as PARA: Projects, Areas, Resources, Archive, plus `Inbox.md`.
public final class Vault {
    public let rootURL: URL
    public private(set) var config: VaultConfig
    /// Build 414: true while the **standard settings stand in** for a config.json that is in
    /// the folder but whose contents were still with iCloud when the vault was opened. Until
    /// then the stand-in was used without a word and the next settings change wrote it, whole,
    /// over the other device's folder names and sync choices. While this is true nothing is
    /// written over the file and `bootstrap()` makes no standard folders.
    public private(set) var configIsStandIn = false
    /// True while the list of files in the folder is still coming from iCloud (audit finding
    /// 31, `VaultArrival`): "not there" may be "not listed yet", so nothing is made here
    /// without his asking.
    public var isArriving = false
    /// True while a restore writes the notes (audit finding 30b): every save is refused, so none
    /// lands between. It belongs to the **folder**, not to this object: work off the main thread
    /// (second versions, old removed notes, the device's line) has a `Vault` of its own, and
    /// one made before the restore began must stop too.
    public var isHeldForRestore: Bool {
        get { RestoreHold.isHeld(rootURL.path) }
        set { RestoreHold.set(newValue, rootURL.path) }
    }
    /// Build 425: the notes a newer copy is coming for, and since when (`NewerCopyWait`).
    var newerCopyWaits = NewerCopyWaits()
    var newerCopyMemoryURL: URL?
    /// For the tests: what iCloud says of a note. Nil in the app.
    var presenceForNewerCopy: ((String) -> CloudFiles.Presence)?
    private let fm = FileManager.default

    /// The one question every write asks first.
    func stopIfHeld() throws {
        if isHeldForRestore { throw VaultError.restoreUnderWay }
    }

    public static let stateFolderName = ".ams-para"

    public init(rootURL: URL) throws {
        let url = rootURL.standardizedFileURL.resolvingSymlinksInPath()
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue else {
            throw VaultError.notADirectory(url.path)
        }
        self.rootURL = url
        self.config = VaultConfig()
        if Vault.contentsNotHere(configURL) {
            // Never read here (build 414): reading would wait for iCloud, on the main thread
            // at launch. iCloud is asked; `reloadConfigIfChanged()` takes it over when it lands.
            CloudFiles.startDownload(configURL)
            configIsStandIn = true
        } else {
            self.config = (try? loadConfig()) ?? VaultConfig()
        }
    }

    /// A second `Vault` on the same folder, for work on another thread, with the settings the
    /// app already holds (review round 3). `init(rootURL:)` reads config.json and, when that
    /// cannot be read in that moment (iCloud is writing it), goes on with the standard settings
    /// without a word — other folder names, other sync choices — for one whole sync or re-read.
    public init(rootURL: URL, config: VaultConfig) throws {
        let url = rootURL.standardizedFileURL.resolvingSymlinksInPath()
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue else {
            throw VaultError.notADirectory(url.path)
        }
        self.rootURL = url
        self.config = config
    }

    // MARK: Config and state files

    public var stateFolderURL: URL { rootURL.appendingPathComponent(Self.stateFolderName, isDirectory: true) }
    public var configURL: URL { stateFolderURL.appendingPathComponent("config.json") }

    /// Re-reads config.json, e.g. after a backup was restored over it.
    public func reloadConfig() {
        // Build 414: by way of `configOnDisk()`, which never waits for iCloud.
        guard let disk = configOnDisk() else { return }
        config = disk
        configIsStandIn = false
    }

    /// config.json as it is on disk right now, or nil when it cannot be read without waiting
    /// (still in iCloud) or at all. Never waits for a download.
    public func configOnDisk() -> VaultConfig? {
        if fm.fileExists(atPath: CloudFiles.placeholderURL(for: configURL).path) { return nil }
        guard fm.fileExists(atPath: configURL.path), CloudFiles.presence(of: configURL) != .away else { return nil }
        return try? loadConfig()
    }

    /// Takes over config.json when the other device changed it (review round 8): it was read
    /// only when the vault was opened, and the next settings change here wrote the old picture
    /// over the other device's. True when the settings in memory changed.
    @discardableResult
    public func reloadConfigIfChanged() -> Bool {
        guard let disk = configOnDisk() else {
            // Here now, but not readable as settings (or gone): nothing more is coming, and
            // the standard settings are what there is — as it was before build 414.
            if configIsStandIn, !Vault.contentsNotHere(configURL) { configIsStandIn = false }
            return false
        }
        configIsStandIn = false
        guard disk != config else { return false }
        config = disk
        return true
    }

    public func loadConfig() throws -> VaultConfig {
        let data = try Data(contentsOf: configURL)
        return try JSONDecoder().decode(VaultConfig.self, from: data)
    }

    public func save(config: VaultConfig) throws {
        try stopIfHeld()
        if configIsStandIn {
            // Build 414: what is being saved was made from the standard settings, not from the
            // vault's own. It never goes over the file the other device wrote.
            if let disk = configOnDisk() {
                self.config = disk
                configIsStandIn = false
                throw VaultError.settingsJustArrived
            }
            if Vault.contentsNotHere(configURL) {
                CloudFiles.startDownload(configURL)
                throw VaultError.settingsNotHereYet
            }
            // Gone, or here and not readable at all: there is nothing to protect.
            configIsStandIn = false
        }
        // An older copy is here and iCloud holds a newer one: never written over it. The same
        // when iCloud has taken the contents off this device since the folder was opened
        // (audit finding 47): the file it holds may be another device's newer one.
        if fm.fileExists(atPath: CloudFiles.placeholderURL(for: configURL).path)
            || (fm.fileExists(atPath: configURL.path) && CloudFiles.presence(of: configURL) != .here) {
            CloudFiles.startDownload(configURL)
            throw VaultError.settingsNotHereYet
        }
        try fm.createDirectory(at: stateFolderURL, withIntermediateDirectories: true)
        // Here, with something in it, and not readable as settings: set aside before it is
        // written over ("set aside, never delete"), so the folder's own settings can be found.
        if fm.fileExists(atPath: configURL.path), configOnDisk() == nil,
           ((try? fm.attributesOfItem(atPath: configURL.path))?[.size] as? Int ?? 0) > 0 {
            try? fm.copyItem(at: configURL, to: stateFolderURL
                .appendingPathComponent("config.json.unreadable-\(Int(Date().timeIntervalSince1970))"))
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(config).write(to: configURL, options: .atomic)
        self.config = config
    }

    public func syncStateURL(deviceID: String) -> URL {
        stateFolderURL.appendingPathComponent("sync-state-\(Self.sanitizeFileName(deviceID)).json")
    }

    /// The device's memory of the last sync. A file that is not there is a first sync and gives
    /// an empty state. A file that is there but cannot be read (still in iCloud, damaged) throws
    /// `SyncStateError`: read as empty, every link would be forgotten and the note would win
    /// over everything done in Reminders since.
    public func loadSyncState(deviceID: String) throws -> SyncState {
        let url = syncStateURL(deviceID: deviceID)
        let placeholder = CloudFiles.placeholderURL(for: url)
        if fm.fileExists(atPath: placeholder.path) {
            CloudFiles.startDownload(url)
            throw SyncStateError.notDownloaded(url.lastPathComponent)
        }
        guard fm.fileExists(atPath: url.path) else { return SyncState() }
        if CloudFiles.presence(of: url) == .away {
            CloudFiles.startDownload(url)
            throw SyncStateError.notDownloaded(url.lastPathComponent)
        }
        guard let data = try? Data(contentsOf: url) else {
            throw SyncStateError.unreadable(url.lastPathComponent)
        }
        guard let state = try? SyncState.decoder.decode(SyncState.self, from: data) else {
            throw SyncStateError.unreadable(url.lastPathComponent)
        }
        return state
    }

    /// The sync memories of other devices in the state folder, oldest first, so the app can
    /// offer to tidy the ones no device uses any more. Never lists this device's own file.
    public func otherSyncStateFiles(currentDeviceID: String) -> [SyncStateFile] {
        let own = syncStateURL(deviceID: currentDeviceID).lastPathComponent
        let names = (try? fm.contentsOfDirectory(atPath: stateFolderURL.path)) ?? []
        return names.compactMap { listed -> SyncStateFile? in
            let name = CloudFiles.realName(ofPlaceholder: listed) ?? listed
            guard let device = SyncStateFile.deviceName(fromFileName: name), name != own else { return nil }
            let url = stateFolderURL.appendingPathComponent(listed)
            let modified = (try? fm.attributesOfItem(atPath: url.path))?[.modificationDate] as? Date
            return SyncStateFile(fileName: name, deviceName: device, modifiedAt: modified, url: stateFolderURL.appendingPathComponent(name))
        }
        .sorted { ($0.modifiedAt ?? .distantPast, $0.fileName) < ($1.modifiedAt ?? .distantPast, $1.fileName) }
    }

    public func save(syncState: SyncState, deviceID: String) throws {
        try fm.createDirectory(at: stateFolderURL, withIntermediateDirectories: true)
        try SyncState.encoder.encode(syncState).write(to: syncStateURL(deviceID: deviceID), options: .atomic)
    }

    // MARK: Layout

    /// Creates the PARA folders, the Inbox note and default templates when missing.
    public func bootstrap() throws {
        try stopIfHeld()
        // Build 414: with the standard settings standing in for settings still coming from
        // iCloud, the folder names are not known. A vault that has a settings file was set up
        // long ago; making "Projects", "Areas" … beside its real folders would only add clutter.
        if configIsStandIn, Vault.contentsNotHere(configURL) { return }
        for kind in [ParaKind.project, .area, .resource, .archive, .daily, .goal] {
            if let folder = config.folder(for: kind) {
                try fm.createDirectory(at: rootURL.appendingPathComponent(folder, isDirectory: true), withIntermediateDirectories: true)
            }
        }
        try fm.createDirectory(at: templatesURL, withIntermediateDirectories: true)
        let inbox = rootURL.appendingPathComponent(config.inboxFile)
        if !CloudFiles.exists(inbox) {
            try Templates.inbox.write(to: inbox, atomically: true, encoding: .utf8)
        }
        // Only for a new folder (it has no settings file yet): a standard template he removed
        // stays removed, on every device (audit finding 48).
        for (name, content) in Templates.defaults where !CloudFiles.exists(configURL) {
            let url = templatesURL.appendingPathComponent("\(name).md")
            if !CloudFiles.exists(url) {
                try content.write(to: url, atomically: true, encoding: .utf8)
            }
        }
        if !CloudFiles.exists(configURL) {
            try save(config: config)
        }
    }

    public var templatesURL: URL { rootURL.appendingPathComponent(config.templatesFolder, isDirectory: true) }

    public func url(for relativePath: String) -> URL {
        rootURL.appendingPathComponent(relativePath)
    }

    /// Build 288: a file that is not a note (a sketch's picture or drawing), written whole.
    public func writeFile(_ data: Data, at relativePath: String) throws {
        try stopIfHeld()
        let fileURL = url(for: relativePath)
        try fm.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: fileURL, options: .atomic)
    }

    /// Build 288: such a file's bytes, or nil when it is not here (yet). A file iCloud has
    /// not sent is asked for, so a later look finds it.
    public func fileData(at relativePath: String) -> Data? {
        let fileURL = url(for: relativePath)
        if CloudFiles.isMissing(fileURL) { CloudFiles.startDownload(fileURL) }
        return try? Data(contentsOf: fileURL)
    }

    /// True when the path stays inside the vault: no `..`, no absolute path, and a `.md` file
    /// in one of the note folders (or the Inbox). Used for paths that come from outside the app.
    public func isNotePath(_ relativePath: String) -> Bool {
        let parts = relativePath.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard !relativePath.hasPrefix("/"), !parts.contains(".."), !parts.contains(""),
              relativePath.lowercased().hasSuffix(".md") else { return false }
        let standardized = url(for: relativePath).standardizedFileURL.path
        guard standardized.hasPrefix(rootURL.standardizedFileURL.path + "/") else { return false }
        return kind(forRelativePath: relativePath) != nil
    }

    public func relativePath(for url: URL) -> String? {
        let root = rootURL.path.hasSuffix("/") ? rootURL.path : rootURL.path + "/"
        let path = url.standardizedFileURL.resolvingSymlinksInPath().path
        guard path.hasPrefix(root) else { return nil }
        return String(path.dropFirst(root.count))
    }

    public func kind(forRelativePath path: String) -> ParaKind? {
        if path == config.inboxFile { return .inbox }
        guard let first = path.split(separator: "/").first.map(String.init) else { return nil }
        for kind in [ParaKind.project, .area, .resource, .archive, .daily, .goal] where config.folder(for: kind) == first {
            return kind
        }
        return nil
    }

    // MARK: Reading

    /// Every note: the Inbox first, then each PARA folder.
    ///
    /// **`cloudFetches` is how many notes this read may wait for iCloud to send** (build 261).
    /// Each wait blocks the calling thread for up to `CloudFiles.longestWait`, so the default is
    /// none, and the app's own reads (on the main thread, the first one before the first frame)
    /// pass none: a note not on this device is named in `notesWaitingForCloud`, and the app
    /// fetches it on another thread. Every try costs one whether or not the file comes, and the
    /// Inbox is under the same budget. One note that cannot be read never stops the others —
    /// the Inbox included (until 261 an Inbox iCloud had not sent emptied the whole vault).
    ///
    /// The budget is a local count, never state on this object: the sync engine reads the same
    /// vault off the main thread with a budget of its own, and a shared counter could have handed
    /// the main thread a wait.
    ///
    /// **`known` is what the caller already holds** (review round 2, hardening-17). A note in it
    /// whose file is here, current, and still carries the very date it was read with is handed
    /// back as it is, without opening the file: a re-read of 5,000 notes then costs a listing,
    /// not 5,000 reads. Everything else — new, changed, an older copy, not here — is read as
    /// before, and named in `notesReadAfresh`.
    public func allNotes(cloudFetches: Int = 0, reusing known: [Note] = []) throws -> [Note] {
        var listing = Listing(budget: max(0, cloudFetches))
        for note in known where note.modifiedAt != nil { listing.known[note.relativePath] = note }
        var result: [Note] = listNotes(kind: .inbox, into: &listing)
        for kind in [ParaKind.project, .area, .resource, .archive, .daily, .goal] {
            result.append(contentsOf: listNotes(kind: kind, into: &listing))
        }
        skippedFiles = listing.skipped
        notesWaitingForCloud = listing.waiting
        notesBeingUpdated = listing.stale
        cloudFetchesLeftAfterLastLoad = listing.budget
        notesReadAfresh = listing.fresh
        return result
    }

    /// The notes of one kind. Waits for nothing (build 261); what could not be read is added to
    /// `notesWaitingForCloud`, `skippedFiles` and `notesBeingUpdated`.
    public func notes(kind: ParaKind) throws -> [Note] {
        var listing = Listing(budget: 0)
        let found = listNotes(kind: kind, into: &listing)
        skippedFiles.append(contentsOf: listing.skipped)
        notesWaitingForCloud.append(contentsOf: listing.waiting)
        notesBeingUpdated.append(contentsOf: listing.stale)
        return found
    }

    /// What one listing has found besides notes, and how many waits it has left.
    private struct Listing {
        var budget: Int
        var waiting: [String] = []
        var skipped: [String] = []
        var stale: [String] = []
        /// What the caller already holds, by path; a note still at its date is not read again.
        var known: [String: Note] = [:]
        /// The notes that were read from their files this time.
        var fresh: [String] = []
    }

    private func listNotes(kind: ParaKind, into listing: inout Listing) -> [Note] {
        if kind == .inbox {
            let inboxURL = url(for: config.inboxFile)
            guard CloudFiles.exists(inboxURL) else { return [] }
            let presence: CloudFiles.Presence = fm.fileExists(atPath: inboxURL.path) ? CloudFiles.presence(of: inboxURL) : .away
            guard let inbox = readListed(config.inboxFile, presence: presence, at: inboxURL, into: &listing) else { return [] }
            return [inbox]
        }
        guard let folder = config.folder(for: kind) else { return [] }
        let folderURL = rootURL.appendingPathComponent(folder, isDirectory: true)
        // Hidden files are NOT skipped: a note iCloud has not sent to this device can be
        // nothing but a hidden ".Note.md.icloud" stub, and skipping those is what made a full
        // vault look empty — no files seen, so nothing even reported as unreadable (build 104).
        guard fm.fileExists(atPath: folderURL.path),
              let enumerator = fm.enumerator(at: folderURL,
                                             // Not the iCloud keys: asked for here they are fetched
                                             // for every file and then fetched again by
                                             // `presence(of:)`, which doubled the cost of a
                                             // listing (measured, review round 2).
                                             includingPropertiesForKeys: [.contentModificationDateKey, .isRegularFileKey],
                                             options: [.skipsPackageDescendants]) else { return [] }
        var result: [Note] = []
        for case let fileURL as URL in enumerator {
            let name = fileURL.lastPathComponent
            if let real = CloudFiles.realName(ofPlaceholder: name), real.lowercased().hasSuffix(".md") {
                let target = fileURL.deletingLastPathComponent().appendingPathComponent(real)
                // A stub left beside its real file (a restore can copy one in) is not a note on
                // its way: the real file is listed by itself, and naming it as waiting would
                // keep it waiting for ever (build 261's review).
                if fm.fileExists(atPath: target.path) { continue }
                guard let rel = relativePath(for: target) ?? placeholderRelativePath(of: fileURL, realName: real) else { continue }
                if let note = readListed(rel, presence: .away, into: &listing) { result.append(note) }
                continue
            }
            guard !name.hasPrefix("."), fileURL.pathExtension.lowercased() == "md",
                  (try? fileURL.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true,
                  let rel = listedRelativePath(of: fileURL) else { continue }
            if let note = readListed(rel, presence: CloudFiles.presence(of: fileURL), at: fileURL, into: &listing) {
                result.append(note)
            }
        }
        if kind == .daily {
            // Newest first; weekly notes sort by their Monday among the daily notes.
            return result.sorted { a, b in
                let da = a.dailyDate ?? a.weekRef?.monday ?? DateOnly(year: 0, month: 1, day: 1)
                let db = b.dailyDate ?? b.weekRef?.monday ?? DateOnly(year: 0, month: 1, day: 1)
                if da != db { return da > db }
                return a.isWeeklyNote && !b.isWeeklyNote
            }
        }
        return result.sorted(by: Note.byArrangedOrder)
    }

    /// The vault path of a file the listing found. The listing walks from the vault's own root,
    /// so the file's path nearly always starts with it and the answer is a cut of the string;
    /// working it out through the file system instead cost a fifth of a second for 5,000 notes
    /// (review round 2). Anything else goes the careful way.
    private func listedRelativePath(of fileURL: URL) -> String? {
        let root = rootURL.path.hasSuffix("/") ? rootURL.path : rootURL.path + "/"
        let path = fileURL.path
        if path.hasPrefix(root), !path.contains("/../"), !path.contains("/./") {
            return String(path.dropFirst(root.count))
        }
        return relativePath(for: fileURL)
    }

    /// One note found while listing (build 261). Read when its contents are here — an older copy
    /// counts, and is also named in `stale` so whole-vault writes can wait for the newer one —
    /// waited for only while the listing's budget allows, and otherwise named as still coming.
    /// A try costs one whether or not the file comes.
    ///
    /// `fileURL` is the file as the listing found it, when it is there at all: its date decides
    /// whether a note the caller already holds can be handed back unread.
    private func readListed(_ rel: String, presence: CloudFiles.Presence, at fileURL: URL? = nil,
                            into listing: inout Listing) -> Note? {
        if let fileURL {
            if presence == .here, let held = listing.known[rel],
               Self.canReuse(held, fileDate: try? fileURL.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate,
                             kind: kind(forRelativePath: rel)) {
                return held
            }
        }
        var waiting = false
        if presence == .away {
            guard listing.budget > 0 else {
                // Asked for on every listing, as before build 261, so iCloud is still asked
                // even if the background pass is held up.
                CloudFiles.startDownload(url(for: rel))
                listing.waiting.append(rel)
                return nil
            }
            listing.budget -= 1
            waiting = true
        }
        do {
            let note = try readNote(relativePath: rel, presence: presence, waitingForCloud: waiting)
            if presence == .stale { listing.stale.append(rel) }
            listing.fresh.append(rel)
            return note
        } catch {
            if presence == .away || (error as? VaultError) == .notDownloadedYet(rel) {
                listing.waiting.append(rel)
            } else {
                listing.skipped.append(rel)
            }
            return nil
        }
    }

    // MARK: Weekly notes

    public func weeklyNotePath(for week: WeekRef) -> String {
        "\(config.calendarFolder)/\(week).md"
    }

    public func weeklyNoteExists(for week: WeekRef) -> Bool {
        CloudFiles.exists(url(for: weeklyNotePath(for: week)))
    }

    /// Loads the weekly note for a week, creating it from the `Weekly` template when missing.
    public func weeklyNote(for week: WeekRef) throws -> Note {
        let path = weeklyNotePath(for: week)
        if CloudFiles.exists(url(for: path)) {
            return try loadNote(relativePath: path)
        }
        let template = (try? String(contentsOf: templatesURL.appendingPathComponent("Weekly.md"), encoding: .utf8)) ?? Templates.weekly
        let text = Templates.fill(template, title: week.title, date: week.monday)
        let note = Note(relativePath: path, kind: .daily, text: text, modifiedAt: nil)
        return try save(note)
    }

    // MARK: Daily notes

    public func dailyNotePath(for date: DateOnly) -> String {
        "\(config.calendarFolder)/\(Note.dailyFileName(for: date)).md"
    }

    public func dailyNoteExists(for date: DateOnly) -> Bool {
        CloudFiles.exists(url(for: dailyNotePath(for: date)))
    }

    /// Loads the daily note for a date, creating it from the `Daily` template when missing.
    ///
    /// `byItself` is true for what PARAGON does without his asking (the health line, a waiting
    /// line filed): while the folder's list is still coming (`isArriving`) the note is then not
    /// made, and `notDownloadedYet` says to try again (audit finding 31).
    public func dailyNote(for date: DateOnly, byItself: Bool = false) throws -> Note {
        let path = dailyNotePath(for: date)
        if CloudFiles.exists(url(for: path)) {
            return try loadNote(relativePath: path)
        }
        if byItself, isArriving { throw VaultError.notDownloadedYet(path) }
        let template = (try? String(contentsOf: templatesURL.appendingPathComponent("Daily.md"), encoding: .utf8)) ?? Templates.daily
        let text = Templates.fill(template, title: Note.dailyHeading(for: date), date: date)
        let note = Note(relativePath: path, kind: .daily, text: text, modifiedAt: nil)
        return try save(note)
    }

    /// How many notes a read **off the main thread** may wait for iCloud to send — the sync
    /// engine's. The app's own reads wait for none (build 261).
    public static let cloudFetchesPerLoad = 15
    /// What the last `allNotes(cloudFetches:)` had left of its budget, so a test can see that a
    /// try which brought nothing was still counted. Written once at the end, never read back.
    private(set) var cloudFetchesLeftAfterLastLoad = 0

    /// Notes the last listing read from an older copy while iCloud holds a newer one (build
    /// 261). They are shown, but a whole-vault write — a sync, a tag renamed everywhere, a note
    /// renamed with its links — waits until they are current, or it would write over the newer
    /// version from the old one.
    public private(set) var notesBeingUpdated: [String] = []

    /// The notes the last `allNotes` read from their files: new ones, changed ones, and every
    /// one when the caller held nothing. A note handed back unread is not in it.
    public private(set) var notesReadAfresh: [String] = []

    /// The rule for handing a held note back unread: the file carries exactly the date the note
    /// was read (or saved) with, and the note is still of the kind its folder says. A date that
    /// differs either way — newer, or older after a backup was put back — means read it.
    static func canReuse(_ held: Note, fileDate: Date?, kind: ParaKind?) -> Bool {
        guard let fileDate, let heldDate = held.modifiedAt, let kind else { return false }
        return heldDate == fileDate && held.kind == kind
    }

    /// Notes `allNotes()` could not read because iCloud has not sent them to this device yet.
    /// They are not lost and not broken: a download has been asked for and they will appear.
    public private(set) var notesWaitingForCloud: [String] = []

    /// Files `allNotes()` could not read on its last run, relative to the vault.
    public private(set) var skippedFiles: [String] = []

    /// Reads one note. **Never waits for iCloud unless `waitingForCloud` is true** (build 261),
    /// and only a listing within its budget passes true. Everything else that loads one note —
    /// a daily note opened, a capture, a re-read after a save — runs on the main thread, so a
    /// note whose contents are not here throws `notDownloadedYet` at once, after asking iCloud
    /// for it, and the caller says "still coming".
    public func loadNote(relativePath: String, waitingForCloud: Bool = false) throws -> Note {
        let fileURL = url(for: relativePath)
        let presence: CloudFiles.Presence
        if fm.fileExists(atPath: fileURL.path) {
            presence = CloudFiles.presence(of: fileURL)
        } else {
            // Only an iCloud placeholder is there. That is not "no note" (build 104).
            guard CloudFiles.exists(fileURL) else { throw VaultError.noteNotFound(relativePath) }
            presence = .away
        }
        return try readNote(relativePath: relativePath, presence: presence, waitingForCloud: waitingForCloud)
    }

    private func readNote(relativePath: String, presence: CloudFiles.Presence, waitingForCloud: Bool) throws -> Note {
        let fileURL = url(for: relativePath)
        if presence == .away {
            CloudFiles.startDownload(fileURL)
            // Not even a plain read without leave to wait: where such a file is kept under its
            // own name, the plain read is itself the wait.
            if !waitingForCloud { throw VaultError.notDownloadedYet(relativePath) }
        }
        let data: Data
        do {
            data = try CloudFiles.read(fileURL, waitingUpTo: waitingForCloud ? CloudFiles.longestWait : 0)
        } catch {
            // "Still coming" is the truth, and it is what the caller shows (build 105).
            if presence == .away || CloudFiles.isMissing(fileURL) { throw VaultError.notDownloadedYet(relativePath) }
            throw error
        }
        guard let (text, guessed) = Self.decode(data) else { throw VaultError.unreadable(relativePath) }
        let modified = try? fileURL.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
        let kind = kind(forRelativePath: relativePath) ?? .resource
        var note = Note(relativePath: relativePath, kind: kind, text: text, modifiedAt: modified)
        note.isOnlyForReading = guessed
        if Self.startsWithByteOrderMark(data) { note.hasByteOrderMark = true }
        if NoteWriteLog.log(for: rootURL) != nil { note.readMark.print = NoteWrite.print(data) }
        return note
    }

    /// The vault path a placeholder stands for. Worked out from the folder, because the file
    /// itself does not exist yet and an unresolved path does not match the vault's own root.
    private func placeholderRelativePath(of placeholder: URL, realName: String) -> String? {
        guard let folder = relativePath(for: placeholder.deletingLastPathComponent()) else { return nil }
        return folder.isEmpty ? realName : "\(folder)/\(realName)"
    }

    /// The three bytes some Windows programs put before UTF-8 text. Reading the text drops them.
    static func startsWithByteOrderMark(_ data: Data) -> Bool { data.starts(with: [0xEF, 0xBB, 0xBF]) }

    /// UTF-8 first, then UTF-16 with a byte-order mark, then Windows Latin text.
    static func decodeText(_ data: Data) -> String? { decode(data)?.text }

    /// `guessed` is true for the last of the three, which takes any letters for its own, and for
    /// a UTF-8 text cut off inside its last letter: read as what it is, that letter marked.
    static func decode(_ data: Data) -> (text: String, guessed: Bool)? {
        if let s = String(data: data, encoding: .utf8) { return (s, false) }
        if data.starts(with: [0xFF, 0xFE]) || data.starts(with: [0xFE, 0xFF]), let s = String(data: data, encoding: .utf16) { return (s, false) }
        if isUTF8CutShort(data) { return (String(decoding: data, as: UTF8.self), true) }
        return String(data: data, encoding: .windowsCP1252).map { ($0, true) }
    }

    /// UTF-8 but for one broken letter at the very end. Only when the text shows that it is
    /// UTF-8: another letter outside plain English in it, or more than one byte of the broken
    /// one. A single odd byte after plain English may as well be an "é" of the older kind.
    private static func isUTF8CutShort(_ data: Data) -> Bool {
        var bytes = Array(data)
        while let last = bytes.last, last == 10 || last == 13 || last == 32 { bytes.removeLast() }
        for cut in 1...3 where bytes.count > cut {
            guard let lead = bytes.suffix(cut).first, (0xC2...0xF4).contains(lead),
                  bytes.suffix(cut - 1).allSatisfy({ (0x80...0xBF).contains($0) }) else { continue }
            let whole = bytes.dropLast(cut)
            guard String(bytes: whole, encoding: .utf8) != nil else { continue }
            return cut > 1 || whole.contains { $0 >= 0x80 }
        }
        return false
    }

    /// The file's current modification date, or nil when it does not exist.
    public func modificationDate(of relativePath: String) -> Date? {
        try? url(for: relativePath).resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
    }

    /// Build 330 (the advisors' data-safety finding): renaming, archiving and deleting write the
    /// copy in hand somewhere else and then remove the file. When the file is newer than that
    /// copy (another device's edit arrived a moment ago and the list has not been read again),
    /// removing it would throw the newer words away without a word. So these three stop here
    /// with `modifiedOnDisk`, exactly as `save` does, and the caller reads the note again.
    func stopIfNewerOnDisk(_ note: Note) throws {
        try stopIfHeld()
        if let loaded = note.modifiedAt, let onDisk = modificationDate(of: note.relativePath),
           Vault.isAnotherVersion(onDisk: onDisk, loaded: loaded) {
            throw VaultError.modifiedOnDisk(note.relativePath)
        }
    }

    /// Whether the file on disk is not the one the note was read from (build 414).
    ///
    /// Until then only a file **newer** by more than a second counted. But the date a file
    /// carries is the writing device's clock: a version from a device whose clock runs behind,
    /// or a note put back from a backup, arrives with an **older** date — and was written over
    /// without a word in the seconds before the next re-read. Any other date is another
    /// version; the one second allows for disks that keep whole seconds only.
    static func isAnotherVersion(onDisk: Date, loaded: Date) -> Bool {
        abs(onDisk.timeIntervalSince(loaded)) > 1.0
    }

    // MARK: Writing

    /// Writes the note. When the file on disk is newer than the copy the note was loaded from
    /// (another device, another editor), nothing is written and `modifiedOnDisk` is thrown, so
    /// the caller can reload and merge instead of overwriting. Returns the note with the new
    /// modification date, which callers should keep so their next save is accepted.
    @discardableResult
    public func save(_ note: Note, force: Bool = false) throws -> Note {
        try stopIfHeld()
        guard !note.isOnlyForReading else { throw VaultError.onlyForReading(note.displayTitle) }
        let fileURL = url(for: note.relativePath)
        if !force, let loaded = note.modifiedAt, let onDisk = modificationDate(of: note.relativePath),
           Vault.isAnotherVersion(onDisk: onDisk, loaded: loaded) {
            throw VaultError.modifiedOnDisk(note.relativePath)
        }
        // Audit 24c: a note that was read from a file (it carries that file's date) and whose
        // file is no longer there was renamed, archived or removed elsewhere, or iCloud holds it
        // as a placeholder. Writing it here would bring the old note back beside the new one. A
        // new note carries no date.
        if !force, note.modifiedAt != nil, !fm.fileExists(atPath: fileURL.path) {
            throw VaultError.modifiedOnDisk(note.relativePath)
        }
        try fm.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let written = Data(note.fileText.utf8)
        // Build 426 (VAULT-1): "written from that text", for the day iCloud holds two versions.
        // Only when the file still is the text this note was read from.
        let log = NoteWriteLog.log(for: rootURL)
        if let log, let read = note.readMark.print, let base = try? CloudFiles.read(fileURL, waitingUpTo: 0), NoteWrite.print(base) == read {
            log.note(path: note.relativePath, written: written, base: base,
                     baseAt: modificationDate(of: note.relativePath), joins: note.readMark.joins, joinsAt: note.readMark.joinsAt)
        }
        try note.fileText.write(to: fileURL, atomically: true, encoding: .utf8)
        var saved = note
        saved.readMark = ReadMark(print: log == nil ? nil : NoteWrite.print(written))
        saved.modifiedAt = modificationDate(of: note.relativePath) ?? Date()
        return saved
    }

    /// Writes the note's text next to the original as "<name> (conflict yyyy-MM-dd HHmm).md",
    /// for the case where both sides changed. Returns the new note. **Never written over another
    /// copy** (review round 3): a second one in the same minute gets " 2", " 3" … after the time,
    /// as `keepParkedCopies` does; a name already holding the very same words is that copy.
    @discardableResult
    public func saveConflictCopy(of note: Note, at date: Date = Date()) throws -> Note {
        var number = 1
        while true {
            let path = Self.conflictCopyPath(for: note.relativePath, at: date, number: number)
            if !CloudFiles.exists(url(for: path)) {
                var copy = note
                copy.relativePath = path
                copy.modifiedAt = nil
                copy.isOnlyForReading = false  // a new file of its own
                return try save(copy, force: true)
            }
            if let there = try? loadNote(relativePath: path), there.text == note.text { return there }
            number += 1
        }
    }

    /// Creates a note from the kind's template (if present) or a minimal frontmatter block.
    /// `tags` is its own parameter rather than one more `extraFrontmatter` pair because a
    /// tag list is a list: `extraFrontmatter` writes a string, and "travel, work" written as
    /// a string is one tag called "travel, work". An empty list writes nothing at all, so a
    /// template's own `tags:` line survives when no tag was chosen.
    public func createNote(kind: ParaKind, title: String, extraFrontmatter: [(String, String)] = [],
                           tags: [String] = [], template: String? = nil, taskLines: [String] = []) throws -> Note {
        // Build 420: one line before it goes into the template's `title:` line and the heading.
        let cleanTitle = Frontmatter.oneLine(title.trimmingCharacters(in: .whitespacesAndNewlines))
        guard kind != .daily, let folder = config.folder(for: kind) else { throw VaultError.invalidTitle }
        // The file's name may be a shortened form of a very long title; the title itself is
        // written whole into `title:` below, which is what lists and `[[links]]` go by.
        let fileName = try freeFileName(forTitle: cleanTitle, inFolder: folder)
        let relativePath = "\(folder)/\(fileName).md"

        var text = template.flatMap { templateText(named: $0) } ?? templateText(for: kind) ?? Templates.minimal(kind: kind)
        text = Templates.fill(text, title: cleanTitle, date: DateOnly.today())
        if !text.hasSuffix("\n") { text += "\n" }
        var note = Note(relativePath: relativePath, kind: kind, text: text, modifiedAt: nil)
        note.frontmatter.set("title", cleanTitle)
        if note.frontmatter.string("type") == nil { note.frontmatter.set("type", kind.frontmatterType) }
        if note.frontmatter.string("created") == nil { note.frontmatter.set("created", DateOnly.today().description) }
        for (key, value) in extraFrontmatter { note.frontmatter.set(key, value) }
        // Build 421: every project is born with its hidden id. Always a new one: an `id:` line
        // that stands in a template (or came in with `extraFrontmatter`) would be one id for
        // every project made from it.
        if kind == .project { note.frontmatter.set(ProjectID.key, ProjectID.make()) }
        let cleanTags = TagName.cleaned(tags)
        if !cleanTags.isEmpty { note.frontmatter.set("tags", list: cleanTags) }
        // In the same write as the note itself, so there is never a note without them.
        note.appendTaskBlock(taskLines)
        return try save(note)
    }

    public func templateText(for kind: ParaKind) -> String? {
        let name: String
        switch kind {
        case .project: name = "Project"
        case .area: name = "Area"
        case .resource: name = "Resource"
        case .daily: name = "Daily"
        case .goal: name = "Goal"
        case .inbox, .archive: return nil
        }
        return try? String(contentsOf: templatesURL.appendingPathComponent("\(name).md"), encoding: .utf8)
    }

    /// Moves a note into the Archive folder (keeping its original folder as a sub-folder) and marks it archived.
    @discardableResult
    /// Renames a note: its `title:`, its own `# Heading` when that still said the old title,
    /// and the file itself. References in other notes are the caller's to update
    /// (`Note.retargeting(_:to:)`), because that touches files this one knows nothing about.
    public func rename(_ note: Note, to newTitle: String, idToWrite: String? = nil) throws -> Note {
        let clean = Frontmatter.oneLine(newTitle.trimmingCharacters(in: .whitespacesAndNewlines))  // build 420
        guard !clean.isEmpty, note.kind != .inbox, note.kind != .daily else {
            throw VaultError.invalidTitle
        }
        try stopIfNewerOnDisk(note)
        // Build 421: the project's id is written in this same write, worked out from where it
        // was before the rename, so it is the id every device already goes by. A conflict
        // copy that is renamed becomes a note of its own and gets a new one.
        var renamed = note.withProjectIDWritten(asNewNote: note.isConflictCopy, taking: idToWrite)
            .headingRenamed(from: note.displayTitle, to: clean)
        renamed.frontmatter.set("title", clean)

        let folder = (note.relativePath as NSString).deletingLastPathComponent
        let fileName = try freeFileName(forTitle: clean, inFolder: folder, replacing: note.relativePath)
        let target = folder.isEmpty ? "\(fileName).md" : "\(folder)/\(fileName).md"
        guard target != note.relativePath else { return try save(renamed) }
        if isSameFile(target, note.relativePath) {
            // Only capitals changed ("Trip" -> "TRIP") on a disk that takes both spellings for
            // one file: the target "exists" because it is this very note. The words are saved
            // where the file is, then the file is given its new spelling in one step.
            var moved = renamed
            moved.relativePath = target
            renamed.frontmatter = moved.rememberingFormerPath(note.relativePath).frontmatter  // build 407
            var saved = try save(renamed)
            try respell(note.relativePath, as: target)
            saved.relativePath = target
            return saved
        }
        renamed.relativePath = target
        // Build 407: a project remembers its old path, so a Steward wish linked by path follows it.
        renamed = renamed.rememberingFormerPath(note.relativePath)
        return try moveThenWrite(renamed, from: note.relativePath)
    }

    /// Moves a note's file to `note.relativePath` and writes the note's words into it there
    /// (build 414).
    ///
    /// Until then a rename or an archive **wrote a new file and removed the old one**. To
    /// iCloud that is a delete and an unrelated new file: a change made to the note on another
    /// device while it was offline had nothing to land on and brought the old note back as a
    /// second one, and an app stopped between the two steps left the note twice. A move keeps
    /// it one file all the way. Stopped between the move and the write, the note is whole
    /// under its new name with its old words; when the write fails the file goes back.
    func moveThenWrite(_ note: Note, from oldPath: String) throws -> Note {
        let from = url(for: oldPath), to = url(for: note.relativePath)
        try fm.createDirectory(at: to.deletingLastPathComponent(), withIntermediateDirectories: true)
        try fm.moveItem(at: from, to: to)
        do {
            var moved = note
            moved.modifiedAt = nil
            return try save(moved, force: true)
        } catch {
            try? fm.moveItem(at: to, to: from)
            throw error
        }
    }

    /// The file name (without ".md") a note with this title gets in `folder`.
    ///
    /// A name that is free is used as it is. A taken name throws `noteAlreadyExists`, as it
    /// always did — unless the name is a **shortened** one (a title too long for a file name):
    /// two different long titles can shorten to the same words, so the next one gets " 2",
    /// " 3" … and only a note that really carries the same title is "already there".
    /// `current` is the note being renamed: its own file never counts as taken, including
    /// under another spelling of its capitals.
    func freeFileName(forTitle title: String, inFolder folder: String, replacing current: String? = nil) throws -> String {
        let base = Self.sanitizeFileName(title)
        guard !base.isEmpty else { throw VaultError.invalidTitle }
        let shortened = base != Self.sanitizeFileName(title, maxBytes: .max)
        func path(_ name: String) -> String { folder.isEmpty ? "\(name).md" : "\(folder)/\(name).md" }
        var name = base
        var n = 2
        while true {
            let candidate = path(name)
            if let current, candidate == current || isSameFile(candidate, current) { return name }
            if !CloudFiles.exists(url(for: candidate)) { return name }
            guard shortened, n < 1000,
                  let there = try? loadNote(relativePath: candidate),
                  there.title.caseInsensitiveCompare(title) != .orderedSame else {
                throw VaultError.noteAlreadyExists(candidate)
            }
            name = "\(base) \(n)"
            n += 1
        }
    }

    /// True when two different spellings name one and the same file on disk — "Trip.md" and
    /// "TRIP.md" on an ordinary Mac or iPhone disk. On a disk that tells capitals apart they
    /// are two files, and this is false.
    func isSameFile(_ a: String, _ b: String) -> Bool {
        guard a != b else { return true }
        func identity(_ path: String) -> NSObjectProtocol? {
            (try? url(for: path).resourceValues(forKeys: [.fileResourceIdentifierKey]))?.fileResourceIdentifier
        }
        guard let ia = identity(a), let ib = identity(b) else { return false }
        return ia.isEqual(ib)
    }

    /// Gives a file another spelling of the same name. The system's own rename does this in one
    /// step; where it will not, the file goes by way of a temporary name and comes back if the
    /// second step fails.
    private func respell(_ old: String, as new: String) throws {
        let from = url(for: old), to = url(for: new)
        if Darwin.rename(from.path, to.path) == 0 { return }
        let parked = from.deletingLastPathComponent().appendingPathComponent(".renaming-\(UUID().uuidString).md")
        try fm.moveItem(at: from, to: parked)
        do {
            try fm.moveItem(at: parked, to: to)
        } catch {
            try? fm.moveItem(at: parked, to: from)
            throw error
        }
    }

    public func archive(_ note: Note) throws -> Note {
        guard note.kind != .archive, note.kind != .inbox, note.kind != .daily else { return note }
        try stopIfNewerOnDisk(note)
        // Build 421: the id is written in the archive's own write, from the place it had.
        var archived = note.withProjectIDWritten()
        // Build 272: an ending is a fact about the note, and archiving only puts it away. A
        // note that is Done, Missed or Dropped keeps its `status:` line (whatever spelling it
        // has) and its `ended:` day; before this, `status: archived` replaced the word, so an
        // archived Done project stopped counting for its goal and lost the day it ended. Any
        // other status (active, on hold, none) is written as `archived`, as it always was.
        if !note.noteStatus.isEnded {
            archived.frontmatter.set("status", NoteStatus.archived.rawValue)
        }
        archived.frontmatter.set("archived", DateOnly.today().description)
        archived.frontmatter.set("sync", "false")
        var target = "\(config.archiveFolder)/\(note.relativePath)"
        if CloudFiles.exists(url(for: target)) {
            // An older note with the same name is already archived; keep both.
            let base = String(target.dropLast(3))
            target = "\(base) (archived \(DateOnly.today())).md"
            var n = 2
            while CloudFiles.exists(url(for: target)) {
                target = "\(base) (archived \(DateOnly.today()) \(n)).md"
                n += 1
            }
        }
        archived.relativePath = target
        archived = archived.rememberingFormerPath(note.relativePath)  // build 407 (still kind project here)
        archived.kind = .archive
        // Build 414: moved, not written anew and removed (see `moveThenWrite`).
        _ = try moveThenWrite(archived, from: note.relativePath)
        archived.modifiedAt = nil
        return archived
    }

    public func delete(_ note: Note) throws {
        try fm.removeItem(at: url(for: note.relativePath))
    }

    /// Moves the note's file to the system Trash, so a mistake can be undone in Finder.
    /// Falls back to deleting where the Trash is not available.
    /// Puts a note in the vault's own Deleted folder, from where it can be put back.
    /// It used to go to the system Trash, which the phone has no equivalent of: there the
    /// file was simply removed, and iCloud then took it off the Mac as well.
    public func trash(_ note: Note) throws {
        try moveToDeleted(note)
    }

    /// The longest file name (before ".md") a title is given, in bytes. A disk allows 255 for
    /// the whole name; the rest is room for what gets added later: ".md", " (conflict
    /// 2026-11-12 0930)", " (archived 2026-11-12 2)", the Deleted folder's time stamp in front,
    /// and iCloud's own ".….icloud" around a file it has not sent.
    public static let longestFileNameBytes = 180

    /// A title as a file name: no characters a disk refuses, and (build 308, hardening-18) no
    /// longer than a disk allows — a 360-letter title used to fail with "invalid file name".
    /// The cut falls between whole characters, never inside an accent or an emoji. The full
    /// title is not lost: it is the note's `title:` line.
    public static func sanitizeFileName(_ title: String, maxBytes: Int = longestFileNameBytes) -> String {
        let forbidden = CharacterSet(charactersIn: "/\\:*?\"<>|\n\r\t").union(.controlCharacters)
        let cleaned = title.unicodeScalars.map { forbidden.contains($0) ? " " : Character($0) }
        let edges = CharacterSet(charactersIn: ". ")
        let whole = String(cleaned).split(separator: " ").joined(separator: " ").trimmingCharacters(in: edges)
        guard whole.utf8.count > maxBytes || whole.decomposedStringWithCanonicalMapping.utf8.count > maxBytes else { return whole }
        var kept = ""
        var bytes = 0
        for character in whole {
            // Counted in the longer of the two ways a disk may store an accented letter.
            let piece = String(character)
            let size = max(piece.utf8.count, piece.decomposedStringWithCanonicalMapping.utf8.count)
            if bytes + size > maxBytes { break }
            kept.append(character)
            bytes += size
        }
        return kept.trimmingCharacters(in: edges)
    }
}
