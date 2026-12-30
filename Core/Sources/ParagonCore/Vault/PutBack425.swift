import Foundation

/// Build 425: **what comes back out of Removed (or by Undo) after its reminders were taken away.**
///
/// The other device may still hold a link from the task to the reminder that is gone. It would
/// read that as "he deleted the reminder in Apple Reminders" and cancel the task. So an open
/// task whose reminder is gone gets a **new hidden mark**: the old link then points at
/// nothing and is dropped, and the task gets a new reminder like any new line.
public enum PutBack {
    /// A mark made from another app's key (`CaptureItem.taskMark`: `t` and twelve hex letters).
    /// It stays: by it the same idea is known when it is handed over or ticked again.
    public static func isFromAKey(_ id: String) -> Bool { id.count == 13 }

    /// The live note in which a removed note's tasks stand again: it was put back (perhaps
    /// under another name), or what was removed was only a second copy. Its reminders are in
    /// use then. Known by the hidden marks; a conflict copy does not count.
    public static func place(of removed: Note, among live: [Note]) -> Note? {
        let marks = Set(removed.tasks.compactMap(\.id))
        guard !marks.isEmpty else { return nil }
        return live.first { note in
            !note.isConflictCopy && note.body.contains("^t") && note.tasks.contains { $0.id.map(marks.contains) ?? false }
        }
    }

    /// The marks among `ids` whose task needs a new reminder. `found`: every reminder that
    /// carries the mark, open or completed. A completed reminder is a tick he made in Apple
    /// Reminders — but one that repeats leaves completed ones behind for the days before, and
    /// those say nothing about the task that is open now.
    public static func gone(_ ids: [String], found: [String: [ReminderRecord]]) -> Set<String> {
        Set(ids.filter { id in
            let all = found[id] ?? []
            if all.contains(where: { !$0.isCompleted }) { return false }
            return all.isEmpty || all.count > 1 || all[0].repeats
        })
    }

    /// A put-back whose reminders have not been looked at yet, kept on this device until they
    /// are: PARAGON may be closed, a sync may run for long, Reminders may not answer.
    public struct Waiting: Codable, Equatable, Sendable {
        public var root: String
        public var path: String
        /// The marks of the tasks that came back; a task made later is not looked at.
        public var marks: [String]
        public var since: Date

        public init(root: String, path: String, marks: [String], since: Date) {
            self.root = root; self.path = path; self.marks = marks; self.since = since
        }
    }

    /// After this long it is given up: his notes and reminders have moved on.
    public static let waitingLimit: TimeInterval = 7 * 24 * 3600

    /// One entry per note, with the marks of both.
    public static func adding(_ new: Waiting, to list: [Waiting]) -> [Waiting] {
        var new = new
        for old in list where old.root == new.root && old.path == new.path {
            new.marks = Array(Set(new.marks + old.marks)).sorted()
        }
        return list.filter { $0.root != new.root || $0.path != new.path } + [new]
    }

    public static func current(_ list: [Waiting], now: Date) -> [Waiting] {
        list.filter { abs(now.timeIntervalSince($0.since)) < waitingLimit }
    }

    /// The open tasks that need a look at Reminders. `only`: just these ids (Undo).
    public static func toLookUp(in note: Note, only: Set<String>? = nil) -> [String] {
        note.openTasks.compactMap(\.id).filter { only?.contains($0) ?? true }
    }
}

public extension Note {
    /// The note saying that it (or a task in it) was put back at this moment: every device that
    /// reads it knows the missing reminders went with the removal (`PutBackStamp`). A later
    /// put-back writes a later moment. `marks`: the tasks it is about; those of a put-back
    /// less than a week ago stay with them. Only open tasks of this note are named, and with
    /// none left the line goes (a line without marks would speak for the whole note).
    func saysPutBack(_ marks: some Sequence<String>, at moment: Date = Date()) -> Note {
        var all = Set(marks)
        if let last = PutBackStamp.moment(in: self), abs(moment.timeIntervalSince(last)) < PutBack.waitingLimit {
            all.formUnion(PutBackStamp.marks(in: self))
        }
        all.formIntersection(openTasks.compactMap(\.id))
        var note = self
        if all.isEmpty { note.frontmatter.remove(PutBackStamp.key) }
        else { note.frontmatter.set(PutBackStamp.key, PutBackStamp.words(for: moment, marks: all.sorted())) }
        return note
    }

    /// The note with a new hidden mark on each open task in `ids`; nothing else in it changes.
    /// `taken`: marks that stand in other notes.
    func withFreshMarks(for ids: Set<String>, avoiding taken: Set<String> = []) -> Note {
        var used = taken.union(tasks.compactMap(\.id))
        var current = lines
        var changed = false
        for task in openTasks {
            guard let old = task.id, ids.contains(old), !PutBack.isFromAKey(old),
                  current.indices.contains(task.lineIndex) else { continue }
            let line = current[task.lineIndex]
            guard let mark = line.range(of: #"(?<=\s)\^"# + NSRegularExpression.escapedPattern(for: old) + #"(?=\s|$)"#,
                                        options: .regularExpression) else { continue }
            var new = TaskItem.makeID()
            while used.contains(new) { new = TaskItem.makeID() }
            used.insert(new)
            current[task.lineIndex] = line.replacingCharacters(in: mark, with: "^" + new)
            changed = true
        }
        guard changed else { return self }
        var note = self
        note.lines = current
        return note
    }
}
