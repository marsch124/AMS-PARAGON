import Foundation

/// Build 393 (pick 21): which part of How it works (`Docs/Guide.md`, parted by its `## 1. …`
/// headings) belongs to which screen. The answer is the part's NUMBER; the screen finds the
/// heading that starts with it, so a heading's words can change without breaking this.
public enum HelpPlace {
    /// The Guide part for a screen, by `SidebarSection.key` (the name the screen tests know
    /// the row by). Nil for a screen with no part of its own.
    public static func guideNumber(forKey key: String) -> Int? {
        switch key {
        case "Inbox", "Voice notes": return 2          // Catch a thought
        case "Today": return 3                         // Today
        case "Time Blocks": return 4                   // Picking for the day, Plan, Focus, Close the day
        case "All actions": return 5                   // Tasks
        case "Templates", "Snippets",
             "Projects", "Areas", "Resources", "Archive", "Work": return 6   // Notes
        case "Aspirations", "Goals": return 7          // Goals and aspirations
        case "Weekly review": return 8                 // Weekly review
        case "Map", "Search", "Calendar", "Done", "Deleted",
             "Recent", "Tags", "Where did it go?": return 9                  // Finding things
        case "Reminders sync": return 10               // Reminders sync
        case "Settings": return 11                     // Your notes are safe
        default: return nil
        }
    }

    /// The heading among `titles` that is part `number`: the one that starts "<number>. ".
    public static func heading(number: Int, in titles: [String]) -> String? {
        titles.first { $0.hasPrefix("\(number). ") }
    }

    /// The heading for a screen, or nil when the screen has no part or the Guide has no such heading.
    public static func heading(forKey key: String, in titles: [String]) -> String? {
        guideNumber(forKey: key).flatMap { heading(number: $0, in: titles) }
    }
}
