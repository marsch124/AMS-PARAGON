import SwiftUI
import ParagonCore

/// **Undo for the one-press changes (build 277).** Two things happen in one press, with no
/// question first, and neither could be put right by hand:
///
/// - the two buttons over Today's **Overdue** list give every overdue task the same new date.
///   Build 221 said "every task is still there and can be moved again". Each task had its own
///   old date and nobody remembers them, so that was not true;
/// - **Delete** in the Inbox. He chose not to be asked first (2 November 2026), so the answer
///   to a slip has to come afterwards.
///
/// The message at the foot of the window gets an **Undo** button for about eight seconds. What
/// Undo may write is decided in Core (`TaskUndo.swift`, tested): only what is still exactly as
/// the press left it. This file keeps the record a press leaves behind, hands it back, and says
/// what happened.

/// What an Undo would undo.
enum UndoableChange {
    /// Tasks given a new date, each with the date it had.
    case dates([MovedTask])
    /// A task line deleted, with what was around it.
    case deletion(RemovedTask)
    /// A line turned into a note of its own: the line, and the note as it was made.
    case madeNote(RemovedTask, Note)
    /// A captured note removed from the Inbox.
    case inboxNote(InboxNotes.Removed)
    /// Build 421: a line taken out of a project's Material: the line as it stood, and the project.
    case material(line: String, title: String, path: String)
    /// Build 423: a project made with Make project: what puts its idea back (`MakeProjectUndo423.swift`).
    case madeProject(MakeProject.UndoSlip)
}

/// Build 393: where a message's **Show** button goes.
enum FlashPlace: Equatable {
    /// A whole screen (the phone picks its tab or page).
    case section(SidebarSection)
    /// One note, by its path.
    case note(String)
}

/// The Undo on offer under the message at the foot of the window.
struct UndoOffer {
    /// Counts up with every offer, so the overlay can tell a second offer from the first even
    /// when the words are the same.
    let id: Int
    let change: UndoableChange
}

extension AppModel {
    /// Puts back what the message on screen says was done. **The offer is cleared first**, so a
    /// second press — a double tap, or a click while the first is still being written — finds
    /// nothing and does nothing. The answer is an ordinary message with no Undo of its own.
    func undo() {
        guard let offer = undoOffer else { return }
        undoOffer = nil
        flushPendingEdits()
        guard vault != nil else { return }
        switch offer.change {
        case .dates(let moves):
            putDatesBack(moves)
        case .deletion(let removed):
            putLineBack(removed)
        case .madeNote(let removed, let made):
            unmakeNote(made, puttingBack: removed)
        case .inboxNote(let removed):
            putNoteBack(removed)
        case .material(let line, let title, let path):
            putMaterialBack(line, title: title, path: path)
        case .madeProject(let made):
            undoMakeProject(made)
        }
    }

    /// The line goes back first, and only when it is there does the note go to Deleted. **Only a
    /// note that is still exactly as it was made**: with anything written in it since, nothing
    /// is undone, because both together would double the line and the other way lose his words.
    /// Not through `trash(_:)`: that asks about the note's reminders, and those are the line's.
    private func unmakeNote(_ made: Note, puttingBack removed: RemovedTask) {
        guard let vault else { return }
        // `undo()` has just written what the editors held, so typing shows in the file's words
        // below. Typing whose save was refused does not, and it would go with the note.
        guard !hasUnsavedWords(forNoteAt: made.relativePath),
              !notesBeingUpdated.contains(made.relativePath),
              let now = try? vault.loadNote(relativePath: made.relativePath), now.text == made.text else {
            flash(UndoWording.madeNoteChanged(title: made.displayTitle))
            return
        }
        guard putLineBack(removed) else { return }
        let place = note(at: removed.notePath)?.displayTitle ?? ((removed.notePath as NSString).lastPathComponent as NSString).deletingPathExtension
        do {
            try vault.trash(now)
            if selectedNotePath == made.relativePath { selectedNotePath = nil }
            reload()
            flash(UndoWording.noteUnmade(title: made.displayTitle, backIn: place))
        } catch {
            log("undo: the note could not be removed: \(error.localizedDescription)")
            flash(UndoWording.madeNoteStays(title: made.displayTitle, backIn: place))
        }
    }

