import Foundation

/// Which Apple calendars are shown, when the choice names calendars that are not there (build 425).
///
/// The choice is a list of Apple's own ids, and Apple may give a calendar a new id (its account
/// was taken off and added again). Beside the ids the app remembers each one's name, so a chosen
/// calendar is found again under its new id.
public enum CalendarChoice {
    /// What the app remembers of a calendar: its account and its name.
    public static func name(title: String, source: String) -> String { source + "\u{1F}" + title }

    /// The choice with every lost id replaced by the one calendar that has its remembered name
    /// now. An id that cannot be told for certain stays: the calendar may only be away.
    /// `calendars` and `remembered` are names by id.
    public static func found(_ chosen: Set<String>, remembered: [String: String], calendars: [String: String]) -> Set<String> {
        var result = chosen
        for id in chosen where calendars[id] == nil {
            guard let name = remembered[id] else { continue }
            let same = calendars.filter { $0.value == name }.map(\.key)
            guard same.count == 1 else { continue }
            result.remove(id)
            result.insert(same[0])
        }
        return result
    }

    /// The calendars to read. Nil means every one: nothing was chosen, or the choice names only
    /// calendars nobody knows any more. Empty means none: he switched every one off, or the
    /// ones he chose are away.
    public static func shown(_ chosen: Set<String>?, remembered: [String: String], calendars: Set<String>) -> Set<String>? {
        guard let chosen else { return nil }
        let here = chosen.intersection(calendars)
        if here.isEmpty, !chosen.isEmpty, chosen.allSatisfy({ remembered[$0] == nil }) { return nil }
        return here
    }

    /// The choice after one switch. Nil, "all of them", only when every calendar there is, is on.
    public static func switching(_ id: String, on: Bool, chosen: Set<String>?, calendars: Set<String>) -> Set<String>? {
        var ids = chosen ?? calendars
        if on { ids.insert(id) } else { ids.remove(id) }
        return !calendars.isEmpty && calendars.isSubset(of: ids) ? nil : ids
    }
}
