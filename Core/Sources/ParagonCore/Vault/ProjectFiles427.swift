import Foundation

/// Build 427: **a folder per project.** Files and scans of any kind lie together in
/// `Project Files/<name>` at the top of the notes folder, so they are the same on every device
/// and can be opened in Files and Finder.
///
/// - **Outside the kind folders** (Projects, Areas …): a `.md` file put into it is a file, never
///   a note.
/// - **Named once**, from the project's title, at its first use, and written into the project's
///   frontmatter as `files: Project Files/Kitchen`. It is never moved or renamed after that, not
///   when the project is renamed, archived, removed or put back, also not by an older build.
/// - **The folder is the list.** What lies in it is shown under Material; nothing is written
///   into the note for a file, so a file dropped in with Finder is there too.
public enum ProjectFiles {
    public static let rootFolder = "Project Files"
    /// The frontmatter key.
    public static let key = "files"
    /// The start of the name a file has while it is being copied in.
    public static let unfinishedPrefix = ".paragon-adding-"

    /// The place a `files:` line names, when it is one PARAGON wrote: one folder straight inside
    /// `Project Files`. Anything else (his own words, a list, a way out of the notes folder) is
    /// not a place.
    public static func cleaned(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespaces) else { return nil }
        let parts = value.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 2, parts[0] == rootFolder, !parts[1].isEmpty, !parts[1].hasPrefix("."),
              !parts[1].contains("\\") else { return nil }
        return value
    }

    /// One name for the folder: free of what other projects have.
    ///
    /// `claimed`: the places of all other projects, archived and removed ones too. `onDisk`: the
    /// folders that stand there. One that nobody claims and that `mayTake` allows (new or empty)
    /// is taken over: it is this project's own, made on another device whose note has not
    /// arrived yet. Only the folder of the wanted name is ever looked into.
    public static func newPlace(title: String, claimed: Set<String>, onDisk: Set<String>,
                                mayTake: (String) -> Bool = { _ in false }) -> String {
        func fold(_ s: String) -> String { s.precomposedStringWithCanonicalMapping.lowercased() }
        // Room for " 2" behind the longest name a disk takes.
        var base = Vault.sanitizeFileName(title, maxBytes: 200)
        if base.isEmpty { base = "Project" }
        let taken = Set(claimed.map(fold))
        let there = Set(onDisk.map(fold))
        var name = base, n = 2
        while taken.contains(fold("\(rootFolder)/\(name)")) || (there.contains(fold(name)) && !mayTake(name)) {
            name = "\(base) \(n)"
            n += 1
        }
        return "\(rootFolder)/\(name)"
    }

    /// One thing in the folder.
    public struct Item: Identifiable, Equatable, Sendable {
        public var name: String
        /// From the top of the notes folder.
        public var path: String
        public var isFolder: Bool
        /// False while the contents are still in iCloud.
        public var isHere: Bool
        public var changed: Date?
        public var id: String { path }
    }

    /// What lies in the folder, the newest first. Names and dates only: no file is opened and
    /// nothing is fetched. Hidden files and files still being copied in are left out.
    public static func items(at place: String, root: URL) -> [Item] {
        let folder = root.appendingPathComponent(place, isDirectory: true)
        let keys: Set<URLResourceKey> = [.isDirectoryKey, .isPackageKey, .contentModificationDateKey]
        let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        var found: [String: Item] = [:]
        for listed in names {
            let real = CloudFiles.realName(ofPlaceholder: listed)
            let name = real ?? listed
            guard !name.hasPrefix("."), name != "Icon\r" else { continue }
            if real != nil, found[name] != nil { continue }
            let url = folder.appendingPathComponent(name)
            let values = try? folder.appendingPathComponent(listed).resourceValues(forKeys: keys)
            found[name] = Item(name: name, path: "\(place)/\(name)",
                               isFolder: values?.isDirectory == true && values?.isPackage != true,
                               isHere: real == nil && !CloudFiles.isOnItsWay(url),
                               changed: values?.contentModificationDate)
        }
        return found.values.sorted { a, b in
            let da = a.changed ?? .distantPast, db = b.changed ?? .distantPast
            if da != db { return da > db }
            return a.name.localizedStandardCompare(b.name) == .orderedAscending
        }
    }

    /// Whether an outside backup holds this file (`backedUpPaths`).
    public static func isInBackups(_ name: String) -> Bool {
        let ending = (name as NSString).pathExtension.lowercased()
        return ["md", "json", "txt"].contains(ending) || Vault.pictureExtensions.contains(ending)
    }

    /// How many files of the folder no backup holds, those in its subfolders too. Names only.
    public static func notInBackups(at place: String, root: URL) -> Int {
        let folder = root.appendingPathComponent(place, isDirectory: true)
        guard let walker = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: [.isDirectoryKey, .isPackageKey],
                                                          options: [.skipsPackageDescendants]) else { return 0 }
        var count = 0
        for case let url as URL in walker {
            let listed = url.lastPathComponent
            let name = CloudFiles.realName(ofPlaceholder: listed) ?? listed
            guard !name.hasPrefix("."), name != "Icon\r" else { continue }
            let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey])
            if values?.isDirectory == true {
                if values?.isPackage == true { count += 1 }   // a package is one file, and in no backup
            } else if !isInBackups(name) { count += 1 }
        }
        return count
    }

    /// True for a path inside any project's folder.
    public static func holds(_ relativePath: String) -> Bool { relativePath.hasPrefix(rootFolder + "/") }

    /// "Scan 2026-12-31 1531.pdf"
    public static func scanName(at date: Date, calendar: Calendar = DateOnly.calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        return String(format: "Scan %04d-%02d-%02d %02d%02d.pdf", c.year ?? 0, c.month ?? 0, c.day ?? 0, c.hour ?? 0, c.minute ?? 0)
    }

    /// A safe name that keeps the **whole** ending, however long (`.webarchive`): without it the
    /// file no longer opens in its app. An "ending" with a space or a sign in it is part of the name.
    static func safeName(_ name: String) -> String {
        let ending = (name as NSString).pathExtension
        guard !ending.isEmpty else { return SharedFiles.safeName(name) }
        let plain = ending.unicodeScalars.allSatisfy { CharacterSet.alphanumerics.contains($0) } && ending.count <= 40
        guard plain else { return String(SharedFiles.safeName(name + ".x").dropLast(2)) }
        guard ending.count > 8 else { return SharedFiles.safeName(name) }
        return (SharedFiles.safeName(name) as NSString).deletingPathExtension + "." + ending
    }

    /// The link to a file of the folder, as seen from the note. Every character that would end
    /// a markdown link early is written as `%28`.
    static func link(toFile name: String, in place: String, fromNote notePath: String, words: String) -> String {
        let up = String(repeating: "../", count: max(notePath.split(separator: "/").count - 1, 0))
        let encoded = "\(place)/\(name)".addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? "\(place)/\(name)"
        let label = SharedFiles.label(words)
        let picture = Pictures.isPicture(name)
        return "\(picture ? "!" : "")[\(label.isEmpty ? SharedFiles.label(name) : label)](\(up)\(Material.cleanAddress(encoded)))"
    }

    /// Empty, or made within the last day. One that cannot be read is not.
    static func mayBeTakenOver(_ folder: URL, now: Date) -> Bool {
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: folder.path) else { return false }
        if names.allSatisfy({ $0 == ".DS_Store" }) { return true }
        guard let made = try? folder.resourceValues(forKeys: [.creationDateKey]).creationDate else { return false }
        return now.timeIntervalSince(made) < 86_400
    }

    // MARK: Putting a file in

    /// Copies a file into the folder under a free name and returns its name there. **Never over
    /// a file that is there.** It is copied under a hidden name first and gets its own name in
    /// one step when it is whole, so a copy cut off half-way never looks like the file.
    /// Blocks while a large file is copied: never on the main thread.
    public static func add(_ source: URL, named wanted: String? = nil, to place: String, root: URL) throws -> String {
        let fm = FileManager.default
        let folder = root.appendingPathComponent(place, isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        clearUnfinished(in: folder)
        // Chosen from the folder itself: it is there already.
        if source.deletingLastPathComponent().standardizedFileURL.resolvingSymlinksInPath().path
            == folder.standardizedFileURL.resolvingSymlinksInPath().path { return source.lastPathComponent }
        let unfinished = folder.appendingPathComponent("\(unfinishedPrefix)\(Int(Date().timeIntervalSince1970))-\(UUID().uuidString).tmp")
        defer { try? fm.removeItem(at: unfinished) }
        try fm.copyItem(at: source, to: unfinished)
        var taken = SharedFiles.takenNames(in: (try? fm.contentsOfDirectory(atPath: folder.path)) ?? [])
        var lastError: Error = CocoaError(.fileWriteFileExists)
        for _ in 0..<5 {
            let name = SharedFiles.freeName(for: safeName(wanted ?? source.lastPathComponent), taken: taken)
            let target = folder.appendingPathComponent(name)
            do {
                try fm.moveItem(at: unfinished, to: target)
                return name
            } catch {
                lastError = error
                guard fm.fileExists(atPath: target.path) else { throw error }
                taken.insert(name)
            }
        }
        throw lastError
    }

    /// Copies begun more than a day ago and never finished. The start stands in the name: a copy
    /// has the date of its original, which says nothing.
    public static func clearUnfinished(in folder: URL, now: Date = Date()) {
        let fm = FileManager.default
        for name in (try? fm.contentsOfDirectory(atPath: folder.path)) ?? [] where name.hasPrefix(unfinishedPrefix) {
            let url = folder.appendingPathComponent(name)
            guard let began = TimeInterval(name.dropFirst(unfinishedPrefix.count).prefix { $0.isNumber }),
                  now.timeIntervalSince1970 - began > 86_400 else { continue }
            try? fm.removeItem(at: url)
        }
    }
}

