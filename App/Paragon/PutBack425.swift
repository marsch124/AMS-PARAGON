import EventKit
import SwiftUI
import ParagonCore

/// Build 425: tasks that come back after their reminders were removed (`PutBack`).
extension AppModel {
    /// The idea of an undone Make project: only its own line, and only when it had a mark.
    func remindAgain(afterUndoing undo: MakeProject.UndoSlip) {
        guard let path = undo.inboxPath, let id = undo.taskID else { return }
        remindAgain(afterPuttingBack: path, only: [id])
    }

    /// Looks in Apple Reminders for the reminders of this note's open tasks. Tasks that have
    /// none any more get a new hidden mark, so the other device does not take the missing
    /// reminder for one he deleted and cancel the task; then two quiet syncs make new
    /// reminders (the first only notes a new line, the second makes its reminder).
    /// Nothing happens without access to Reminders, or when they are all still there.
    func remindAgain(afterPuttingBack path: String, only: Set<String>? = nil) {
        guard let root = vault?.rootURL, EKEventStore.authorizationStatus(for: .reminder) == .fullAccess else { return }
        Task { @MainActor [weak self] in
            guard let self, await self.waitWhileSyncing(), let vault = self.vault, vault.rootURL == root,
                  let note = try? vault.loadNote(relativePath: path), note.frontmatter.string("sync") != "false" else { return }
            let ids = PutBack.toLookUp(in: note, only: only)
            guard !ids.isEmpty else { return }
            let found: [String: [ReminderRecord]]
            do {
                found = try await self.remindersStore.remindersMarked(Set(ids))
            } catch {
                self.log("put back: Reminders could not be read, the tasks keep their marks: \(error.localizedDescription)")
                return
            }
            let gone = PutBack.gone(ids, found: found, repeating: Set(note.openTasks.filter { $0.repeatRule != nil }.compactMap(\.id)))
            guard !gone.isEmpty, await self.waitWhileSyncing(), self.vault === vault else { return }
            // As it is now: he may have typed in it while Reminders answered.
            self.flushPendingEdits()
            guard let now = try? vault.loadNote(relativePath: path) else { return }
            let fresh = now.withFreshMarks(for: gone, avoiding: self.index.taskMarks())
            if fresh.text != now.text {
                guard self.save(fresh) else { return }
                self.log("put back: \(gone.count) task(s) of \(path) get new reminders")
            }
            guard self.autoSyncMinutes > 0 else { return }
            await self.syncNow(quietly: true)
            try? await Task.sleep(for: .seconds(3))
            guard self.vault === vault else { return }
            await self.syncNow(quietly: true)
        }
    }
}
