import Foundation
import ParagonCore

// What the app says about a notes folder that is not all here (audit finding 57: the third of
// three slices taken out of AppModel.swift). **Only the questions and their words**: is a note
// still coming, why a write across the whole folder is refused, the sidebar's warning line.
// The lists they read (`notesWaitingForCloud`, `notesBeingUpdated`, `unreadableNotes`,
// `cloudDownloads`) and everything that fills them — the iCloud pass, the re-reads, Safety,
// the backups — stay in AppModel.swift. Nothing was changed in the move.

extension AppModel {
    /// True while the Inbox note itself has not reached this device (build 261), or the folder is
    /// still being listed and it is not in the list yet.
    var inboxIsComingFromCloud: Bool {
        guard let vault else { return false }
        return isStillComing(vault.config.inboxFile)
    }

    /// True for a note that is not here, but may only not have come from iCloud yet.
    func isStillComing(_ path: String) -> Bool {
        guard let vault, index.note(path: path) == nil else { return false }
        return vault.isArriving || notesWaitingForCloud.contains(path) || CloudFiles.presence(of: vault.url(for: path)) == .away
    }

    /// The one refusal for every write that reaches across the whole vault — a sync, its
    /// rehearsal, a tag changed everywhere, a note renamed with its links (build 261). A note not
    /// on this device would be left out in silence, and one read from an older copy would be
    /// written over the newer version. Returns the reason, or nil when the vault is all here.
    func partVaultReason(for what: String) -> String? {
        let waiting = notesWaitingForCloud.count
        let updating = notesBeingUpdated.count
        if waiting > 0 {
            return "\(waiting) note\(waiting == 1 ? " is" : "s are") still coming from iCloud, so \(what): "
                + "it would only reach part of your notes. Try again in a moment."
        }
        if updating > 0 {
            return "\(updating) note\(updating == 1 ? " is" : "s are") being updated from iCloud, so \(what): "
                + "it would write over the newer version. Try again in a moment."
        }
        return nil
    }

    /// One line for the sidebar when the vault is not all here, or nil when everything is.
    var vaultWarning: String? {
        let waiting = notesWaitingForCloud.count
        let unreadable = unreadableNotes.count
        if waiting > 0, unreadable > 0 {
            return "\(waiting) note\(waiting == 1 ? "" : "s") still coming from iCloud, \(unreadable) unreadable"
        }
        if waiting > 0 {
            return "\(waiting) note\(waiting == 1 ? "" : "s") still coming from iCloud"
        }
        if unreadable > 0 {
            return "\(unreadable) note\(unreadable == 1 ? "" : "s") could not be read"
        }
        return nil
    }

    /// Asks iCloud again for whatever is missing and re-reads the vault. The button behind the
    /// warning, for when waiting has gone on long enough to want a nudge.
    func fetchMissingNotes() {
        fetchCloudFiles(force: true)
        reload()
    }

    /// The names of templates iCloud is still fetching, so the list can say so instead of
    /// looking as if they never arrived.
    var templatesFromCloud: [String] {
        guard let vault else { return [] }
        let prefix = "\(vault.config.templatesFolder)/"
        return cloudDownloads.compactMap { path in
            guard path.hasPrefix(prefix), path.hasSuffix(".md") else { return nil }
            return String(path.dropFirst(prefix.count).dropLast(3))
        }
    }
}
