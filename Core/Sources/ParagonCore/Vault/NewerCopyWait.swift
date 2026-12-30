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
/// - **Only time with PARAGON at work counts** (second review): the looks come every ten
///   seconds, and a gap longer than `longestStep` (the app was in the background) counts as
///   that much. What was waited is kept on the device, so many short visits add up and a line
///   cannot wait without end.
public enum NewerCopyWait {
    /// The longest a line waits for the newer copy, counted while PARAGON is at work.
    public static let longest: TimeInterval = 120
    /// The most one step between two looks counts for.
    public static let longestStep: TimeInterval = 15
    /// How long the waiting list is left alone after PARAGON starts, wakes or comes back from
    /// the background, so iCloud can say what changed meanwhile.
    public static let pauseAtFront: TimeInterval = 3
    /// Away for less than this, iCloud is not behind and nothing is put off.
    public static let awayLongEnough: TimeInterval = 30

    /// Whether a write PARAGON makes by itself waits, with `waited` counted so far.
    public static func waits(presence: CloudFiles.Presence, waited: TimeInterval) -> Bool {
        presence == .stale && waited < longest
    }

    /// What the time since the last look counts for. A clock set back counts as nothing.
    public static func step(since last: Date?, now: Date) -> TimeInterval {
        guard let last else { return 0 }
        return min(max(0, now.timeIntervalSince(last)), longestStep)
    }

    /// How long the waiting list is left alone. `awayFor`: nil when the app was not away at
    /// all; `.infinity` for a start and for a Mac that woke.
    public static func pause(awayFor: TimeInterval?, inCloud: Bool) -> TimeInterval {
        guard inCloud, let awayFor, awayFor >= awayLongEnough else { return 0 }
        return pauseAtFront
    }
}

/// What is remembered of the notes a newer copy is coming for. Kept on the device
/// (`Vault.newerCopyMemory`), never in the notes folder.
struct NewerCopyWaits: Codable, Equatable {
    /// How long lines have waited for this note's newer copy, by note path.
    var waited: [String: TimeInterval] = [:]
    /// When that was last counted.
    var lastLook: [String: Date] = [:]
    /// The notes a line is waiting for.
    var lineWaits: Set<String> = []

    mutating func forget(_ path: String) {
        waited[path] = nil
        lastLook[path] = nil
        lineWaits.remove(path)
    }

    /// Counts the time since the last look; returns what was waited in all.
    mutating func count(_ path: String, now: Date) -> TimeInterval {
        let total = (waited[path] ?? 0) + NewerCopyWait.step(since: lastLook[path], now: now)
        waited[path] = total
        lastLook[path] = now
        return total
    }
}

public extension Vault {
    /// Where the waits are kept on this device, so they outlast the app. Set by the app; with
    /// nil they are kept only while the app runs.
    var newerCopyMemory: URL? {
        get { newerCopyMemoryURL }
        set {
            guard newValue != newerCopyMemoryURL else { return }
            newerCopyMemoryURL = newValue
            if let newValue, let data = try? Data(contentsOf: newValue),
               let kept = try? JSONDecoder().decode(NewerCopyWaits.self, from: data) {
                newerCopyWaits = kept
            }
        }
    }

    private func keepNewerCopyWaits(changedFrom before: NewerCopyWaits) {
        guard newerCopyWaits != before, let file = newerCopyMemoryURL else { return }
        if newerCopyWaits == NewerCopyWaits() {
            try? FileManager.default.removeItem(at: file)
        } else {
            try? FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try? JSONEncoder().encode(newerCopyWaits).write(to: file, options: .atomic)
        }
    }

    /// Stops a write PARAGON makes by itself while a newer copy of the note is coming
    /// (`NewerCopyWait`). Throws `notDownloadedYet`, which every caller already takes as "keep
    /// the line and try again".
    func stopWhileNewerCopyComes(_ relativePath: String, now: Date = Date()) throws {
        let before = newerCopyWaits
        defer { keepNewerCopyWaits(changedFrom: before) }
        let fileURL = url(for: relativePath)
        let presence = presenceForNewerCopy?(relativePath) ?? CloudFiles.presence(of: fileURL)
        guard presence == .stale else {
            newerCopyWaits.forget(relativePath)
            return
        }
        CloudFiles.startDownload(fileURL)
        let waited = newerCopyWaits.count(relativePath, now: now)
        guard NewerCopyWait.waits(presence: presence, waited: waited) else {
            // Waited long enough: written into the copy that is here. What was waited stays, so
            // the next line does not wait again for the same newer copy.
            newerCopyWaits.lineWaits.remove(relativePath)
            return
        }
        newerCopyWaits.lineWaits.insert(relativePath)
        throw VaultError.notDownloadedYet(relativePath)
    }

    /// True once, when a note a line waited for is current again or the wait is over: time to
    /// look at the waiting list. Asked with the ten-second look; reads file facts only.
    func takeEndedNewerCopyWaits(now: Date = Date()) -> Bool {
        let before = newerCopyWaits
        defer { keepNewerCopyWaits(changedFrom: before) }
        var ended = false
        for path in Array(newerCopyWaits.waited.keys) {
            let presence = presenceForNewerCopy?(path) ?? CloudFiles.presence(of: url(for: path))
            let lineWaited = newerCopyWaits.lineWaits.contains(path)
            if presence != .stale {
                // The newer copy is here: the next one gets a wait of its own.
                newerCopyWaits.forget(path)
                if lineWaited { ended = true }
            } else if lineWaited, !NewerCopyWait.waits(presence: presence, waited: newerCopyWaits.count(path, now: now)) {
                newerCopyWaits.lineWaits.remove(path)
                ended = true
            }
        }
        return ended
    }

    /// Whether a line waits for a newer copy of a note right now.
    var hasLinesWaitingForNewerCopy: Bool { !newerCopyWaits.lineWaits.isEmpty }
}
