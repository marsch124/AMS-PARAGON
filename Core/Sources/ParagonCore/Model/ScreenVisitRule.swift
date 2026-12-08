import Foundation

/// Build 393 (his pick 10): Back and Forward step through SCREENS too, not only notes.
///
/// A change of sidebar screen with no note open is a place visited, like a note is. The pure
/// questions are answered here; `AppModel` keeps the stacks.
public enum ScreenVisitRule {
    /// Does arriving on this screen count as a new place visited?
    /// - Never on the iPhone (its tabs and stacks have their own back button).
    /// - Never with a note open: then the note is the place.
    /// - Never the screen already on screen, and never the Work screen (hidden Work stays hidden).
    public static func counts(sectionKey: String?, previousKey: String?, noteOpen: Bool, onPhone: Bool) -> Bool {
        guard !onPhone, !noteOpen, let key = sectionKey, key != previousKey, key != "Work" else { return false }
        return true
    }

    /// Is stepping to this remembered place a real move? A place is a screen (no note) or a
    /// note; stepping to where you already are goes on to the next one.
    public static func isAMove(toSectionKey: String?, toNote: String?, nowSectionKey: String?, nowNote: String?) -> Bool {
        if let toNote { return toNote != nowNote }
        return nowNote != nil || toSectionKey != nowSectionKey
    }
}
