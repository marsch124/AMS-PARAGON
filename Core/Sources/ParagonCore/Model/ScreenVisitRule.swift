import Foundation

/// Build 393 (his pick 10): Back and Forward step through SCREENS too, not only notes.
///
/// A change of sidebar screen with no note open is a place visited, like a note is. The pure
/// questions are answered here; `AppModel` keeps the stacks.
public enum ScreenVisitRule {
    /// Does arriving on this screen count as a new place visited?
    /// - Never on the iPhone (its tabs and stacks have their own back button).
    /// - Build 394: ALSO with a note open. On the Mac a note stays open beside the list when
    ///   another screen is chosen, so the 393 rule ("never with a note open") meant a screen
    ///   change almost never counted and ⌃⌘← did nothing (his try-out of 393). `noteOpen` is
    ///   kept for the callers and no longer decides.
    /// - Never the screen already on screen, and never the Work screen (hidden Work stays hidden).
    public static func counts(sectionKey: String?, previousKey: String?, noteOpen: Bool, onPhone: Bool) -> Bool {
        guard !onPhone, let key = sectionKey, key != previousKey, key != "Work" else { return false }
        return true
    }

    /// Is stepping to this remembered place a real move? A place is a screen (no note) or a
    /// note; stepping to where you already are goes on to the next one.
    public static func isAMove(toSectionKey: String?, toNote: String?, nowSectionKey: String?, nowNote: String?) -> Bool {
        // Build 394: a place is a screen AND the note open on it; another screen with the same
        // note beside it is a move too.
        if let toNote { return toNote != nowNote || toSectionKey != nowSectionKey }
        return nowNote != nil || toSectionKey != nowSectionKey
    }
}