    /// The bin on a captured note in the Inbox. No question first; the message has an **Undo**.
    func removeInboxNote(_ line: InboxNotes.Line, from path: String) {
        flushPendingEdits()
        guard var inbox = note(at: path) else { return }
        guard let removed = InboxNotes.remove(line, from: &inbox) else {
            flash("\u{201C}\(line.text)\u{201D} has changed meanwhile, so it was not removed.")
            return
        }
        guard withAnimation(Motion.settle, { save(inbox) }) else { return }
        log("removed a captured note from \(path)")
        flash("Removed \u{201C}\(removed.words)\u{201D}", offering: .inboxNote(removed))
    }

    /// Put back by adding its line, as a deleted task is (`putLineBack`), with the same refusals.
    private func putNoteBack(_ removed: InboxNotes.Removed) {
        guard let vault else { return }
        guard let current = note(at: removed.notePath) else {
            flash(UndoWording.noteMissing(title: removed.words))
            return
        }
        guard !notesBeingUpdated.contains(removed.notePath) else {
            flash(UndoWording.noteBeingUpdated(title: removed.words))
            return
        }
        var added = false
        let result = vault.saveEach([current]) { fresh in
            var updated = fresh
            added = InboxNotes.putBack(removed, into: &updated)
            return added ? updated : nil
        }
        reload()
        if !result.isComplete {
            log("could not put a captured note back: \(result.failed)")
            flash(UndoWording.notWritten(title: removed.words))
        } else {
            flash(added ? "\u{201C}\(removed.words)\u{201D} put back."
                        : UndoWording.deletionUndone(title: removed.words, .alreadyThere))
        }
    }

    /// Every note that was written is read again by `saveEach` if it changed on disk meanwhile,
    /// and the undo is worked out against what is there then (`Note.undoingDateMoves`). A task
    /// that is not provably as the move left it is named in the answer, with the reason.
    private func putDatesBack(_ moves: [MovedTask]) {
        guard let vault else { return }
        var byNote: [String: [MovedTask]] = [:]
        for move in moves where move.changedTheDate { byNote[move.notePath, default: []].append(move) }
        let total = byNote.values.reduce(0) { $0 + $1.count }

        var touched: [Note] = []
        var skipped: [SkippedTask] = []
        for path in byNote.keys.sorted() {
            let list = byNote[path] ?? []
            let found = note(at: path)
            if let found, !notesBeingUpdated.contains(path) {
                touched.append(found)
            } else {
                // The note is not in the list any more, or a newer copy of it is on its way from
                // iCloud and this one cannot prove anything.
                let reason: UndoSkip = found == nil ? .gone : .changed
                for move in list { skipped.append(SkippedTask(title: move.title, reason: reason)) }
            }
        }

        var restoredByNote: [String: [MovedTask]] = [:]
        var skippedByNote: [String: [SkippedTask]] = [:]
        let result = vault.saveEach(touched) { note in
            let attempt = note.undoingDateMoves(byNote[note.relativePath] ?? [])
            // Overwritten if the write is tried again on a fresh copy.
            restoredByNote[note.relativePath] = attempt.restored
            skippedByNote[note.relativePath] = attempt.skipped
            return attempt.restored.isEmpty ? nil : attempt.note
        }
        reload()

        var restoredCount = 0
        for note in touched {
            let path = note.relativePath
            skipped += skippedByNote[path] ?? []
            let restored = restoredByNote[path] ?? []
            if result.failed.contains(path) {
                for move in restored { skipped.append(SkippedTask(title: move.title, reason: .notWritten)) }
            } else {
                restoredCount += restored.count
            }
        }
        if !result.isComplete { log("could not put dates back: \(result.failed)") }
        log("undo: \(restoredCount) of \(total) dates put back")
        if restoredCount > 0 { datesChangedHere() }   // build 425: Reminders learns of it shortly
        flash(UndoWording.datesPutBack(total: total, restored: restoredCount, skipped: skipped))
    }

