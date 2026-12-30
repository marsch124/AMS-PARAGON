import Foundation

/// Which file text a note was read from (`NoteWrite.print`). Not part of what a note *is*: two
/// notes are equal whatever they were read from.
struct ReadMark: Equatable, Sendable {
    var print: String?
    /// Set by `Vault.join`: the parked text that goes into the note with this save.
    var joins: Data?
    var joinsAt: Date?
    static func == (lhs: ReadMark, rhs: ReadMark) -> Bool { true }
}

/// Build 426: what this device wrote, for the other devices, and the texts it started from, for
/// itself.
///
/// - `.ams-para/note-writes/<device>-<0…f>.json` holds this device's `NoteWrite` lines. Only this
///   device writes its files, so iCloud never has two versions of them. Older builds ignore them.
/// - The texts stay on this device (`localFolder`), the newest of each note only.
///
/// One per notes folder, found by the folder (`log(for:)`), because the sync, the re-read and the
/// screen each have a `Vault` of their own.
public final class NoteWriteLog: @unchecked Sendable {
    public static let folderName = "note-writes"
    /// A note larger than this gets no records: a copy is made for it, as before.
    static let largest = 1_000_000
    static let writesPerNote = 60, writesPerFile = 240, textsPerNote = 40, newestTexts = 12
    /// How long a version is waited for whose records are not here yet.
    public static let longestWait: TimeInterval = 600

    private static let registryLock = NSLock()
    private static var registry: [String: NoteWriteLog] = [:]

    /// Called when a notes folder is opened. The same folder and device keep their log.
    @discardableResult
    public static func use(deviceID: String, root: URL, localFolder: URL) -> NoteWriteLog {
        let key = root.standardizedFileURL.resolvingSymlinksInPath().path
        registryLock.lock()
        defer { registryLock.unlock() }
        if let known = registry[key], known.device == Vault.sanitizeFileName(deviceID), known.localFolder == localFolder { return known }
        let log = NoteWriteLog(deviceID: deviceID, root: root, localFolder: localFolder)
        registry[key] = log
        return log
    }

    public static func log(for root: URL) -> NoteWriteLog? {
        registryLock.lock()
        defer { registryLock.unlock() }
        return registry[root.path]
    }

    public static func forget(root: URL) {
        registryLock.lock()
        defer { registryLock.unlock() }
        registry[root.standardizedFileURL.resolvingSymlinksInPath().path] = nil
    }

    let device: String
    let localFolder: URL
    private let sharedFolder: URL
    private let lock = NSLock()
    private var own: [String: [NoteWrite]] = [:]

    init(deviceID: String, root: URL, localFolder: URL) {
        device = Vault.sanitizeFileName(deviceID)
        self.localFolder = localFolder
        sharedFolder = root.standardizedFileURL.resolvingSymlinksInPath()
            .appendingPathComponent(Vault.stateFolderName, isDirectory: true)
            .appendingPathComponent(Self.folderName, isDirectory: true)
    }

    /// The same short name for a path on every device, whichever way "é" is written.
    static func name(of path: String) -> String {
        String(NoteWrite.print(path.precomposedStringWithCanonicalMapping).prefix(12))
    }

    // MARK: Writing

