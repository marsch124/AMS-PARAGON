import Foundation
import ParagonCore

// The short message at the foot of the window (audit finding 57: the first of three slices
// taken out of AppModel.swift). Only the functions live here. What they keep — the message,
// its Undo offer, its place, how long it stays — is still declared in AppModel.swift, beside
// the rule that ties them together (`lastCaptureMessage`'s observer). Nothing was changed in
// the move.

extension AppModel {
    /// A short, non-modal message in the bottom banner. Any Undo that was on offer goes with the
    /// message it belonged to (see `lastCaptureMessage`).
    func flash(_ message: String) {
        lastCaptureMessage = message
    }

    /// A message that must stay longer than the usual two and a half seconds, for the one caller
    /// whose words carry a caution that would be gone before it could be read (**Start the day**,
    /// when notes are still coming from iCloud, build 277). An opt-in: every other message keeps
    /// its time.
    func flash(_ message: String, seconds: Double) {
        lastCaptureMessage = message
        flashLinger = seconds
    }

    /// Build 393: a message that carries a place. The capsule gets a **Show** button that goes
    /// there, so the words need not explain where to look. Stays a little longer than a plain
    /// message, as a message with an Undo does.
    func flash(_ message: String, seconds: Double? = nil, showing place: FlashPlace) {
        lastCaptureMessage = message
        flashLinger = seconds ?? 6
        flashPlace = place
    }

    /// A press on **Show**: the message goes, and the place opens (the phone picks its tab or page).
    func showFlashPlace() {
        guard let place = flashPlace else { return }
        clearCaptureMessage()
        switch place {
        case .section(let section):
            openSection(section)
        case .note(let path):
            if let target = note(at: path) { show(target) }
        }
    }

    /// A message with an **Undo** button (build 277), for the two one-press changes that
    /// cannot be undone by hand: the move of every overdue task to one date, and a deleted
    /// Inbox line. The offer is numbered; see `undoOfferCount`.
    func flash(_ message: String, offering change: UndoableChange) {
        lastCaptureMessage = message
        undoOfferCount += 1
        undoOffer = UndoOffer(id: undoOfferCount, change: change)
    }

    /// A message that replaces the one showing and keeps its Undo: the focus notification's
    /// notice is *added to* a message already on screen (build 257), and must not end the offer
    /// that message carries.
    func flashKeepingUndo(_ message: String) {
        keepingUndoOffer = true
        lastCaptureMessage = message
        keepingUndoOffer = false
    }

    func clearCaptureMessage() {
        lastCaptureMessage = nil
    }

    /// Ends every message a moment after the view would have (build 381; see `flashEnd` in
    /// `AppModel.swift`). Called by `lastCaptureMessage` whenever it is set.
    func scheduleFlashEnd() {
        flashEnd?.cancel()
        guard lastCaptureMessage != nil else { return }
        flashNumber += 1
        let number = flashNumber
        flashEnd = Task { @MainActor [weak self] in
            // The caller sets `flashLinger` or the Undo offer right after the message.
            try? await Task.sleep(for: .milliseconds(50))
            guard let self, !Task.isCancelled else { return }
            var seconds = self.flashLinger ?? UndoWording.secondsOnScreen(offersUndo: self.undoOffer != nil)
            #if DEBUG
            if self.undoOffer != nil && TestVault.isWanted { seconds = 60 }
            #endif
            try? await Task.sleep(for: .seconds(seconds + 0.5))
            guard !Task.isCancelled, number == self.flashNumber else { return }
            self.clearCaptureMessage()
        }
    }
}
