import SwiftUI
import ParagonCore
#if os(macOS)
import AppKit
#endif

// Build 393, the lane "jump": the Jump field (pick 1), Show on the Map (pick 6) and the log
// behind Where did it go? (pick 24). Kept in a file of its own so the big AppModel changes in
// as few places as possible.

// MARK: Show on the Map (pick 6)

/// The note the Map is asked to show. `count` makes a second ask for the same note a new one.
struct MapFocus: Equatable {
    let path: String
    let count: Int
    let at: Date
}

// MARK: The log of what was put away (pick 24)

/// Kept on this device only, in the app's settings: what a phone put away says nothing of the
/// Mac, and nothing of it belongs in the notes folder.
enum PutAwayStore {
    static let key = "putAway.log"

    static func load() -> [PutAwayEntry] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let log = try? JSONDecoder().decode([PutAwayEntry].self, from: data) else { return [] }
        return Array(log.prefix(PutAwayRule.kept))
    }

    static func save(_ log: [PutAwayEntry]) {
        if let data = try? JSONEncoder().encode(Array(log.prefix(PutAwayRule.kept))) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

extension AppModel {
    /// One thing was put away: it goes first in the log (at most 50).
    func logPutAway(_ kind: PutAwayEntry.Kind, title: String, notePath: String, noteTitle: String,
                    taskID: String? = nil, originalPath: String? = nil, originalKind: String? = nil,
                    originalStatus: String? = nil, originalSyncOff: Bool? = nil) {
        // Work is kept apart: nothing from a Work note is listed here.
        if let vault, vault.isWorkPath(notePath) || vault.isWorkPath(originalPath ?? "") { return }
        let entry = PutAwayEntry(when: Date(), kind: kind, title: title, notePath: notePath, noteTitle: noteTitle,
                                 taskID: taskID, originalPath: originalPath, originalKind: originalKind,
                                 originalStatus: originalStatus, originalSyncOff: originalSyncOff)
        putAwayLog = PutAwayRule.remembering(entry, in: putAwayLog)
        PutAwayStore.save(putAwayLog)
    }

    private func forgetPutAway(_ entry: PutAwayEntry) {
        putAwayLog = putAwayLog.filter { $0.id != entry.id }
        PutAwayStore.save(putAwayLog)
    }

    /// The task of an entry, found again in its note as it is now, and only when it is still in
    /// the state the entry put it in (done, dropped, someday).
    func putAwayTask(for entry: PutAwayEntry) -> TaskRef? {
        guard let note = note(at: entry.notePath) else { return nil }
        let matches = note.tasks.filter { task in
            if let id = entry.taskID, task.id != id { return false }
            if entry.taskID == nil, task.title != entry.title,
               !(entry.kind == .someday && task.settingSomeday(false).title == entry.title) { return false }
            switch entry.kind {
            case .done: return task.status == .done
            case .dropped: return task.status == .cancelled
            case .someday: return task.isSomeday && task.status == .open
            case .archived, .deleted: return false
            }
        }
        // Only when it is certain which line is meant: exactly one line fits. Two lines with the
        // same words (a task ticked every week) give no Put back rather than the wrong one. A
        // repeating task has already made its next line, so reopening it would leave two.
        guard matches.count == 1, let found = matches.first else { return nil }
        if entry.kind != .someday, found.repeatRule != nil { return nil }
        return TaskRef(notePath: note.relativePath, noteTitle: note.displayTitle, task: found)
    }

    /// The deleted note an entry stands for, while it still waits in Deleted.
    func putAwayDeleted(for entry: PutAwayEntry) -> DeletedNote? {
        deletedNotes.filter { $0.originalPath == (entry.originalPath ?? "") && $0.title == entry.title }
            .max { $0.deletedAt < $1.deletedAt }
    }

    func canPutBack(_ entry: PutAwayEntry) -> Bool {
        switch entry.kind {
        case .done, .someday, .dropped:
            return putAwayTask(for: entry) != nil
        case .archived:
            guard let note = note(at: entry.notePath) else { return false }
            return note.kind == .archive && !(entry.originalPath ?? "").isEmpty
        case .deleted:
            return putAwayDeleted(for: entry) != nil
        }
    }

    var putAwayRows: [PutAwayRule.Row] {
        PutAwayRule.rows(putAwayLog, now: Date()) { canPutBack($0) }
    }

    /// **Put back**: the app's own undo of that thing — untick or reopen (`toggle`), not someday
    /// any more (`setSomeday`), out of the Archive, back from Deleted (`putBack`).
    func putBackFromLog(_ entry: PutAwayEntry) {
        switch entry.kind {
        // Build 394 (his 393 try-out: "the row just went away, where did it go?"): the message
        // names the note the task is open in again, and its Show button opens that note.
        case .done, .dropped:
            guard let ref = putAwayTask(for: entry) else { return }
            guard toggle(ref) else { return }
            flash("\u{201C}\(entry.title)\u{201D} is open again in \(noteName(entry.notePath))",
                  showing: .note(entry.notePath))
        case .someday:
            guard let ref = putAwayTask(for: entry) else { return }
            guard setSomeday(ref, false) else { return }
            flash("\u{201C}\(entry.title)\u{201D} is open again in \(noteName(entry.notePath))",
                  showing: .note(entry.notePath))
        case .archived:
            // The row stays when the note could not be moved (changed on another device, say).
            guard takeOutOfArchive(entry) else { return }
        case .deleted:
            guard let deleted = putAwayDeleted(for: entry) else { return }
            guard putBack(deleted) else { return }
        }
        forgetPutAway(entry)
    }

    /// The title of the note at this path, for a message.
    private func noteName(_ path: String) -> String {
        note(at: path).map { "\u{201C}\($0.displayTitle)\u{201D}" } ?? "its note"
    }

    private func takeOutOfArchive(_ entry: PutAwayEntry) -> Bool {
        flushPendingEdits()
        guard let vault, let note = note(at: entry.notePath), note.kind == .archive,
              let original = entry.originalPath, !original.isEmpty else { return false }
        let kind = entry.originalKind.flatMap(ParaKind.init(rawValue:)) ?? .project
        do {
            let back = try vault.takeOutOfArchive(note, backTo: original, kind: kind, status: entry.originalStatus,
                                                  syncWasOff: entry.originalSyncOff ?? false)
            noteMoves.record(from: note.relativePath, to: back.relativePath)
            if #available(iOS 26.0, macOS 26.0, *) { VoiceRecorder.lateSummaryMoved(from: note.relativePath, to: back.relativePath) }
            reload()
            flash("\u{201C}\(back.displayTitle)\u{201D} is out of the Archive")
            show(back)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// A press on a row opens where the thing is now: its note, or Deleted for a deleted note.
    func openWhereItIs(_ entry: PutAwayEntry) {
        switch entry.kind {
        case .done, .someday, .dropped, .archived:
            if let note = note(at: entry.notePath) { show(note) } else { openSection(.deleted) }
        case .deleted:
            if let path = entry.originalPath, let note = note(at: path) { show(note) } else { openSection(.deleted) }
        }
    }

    // MARK: Show on the Map (pick 6)

    /// A note has a box on the Map unless it is a day (the Map leaves those out) or a work note.
    func hasMapBox(_ note: Note) -> Bool {
        note.kind != .daily && !isWorkNote(note) && self.note(at: note.relativePath) != nil
    }

    /// Opens the Map (the Mac: its own window; iPhone and iPad: the Map section) scrolled to
    /// this note's box, which is lit for a moment.
    func showOnMap(_ note: Note) {
        guard hasMapBox(note) else { return }
        mapFocus = MapFocus(path: note.relativePath, count: (mapFocus?.count ?? 0) + 1, at: Date())
        #if os(macOS)
        openMapWindow?()
        #else
        openSection(.map)
        #endif
    }

    // MARK: The Jump field (pick 1)

    static let jumpSettingsKey = "screen:Settings"

    /// Every screen the field can go to, in the order they win a tie.
    var jumpScreens: [JumpRule.Target] {
        var screens = SidebarSection.all.map {
            JumpRule.Target(id: "screen:" + $0.key, title: $0.title, kindWord: "Screen", isScreen: true)
        }
        screens.append(JumpRule.Target(id: Self.jumpSettingsKey, title: "Settings", kindWord: "Screen", isScreen: true))
        return screens
    }

    static func jumpKindWord(_ note: Note) -> String {
        switch note.declaredKind {
        case .goal: return GoalWording.isAspiration(note) ? "Aspiration" : "Goal"
        case .project: return "Project"
        case .area: return "Area"
        case .resource: return "Resource"
        case .inbox: return "Inbox"
        case .daily: return "Daily note"
        case .archive: return "Archived"
        }
    }

    private func jumpTarget(_ note: Note) -> JumpRule.Target {
        JumpRule.Target(id: note.relativePath, title: note.displayTitle, kindWord: Self.jumpKindWord(note), isScreen: false)
    }

    /// The rows under the field for what is typed (`JumpRule`, Core).
    func jumpTargets(typed: String) -> [JumpRule.Target] {
        let wanted = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        let found = JumpRule.targets(typed: typed, screens: jumpScreens,
                                     notes: wanted.isEmpty ? [] : notes.map(jumpTarget),
                                     recent: recentNotes.map(jumpTarget))
        // Build 394 (his 393 try-out: "sync" found nothing): the parts of Settings are places
        // too. Up to three, after the screens and notes, each with the grey word "Setting".
        guard !wanted.isEmpty else { return found }
        let settings = SettingsFinder.found(wanted).prefix(3).map {
            JumpRule.Target(id: Self.jumpSettingPrefix + $0.id, title: $0.title, kindWord: "Setting", isScreen: true)
        }
        return found + settings
    }

    /// Build 394: a Settings part as a Jump row ("setting:sync").
    static let jumpSettingPrefix = "setting:"

    /// Goes to the row: a screen through `openSection`, a note through `show`.
    func jump(to target: JumpRule.Target) {
        if target.isScreen {
            if target.id.hasPrefix(Self.jumpSettingPrefix) {
                // Build 394: Settings opens with that part's name in its search field, so only
                // that part is on the page.
                settingsSearchRequest = target.title
                #if os(macOS)
                settingsWindowRequest += 1
                #else
                activeSheet = .settings
                #endif
            } else if target.id == Self.jumpSettingsKey {
                #if os(macOS)
                settingsWindowRequest += 1
                #else
                activeSheet = .settings
                #endif
            } else if let section = SidebarSection.all.first(where: { "screen:" + $0.key == target.id }) {
                openSection(section)
            }
        } else if let note = note(at: target.id) {
            show(note)
        }
    }

    /// The last row of the field: the existing Search, with these words in it.
    func jumpSearchAll(_ typed: String) {
        queryText = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        openSection(.search)
    }
}

extension AppModel {
    /// Go › Jump to… (⌘J). Opens the field as a small panel; asked again, it closes. Never over
    /// another sheet: two sheets at once is what SwiftUI cannot do.
    func toggleJump() {
        guard vault != nil else { return }
        if activeSheet == .jump {
            activeSheet = nil
        } else if activeSheet == nil {
            activeSheet = .jump
        }
    }
}


#if os(macOS)
/// Build 400: opens the Settings window when `settingsWindowRequest` goes up (Jump's Setting rows).
struct OpensSettingsWindow: ViewModifier {
    /// Handed in, not from the environment: the modifier sits outside `.environmentObject`
    /// on the window, where the environment has no model (the 400 launch check crashed on it).
    @ObservedObject var model: AppModel
    @Environment(\.openSettings) private var openSettings

    func body(content: Content) -> some View {
        content.onChange(of: model.settingsWindowRequest) { _, _ in openSettings() }
    }
}
#endif
