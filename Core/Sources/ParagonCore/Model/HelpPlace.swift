import Foundation

/// Build 393 (pick 21): which part of How it works (`Docs/Guide.md`, parted by its `## 1. …`
/// headings) belongs to which screen. The answer is the part's NUMBER; the screen finds the
/// heading that starts with it, so a heading's words can change without breaking this.
public enum HelpPlace {
    /// The Guide part for a screen, by `SidebarSection.key` (the name the screen tests know
    /// the row by). Nil for a screen with no part of its own.
    public static func guideNumber(forKey key: String) -> Int? {
        // Build 406: the picture guide has 32 short parts (before, 13 long ones).
        switch key {
        case "Inbox": return 4                         // Sorting the Inbox
        case "Voice notes": return 28                  // Record a thought
        case "Today": return 5                         // Today
        case "Time Blocks": return 8                   // Plan
        case "All actions": return 11                  // Tasks
        case "Templates", "Snippets",
             "Projects", "Areas", "Resources", "Archive", "Work": return 13  // Notes
        case "Aspirations", "Goals": return 14         // Goals and aspirations
        case "Weekly review": return 15                // Weekly review
        case "Map": return 19                          // The Map
        case "Where did it go?": return 20             // Where did it go?
        case "Search", "Calendar", "Done", "Deleted",
             "Recent", "Tags": return 22               // Search, Calendar, Done and more
        case "Reminders sync": return 23               // Reminders sync
        case "Settings": return 25                     // Your notes are safe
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
