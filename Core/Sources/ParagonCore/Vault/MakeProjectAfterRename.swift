import Foundation

/// Build 425: **Make project…** on the recording page, after the note's new title had its
/// turn. Until now any message on screen at that moment ended it without a word — also one
/// that had nothing to do with the rename (a backup that failed, a sync that said something).
public enum MakeProjectAfterRename {
    public enum Step: Equatable {
        /// The Make project page opens.
        case open
        /// The rename failed and its own message says so: no page over it.
        case stopRenameFailed
        /// Another message is up: the page opens when it has been closed.
        case waitForMessage
        /// The message was up for so long that he has moved on: once it is closed, one line
        /// says where Make project is (never under the message).
        case hint
    }

    /// - wanted: the new title typed on the recording page, nil when none was.
    /// - titleAtOldPlace: the title of the note still found where the recording was filed;
    ///   nil when no note is there any more (a rename that worked moved it).
    /// - messageUp: a message is on screen.
    /// - waitedOut: the wait for the rename and the message has passed a minute and a half.
    public static func step(wanted: String?, titleAtOldPlace: String?, messageUp: Bool, waitedOut: Bool = false) -> Step {
        guard messageUp else { return waitedOut ? .hint : .open }
        if let wanted, let titleAtOldPlace, same(wanted, titleAtOldPlace) == false { return .stopRenameFailed }
        return .waitForMessage
    }

    private static func same(_ a: String, _ b: String) -> Bool {
        a.trimmingCharacters(in: .whitespacesAndNewlines) == b.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
