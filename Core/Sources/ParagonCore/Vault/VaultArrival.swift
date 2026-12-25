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

    /// How long PARAGON holds back when iCloud says nothing at all (no internet, say) and the
    /// folder shows no gap.
    public static let longestWait: TimeInterval = 60
    /// The end of the wait whatever the folder looks like: a folder in it not listed yet, iCloud
    /// still at work, or nothing of a notes folder to be seen.
    public static let upperLimit: TimeInterval = 600
    /// How long iCloud must have been quiet after its first full report.
    public static let quietAfter: TimeInterval = 5

    /// Whether there is anything to wait for at all. A folder outside iCloud never gets a
    /// list, and one he has just had set up on this device has nothing on its way.
    public static func hasToWait(inCloud: Bool, justSetUp: Bool) -> Bool { inCloud && !justSetUp }

    /// iCloud reported something a moment ago. `quietFor`: since its last word, nil when it has
    /// not said anything yet.
    private static func isAtWork(_ quietFor: TimeInterval?) -> Bool { quietFor.map { $0 < quietAfter } ?? false }

    /// Whether it is time to look into the folder (a walk through all of it).
    public static func isTimeToLook(gathered: Bool, quietFor: TimeInterval?, waited: TimeInterval) -> Bool {
        if waited >= upperLimit { return true }
        guard !isAtWork(quietFor) else { return false }
        return waited >= longestWait || (gathered && quietFor != nil)
    }

    /// How long until the next try, after `looks` walks that found the folder unfinished: each
    /// walk goes through every note, so they come further and further apart.
    public static func pause(looks: Int, waited: TimeInterval) -> TimeInterval {
        let pause = min(2 * pow(2, Double(min(looks, 6))), 120)
        return min(pause, max(2, upperLimit - waited))
    }

    /// The answer. `gathered`: iCloud's first full report has come. `waited`: since opening.
    public static func standing(gathered: Bool, quietFor: TimeInterval?, waited: TimeInterval,
                                look: FolderLook) -> VaultArrival {
        guard isTimeToLook(gathered: gathered, quietFor: quietFor, waited: waited) else { return .arriving }
        // A notes folder this device has used before with nothing of it to be seen, or with a
        // folder in it whose contents are not listed: today's note may be in what is missing.
        // Even at the end of the wait it is never filled as if it were new.
        if !look.isVault || look.unreadable || look.foldersNotListed > 0 {
            return waited >= upperLimit ? .waitedLongEnough : .arriving
        }
        return gathered && quietFor != nil && !isAtWork(quietFor) ? .listed : .waitedLongEnough
    }
}
