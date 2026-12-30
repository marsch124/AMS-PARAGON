import SwiftUI
import ParagonCore

/// Build 423: **Undo after Make project.** The rules and the order of the writes are in the
/// Core (`MakeProjectUndo423.swift`); here is what the model does with them.
///
/// The offer is made in one place only (`makeProject(from:answers:)`, when the idea's line is
/// settled) and stays about ten seconds. A press goes through `undo()` (`UndoOffer.swift`),
/// which clears the offer first: a second press finds nothing.
extension AppModel {
    /// The undo slips, beside the slips of the making: on this device only, one file per
    /// notes folder.
    var makeProjectUndoSlips: MakeProjectUndoSlips? {
        guard let file = makeProjectSlips?.fileURL else { return nil }
        let name = file.lastPathComponent.replacingOccurrences(of: "make-project-", with: "make-project-undo-")
        return MakeProjectUndoSlips(fileURL: file.deletingLastPathComponent().appendingPathComponent(name))
    }

    /// The message with its **Undo**, for about ten seconds.
    func offerUndo(ofMaking undo: MakeProject.UndoSlip, saying message: String) {
        flash(message, offering: .madeProject(undo))
        flashLinger = MakeProject.undoSeconds
    }

    /// What is at the made project's place now.
    private enum MadeProjectNow {
        case here(Note)
        /// Not there any more (in Removed already, or removed by hand).
        case gone
        /// There, and cannot be read just now (still arriving from iCloud, half written).
        case notReadable
        /// Another note stands there: not the project that was made.
        case another
    }

    /// The project **as it is on disk now**: at its place, else (renamed or archived in those
    /// seconds) where the list knows its id.
    private func madeProject(of undo: MakeProject.UndoSlip, in vault: Vault) -> MadeProjectNow {
        var places = [undo.projectPath]
        if !undo.projectID.isEmpty, let moved = index.project(withID: undo.projectID)?.relativePath,
           moved != undo.projectPath {
            places.append(moved)
        }
        var another = false
        for place in places {
            do {
                let note = try vault.loadNote(relativePath: place)
                if vault.isProject(note, of: undo) { return .here(note) }
                another = true
            } catch VaultError.noteNotFound {
                continue
            } catch {
                return .notReadable
            }
        }
        return another ? .another : .gone
    }

    /// **Undo** on "… is a project now.": the idea goes back into the Inbox, then the project
    /// goes to Removed. The slip is written first, so the app closed half-way leaves the idea
    /// or the project (`finishMakeProjectUndos`). Whatever stops it is said, and the project
    /// stays; where trying again can help, the offer is made again.
    func undoMakeProject(_ undo: MakeProject.UndoSlip, afterWaiting: Bool = false) {
        guard let vault, let slips = makeProjectUndoSlips else { return }
        // Never in the middle of a sync (audit 24c): it would write the project back at its place.
        if isSyncing {
            guard !afterWaiting else {
                flash(MakeProject.UndoWords.stillBusy(undo), seconds: 8)
                return
            }
            flash(MakeProject.UndoWords.waitsForSync, seconds: 6)
            let root = vault.rootURL
            Task { @MainActor [weak self] in
                guard let self else { return }
                let free = await self.waitWhileSyncing()
                guard self.vault?.rootURL == root else { return }
                guard free else {
                    self.flash(MakeProject.UndoWords.stillBusy(undo), seconds: 8)
                    return
                }
                self.flushPendingEdits()
                self.undoMakeProject(undo, afterWaiting: true)
            }
            return
        }

        var project: Note?
        switch madeProject(of: undo, in: vault) {
        case .here(let note):
            project = note
        case .gone:
            // He removed it by hand in those seconds. Undo still brings the idea back: without
            // it there would be neither.
            project = nil
        case .notReadable:
            offerUndo(ofMaking: undo, saying: MakeProject.UndoWords.notReadable(undo))
            return
        case .another:
            flash(MakeProject.UndoWords.notThatProject(undo), seconds: 8)
            return
        }
        if let project {
            // Typing whose save was refused is not in the file, and would be left behind.
            guard !hasUnsavedWords(forNoteAt: project.relativePath) else {
                flash(MakeProject.UndoWords.unsavedWords(undo), seconds: 8)
                return
            }
            guard !notesBeingUpdated.contains(project.relativePath) else {
                offerUndo(ofMaking: undo, saying: MakeProject.UndoWords.beingUpdated(undo, inbox: false))
                return
            }
        }
        // A newer Inbox is on its way from iCloud: a write now could go over it (build 261).
        if undo.hasLines, let inboxPath = undo.inboxPath, notesBeingUpdated.contains(inboxPath) {
            offerUndo(ofMaking: undo, saying: MakeProject.UndoWords.beingUpdated(undo, inbox: true))
            return
        }

        // 1. The slip.
        do {
            try slips.add(undo)
        } catch {
            flash(MakeProject.UndoWords.deviceNotWritten(error.localizedDescription), seconds: 8)
            return
        }
        // 2. The idea, into the Inbox as it is on disk now.
        var wrote: (before: Note, after: Note)?
        let back = vault.putIdeaBack(undo, wrote: { wrote = ($0, $1) })
        if back == .later {
            slips.remove(undo)
            log("undo make project: the Inbox could not be written; \u{201C}\(undo.title)\u{201D} stays")
            offerUndo(ofMaking: undo, saying: MakeProject.UndoWords.inboxNotWritten(undo))
            return
        }
        // 3. The project, to Removed.
        var removed = false
        var failure: Error?
        if let project {
            do {
                removed = try vault.removeMadeProject(project)
            } catch {
                failure = error
            }
        }
        // 4. The slip goes. It stays when the project could not be moved: the idea is back, so
        // the next open finishes it.
        if failure == nil { slips.remove(undo) }
        let wasOpen = project.map { selectedNotePath == $0.relativePath } ?? false
        if removed, let project {
            logPutAway(.deleted, title: project.displayTitle, notePath: project.relativePath, noteTitle: project.displayTitle,
                       originalPath: project.relativePath, originalKind: project.kind.rawValue)
            if wasOpen { selectedNotePath = nil }
        }
        log("undo make project: \u{201C}\(undo.title)\u{201D} idea \(back), project \(removed ? "removed" : failure == nil ? "was gone" : "not removed")")
        reload()
        tellTheSync(ideaWrote: wrote, projectGone: removed ? project : nil)
        if let failure {
            log("undo make project: the project could not be removed: \(failure.localizedDescription)")
            flash(MakeProject.UndoWords.projectNotRemoved(undo), seconds: 10)
            return
        }
        let said = removed ? MakeProject.UndoWords.undone(undo, back) : MakeProject.UndoWords.projectWasGone(undo, back)
        guard undo.hasLines else {
            flash(said, seconds: 6)
            return
        }
        remindAgain(afterUndoing: undo)
        if wasOpen {
            // The page he was on is gone: back to where the idea is.
            flash(said, seconds: 6)
            openSection(.inbox)
        } else {
            flash(said, seconds: 6, showing: .section(.inbox))
        }
    }