    /// A deleted line is put back by **adding** it (`Note.putBack`), so a capture that arrived
    /// since, or an edit from another device, is never written over.
    /// True when it is back.
    @discardableResult
    private func putLineBack(_ removed: RemovedTask) -> Bool {
        guard let vault else { return false }
        guard let current = note(at: removed.notePath) else {
            flash(UndoWording.noteMissing(title: removed.title))
            return false
        }
        // A newer copy of this note is on its way from iCloud, and `Vault.save` compares against
        // the local date, so it would not notice a write over the stale one (build 261): the same
        // refusal the dates' Undo has.
        guard !notesBeingUpdated.contains(removed.notePath) else {
            log("undo refused, note is being updated from iCloud: \(removed.notePath)")
            flash(UndoWording.noteBeingUpdated(title: removed.title))
            return false
        }
        // Build 425: a sync has dealt with the removal already, or is at it now, so its
        // reminder may be gone.
        // Else the reminder still stands, and nothing needs saying.
        let reminderMayBeGone = removed.id.map { isSyncing || !removedHere.contains($0) } ?? false
        var outcome: TaskPutBack = .alreadyThere
        let result = vault.saveEach([current]) { fresh in
            var updated = fresh
            outcome = updated.putBack(removed)
            if reminderMayBeGone, outcome != .alreadyThere {
                updated = updated.saysPutBack(Set(updated.tasks.compactMap(\.id)).subtracting(fresh.tasks.compactMap(\.id)))
            }
            return outcome == .alreadyThere ? nil : updated
        }
        reload()
        if result.isComplete, outcome != .alreadyThere { noLongerRemovedHere(id: removed.id) }
        if result.isComplete, outcome != .alreadyThere { datesChangedHere() }   // build 425
        if !result.isComplete {
            log("could not put \"\(removed.title)\" back: \(result.failed)")
            flash(UndoWording.notWritten(title: removed.title))
            return false
        }
        log("undo: \"\(removed.title)\" \(outcome)")
        flash(UndoWording.deletionUndone(title: removed.title, outcome))
        return outcome != .alreadyThere
    }
}

/// The message at the foot of the window, with an **Undo** button when the message carries one.
///
/// **Without an offer it is exactly what it was** — one `Text` in a material capsule — so the
/// ordinary messages look as they always did. With an offer the capsule gets the button after
/// the words, and a taller tap area on the phone, where a thumb needs more than a line of text.
/// The timing is the overlay's (`ContentView`), not this view's: its wait is a `.task`, the same
/// one that has always cleared the message.
struct FlashCapsule: View {
    let message: String
    let offersUndo: Bool
    let undo: () -> Void
    /// Build 393: goes to the place the message names, or nil when it names none.
    var show: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 8) {
            Text(message)
                .font(Txt.value)
                .accessibilityIdentifier("flash.message")
            if offersUndo {
                Button(action: undo) {
                    Text("Undo")
                        .font(Txt.value.weight(.semibold))
                        .padding(.horizontal, 6)
                        .frame(minHeight: undoHeight)
                        // The tap area is the label, so the room goes inside it (build 186).
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.accentColor)
                .accessibilityIdentifier("flash.undo")
            }
            if let show {
                Button(action: show) {
                    Text("Show")
                        .font(Txt.value.weight(.semibold))
                        .padding(.horizontal, 6)
                        .frame(minHeight: undoHeight)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.accentColor)
                .accessibilityIdentifier("flash.show")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, (offersUndo || show != nil) ? 2 : 8)
        .background(.regularMaterial, in: Capsule())
    }

    /// A finger needs about 40 points; a pointer needs far less.
    private var undoHeight: CGFloat {
        #if os(iOS)
        return 40
        #else
        return 24
        #endif
    }
}
