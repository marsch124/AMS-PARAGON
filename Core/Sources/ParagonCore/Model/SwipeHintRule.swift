import Foundation

/// **The line that shows the two swipes on Today** (build 393). A swipe right on a task is
/// Done, a swipe left is Tomorrow. The line shows until each of the two has been used three
/// times on this device, and never while "Picking for today" is on (swipes are off then).
public enum SwipeHintRule {
    /// How many times each swipe has to be used before the line goes.
    public static let usesNeeded = 3

    public static func shows(doneUses: Int, tomorrowUses: Int, picking: Bool) -> Bool {
        if picking { return false }
        return doneUses < usesNeeded || tomorrowUses < usesNeeded
    }

    public static let words = "Swipe right: done \u{00B7} swipe left: tomorrow"
}
