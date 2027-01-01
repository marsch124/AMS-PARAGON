import SwiftUI
import ParagonCore

/// Build 433 (his order "search in every long list"): a menu cannot hold a field to type in, so a
/// long menu has the row **Search…** on top (the way **File it** has had since build 332), and the
/// row opens one of these lists. One case per menu that can grow with his notes.
enum NoteListSearch: Identifiable {
    /// **In area** on a project.
    case area(Note)
    /// **Part of** on an area.
    case parent(Note)
    /// **Serves** on a project, an area or a goal.
    case goal(Note)

    var id: String {
        switch self {
        case .area(let note): return "area " + note.relativePath
        case .parent(let note): return "parent " + note.relativePath
        case .goal(let note): return "goal " + note.relativePath
        }
    }

    var note: Note {
        switch self {
        case .area(let note), .parent(let note), .goal(let note): return note
        }
    }

    var title: String {
        switch self {
        case .area: return "In area"
        case .parent: return "Part of"
        case .goal: return "Serves"
        }
    }

    /// The identifiers of the list begin with this (`<key>-search`, `<key>-row-<name>`).
    var key: String {
        switch self {
        case .area: return "search.area"
        case .parent: return "search.parent"
        case .goal: return "search.goal"
        }
    }
}

/// What each list holds: the same choices in the same order as its menu. Pure, so a rule test
/// reads them (`SearchLists433Tests`).
enum SearchLists {
    /// The id of "In no area", "Not part of another area" and "Serves nothing". Every other id is
    /// the path of a note, which is never empty.
    static let none = ""

    static func areas(_ areas: [Note], index: NoteIndex) -> [PickItem<String>] {
        [PickItem(id: none, name: "In no area", pinned: true)] + areas.map { PickItem(id: $0.relativePath, name: familyName($0, in: index)) }
    }

    static func parents(_ areas: [Note], index: NoteIndex) -> [PickItem<String>] {
        [PickItem(id: none, name: "Not part of another area", pinned: true)]
            + areas.map { PickItem(id: $0.relativePath, name: familyName($0, in: index)) }
    }

    /// A goal that has ended is only in `choices` because the note names it: it stays, and says so.
    static func goals(_ choices: GoalChoices) -> [PickItem<String>] {
        [PickItem(id: none, name: "Serves nothing", pinned: true)] + (choices.first + choices.second).map { goal in
            PickItem(id: goal.relativePath,
                     name: goal.isEnded ? "\(goal.displayTitle) (\(goal.noteStatus.label))" : goal.displayTitle,
                     section: (goal.horizon ?? .year) == .life ? "Aspirations" : "Goals with a date")
        }
    }

    /// A snippet and its place in the list: two snippets may have one name.
    struct SnippetID: Hashable {
        let place: Int
        let snippet: Snippet
        static func == (a: Self, b: Self) -> Bool { a.place == b.place && a.snippet == b.snippet }
        func hash(into hasher: inout Hasher) { hasher.combine(place); hasher.combine(snippet.name) }
    }

    static func snippets(_ all: [Snippet]) -> [PickItem<SnippetID>] {
        all.enumerated().map { PickItem(id: SnippetID(place: $0.offset, snippet: $0.element), name: $0.element.name) }
    }

    /// What Return takes on the New screen's lists. Where a new one can be made, only the very name
    /// that was typed (nil: make it); where nothing can be made, the first one shown.
    static func forReturn<ID>(_ typed: String, hits: [PickItem<ID>], canMake: Bool) -> ID? {
        canMake ? PickSearch.exact(typed, in: hits)?.id : hits.first?.id
    }

    /// The tags to tick. The id is the small-letter form, so "Travel" and "travel" are one row; the
    /// name keeps the spelling he uses.
    static func tags(_ offered: [String], detail: (String) -> String) -> [PickItem<String>] {
        offered.map { PickItem(id: $0.lowercased(), name: $0, detail: detail($0), symbol: "number") }
    }

    /// The chosen tags after a tick or an untick of `tag`, in any spelling. A tag that is offered is
    /// written the way it is spelled there, never as the small-letter id of its row.
    static func toggledTag(_ tag: String, chosen: [String], offered: [String]) -> [String] {
        let id = tag.lowercased()
        if chosen.contains(where: { $0.lowercased() == id }) { return chosen.filter { $0.lowercased() != id } }
        return chosen + [offered.first { $0.lowercased() == id } ?? tag]
    }

    /// Where a capture can go. A chosen note that is no longer offered stays in the list, so the
    /// button never goes blank over it.
    static func captureTargets(_ targets: [CaptureTarget], chosen: CaptureTarget,
                               label: (CaptureTarget) -> String) -> [PickItem<CaptureTarget>] {
        (targets + (targets.contains(chosen) ? [] : [chosen])).map { target in
            var fixed = false
            if case .note = target {} else { fixed = true }
            return PickItem(id: target, name: label(target), pinned: fixed)
        }
    }

    /// "Health › Yoga" for a sub-area, the same words as the menus.
    static func familyName(_ area: Note, in index: NoteIndex) -> String {
        index.parentArea(of: area).map { "\($0.displayTitle) \u{203A} \(area.displayTitle)" } ?? area.displayTitle
    }
}
