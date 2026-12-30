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
    /// Written down first (`PutBack.Waiting`), so a look that could not be made is made later.
    func remindAgain(afterPuttingBack path: String, only: Set<String>? = nil) {
        guard let vault, EKEventStore.authorizationStatus(for: .reminder) == .fullAccess,
              let marks = only.map({ $0.sorted() }) ?? (try? vault.loadNote(relativePath: path)).map({ PutBack.toLookUp(in: $0) }),
              !marks.isEmpty else { return }
        let new = PutBack.Waiting(root: vault.rootURL.path, path: path, marks: marks, since: Date())
        Self.putBacksWaiting = PutBack.adding(new, to: Self.putBacksWaiting)
        lookAtPutBacks()
    }

    private static let putBacksKey = "putBacksWaiting425"
    private static var putBacksBeingLookedAt = false
    private static var putBacksWaiting: [PutBack.Waiting] {
        get {
            (UserDefaults.standard.data(forKey: putBacksKey)).flatMap { try? JSONDecoder().decode([PutBack.Waiting].self, from: $0) } ?? []
        }
        set {
            if newValue.isEmpty { UserDefaults.standard.removeObject(forKey: putBacksKey) }
            else if let data = try? JSONEncoder().encode(newValue) { UserDefaults.standard.set(data, forKey: putBacksKey) }
        }
    }

    /// The put-backs that still wait for their look. Also called with every look at the
    /// waiting list (`drainOutbox`); one at a time.
    func lookAtPutBacks() {
        guard !Self.putBacksBeingLookedAt, let vault, !Self.putBacksWaiting.isEmpty,
              EKEventStore.authorizationStatus(for: .reminder) == .fullAccess else { return }
        Self.putBacksWaiting = PutBack.current(Self.putBacksWaiting, now: Date())
        Self.putBacksBeingLookedAt = true
        Task { @MainActor [weak self] in
            var tried: [PutBack.Waiting] = []
            var needsSync = false
            // Read afresh each time: one may be added while another is looked at.
            while let self, self.vault === vault,
                  let next = Self.putBacksWaiting.first(where: { $0.root == vault.rootURL.path && !tried.contains($0) }) {
                tried.append(next)
                guard let madeNew = await self.lookAt(next, in: vault) else { continue }
                Self.putBacksWaiting = Self.putBacksWaiting.filter { $0 != next }
                needsSync = needsSync || madeNew
            }
            Self.putBacksBeingLookedAt = false
            guard needsSync, let self, self.vault === vault, self.autoSyncMinutes > 0 else { return }
            await self.syncNow(quietly: true)
            try? await Task.sleep(for: .seconds(3))
            guard self.vault === vault else { return }
            await self.syncNow(quietly: true)
        }
    }

    /// Nil: not now, it is asked again. Else it is done; true when tasks need new reminders.
    private func lookAt(_ waiting: PutBack.Waiting, in vault: Vault) async -> Bool? {
        guard await waitWhileSyncing(), self.vault === vault else { return nil }
        var path = waiting.path
        let marks = Set(waiting.marks)
        if !CloudFiles.exists(vault.url(for: path)) {
            // Renamed or moved since: where its tasks are now.
            guard let now = notes.first(where: { !$0.isConflictCopy && !marks.isDisjoint(with: PutBack.toLookUp(in: $0)) }) else {
                return vault.isArriving || !notesWaitingForCloud.isEmpty ? nil : false
            }
            path = now.relativePath
        }
        guard let note = try? vault.loadNote(relativePath: path) else { return nil }
        guard note.frontmatter.string("sync") != "false" else { return false }
        let ids = PutBack.toLookUp(in: note, only: marks)
        guard !ids.isEmpty else { return false }
        let found: [String: [ReminderRecord]]
        do {
            found = try await remindersStore.remindersMarked(Set(ids))
        } catch {
            log("put back: Reminders could not be read, looked at again later: \(error.localizedDescription)")
            return nil
        }
        let gone = PutBack.gone(ids, found: found, repeating: Set(note.openTasks.filter { $0.repeatRule != nil }.compactMap(\.id)))
        guard !gone.isEmpty else { return false }
        guard await waitWhileSyncing(), self.vault === vault, !notesBeingUpdated.contains(path) else { return nil }
        // As it is now: he may have typed in it while Reminders answered.
        flushPendingEdits()
        guard let now = try? vault.loadNote(relativePath: path) else { return nil }
        let fresh = now.withFreshMarks(for: gone, avoiding: index.taskMarks())
        if fresh.text != now.text {
            guard save(fresh.saysPutBack()) else { return nil }
            log("put back: \(gone.count) task(s) of \(path) get new reminders")
        }
        return true
    }
}
