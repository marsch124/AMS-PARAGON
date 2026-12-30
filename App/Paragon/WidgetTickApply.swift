import Foundation
import ParagonCore

extension AppModel {
    /// Writes the tasks ticked on a widget into their notes (build 317).
    ///
    /// **The widget only leaves a line in the shared folder** (`WidgetTickQueue`); the tick
    /// itself is made here, by `toggle`, the one path every tick in the app takes — it writes
    /// what is being typed first, makes a repeating task's next copy, meets the "changed on
    /// disk" check and reaches Reminders at the next sync. Called at launch, when PARAGON comes
    /// to the front, and by the ten-second look while it is open (the Mac's widget is used
    /// with the app open).
    ///
    /// **A tick only ever lands on the task it was made on** (`WidgetTick.outcome`): a task
    /// that is gone or already done is skipped, and a tick whose note is still coming from
    /// iCloud goes back into the file and waits. A tick that could not be made is said, once
    /// (audit finding 17); one whose task is done already is not.
    func applyWidgetTicks() {
        // Build 425: not in the few seconds after a start or a return; the pause calls this at
        // its end (`drainOutboxAtFront`). The ticks stay in their file.
        guard !frontPausePending else { return }
        // No notes at all: the notes folder could not be read (there is always an Inbox). Every
        // tick would be judged "task gone", so they are left in their file for the next look.
        guard let vault, !notes.isEmpty, let container = Self.widgetContainerURL else { return }
        let queue = WidgetTickQueue(container: container)
        // Build 414: the ticks stay in their file until they are in the notes (`take`, then
        // `finish`). Until then the file was emptied first, and an app closed in that moment
        // lost every tick it had taken.
        let taken = queue.take()
        let ticks = taken.ticks
        guard !ticks.isEmpty else { return queue.finish(taken, waiting: []) }
        // Review of build 317: what is being typed is written before a task is looked for. He
        // may have ticked the same task in the editor a moment ago; found "open" in the copy
        // from before that, a repeating task would get a second next copy.
        flushPendingEdits()
        var waiting: [WidgetTick] = []
        var done: [String] = []
        var notMade: [String] = []
        var settled = 0
        /// The ticks that are in their notes now.
        var inNotes: [WidgetTick] = []
        let hadProblem = errorMessage != nil
        /// What to do with the tick now, as the notes are now.
        func outcome(of tick: WidgetTick) -> (note: Note?, outcome: WidgetTick.Outcome) {
            let note = tick.home(here: note(at: tick.notePath), in: index)
            // A note whose file could not be read this time is no more "gone" than one iCloud
            // still brings; but it is not waited for longer than a day.
            return (note, tick.outcome(in: note, notesStillArriving: !notesWaitingForCloud.isEmpty,
                                       noteBeingUpdated: notesBeingUpdated.contains(note?.relativePath ?? tick.notePath),
                                       noteUnreadable: unreadableNotes.contains(tick.notePath),
                                       listStillComing: vault.isArriving))
        }
        func wait(_ tick: WidgetTick) {
            let unreadable = note(at: tick.notePath) == nil && unreadableNotes.contains(tick.notePath)
            waiting.append(tick.markingUnreadable(unreadable))
        }
        /// Nothing open to tick: fine when the task is done already, else he is told.
        func gone(_ tick: WidgetTick, in note: Note?) {
            if tick.isDone(in: note) {
                settled += 1
                inNotes.append(tick)
            } else {
                notMade.append(WidgetSnapshot.widgetTitle(tick.title))
                log("widget tick dropped, task not found open: \(tick.notePath)")
            }
        }
        /// Ticks the task with the moment of the press, once the queue knows it was begun (build
        /// 425): without that, a run closed right after the save could tick a repeat twice.
        func write(_ tick: WidgetTick, on task: TaskItem, in note: Note) -> Bool {
            guard queue.begin(tick, in: note, of: taken) else {
                log("widget tick waits: its note in the queue could not be written")
                return false
            }
            toggle(TaskRef(notePath: note.relativePath, noteTitle: note.displayTitle, task: task), at: tick.moment())
            return true
        }
        for tick in ticks {
            // Read again for each one: the tick before it may have changed the same note.
            let first = outcome(of: tick)
            switch first.outcome {
            case .tick(let task):
                guard let note = first.note else { continue }
                guard write(tick, on: task, in: note) else {
                    wait(tick)
                    continue
                }
                // Review of build 317: a tick is only reported when it is in the note. The save
                // is refused when the file changed on disk since the last look (this runs before
                // the ten-second look reads it); the notes are fresh then, so it is tried once
                // more on the task as the file has it — and dropped if that fails too.
                //
                // Audit finding 17 c: "refused" is read off the note itself (`landed`), not off
                // a task that looks open: a repeating task's next time can look just the same.
                func isIn() -> Bool {
                    guard let now = self.note(at: note.relativePath) else { return false }
                    return tick.landed(before: note, after: now)
                }
                if isIn() {
                    done.append(WidgetSnapshot.widgetTitle(task.title))
                    inNotes.append(tick)
                    continue
                }
                let second = outcome(of: tick)
                switch second.outcome {
                case .tick(let again):
                    guard let fresh = second.note else { continue }
                    guard write(tick, on: again, in: fresh) else {
                        wait(tick)
                        continue
                    }
                    if let now = self.note(at: fresh.relativePath), tick.landed(before: fresh, after: now) {
                        done.append(WidgetSnapshot.widgetTitle(task.title))
                        inNotes.append(tick)
                        // "Please make your change again" is not said for a change that was made again.
                        if !hadProblem { errorMessage = nil }
                    } else {
                        if !hadProblem { errorMessage = nil }
                        notMade.append(WidgetSnapshot.widgetTitle(tick.title))
                        log("widget tick dropped, the note could not be saved: \(tick.notePath)")
                    }
                case .wait:
                    // The re-read found a newer copy on its way from iCloud.
                    if !hadProblem { errorMessage = nil }
                    wait(tick)
                case .gone:
                    // He changed nothing in the app himself: only the line about the tick is said.
                    if !hadProblem { errorMessage = nil }
                    gone(tick, in: second.note)
                }
            case .wait:
                wait(tick)
            case .gone:
                gone(tick, in: first.note)
            }
        }
        queue.finish(taken, waiting: waiting)
        // Only waiting ticks: nothing changed, so the widgets are not redrawn every ten seconds.
        guard !done.isEmpty || !notMade.isEmpty || settled > 0 else { return }
        var said: [String] = []
        if done.count == 1 {
            said.append("Ticked on the widget: \(done[0])")
        } else if done.count > 1 {
            said.append("\(done.count) tasks ticked on the widget.")
        }
        if let problem = WidgetTick.notMadeMessage(notMade) {
            // Longer than usual: it asks him to do something.
            // Build 426: kept until he is there, when this runs in the background.
            sayOrKeep((said + [problem]).joined(separator: said.isEmpty || said[0].hasSuffix(".") ? " " : ". "), seconds: 10)
        } else if !said.isEmpty {
            flash(said[0])
        }
        // At once, not in two seconds: the widget is drawing these lines ticked from the file
        // just emptied, and the new summary is what takes them off.
        if notesTheWidgetsWaitFor.isEmpty {
            writeWidgetSnapshot(force: true)
        } else {
            takeOffWidgets(inNotes)
        }
    }
}
