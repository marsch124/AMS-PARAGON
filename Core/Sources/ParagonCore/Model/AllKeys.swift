import Foundation

/// Build 381: PARAGON's keys for the shared "All keys" window (the AMS-Keys package), as plain
/// data: small topic cards, each row the key and what it does, worded like the menu item.
/// The keys are fixed (PARAGON has no page to change them). Plain words only; no pictures, since
/// PARAGON draws its own marks and the window's symbol column stays empty here.
public enum AllKeys {
    public struct Line: Equatable, Sendable {
        public let id: String, title: String, key: String
    }
    public struct Card: Equatable, Sendable {
        public let title: String
        public let lines: [Line]
    }

    private static func l(_ id: String, _ title: String, _ key: String) -> Line {
        Line(id: id, title: title, key: key)
    }

    public static let cards: [Card] = [
        Card(title: "Make something", lines: [
            l("new", "New\u{2026}", "\u{2318}N"),
            l("quick", "Quick Capture\u{2026}", "\u{21E7}\u{2318}N"),
            l("record", "Record a Thought", "\u{2325}\u{2318}R"),
        ]),
        Card(title: "Go to a section", lines: [
            l("s1", "Inbox", "\u{2318}1"),
            l("s2", "Today", "\u{2318}2"),
            l("s3", "Plan", "\u{2318}3"),
            l("s4", "Actions", "\u{2318}4"),
        ]),
        Card(title: "More places", lines: [
            l("s5", "Aspirations", "\u{2318}5"),
            l("s6", "Projects", "\u{2318}6"),
            l("s7", "Weekly review", "\u{2318}7"),
            l("map", "Map", "\u{21E7}\u{2318}M"),
            l("plan", "Plan", "\u{21E7}\u{2318}P"),
        ]),
        Card(title: "Move around", lines: [
            l("back", "Back", "\u{2303}\u{2318}\u{2190}"),
            l("forward", "Forward", "\u{2303}\u{2318}\u{2192}"),
            l("close", "Close Note", "\u{2303}\u{2318}\u{2191}"),
        ]),
        Card(title: "Find", lines: [
            l("jump", "Jump to\u{2026}", "\u{2318}J"),
            l("ask", "Ask Your Notes\u{2026}", "\u{21E7}\u{2318}A"),
            l("search", "Search Everywhere", "\u{21E7}\u{2318}F"),
            l("find", "Find in Note", "\u{2318}F"),
            l("next", "Find Next", "\u{2318}G"),
            l("previous", "Find Previous", "\u{21E7}\u{2318}G"),
        ]),
        Card(title: "Write in a note", lines: [
            l("save", "Save", "\u{2318}S"),
            l("bold", "Bold", "\u{2318}B"),
            l("italic", "Italic", "\u{2318}I"),
            l("strike", "Strikethrough", "\u{21E7}\u{2318}X"),
            l("heading", "Heading", "\u{2325}\u{2318}H"),
            l("delete", "Delete this note", "\u{2318}\u{232B}"),
        ]),
        Card(title: "Projects view", lines: [
            l("by-goal", "By goal", "\u{2325}\u{2318}1"),
            l("list", "List", "\u{2325}\u{2318}2"),
            l("board", "Board", "\u{2325}\u{2318}3"),
            l("cards", "Cards", "\u{2325}\u{2318}4"),
        ]),
        Card(title: "Everything else", lines: [
            l("sync", "Sync with Reminders", "\u{21E7}\u{2318}R"),
            l("diagnostics", "Copy Diagnostics", "\u{2303}\u{2318}D"),
            l("all-keys", "All Keys", "\u{2318}K"),
        ]),
    ]
}
