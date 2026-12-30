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
    /// How long a tick waits for its task: the task may be on its way from another device.
    static let wait: TimeInterval = 24 * 3600

    /// The task's hidden mark, worked out from the key the way a hand-over's is.
    var taskMark: String? { CaptureItem(text: words, key: key).taskMark }
    /// True when this tick names its task by a key.
    var namesItsTask: Bool { place == Self.projectPlace }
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
    func tickByKey(_ done: SeedboardDone, in index: NoteIndex, at date: Date = Date(),
                   now: Date = Date(), arriving: Bool = false) throws -> SeedboardTick {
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
        let age = now.timeIntervalSince(date)
        // A day ahead of the clock is a wrong clock, not a new line.
        return age < SeedboardDone.wait && age > -SeedboardDone.wait ? .wait : .notThere
    }
}