public extension Note {
    /// The folder of this project's files, from the top of the notes folder. Nil until its
    /// first use. A project that became an area or lies in the archive still has it.
    var projectFilesPlace: String? { ProjectFiles.cleaned(frontmatter.string(ProjectFiles.key)) }

    /// Whether a `files:` line stands here that is not PARAGON's. It is his, and never touched.
    var hasForeignFilesLine: Bool {
        guard frontmatter[ProjectFiles.key] != nil, projectFilesPlace == nil else { return false }
        return frontmatter.string(ProjectFiles.key).map { !$0.trimmingCharacters(in: .whitespaces).isEmpty } ?? true
    }

    /// This project with its folder's place written, once. A place that stands is never changed.
    func withProjectFilesPlace(_ place: String?) -> Note {
        guard isStewardProject, projectFilesPlace == nil, !hasForeignFilesLine,
              let place = ProjectFiles.cleaned(place) else { return self }
        var note = self
        note.frontmatter.set(ProjectFiles.key, place)
        return note
    }
}

public extension Vault {
    /// The places the projects in Deleted have: a project that is put back finds its files.
    /// Nil when a file there cannot be read on this device.
    private func deletedProjectPlaces() -> (places: Set<String>, whole: Bool) {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: deletedFolderURL.path)) ?? []
        var places: Set<String> = [], whole = true
        for listed in names {
            let name = CloudFiles.realName(ofPlaceholder: listed) ?? listed
            guard name.hasSuffix(".md") else { continue }
            let file = deletedFolderURL.appendingPathComponent(name)
            guard !Vault.contentsNotHere(file), let data = try? Data(contentsOf: file),
                  let text = Vault.decodeText(data) else { whole = false; continue }
            if let place = ProjectFiles.cleaned(Frontmatter.parse(text).frontmatter.string(ProjectFiles.key)) { places.insert(place) }
        }
        return (places, whole)
    }

    /// The place of this project's files: the one written in it, else a new name that no other
    /// project has. Nothing is written or made. Nil for a note that is not a project, and when
    /// its `files:` line is his own.
    func projectFilesPlace(for note: Note, among notes: [Note], now: Date = Date()) -> String? {
        if let place = note.projectFilesPlace { return place }
        guard note.isStewardProject, !note.hasForeignFilesLine else { return nil }
        let deleted = deletedProjectPlaces()
        var claimed = deleted.places
        for other in notes where other.relativePath != note.relativePath {
            if let place = ProjectFiles.cleaned(other.frontmatter.string(ProjectFiles.key)) { claimed.insert(place) }
        }
        let folder = rootURL.appendingPathComponent(ProjectFiles.rootFolder, isDirectory: true)
        let onDisk = SharedFiles.takenNames(in: (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [])
        // Whether nobody claims it is known only when every note is here. An old folder with files
        // in it belonged to a project that is gone for good; its files are not handed to a new
        // project of the same name.
        let certain = deleted.whole && notesWaitingForCloud.isEmpty
        return ProjectFiles.newPlace(title: note.displayTitle, claimed: claimed, onDisk: onDisk) {
            certain && ProjectFiles.mayBeTakenOver(folder.appendingPathComponent($0), now: now)
        }
    }
}
