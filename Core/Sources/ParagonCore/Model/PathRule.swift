import Foundation

/// **The path above a note** (build 393): aspiration › goal › project or area › this note,
/// read from the index, at most four names. One step up is the `goal:` line; a project with no
/// goal goes up through its `area:`, and an area with no goal through its `parent:`.
///
/// Safe against a loop (a note that serves itself in a circle ends the path) and against a
/// missing note (its name is kept, it is just not a door).
public enum PathRule {
    public static let longest = 4

    public struct Step: Equatable, Sendable {
        public var name: String
        /// The note's path, or nil when no note of that name exists.
        public var notePath: String?
        public var kind: ParaKind?

        public init(name: String, notePath: String?, kind: ParaKind?) {
            self.name = name
            self.notePath = notePath
            self.kind = kind
        }
    }

    /// The names from the top down, ending with the note itself. Just the note (one step) when
    /// it serves nothing: then no line is shown.
    public static func steps(for note: Note, in index: NoteIndex) -> [Step] {
        var chain: [Step] = [Step(name: note.displayTitle, notePath: note.relativePath, kind: note.kind)]
        var seen: Set<String> = [note.relativePath]
        var current = note
        while chain.count < longest {
            guard let reference = upReference(of: current) else { break }
            guard let found = resolve(reference, from: current, in: index) else {
                chain.insert(Step(name: reference, notePath: nil, kind: nil), at: 0)
                break
            }
            if seen.contains(found.relativePath) { break }
            seen.insert(found.relativePath)
            chain.insert(Step(name: found.displayTitle, notePath: found.relativePath, kind: found.kind), at: 0)
            current = found
        }
        return chain
    }

    /// Build 408: **every** note straight above `note` — its goal, and for a project its area,
    /// for an area its parent. `steps` shows one way up; time spent counts for all of them, so
    /// a project with a goal and an area gives its minutes to both.
    public static func above(_ note: Note, in index: NoteIndex) -> [Note] {
        var found: [Note] = []
        if let goal = note.goal, let n = index.goal(matching: goal) { found.append(n) }
        // `declaredKind` (review of 408): an archived project sits in the Archive folder but
        // still says `type: project`, and its minutes still count for its area, as for its goal.
        if note.declaredKind == .project, let area = note.area, !area.isEmpty, let n = index.area(named: area) { found.append(n) }
        if note.declaredKind == .area, let parent = note.parent, let n = index.note(matching: parent) { found.append(n) }
        return found.filter { $0.relativePath != note.relativePath }
    }

    /// True when there is anything above the note.
    public static func hasPath(_ steps: [Step]) -> Bool { steps.count > 1 }

    private static func upReference(of note: Note) -> String? {
        if let goal = note.goal { return goal }
        if note.kind == .project, let area = note.area, !area.isEmpty { return area }
        if note.kind == .area, let parent = note.parent { return parent }
        return nil
    }

    private static func resolve(_ reference: String, from note: Note, in index: NoteIndex) -> Note? {
        if note.goal == reference { return index.goal(matching: reference) }
        if note.kind == .project, note.area == reference { return index.area(named: reference) }
        return index.note(matching: reference)
    }
}
