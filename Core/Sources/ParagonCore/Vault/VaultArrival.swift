import Foundation

/// **Is the list of files in this notes folder complete on this device?** (audit finding 31)
///
/// A folder in iCloud can be open before iCloud has told this device what is in it: a new
/// phone, or one that was off for days. "Today's note is not there" then only means "not
/// listed yet", and a note PARAGON made by itself in that moment became "2026-12-25 2.md"
/// beside the real one. Until the list has settled, PARAGON makes nothing **by itself**: no
/// note for today, no Inbox, no standard folders or templates, no settings file. What he does
/// himself (opening today's note, writing a plan) always works.
public enum VaultArrival: Equatable, Sendable {
    /// The list is still coming.
    case arriving
    /// iCloud never said it was done, and the wait is over. Notes are made again, so nothing
    /// waits for ever; the standard folders and files are not, because they may still be coming.
    case waitedLongEnough
    /// The list is complete.
    case listed

    /// The longest PARAGON holds back for a folder that shows it is a notes folder.
    public static let longestWait: TimeInterval = 60
    /// How long iCloud must have been quiet after its first full report.
    public static let quietAfter: TimeInterval = 5

    /// Whether there is anything to wait for at all. A folder outside iCloud never gets a
    /// list, and one he has just had set up on this device has nothing on its way.
    public static func hasToWait(inCloud: Bool, justSetUp: Bool) -> Bool { inCloud && !justSetUp }

    /// Whether it is time to look into the folder (a walk through all of it).
    public static func isTimeToLook(gathered: Bool, quietFor: TimeInterval, waited: TimeInterval) -> Bool {
        waited >= longestWait || (gathered && quietFor >= quietAfter)
    }

    /// The answer. `gathered`: iCloud's first full report has come. `waited`: since opening.
    public static func standing(gathered: Bool, quietFor: TimeInterval, waited: TimeInterval,
                                look: FolderLook) -> VaultArrival {
        guard isTimeToLook(gathered: gathered, quietFor: quietFor, waited: waited) else { return .arriving }
        // A notes folder this device has used before, and nothing of it to be seen: that is a
        // list that has not come, however long it takes. Never filled as if it were new.
        guard look.isVault, !look.unreadable else { return .arriving }
        if look.foldersNotListed > 0 { return waited >= longestWait ? .waitedLongEnough : .arriving }
        return gathered && quietFor >= quietAfter ? .listed : .waitedLongEnough
    }
}
