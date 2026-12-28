import Foundation

/// Build 393 (pick 20): the search field at the top of Settings. Each block of Settings has a
/// heading and the words of its rows; typing words keeps only the blocks that hold every one
/// of them (capitals and accents ignored). With nothing typed every block stays.
public struct SettingsBlock: Equatable, Sendable {
    public let id: String
    public let title: String
    /// The words of the block's rows, in one line.
    public let words: String
}

public enum SettingsFinder {
    public static let blocks: [SettingsBlock] = [
        .init(id: "safety", title: "Safety", words: "everything safe details notes folder backup check"),
        .init(id: "folder", title: "Notes folder", words: "folder choose close show in finder files show work hidden briefcase"),
        .init(id: "tasks", title: "Tasks", words: "use task times workday end older resource today hide finished tasks notes checklist"),
        .init(id: "sync", title: "Reminders sync", words: "sync now automatically every minutes hour both sides changed note wins reminder wins area notes create missing lists import completed daily notes inbox list menu bar ring"),
        .init(id: "apart", title: "Lists kept apart", words: "reminders lists same name connect again"),
        .init(id: "backups", title: "Backups", words: "save a copy before each sync back up now restore a copy second copy outside your notes folder choose a folder change keep it on dropbox"),
        .init(id: "calendar", title: "Apple Calendar", words: "show the day's events today daily notes calendars to show time blocks go to connect"),
        .init(id: "help", title: "Help", words: "how it works words what's new every detail all keys shortcuts manual"),
        .init(id: "morning", title: "Morning reminder", words: "remind me to start the day notification time"),
        .init(id: "evening", title: "Evening reminder", words: "remind me to close the day notification time"),
        .init(id: "reviewReminder", title: "Weekly review reminder", words: "remind me to do the weekly review notification day time"),
        .init(id: "capture", title: "Quick capture", words: "capture panel menu bar key any app share inbox shortcut hand-overs not read kept waiting"),
        .init(id: "place", title: "Place name", words: "add the place name location capture"),
        .init(id: "places", title: "Home and Work", words: "remind me at a place home work address arrive leave location"),
        .init(id: "siri", title: "Siri and Shortcuts", words: "open shortcuts actions voice"),
        .init(id: "voice", title: "Voice", words: "voice language summary english words it mishears key points check after filing read aloud record a thought microphone speech action button"),
        .init(id: "health", title: "Health", words: "health line daily note steps sleep"),
        .init(id: "search", title: "System search", words: "show notes in system search spotlight build the list again"),
        .init(id: "review", title: "Weekly review", words: "flag projects unchanged days stale"),
        .init(id: "rhythm", title: "Review rhythm", words: "how long waits look at again I looked at it today aspirations goals projects areas"),
        .init(id: "lastSync", title: "Last sync", words: "report conflicts warnings"),
        .init(id: "widget", title: "Widget", words: "widgets home screen status"),
        .init(id: "about", title: "About", words: "version details device id build last starts log crash report"),
    ]

    /// The typed words, lower case, accents folded.
    public static func queryWords(_ query: String) -> [String] {
        fold(query).split(whereSeparator: { $0.isWhitespace }).map(String.init)
    }

    /// True when every typed word is somewhere in the block's heading or row words.
    /// An empty query matches every block.
    public static func matches(_ block: SettingsBlock, query: String) -> Bool {
        let wanted = queryWords(query)
        if wanted.isEmpty { return true }
        let haystack = fold(block.title + " " + block.words)
        return wanted.allSatisfy { haystack.contains($0) }
    }

    /// Whether the block with this id is shown for the query. An id that is not a block is shown.
    public static func shows(_ id: String, query: String) -> Bool {
        guard let block = blocks.first(where: { $0.id == id }) else { return true }
        return matches(block, query: query)
    }

    /// The blocks that stay for the query, in the order of Settings.
    public static func found(_ query: String) -> [SettingsBlock] {
        blocks.filter { matches($0, query: query) }
    }

    private static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "\u{2019}", with: "'")
    }
}