    /// Called just before `written` replaces `base` in the note's file. A record without its
    /// write does no harm; a write without its record only means a copy instead of a merge.
    func note(path: String, written: Data, base: Data, baseAt: Date?, joins: Data? = nil, joinsAt: Date? = nil) {
        guard written != base, written.count <= Self.largest, base.count <= Self.largest else { return }
        let name = Self.name(of: path)
        let record = NoteWrite(note: name, written: NoteWrite.print(written), base: NoteWrite.print(base),
                               joined: joins.map { NoteWrite.print($0) }, at: Date(), baseAt: baseAt, joinedAt: joinsAt)
        lock.lock()
        defer { lock.unlock() }
        hold(base, as: record.base, of: name)
        hold(written, as: record.written, of: name)
        // The other device goes on from its own text, so that is the shared one next time.
        if let joins, let print = record.joined { hold(joins, as: print, of: name) }
        thinOut(name)
        let file = "\(device)-\(name.prefix(1)).json"
        var all = own[file] ?? Self.read(sharedFolder.appendingPathComponent(file)) ?? []
        all.append(record)
        Self.shorten(&all, of: name)
        if all.count > Self.writesPerFile { all.removeFirst(all.count - Self.writesPerFile) }
        own[file] = all
        try? FileManager.default.createDirectory(at: sharedFolder, withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(all) { try? data.write(to: sharedFolder.appendingPathComponent(file), options: .atomic) }
    }

    /// Keeps a note's list short without losing the way back. The editor saves at every pause in
    /// typing, so a long stretch is told in steps of ten minutes, the same steps `tooMany` keeps
    /// the texts of; the newest saves stay one by one.
    static func shorten(_ all: inout [NoteWrite], of name: String, most: Int = writesPerNote, newest: Int = newestTexts, step: TimeInterval = 600) {
        let mine = all.indices.filter { all[$0].note == name }
        guard mine.count > most else { return }
        for (one, next) in zip(mine, mine.dropFirst()).dropLast(newest) {
            let a = all[one], b = all[next]
            guard b.base == a.written, a.joined == nil, b.joined == nil, b.written != a.base,
                  let from = a.baseAt, let made = a.at, let read = b.baseAt, abs(read.timeIntervalSince(made)) < ParkedRule.sameMoment,
                  made.timeIntervalSince(from) < step else { continue }
            all[next] = NoteWrite(note: name, written: b.written, base: a.base, at: b.at, baseAt: a.baseAt)
            all.remove(at: one)
            return
        }
        if let first = mine.first { all.remove(at: first) }
    }

    private static func read(_ url: URL) -> [NoteWrite]? {
        guard !CloudFiles.isMissing(url), let data = try? CloudFiles.read(url, waitingUpTo: 0) else { return nil }
        return try? JSONDecoder().decode([NoteWrite].self, from: data)
    }

    // MARK: Reading

    /// Every device's records of one note. A file iCloud has not brought yet is asked for.
    func records(of path: String) -> [NoteWrite] {
        let name = Self.name(of: path), ending = "-\(name.prefix(1)).json"
        var found: [NoteWrite] = []
        for listed in (try? FileManager.default.contentsOfDirectory(atPath: sharedFolder.path)) ?? [] {
            let real = CloudFiles.realName(ofPlaceholder: listed) ?? listed
            guard real.hasSuffix(ending) else { continue }
            let url = sharedFolder.appendingPathComponent(real)
            if CloudFiles.presence(of: url) != .here || real != listed { CloudFiles.startDownload(url) }
            found += (Self.read(url) ?? []).filter { $0.note == name }
        }
        return found
    }

    func text(_ print: String, of path: String) -> String? {
        guard let data = try? Data(contentsOf: textURL(print, of: Self.name(of: path))), NoteWrite.print(data) == print else { return nil }
        return String(data: data, encoding: .utf8)
    }

    // MARK: The texts kept on this device

    /// One folder per note: a save lists only its own note's texts, however many notes there are.
    private func textFolder(_ name: String) -> URL { localFolder.appendingPathComponent(name, isDirectory: true) }
    private func textURL(_ print: String, of name: String) -> URL { textFolder(name).appendingPathComponent("\(print).txt") }

    /// How long a text is kept. A version older than this gets a copy.
    public static let textsLast: TimeInterval = 30 * 86_400

    /// Once at each opening, off the main thread: texts nobody needs any more go, also those of
    /// notes that were removed and of folders no longer used.
    public static func clearOldTexts(in folder: URL, now: Date = Date()) {
        let fm = FileManager.default
        for place in (try? fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? [] where place.hasDirectoryPath {
            let files = (try? fm.contentsOfDirectory(at: place, includingPropertiesForKeys: [.contentModificationDateKey])) ?? []
            var left = files.count
            for file in files where file.pathExtension == "txt" {
                let date = (try? file.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? now
                if now.timeIntervalSince(date) > textsLast, (try? fm.removeItem(at: file)) != nil { left -= 1 }
            }
            // `rmdir` takes an empty folder only, so a text written this moment is safe.
            if left == 0 { rmdir(place.path) }
        }
    }

    /// The note is removed for good: its texts go with it.
    func forgetTexts(of path: String) {
        lock.lock()
        defer { lock.unlock() }
        try? FileManager.default.removeItem(at: textFolder(Self.name(of: path)))
    }

    private func makeLocalFolder() {
        guard !FileManager.default.fileExists(atPath: localFolder.path) else { return }
        try? FileManager.default.createDirectory(at: localFolder, withIntermediateDirectories: true)
        // Not in the device's own backup: on a restored device these texts prove nothing.
        var folder = localFolder, values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? folder.setResourceValues(values)
    }

    private func hold(_ data: Data, as print: String, of name: String) {
        let url = textURL(print, of: name)
        if FileManager.default.fileExists(atPath: url.path) {
            // Used again, so it is new again.
            try? FileManager.default.setAttributes([.modificationDate: Date()], ofItemAtPath: url.path)
            return
        }
        makeLocalFolder()
        try? FileManager.default.createDirectory(at: textFolder(name), withIntermediateDirectories: true)
        try? data.write(to: url, options: .atomic)
    }

    /// The newest texts of a note stay, and of the older ones one for every ten minutes: a long
    /// stretch of typing must not push out the text the other device last saw.
    private func thinOut(_ name: String) {
        let fm = FileManager.default
        let files = ((try? fm.contentsOfDirectory(at: textFolder(name), includingPropertiesForKeys: [.contentModificationDateKey])) ?? [])
            .map { ($0, (try? $0.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast) }
        for url in Self.tooMany(files) { try? fm.removeItem(at: url) }
    }

    static func tooMany(_ files: [(URL, Date)]) -> [URL] {
        guard files.count > newestTexts else { return [] }
        let sorted = files.sorted { $0.1 < $1.1 }
        var gone: [URL] = [], stays: [URL] = []
        var last: Date?
        for (url, date) in sorted.dropLast(newestTexts) {
            if let last, date.timeIntervalSince(last) < 600 { gone.append(url) } else {
                stays.append(url)
                last = date
            }
        }
        if stays.count > textsPerNote - newestTexts { gone += stays.prefix(stays.count - (textsPerNote - newestTexts)) }
        return gone
    }

    // MARK: Waiting for a record

    private var waitsURL: URL { localFolder.appendingPathComponent("waits.json") }

    /// True while a parked version should be left alone, because its records may still come.
    /// Counted from the first time this device saw it, also when PARAGON was closed in between.
    func waits(for parked: String, of path: String, now: Date) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        var seen = (try? Data(contentsOf: waitsURL)).flatMap { try? JSONDecoder().decode([String: Date].self, from: $0) } ?? [:]
        let key = "\(Self.name(of: path))-\(parked)"
        if let first = seen[key], first <= now { return now.timeIntervalSince(first) < Self.longestWait }
        seen = seen.filter { now.timeIntervalSince($0.value) < 30 * 86_400 }
        seen[key] = now
        makeLocalFolder()
        // It cannot be remembered: it would be waited for without an end.
        guard let data = try? JSONEncoder().encode(seen), (try? data.write(to: waitsURL, options: .atomic)) != nil else { return false }
        return true
    }
}

extension Vault {
    /// What became of one parked version.
    enum Joined: Equatable {
        /// Both versions are in the note now.
        case joined
        case nothingNew
        /// Left as it is; asked about again.
        case wait
        /// It goes into a copy beside the note, as before.
        case copy
    }

    /// Puts a parked version into its note when that is certain (`ParkedRule`).
    /// `mayWait` false: the folder is about to be moved, so nothing may stay behind.
    func join(parked: Data, writtenAt: Date? = nil, into path: String, mayWait: Bool = true, now: Date = Date()) -> Joined {
        guard let log = NoteWriteLog.log(for: rootURL) else { return .copy }
        let fileURL = url(for: path)
        let parkedPrint = NoteWrite.print(parked)
        func waitOrCopy() -> Joined { mayWait && log.waits(for: parkedPrint, of: path, now: now) ? .wait : .copy }
        guard let kept = try? Data(contentsOf: fileURL) else { return waitOrCopy() }
        if kept == parked { return .nothingNew }
        guard kept.count <= NoteWriteLog.largest, parked.count <= NoteWriteLog.largest,
              let keptText = String(data: kept, encoding: .utf8), let parkedText = String(data: parked, encoding: .utf8) else { return .copy }
        let keptPrint = NoteWrite.print(kept)

        guard case .proven(let common) = ParkedRule.base(kept: keptPrint, parked: parkedPrint, keptAt: modificationDate(of: path),
                                                              parkedAt: writtenAt, records: log.records(of: path)) else { return waitOrCopy() }
        let base = common == keptPrint ? keptText : common == parkedPrint ? parkedText : log.text(common, of: path)
        // Proven, but the text is on another device: that one can put them together.
        guard let base else { return waitOrCopy() }
        switch ParkedRule.settle(base: base, kept: keptText, parked: parkedText) {
        case .nothingNew: return .nothingNew
        case .keepCopy: return .copy
        case .merged(let text):
            // Written a moment ago: whoever is at it goes first. `save` lets two writes within a
            // second of each other pass, and one would be lost.
            if let date = modificationDate(of: path), abs(now.timeIntervalSince(date)) < 5 { return mayWait ? .wait : .copy }
            // From here on a "not now" ends after ten minutes like every other one.
            guard var note = try? loadNote(relativePath: path), note.readMark.print == keptPrint else { return waitOrCopy() }
            guard !note.isOnlyForReading else { return .copy }
            note.text = text
            guard note.fileText == text else { return .copy }
            guard (try? Data(contentsOf: fileURL)) == kept else { return waitOrCopy() }
            note.readMark.joins = parked
            note.readMark.joinsAt = writtenAt
            guard (try? save(note)) != nil, (try? Data(contentsOf: fileURL)) == Data(text.utf8) else { return waitOrCopy() }
            return .joined
        }
    }
}
