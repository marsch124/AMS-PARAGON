import CryptoKit
import Foundation

/// Build 425: **a box ticked on a project's map ticks its task by project and key**, never by
/// its words. The line Seedboard writes:
///
///     {"kind":"seedboardDone","words":"Order timber","board":"Shed","place":"project",
///      "targetID":"p-3fa2c19b07de","key":"t0123456789ab","when":"2026-12-30T10:00:00Z"}
///
/// A PARAGON from 341 to 424 takes such a line and does nothing with it, so it is only sent to
/// one that says `doneByKey` (`Abilities`).
public extension SeedboardDone {
    static let projectPlace = "project"
    /// How long a tick waits for its task, as a hand-over waits for its project: the task may
    /// be on its way from another device. Then once more after a second look (`firstMiss`).
    static let wait: TimeInterval = NoteIndex.handOverWait

    /// The task's hidden mark, worked out from the key the way a hand-over's is.
    var taskMark: String? { CaptureItem(text: words, key: key).taskMark }
    /// The line has no id of its own. This one is worked out from what it says, so it is the
    /// same at every look: what is remembered about a waiting line is found again.
    func steadyID(when: Date?) -> UUID {
        let says = [words, board, place, path, targetID, key, when.map { String(Int($0.timeIntervalSince1970)) }]
            .map { $0.map { "\($0.utf8.count):\($0)" } ?? "-" }.joined(separator: "|")
        let b = Array(SHA256.hash(data: Data(says.utf8)))
        return UUID(uuid: (b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15]))
    }

    /// True when this tick names its task by a key.
    var namesItsTask: Bool { place == Self.projectPlace }
}

public extension SeedboardTick {
    /// What he is told when ticks are given up: nothing was changed in his notes.
    static func givenUp(_ words: [String]) -> String {
        guard let first = words.first else { return "" }
        return words.count == 1
            ? "A tick from Seedboard was not used: \u{201C}\(first)\u{201D} is not in your notes."
            : "\(words.count) ticks from Seedboard were not used: their tasks are not in your notes."
    }
}

/// What a tick by key did.
public enum SeedboardTick: Equatable, Sendable {
    case ticked
    /// Ticked or called off already.
    case doneAlready
    /// Not here, and it has been waited for (or the line names nothing).
    case notThere
    /// Not here yet: the line waits.
    case wait
}

public extension Vault {
    /// Ticks the one task that carries the key's mark: in the project, else in the Inbox, else
    /// in whichever live note it was moved to. Each note is read from its file at this moment.
    /// Never makes a task, never goes by words. Throws what `loadNote` and `save` throw, so a
    /// note still on its way from iCloud keeps the line waiting.
    /// `arriving` and `firstMiss`: as for `NoteIndex.place(for:)`.
    func tickByKey(_ done: SeedboardDone, in index: NoteIndex, at date: Date = Date(),
                   now: Date = Date(), arriving: Bool = false, firstMiss: Date? = nil) throws -> SeedboardTick {
        guard done.namesItsTask, let mark = done.taskMark else { return .notThere }
        var places: [String] = []
        if let project = index.project(withID: done.targetID), !project.isArchived { places.append(project.relativePath) }
        places.append(config.inboxFile)
        places += index.notes.filter { !$0.isArchived && !$0.isConflictCopy && !$0.isOnlyForReading && $0.holdsTask(marked: mark) }
            .map(\.relativePath)
        var seen = Set<String>()
        for path in places where seen.insert(path).inserted {
            guard CloudFiles.exists(url(for: path)) else { continue }
            var note = try loadNote(relativePath: path)
            guard let task = note.tasks.first(where: { $0.id == mark }) else { continue }
            guard !task.isDone else { return .doneAlready }
            _ = note.complete(task: task, at: date)
            note.tickParentsWhenStepsDone(afterTicking: task, at: date)
            try save(note)
            return .ticked
        }
        if arriving { return .wait }
        // From the first look when that was earlier: a line that names no moment ages too.
        let age = now.timeIntervalSince(min(date, firstMiss ?? date))
        // A day ahead of the clock is a wrong clock, not a new line.
        if age < SeedboardDone.wait, age > -SeedboardDone.wait { return .wait }
        guard let firstMiss else { return .wait }
        return now.timeIntervalSince(firstMiss) < NoteIndex.handOverSecondLook ? .wait : .notThere
    }
}
