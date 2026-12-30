import Foundation

/// Build 421: **the projects the share sheet and the chooser offer**, written by the app into
/// its app group, because the share sheet cannot read the notes folder itself.
///
///     {"build": 421, "projects": [{"id": "p-3fa2c19b07de", "title": "Summer cabin"}, …]}
///
/// Live projects only (active or on hold), the one changed last first. **Written only when the
/// notes folder is settled**: a folder that is still coming from iCloud lists fewer projects
/// than there are, and a short list written then would hide projects from the share sheet.
/// Written whole, in one step, and only when what it says changed.
public struct ShareProjects: Codable, Equatable, Sendable {
    public struct Project: Codable, Equatable, Identifiable, Sendable {
        public var id: String
        public var title: String

        public init(id: String, title: String) {
            self.id = id
            self.title = title
        }
    }

    public var build: Int
    public var projects: [Project]

    public init(build: Int, projects: [Project]) {
        self.build = build
        self.projects = projects
    }

    public static let fileName = "share-projects.json"

    /// The projects a thing can be added to, the one changed last first; equal dates by title.
    public static func projects(in index: NoteIndex) -> [Project] {
        index.notes
            .filter { $0.kind == .project && !$0.isConflictCopy && !$0.isArchived && !$0.isOnlyForReading
                      && ($0.noteStatus == .active || $0.noteStatus == .onHold) }
            .sorted { a, b in
                let da = a.modifiedAt ?? .distantPast, db = b.modifiedAt ?? .distantPast
                if da != db { return da > db }
                return a.displayTitle.localizedCaseInsensitiveCompare(b.displayTitle) == .orderedAscending
            }
            .compactMap { note in
                index.projectID(of: note).map { Project(id: $0, title: note.displayTitle) }
            }
    }

    /// Build 425: the list while some notes are still in iCloud only (`waiting`): a project of
    /// the last list that is not among the notes at all may be one of those, and stays —
    /// unless it is in Removed (`removed`, its ids; asked for only when there is such a one).
    public static func projects(in index: NoteIndex, before: [Project], waiting: Int,
                                removed: () -> Set<String> = { [] }) -> [Project] {
        let now = projects(in: index)
        guard waiting > 0 else { return now }
        let here = Set(now.map(\.id))
        let missing = before.filter { !here.contains($0.id) && index.project(withID: $0.id) == nil }
        guard !missing.isEmpty else { return now }
        let gone = removed()
        return now + missing.filter { !gone.contains($0.id) }
    }

    /// The projects whose title holds every word typed, in the list's order. Nothing typed: all.
    public static func matching(_ typed: String, in projects: [Project]) -> [Project] {
        let words = typed.lowercased().split(whereSeparator: { $0.isWhitespace }).map(String.init)
        guard !words.isEmpty else { return projects }
        return projects.filter { project in
            let title = project.title.lowercased()
            return words.allSatisfy { title.contains($0) }
        }
    }

    /// Writes the list into the group folder. False when it already said this.
    @discardableResult
    public func write(inGroup group: URL) throws -> Bool {
        if Self.read(inGroup: group) == self { return false }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        try FileManager.default.createDirectory(at: group, withIntermediateDirectories: true)
        try encoder.encode(self).write(to: group.appendingPathComponent(Self.fileName), options: .atomic)
        return true
    }

    /// The list as it was written last; nil when there is none or it cannot be read.
    public static func read(inGroup group: URL) -> ShareProjects? {
        guard let data = try? Data(contentsOf: group.appendingPathComponent(fileName)) else { return nil }
        return try? JSONDecoder().decode(ShareProjects.self, from: data)
    }
}