    /// The sync's books, the way every other change made here keeps them: a hidden id that is
    /// back in the Inbox is no longer "removed here", and the tasks that went with the project
    /// are (their reminders go in the next quiet sync). Call it after the notes were read again.
    private func tellTheSync(ideaWrote: (before: Note, after: Note)?, projectGone: Note?) {
        if let ideaWrote { taskLinesLeft(before: ideaWrote.before, after: ideaWrote.after) }
        if let projectGone {
            var emptied = projectGone
            emptied.body = ""
            taskLinesLeft(before: projectGone, after: emptied)
        }
    }

    /// The next open after the app was closed in the middle of an Undo: each undo slip is
    /// finished (the idea is back and the project still there: the project goes to Removed)
    /// or forgotten (the idea never went back: the project stays). Called with every look at
    /// the waiting list, after `finishMakeProjects()`. Never silently.
    func finishMakeProjectUndos() {
        guard let vault, !vault.isArriving, !isSyncing, let slips = makeProjectUndoSlips else { return }
        let waiting = slips.all()
        guard !waiting.isEmpty else { return }
        let tooOld: (MakeProject.UndoSlip) -> Bool = { Date().timeIntervalSince($0.at) > 7 * 86_400 }
        var finished: [String] = []
        var forgotten: [String] = []
        var gone: [Note] = []
        for undo in waiting {
            var project: Note?
            switch madeProject(of: undo, in: vault) {
            case .here(let note):
                project = note
            case .gone:
                project = nil
            case .another:
                slips.remove(undo)
                forgotten.append(undo.title)
                continue
            case .notReadable:
                // Asked again next time; kept for a week like a slip of the making.
                if tooOld(undo) { slips.remove(undo) }
                continue
            }
            if let project, hasUnsavedWords(forNoteAt: project.relativePath) || notesBeingUpdated.contains(project.relativePath) {
                if tooOld(undo) { slips.remove(undo) }
                continue
            }
            switch vault.settleUndo(undo, project: project, removed: { gone.append($0) }) {
            case .undone(let removedNow):
                slips.remove(undo)
                remindAgain(afterUndoing: undo)
                if removedNow, let project {
                    finished.append(undo.title)
                    logPutAway(.deleted, title: project.displayTitle, notePath: project.relativePath, noteTitle: project.displayTitle,
                               originalPath: project.relativePath, originalKind: project.kind.rawValue)
                    if selectedNotePath == project.relativePath { selectedNotePath = nil }
                }
            case .forgotten:
                slips.remove(undo)
                forgotten.append(undo.title)
            case .later:
                if tooOld(undo) { slips.remove(undo) }
            }
        }
        guard !finished.isEmpty || !forgotten.isEmpty else { return }
        log("undo make project: after a restart \(finished.count) finished, \(forgotten.count) forgotten")
        if !gone.isEmpty {
            reload()
            for project in gone { tellTheSync(ideaWrote: nil, projectGone: project) }
        }
        var said: [String] = []
        if !finished.isEmpty { said.append(MakeProject.UndoWords.finishedAfterRestart(finished)) }
        if !forgotten.isEmpty { said.append(MakeProject.UndoWords.forgottenAfterRestart(forgotten)) }
        flash(said.joined(separator: " "), seconds: 10)
    }
}
