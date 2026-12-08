import Foundation

/// Build 393 (his pick 1): the **Jump** field. One small field that goes to a screen or a note by
/// its name, so finding a thing no longer needs a results page.
///
/// It matches exactly like the search field in File it (`FilingOrder.matching`): every typed word
/// must be somewhere in the name, capitals and accents do not count, and names where a word
/// BEGINS with what was typed come first. Screens stand before notes among equals. With nothing
/// typed the field offers the notes opened last. At most eight rows.
public enum JumpRule {
    public struct Target: Equatable, Identifiable, Sendable {
        /// A note's path, or `screen:<name>` for a screen.
        public let id: String
        public let title: String
        /// The small grey word: "Project", "Area", "Screen" …
        public let kindWord: String
        public let isScreen: Bool

        public init(id: String, title: String, kindWord: String, isScreen: Bool) {
            self.id = id
            self.title = title
            self.kindWord = kindWord
            self.isScreen = isScreen
        }
    }

    public static let limit = 8
    public static let recentLimit = 5

    /// - Parameters:
    ///   - typed: what is in the field.
    ///   - screens: the screens, in the order they should win a tie.
    ///   - notes: every note, in the order they should win a tie.
    ///   - recent: the notes opened last, newest first (used while nothing is typed).
    public static func targets(typed: String, screens: [Target], notes: [Target], recent: [Target]) -> [Target] {
        guard !typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return Array(recent.prefix(recentLimit))
        }
        let all = screens + notes
        var byID: [String: Target] = [:]
        for target in all where byID[target.id] == nil { byID[target.id] = target }
        let places = all.map { FilingOrder.Place(path: $0.id, title: $0.title) }
        return FilingOrder.matching(places, typed)
            .prefix(limit)
            .compactMap { byID[$0.path] }
    }
}
