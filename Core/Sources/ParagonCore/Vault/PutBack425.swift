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

    /// The open tasks that need a look at Reminders. `only`: just these ids (Undo).
    public static func toLookUp(in note: Note, only: Set<String>? = nil) -> [String] {
        note.openTasks.compactMap(\.id).filter { only?.contains($0) ?? true }
    }
}

public extension Note {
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
