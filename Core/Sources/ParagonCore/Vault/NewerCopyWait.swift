import Foundation

/// Build 425 (reliability check, VAULT-3): **a line PARAGON writes by itself waits while iCloud
/// has said that a newer copy of the note is on its way.**
///
/// The waiting list (Share, Shortcuts, Seedboard, a voice note's line) is filed the moment the
/// app comes to the front, which is also the moment iCloud is furthest behind. Written into the
/// older copy, the line made a second version of the Inbox, iCloud kept one of the two, and a
/// "(conflict …)" copy appeared for two changes that never touched the same line. The Reminders
/// sync and the widget's ticks have always waited for such a note; these writes now do too.
///
/// - The line is not lost: `notDownloadedYet` is thrown, as for a note that is not here at all,
///   so it stays in the waiting list and the next look files it.
/// - It never waits for ever: offline the newer copy cannot come, so after `longest` the line is
///   written into the copy that is here, as before this build.
public enum NewerCopyWait {
    /// The longest a line waits for the newer copy.
    public static let longest: TimeInterval = 120
    /// On the iPhone and iPad, how long the waiting list is left alone after PARAGON comes back
    /// from the background, so iCloud can say what changed meanwhile.
    public static let pauseAtFront: TimeInterval = 3
    /// Away for less than this, iCloud is not behind and nothing is put off.
    public static let awayLongEnough: TimeInterval = 30
    /// A wait that began longer ago than this is forgotten: offline, a line waits `longest` at
    /// most once in this time.
    public static let forgottenAfter: TimeInterval = 600

    /// Whether a write PARAGON makes by itself waits. `firstSeen`: when a newer copy of this
    /// note was first found to be on its way; nil the first time. A clock that was set back
    /// never makes it wait longer.
    public static func waits(presence: CloudFiles.Presence, firstSeen: Date?, now: Date) -> Bool {
        guard presence == .stale else { return false }
        guard let firstSeen else { return true }
        let waited = now.timeIntervalSince(firstSeen)
        return waited >= 0 && waited < longest
    }

    /// How long the waiting list is left alone when the app comes to the front. `awayFor`: nil
    /// when the app was not away at all (a start, the Mac).
    public static func pause(awayFor: TimeInterval?, inCloud: Bool) -> TimeInterval {
        guard inCloud, let awayFor, awayFor >= awayLongEnough else { return 0 }
        return pauseAtFront
    }
}

/// What a `Vault` remembers of the notes a newer copy is coming for.
struct NewerCopyWaits {
    /// When the newer copy was first found to be on its way, by note path.
    var firstSeen: [String: Date] = [:]
    /// The notes a line is waiting for.
    var lineWaits: Set<String> = []
}

public extension Vault {
    /// Stops a write PARAGON makes by itself while a newer copy of the note is coming
    /// (`NewerCopyWait`). Throws `notDownloadedYet`, which every caller already takes as "keep
    /// the line and try again".
    func stopWhileNewerCopyComes(_ relativePath: String, now: Date = Date()) throws {
        let fileURL = url(for: relativePath)
        let presence = presenceForNewerCopy?(relativePath) ?? CloudFiles.presence(of: fileURL)
        guard presence == .stale else {
            newerCopyWaits.firstSeen[relativePath] = nil
            return
        }
        CloudFiles.startDownload(fileURL)
        var first = newerCopyWaits.firstSeen[relativePath]
        // A wait that ended long ago says nothing about this newer copy: it is another one.
        if let seen = first, now < seen || now.timeIntervalSince(seen) > NewerCopyWait.forgottenAfter { first = nil }
        if first == nil { newerCopyWaits.firstSeen[relativePath] = now }
        guard NewerCopyWait.waits(presence: presence, firstSeen: first, now: now) else { return }
        newerCopyWaits.lineWaits.insert(relativePath)
        throw VaultError.notDownloadedYet(relativePath)
    }

    /// True once, when a note a line waited for is current again or the wait is over: time to
    /// look at the waiting list. Asked with the ten-second look; reads file facts only.
    func takeEndedNewerCopyWaits(now: Date = Date()) -> Bool {
        var ended = false
        for path in newerCopyWaits.lineWaits {
            let presence = presenceForNewerCopy?(path) ?? CloudFiles.presence(of: url(for: path))
            if !NewerCopyWait.waits(presence: presence, firstSeen: newerCopyWaits.firstSeen[path], now: now) {
                newerCopyWaits.lineWaits.remove(path)
                ended = true
            }
        }
        return ended
    }

    /// Whether a line waits for a newer copy of a note right now.
    var hasLinesWaitingForNewerCopy: Bool { !newerCopyWaits.lineWaits.isEmpty }
}
