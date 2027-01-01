import Foundation
import SwiftUI
import Combine
import EventKit
import Security
import ParagonCore
#if canImport(WidgetKit)
import WidgetKit
#endif
#if os(macOS)
import AppKit
#else
import UIKit
#endif

enum SidebarSection: Hashable, Identifiable {
    /// Build 395–396: screens whose toolbar has no "+" (New) — it only opened the general New
    /// note sheet there, which adds nothing to these lists. ⌘N still works from anywhere.
    static let withoutNewButton: [SidebarSection] = [.putAway, .review, .done, .deleted, .recent]

    case inbox
    case today
    case calendar
    case review
    case map
    case timeBlocks
    case done
    case allActions
    case recent
    case deleted
    case templates
    /// The blocks of tasks in Templates/Snippets.md, on a row of their own since build 143:
    /// inside Templates they were one line in a group and he never found them.
    case snippets
    case tags
    case search
    /// Round 350 (voice-controls): every note a recorded thought made, newest first.
    case voiceNotes
    /// Build 393 (his pick 24): **Where did it go?** — the last things put away (done, someday,
    /// dropped, archived, deleted), each with where it is now and a way back.
    case putAway
    /// **The aspirations, in a room of their own (build 199).** They used to be what the
    /// row named Goals drew, which meant a dated goal had no list at all: you saw one only
    /// after picking the aspiration above it. His words: *"the aspirations still are the
    /// top, most important things in my life, and I'm always falling back to searching for
    /// them."* Two rows now, one idea each.
    case aspirations
    /// Only in the sidebar once it has been asked for; see AppModel.workRevealed.
    case work
    case kind(ParaKind)

    var id: String { key }

    /// The name the screen tests and saved state know this row by. It never changes with the
    /// words on screen: **Plan** was called "Time Blocks" until round 3, and its identifiers
    /// (`sidebar.Time Blocks`) stay as they were.
    var key: String {
        if case .timeBlocks = self { return "Time Blocks" }
        // Build 393 (his pick 12): the screen is called "Actions" everywhere; its key stays.
        if case .allActions = self { return "All actions" }
        // Audit finding 51: the screen reads "Removed"; its key and identifiers stay.
        if case .deleted = self { return "Deleted" }
        return title
    }

    var title: String {
        switch self {
        case .inbox: return "Inbox"
        case .today: return "Today"
        case .calendar: return "Calendar"
        case .review: return "Weekly review"
        case .map: return "Map"
        case .timeBlocks: return "Plan"
        case .done: return "Done"
        case .allActions: return "Actions"
        case .recent: return "Recent"
        case .deleted: return "Removed"
        case .templates: return "Templates"
        case .snippets: return "Snippets"
        case .tags: return "Tags"
        case .search: return "Search"
        case .voiceNotes: return "Voice notes"
        case .putAway: return "Where did it go?"
        case .aspirations: return "Aspirations"
        case .work: return "Work"
        case .kind(let kind): return kind.displayName
        }
    }

    var markName: String {
        switch self {
        case .inbox: return "tray"
        case .today: return "sun.max"
        case .calendar: return "calendar"
        case .review: return "checklist.checked"
        case .map: return "point.3.filled.connected.trianglepath.dotted"
        case .timeBlocks: return "calendar.badge.clock"
        case .done: return "checkmark.circle"
        // 311 (his tick in the premium review, icons-02): the ticked list. The plain ring of
        // build 153 also meant "an open task" and "Active", so the tab said nothing by itself;
        // the ring now stands for an open task only.
        case .allActions: return "checklist"
        case .recent: return "clock.arrow.circlepath"
        case .deleted: return "trash"
        case .templates: return "doc.badge.gearshape"
        case .snippets: return "text.append"
        case .tags: return "number"
        case .search: return "magnifyingglass"
        case .voiceNotes: return "voice"
        case .putAway: return "arrow.turn.left.up"
        // The north star you steer by. `ChainSymbol.aspiration` is the one place it is
        // spelled; this reads it back, so the row and every chip cannot drift (build 168).
        case .aspirations: return ChainSymbol.aspiration
        case .work: return "briefcase"
        case .kind(.daily): return "calendar"
        // **Two circles, not the star (build 168).** Until build 164 there was one goal
        // icon and this row wore it. Then the Goals screen split the two apart — the star
        // became the aspiration, the target a goal with a date — and this row was left
        // showing the aspiration's mark above the word "Goals". He spotted it at once:
        // "How come the goal button to the left doesn't have the two circles?" The row is
        // named Goals, so it carries the goal's icon, and the star now means one thing in
        // the whole app: an aspiration. `ChainSymbol` is where both are spelled.
        case .kind(.goal): return "target"
        case .kind(.project): return "flag"
        case .kind(.area): return "circle.grid.2x2"
        case .kind(.resource): return "books.vertical"
        case .kind(.archive): return "archivebox"
        case .kind(.inbox): return "tray"
        }
    }

    static let all: [SidebarSection] = [.inbox, .today, .calendar, .timeBlocks, .review, .map, .allActions, .recent, .voiceNotes, .done, .putAway, .deleted, .templates, .snippets, .tags, .search, .aspirations, .kind(.goal), .kind(.project), .kind(.area), .kind(.resource), .kind(.archive)]

    /// The three that are not notes: things you use *on* notes. Grouped in the sidebar under
    /// "Tools" since build 143 — his idea, and he threw out "Building blocks" for it with the
    /// right argument: a tag is not a building block, it is a way to filter and group.
    static let tools: [SidebarSection] = [.templates, .snippets]
    /// Build 393 (his pick 13): the ways to find a thing, a group of their own. Tags came here
    /// from Tools; on the phone Search is the round button and Recent the strip on Browse.
    static let find: [SidebarSection] = [.tags, .map]
}

/// The sheets the main window can present.
enum AppSheet: String, Identifiable {
    case newNote
    case quickCapture
    case settings
    case syncReport
    /// A `[[link]]` was clicked that names no note yet; the sheet offers to make it.
    case noteFromLink
    /// The evening step: what you finished, what did not happen, one line about the day.
    case closeDay
    /// The focus timer was stopped: one question, is the task done (build 256).
    case focusStop
    /// Build 319: a page about PARAGON's own folder (the notes have moved; changes waiting in
    /// the old folder).
    case ownFolder
    /// Build 332: **One thing** — a calm page with only the one next task.
    case oneThing
    /// Round 350 (voice-controls): **Check the thought** — the card that waits for him after a
    /// recording (Settings › Voice › Check after filing).
    case voiceCheck
    /// Build 393: **What's new**, opened from the start screen's "New in build …" line (iPhone and iPad).
    case whatsNew
    /// Build 393 (his pick 1): the Jump field, a small panel over the window (Mac and iPad).
    case jump
    /// Build 405 (his pick): **Ask your notes** — a question, answered on the device from his notes.
    case ask
    /// Build 421: the project chooser, for a thing another app handed over (`…&pick=project`).
    case projectPick
    /// Build 422: **Make project** — the one page that turns an idea into a project.
    case makeProject

    var id: String { rawValue }
}

/// Bumped on every push so the running build can be told apart from an older one.
enum BuildStamp {
    static let number = 433
}

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var vault: Vault? {
        // Build 414: what belongs to one folder goes with it.
        didSet {
            guard vault !== oldValue else { return }
            typingCopies = [:]
            vaultOpenedAt = Date()
            if let root = vault?.rootURL.path {
                if cloudReportedRoot != root { cloudReportedRoot = nil }
                // Only a folder inside the app's own storage changes its address with an update.
                // Any other that cannot be seen may just not be open: its words wait for it.
                let isOldAppFolder: (String) -> Bool = {
                    $0.contains("/Containers/Data/Application/") && !FileManager.default.fileExists(atPath: $0)
                }
                unsavedNotes.moveIn(to: root, isGone: isOldAppFolder)
                unsavedTemplates.moveIn(to: root, isGone: isOldAppFolder)
            }
            smallFilesComing = []
            smallFilesFetch.started = nil
        }
    }
    // Round 350 (voice-controls): bumped when the list of thoughts just recorded changes, so the
    // Voice notes page and its cards read it again.
    @Published var voiceHistoryStamp = 0
    /// Build 329: the start screen is up from a fresh start until he taps it (`StartScreen`),
    /// or until something sends him to a place by name (`arrived(by:)`). Whether it shows at
    /// all is `StartScreenRule`'s answer (Core, tested).
    @Published private(set) var startScreenUp = AppModel.startScreenWantedAtLaunch

    /// A start by hand shows it. The screen tests and the launch check have nobody to tap, so
    /// the test vault starts without it unless a test asks for it by name.
    static var startScreenWantedAtLaunch: Bool {
        #if DEBUG
        if TestVault.isWanted {
            let asked = ProcessInfo.processInfo.arguments.contains(TestVault.startScreenArgument)
            return asked || StartScreenRule.shows(.test)
        }
        #endif
        return StartScreenRule.shows(.byHand)
    }

    /// His tap (the Mac: a click or any key).
    func leaveStartScreen() {
        guard startScreenUp else { return }
        withAnimation(Motion.fade) { startScreenUp = false }
        // Build 423: the one question about alarms waits until the start screen has gone.
        afterUpdate { [weak self] in self?.askAboutAlarmsIfDue() }
    }

    /// Build 393: a line on the start screen is a door: leave, and go there.
    func leaveStartScreen(thenOpen target: SidebarSection) {
        leaveStartScreen()
        openSection(target)
    }

    /// Build 393: the build the start screen's "New in build …" line names, or nil when there
    /// is none (a first install, three starts gone, or already read). `NewVersionRule` decides.
    @Published private(set) var newInBuild: Int?
    private static let newVersionKeys = (build: "newVersion.build", starts: "newVersion.starts", pressed: "newVersion.pressed")

    private var countedStartForNewVersion = false
    /// PARAGON had run on this device before this launch: its own settings held something when
    /// the launch began. Read first thing in `init`, before anything is written. Not a folder
    /// bookmark: with the notes in PARAGON's own iCloud folder there is none.
    private var ranHereBefore = false

    /// First thing at launch. A true first install is remembered at once (the build, nothing to
    /// show), also when this launch never shows the start screen (opened by Siri or a widget):
    /// otherwise the next launch would take the new user for an updater.
    private func noteFirstInstallForNewVersion() {
        let d = UserDefaults.standard
        let k = Self.newVersionKeys
        let kept = Bundle.main.bundleIdentifier.flatMap { d.persistentDomain(forName: $0) } ?? [:]
        // The screen tests wipe the settings at every launch: never an update there.
        let testing = ProcessInfo.processInfo.arguments.contains("-paragon-test-vault")
        ranHereBefore = !kept.isEmpty && !testing
        if d.object(forKey: k.build) == nil, !ranHereBefore, !testing {
            d.set(BuildStamp.number, forKey: k.build)
            d.set(0, forKey: k.starts)
            d.set(true, forKey: k.pressed)
        }
    }

    /// One start of the app, counted once, when the start screen is really shown: a start in
    /// the background (Siri, a Shortcut, a widget) shows no start screen and uses up none of the
    /// three. Nothing stored on a device PARAGON has run on = an update from a build before 393.
    func registerStartForNewVersion() {
        guard !countedStartForNewVersion else { return }
        countedStartForNewVersion = true
        let d = UserDefaults.standard
        let k = Self.newVersionKeys
        let known = ranHereBefore
        let stored: NewVersionRule.Stored? = d.object(forKey: k.build) == nil ? nil
            : NewVersionRule.Stored(build: d.integer(forKey: k.build), starts: d.integer(forKey: k.starts),
                                    pressed: d.bool(forKey: k.pressed))
        let result = NewVersionRule.start(stored: stored, running: BuildStamp.number, knownDevice: known)
        d.set(result.stored.build, forKey: k.build)
        d.set(result.stored.starts, forKey: k.starts)
        d.set(result.stored.pressed, forKey: k.pressed)
        newInBuild = result.shows ? BuildStamp.number : nil
    }

    /// The "New in build …" line was pressed: it is gone from then on. The caller opens What's new.
    func newVersionPressed() {
        let d = UserDefaults.standard
        let k = Self.newVersionKeys
        let kept = NewVersionRule.pressed(NewVersionRule.Stored(build: d.integer(forKey: k.build),
                                                                 starts: d.integer(forKey: k.starts),
                                                                 pressed: d.bool(forKey: k.pressed)))
        d.set(kept.pressed, forKey: k.pressed)
        newInBuild = nil
    }

    /// A widget line, a Siri action, a reminder or a note from the system search arrived: the
    /// start screen steps aside at once, so it never stands before the place he asked for.
    func arrived(by opening: StartScreenRule.Opening) {
        guard startScreenUp, !StartScreenRule.shows(opening) else { return }
        startScreenUp = false
    }
    @Published private(set) var notes: [Note] = [] {
        didSet {
            stateGeneration &+= 1
            index = NoteIndex(notes: notes)
            followInboxRows(from: oldValue)
            refreshProjectGroups()
            refreshSidebarCounts()
            // The one place that sees every change to the notes (build 271): `save` and
            // `saveText` put the saved note into this array and never call `reload()`.
            writeWidgetSnapshotSoon()
            readPicturesSoon()
            // Build 368: a changed project, deadline, status or link reaches Finance Steward.
            stewardListMayHaveChanged()
            refreshTimeSpentSoon()
            // Build 410 (H4): a clock on a whole project follows a rename or a move, from here or
            // from another device, so the bar shows the new name.
            if let moved = focus?.following(index) { focus = moved }
        }
    }
    /// The picked Inbox line, the ticked ones and an asked-for Rename follow their lines: a row's
    /// identity holds its words, so a rename, an energy or `#next` gives it a new one. Here, the
    /// one place that sees every change to the notes, also one from another device.
    private func followInboxRows(from old: [Note]) {
        guard inboxSelection != nil || inboxRenameRequest != nil || !inboxPickedIDs.isEmpty,
              let path = vault?.config.inboxFile,
              let before = old.first(where: { $0.relativePath == path }), let after = index.note(path: path) else { return }
        let moved = RowIdentity.changes(from: before, to: after)
        guard !moved.isEmpty else { return }
        if let now = inboxSelection.flatMap({ moved[$0] }) { inboxSelection = now }
        if let now = inboxRenameRequest.flatMap({ moved[$0] }) { inboxRenameRequest = now }
        if !inboxPickedIDs.isEmpty { inboxPickedIDs = Set(inboxPickedIDs.map { moved[$0] ?? $0 }) }
    }
    /// Build 408: the clock's minutes per project, area and goal, added up from every daily
    /// note's `## Worked` lines. Worked out on a thread of its own after the notes change and
    /// kept here, so a page reads two numbers and never the vault.
    @Published private(set) var timeSpent = TimeSpent()
    private var timeSpentTask: Task<Void, Never>?

    /// False until the first scan has landed: that one starts at once, later ones wait.
    /// Review 2 of 409: published, so Where my time went can say "still counting" before the first count only.
    @Published private(set) var timeSpentRead = false
    /// Review 2 of 408: when the last finished scan landed. Changes that keep coming (an iCloud
    /// burst, typing) may postpone a scan for at most 10 seconds, never for ever.
    private var timeSpentLanded = Date.distantPast

    /// Review of 408: **two seconds after the last change**, so typing does not start a scan of
    /// every daily note per keystroke, and a scan nobody waits for any more stops at its next
    /// note. The first scan after launch does not wait.
    private func refreshTimeSpentSoon() {
        // A scan already running when the last one is over 10 s old is left to finish.
        if timeSpentTask != nil, Date().timeIntervalSince(timeSpentLanded) > 10 {
            timeSpentRescan = true
            return
        }
        timeSpentTask?.cancel()
        let wait: UInt64 = timeSpentRead ? 2_000_000_000 : 0
        if !timeSpentPending { timeSpentPending = true }
        timeSpentTask = Task { [weak self] in
            if wait > 0 { try? await Task.sleep(nanoseconds: wait) }
            guard !Task.isCancelled, let index = self?.index else { return }
            // Build 410 (H3): Where my time went is worked out here, with the count, for the weeks
            // the review opens on — never in a screen's body on every redraw.
            let scan = Task.detached(priority: .utility) { () -> (TimeSpent, [WeekRef: WhereTimeWent]) in
                let spent = TimeSpent(index: index, stop: { Task.isCancelled })
                var went: [WeekRef: WhereTimeWent] = [:]
                let today = DateOnly.today()
                for week in Set([WeekRef(containing: today), WeekLook.weekToShow(today: today)]) {
                    if Task.isCancelled { break }
                    went[week] = WhereTimeWent(spent: spent, index: index, week: week)
                }
                return (spent, went)
            }
            let (fresh, went) = await withTaskCancellationHandler { await scan.value } onCancel: { scan.cancel() }
            guard !Task.isCancelled, let self else { return }
            self.olderTimeWent.weeks = [:]
            if went != self.timeWent { self.timeWent = went }
            if !self.timeSpentRead { self.timeSpentRead = true }
            self.timeSpentLanded = Date()
            self.timeSpentTask = nil
            if self.timeSpentPending { self.timeSpentPending = false }
            if fresh != self.timeSpent { self.timeSpent = fresh }
            let still = self.dailyNotesStillComing()
            if still != self.timeSpentStillCounting { self.timeSpentStillCounting = still }
            if self.timeSpentRescan {
                self.timeSpentRescan = false
                self.refreshTimeSpentSoon()
            }
        }
    }
    private var timeSpentRescan = false

    /// Build 410 (H3): Where my time went for this week and the week the review opens on,
    /// worked out once with each count.
    @Published private(set) var timeWent: [WeekRef: WhereTimeWent] = [:]
    /// An older week (‹ in step 8), worked out the first time it is shown and kept until the
    /// next count. A plain box, not published: filling it while a screen draws changes nothing
    /// on screen.
    private final class TimeWentBox { var weeks: [WeekRef: WhereTimeWent] = [:] }
    private let olderTimeWent = TimeWentBox()

    func whereTimeWent(for week: WeekRef) -> WhereTimeWent {
        if let ready = timeWent[week] ?? olderTimeWent.weeks[week] { return ready }
        let went = WhereTimeWent(spent: timeSpent, index: index, week: week)
        olderTimeWent.weeks[week] = went
        return went
    }
    /// Review of 409: a scan is waiting or running, so `timeSpent` may be behind the notes.
    @Published private(set) var timeSpentPending = false

    /// Review of 408: a daily note is still coming from iCloud, or is being brought up to date,
    /// so Time spent can only be too low. The line then ends " · still counting".
    /// Review 2 of 408: worked out with each scan (and kept), not on every redraw of a page.
    @Published private(set) var timeSpentStillCounting = false

    private func dailyNotesStillComing() -> Bool {
        guard let vault else { return false }
        return (notesWaitingForCloud + notesBeingUpdated).contains { vault.kind(forRelativePath: $0) == .daily }
    }
    /// Build 294: the words read in the vault's pictures (path → words), for Search.
    @Published var pictureText: [String: String] = [:] { didSet { pictureGeneration &+= 1 } }
    var pictureReading: Task<Void, Never>?
    var picturesChangedWhileReading = false
    /// Rebuilt whenever `notes` changes, so views never build it during a redraw.
    @Published private(set) var index = NoteIndex(notes: [])
    /// The Projects list in its groups (build 253), worked out once per change of the notes and
    /// never in a view's body: every project's tasks are parsed to say what it needs, and the
    /// list is redrawn on every change the model publishes.
    @Published private(set) var projectGroups: [ProjectGroup] = []
    /// The day `projectGroups` was worked out for. Its late flags — an overdue task, a passed
    /// deadline — compare against it, so the 10 s poll works the groups out again once the
    /// date has moved (build 254, from the review of 253: a Mac left open overnight showed
    /// yesterday's flags beside today's dates until some note changed).
    private var projectGroupsDay = DateOnly.today()
    /// The sidebar's numbers that need every note read (hardening 07): worked out once per
    /// change of the notes, like `projectGroups`, and never in `count(for:)`, which every
    /// sidebar row calls on every change the model publishes. It carries its own day, and the
    /// 10 s poll works it out again once the date has moved.
    @Published private(set) var sidebarCounts = SidebarCounts()
    @Published var section: SidebarSection? = .inbox {
        didSet {
            if section != oldValue {
                log("section -> \(section.map(\.title) ?? "nil")"); tameSoon()
                // Build 393: Help › About this screen needs to know where he is.
                HelpDesk.shared.screenKey = section?.key
                HelpDesk.shared.screenName = section?.title
                noteScreenChange(from: oldValue)
            }
        }
    }
    @Published var selectedNotePath: String? {
        didSet {
            guard selectedNotePath != oldValue else { return }
            log("note -> \(selectedNotePath ?? "nil")")
            if let selectedNotePath {
                rememberOpened(selectedNotePath)
                recordVisit(selectedNotePath)
            }
            tameSoon()
        }
    }

    /// The notes opened most recently, newest first, kept across launches so "Recent" is
    /// useful the moment the app starts. Paths, not notes: the files move and are renamed.
    @Published private(set) var recentNotePaths: [String] = UserDefaults.standard.stringArray(forKey: AppModel.recentKey) ?? []
    private static let recentKey = "recentNotePaths"
    private static let recentLimit = 40

    /// The recent paths that still lead to a note, in the order they were opened.
    /// Work notes are among them only while Work is shown (audit finding 43).
    var recentNotes: [Note] {
        recentNotePaths.compactMap { note(at: $0) }.filter { workRevealed || !isWorkNote($0) }
    }

    private func rememberOpened(_ path: String) {
        var listed = recentNotePaths.filter { $0 != path }
        listed.insert(path, at: 0)
        recentNotePaths = Array(listed.prefix(Self.recentLimit))
        UserDefaults.standard.set(recentNotePaths, forKey: Self.recentKey)
    }

    func clearRecentNotes() {
        recentNotePaths = []
        UserDefaults.standard.removeObject(forKey: Self.recentKey)
    }

    /// Columns are re-created when the section changes; tame the new ones once they exist.
    private func tameSoon() {
        #if os(macOS)
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(400))
            tameSplitViewColumns()
        }
        #endif
    }
    /// Build 393 (his pick 6): **Show on the Map** — the note whose box the Map is asked to scroll
    /// to and light for a moment. A count, never a latch (see `sectionRequest`); the Map reads it
    /// when it appears and when it changes. Set by `showOnMap(_:)` (AppModelJump393.swift).
    @Published var mapFocus: MapFocus?
    /// Build 393 (his pick 24): the log of what was put away, ON THIS DEVICE (UserDefaults, at
    /// most 50, never in the notes folder). Written by `logPutAway(_:)`.
    @Published var putAwayLog: [PutAwayEntry] = PutAwayStore.load()
    #if os(macOS)
    /// Opens the Map's own window (handed in with the main window's opener, like `openMainWindow`).
    var openMapWindow: (() -> Void)?
    #endif
    /// The full-text search query (Search section), separate from the list filter.
    @Published var queryText = "" { didSet { if queryText != oldValue { queryTextChanged() } } }
    @Published private(set) var isSyncing = false
    @Published private(set) var lastReport: SyncReport?
    @Published var errorMessage: String?
    /// SwiftUI only presents one sheet reliably per view, so all sheets go through this.
    @Published var activeSheet: AppSheet? {
        didSet {
            // The screen a reminder is waiting for is on screen, by whatever route: the kept
            // press is answered (build 267).
            if let waiting = waitingScreen, activeSheet == waiting { waitingScreen = nil }
            if let asked = askedPage, activeSheet == asked.sheet { askedPage = nil }
            // Build 317: the Live Activity says "stopped" while the stop question is open.
            if activeSheet == .focusStop || oldValue == .focusStop { syncFocusActivity() }
            askWaitingStopQuestion()
            openWaitingScreen()
        }
    }
    /// The short message at the foot of the window. **It owns the Undo offer below it** (build
    /// 277): any other way of setting the message — an ordinary `flash`, a capture's answer, the
    /// message going away — ends the offer with it, unless `flashKeepingUndo` is the one
    /// setting it. Two things that must live and die together are tied here, once, so no caller
    /// has to remember.
    /// Set only in here and in `AppModelMessages.swift` (audit finding 57): never by a view.
    /// Build 420: hand-over lines kept because this build cannot read them, and how many of
    /// those are damaged. Set only by `readUnreadHandOvers`.
    @Published private(set) var unreadHandOvers = 0
    @Published private(set) var damagedHandOvers = 0
    /// Build 421: when this device first looked for a waiting line's project and did not find
    /// it, by the line's id (`NoteIndex.place`). Kept over a restart (`keepFirstMisses`).
    var handOverFirstMiss: [UUID: Date] = AppModel.storedFirstMisses() { didSet { keepFirstMisses() } }
    /// When the thing on top of the chooser last changed (`pickIsMeant`).
    var projectPickChangedAt = Date.distantPast
    /// The lines that wait for their project in this look, and those he was told about.
    var handOverWaitingNow: Set<UUID> = []
    var handOverWaitSaid: Set<UUID> = []
    /// Build 425: the words of the Seedboard ticks this look gave up; he is told.
    var ticksGivenUp: [String] = []
    /// The task marks in the notes, read once per look at the waiting list (nil: not read yet).
    var handOverMarksInNotes: Set<String>?
    /// Build 421: the keys of the tasks filed in this run, so a key is not added twice by two
    /// lines of one look at the waiting list (the notes are read again only afterwards).
    var handOverMarksFiled: Set<String> = []
    /// Build 421: what another app handed over with "show the project chooser", waiting for
    /// his pick. The first one is on the chooser. Kept over a restart (`HandOvers421.swift`).
    @Published var projectPicks: [CaptureItem] = []
    /// Build 422: the idea the Make project page is open for (`MakeProject422.swift`).
    @Published var makeProjectDraft: MakeProjectDraft?
    @Published var lastCaptureMessage: String? {
        didSet {
            if !keepingUndoOffer {
                undoOffer = nil
                flashLinger = nil
                flashPlace = nil
            }
            scheduleFlashEnd()
        }
    }
    /// Build 381 (his video, 3 Dec 2026: "Note created." stayed over a minute and followed him
    /// into Settings, Today and Inbox): the message's end no longer depends only on the view
    /// that draws it. That view's wait is cancelled when it is drawn anew (the recording page
    /// closing, a tab change) and a cancelled wait never cleared the message. The model now ends
    /// every message itself, a moment after the view would have.
    /// The two below are used by `scheduleFlashEnd` in `AppModelMessages.swift` only.
    var flashEnd: Task<Void, Never>?
    var flashNumber = 0

    /// How long the message stays when its caller asked for longer than the usual two and a half
    /// seconds (`flash(_:seconds:)`), or nil. A plain value, not `@Published`: it is set in the
    /// same call as the message, and the overlay reads it when its wait starts. Any other
    /// message ends it, with the Undo offer, in the observer above.
    var flashLinger: Double?
    /// The **Undo** that goes with the message, or nil. Set only by `flash(_:offering:)` and
    /// cleared by `undo()` (both in `UndoOffer.swift`), by any other message, and when a vault is
    /// opened or closed.
    @Published var undoOffer: UndoOffer?
    /// Numbers the offers, so a second offer with the same words still gets its own full time on
    /// screen and the bottom overlay can tell it from the first.
    var undoOfferCount = 0
    /// Set only by `flashKeepingUndo` (`AppModelMessages.swift`).
    var keepingUndoOffer = false
    @Published var selectedDate = DateOnly.today()
    @Published var selectedWeek = WeekRef.current()
    @Published var selectedMonth = MonthRef.current()
    @Published var calendarMode: CalendarMode = .day
    /// The day the planner shows. Its own, not `selectedDate`: the Calendar section and the
    /// planner are two screens and moving in one must not move the other. Both planner columns
    /// read it, so they can never drift apart.
    @Published var plannerDay = DateOnly.today()

    enum CalendarMode: String, CaseIterable, Identifiable {
        case day, week, month, notes
        var id: String { rawValue }
        var label: String { self == .notes ? "Notes" : rawValue.capitalized }
    }

    let remindersStore = EventKitRemindersStore()
    let calendarStore = EventKitCalendarStore()
    /// A reading after Calendar's notice is already on its way (`calendarChangedSoon`).
    private var calendarReadWaiting = false
    /// Apple Calendar events per day, loaded when a day is shown.
    ///
    /// **A change to today's events asks for a new widget summary** (build 273): the **Today's
    /// plan** widget draws them. This covers an event changed in Apple Calendar too, since
    /// `refreshEvents` reloads every day shown so far and ends here. Only today is looked at —
    /// the summary holds no other day.
    @Published private(set) var eventsByDay: [DateOnly: [CalendarEvent]] = [:] {
        didSet {
            let today = DateOnly.today()
            if eventsByDay[today] != oldValue[today] { writeWidgetSnapshotSoon() }
        }
    }
    /// nil until Calendar access has been asked for; false when it was refused.
    @Published private(set) var calendarAccessGranted: Bool?
    /// Every calendar on this Mac, loaded once access is granted.
    @Published private(set) var calendars: [CalendarInfo] = []
    /// The blocks PARAGON wrote to Apple Calendar, a week back and two months ahead.
    @Published private(set) var timeBlocks: [TimeBlock] = []
    /// Filled by "Block time for this…" on a task; the Time Blocks form picks it up.
    @Published var timeBlockDraft: TimeBlockDraft?
    /// The inbox line being sorted, as `TaskRef.triageID`. Shared so the middle column and
    /// the "File it" column on the right are talking about the same line.
    @Published var inboxSelection: String?
    /// Build 398: asks the Inbox row with this `triageID` to open its Rename field. Set by the
    /// R and Return keys and by the File it title's right-click menu; the row clears it.
    @Published var inboxRenameRequest: String?
    /// Build 400 (his 398 try-out, 3.3): true while a line's rename field is open, so Return
    /// there saves instead of asking for a rename again (which put the old words back).
    var inboxRenaming = false
    /// True only while "Open the Inbox note" is showing the raw note. Otherwise the Inbox's
    /// right-hand column is "File it" — a note selected elsewhere must not take it over.
    @Published var inboxShowsNote = false
    /// Which boxes are ticked on the **All actions** screen (build 198).
    ///
    /// **Deliberately not stored in `UserDefaults`.** It survives moving between sections, so
    /// coming back to the screen finds the list as you left it, and it is forgotten on quit —
    /// an app that opens showing a filtered list, with no memory of having set it, is the
    /// trap builds 123 to 127 were spent in. The screen's folded line always says what is
    /// ticked, so it can never narrow the list in silence either.
    @Published var actionFilter = ActionFilter()
    /// Saved copies of the vault, newest first.
    @Published private(set) var backups: [VaultBackup] = []
    private var lastBackupFetch = Date.distantPast
    private var lastPublishSample = Date.distantPast
    /// The second copy, outside the vault (build 308): when it was last made, the folder he
    /// chose for it (nil: this device's own storage), and what went wrong with it, if anything.
    @Published private(set) var lastOutsideBackup: Date?
    @Published private(set) var outsideBackupFolderName: String?
    @Published private(set) var outsideBackupProblem: String?
    /// Settings › Safety (build 326): one line per thing looked at. Empty until the first look.
    @Published private(set) var safetyLines: [SafetyCheck.Line] = []
    private var lastSafetyLook = Date.distantPast
    /// Something on the Safety list needs a look: the amber dot on the Settings gear.
    var safetyNeedsALook: Bool { SafetyCheck.thingsToLookAt(safetyLines) > 0 }
    /// A folder he has just picked as his vault, being looked at before anything is written
    /// into it (build 308, hardening-16). Nil when no choice is waiting for his answer.
    @Published private(set) var folderChoice: FolderChoice?
    /// The report shown in the sync sheet, and whether it was a rehearsal.
    @Published private(set) var reportToShow: SyncReport?
    @Published private(set) var reportIsPreview = false

    struct TimeBlockDraft: Equatable {
        var title: String
        var notes: String
    }

    private let defaults = UserDefaults.standard
    private let bookmarkKey = "vaultBookmark"
    /// The same bookmark, kept even after the vault is closed (build 179). `closeVault` removes
    /// `vaultBookmark`, which used to leave the app with no way back to the folder at all — the
    /// welcome screen then looked like a fresh install and the only way home was finding the
    /// folder again by hand. This one is never removed; it is an offer, not an open vault.
    private let lastVaultBookmarkKey = "lastVaultBookmark"
    private let lastVaultNameKey = "lastVaultName"
    private let deviceIDKey = "deviceID"
    private let autoSyncKey = "autoSyncMinutes"
    private let showCalendarKey = "showCalendarEvents"
    private let visibleCalendarsKey = "visibleCalendarIDs"
    private let timeBlockCalendarKey = "timeBlockCalendarID"
    private let backupBeforeSyncKey = "backUpBeforeSync"
    private let lastBackupDayKey = "lastBackupDay"
    private let outsideBackupBookmarkKey = "outsideBackupBookmark"
    private let outsideBackupNameKey = "outsideBackupFolderName"
    private let lastOutsideBackupKey = "lastOutsideBackupAt"
    private let lastOutsideBackupDayKey = "lastOutsideBackupDay"
    private var securityScopedURL: URL?
    private var autoSyncTask: Task<Void, Never>?

    private var publishWatch: AnyCancellable?

    /// The note and template editors on screen; each writes its unsaved text when asked. Called
    /// before every change the model makes to notes, before a sync, and when the app quits, so
    /// an editor's text and the model's copy never overwrite each other.
    let openEditors = OpenEditors()
    /// Captures that wait a few seconds for the name of the place. Not among the editors: a tick
    /// or an edit elsewhere must not cost them the place. Filed at once by `fileWaitingCaptures`.
    let waitingCaptures = OpenEditors()
    /// Where notes went that were renamed or archived, for a screen that holds the old path.
    var noteMoves = NoteMoves()
    /// Typing whose editor closed while its save was refused: notes by path, templates by name.
    private var unsavedNotes = UnsavedWordsShelf()
    private var unsavedTemplates = UnsavedWordsShelf()
    private var unsavedOnDisk = UnsavedWordsFile.Contents()
    private var unsavedFileFailed = false
    /// When the folder was opened, and the folder iCloud has reported on since: together they
    /// say whether a file that is not there may only not be listed yet.
    private var vaultOpenedAt = Date()
    private var cloudReportedRoot: String?
    private var filesMayStillBeListed: Bool {
        guard let vault else { return false }
        return FirstListing.mayStillCome(inCloud: FileManager.default.isUbiquitousItem(at: vault.rootURL),
                                         reported: cloudReportedRoot == vaultPath,
                                         openFor: Date().timeIntervalSince(vaultOpenedAt))
    }
    private var externalChangeTask: Task<Void, Never>?
    private var vaultSignature: String?
    private var terminationObserver: NSObjectProtocol?

    /// Tells the app when iCloud has brought a file down, so notes appear as they arrive
    /// instead of being found by the next poll.
    private let cloudWatcher = CloudWatcher()
    /// Build 412: the folder where each device writes its build; a change reads the Safety lines again.
    private let devicesWatcher = FolderWatcher()
    /// Build 412: what the devices folder looked like at the last Safety look (`Vault.devicesSignature`).
    private var devicesSeen = ""

    /// A short in-memory log of what the app did, for Help \u{203A} Copy Diagnostics.
    /// Not published: the publish watcher below appends to it.
    private(set) var diagnostics: [String] = []

    /// Build 312 (flow-02): the settings block at the top of every note is folded **once**, on
    /// the first start of this build, whatever an older build stored. After that the fold is
    /// his own choice again. The rule is Core's `SettingsBlockFold`.
    static func foldSettingsBlockOnce(_ defaults: UserDefaults = .standard) {
        guard !defaults.bool(forKey: SettingsBlockFold.flippedKey) else { return }
        let stored = defaults.object(forKey: SettingsBlockFold.key) as? Bool
        defaults.set(SettingsBlockFold.isFolded(stored: stored, flipped: false), forKey: SettingsBlockFold.key)
        defaults.set(true, forKey: SettingsBlockFold.flippedKey)
    }

    init() {
        log("launch build \(BuildStamp.number)")
        StartRecord.begin()
        noteFirstInstallForNewVersion()
        HelpDesk.shared.screenKey = section?.key
        HelpDesk.shared.screenName = section?.title
        loadCaughtToday()
        // Before the vault is opened: opening it is what starts the watch.
        cloudWatcher.onChange = { [weak self] in
            self?.cloudReportedRoot = self?.vaultPath
            self?.cloudFilesChanged()
        }
        loadUnsavedWords()
        devicesWatcher.onChange = { [weak self] gone in self?.devicesMayHaveChanged(folderGone: gone) }
        #if os(macOS)
        // Round 8 (build 315): the key that opens quick capture from any app, when he chose one.
        // After launch has finished, so the app's event target exists.
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            let choice = CaptureHotKey.stored(UserDefaults.standard.string(forKey: CaptureHotKey.storageKey))
            if choice != .off { CaptureKey.shared.apply(choice, model: self) }
        }
        #endif
        #if DEBUG
        // The screen tests CI runs have nobody to choose a folder, so they ask for one to be
        // made (build 190). Everything after this is the ordinary path: `openVault(at:)` is
        // what a folder he picks himself goes through too.
        if TestVault.isWanted, let refusal = TestVault.refusal {
            // Build 307: never wipe or replace the settings of a real PARAGON. Leaves at once,
            // so a launch check fails loudly instead of quietly running in the wrong app.
            log("test vault refused: \(refusal)")
            FileHandle.standardError.write(Data("PARAGON test vault refused: \(refusal)\n".utf8))
            exit(3)
        } else if TestVault.isWanted {
            TestVault.resetSettings()
            // Build 312: the settings wiped above leave the block folded, as on a fresh
            // install. The screen tests read a note's settings in the editor (`type:`,
            // `horizon:`, `icon:`), so they ask for it open; a launch for pictures does not.
            if TestVault.wantsSettingsBlockOpen {
                UserDefaults.standard.set(false, forKey: SettingsBlockFold.key)
            }
            UserDefaults.standard.set(true, forKey: SettingsBlockFold.flippedKey)
            TestVault.setUnreadSample(inGroup: Self.outboxURL.deletingLastPathComponent())
            TestVault.setPomodoroSample(inGroup: Self.outboxURL.deletingLastPathComponent())
            if let url = try? TestVault.make() {
                openVault(at: url)
                // Build 347: the one screen test of the two-tile card asks for it by name.
                if ProcessInfo.processInfo.arguments.contains(TestVault.whatNextArgument),
                   let goal = note(at: TestVault.whatNextGoalPath) {
                    whatNext = WhatNextQuestion(goal: goal, projectWasDone: true)
                }
                // Build 348: the recording's Lock Screen card and its filing, for pictures,
                // with sample words instead of the microphone. Build 365: the Mac's card too.
                #if DEBUG && targetEnvironment(simulator)
                // Build 423: the real sync against the simulator's Reminders (`AlarmProbe423`).
                if ProcessInfo.processInfo.arguments.contains("-paragon-alarm-probe") {
                    Task { @MainActor in await self.runAlarmProbe() }
                }
                #endif
                #if DEBUG
                if ProcessInfo.processInfo.arguments.contains("-paragon-voice-demo"), #available(iOS 26.0, macOS 26.0, *) {
                    Task { @MainActor in await VoiceRecorder.shared.demo() }
                }
                // Build 373 (hardening before his test): a REAL recording through the microphone
                // for `paragonVoiceRealSeconds` seconds, started and stopped the way a press does,
                // so a spoken test (the Mac's `say`) runs the whole path: speech model, live
                // words, write-up, sorting and filing.
                let real = UserDefaults.standard.double(forKey: "paragonVoiceRealSeconds")
                if real > 0, #available(iOS 26.0, macOS 26.0, *) {
                    Task { @MainActor in
                        try? await Task.sleep(for: .seconds(2))
                        do {
                            try await VoiceRecorder.shared.start(into: .inbox)
                        } catch {
                            VoiceLog.note("Test run: the start failed: \(error.localizedDescription)")
                            return
                        }
                        try? await Task.sleep(for: .seconds(real))
                        let outcome = await VoiceRecorder.shared.stopAndFile()
                        VoiceLog.note("Test run: \(VoiceLog.words(for: outcome)). Heard: \(VoiceRecorder.lastHeard.meetings.count) meetings, \(VoiceRecorder.lastHeard.notes.count) notes.")
                    }
                }
                #if os(macOS)
                // Build 365: the Mac's recording card drawn into pictures (`-paragonVoiceCardPictures <folder>`).
                if let folder = UserDefaults.standard.string(forKey: "paragonVoiceCardPictures"), !folder.isEmpty {
                    VoiceCardCenter.writePictures(to: folder)
                }
                #endif
                #endif
            } else {
                vaultProblem = "The test notes folder could not be made."
            }
        } else {
            Self.foldSettingsBlockOnce()
            restoreVault()
        }
        #else
        Self.foldSettingsBlockOnce()
        restoreVault()
        #endif
        // After the screen tests have wiped the settings, so a test never inherits a clock a
        // test before it left running.
        loadFocus()
        // Build 317: the Live Activity's buttons reach the timer, an activity left behind with
        // no timer is ended, and tasks ticked on a widget while PARAGON was closed are written.
        listenToFocusActivity()
        syncFocusActivity()
        afterUpdate { [weak self] in self?.applyWidgetTicks() }
        fetchCloudFiles(force: true)
        #if os(macOS)
        terminationObserver = NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil, queue: .main) { [weak self] _ in
            // The editor first: saving the open note starts the two-second wait for the widgets,
            // and quitting would end the program before that wait is over (build 271).
            MainActor.assumeIsolated {
                self?.fileWaitingCaptures()
                self?.flushPendingEdits()
                self?.flushWidgetSnapshot()
            }
        }
        #endif
        watchForExternalChanges()
        StartRecord.initFinished()
        // The day's backup and the clearing of old deleted notes run a few seconds after launch,
        // from `restoreVault` (build 261): both walk the whole vault, and the first screen needs
        // neither.
        calendarStore.onChange = { [weak self] in self?.calendarChangedSoon() }
        if calendarStore.hasAccess {
            calendarAccessGranted = true
            readCalendars()
            Task { await loadTimeBlocks() }
        }
        #if os(macOS)
        installClickMonitor()
        for delay in [0.5, 2.0, 5.0] {
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(delay))
                tameSplitViewColumns()
            }
        }
        #endif
        // Reports our own frames whenever a change is published while SwiftUI is mid-update,
        // which is what "Publishing changes from within view updates" complains about.
        //
        // Build 325: at most once every 5 seconds. `Thread.callStackSymbols` is slow (it names
        // every frame), and it ran on EVERY change of the model — hundreds right after a start
        // with a big vault, all on the main thread. That load is a suspect for the iPad that
        // "crashed every time" after updating to 322 (the system stops an app whose start
        // keeps the main thread busy too long). One sample still finds the code at fault.
        publishWatch = objectWillChange.sink { [weak self] _ in
            guard let self, Date().timeIntervalSince(self.lastPublishSample) > 5 else { return }
            self.lastPublishSample = Date()
            let frames = Thread.callStackSymbols
            guard frames.contains(where: { $0.contains("AG::") || $0.contains("AttributeGraph") || $0.contains("ViewGraph") }) else { return }
            // Case-insensitive: the app's module is PARAGON (PRODUCT_NAME) and the
            // package's is ParagonCore, so one spelling would miss half the frames.
            let ours = frames.filter { $0.range(of: "paragon", options: .caseInsensitive) != nil }.prefix(8)
            self.log("PUBLISH during view update:\n" + ours.joined(separator: "\n"))
        }
    }

    func log(_ line: String) {
        let stamp = DayWords.time(Date(), seconds: true)
        diagnostics.append("\(stamp) \(line)")
        if diagnostics.count > 500 { diagnostics.removeFirst(100) }
        print("PARAGON " + line)
    }

    var diagnosticsReport: String {
        var lines = ["PARAGON build \(BuildStamp.number)",
                     "section: \(section.map(\.title) ?? "nil")  note: \(selectedNotePath ?? "nil")",
                     "notes: \(notes.count)  goals: \(notes.filter { $0.kind == .goal }.map(\.title))",
                     ""]
        lines += diagnostics
        return lines.joined(separator: "\n")
    }

    func copyDiagnostics() {
        #if os(macOS)
        reportLayout("on copy", after: 0)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(diagnosticsReport, forType: .string)
        flash("Diagnostics copied. Paste them into the chat.")
        #endif
    }

    // MARK: Derived state

    var vaultPath: String? { vault?.rootURL.path }

    /// Stable per-device id; EventKit reminder identifiers are local to a device, so sync state is too.
    /// This device's name in the sync memory (`.ams-para/sync-state-<id>.json`).
    ///
    /// **Kept twice since build 307 (hardening-11)**: in the settings and in this device's
    /// keychain, which a settings wipe does not touch. A lost id made the next sync start from
    /// nothing — every task looked like a conflict, the note won, and ticks made on the phone
    /// were undone. The keychain copy is never synced to other devices: each has its own id.
    var deviceID: String {
        #if DEBUG
        // The test notes never ask the keychain (16 Nov 2026): an unsigned test copy on the Mac
        // can be made to wait there for a question from macOS, with no window drawn.
        if TestVault.isWanted { return "test-vault-device" }
        #endif
        if let id = defaults.string(forKey: deviceIDKey) {
            if DeviceIDKeychain.read() == nil { DeviceIDKeychain.write(id) }
            return id
        }
        let id = DeviceIDKeychain.read() ?? UUID().uuidString
        defaults.set(id, forKey: deviceIDKey)
        DeviceIDKeychain.write(id)
        return id
    }

    var autoSyncMinutes: Int {
        get { defaults.integer(forKey: autoSyncKey) }
        set {
            objectWillChange.send()
            defaults.set(newValue, forKey: autoSyncKey)
            scheduleAutoSync()
        }
    }

    // MARK: Alarms (build 423)

    /// The time alarms Apple Reminders gave back at this device's last sync, by task mark. The
    /// bell on a row is drawn from this and from nothing else. Set by `refreshAlarms` only.
    @Published private(set) var taskAlarms: [String: [Date]] = [:]
    /// The alarms before each project's deadline, as the last sync saw them (`Alarms.deadlineKey`).
    @Published private(set) var deadlineAlarms: [String: DeadlineLink] = [:]
    /// Other devices that used this folder lately with a build that can take an alarm off.
    /// Set by the safety look only.
    @Published private(set) var olderAlarmDevices: [VaultDevice] = []
    /// The question of build 423 is on screen. It is asked once on each device.
    @Published var alarmQuestionShown = false
    private let alarmAskKey = "alarmAsk423"
    /// Closed without an answer in this run (a tap beside the card): asked again at the next start.
    private var alarmQuestionPutOff = false
    /// Lists a quiet sync already said it held a note back for (said once, not every 15 minutes).
    private var heldJoinsSaid = Set<String>()

    /// Whether this device keeps Reminders in step by itself: on, off because he said so, or
    /// never chosen. "Never chosen" used to look exactly like "Off".
    var alarmChoice: Alarms.Choice {
        .from(minutes: defaults.object(forKey: autoSyncKey) as? Int, asked: defaults.string(forKey: alarmAskKey))
    }

    var hasRemindersAccess: Bool { EKEventStore.authorizationStatus(for: .reminder) == .fullAccess }

    /// Whether a note's tasks go to Apple Reminders at all (the rule of `SyncEngine.syncableNotes`).
    func syncsTasks(of note: Note) -> Bool {
        guard note.kind.isTaskKind, note.isSyncEnabled, !note.isArchived, !note.isConflictCopy else { return false }
        if note.kind == .area && !config.syncAreas { return false }
        if note.kind == .daily && !config.syncDailyNotes { return false }
        return lastReport?.notesLeftOut.contains { $0.path == note.relativePath } != true
    }

    /// What a task's row says about its alarm. A task in a note that never syncs says nothing:
    /// its page already reads "Not synced".
    func alarmShown(for ref: TaskRef) -> Alarms.Shown {
        guard ref.task.dueDate != nil, !ref.task.isDone, let note = note(at: ref.notePath), syncsTasks(of: note) else { return .nothing }
        return Alarms.shown(for: ref.task, alarms: ref.task.id.flatMap { taskAlarms[$0] }, now: Date())
    }

    /// The line of the task's date window: when it rings, or why there is no alarm yet.
    func alarmLine(for ref: TaskRef) -> String? {
        guard let note = note(at: ref.notePath) else { return nil }
        let device = AppModel.thisDevice
        guard syncsTasks(of: note) else { return ref.task.dueDate == nil ? nil : "No alarm: the tasks of this note are not synced to Reminders." }
        switch alarmShown(for: ref) {
        case .rings(let at):
            return "Alarm: \(Alarms.words(for: at, due: nil)), in Apple Reminders."
        case .noAlarmYet:
            if !alarmChoice.isOn { return "No alarm yet: Reminders sync is off on \(device). Turn it on in Settings \u{203A} Reminders sync." }
            if !hasRemindersAccess { return "No alarm yet: PARAGON may not use Reminders on \(device)." }
            return "No alarm yet. The next sync sets one, unless that day already has an alarm of yours."
        case .nothing:
            return alarmChoice.isOn ? "A day without a time rings at 09:00, a time at that time." : nil
        }
    }

    /// The alarms still to come before a project's deadline, as Apple Reminders gave them back.
    func deadlineAlarmDates(for note: Note) -> [Date] {
        Alarms.deadlineShown(projectID: index.projectID(of: note), links: deadlineAlarms, now: Date())
    }

    /// Under a project's deadline when no bell is drawn: "No alarm yet" while an alarm is
    /// still to be made, a plain reason when the one in Reminders was ticked off or removed
    /// there, nothing when both days before the deadline have gone by (second review: it
    /// promised an alarm that would never come).
    func deadlineAlarmWords(for note: Note) -> String? {
        guard Alarms.deadlineRings(for: note), let id = index.projectID(of: note) else { return nil }
        let ahead = Alarms.deadlines(for: [note], now: Date())
        guard !ahead.isEmpty else { return nil }
        // Still to be made, moved to a new day, or opened again after PARAGON's own tick.
        let coming = ahead.contains { alarm in
            guard let link = deadlineAlarms[Alarms.deadlineKey(id, alarm.daysBefore)] else { return true }
            return link.tickedHere == true || link.day != alarm.day
        }
        return coming ? "No alarm yet" : "No alarm: ticked off or removed in Reminders"
    }

    /// The question is put off for this run: a tap beside the card is not an answer.
    func putOffAlarmQuestion() {
        alarmQuestionShown = false
        alarmQuestionPutOff = true
    }

    /// Reads what this device's last sync wrote down about alarms. Never waits for iCloud.
    func refreshAlarms() {
        guard let vault else {
            if !taskAlarms.isEmpty { taskAlarms = [:] }
            if !deadlineAlarms.isEmpty { deadlineAlarms = [:] }
            return
        }
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        let id = deviceID
        let syncsHere = alarmChoice.isOn
        Task { [weak self] in
            let state: SyncState? = await AppModel.away {
                guard let copy = try? Vault(rootURL: root, config: config) else { return nil }
                let own = try? copy.loadSyncState(deviceID: id)
                // A device that does not sync by itself shows what another of his devices read
                // back last, when that is newer than its own memory: the alarm is in iCloud's
                // Reminders and rings here too.
                guard !syncsHere else { return own }
                let ownWritten = (try? FileManager.default.attributesOfItem(atPath: copy.syncStateURL(deviceID: id).path))?[.modificationDate] as? Date
                for file in copy.otherSyncStateFiles(currentDeviceID: id).reversed() {
                    guard let written = file.modifiedAt, written > (ownWritten ?? .distantPast) else { break }
                    // Only a memory that knows about alarms: one written by a build before 423
                    // has none, and every bell would go (second review).
                    if let other = try? copy.loadSyncState(deviceID: file.deviceName),
                       other.links.values.contains(where: { $0.alarms != nil }) { return other }
                }
                return own
            }
            guard let self, self.vault?.rootURL == root, let state else { return }
            let alarms = state.links.compactMapValues(\.alarms)
            if alarms != self.taskAlarms { self.taskAlarms = alarms }
            if state.deadlineAlarms != self.deadlineAlarms { self.deadlineAlarms = state.deadlineAlarms }
        }
    }

    /// Build 423: asked once on each device, when the notes are here and nothing else is on
    /// screen. Never in the test notes, unless a picture run asks for it.
    func askAboutAlarmsIfDue() {
        guard vault != nil, !startScreenUp, alarmChoice == .neverChosen, !alarmQuestionShown, !alarmQuestionPutOff,
              activeSheet == nil, errorMessage == nil,
              massChangeQuestion == nil, clockWaiting == nil, !isSyncing,
              notesWaitingForCloud.isEmpty, vault?.isArriving != true, vault?.configIsStandIn != true else { return }
        // The test notes never ask, unless a picture run or a screen test wants the card.
        #if DEBUG
        if TestVault.isWanted, !ProcessInfo.processInfo.arguments.contains("-paragon-ask-alarms") { return }
        #endif
        alarmQuestionShown = true
    }

    /// His answer. Either way the question never comes again on this device: "Not now" is a
    /// no he said himself, and Settings › Reminders sync says so.
    func answerAlarmQuestion(turnOn: Bool) {
        guard alarmQuestionShown else { return }
        alarmQuestionShown = false
        defaults.set(turnOn ? "on" : "no", forKey: alarmAskKey)
        log("alarm question: \(turnOn ? "turned on" : "not now")")
        guard turnOn else {
            objectWillChange.send()
            return
        }
        autoSyncMinutes = Alarms.standardMinutes
        // The test notes never reach Apple Reminders.
        #if DEBUG
        guard !TestVault.isWanted else { return }
        #endif
        // The first sync asks for Reminders once, and says so when it may not use them.
        Task { await syncNow() }
    }

    /// Calendars whose events are shown; nil means all of them.
    var visibleCalendarIDs: Set<String>? {
        get { (defaults.array(forKey: visibleCalendarsKey) as? [String]).map(Set.init) }
        set {
            objectWillChange.send()
            if let newValue { defaults.set(Array(newValue).sorted(), forKey: visibleCalendarsKey) }
            else { defaults.removeObject(forKey: visibleCalendarsKey) }
            Task { await refreshEvents() }
        }
    }

    func isCalendarVisible(_ id: String) -> Bool {
        visibleCalendarIDs?.contains(id) ?? true
    }

    func setCalendar(_ id: String, visible: Bool) {
        // Build 425: all of them off means none, and a calendar that is gone is not counted.
        visibleCalendarIDs = CalendarChoice.switching(id, on: visible, chosen: visibleCalendarIDs,
                                                      calendars: Set(calendars.map(\.id)))
        rememberCalendarNames()
    }

    /// Build 425: the names beside the chosen calendars' ids. Apple may give a calendar a new id;
    /// it is then found again by its account and name (`CalendarChoice`).
    private static let calendarNamesKey = "visibleCalendarNames"
    private var calendarNames: [String: String] {
        (defaults.dictionary(forKey: Self.calendarNamesKey) as? [String: String]) ?? [:]
    }

    private func rememberCalendarNames() {
        guard let chosen = visibleCalendarIDs, !calendars.isEmpty else { return }
        let before = calendarNames
        var names = before.filter { chosen.contains($0.key) }
        for calendar in calendars where chosen.contains(calendar.id) {
            names[calendar.id] = CalendarChoice.name(title: calendar.title, source: calendar.sourceTitle)
        }
        if names != before { defaults.set(names, forKey: Self.calendarNamesKey) }
    }

    /// Reads the list of calendars again, and finds a chosen one that has a new id.
    private func readCalendars() {
        calendars = calendarStore.calendars()
        if let chosen = visibleCalendarIDs {
            let now = calendars.map { ($0.id, CalendarChoice.name(title: $0.title, source: $0.sourceTitle)) }
            let found = CalendarChoice.found(chosen, remembered: calendarNames,
                                             calendars: Dictionary(now, uniquingKeysWith: { first, _ in first }))
            // Not through `visibleCalendarIDs`: that reads every shown day again, and whoever
            // asked for the list does so next.
            if found != chosen { defaults.set(Array(found).sorted(), forKey: visibleCalendarsKey) }
        }
        rememberCalendarNames()
    }

    /// The calendars whose events are read now; nil means every one.
    private var shownCalendarIDs: Set<String>? {
        CalendarChoice.shown(visibleCalendarIDs, remembered: calendarNames, calendars: Set(calendars.map(\.id)))
    }

    /// The calendar new time blocks are written to; nil means Calendar's default.
    var timeBlockCalendarID: String? {
        get { defaults.string(forKey: timeBlockCalendarKey) ?? calendarStore.defaultCalendarID }
        set {
            objectWillChange.send()
            if let newValue { defaults.set(newValue, forKey: timeBlockCalendarKey) }
            else { defaults.removeObject(forKey: timeBlockCalendarKey) }
        }
    }

    /// Whether a copy of the vault is saved before each sync (on by default).
    var backsUpBeforeSync: Bool {
        get { defaults.object(forKey: backupBeforeSyncKey) as? Bool ?? true }
        set {
            objectWillChange.send()
            defaults.set(newValue, forKey: backupBeforeSyncKey)
        }
    }

    /// Whether Today and daily notes show the day's Apple Calendar events (on by default).
    var showsCalendarEvents: Bool {
        get { defaults.object(forKey: showCalendarKey) as? Bool ?? true }
        set {
            objectWillChange.send()
            defaults.set(newValue, forKey: showCalendarKey)
            if newValue { Task { await self.refreshEvents() } }
            // The **Today's plan** widget says **Calendar not shown** while events are off, and
            // `widgetEvents()` reads today's when they come back on (build 273).
            writeWidgetSnapshotSoon()
        }
    }

    var config: VaultConfig {
        get { vault?.config ?? VaultConfig() }
        set {
            guard let vault else { return }
            objectWillChange.send()
            // Review round 8: config.json is written whole, so a change that does not touch the
            // lists kept apart takes them from the file as it is now — the other device may
            // have added or removed one since this device last read it.
            var merged = newValue
            if merged.listsKeptApart == vault.config.listsKeptApart, let disk = vault.configOnDisk() {
                merged.listsKeptApart = disk.listsKeptApart
            }
            do { try vault.save(config: merged) } catch { errorMessage = error.localizedDescription }
            // "Needs attention" on the Review row reads the config (stale days, the rhythm).
            refreshSidebarCounts()
            // Build 424: so does "Stalled N days" on every project row.
            refreshProjectGroups()
            // The review rhythm lives in the config and decides how many notes are "due for a
            // look", which the What is waiting widget shows. Build 275: a changed rhythm now
            // reaches the widget like any other change. An unchanged picture writes nothing.
            writeWidgetSnapshotSoon()
        }
    }

    func note(at path: String?) -> Note? {
        guard let path else { return nil }
        // Work notes are not in `notes` — that is what keeps them out of Today, the Map, the
        // search and Reminders — but the editor and the row actions look a note up by path,
        // so they are found here and nowhere else.
        //
        // Audit finding 37: by the index's own table, not a walk down the whole list — some
        // fifty places ask this, several of them for every row drawn. The index is made anew
        // in `notes.didSet`, before anything else there, so it always holds these very notes.
        return index.note(path: path) ?? workNotes.first { $0.relativePath == path }
    }

    // MARK: Work notes

    /// Notes in the vault's Work folder: a separate set, deliberately outside everything else.
    @Published private(set) var workNotes: [Note] = [] { didSet { stateGeneration &+= 1 } }
    /// Whether the Work row is in the sidebar. Not stored anywhere: it goes when the app does.
    @Published var workRevealed = false
    func refreshWorkNotes() {
        // The stamp first, the files after it (`FilesStamp`): never the other way round.
        workStampRead = vault?.workStamp
        workNotes = vault?.workNotes() ?? []
    }

    /// Build 337: a re-read of the notes reads the Work notes again only when their files are
    /// not the ones read last time. Everything that changes them here asks `refreshWorkNotes()`
    /// itself, as before.
    private func refreshWorkNotesIfChanged() {
        guard vault?.workStamp != workStampRead else { return }
        refreshWorkNotes()
    }
    private var workStampRead: FilesStamp?

    /// Counts how many times Work has been asked for, not whether it is showing. The phone
    /// pushes its screen from this: `workRevealed` changes exactly once, so every long press
    /// after the first changed nothing and the gesture looked broken (build 122).
    @Published private(set) var workRequests = 0

    /// The hidden way in: a long press, or the keyboard shortcut. Reveals the row and goes there.
    func revealWork() {
        refreshWorkNotes()
        workRevealed = true
        workRequests += 1
        show(section: .work, notePath: nil)
    }

    /// Puts it away again. The notes stay where they are; only the row goes.
    func hideWork() {
        workRevealed = false
        forgetWorkVisits()
        if section == .work { show(section: .inbox, notePath: nil) }
    }

    /// A work note by title, but only from inside another work note: the two sets do not see
    /// each other, which is the whole point of the Work section.
    func workNote(titled title: String, near note: Note) -> Note? {
        guard isWorkNote(note) else { return nil }
        return workNotes.first { $0.displayTitle.localizedCaseInsensitiveCompare(title) == .orderedSame }
    }

    // MARK: [[links]]

    /// The titles `[[` offers in a given note. A work note is offered its own set; every other
    /// note is offered the ordinary vault, so nothing leaks either way.
    func linkableTitles(from path: String) -> [String] {
        let here = note(at: path)
        let pool = (here.map(isWorkNote) ?? false) ? workNotes : notes
        return pool.filter { $0.relativePath != path && $0.kind != .inbox }.map(\.displayTitle)
    }

    /// Opens the note a `[[link]]` names. Says so plainly when there is no such note yet.
    func openWikiLink(_ title: String, from path: String) {
        guard let here = note(at: path) else { return }
        if let target = workNote(titled: title, near: here) ?? index.note(matching: title) {
            show(target)
        } else {
            // Never offer to make a note that may already exist and simply has not come
            // down from iCloud yet: that is how you end up with two of it (build 100).
            guard notesWaitingForCloud.isEmpty else {
                flash("Not found \u{2014} but \(notesWaitingForCloud.count) notes are still coming from iCloud")
                return
            }
            // The click can land inside a SwiftUI update (build 116), so the sheet is asked
            // for after the update rather than in the middle of one.
            afterUpdate {
                self.linkToCreate = LinkToCreate(title: title, fromPath: path, isWork: self.isWorkNote(here))
                self.activeSheet = .noteFromLink
            }
        }
    }

    /// The notes pointing at this one: through `goal`/`area`/`parent`/`related`, and through
    /// `[[links]]` in their text. Work notes are looked up among work notes only.
    func backlinks(to note: Note) -> [Note] {
        let title = note.displayTitle
        if isWorkNote(note) {
            return workNotes.filter { candidate in
                candidate.relativePath != note.relativePath
                    && WikiLinks.titles(in: candidate.text).contains { $0.localizedCaseInsensitiveCompare(title) == .orderedSame }
            }
        }
        // Audit finding 37: the note page asks this at every redraw, so with every letter
        // typed, and it read every note's links twice each time. `NoteIndex.linkedFrom` gives
        // the same list from links read once per change of the notes.
        return index.linkedFrom(note)
    }

    // MARK: Where you have been

    /// One place the app has been: a note, and the section it was shown in. Both, because
    /// coming back to a note in the wrong list would leave the middle column pointing
    /// somewhere else.
    ///
    /// Build 393 (his pick 10): a place can also be a SCREEN with no note open (Today, Map,
    /// Search, Weekly review …): then `path` is nil. Mac and iPad only.
    struct Visit: Equatable {
        let section: SidebarSection?
        let path: String?
    }

    /// The notes behind and ahead of the one on screen. Published so the Back and Forward
    /// buttons know whether there is anywhere to go.
    /// These and the four below are changed only in `AppModelNavigation.swift` (audit finding 57).
    @Published var backStack: [Visit] = []
    @Published var forwardStack: [Visit] = []
    /// Where we are, as far as the history is concerned.
    var currentVisit: Visit?
    /// The one arrival a Back or Forward is about to cause, so it is not filed as a new
    /// place visited — which would push what we just left back on and never move. It is
    /// dropped again a few turns later whatever happens: a guard that outlives its move
    /// would swallow the next note opened by hand.
    var expectedVisit: String?
    var expectedVisitToken = 0
    /// Counts the changes of screen, so a record that waits is dropped when something newer
    /// (a note opened, another screen) came first.
    var screenChangeToken = 0
    // MARK: A link to a note that is not there yet

    /// A `[[link]]` that names no note, and the note it was clicked in. The sheet reads it.
    struct LinkToCreate: Equatable {
        let title: String
        let fromPath: String
        /// A work note's links make work notes; everything else makes an ordinary note.
        let isWork: Bool
    }

    @Published var linkToCreate: LinkToCreate?

    /// Makes the note a link asked for. The title is the link's own words, so the link
    /// resolves the moment the note exists.
    func createNoteFromLink(kind: ParaKind) {
        guard let request = linkToCreate else { return }
        linkToCreate = nil
        if request.isWork {
            createWorkNote(title: request.title)
        } else {
            createNote(kind: kind, title: request.title)
        }
    }

    func createWorkNote(title: String) {
        guard let vault else { return }
        do {
            let note = try vault.createWorkNote(title: title)
            refreshWorkNotes()
            show(section: .work, notePath: note.relativePath)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Round 7 (build 314): the Mac's **Close Note**. The note's side goes and the list takes
    /// the whole window again; what was being typed is written first.
    func closeNote() {
        guard selectedNotePath != nil else { return }
        flushPendingEdits()
        selectedNotePath = nil
    }

    /// Lists bind their selection through these so SwiftUI's own selection resets, which
    /// happen while it is redrawing, publish after the redraw instead of in the middle of it.
    var sectionSelection: Binding<SidebarSection?> {
        Binding(get: { self.section },
                set: { value in self.afterUpdate { if self.section != value { self.section = value } } })
    }

    /// Sheet dismissal and alert dismissal are also written by SwiftUI mid-update.
    var sheetSelection: Binding<AppSheet?> {
        Binding(get: { self.activeSheet },
                set: { value in self.afterUpdate { if self.activeSheet != value { self.activeSheet = value } } })
    }

    var errorPresented: Binding<Bool> {
        Binding(get: { self.errorMessage != nil },
                set: { shown in if !shown { self.afterUpdate { self.errorMessage = nil } } })
    }

    var noteSelection: Binding<String?> {
        Binding(get: { self.selectedNotePath },
                set: { value in self.afterUpdate { if self.selectedNotePath != value { self.selectedNotePath = value } } })
    }

    func notes(in section: SidebarSection?, matching searchText: String = "") -> [Note] {
        let base: [Note]
        switch section {
        case .inbox?: base = notes.filter { $0.kind == .inbox }
        case .kind(let kind)?: base = notes.filter { $0.kind == kind }
        case .calendar?: base = index.dailyNotes
        case .recent?: base = recentNotes
        // Sections that are not a list of notes at all: they draw their own middle column.
        case .deleted?, .templates?, .snippets?, .tags?, .voiceNotes?, .putAway?: base = []
        case .work?: base = workNotes
        // Searching inside Aspirations searches the goal notes: the section's own list is the
        // aspirations, and a search falls through to the ordinary note list (build 199).
        case .aspirations?: base = notes.filter { $0.kind == .goal }
        case .today?, .review?, .map?, .timeBlocks?, .done?, .allActions?, .search?, nil: base = notes
        }
        let query = searchText.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return base }
        return base.filter { $0.title.localizedCaseInsensitiveContains(query) || $0.body.localizedCaseInsensitiveContains(query) }
    }

    /// Nothing here reads every note: those numbers are in `sidebarCounts` (hardening 07).
    func count(for section: SidebarSection) -> Int {
        switch section {
        case .inbox: return note(at: vault?.config.inboxFile)?.awaitingTasks().count ?? 0
        case .today: return sidebarCounts.today
        case .calendar, .map, .search, .voiceNotes, .putAway: return 0
        case .recent: return recentNotes.count
        case .deleted: return deletedNotes.count
        case .templates: return 0
        case .snippets: return snippets.count
        case .tags: return sidebarCounts.tags
        case .work: return workNotes.count
        case .allActions: return sidebarCounts.openTasks
        case .timeBlocks: return timeBlocks.filter { $0.day == .today() }.count
        case .done: return sidebarCounts.doneToday
        case .review: return sidebarCounts.projectsNeedingAttention
        case .aspirations: return sidebarCounts.aspirations
        // **Dated goals only**, since build 199: the row is a list of them, and a count that
        // included the aspirations would not be the number of rows below it.
        case .kind(.goal): return sidebarCounts.datedGoals
        // **The projects still running**, since build 253: Done, Missed and Dropped fold away
        // at the foot of the list, and a count that included them would not be the work in it.
        case .kind(.project): return sidebarCounts.liveProjects
        case .kind(let kind): return sidebarCounts.notesByKind[kind] ?? 0
        }
    }

    // MARK: Vault lifecycle

    /// A folder picked as the vault, and what a look at it found. `finding` is nil while the
    /// first look is still under way.
    struct FolderChoice: Equatable {
        var url: URL
        var name: String
        var finding: FolderLook.Finding?
        /// The folder is in iCloud and looked empty (or part of it never got listed) even after
        /// waiting: the offer is made, with a word of caution.
        var mayBeIncomplete = false
    }

    private var folderLookTask: Task<Void, Never>?

    /// Looks at a folder he picked **before anything is written into it** (build 308,
    /// hardening-16). Until then the picker went straight to `openVault(at:)`, whose
    /// `bootstrap()` wrote six folders, templates, an Inbox note and a settings file into
    /// whatever was chosen. The look runs on a thread of its own and is repeated every two
    /// seconds while iCloud is still listing the folder; the sheet says which it is.
    func lookAtFolder(_ url: URL) {
        folderLookTask?.cancel()
        folderChoice = FolderChoice(url: url, name: url.lastPathComponent)
        folderLookTask = Task { [weak self] in
            var looks = 0
            while !Task.isCancelled {
                let look: FolderLook = await AppModel.offMain {
                    let scoped = url.startAccessingSecurityScopedResource()
                    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                    return FolderLook.look(at: url)
                }
                guard let self, !Task.isCancelled, self.folderChoice?.url == url else { return }
                looks += 1
                // Three looks (six seconds) for a folder that only looks empty; longer for one
                // iCloud says it has not listed. After that he decides, with a caution.
                let settled = looks >= (look.foldersNotListed > 0 ? 10 : 3)
                let finding = look.finding(settled: settled)
                self.folderChoice?.finding = finding
                self.folderChoice?.mayBeIncomplete = look.inCloud && (look.isEmpty || look.foldersNotListed > 0)
                if finding != .stillListing {
                    self.log("folder looked at: \(finding)")
                    return
                }
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    /// His yes: open the folder (and, for one that is not a vault yet, set it up).
    func confirmFolderChoice() {
        guard let choice = folderChoice else { return }
        let setUpNow: Bool
        switch choice.finding {
        case .vault: setUpNow = false
        case .notAVault: setUpNow = true
        default: return
        }
        folderLookTask?.cancel()
        folderChoice = nil
        openVault(at: choice.url, setUpNow: setUpNow)
    }

    /// His no: nothing was written, and nothing is.
    func cancelFolderChoice() {
        folderLookTask?.cancel()
        folderChoice = nil
    }

    /// `setUpNow`: he has just said yes to making this folder his notes folder, so its standard
    /// folders and first notes are made at once, online or not.
    func openVault(at url: URL, ownFolder: Bool = false, setUpNow: Bool = false) {
        guard !isSyncing else {
            errorMessage = "A sync is running. Try again when it has finished."
            return
        }
        flushPendingEdits()
        // Open the new folder first; the current vault stays usable if that fails.
        let scoped = url.startAccessingSecurityScopedResource()
        // Build 319: a folder a move is still filling is never opened as a vault, whoever asks.
        if case .halfMade(let stamp) = VaultMove.standing(of: url) {
            if scoped { url.stopAccessingSecurityScopedResource() }
            errorMessage = "\(stamp.deviceName) started copying notes into this folder on \(VaultMove.day(stamp.at)) and has not finished. The notes are still in their old folder."
            return
        }
        let opened: Vault
        do {
            opened = try Vault(rootURL: url)
            Self.keepNoteWrites(for: opened, deviceID: deviceID)
            try prepareFolder(opened, setUpNow: setUpNow)
        } catch {
            if scoped { url.stopAccessingSecurityScopedResource() }
            errorMessage = error.localizedDescription
            return
        }
        // A clock running on the old vault is written there first: its lines belong to that
        // vault's daily note, and Done must never tick a task in another one. When that cannot
        // be done the vault is not changed, so the time is not lost.
        guard settleFocusBeforeLeavingVault() else {
            if scoped { url.stopAccessingSecurityScopedResource() }
            return
        }
        securityScopedURL?.stopAccessingSecurityScopedResource()
        securityScopedURL = scoped ? url : nil
        // Build 319: PARAGON's own iCloud folder needs no bookmark; the app finds it by itself.
        // Also when he picked that very folder by hand in the folder chooser.
        if ownFolder || VaultPlaceWords.isOwnFolder(path: opened.rootURL.path) { storeOwnFolderChoice() } else { storeBookmark(for: url) }
        vaultProblem = nil
        selectedNotePath = nil
        clearHistory()
        syncStoppedToAsk = false
        reminderQuestions = .init()
        noteMoves = NoteMoves()
        forgetRemovedHere(ifOtherFolderThan: opened.rootURL)
        // At a start no folder was open before: the wait on the device goes on.
        if let before = vault?.rootURL, before != opened.rootURL { forgetDailyCopyWait() }
        vault = opened
        // A different vault is a different picture: nothing written for the old one may decide
        // that this one needs no new file (build 271).
        forgetWidgetSnapshot()
        // An Undo belongs to the vault it was made in (build 277). Only the offer goes: a message
        // that `settleFocusBeforeLeavingVault()` has just flashed ("the clock ... had run for over
        // 12 hours") must still be drawn.
        undoOffer = nil
        cloudWatcher.watch(opened.rootURL)
        watchDevices()
        StartRecord.note(.folderOpened)
        reload()
        StartRecord.note(.notesRead, count: notes.count)
        refreshAlarms()
        followArrival(of: opened)
        // Build 340: lines waiting in the outbox (Share, Shortcuts, AMS Seedboard) are filed as
        // soon as there is a vault. Before, the only looks came when the window appeared and on
        // `.active` — both BEFORE PARAGON's own folder had opened (it opens off the main thread),
        // so on the Mac they waited until the window was hidden and shown again.
        // Build 425: a start, so the lines waiting outside give iCloud a moment first. The ticks
        // made on a widget wait for the same moment.
        afterUpdate { [weak self] in
            self?.drainOutboxAtFront(awayFor: .infinity)
            self?.applyWidgetTicks()
        }
        fetchCloudFiles(force: true)
        sayIfARestoreWasCutOff()
        backUpDaily()
        purgeOldDeleted()
        scheduleAutoSync()
        planQuietSyncAfterOpening()
        afterUpdate { [weak self] in self?.askAboutAlarmsIfDue() }
        vaultOpenedForOwnFolder()
    }

    // MARK: A folder iCloud is still listing (audit finding 31)

    private var arrivalTask: Task<Void, Never>?

    /// The standard folders and first notes, at once — unless the folder is in iCloud and was
    /// set up before: what looks missing may only not be listed yet, and `followArrival` does
    /// it when the list is here.
    private func prepareFolder(_ vault: Vault, setUpNow: Bool) throws {
        let inCloud = (try? vault.rootURL.resourceValues(forKeys: [.isUbiquitousItemKey]))?.isUbiquitousItem == true
        vault.isArriving = VaultArrival.hasToWait(inCloud: inCloud, justSetUp: setUpNow)
        if !vault.isArriving { try vault.bootstrap() }
    }

    /// Looks every two seconds whether the folder's list has settled (`VaultArrival`). Then what
    /// was held back is done: missing standard folders, waiting lines, the health line.
    private func followArrival(of vault: Vault) {
        arrivalTask?.cancel()
        guard vault.isArriving else { return }
        let opened = Date()
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        arrivalTask = Task { @MainActor [weak self] in
            var looks = 0
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(VaultArrival.pause(looks: looks, waited: Date().timeIntervalSince(opened))))
                guard !Task.isCancelled, let self, self.vault === vault else { return }
                if self.isRestoring { continue }
                let gathered = self.cloudWatcher.hasGathered
                @MainActor func quiet() -> TimeInterval? { self.cloudWatcher.lastHeard.map { Date().timeIntervalSince($0) } }
                guard VaultArrival.isTimeToLook(gathered: gathered, quietFor: quiet(),
                                                waited: Date().timeIntervalSince(opened)) else { continue }
                looks += 1
                let look: FolderLook = await AppModel.offMain { FolderLook.look(at: root, config: config) }
                guard !Task.isCancelled, self.vault === vault else { return }
                let standing = VaultArrival.standing(gathered: gathered, quietFor: quiet(),
                                                     waited: Date().timeIntervalSince(opened), look: look)
                guard standing != .arriving else { continue }
                self.log("the folder's list is here: \(standing)")
                vault.isArriving = false
                if standing == .listed { try? vault.bootstrap() }
                // At once: the Inbox and the folders just made are on screen, not in ten seconds.
                self.reload()
                self.drainOutbox()
                // Build 425: the ticks that waited for a note not listed yet.
                self.applyWidgetTicks()
                self.updateHealthLine()
                return
            }
        }
    }

    func closeVault() {
        guard !isSyncing else {
            errorMessage = "A sync is running. Try again when it has finished."
            return
        }
        flushPendingEdits()
        guard settleFocusBeforeLeavingVault() else { return }
        forgetDailyCopyWait()
        arrivalTask?.cancel()
        autoSyncTask?.cancel()
        changeSync?.cancel()
        changeSync = nil
        changeSyncDue = nil
        noteDeviceTask?.cancel()
        noteDeviceTask = nil
        autoSyncTask = nil
        syncWaitsForCloud = false
        syncStoppedToAsk = false
        securityScopedURL?.stopAccessingSecurityScopedResource()
        securityScopedURL = nil
        defaults.removeObject(forKey: bookmarkKey)
        defaults.removeObject(forKey: ownFolderKey)
        cloudWatcher.stop()
        devicesWatcher.stop()
        safetyAgainTask?.cancel()
        safetyPollTask?.cancel()
        safetyPollTask = nil
        safetyAgainLeft = 24
        safetyDevices = []
        safetyDevicesRoot = nil
        olderAlarmDevices = []
        alarmQuestionShown = false
        vault = nil
        refreshAlarms()
        notes = []
        // After `notes = []`, whose change has started a write of its own: with no vault open
        // `writeWidgetSnapshot` would write "nothing due, nothing waiting" (build 179). The
        // guard against that is new in build 271. The file already on disk stays as it was.
        forgetWidgetSnapshot()
        // An Undo belongs to the vault it was made in (build 277). Only the offer goes: a message
        // that `settleFocusBeforeLeavingVault()` has just flashed ("the clock ... had run for over
        // 12 hours") must still be drawn.
        undoOffer = nil
        selectedNotePath = nil
        clearHistory()
    }

    /// Writes the unsaved text of every open editor, and tries again what was refused when an
    /// editor closed.
    func flushPendingEdits() {
        openEditors.flushAll()
        saveUnsavedWords()
    }

    /// Files the captures that still wait for the name of the place, without it: the app goes to
    /// the background or quits, the notes folder is left, or a restore starts.
    func fileWaitingCaptures() { waitingCaptures.flushAll() }

    /// The editor of this note is closing with unsaved text. Nothing is written into the note yet
    /// (SwiftUI is swapping views); `saveUnsavedWords` does it right after.
    func keepUnsaved(_ words: UnsavedWords, forNoteBy editor: UUID) {
        unsavedNotes.release(editor)
        unsavedNotes.keep(words)
        storeUnsavedWords()
    }

    /// An open editor's save was refused. It tries again itself; this is for the file.
    func holdUnsaved(_ words: UnsavedWords, forNoteBy editor: UUID) {
        unsavedNotes.hold(words, by: editor)
        storeUnsavedWords()
    }

    func holdUnsaved(_ words: UnsavedWords, forTemplateBy editor: UUID) {
        unsavedTemplates.hold(words, by: editor)
        storeUnsavedWords()
    }

    /// The editor holds nothing unsaved any more.
    func releaseUnsaved(by editor: UUID) {
        unsavedNotes.release(editor)
        unsavedTemplates.release(editor)
        storeUnsavedWords()
    }

    /// Whether words typed in this note are still not in its file, in an open editor or kept
    /// from a closed one. Asked right after `flushPendingEdits`: these were refused.
    func hasUnsavedWords(forNoteAt path: String) -> Bool {
        openEditors.holdsUnsaved(path) || unsavedNotes.holds(path, in: vaultPath ?? "")
    }

    /// What was typed in this note and could not be saved, handed back to its editor.
    func takeUnsaved(forNoteAt path: String, by editor: UUID) -> UnsavedWords? {
        guard let root = vaultPath else { return nil }
        return unsavedNotes.take(path, in: root, by: editor)
    }

    func takeUnsaved(forTemplate name: String, by editor: UUID) -> UnsavedWords? {
        guard let root = vaultPath else { return nil }
        return unsavedTemplates.take(name, in: root, by: editor)
    }

    /// For the question before a template is removed.
    func hasUnsavedWords(inTemplate name: String) -> Bool {
        vaultPath.map { unsavedTemplates.has(name, in: $0) } ?? false
    }

    /// Saves what closed editors left. What is refused is kept, and said once: `closing` is the
    /// note that was closed just now. A later try that is refused again says nothing new.
    func saveUnsavedWords(closing: String? = nil) {
        guard let vault, let root = vaultPath, !(unsavedNotes.isEmpty && unsavedTemplates.isEmpty) else {
            // Nothing waits, but the file may still hold words that are saved by now.
            storeUnsavedWords()
            return
        }
        var refusedNow: String?
        for words in unsavedNotes.takeAll(in: root) {
            if words.place != closing, mayStillArrive(words.place, in: vault) {
                unsavedNotes.keep(words)
                continue
            }
            let said = errorMessage
            if save(unsaved: words, in: vault) { continue }
            unsavedNotes.keep(words)
            errorMessage = said
            if words.place == closing { refusedNow = words.place }
        }
        for words in unsavedTemplates.takeAll(in: root) {
            guard !filesMayStillBeListed,
                  !saveTemplate(named: words.place, text: words.text, startedFrom: words.startedFrom,
                                announce: false).isFailed else {
                unsavedTemplates.keep(words)
                continue
            }
        }
        let onDevice = storeUnsavedWords()
        if let refusedNow { sayKept(note(at: refusedNow)?.displayTitle ?? refusedNow, onDevice: onDevice) }
    }

    /// A note that is only on its way from iCloud is waited for, not given a copy.
    private func mayStillArrive(_ path: String, in vault: Vault) -> Bool {
        note(at: path) == nil
            && (notesWaitingForCloud.contains(path) || Vault.contentsNotHere(vault.url(for: path))
                || filesMayStillBeListed || vault.configIsStandIn)
    }

    /// The open note editors whose save was refused try again, every ten seconds. The reason was
    /// said when it happened; the editor shows a quiet line until it is saved.
    private func retryOpenEditors() {
        guard let vault, let root = vaultPath else { return }
        let ready = unsavedNotes.holders(in: root).filter { !mayStillArrive($0.value, in: vault) }
        for id in ready.keys {
            let said = errorMessage
            openEditors.flush([id])
            if unsavedNotes.holders(in: root)[id] != nil { errorMessage = said }
        }
    }

    /// True when the words are somewhere in the notes folder now: in the note, or in a copy.
    private func save(unsaved words: UnsavedWords, in vault: Vault) -> Bool {
        guard note(at: words.place) == nil else {
            return saveText(words.text, forNoteAt: words.place, startedFrom: words.startedFrom) != .failed
        }
        do {
            guard let copy = try vault.rescueOutsideFolders(words) else {
                return saveText(words.text, forNoteAt: words.place, startedFrom: words.startedFrom) != .failed
            }
            log("typed words of a note outside every notes folder kept: \(copy.relativePath)")
            reload()
            errorMessage = "\u{201C}\(words.place)\u{201D} is in none of your notes folders any more. What you typed in it is saved in Resources as \u{201C}\(copy.displayTitle)\u{201D}."
            return true
        } catch {
            log("typed words not rescued: \(error.localizedDescription)")
            return false
        }
    }

    private func sayKept(_ name: String, onDevice: Bool) {
        let words = "What you typed in \u{201C}\(name)\u{201D} could not be saved yet. "
        errorMessage = words + (onDevice
            ? "PARAGON keeps your words on this device and tries again by itself, also after it was closed. Open \u{201C}\(name)\u{201D} again to see them."
            : "PARAGON tries again by itself while it is open. Do not quit it before that; open \u{201C}\(name)\u{201D} again to see them.")
    }

    /// The small file of unsaved words: this device's own, outside iCloud and the notes folder.
    /// None in the screen tests, which must not leave or find anything.
    private var unsavedWordsFile: UnsavedWordsFile? {
        #if DEBUG
        if TestVault.isWanted { return nil }
        #endif
        return deviceBackupPlace.map {
            UnsavedWordsFile(url: $0.appendingPathComponent("AMS PARA", isDirectory: true)
                .appendingPathComponent("unsaved-words.json"))
        }
    }

    private func loadUnsavedWords() {
        guard let file = unsavedWordsFile else { return }
        unsavedOnDisk = file.read()
        unsavedNotes = UnsavedWordsShelf(unsavedOnDisk.notes)
        unsavedTemplates = UnsavedWordsShelf(unsavedOnDisk.templates)
    }

    /// Writes the file when something changed; false when the words are not in it.
    @discardableResult
    private func storeUnsavedWords() -> Bool {
        let now = UnsavedWordsFile.Contents(notes: unsavedNotes.all, templates: unsavedTemplates.all)
        guard now != unsavedOnDisk else { return true }
        guard let file = unsavedWordsFile else { return false }
        do {
            try file.write(now)
            unsavedOnDisk = now
            unsavedFileFailed = false
            return true
        } catch {
            // Tried again at the next look: words that are saved by now must not stay in it, or
            // the next start would put them into the note once more. Logged once.
            if !unsavedFileFailed { log("unsaved words not written on this device: \(error.localizedDescription)") }
            unsavedFileFailed = true
            return false
        }
    }

    // MARK: Changes made outside the app

    /// The fingerprint. `fromFiles` asks each note's file for its date; false takes the date the
    /// note was read with, which is what a re-read uses (review round 2): a file changed between
    /// that read and this line then still differs from the fingerprint, and the next check reads
    /// it, instead of the change being signed off unseen. The two give the same answer for a
    /// note that has not changed since it was read. `nonisolated`, so the background re-read can
    /// work it out on a `Vault` of its own.
    nonisolated private static func signature(of vault: Vault, notes: [Note], fromFiles: Bool) -> String {
        var parts: [String] = signatureOfFolders(in: vault)
        for note in notes {
            let date = fromFiles ? vault.modificationDate(of: note.relativePath) : note.modifiedAt
            parts.append("\(note.relativePath)@\(date?.timeIntervalSince1970 ?? 0)")
        }
        return parts.joined(separator: "|")
    }

    nonisolated private static func signatureOfFolders(in vault: Vault) -> [String] {
        var parts: [String] = []
        // Folder dates change when notes are added or removed. Templates is in the list so a
        // template edited on the other device is picked up too; nothing else notices it.
        for folder in [vault.config.projectsFolder, vault.config.areasFolder, vault.config.resourcesFolder,
                       vault.config.archiveFolder, vault.config.calendarFolder, vault.config.goalsFolder,
                       vault.config.templatesFolder] {
            parts.append("\(folder)/@\(vault.modificationDate(of: folder)?.timeIntervalSince1970 ?? 0)")
        }
        for name in vault.templateNames() {
            let path = "\(vault.config.templatesFolder)/\(name).md"
            parts.append("\(path)@\(vault.modificationDate(of: path)?.timeIntervalSince1970 ?? 0)")
        }
        return parts
    }

    // MARK: Files iCloud has not sent yet

    /// Vault files this device does not have the contents of, by relative path. A note or a
    /// template written on the Mac reaches the iPhone as a placeholder, and iCloud only
    /// fetches it when something asks: `Vault.downloadCloudFiles` is that asking, and this is
    /// what it is still waiting for.
    @Published private(set) var cloudDownloads: [String] = []
    private var lastCloudCheck: Date?

    /// The background pass (build 261): one at a time, and how many have been started, so the
    /// answer of a pass given up as stuck is ignored when it comes back after all.
    private var cloudPassStarted: Date?
    private var cloudPassNumber = 0

    /// Asks iCloud for everything missing, then **waits for the notes the last read named as
    /// still coming — on a GCD thread, never this one** (build 261). Until 261 that waiting was
    /// in `reload()`, on the main thread and starting inside `init`, and a phone with notes
    /// still in iCloud could wait past what iOS allows a launch. A coordinated read is what makes
    /// iCloud bring a file down (build 101) and it leaves the file's date alone (build 102), so
    /// the pass reloads by itself when anything came.
    ///
    /// Runs on the change poll at most once a minute, counted from the end of the last pass. A
    /// pass still running after `passLength` plus two longest waits is taken to be stuck and a
    /// new one may start, so one read that never returns cannot stop the asking for good.
    func fetchCloudFiles(force: Bool = false) {
        guard let vault else { return }
        let now = Date()
        if let started = cloudPassStarted,
           now.timeIntervalSince(started) < CloudFiles.passLength + 2 * CloudFiles.longestWait {
            return
        }
        if !force, let last = lastCloudCheck, now.timeIntervalSince(last) < 60 { return }
        if cloudPassStarted != nil { log("an iCloud pass has not come back; starting another") }
        cloudPassNumber += 1
        let number = cloudPassNumber
        cloudPassStarted = now
        lastCloudCheck = now
        let root: URL = vault.rootURL
        let skipped: String = Vault.stateFolderName
        // Plain URLs only: a `Vault` is a class the main thread changes.
        let wanted: [URL] = cloudPassOrder(vault).map { vault.url(for: $0) }
        let waitingAtStart: Int = notesWaitingForCloud.count
        Task { [weak self] in
            let asked: [String] = await AppModel.offMain { () -> [String] in
                CloudFiles.downloadMissing(under: root, skipping: skipped)
            }
            self?.cloudDownloadsFound(asked, pass: number)
            let arrived: Int = await AppModel.offMain { () -> Int in
                CloudFiles.fetch(wanted, within: CloudFiles.passLength).count
            }
            self?.cloudPassFinished(number: number, arrived: arrived, waitingAtStart: waitingAtStart, root: root)
        }
    }

    /// What the pass waits for, most wanted first: the Inbox, then today's and this week's
    /// notes — what the first screens show — then everything else still coming. Notes being
    /// updated are left out: the walk has asked for them, an older copy reads at once and would
    /// count as "arrived" every minute, and the newer copy's date is what the change check sees.
    private func cloudPassOrder(_ vault: Vault) -> [String] {
        let first = [vault.config.inboxFile, vault.dailyNotePath(for: .today()),
                     vault.weeklyNotePath(for: WeekRef(containing: .today()))]
        let waiting = notesWaitingForCloud
        var order = first.filter { waiting.contains($0) }
        order += waiting.filter { !first.contains($0) }
        return order
    }

    /// Blocking file work on a GCD thread, the answer handed back. GCD, not `Task.detached`: a
    /// coordinated read holds its thread for as long as iCloud takes, and the task pool has only
    /// as many threads as the device has cores.
    nonisolated private static func offMain<T: Sendable>(_ work: @escaping @Sendable () -> T) async -> T {
        await withCheckedContinuation { (continuation: CheckedContinuation<T, Never>) in
            DispatchQueue.global(qos: .utility).async {
                continuation.resume(returning: work())
            }
        }
    }

    private func cloudPassFinished(number: Int, arrived: Int, waitingAtStart: Int, root: URL) {
        // A pass given up as stuck, coming back after all: a newer one has its say.
        guard number == cloudPassNumber else { return }
        cloudPassStarted = nil
        // The poll's minute counts from the END of a pass.
        lastCloudCheck = Date()
        guard let vault else { return }
        guard vault.rootURL == root else {
            // Another folder was opened meanwhile, and its pass was refused while this one ran.
            fetchCloudFiles(force: true)
            return
        }
        guard arrived > 0, !isSyncing else { return }
        log("iCloud sent \(arrived) note\(arrived == 1 ? "" : "s"); re-reading the vault")
        // `reload()` files any capture kept for a note that has now arrived.
        reload()
        // The day's backup, if launch had to put it off because nothing was here yet.
        backUpDaily()
        // Again at once only on real progress, so a file that reads but never lands cannot keep
        // this going.
        if !notesWaitingForCloud.isEmpty, notesWaitingForCloud.count < waitingAtStart {
            fetchCloudFiles(force: true)
        }
    }

    /// iCloud has finished with something in the vault. A note that has just come down is not
    /// a change the vault signature can see — materialising a file leaves its date alone — so a
    /// vault with anything outstanding is simply read again.
    private func cloudFilesChanged() {
        guard let vault, !isSyncing else { return }
        // Review round 8: the settings may be what changed (a list kept apart on the other
        // device). They were read only when the vault was opened.
        if vault.reloadConfigIfChanged() {
            log("settings changed on another device; read again")
            objectWillChange.send()
            refreshSidebarCounts()
        }
        if !notesWaitingForCloud.isEmpty || !cloudDownloads.isEmpty {
            log("iCloud reported a change; re-reading the vault")
            reloadInBackground()
        } else {
            checkForExternalChanges()
        }
    }

    private func cloudDownloadsFound(_ pending: [String], pass: Int) {
        guard pass == cloudPassNumber, pending != cloudDownloads else { return }
        cloudDownloads = pending
        if !pending.isEmpty { log("waiting for iCloud: \(pending.joined(separator: ", "))") }
    }

    /// Notes on this device that could not be read because iCloud has not sent their contents
    /// yet. An empty list is not proof of an empty vault, and the app must say which it is.
    @Published private(set) var notesWaitingForCloud: [String] = []
    /// Notes read from an older copy while iCloud holds a newer one (build 261). Shown as they
    /// are; a whole-vault write waits for them.
    @Published private(set) var notesBeingUpdated: [String] = []

    /// Notes that could not be read for some other reason: damaged, or in an encoding this
    /// app does not understand.
    @Published private(set) var unreadableNotes: [String] = []

    /// Why there is no vault open, when the app expected one (build 179). Nil on a genuine
    /// first run — that is not a problem, it is a beginning.
    @Published var vaultProblem: String?

    /// Reloads when files changed on disk (iCloud, the iPhone, another editor), checking every
    /// few seconds. A dirty editor keeps its text; its save then meets the conflict check.
    func checkForExternalChanges() {
        // Build 425: a new day began while PARAGON stayed open.
        let today = DateOnly.today()
        if today != dayLooked {
            let was = dayLooked
            dayLooked = today
            dayTurned(from: was, to: today)
        }
        if DateOnly.today() != projectGroupsDay { refreshProjectGroups() }
        if DateOnly.today() != sidebarCounts.day { refreshSidebarCounts() }
        // The widgets' midnight rule (build 271): nothing in the notes changes at midnight, but
        // the day on the summary does, and "today" is what its lines are counted from.
        if let last = lastWidgetSnapshot, last.day != DateOnly.today() { writeWidgetSnapshot() }
        storeUnsavedWords()
        if DayTurn.startsDailyJobs(waiting: dailyJobsWait, folderOpen: vault != nil, syncRunning: isSyncing) {
            dailyJobsWait = false
            log("a new day began with PARAGON open: the day's backup starts")
            backUpDaily()
            purgeOldDeleted()
        }
        guard vault != nil, !isSyncing else { return }
        // Build 317: tasks ticked on a widget while PARAGON is open (the Mac's desktop).
        applyWidgetTicks()
        // Build 425: a line that waited for a newer copy of its note is filed once that copy is
        // here, or the wait is over (`NewerCopyWait`).
        if !frontPausePending, vault?.takeEndedNewerCopyWaits() == true { drainOutbox() }
        // Words a closed editor could not save: tried again here, every ten seconds.
        saveUnsavedWords()
        retryOpenEditors()
        fetchCloudFiles()
        // Notes still coming from iCloud need another look even though nothing on disk has
        // changed: materialising a file does not change its date, so the signature below would
        // never notice them arriving (build 102).
        //
        // Both re-reads below run in the background (review round 2, hardening-17): this is the
        // 10 s tick, and read here it stopped the app for as long as the vault took to read —
        // every 10 s for as long as one note was still coming.
        if !notesWaitingForCloud.isEmpty {
            reloadInBackground()
            return
        }
        // Build 321 (found in the trial of PARAGON's own folder, 14 November 2026): a note that
        // was "being updated" (an older copy here, a newer one in iCloud) can become current
        // without any file date changing after the last re-read. Nothing then looked again, so
        // a sync that waited for it waited for good: the ring stayed yellow with "iCloud".
        // Metadata only, and only for the notes named: when all of them are here, read again,
        // and the waiting sync starts by itself.
        if !notesBeingUpdated.isEmpty, let vault {
            let presences = notesBeingUpdated.map { CloudFiles.presence(of: vault.url(for: $0)) }
            if SyncWait.updatedNotesHaveArrived(presences) {
                log("notes being updated have arrived; reloading")
                reloadInBackground()
                return
            }
        }
        lookForParkedVersionsNowAndThen()
        takeInSmallFilesThatArrived()
        lookForOutsideChanges()
    }

    /// Build 425: the day the ten-second look last saw, so what belongs to a day is set right
    /// when the next one begins on a PARAGON that was left open.
    private var dayLooked = DateOnly.today()

    private func dayTurned(from was: DateOnly, to today: DateOnly) {
        // "Caught today" counted yesterday's captures until the app was started again.
        loadCaughtToday()
        // Time Blocks stood on "today": it goes on to the new one. A day he chose stays.
        let planned = DayTurn.plannerDay(shown: plannerDay, was: was, today: today)
        if planned != plannerDay { plannerDay = planned }
        // The day's backup and the 30-day emptying of Removed were only started when the
        // folder opened: a PARAGON left open made no backup on the days after.
        dailyJobsWait = true
    }

    /// Build 425: the new day's backup and emptying are still to be started (see `DayTurn`).
    private var dailyJobsWait = false

    /// One look at a time, numbered like the background re-read: one that has not come back
    /// after a minute is taken as stuck, a new one may start, and the old answer is ignored.
    private var outsideLookStarted: Date?
    private var outsideLookNumber = 0
    /// Asked for again while one was under way (iCloud's own notice comes in bursts): a file
    /// changed after the look had passed it would otherwise wait for the next 10 s check.
    private var outsideLookWantedAgain = false
    /// How many more times a look may be taken again because a note was saved here while it
    /// ran (`OutsideLook.looksAgain`). Filled up by every look that ends any other way.
    private var outsideLooksAgainLeft = OutsideLook.looksAgain

    /// The last step of the 10 s check: has a note's file another date than the one it was read
    /// with? **Asked on another thread** (audit finding 38). Every note's file is asked for its
    /// date, and done here it held the screen every ten seconds for as long as that took — on a
    /// phone, in an iCloud folder, with a few thousand notes, long enough to feel while typing.
    ///
    /// The look works on a `Vault` of its own and the notes held when it started, and its
    /// answer is read by `OutsideLook.answer`: it is compared with the fingerprint held at the
    /// start, never with a newer one, and it only ever asks for a re-read. It writes nothing,
    /// and nothing at all when the folder was closed or changed, or a sync began, meanwhile.
    private func lookForOutsideChanges() {
        guard let vault else { return }
        let now = Date()
        if let started = outsideLookStarted, now.timeIntervalSince(started) < 60 {
            outsideLookWantedAgain = true
            return
        }
        if outsideLookStarted != nil { log("a look for outside changes has not come back; starting another") }
        outsideLookNumber += 1
        outsideLookStarted = now
        outsideLookWantedAgain = false
        let number: Int = outsideLookNumber
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        let known: [Note] = notes
        let held: String? = vaultSignature
        let generation: Int = stateGeneration
        Task { [weak self] in
            let found: String? = await AppModel.offMain { () -> String? in
                guard let own = try? Vault(rootURL: root, config: config) else { return nil }
                return AppModel.signature(of: own, notes: known, fromFiles: true)
            }
            self?.outsideLookFinished(found, number: number, root: root, config: config, held: held, generation: generation)
        }
    }

    private func outsideLookFinished(_ found: String?, number: Int, root: URL, config: VaultConfig,
                                     held: String?, generation: Int) {
        guard number == outsideLookNumber else { return }
        outsideLookStarted = nil
        var again = outsideLookWantedAgain
        outsideLookWantedAgain = false
        let looksLeft = outsideLooksAgainLeft
        outsideLooksAgainLeft = OutsideLook.looksAgain
        // Another folder, other folder names, or a sync: each of them reads the notes itself.
        guard let vault, vault.rootURL == root, vault.config == config, !isSyncing else { return }
        defer { if again { lookForOutsideChanges() } }
        guard let found else {
            // The folder could not be opened. As before: the re-read finds out and says why.
            log("the folder could not be looked at; reloading")
            reloadInBackground()
            return
        }
        switch OutsideLook.answer(found: found, heldAtStart: held, heldNow: vaultSignature, looksAgainLeft: looksLeft) {
        case .keep:
            if generation == stateGeneration { vaultSignature = found }
        case .nothing:
            break
        case .lookAgain:
            // A note was saved here while the look ran (the second reviewer's point on release
            // E): that alone makes the files differ from what was held at its start. Reading
            // every note again for it was once too often, and a second save during that
            // re-read then read them on the main thread. So: once more, against the
            // fingerprint held now — at most `OutsideLook.looksAgain` times in a row, then the
            // notes are read again whatever the reason.
            outsideLooksAgainLeft = looksLeft - 1
            again = true
        case .readAgain:
            log("files changed outside the app; reloading")
            reloadInBackground()
        }
    }

    /// Build 414: the folder's settings and the three small lists (saved searches, tags made
    /// and not used yet, "first" picks) are asked for while they are not on this device, and
    /// read the moment they have arrived. Nothing else did either: the look for changed notes
    /// goes by the notes' dates, and these files are not notes. Four file checks every ten
    /// seconds; nothing is read while nothing arrived.
    private func takeInSmallFilesThatArrived() {
        guard let vault else { return }
        let coming = Set(vault.fetchStateFiles())
        defer { smallFilesComing = coming }
        // Asking is not enough (build 101): only a read that waits brings a file down. Off the
        // main thread, plain URLs only. A new pass at most every 90 seconds (offline, a pass
        // ends at once), and at most three that have not come back — a read may never return.
        let lastPass = smallFilesFetch.started.map { Date().timeIntervalSince($0) } ?? .infinity
        if !coming.isEmpty, lastPass > 90, smallFilesFetch.out < 3 {
            smallFilesFetch.started = Date()
            smallFilesFetch.out += 1
            let urls: [URL] = vault.sharedStateFiles.filter { coming.contains($0.lastPathComponent) }
            Task { [weak self] in
                _ = await AppModel.offMain { () -> Int in CloudFiles.fetch(urls, within: CloudFiles.passLength).count }
                self?.smallFilesFetch.out -= 1
            }
        }
        let arrived = smallFilesComing.subtracting(coming)
        let standInMayEnd = vault.configIsStandIn && !coming.contains("config.json")
        guard !arrived.isEmpty || standInMayEnd else { return }
        if !arrived.isEmpty { log("arrived from iCloud: \(arrived.sorted().joined(separator: ", "))") }
        let wasStandIn = vault.configIsStandIn
        if vault.reloadConfigIfChanged() || (wasStandIn && !vault.configIsStandIn) {
            // Other folder names, perhaps: everything is read again — and a sync that waited
            // for the settings starts from there (`syncWaitsForCloud`).
            objectWillChange.send()
            reload()
        }
        guard !arrived.isEmpty else { return }
        refreshSavedSearches()
        refreshSnippets()   // reads the tags made and not used yet
        firstPicks = vault.firstPicks()
    }
    private var smallFilesComing: Set<String> = []
    private var smallFilesFetch: (started: Date?, out: Int) = (nil, 0)

    private func watchForExternalChanges() {
        externalChangeTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(10))
                self?.checkForExternalChanges()
            }
        }
    }

    private func resolveBookmark(_ data: Data) -> URL? {
        var stale = false
        #if os(macOS)
        let options: URL.BookmarkResolutionOptions = [.withSecurityScope]
        #else
        let options: URL.BookmarkResolutionOptions = []
        #endif
        guard let url = try? URL(resolvingBookmarkData: data, options: options,
                                 relativeTo: nil, bookmarkDataIsStale: &stale) else { return nil }
        // Audit finding 47: a bookmark can only be made while the folder may be read, and one
        // that could not be renewed used to take the old, still working one with it.
        if stale {
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            storeBookmark(for: url, renewing: true)
        }
        return url
    }

    /// **A vault this app already knows about never fails in silence** (build 179).
    ///
    /// Before this, a bookmark that would not resolve — a folder renamed, moved, or not yet
    /// down from iCloud — simply returned, and `ContentView` drew the welcome screen because
    /// `vault` was nil. On his iPhone that read as "you have never set this up", which is
    /// build 100's rule broken in the one place it hurts most: the app looked empty and said
    /// nothing about why.
    private func restoreVault() {
        // Build 319: the notes live in PARAGON's own iCloud folder — found off the main thread.
        if defaults.bool(forKey: ownFolderKey) {
            openOwnFolderAtLaunch()
            return
        }
        guard let data = defaults.data(forKey: bookmarkKey) else {
            // No folder known (a fresh install): look in PARAGON's own folder before welcoming.
            lookInOwnFolder()
            return
        }
        guard let url = resolveBookmark(data) else {
            vaultProblem = "PARAGON could not open \(lastVaultName ?? "your notes folder"). The folder may have been renamed or moved, or iCloud may not have it on this device yet."
            log("vault bookmark did not resolve")
            lookInOwnFolder()
            return
        }
        securityScopedURL = url.startAccessingSecurityScopedResource() ? url : nil
        StartRecord.note(.folderFound)
        do {
            let vault = try Vault(rootURL: url)
            Self.keepNoteWrites(for: vault, deviceID: deviceID)
            try prepareFolder(vault, setUpNow: false)
            self.vault = vault
            cloudWatcher.watch(vault.rootURL)
            watchDevices()
            StartRecord.note(.folderOpened)
            reload()
            StartRecord.note(.notesRead, count: notes.count)
            refreshAlarms()
            followArrival(of: vault)
            afterUpdate { [weak self] in  // build 340 and 425, see `openVault`
                self?.drainOutboxAtFront(awayFor: .infinity)
                self?.applyWidgetTicks()
            }
            scheduleAutoSync()
            planQuietSyncAfterOpening()
            vaultOpenedForOwnFolder()
            // Not during launch (build 261): both walk the whole vault, and iOS stops an app that
            // takes too long to show its first screen. `===`, so a folder changed meanwhile is
            // left alone.
            Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(5))
                guard let self, self.vault === vault else { return }
                self.sayIfARestoreWasCutOff()
                self.backUpDaily()
                self.purgeOldDeleted()
            }
        } catch {
            vaultProblem = "PARAGON could not open \(lastVaultName ?? "your notes folder"): \(error.localizedDescription)"
            log("vault did not open: \(error.localizedDescription)")
        }
    }

    /// The name of the last folder used, for the welcome screen to say out loud.
    var lastVaultName: String? { defaults.string(forKey: lastVaultNameKey) }

    /// Whether there is a folder to go back to.
    var canReopenLastVault: Bool { defaults.data(forKey: lastVaultBookmarkKey) != nil }

    /// The way back into the app (build 179). His words: "a way out back into the app".
    /// Closing a vault, or a bookmark that did not resolve at launch, both land on the welcome
    /// screen; this is the one press that returns to the notes.
    func reopenLastVault() {
        if defaults.bool(forKey: lastVaultOwnKey) {
            vaultProblem = nil
            openOwnFolderAtLaunch()
            return
        }
        guard let data = defaults.data(forKey: lastVaultBookmarkKey) ?? defaults.data(forKey: bookmarkKey) else {
            vaultProblem = "PARAGON has no folder to go back to. Choose one."
            return
        }
        guard let url = resolveBookmark(data) else {
            vaultProblem = "PARAGON still cannot reach \(lastVaultName ?? "that folder"). Choose the folder again."
            return
        }
        vaultProblem = nil
        openVault(at: url)
    }

    private func storeBookmark(for url: URL, renewing: Bool = false) {
        #if os(macOS)
        let data = try? url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil)
        #else
        let data = try? url.bookmarkData(options: [.minimalBookmark], includingResourceValuesForKeys: nil, relativeTo: nil)
        #endif
        if data == nil, renewing {
            log("the notes folder's bookmark could not be renewed; the old one is kept")
            return
        }
        defaults.set(data, forKey: bookmarkKey)
        // Kept past a close, so the welcome screen can offer the way back.
        if data != nil { defaults.set(data, forKey: lastVaultBookmarkKey) }
        defaults.set(url.lastPathComponent, forKey: lastVaultNameKey)
        defaults.removeObject(forKey: ownFolderKey)
        defaults.removeObject(forKey: lastVaultOwnKey)
    }

    // MARK: PARAGON's own iCloud folder (build 319) — what OwnFolder.swift needs from in here

    /// Everything the pages about PARAGON's own folder show. The work is in OwnFolder.swift.
    @Published var ownFolder = OwnFolderState()
    /// True while this device's notes are in PARAGON's own iCloud folder: no bookmark then.
    let ownFolderKey = "vaultInOwnFolder"
    let lastVaultOwnKey = "lastVaultInOwnFolder"
    /// The folder the notes were in before a move, kept so the old folder can be looked at for
    /// later changes and gone back to. Never the open vault's bookmark.
    let previousVaultBookmarkKey = "previousVaultBookmark"
    let previousVaultNameKey = "previousVaultName"
    var ownFolderCache: URL?
    var ownFolderWatch: Task<Void, Never>?
    var ownFolderLookTask: Task<Void, Never>?
    /// Build 411: writes this device's build line, trying again while its file is still in iCloud.
    var noteDeviceTask: Task<Void, Never>?
    var settingsStore: UserDefaults { defaults }

    private func storeOwnFolderChoice() {
        defaults.set(true, forKey: ownFolderKey)
        defaults.set(true, forKey: lastVaultOwnKey)
        defaults.set("PARAGON", forKey: lastVaultNameKey)
        defaults.removeObject(forKey: bookmarkKey)
    }

    /// The open vault's bookmark becomes "the folder before the move". Called just before the
    /// app switches to another folder because of a move.
    func rememberVaultAsPrevious() {
        guard let vault, let data = defaults.data(forKey: bookmarkKey) else { return }
        defaults.set(data, forKey: previousVaultBookmarkKey)
        defaults.set(vault.rootURL.lastPathComponent, forKey: previousVaultNameKey)
    }

    /// The folder before the move, or nil when it cannot be reached. The caller starts and
    /// stops the access. Not `resolveBookmark`: that one re-stores a stale bookmark as the vault's.
    func previousVaultFolder() -> URL? {
        guard let data = defaults.data(forKey: previousVaultBookmarkKey) else { return nil }
        var stale = false
        #if os(macOS)
        let options: URL.BookmarkResolutionOptions = [.withSecurityScope]
        #else
        let options: URL.BookmarkResolutionOptions = []
        #endif
        return try? URL(resolvingBookmarkData: data, options: options, relativeTo: nil, bookmarkDataIsStale: &stale)
    }

    /// A move holds everything a sync holds: no sync, no restore, no other folder meanwhile.
    func holdForMove(_ on: Bool) {
        isSyncing = on
        if !on { planWhatWaitedWhileHeld() }   // build 425
    }

    /// Where the backup before a move goes: the folder he chose for the second copy, else this
    /// device's own storage.
    func backupPlaceForMove() -> (place: URL, chosen: URL?)? {
        let chosen = chosenBackupPlace()
        guard let place = chosen ?? deviceBackupPlace else { return nil }
        return (place, chosen)
    }

    nonisolated static func away<T: Sendable>(_ work: @escaping @Sendable () -> T) async -> T {
        await offMain(work)
    }

    func reload() {
        guard let vault else {
            notes = []
            return
        }
        // What was still coming before this read, so a capture kept for it can be filed the
        // moment any reload sees it arrive (build 261's review: the 10 s poll or the iCloud
        // watcher often re-reads before the background pass finishes).
        let waitingBefore = notesWaitingForCloud
        do {
            // **Never waits for iCloud** (build 261). This runs on the main thread, the first
            // time inside `init` before the first frame, and a launch that waited for iCloud
            // here is what iOS stopped. What is not on this device is named in
            // `notesWaitingForCloud` and fetched by `fetchCloudFiles` on a thread of its own.
            //
            // **Only the notes whose date changed are opened** (review round 2): the ones this
            // app already holds at the file's own date are handed back as they are.
            notes = try vault.allNotes(cloudFetches: 0, reusing: notes)
            unreadableNotes = vault.skippedFiles
            notesWaitingForCloud = vault.notesWaitingForCloud
            notesBeingUpdated = vault.notesBeingUpdated
            // Build 326: the Safety lines are looked at again at most every five minutes.
            // Build 412: at once when another device's build line has arrived or changed.
            watchDevicesIfNotYet()
            if Date().timeIntervalSince(lastSafetyLook) > 300 || vault.devicesSignature() != devicesSeen { refreshSafety() }
            lookForParkedVersions(in: vault.notesReadAfresh)
            if waitingBefore.contains(where: { !notesWaitingForCloud.contains($0) }) {
                // `afterUpdate`: a reload can run inside a view update. `drainOutbox` returns at
                // once when the outbox is empty, and its own reload sees nothing newly arrived,
                // so this cannot repeat itself.
                afterUpdate { [weak self] in self?.drainOutbox() }
            }
            if !unreadableNotes.isEmpty { log("skipped unreadable files: \(unreadableNotes)") }
            if !notesWaitingForCloud.isEmpty { log("waiting for iCloud: \(notesWaitingForCloud.count) notes") }
            if syncWaitsForCloud, SyncWait.step(waiting: notesWaitingForCloud.count,
                                                updating: notesBeingUpdated.count) == .start {
                // `afterUpdate`: a reload can run inside a view update (build 283).
                syncWaitsForCloud = false
                log("sync starts: the vault is all here")
                afterUpdate { [weak self] in Task { await self?.syncNow(quietly: true) } }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        // From the dates the notes were read with, not a second look at the files: see
        // `signature(of:notes:fromFiles:)`.
        vaultSignature = Self.signature(of: vault, notes: notes, fromFiles: false)
        refreshDeleted()
        refreshSnippetsIfChanged()
        refreshWorkNotesIfChanged()
        refreshSavedSearches()
        // Soon, not now (build 271): `notes` was set above, which has already asked for this,
        // and `notesWaitingForCloud` was set after it. By the time the wait is over both are in
        // place, and a burst of reloads is one write.
        writeWidgetSnapshotSoon()
        // After everything above, so a background re-read that started before this one knows
        // its answer is the older of the two.
        reloadsDone &+= 1
    }

    // MARK: Re-reading in the background (review round 2, hardening-17)

    /// Counts every change this app makes to what a re-read fills in: the notes, the work notes,
    /// Deleted, snippets, templates, tags and saved searches. **A background re-read hands its
    /// list over only when this has not moved since it started** — otherwise something here is
    /// newer than what it read, and an older list must never replace it.
    private var stateGeneration = 0
    /// How many times `reload()` has run, so a background re-read overtaken by one stands down.
    private var reloadsDone = 0
    /// One background re-read at a time, numbered like the iCloud pass: one that has not come
    /// back after a minute is taken as stuck, a new one may start, and the old answer is ignored.
    private var backgroundReadStarted: Date?
    private var backgroundReadNumber = 0
    private var backgroundReadWantedAgain = false

    /// Everything `reload()` reads, read on another thread.
    private struct VaultReading: Sendable {
        var notes: [Note]
        var unreadable: [String]
        var waiting: [String]
        var updating: [String]
        var readAfresh: [String]
        var signature: String
        var deleted: [DeletedNote]
        var snippets: [Snippet]
        var templates: [TemplateFile]
        var knownTags: [String]
        var standardPlaceholders: [String]
        var reasonPlaceholders: [String]
        var workNotes: [Note]
        var savedSearches: [SavedSearch]
    }

    /// The whole re-read, on a `Vault` of its own made from the plain URL: a `Vault` is a class
    /// the main thread changes, so the one the app holds never leaves it.
    nonisolated private static func readVault(at root: URL, config: VaultConfig, reusing known: [Note]) -> VaultReading? {
        guard let own = try? Vault(rootURL: root, config: config) else { return nil }
        // The folders' dates first: a note added while the notes are being read then makes the
        // next check differ, and it is read then.
        let folders = signatureOfFolders(in: own)
        guard let notes = try? own.allNotes(cloudFetches: 0, reusing: known) else { return nil }
        let templates = own.templates()
        return VaultReading(
            notes: notes, unreadable: own.skippedFiles, waiting: own.notesWaitingForCloud,
            updating: own.notesBeingUpdated, readAfresh: own.notesReadAfresh,
            signature: (folders + notes.map { "\($0.relativePath)@\($0.modifiedAt?.timeIntervalSince1970 ?? 0)" })
                .joined(separator: "|"),
            deleted: own.deletedNotes(), snippets: own.snippets(), templates: templates,
            knownTags: own.knownTags(),
            standardPlaceholders: own.areaStandardPlaceholders(among: templates),
            reasonPlaceholders: own.goalReasonPlaceholders(among: templates),
            workNotes: own.workNotes(), savedSearches: own.savedSearches())
    }

    /// Re-reads the vault without stopping the app: the reading happens on another thread and
    /// the finished lists are handed to the screen. For changes that came from outside — the
    /// 10 s check, iCloud's own notice — where nobody is waiting on the answer. Everything the
    /// app does itself still calls `reload()`, which has its answer before the next line.
    func reloadInBackground() {
        guard let vault else { return }
        let now = Date()
        if let started = backgroundReadStarted, now.timeIntervalSince(started) < 60 {
            backgroundReadWantedAgain = true
            return
        }
        if backgroundReadStarted != nil { log("a background re-read has not come back; starting another") }
        backgroundReadNumber += 1
        backgroundReadStarted = now
        backgroundReadWantedAgain = false
        let number: Int = backgroundReadNumber
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        let known: [Note] = notes
        let generation: Int = stateGeneration
        let reloads: Int = reloadsDone
        Task { [weak self] in
            let reading: VaultReading? = await AppModel.offMain { () -> VaultReading? in
                AppModel.readVault(at: root, config: config, reusing: known)
            }
            self?.backgroundReadFinished(reading, number: number, root: root, generation: generation, reloads: reloads)
        }
    }

    private func backgroundReadFinished(_ reading: VaultReading?, number: Int, root: URL, generation: Int, reloads: Int) {
        // One given up as stuck, coming back after all: a newer one has its say.
        guard number == backgroundReadNumber else { return }
        backgroundReadStarted = nil
        let again = backgroundReadWantedAgain
        backgroundReadWantedAgain = false
        // Another folder was opened meanwhile, or a sync has started: its own reload follows.
        guard let vault, vault.rootURL == root, !isSyncing else { return }
        // A `reload()` ran while this was reading: the screen already has something newer.
        guard reloads == reloadsDone else {
            if again { reloadInBackground() }
            return
        }
        guard let reading, generation == stateGeneration else {
            // Something was changed here while the reading went on (a task ticked, a note saved),
            // so this list is older than the screen in that one place. It is thrown away and the
            // vault read again now — only the files that changed are opened.
            log("background re-read set aside; reading again")
            reload()
            return
        }
        let waitingBefore = notesWaitingForCloud
        // Nothing different: the lists are left alone, so nothing on screen is drawn again.
        if reading.notes != notes { notes = reading.notes }
        if reading.unreadable != unreadableNotes { unreadableNotes = reading.unreadable }
        if reading.waiting != notesWaitingForCloud { notesWaitingForCloud = reading.waiting }
        if reading.updating != notesBeingUpdated { notesBeingUpdated = reading.updating }
        if reading.deleted != deletedNotes { deletedNotes = reading.deleted }
        if reading.snippets != snippets { snippets = reading.snippets }
        if reading.templates != templates { templates = reading.templates }
        if reading.knownTags != knownTags { knownTags = reading.knownTags }
        standardPlaceholders = reading.standardPlaceholders
        reasonPlaceholders = reading.reasonPlaceholders
        if reading.workNotes != workNotes { workNotes = reading.workNotes }
        if reading.savedSearches != savedSearches { savedSearches = reading.savedSearches }
        vaultSignature = reading.signature
        afterReading(waitingBefore: waitingBefore)
        lookForParkedVersions(in: reading.readAfresh)
        writeWidgetSnapshotSoon()
        if again { reloadInBackground() }
    }

    // MARK: Versions iCloud has parked (review round 2, hardening-09)

    private var parkedToAsk: Set<String> = []
    private var parkedTries: [String: Int] = [:]
    private var parkedLookRunning = false
    private var lastParkedSweep: Date?

    /// Every ten minutes, all notes are asked about, not only the changed ones: when this
    /// device's version is the one iCloud kept, the other is parked without this file's date
    /// moving, and no re-read would ever name it.
    private func lookForParkedVersionsNowAndThen() {
        let now = Date()
        if let last = lastParkedSweep, now.timeIntervalSince(last) < 600 {
            if !parkedToAsk.isEmpty { lookForParkedVersions(in: []) }
            return
        }
        lastParkedSweep = now
        // Audit finding 47: the work notes, templates, settings and small lists too.
        lookForParkedVersions(in: notes.map(\.relativePath) + (vault?.pathsBesidesNotes() ?? []))
    }

    /// Asks iCloud, on another thread, whether it holds a second version of these notes. Each one
    /// found is written beside its note as "(conflict …)", he is told, and only then is it
    /// taken off iCloud's list. Called after every re-read with the notes that were opened.
    private func lookForParkedVersions(in paths: [String]) {
        guard let vault else { return }
        parkedToAsk.formUnion(paths)
        guard !parkedLookRunning, !parkedToAsk.isEmpty else { return }
        parkedLookRunning = true
        if paths.count == notes.count { lastParkedSweep = Date() }
        let asking: [String] = Array(parkedToAsk)
        parkedToAsk = []
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        Task { [weak self] in
            let found: ParkedVersionsFound = await AppModel.offMain { () -> ParkedVersionsFound in
                guard let own = try? Vault(rootURL: root, config: config) else { return ParkedVersionsFound() }
                return own.settleParkedVersions(of: asking)
            }
            self?.parkedVersionsLooked(found, root: root)
        }
    }

    private func parkedVersionsLooked(_ found: ParkedVersionsFound, root: URL) {
        parkedLookRunning = false
        guard let vault, vault.rootURL == root else {
            parkedToAsk = []
            parkedTries = [:]
            return
        }
        // A version that could not be read yet is asked for again on the next checks, a few
        // times; the ten-minute look at every note finds it after that.
        for path in found.notYet {
            parkedTries[path, default: 0] += 1
            if parkedTries[path, default: 0] <= 5 { parkedToAsk.insert(path) }
        }
        // Build 426: the other device's list of its writes is not here yet; asked again on the
        // next checks (`NoteWriteLog.longestWait` ends the wait, and a copy is made then).
        parkedToAsk.formUnion(found.waiting)
        if !found.listsJoined.isEmpty {
            log("iCloud had parked a version of \(found.listsJoined.joined(separator: ", ")); put together")
            refreshSavedSearches()
            refreshSnippets()   // reads the tags made and not used yet
            firstPicks = vault.firstPicks()
        }
        // A work note is not named while Work is hidden, here or in the log.
        let hidden = workRevealed ? nil : vault.config.workFolder
        for one in found.joined {
            parkedTries[one.note] = nil
            log(hidden.map { one.note.hasPrefix($0 + "/") } == true ? "two versions of a note put together" : "two versions of \(one.note) put together")
        }
        if let said = found.joinedMessage(hiding: hidden) { flash(said, seconds: 6) }
        guard let message = found.message(hiding: hidden) else {
            if !found.joined.isEmpty, !isSyncing { reload() }
            return
        }
        for kept in found.kept {
            parkedTries[kept.note] = nil
            if let hidden, kept.note.hasPrefix(hidden + "/") {
                log("iCloud had parked a version of a note; kept beside it")
            } else {
                log("iCloud had parked a version of \(kept.note); kept as \(kept.copy)")
            }
        }
        // The copies are new notes: shown now, unless a sync is running, whose own re-read follows.
        if !isSyncing { reload() }
        // Said the way the editor says its own conflict; added to a message already up, never
        // put in its place.
        errorMessage = errorMessage.map { "\($0)\n\n\(message)" } ?? message
    }

    /// What follows a re-read that brought notes in: a capture kept for a note that has now
    /// arrived is filed, and a sync that was waiting for the whole vault starts.
    private func afterReading(waitingBefore: [String]) {
        if waitingBefore.contains(where: { !notesWaitingForCloud.contains($0) }) {
            afterUpdate { [weak self] in self?.drainOutbox() }
        }
        if syncWaitsForCloud, SyncWait.step(waiting: notesWaitingForCloud.count,
                                            updating: notesBeingUpdated.count) == .start {
            syncWaitsForCloud = false
            log("sync starts: the vault is all here")
            afterUpdate { [weak self] in Task { await self?.syncNow(quietly: true) } }
        }
    }

    // MARK: The iPhone widget (build 174)

    /// Where the app and the widget meet. **Only the App Group container** — the vault itself
    /// is a security-scoped bookmark only this app can resolve, so there is no falling back to
    /// Application Support here the way `outboxURL` does: a widget that cannot see the shared
    /// container has nothing to read, and saying so is better than writing a file nobody reads.
    /// The App Group the widget's file lives in. **Two names, on purpose** (build 178).
    ///
    /// The iPhone uses the group that has existed since the share extension,
    /// `group.com.schabbauer.amspara`. A sandboxed Mac app cannot join a group spelled that
    /// way: on the Mac the name must begin with the Team ID, and the Mac App Store refuses a
    /// group without it — which is why the Mac carried no App Group at all until this build.
    /// It is the same group in Apple's portal, spelled the way each platform requires.
    ///
    /// On the Mac the capture outbox is in this same prefixed folder (audit finding 18).
    static var widgetGroupID: String {
        // Written out with `return`: an implicit return around an `#if` is the kind of thing
        // there is no compiler here to settle.
        #if os(macOS)
        return AppGroup.name(onMac: true)
        #else
        return appGroupID
        #endif
    }

    static var widgetContainerURL: URL? {
        #if DEBUG
        // Build 307: a test run never writes into the widget's shared folder.
        // Build 317: except on a simulator when asked (`PARAGON_WIDGET_TEST=1`), so the
        // widgets can be looked at with the test notes. A simulator has its own shared
        // folder; his real widgets are on another device and cannot be reached from it.
        if TestVault.isWanted {
            #if targetEnvironment(simulator)
            if ProcessInfo.processInfo.environment["PARAGON_WIDGET_TEST"] == "1" {
                return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: widgetGroupID)
            }
            #endif
            return nil
        }
        #endif
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: widgetGroupID)
    }

    /// The summary most recently written for the widgets, so a change that does not alter what
    /// they draw does not write a file and redraw them (build 271). Nil until the first write
    /// of this vault, and again after the vault is changed or closed.
    private var lastWidgetSnapshot: WidgetSnapshot?

    /// The wait that is running before the next write, if any. See `writeWidgetSnapshotSoon`.
    private var widgetWriteTask: Task<Void, Never>?

    /// Writes what the widget draws, then asks the system to redraw it.
    ///
    /// **Who calls it (build 271).** The `notes` observer calls `writeWidgetSnapshotSoon()`,
    /// which ends here, so every change to the notes that alters what the widgets draw reaches
    /// them: a task ticked, a due date changed, a task added that is due today or is a next
    /// action, an Inbox line coming or going, a sync, a file arriving from iCloud. **On the Mac
    /// a plan block is in the summary since build 273** (the **Today's plan** widget draws it),
    /// so adding, moving or removing one writes too — and so does a change to today's calendar
    /// events, through `eventsByDay`'s observer. The iPhone leaves both out (`hasPlanWidget`),
    /// so there they write nothing. The review rhythm in Settings changes
    /// `dueForReview` but touches no note, so the count widget follows at the next change to a
    /// note. Before build 271 only
    /// `reload()` called this, and `save` and `saveText` never reload — they put the saved note
    /// into `notes` — so a tick reached the widgets only at the next sync or the next start of
    /// the app. The manual said "when you tick a task" for a long time and it was not true.
    /// Also called by the 10 s poll after midnight, and by **Write it again now** in Settings.
    ///
    /// **It writes only when something the widgets draw has changed** (`sameContent`, which
    /// ignores the time of the write), or when `force` is true. The editor saves every 600 ms
    /// while he types, and a file and a redraw of every widget for each of those would be wasted
    /// work. A consequence worth knowing: the widgets' foot line, `written 09:41`, is the time
    /// of the last change, not of the last look.
    ///
    /// **Not with no vault open (build 179).** Closing a vault sets `notes = []`, and an empty
    /// index would be written as "nothing due, nothing waiting" — the picture of a vault with
    /// nothing in it, drawn for one that is simply not open.
    ///
    /// **It never throws outwards**: a widget that could not be updated must not stop the app
    /// from opening, and the widget itself already says when what it holds is out of date.
    func writeWidgetSnapshot(force: Bool = false) {
        guard vault != nil else { return }
        guard let container = Self.widgetContainerURL else { return }
        // Not while notes are still coming from iCloud (build 261): the app no longer waits for
        // them at launch, and a widget showing an Inbox of 0 or a day with nothing due would be
        // a read failure drawn as an absence (build 100). The widget keeps the last complete
        // snapshot, and its foot line says when that was written.
        guard notesTheWidgetsWaitFor.isEmpty else { return }
        // The same expression `ReviewReport` uses, so the widget's number and the review's
        // number are the same number.
        let inbox = index.notes(kind: .inbox).first?.awaitingTasks().count ?? 0
        var snapshot = index.widgetSnapshot(inboxCount: inbox,
                                            dueForReview: dueForReview().count,
                                            events: widgetEvents())
        // No widget on this device draws the plan: leave it out of the file (see `hasPlanWidget`).
        if !Self.hasPlanWidget { snapshot.plan = nil }
        guard force || !snapshot.sameContent(as: lastWidgetSnapshot) else { return }
        do {
            try snapshot.write(toContainer: container)
            // Only after the file is really there: a failed write must not make the next,
            // identical snapshot look like one that is already on disk.
            lastWidgetSnapshot = snapshot
            Self.reloadWidgets()
        } catch {
            log("widget snapshot not written: \(error.localizedDescription)")
        }
    }

    /// The notes still coming from iCloud that the widgets' list could hold. Build 425: archived
    /// ones never show on a widget, so one that does not arrive no longer stops them.
    var notesTheWidgetsWaitFor: [String] {
        notesWaitingForCloud.filter { vault?.kind(forRelativePath: $0) != .archive }
    }

    /// Build 425: ticks made on a widget are in their notes, and a whole new list cannot be
    /// written while notes still come from iCloud. The list that is there loses those lines, or
    /// the widget would draw them open again. Its day and its time stay as they were.
    func takeOffWidgets(_ ticks: [WidgetTick]) {
        // Drawn again in any case: a tick that could not be made must not stay drawn as ticked.
        guard !ticks.isEmpty, let container = Self.widgetContainerURL,
              let old = WidgetSnapshot.read(fromContainer: container) else { return Self.reloadWidgets() }
        let new = old.settled(ticks)
        guard new != old else { return Self.reloadWidgets() }
        do {
            try new.write(toContainer: container)
            // What is on disk is no whole list any more: the next one is always written.
            lastWidgetSnapshot = nil
        } catch {
            log("widget snapshot not written: \(error.localizedDescription)")
        }
        Self.reloadWidgets()
    }

    /// Today's timed calendar events for the **Today's plan** widget (build 273), or nil when the
    /// calendar is not shown. **Nil is never "no events"** (build 100): it is no access or the
    /// switch in Settings off, and the widget then says **Calendar not shown** in the lane
    /// rather than drawing it empty.
    ///
    /// **It never asks for Calendar access.** A write for a widget happens in the background,
    /// and a question must not come up out of nowhere. When access is already granted and today
    /// has not been loaded (the Inbox is the first screen on the Mac, so nothing has asked for
    /// today's events yet), it **reads them here and now**: the read is the same synchronous
    /// call `loadEvents(for:)` makes, so the first summary after a start, and the first one
    /// after midnight, already holds today's events. The widget is never told "Calendar not
    /// shown" for a few seconds while a load runs (review of build 273). The change to
    /// `eventsByDay` asks for one more write, which `sameContent` then finds has nothing new.
    ///
    /// **Only where the widget is** (`hasPlanWidget`): on the iPhone nothing is loaded for it, so
    /// no event title is written into the iPhone's file and no redraw is asked for (review of
    /// build 273).
    private func widgetEvents() -> [WidgetSnapshot.Span]? {
        guard Self.hasPlanWidget, calendarAccessGranted == true, showsCalendarEvents else { return nil }
        let today = DateOnly.today()
        if eventsByDay[today] == nil {
            eventsByDay[today] = calendarStore.events(on: today, calendarIDs: shownCalendarIDs)
        }
        return timedEventSpans(on: today)
    }

    /// Whether this device has the **Today's plan** widget (build 273): the Mac does, the iPhone
    /// does not (his answer, 21 October: "Mac only"). It decides whether the plan blocks and the
    /// calendar events are put into the file at all, so nothing reads them on a device with no
    /// widget that draws them, and a change to a block or an event does not write a file and
    /// redraw the iPhone's two widgets for nothing (review of build 273). **When the widget
    /// comes to the iPhone, this is the one place to change**, with `ParagonWidgetBundle`.
    ///
    /// **Build 317: the iPhone has it too**, so this is true everywhere. Kept as the one name
    /// the plan's part of the file hangs on.
    private static let hasPlanWidget = true

    /// Asks for a write in two seconds, and asks again, from the start, each time it is called
    /// (build 271). A save every 600 ms while he types is therefore one write, two seconds
    /// after the last key — and only if the widgets would draw something different.
    ///
    /// Called from the `notes` observer and from `reload()`. **Not from `init`'s own body**:
    /// the observer runs because `reload()` is a method, the same rule as `focus` (build 256).
    private func writeWidgetSnapshotSoon() {
        widgetWriteTask?.cancel()
        widgetWriteTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled, let self else { return }
            self.widgetWriteTask = nil
            self.writeWidgetSnapshot()
            // Build 421: the share sheet's project list follows the notes at the same moment.
            self.noteShareProjects()
        }
    }

    /// Writes at once if a write is waiting, so the widgets are right the moment PARAGON stops
    /// being the app in front: he ticks a task and clicks the desktop to look at the widget, or
    /// goes to the iPhone's Home Screen, which may stop the app before two seconds are up.
    /// Called from `ContentView` when the scene goes inactive or into the background. Nothing
    /// is written when no change is waiting.
    func flushWidgetSnapshot() {
        guard let pending = widgetWriteTask else { return }
        pending.cancel()
        widgetWriteTask = nil
        writeWidgetSnapshot()
        noteShareProjects()
    }

    /// Drops what is known about the last write, and any write that is waiting. Used when the
    /// vault is opened or closed, so the next write is a whole one.
    private func forgetWidgetSnapshot() {
        widgetWriteTask?.cancel()
        widgetWriteTask = nil
        lastWidgetSnapshot = nil
    }

    /// Whether the folder the app and the widget share can be reached from here (build 177).
    ///
    /// **The app has to be able to answer this, because a widget that is not running cannot.**
    /// His widget came up blank and the only advice anyone could give was "open the app once",
    /// which mends nothing when the App Group is the thing that is missing.
    var widgetFolderFound: Bool { Self.widgetContainerURL != nil }

    /// The snapshot as it is on disk now, read back exactly the way the widget reads it — so
    /// Settings and the widget cannot give two different answers.
    func widgetSnapshotOnDisk() -> WidgetSnapshot? {
        guard let container = Self.widgetContainerURL else { return nil }
        return WidgetSnapshot.read(fromContainer: container)
    }

    /// Asks the system to redraw the widgets. **Behind `canImport`**, because WidgetKit is not
    /// on every platform this app builds for and an `#if os(iOS)` would be a claim about the
    /// wrong thing.
    static func reloadWidgets() {
#if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
#endif
    }

    // MARK: Editing

    /// Saves a change made from the app (a task ticked, a status set). Returns false when the
    /// file changed on disk meanwhile: the notes are reloaded and the change has to be redone.
    @discardableResult
    func save(_ note: Note) -> Bool {
        guard let vault else { return false }
        do {
            let before = self.note(at: note.relativePath)
            // Build 421 (second review): a project's hidden id is written with the first change
            // the app itself makes to it (a tick, a status, a new task), not only at a rename.
            // Until it is written, a device still on build 420 can change what it works out to.
            // Only into a project that has no `id:` line at all, and never into a conflict copy
            // (review of the fix round): changing an id that is written stays with rename.
            let writesID = !note.isConflictCopy && note.frontmatter[ProjectID.key] == nil
            let saved = try vault.save(writesID ? note.withProjectIDWritten(taking: index.idToWrite(for: note)) : note)
            if let i = notes.firstIndex(where: { $0.relativePath == note.relativePath }) {
                notes[i] = saved
            } else if let i = workNotes.firstIndex(where: { $0.relativePath == note.relativePath }) {
                workNotes[i] = saved
            } else {
                reload()
            }
            vaultSignature = Self.signature(of: vault, notes: notes, fromFiles: false)
            if let before { rememberRemovedHere(before: before, after: saved) }
            return true
        } catch VaultError.modifiedOnDisk {
            log("save refused, changed on disk: \(note.relativePath)")
            reload()
            errorMessage = "\"\(note.displayTitle)\" was changed outside the app, so it was reloaded. Please make your change again."
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Build 414: for a note that left the list while he typed, the copy his typing is kept
    /// in — by the note's path — so more typing goes into that one copy.
    /// With the words last written into it: a copy that anyone changed since (he himself, in
    /// its own editor; another device) is left alone and a new copy is made. An entry goes
    /// when the note is back in the list, and all of them with the vault.
    private var typingCopies: [String: (copy: String, text: String)] = [:]

    /// What became of a save from the editor.
    enum EditorSave {
        /// The note holds exactly what the editor handed in (or already did).
        case saved
        /// The note holds something else now — both changes put together, or the other
        /// device's version — and the editor has to show that.
        case replaced
        /// Nothing was written; the editor keeps its text.
        case failed
    }

    /// Saves the editor's text.
    ///
    /// `base` is the note's text the editor's text was made from (premium review, hardening-03).
    /// The 10-second look for outside changes reloads the notes while he is still typing, so
    /// the copy in `notes` can be the other device's newer one — and writing the editor's text
    /// over *that* passed the date check and silently lost the other device's change. With a
    /// base, a note that no longer holds it is never overwritten: changes to different lines
    /// are put together (`TextMerge`), and when they meet, the editor's version is kept as a
    /// conflict copy next to the note and the note keeps the other version, so nothing is lost.
    @discardableResult
    func saveText(_ text: String, forNoteAt path: String, startedFrom base: String? = nil) -> EditorSave {
        guard let vault else { return .failed }
        guard var note = note(at: path) else {
            // The open note left the list while he typed — iCloud took its contents off this
            // device (build 261). Returning in silence would throw the typing away, so it is
            // kept beside the note as a copy and he is told.
            guard let kind = vault.kind(forRelativePath: path) else {
                errorMessage = "This note is no longer in your notes folder, and what you typed could not be saved. Copy it before you leave this page."
                return .failed
            }
            let orphan = Note(relativePath: path, kind: kind, text: text, modifiedAt: nil)
            let stillThere = CloudFiles.exists(vault.url(for: path))
            // He types on: the same copy takes it, without another copy, re-read or message.
            if let kept = typingCopies[path], var copy = try? vault.loadNote(relativePath: kept.copy),
               copy.text == kept.text {
                guard copy.text != text else { return .replaced }
                copy.text = text
                if (try? vault.save(copy, force: true)) != nil {
                    typingCopies[path] = (kept.copy, text)
                    return .replaced
                }
            }
            do {
                let copy = try vault.saveConflictCopy(of: orphan)
                typingCopies[path] = (copy.relativePath, text)
                reload()
                errorMessage = stillThere
                    ? "\"\(orphan.displayTitle)\" is being fetched from iCloud again. What you typed is kept as \"\(copy.displayTitle)\" next to it."
                    : "\"\(orphan.displayTitle)\" is no longer in your notes folder (it may have been removed or renamed on another device). What you typed is kept as \"\(copy.displayTitle)\"."
                // Build 414: the typing is safe in the copy, so the editor counts as saved.
                // `.failed` here made it try again at every key and say the same thing again.
                return .replaced
            } catch {
                // Build 414: said, not swallowed. The editor keeps its text and stays unsaved
                // (`.failed`), so the next key or leaving the note tries again.
                log("typing not kept: \(error.localizedDescription)")
                errorMessage = "What you typed in \"\(orphan.displayTitle)\" could NOT be saved (\(error.localizedDescription)). Keep this note open and copy your text; the next key tries again."
                return .failed
            }
        }
        // The note is in the list (again): a copy made while it was away is finished.
        typingCopies[path] = nil
        guard note.text != text else { return .saved }
        // Build 332: the task lines his typing took out — what the editor started from against
        // what it holds now, so a line the OTHER device removed is never counted as his.
        var typedFrom = note
        if let base { typedFrom.text = base }
        var typed = note
        typed.text = text
        if let base, note.text != base {
            // The note was reloaded under the editor: it holds the other side's change.
            let result = settle(typed: text, startedFrom: base, other: note, in: vault)
            if result != .failed { rememberRemovedHere(before: typedFrom, after: typed, byTyping: true) }
            return result
        }
        note.text = text
        note.modifiedAt = note.modifiedAt ?? Date()
        do {
            keep(try vault.save(note))
            // From the dates the notes were read with, not from the files (review round 3, as in
            // `reload()`): asking the files here signed off another note's outside change unseen.
            vaultSignature = Self.signature(of: vault, notes: notes, fromFiles: false)
            rememberRemovedHere(before: typedFrom, after: typed, byTyping: true)
            return .saved
        } catch VaultError.modifiedOnDisk {
            // Audit 24c: the file is gone (renamed or removed elsewhere, not read again yet). Once
            // the list knows, the branch above keeps his typing as a copy and says why.
            let place = note.relativePath
            if !CloudFiles.exists(vault.url(for: place)) {
                reload()
                if self.note(at: path)?.relativePath != place { return saveText(text, forNoteAt: path, startedFrom: base) }
            }
            // The file is newer than the copy in `notes` (the reload has not happened yet).
            if let base, let onDisk = try? vault.loadNote(relativePath: path) {
                let result = settle(typed: text, startedFrom: base, other: onDisk, in: vault)
                if result != .failed { rememberRemovedHere(before: typedFrom, after: typed, byTyping: true) }
                return result
            }
            return keepAsConflictCopy(note, other: nil, in: vault)
        } catch {
            errorMessage = error.localizedDescription
            return .failed
        }
    }

    /// The editor's text and a note that changed under it: together when the changes are on
    /// different lines, otherwise the typing as a copy beside the note.
    private func settle(typed text: String, startedFrom base: String, other: Note, in vault: Vault) -> EditorSave {
        var mine = other
        mine.text = text
        // Build 421: `Material.threeWay` is the same merge, and one case more: both sides added
        // lines to the project's Material (a hand-over came in while he was typing).
        guard case .merged(let merged) = Material.threeWay(base: base, mine: text, theirs: other.text) else {
            return keepAsConflictCopy(mine, other: other, in: vault)
        }
        var note = other
        if merged != other.text {
            note.text = merged
            note.modifiedAt = note.modifiedAt ?? Date()
            do {
                note = try vault.save(note)
            } catch VaultError.modifiedOnDisk {
                // It changed once more in this very moment. Not a second try: the copy is safe.
                return keepAsConflictCopy(mine, other: try? vault.loadNote(relativePath: other.relativePath), in: vault)
            } catch {
                errorMessage = error.localizedDescription
                return .failed
            }
        }
        log("editor save put together with an outside change: \(note.relativePath)")
        keep(note)
        vaultSignature = Self.signature(of: vault, notes: notes, fromFiles: false)
        return merged == text ? .saved : .replaced
    }

    /// Writes the editor's version next to the note as "(conflict …)" and shows the other one.
    private func keepAsConflictCopy(_ mine: Note, other: Note?, in vault: Vault) -> EditorSave {
        do {
            let copy = try vault.saveConflictCopy(of: mine)
            log("conflict copy written: \(copy.relativePath)")
            // The other version goes into the list here and now, so the editor shows it before
            // another key is pressed; the reload then brings the copy into the lists.
            if let other { keep(other, orReload: false) }
            reload()
            errorMessage = "\"\(mine.displayTitle)\" was changed outside the app while you were editing it. Your version is saved as \"\(copy.displayTitle)\" next to it; the note now shows the other version."
            return .replaced
        } catch {
            errorMessage = error.localizedDescription
            return .failed
        }
    }

    // MARK: Removed here (build 332)

    /// Build 332: the ids of tasks a change made on this device took away since the last
    /// sync (`RemovedHere`). The next sync is handed them and deletes their reminders at
    /// once; everything that goes any other way still waits two minutes (build 331). Kept
    /// in the device's settings, so closing the app before the sync does not lose them.
    /// Each is remembered for a week at most (`RemovedHere.lasts`), and only for the folder it
    /// was removed in.
    var removedHere: Set<String> { Set(RemovedHere.current(removedHereDates).keys) }
    private var removedHereDates: [String: Date] = {
        // Until build 417 only the ids were kept: those count from now.
        let old = Set(UserDefaults.standard.stringArray(forKey: AppModel.removedHereKey) ?? [])
        let dates = UserDefaults.standard.dictionary(forKey: AppModel.removedHereDatesKey) as? [String: Date] ?? [:]
        return RemovedHere.dated(old, from: dates)
    }()
    static let removedHereKey = "sync.removedHere"
    static let removedHereDatesKey = "sync.removedHere.dates"
    static let removedHereFolderKey = "sync.removedHere.folder"

    /// A task removed in one folder says nothing about the same mark in another.
    private func forgetRemovedHere(ifOtherFolderThan root: URL) {
        let path = root.standardizedFileURL.path
        if let last = UserDefaults.standard.string(forKey: Self.removedHereFolderKey), last != path {
            setRemovedHere([])
            removalSyncDue = nil
        }
        UserDefaults.standard.set(path, forKey: Self.removedHereFolderKey)
    }

    /// Build 422: Make project takes the idea's line out of the Inbox with the vault's own
    /// save (it has to work after a restart, before any screen is up). This tells the sync
    /// about it exactly as `save(_:)` does. Call it after the notes were read again.
    func taskLinesLeft(before: Note, after: Note) { rememberRemovedHere(before: before, after: after) }

    /// Called after every save made here, with the note as it was and as it is now. Cheap
    /// when no task line went: the other notes are only looked through when one did.
    private func rememberRemovedHere(before: Note, after: Note, byTyping: Bool = false) {
        alarmsMayHaveChanged(before: before, after: after, byTyping: byTyping)
        let now = Set(after.tasks.compactMap(\.id))
        let gone = Set(before.tasks.compactMap(\.id)).subtracting(now)
        guard !gone.isEmpty || !removedHere.isDisjoint(with: now) else { return }
        var fresh = Set<String>()
        var present = now
        if !gone.isEmpty {
            // What the screens hold, the changed note in its new form: a line put together
            // with the other device's change may still have the task.
            let all = notes + workNotes
            fresh = RemovedHere.ids(before: before, after: after, all: all)
            for note in all { present.formUnion(note.tasks.compactMap(\.id)) }
            fresh.subtract(present)
        }
        setRemovedHere(RemovedHere.remembered(removedHere, adding: fresh, nowInNotes: present))
        if !fresh.isEmpty {
            log("removed here: \(fresh.count) task(s)\(byTyping ? " by typing" : ""); their reminders go in a quiet sync shortly")
            removalSyncDue = QuietSyncAfterRemoval.due(removalAt: Date(), byTyping: byTyping, plannedFor: removalSyncDue)
            planQuietSyncAfterRemoval()
        }
    }

    /// Build 334: when the one quiet sync after a delete made here is due, and the task that
    /// waits for it (`QuietSyncAfterRemoval`: 12 seconds after the LAST delete by a button, so
    /// the Undo offer is over and deleting through a list makes one sync; 60 seconds after a
    /// line taken out by typing, which may be a cut on its way to another note). Planned
    /// afresh by every further delete.
    private var removalSyncDue: Date?
    private var removalSync: Task<Void, Never>?

    /// Not when sync is off (the timed sync is set to never) or Reminders access is missing:
    /// then nothing is planned and nothing asks. `syncRunning` is passed by the sync itself
    /// when it ends, since its own flag is still set at that moment.
    private func planQuietSyncAfterRemoval() {
        removalSync?.cancel()
        removalSync = nil
        guard vault != nil, autoSyncMinutes > 0,
              EKEventStore.authorizationStatus(for: .reminder) == .fullAccess else { return }
        if removedHere.isEmpty { removalSyncDue = nil }
        guard case .run(let at) = QuietSyncAfterRemoval.plan(due: removalSyncDue,
                                                             removedHereIsEmpty: removedHere.isEmpty,
                                                             syncRunning: isSyncing) else { return }
        removalSync = Task { [weak self] in
            try? await Task.sleep(for: .seconds(max(0, at.timeIntervalSinceNow)))
            guard !Task.isCancelled, let self else { return }
            // Undo may have brought the task back meanwhile (`noLongerRemovedHere`).
            guard !self.removedHere.isEmpty else { return }
            await self.syncNow(quietly: true)
        }
    }

    // MARK: Build 425: the quiet sync after a date changed here, and after the folder opened

    /// When the one quiet sync after a changed date, time or deadline is due
    /// (`QuietSyncAfterChange`), the task that waits for it, and how many changes there were
    /// (a sync that read the notes after the last one has settled them all).
    private var changeSyncDue: Date?
    private var changeSync: Task<Void, Never>?
    private var changeSyncCount = 0
    /// Not before this moment (`QuietSyncAfterChange.shortestGap`, and after a sync that failed).
    private var changeSyncNotBefore: Date?
    /// The one run that may follow by itself has been used for this change (`QuietSyncAfterChange.next`).
    private var changeSyncFollowUpUsed = false
    /// iOS stopped a sync: one quiet sync starts when PARAGON is in front again.
    private var syncWasStoppedByIOS = false
    /// What waits is only the sync after opening: that one does not count for the gap.
    private var changeSyncIsForOpeningOnly = false

    /// Called after every save made here, with the note as it was and as it is now.
    private func alarmsMayHaveChanged(before: Note, after: Note, byTyping: Bool) {
        guard QuietSyncAfterChange.alarmsDiffer(before: before, after: after) else { return }
        datesChangedHere(byTyping: byTyping)
    }

    /// A date, a time or a deadline was written on THIS device: one quiet sync shortly.
    /// Called by every way the app writes one (a save, a capture, a move to another day, an
    /// Undo, a new project) and never by a re-read, so what another device changed starts
    /// nothing here.
    func datesChangedHere(byTyping: Bool = false) {
        changeSyncCount += 1
        changeSyncFollowUpUsed = false
        changeSyncIsForOpeningOnly = false
        changeSyncDue = QuietSyncAfterChange.due(changeAt: Date(), byTyping: byTyping, plannedFor: changeSyncDue)
        planQuietSyncAfterChange()
    }

    /// For a write that did not pass `save(_:)`: `written` is the note as the vault wrote it,
    /// compared with the copy the lists still hold. **Call it before the notes are read again.**
    func datesMayHaveChanged(written: Note) {
        guard QuietSyncAfterChange.alarmsDiffer(before: note(at: written.relativePath), after: written) else { return }
        datesChangedHere()
    }

    /// Half a minute after the folder opened: until now the first sync came a whole timed
    /// interval after the start, so a date changed on the iPhone reached this device late.
    private func planQuietSyncAfterOpening() {
        changeSyncCount += 1
        changeSyncIsForOpeningOnly = changeSyncDue == nil
        changeSyncDue = QuietSyncAfterChange.due(openedAt: Date(), plannedFor: changeSyncDue)
        planQuietSyncAfterChange()
    }

    /// The gates of `planQuietSyncAfterRemoval`: not when the timed sync is set to never or
    /// Reminders access is missing (nothing is planned and nothing asks), never while a sync
    /// runs. Never in a test copy.
    private func quietSyncAfterChangePlan(syncRunning: Bool) -> QuietSyncAfterRemoval.Plan {
        #if DEBUG
        if TestVault.isWanted { return .none }
        #endif
        return QuietSyncAfterChange.plan(due: changeSyncDue, syncRunning: syncRunning,
                                         timedSyncOn: vault != nil && autoSyncMinutes > 0,
                                         hasAccess: EKEventStore.authorizationStatus(for: .reminder) == .fullAccess,
                                         notBefore: changeSyncNotBefore)
    }

    private func planQuietSyncAfterChange() {
        changeSync?.cancel()
        changeSync = nil
        guard case .run(let at) = quietSyncAfterChangePlan(syncRunning: isSyncing) else { return }
        changeSync = Task { [weak self] in
            let planned = max(at, Date())
            try? await Task.sleep(for: .seconds(max(0, at.timeIntervalSinceNow)))
            guard !Task.isCancelled, let self, self.changeSyncDue != nil else { return }
            // Slept through (iOS held the app, the Mac slept): not in the very moment of the
            // return, when the notes on this device are the old ones. A few seconds later.
            if Date() > planned.addingTimeInterval(10) {
                self.changeSyncNotBefore = Date().addingTimeInterval(NewerCopyWait.pauseAtFront + 2)
                self.changeSync = nil
                self.planQuietSyncAfterChange()
                return
            }
            // Let go of before the sync: its end plans afresh and must not cancel itself.
            self.changeSync = nil
            await self.runQuietSyncAfterChange()
        }
    }

    private func runQuietSyncAfterChange() async {
        // The sync after opening does not count for the gap: a date changed in the first
        // minute is not held back by it.
        if !changeSyncIsForOpeningOnly { changeSyncNotBefore = Date().addingTimeInterval(QuietSyncAfterChange.shortestGap) }
        await syncNow(quietly: true, afterChange: true)
    }

    /// The one place that plans what follows a sync, called when it is over (`isSyncing` is
    /// false again) for every way it can end: `QuietSyncAfterChange.next`.
    private func planAfterSync(_ end: QuietSyncAfterChange.End, changesAtStart: Int, removalDueAtStart: Date?) {
        guard end != .notRun, vault != nil else { return }
        let next = QuietSyncAfterChange.next(after: end, due: changeSyncDue, notBefore: changeSyncNotBefore,
                                             changes: changeSyncCount, changesAtStart: changesAtStart,
                                             followUpUsed: changeSyncFollowUpUsed, now: Date())
        changeSyncDue = next.due
        changeSyncNotBefore = next.notBefore
        changeSyncFollowUpUsed = next.followUpUsed
        if next.due == nil { changeSyncIsForOpeningOnly = false }
        if case .finished = end { syncWasStoppedByIOS = false }
        if end == .toldToStop {
            syncWasStoppedByIOS = true
            removalSyncDue = QuietSyncAfterChange.notAtOnce(removalSyncDue, now: Date())
        }
        planQuietSyncAfterChange()
        if QuietSyncAfterChange.plansRemovalAgain(after: end, dueAtStart: removalDueAtStart, dueNow: removalSyncDue) {
            planQuietSyncAfterRemoval()
        }
        #if os(iOS)
        // Back in front already when the stopped sync noticed it: started again from here.
        if end == .toldToStop, UIApplication.shared.applicationState == .active { syncAgainIfIOSStoppedOne() }
        #endif
    }

    /// A restore, a folder move or a rehearsal held the sync and is over (also when it was
    /// cancelled or failed): what waited meanwhile is planned again, not at once.
    func planWhatWaitedWhileHeld() {
        changeSyncNotBefore = QuietSyncAfterChange.notAtOnce(changeSyncDue, now: Date()) ?? changeSyncNotBefore
        removalSyncDue = QuietSyncAfterChange.notAtOnce(removalSyncDue, now: Date())
        planQuietSyncAfterChange()
        planQuietSyncAfterRemoval()
    }

    /// PARAGON is in front again: a sync that iOS stopped is started once more, quietly.
    func syncAgainIfIOSStoppedOne() {
        #if DEBUG
        if TestVault.isWanted { return }
        #endif
        // In the seconds after a return the pause calls this at its end (`drainOutboxAtFront`).
        guard !frontPausePending else { return }
        guard vault != nil, QuietSyncAfterChange.startsOnReturn(
            oneWasStopped: syncWasStoppedByIOS, syncRunning: isSyncing,
            hasAccess: EKEventStore.authorizationStatus(for: .reminder) == .fullAccess) else { return }
        syncWasStoppedByIOS = false
        Task { [weak self] in await self?.syncNow(quietly: true) }
    }

    /// "No further" for a running sync (`SyncEngine.mayGoOn`): set when iOS says the time in
    /// the background is over, cleared for each run.
    private let syncStop = SyncStopFlag()

    #if os(iOS)
    /// iOS's own number for the time asked for on leaving.
    private var leavingSyncAwake = UIBackgroundTaskIdentifier.invalid
    /// Each asking has its own number: an older round, or iOS's notice for an older asking,
    /// ends nothing that belongs to a later one.
    private var leavingRound = 0

    /// Leaving PARAGON while a sync runs, or with a changed date not yet in Reminders: iOS is
    /// asked for time. A running sync is waited for; then the quiet sync runs, once more if
    /// something still waits, and the time is handed back. When iOS's time is up first, the
    /// running sync is told to stop before its next write (nothing half-written, the change
    /// still waits for the next sync) and the time is handed back at once.
    func syncChangedDatesOnLeaving() {
        // Asked for already (he left, came back and left again): that round sees what waits now.
        guard leavingSyncAwake == .invalid else { return }
        guard QuietSyncAfterChange.leavingStep(syncRunning: isSyncing, waits: changeWaitsForSync, runsDone: 0) != .end else { return }
        leavingRound += 1
        let round = leavingRound
        leavingSyncAwake = UIApplication.shared.beginBackgroundTask(withName: "Sync a changed date") { [weak self, syncStop] in
            syncStop.stop()
            MainActor.assumeIsolated { self?.endLeavingSync(timeUp: true, round: round) }
        }
        // iOS gives no time: the plan stands as it was.
        guard leavingSyncAwake != .invalid else { return }
        Task { @MainActor [weak self] in
            var runs = 0
            // Only while this round is the one that holds iOS's time.
            while let self, self.leavingRound == round, self.leavingSyncAwake != .invalid {
                // Back in front: the usual plan takes over.
                let inFront = UIApplication.shared.applicationState == .active
                switch QuietSyncAfterChange.leavingStep(syncRunning: self.isSyncing, waits: self.changeWaitsForSync,
                                                        runsDone: runs, inFront: inFront) {
                case .wait:
                    try? await Task.sleep(for: .milliseconds(300))
                case .run:
                    runs += 1
                    self.changeSync?.cancel()
                    self.changeSync = nil
                    await self.runQuietSyncAfterChange()
                case .end:
                    self.endLeavingSync(timeUp: false, round: round)
                    return
                }
            }
        }
    }

    /// A change waits and the gates are open; when it is due does not count on leaving.
    private var changeWaitsForSync: Bool {
        // Not for the sync after opening alone: nothing was changed.
        guard !changeSyncIsForOpeningOnly else { return false }
        if case .run = quietSyncAfterChangePlan(syncRunning: false) { return true }
        return false
    }

    /// Build 426, for the job iOS starts by itself (`WidgetCatchUpJob`).
    var aChangeWaitsForSync: Bool { changeWaitsForSync }
    var quietSyncIsAllowed: Bool {
        #if DEBUG
        if TestVault.isWanted { return false }
        #endif
        return vault != nil && autoSyncMinutes > 0 && EKEventStore.authorizationStatus(for: .reminder) == .fullAccess
    }
    /// iOS takes the time back: a running sync stops before its next write and goes on later.
    func backgroundTimeIsOver() {
        // Opened by him meanwhile: nothing is stopped.
        guard UIApplication.shared.applicationState != .active else { return }
        syncStop.stop()
        if isSyncing { syncWasStoppedByIOS = true }
    }

    private func endLeavingSync(timeUp: Bool, round: Int) {
        guard round == leavingRound, leavingSyncAwake != .invalid else { return }
        if timeUp {
            log("iOS gave no more time: a running sync stops before its next write; what waits goes on when PARAGON is back")
            // Known at once: the sync itself may only notice after PARAGON is back in front.
            if isSyncing { syncWasStoppedByIOS = true }
        }
        UIApplication.shared.endBackgroundTask(leavingSyncAwake)
        leavingSyncAwake = .invalid
        // What still waits is planned the usual way (a running sync plans at its own end).
        if changeSyncDue != nil, !isSyncing { planQuietSyncAfterChange() }
    }
    #endif

    /// Build 334: Undo put a task line back, so it is not removed after all. (The sync would
    /// not delete its reminder anyway: the engine deletes only when the id is in no note.)
    func noLongerRemovedHere(id: String?) {
        guard let id, removedHere.contains(id) else { return }
        setRemovedHere(removedHere.subtracting([id]))
    }

    private func setRemovedHere(_ ids: Set<String>) {
        guard ids != Set(removedHereDates.keys) else { return }
        removedHereDates = RemovedHere.dated(ids, from: removedHereDates)
        UserDefaults.standard.set(ids.sorted(), forKey: Self.removedHereKey)
        UserDefaults.standard.set(removedHereDates, forKey: Self.removedHereDatesKey)
    }

    /// Puts a saved note in whichever list holds it.
    private func keep(_ saved: Note, orReload: Bool = true) {
        if let i = notes.firstIndex(where: { $0.relativePath == saved.relativePath }) {
            notes[i] = saved
        } else if let i = workNotes.firstIndex(where: { $0.relativePath == saved.relativePath }) {
            workNotes[i] = saved
        } else if orReload {
            reload()
        }
    }

    func createNote(kind: ParaKind, title: String, extraFrontmatter: [(String, String)] = [],
                    tags: [String] = [], template: String? = nil) {
        guard let note = makeNoteQuietly(kind: kind, title: title, extraFrontmatter: extraFrontmatter,
                                         tags: tags, template: template) else { return }
        // `show(_:)`, not `show(section: .kind(kind), …)`: since build 199 a goal note belongs
        // to **Aspirations** or to **Goals** depending on its `horizon:`, and only
        // `sidebarSection(for:)` knows which. Naming the kind here put a brand new aspiration
        // in the Goals room, beside a list that does not contain it.
        show(note)
    }

    /// Makes a note and **does not go to it**, returning it instead.
    ///
    /// **Build 203.** A goal made from inside the New note sheet must not move the window
    /// behind that sheet: he is in the middle of making a project, and the thing he just
    /// named is a detail of it, not a place to go. `createNote` is this plus the navigation,
    /// so there is still one way a note is made.
    @discardableResult
    func makeNoteQuietly(kind: ParaKind, title: String, extraFrontmatter: [(String, String)] = [],
                         tags: [String] = [], template: String? = nil) -> Note? {
        do {
            return try makeNoteSayingWhy(kind: kind, title: title, extraFrontmatter: extraFrontmatter,
                                         tags: tags, template: template)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    /// `makeNoteQuietly` that **hands the reason back** instead of raising an alert, and the
    /// one place a note is actually made. Nil only when no vault is open.
    ///
    /// **Build 269.** **Add a project…** and **Add a goal…** make a note from inside a popover,
    /// and an alert raised behind a popover is two presentations at once (builds 238 and 246).
    /// So the popover catches the reason and says it itself, with his words still in the field.
    func makeNoteSayingWhy(kind: ParaKind, title: String, extraFrontmatter: [(String, String)] = [],
                           tags: [String] = [], template: String? = nil) throws -> Note? {
        guard let vault else { return nil }
        // The open note's typing is saved first: the reload below reads every note back from
        // disk, and the goal he presses **Add a project…** on may be the note in the editor
        // (build 39's rule — every model write flushes the editor first).
        flushPendingEdits()
        let note = try vault.createNote(kind: kind, title: title, extraFrontmatter: extraFrontmatter,
                                        tags: tags, template: template)
        datesMayHaveChanged(written: note)   // build 425: a deadline or dated tasks it was made with
        reload()
        return note
    }

    /// Renames a note and follows every link to it: `goal:`, `area:`, `parent:`, `related:`
    /// and `[[wikilinks]]` elsewhere are pointed at the new title, so nothing comes loose.
    /// The Reminders list follows on the next sync, which matches lists by their link.
    ///
    /// Build 414: **the rename is not done when this returns** — its safety copy is made off
    /// the main thread first. Whatever must follow the rename goes into `then`, which is
    /// handed the renamed note; it is not called when nothing was renamed.
    func renameNote(_ note: Note, to title: String, then: ((Note) -> Void)? = nil) {
        flushPendingEdits()
        guard let vault else { return }
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let oldTitle = note.displayTitle
        guard !clean.isEmpty, clean != oldTitle else { return }
        // A note not here could still link to the old title, and nothing would ever say so
        // (build 261).
        if let reason = partVaultReason(for: "nothing was renamed") {
            errorMessage = reason
            return
        }
        // A rename can touch every note in the vault, so there is a copy to fall back on.
        //
        // Build 414: made on a thread of its own, and the rename follows when it is back.
        // Until then every rename copied the whole vault on the main thread and the app stood
        // still for that long (the daily and the before-sync copies were moved off it in
        // builds 281 and 307; this one was left).
        // One rename of a note at a time: a second press while the copy is being made is the
        // same wish again, not a second rename.
        guard !renamesUnderWay.contains(note.relativePath) else {
            flash("Still renaming \u{201C}\(oldTitle)\u{201D}. Try again in a moment.")
            return
        }
        renamesUnderWay.insert(note.relativePath)
        let root = vault.rootURL
        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { self.renamesUnderWay.remove(note.relativePath) }
            _ = await self.backUpOffMain(reason: "rename")
            // Never in the middle of a sync (one may have started while the copy was made):
            // the sync would write the note back under its old name. Up to a minute.
            var waited = 0
            if self.isSyncing { self.flash("\u{201C}\(oldTitle)\u{201D} is renamed as soon as PARAGON has finished what it is doing.") }
            while self.isSyncing, waited < 200 {
                try? await Task.sleep(for: .milliseconds(300))
                waited += 1
            }
            guard let vault = self.vault, vault.rootURL == root else { return }
            guard !self.isSyncing else {
                self.errorMessage = "PARAGON is still busy (a sync, a restore or a folder move), so \"\(oldTitle)\" was not renamed. Try again when it has finished."
                return
            }
            self.finishRename(note, to: clean, from: oldTitle, in: vault, then: then)
        }
    }

    /// Build 414: the notes whose rename is waiting for its safety copy, by path.
    private var renamesUnderWay: Set<String> = []
    /// Build 422: a rename of this note is under way (the recording page waits for it).
    func isRenaming(_ path: String) -> Bool { renamesUnderWay.contains(path) }

    /// The rename itself, after its copy (build 414). Everything is asked again here: the
    /// copy took a moment, and the app was live meanwhile.
    private func finishRename(_ note: Note, to clean: String, from oldTitle: String, in vault: Vault,
                              then: ((Note) -> Void)?) {
        flushPendingEdits()
        if let reason = partVaultReason(for: "nothing was renamed") {
            errorMessage = reason
            return
        }
        // Build 330: the copy as it is now, not as the screen that asked last saw it.
        let note = newestCopy(of: note)
        guard note.displayTitle != clean else { return }
        // Deleted, archived or moved while the copy was made: there is nothing to rename, and
        // the system's own "could not be moved" is not a message for a person.
        guard FileManager.default.fileExists(atPath: vault.url(for: note.relativePath).path) else {
            errorMessage = "\"\(oldTitle)\" was not renamed: it is no longer where it was."
            return
        }
        do {
            // Build 421: the project's hidden id goes into the file with the rename (a copy
            // that claims another project's id gets one of its own: `idToWrite`).
            let result = try vault.rename(note.withProjectIDWritten(taking: index.idToWrite(for: note)), to: clean, updating: notes, slips: renameSlips)
            noteMoves.record(from: note.relativePath, to: result.renamed.relativePath)
            if #available(iOS 26.0, macOS 26.0, *) { VoiceRecorder.lateSummaryMoved(from: note.relativePath, to: result.renamed.relativePath) }
            reload()
            if selectedNotePath == note.relativePath { selectedNotePath = result.renamed.relativePath }
            // Review of 408: the running clock follows its note.
            if focus?.notePath == note.relativePath { focus?.notePath = result.renamed.relativePath }
            if result.staleLinks.isEmpty {
                log("renamed \(note.relativePath) -> \(result.renamed.relativePath)")
            } else {
                // Saying nothing would leave links pointing at a title that no longer exists.
                log("renamed \(note.relativePath); still naming the old title: \(result.staleLinks)")
                errorMessage = staleLinkMessage(count: result.staleLinks.count, oldTitle: oldTitle, newTitle: clean)
            }
            then?(result.renamed)
        } catch VaultError.modifiedOnDisk {
            readAgainAndSay(note, "was not renamed")
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Build 330: the note as the list holds it now. A screen can hand over the copy it drew
    /// with, from before the last save; its date would then be older than the file's.
    private func newestCopy(of note: Note) -> Note {
        notes.first { $0.relativePath == note.relativePath } ?? note
    }

    /// Build 330: a note being brought up to date from iCloud is not renamed, archived or
    /// deleted from the older copy on this device. Says so and answers true when it stopped.
    private func stopsWhileUpdating(_ note: Note, _ what: String) -> Bool {
        guard notesBeingUpdated.contains(note.relativePath) else { return false }
        errorMessage = "\u{201C}\(note.displayTitle)\u{201D} is being updated from iCloud, so it \(what). "
            + "Try again in a moment."
        return true
    }

    /// Build 330: the file was newer than the copy in hand (an edit from another device arrived
    /// a moment ago). Nothing was removed; the notes are read again and he is told.
    private func readAgainAndSay(_ note: Note, _ what: String) {
        log("\(note.relativePath) \(what): the file was newer than the copy in hand")
        reload()
        errorMessage = "\u{201C}\(note.displayTitle)\u{201D} was changed on another device a moment ago, so it \(what). "
            + "The newer version is here now. Look at it, then try again."
    }

    /// Told to the user when a rename could not reach every note that named the old title.
    private func staleLinkMessage(count: Int, oldTitle: String, newTitle: String) -> String {
        let notes = count == 1 ? "One note" : "\(count) notes"
        return "\(notes) could not be written, so they still say \u{201C}\(oldTitle)\u{201D} instead of "
             + "\u{201C}\(newTitle)\u{201D}. Search for the old name to put them right."
    }

    /// Audit 24c: the notes whose archiving or deleting waits for a running sync, by path.
    private var putAwayWaiting: Set<String> = []

    /// Waits, a minute at most, until no sync (restore, folder move) holds the notes.
    /// False: it is still at work.
    func waitWhileSyncing() async -> Bool {
        var waited = 0
        while isSyncing, waited < 200 {
            try? await Task.sleep(for: .milliseconds(300))
            waited += 1
        }
        return !isSyncing
    }

    /// Audit 24c: never in the middle of a sync, as for a rename: the sync would write the note
    /// back at its old place. True when `then` was put off until the sync has finished.
    private func putOffWhileSyncing(_ note: Note, _ what: String, then: @escaping @MainActor (Note) -> Void) -> Bool {
        guard isSyncing, let root = vault?.rootURL else { return false }
        guard putAwayWaiting.insert(note.relativePath).inserted else { return true }
        let title = note.displayTitle
        flash("\u{201C}\(title)\u{201D} is \(what) as soon as PARAGON has finished what it is doing.")
        Task { @MainActor [weak self] in
            guard let self else { return }
            let free = await self.waitWhileSyncing()
            self.putAwayWaiting.remove(note.relativePath)
            guard self.vault?.rootURL == root else { return }
            guard free else {
                self.errorMessage = "PARAGON is still busy (a sync, a restore or a folder move), so \u{201C}\(title)\u{201D} was not \(what). Try again when it has finished."
                return
            }
            guard let vault = self.vault, CloudFiles.exists(vault.url(for: note.relativePath)) else {
                self.reload()
                self.errorMessage = "\u{201C}\(title)\u{201D} was not \(what): it is no longer where it was."
                return
            }
            then(note)
        }
        return true
    }

    func archive(_ note: Note) {
        flushPendingEdits()
        guard let vault else { return }
        if putOffWhileSyncing(note, "archived", then: { [weak self] in self?.archive($0) }) { return }
        let note = newestCopy(of: note)
        if stopsWhileUpdating(note, "was not archived") { return }
        do {
            let archived = try vault.archive(note)
            noteMoves.record(from: note.relativePath, to: archived.relativePath)
            if #available(iOS 26.0, macOS 26.0, *) { VoiceRecorder.lateSummaryMoved(from: note.relativePath, to: archived.relativePath) }
            logPutAway(.archived, title: note.displayTitle, notePath: archived.relativePath, noteTitle: note.displayTitle,
                       originalPath: note.relativePath, originalKind: note.kind.rawValue,
                       originalStatus: note.frontmatter.string("status"),
                       originalSyncOff: note.frontmatter.string("sync") == "false")
            reload()
            if selectedNotePath == note.relativePath { selectedNotePath = archived.relativePath }
            if focus?.notePath == note.relativePath { focus?.notePath = archived.relativePath }
            flash("\u{201C}\(note.displayTitle)\u{201D} archived.", showing: .section(.kind(.archive)))
        } catch VaultError.modifiedOnDisk {
            readAgainAndSay(note, "was not archived")
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Deletes a note: it moves to the vault's Deleted list, where it can be put back.
    /// The Inbox note stays; empty it instead.
    func trash(_ note: Note) {
        flushPendingEdits()
        guard let vault, note.kind != .inbox else { return }
        if putOffWhileSyncing(note, "removed", then: { [weak self] in self?.trash($0) }) { return }
        let note = newestCopy(of: note)
        if stopsWhileUpdating(note, "was not removed") { return }
        do {
            try vault.trash(note)
            logPutAway(.deleted, title: note.displayTitle, notePath: note.relativePath, noteTitle: note.displayTitle,
                       originalPath: note.relativePath, originalKind: note.kind.rawValue)
            log("deleted \(note.relativePath)")
            if selectedNotePath == note.relativePath { selectedNotePath = nil }
            reload()
            flash("\u{201C}\(note.displayTitle)\u{201D} removed.", showing: .section(.deleted))
            // Build 307 (hardening-12): its reminders used to stay for ever, with a warning
            // line on every sync. `note` is the note as it was before it moved.
            settleReminders(ofDeleted: note)
        } catch VaultError.modifiedOnDisk {
            readAgainAndSay(note, "was not removed")
        } catch VaultError.noteNotFound {
            // Build 414: renamed or removed a moment ago. The list is read again, so the row
            // that is no longer true goes.
            reload()
            errorMessage = "\u{201C}\(note.displayTitle)\u{201D} is no longer where it was (renamed or removed a moment ago), so nothing was removed."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: Saved searches

    /// Searches he gave a name to (build 173). Kept in `.ams-para/searches.json`, so they
    /// travel with the vault through iCloud and are in every backup.
    @Published private(set) var savedSearches: [SavedSearch] = [] { didSet { stateGeneration &+= 1 } }

    func refreshSavedSearches() {
        savedSearches = vault?.savedSearches() ?? []
    }

    /// Saves whatever the Search screen is asking for right now.
    func saveCurrentSearch(named name: String) {
        guard let vault else { return }
        do {
            savedSearches = try vault.addSavedSearch(name: name, query: queryText)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func renameSavedSearch(_ search: SavedSearch, to name: String) {
        guard let vault else { return }
        do {
            savedSearches = try vault.renameSavedSearch(id: search.id, to: name)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteSavedSearch(_ search: SavedSearch) {
        guard let vault else { return }
        do {
            savedSearches = try vault.deleteSavedSearch(id: search.id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Runs one: it is only text, so this is the same as having typed it.
    func runSavedSearch(_ search: SavedSearch) {
        queryText = search.query
        // `notePath:` has no default; a saved search opens the screen, not a note.
        show(section: .search, notePath: nil)
    }

    // MARK: Deleted notes

    /// What is in the Deleted list, most recently deleted first.
    @Published private(set) var deletedNotes: [DeletedNote] = [] { didSet { stateGeneration &+= 1 } }

    func refreshDeleted() {
        // Build 330: every file in Deleted used to be read in full at every re-read of the
        // notes (63 places ask for one). The files there never change once written, so they
        // are read again only when the names in the folder are not the ones read last time.
        let names = vault?.deletedFileNames() ?? []
        guard names != deletedNamesRead || names.count != deletedNotes.count else { return }
        deletedNotes = vault?.deletedNotes() ?? []
        deletedNamesRead = names
    }
    private var deletedNamesRead: [String] = []

    /// Clears out what has been deleted for more than a month. Runs at launch and on open.
    /// Clears out notes deleted more than thirty days ago. **Off the main thread since build
    /// 281**, for the same reason as `backUpDaily`: it walks the Deleted folder, and it runs in
    /// the same five-seconds-after-launch moment. A `Vault` of its own from the plain URL, as
    /// there; the list on screen is re-read once it is done.
    func purgeOldDeleted() {
        guard let vault else { return }
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        let days: Int = Self.deletedKeptForDays
        Task { [weak self] in
            let done: Bool = await AppModel.offMain { () -> Bool in
                guard let own = try? Vault(rootURL: root, config: config) else { return false }
                own.purgeDeleted(olderThan: days)
                return true
            }
            guard done, let self, self.vault?.rootURL == root else { return }
            self.refreshDeleted()
        }
    }

    static let deletedKeptForDays = 30

    @discardableResult
    func putBack(_ deleted: DeletedNote) -> Bool {
        guard let vault else { return false }
        do {
            let restored = try vault.restore(deleted)
            reload()
            flash("\u{201C}\(restored.displayTitle)\u{201D} is back")
            show(restored)
            dropReminderQuestions(answeredBy: restored)
            remindAgain(afterPuttingBack: restored.relativePath)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Removes exactly these notes from Deleted, and says which could not be removed.
    func removeForGood(_ list: [DeletedNote]) {
        guard let vault else { return }
        let left = vault.purge(list)
        refreshDeleted()
        guard !left.isEmpty else { return }
        log("could not remove from Deleted: \(left.map(\.fileName))")
        let names = left.prefix(3).map { "\u{201C}\($0.title)\u{201D}" }.joined(separator: ", ")
        let more = left.count > 3 ? " and \(left.count - 3) more" : ""
        errorMessage = list.count == 1
            ? "\(names) could not be removed. It is still in Removed."
            : "\(left.count) of \(list.count) notes could not be removed and are still in Removed: \(names)\(more)."
    }

    /// Notes that can be archived: the working PARA kinds and goals.
    func canArchive(_ note: Note) -> Bool {
        // Never a work note: archiving would move it into the Archive folder, which is part of
        // the vault everything else can see.
        guard !isWorkNote(note) else { return false }
        return [.project, .area, .resource, .goal].contains(note.kind)
    }

    /// True for a note living in the Work folder.
    func isWorkNote(_ note: Note) -> Bool {
        vault?.isWorkPath(note.relativePath) ?? false
    }

    /// **Build 318: a save the eye can follow** (`Motion.settle`, 0.25 s). The note is written
    /// at once, exactly as `save` writes it; only the lists that show the change draw it as a
    /// movement — a ticked row fades and the list closes up, a new line gets its room. Nothing
    /// is held back for the movement, and with Reduce Motion there is none.
    @discardableResult
    func saveSettling(_ note: Note) -> Bool {
        var saved = false
        withAnimation(Motion.settle) { saved = save(note) }
        return saved
    }

    /// The same for a change that reads the notes again (several notes written in one go).
    private func reloadSettling() {
        withAnimation(Motion.settle) { reload() }
    }

    /// Build 425: a press on a task whose line is no longer in its note says so. Until then such
    /// a press did nothing and said nothing. `lost` holds words he typed that are not saved.
    func sayTaskIsGone(_ ref: TaskRef, lost: String? = nil) {
        let why = VaultError.taskNotFound(ref.task.title).localizedDescription
        errorMessage = lost.map { why + "\n\n" + $0 } ?? why
    }

    /// True when it was written. What is said about it is said only then. `moment` is when the
    /// task was ticked: a tick made on a widget is older than its writing (build 425).
    @discardableResult
    func toggle(_ ref: TaskRef, at moment: Date = Date()) -> Bool {
        flushPendingEdits()
        guard var note = note(at: ref.notePath) else { sayTaskIsGone(ref); return false }
        var completing = false
        var said: [String] = []
        if ref.task.isDone {
            // The line for next time that ticking had made goes again when it is untouched.
            guard let tookNextOut = note.reopen(task: ref.task) else {
                // Open again already is nothing to say.
                if note.liveTask(for: ref.task) == nil { sayTaskIsGone(ref) }
                return false
            }
            if tookNextOut { said.append("Open again. The line for next time is removed.") }
        } else {
            // Build 318 (review): a second press on a row that is still fading away finds the
            // task ticked already and does nothing — no second "next time" for a repeat.
            guard !note.holdsDone(ref.task) else { return false }
            guard let live = note.liveTask(for: ref.task) else { sayTaskIsGone(ref); return false }
            completing = true
            if let next = note.complete(task: live, at: moment) {
                // Build 316: a repeat with only a deadline has no do-day to name.
                said.append("Done. Next time: \((next.dueDate ?? next.deadline)?.description ?? "")")
            }
            // Round 352: ticking the last small step ticks the task above it too (Core rule).
            let parents: [TaskItem] = note.tickParentsWhenStepsDone(afterTicking: live, at: moment)
            if let message = SmallSteps.parentsDoneMessage(parents.map { $0.title }) {
                said.append(message)
            }
        }
        guard saveSettling(note) else { return false }
        // Build 303: a gentle tap you can feel (iPhone and iPad only). Only when it is saved.
        if completing { Haptics.done() }
        if !said.isEmpty { flash(said.joined(separator: " ")) }
        // Build 393 (pick 24): a task ticked is put away; the log keeps where it was.
        if completing {
            logPutAway(.done, title: ref.task.title, notePath: note.relativePath, noteTitle: note.displayTitle,
                       taskID: ref.task.id)
        }
        return true
    }

    /// Finds a dragged task again in its note (by line, then by title).
    func task(for transfer: TaskTransfer) -> TaskRef? {
        guard transfer.isNote != true, let note = note(at: transfer.notePath) else { return nil }
        let task = note.tasks.first { $0.lineIndex == transfer.lineIndex && $0.title == transfer.title }
            ?? note.tasks.first { $0.title == transfer.title }
        return task.map { TaskRef(notePath: note.relativePath, noteTitle: note.displayTitle, task: $0) }
    }

    /// Moves a task to another date (or takes the date off). **It keeps the task's time of day**
    /// (build 277): a call at 14:00 moved to tomorrow is a call at 14:00 tomorrow, which is what
    /// **Reschedule**, the Inbox's keys and **Move to today** all rely on. With no date the time
    /// goes too, since a time needs a date. The rule is `TaskItem.settingDueDate` in Core.
    /// Setting the time itself is `setDue(_:date:time:)`.
    /// True when the note holds it.
    @discardableResult
    func setDueDate(_ ref: TaskRef, _ date: DateOnly?) -> Bool {
        flushPendingEdits()
        guard var note = note(at: ref.notePath), let live = note.liveTask(for: ref.task),
              note.replace(task: live.settingDueDate(date)) else { sayTaskIsGone(ref); return false }
        return saveSettling(note)
    }

    /// Sets a task's date **and** its time of day together — the **Set** button in the date
    /// window's **At** line (build 277). A separate name, never a second `setDueDate`: an
    /// overload is a thing Swift settles by inference, and there is no compiler here (build 168).
    ///
    /// The change is made on the task **as the note holds it now** (`liveTask`), not on the copy
    /// the row was drawn from, so a priority or a length changed meanwhile is not written back
    /// over. Nothing is written when nothing changes: a save moves the file's date, and the
    /// review counts a note as changed by it. A nil time takes the time off and keeps the date;
    /// a nil date takes both off.
    func setDue(_ ref: TaskRef, date: DateOnly?, time: TimeOfDay?) {
        flushPendingEdits()
        guard var note = note(at: ref.notePath) else { return sayTaskIsGone(ref) }
        let current = liveTask(for: ref, in: note)
        let changed = current.settingDue(date: date, time: time)
        guard changed != current else { return }
        guard note.replace(task: changed) else { return sayTaskIsGone(ref) }
        saveSettling(note)
    }

    /// The task a row stands for, read out of the note as it is now: by its `^t` id, else by line
    /// and title, else by title alone, else the copy the row holds.
    private func liveTask(for ref: TaskRef, in note: Note) -> TaskItem {
        if let id = ref.task.id, let byID = note.tasks.first(where: { $0.id == id }) { return byID }
        if let same = note.tasks.first(where: { $0.lineIndex == ref.task.lineIndex && $0.title == ref.task.title }) {
            return same
        }
        return note.tasks.first(where: { $0.title == ref.task.title }) ?? ref.task
    }

    /// Moves many tasks to one date in a single pass — the **Move to today** and **Move to
    /// tomorrow** buttons over Today's **Overdue** list.
    ///
    /// A separate name rather than a second `setDueDate`: an overload for a single ref and an
    /// array is exactly the kind of thing Swift settles by inference, and there is no compiler
    /// in the container that writes this (build 168).
    ///
    /// Overdue tasks are spread over many notes, so it goes through `saveEach`, which re-reads
    /// and re-applies a note that changed on disk meanwhile (build 99). The refs are grouped
    /// per note first: three overdue lines in one project are one write, not three.
    /// `replace(task:)` finds each line by its `^t` id, else by its title, and searches when
    /// lines have moved, so the closure is safe to run again on a fresh copy.
    ///
    /// **No confirmation, on purpose.** He asked for one press, and the message afterwards says
    /// how many moved, so nothing happens in silence. **A task's time of day is kept** (build 277),
    /// as in `setDueDate`.
    ///
    /// **Build 221 said "every task is still there and can be moved again", and that was wrong
    /// in the way that matters.** Each task had its own old date and the press gives all of them
    /// the same new one, so nobody could put the old dates back by hand. With `offersUndo` the
    /// message carries an **Undo** (build 277) that gives each task its own old date back —
    /// only the two buttons over Today's Overdue list ask for it. The record is made **inside**
    /// the write, so it lists only the tasks that were really found and given the date; the
    /// closure may run twice (a note changed on disk is read again), and the second run
    /// replaces the first run's list.
    ///
    /// **Build 306:** `message` replaces the "1 task moved." words — a swipe to tomorrow (a task
    /// row or an Inbox line) says "Moved to tomorrow." and offers the same Undo, so a swipe that
    /// went too far gives the old date back. The time of day is never touched by the move.
    func moveTasks(_ refs: [TaskRef], to date: DateOnly, offersUndo: Bool = false, message custom: String? = nil) {
        flushPendingEdits()
        guard let vault, !refs.isEmpty else { return }
        var byNote: [String: [TaskRef]] = [:]
        for ref in refs { byNote[ref.notePath, default: []].append(ref) }
        let touched = byNote.keys.compactMap { note(at: $0) }
        var movedByNote: [String: [MovedTask]] = [:]
        let result = vault.saveEach(touched) { note in
            guard let wanted = byNote[note.relativePath] else { return nil }
            var updated = note
            var changed = false
            var moved: [MovedTask] = []
            for ref in wanted {
                // Round 350: through `settingDueDate`, which counts a move to a later day
                // (`@moved(N)`) and keeps the time of day, as `task.dueDate = date` did.
                // On the task as the note holds it now, not as the row was drawn.
                guard let live = updated.liveTask(for: ref.task) else { continue }
                if updated.replace(task: live.settingDueDate(date)) {
                    changed = true
                    moved.append(MovedTask(ref: TaskRef(notePath: ref.notePath, noteTitle: ref.noteTitle, task: live),
                                           to: date))
                }
            }
            movedByNote[note.relativePath] = moved
            return changed ? updated : nil
        }
        if !result.saved.isEmpty { datesChangedHere() }   // build 425: Reminders learns of it shortly
        reloadSettling()
        if result.isComplete {
            // Only what really got the new date: a task that is gone, or is on that day already,
            // is not counted.
            var found = 0
            var undoable: [MovedTask] = []
            for path in result.saved {
                let records = movedByNote[path] ?? []
                found += records.count
                undoable += records.filter { $0.changedTheDate }
            }
            let message = MovedWords.message(moved: undoable.count, alreadyThere: found - undoable.count,
                                             notFound: refs.count - found, custom: custom)
            if offersUndo && !undoable.isEmpty {
                flash(message, offering: .dates(undoable))
            } else {
                flash(message)
            }
        } else {
            // One message for the lot, the shape `reorder` has used since build 99: a
            // per-note alert meant a stack of identical ones on a folder that was playing up.
            log("could not re-date: \(result.failed)")
            errorMessage = result.failed.count == 1
                ? "One note could not be written, so some tasks still have their old date."
                : "\(result.failed.count) notes could not be written, so some tasks still have their old date."
        }
    }

    /// How long a task takes, written as `~45m` on its line (build 248). Nil removes it.
    func setMinutes(_ ref: TaskRef, _ minutes: Int?) {
        flushPendingEdits()
        guard var note = note(at: ref.notePath), let live = note.liveTask(for: ref.task) else { return sayTaskIsGone(ref) }
        var task = live
        task.minutes = minutes
        guard task.minutes != live.minutes, note.replace(task: task) else { return }
        save(note)
    }

    func setRepeat(_ ref: TaskRef, _ rule: RepeatRule?) {
        flushPendingEdits()
        guard var note = note(at: ref.notePath), var task = note.liveTask(for: ref.task) else { return sayTaskIsGone(ref) }
        task.repeatRule = rule
        // Build 316: a repeat that build 315 cannot read is written together with the task's
        // id, so a device still on 315 has no reason to rewrite the line and drop the repeat.
        let taken = Set(notes.flatMap { $0.tasks.compactMap(\.id) })
        guard note.replace(task: task.withIDForNewRepeat(avoiding: taken)) else { return }
        save(note)
    }

    /// A task's deadline, written as `@deadline(2026-11-20)` on its line (build 316). Nil
    /// removes it. The do-day (`>date`) is not touched, and the change is made on the task as
    /// the note holds it now. Named apart from `setDeadline(_:_:)`, which is a project's.
    func setTaskDeadline(_ ref: TaskRef, _ day: DateOnly?) {
        flushPendingEdits()
        guard var note = note(at: ref.notePath) else { return sayTaskIsGone(ref) }
        let current = liveTask(for: ref, in: note)
        let changed = current.settingDeadline(day)
        guard changed != current else { return }
        guard note.replace(task: changed) else { return sayTaskIsGone(ref) }
        save(note)
    }

    /// Build 330: puts one task aside for someday (`#someday`), or takes it back.
    @discardableResult
    func setSomeday(_ ref: TaskRef, _ on: Bool) -> Bool {
        flushPendingEdits()
        guard var note = note(at: ref.notePath), let live = note.liveTask(for: ref.task) else { sayTaskIsGone(ref); return false }
        let task = live.settingSomeday(on)
        guard task != live, note.replace(task: task, previousTitle: live.title) else { return false }
        guard saveSettling(note) else { return false }
        if on {
            flash("Put aside for someday.", showing: .section(.allActions))
            logPutAway(.someday, title: ref.task.title, notePath: note.relativePath, noteTitle: note.displayTitle,
                       taskID: ref.task.id)
        }
        return true
    }

    /// Build 330: drops one task from a row (the Weekly review's loose tasks): the line stays in
    /// the note, crossed out, as **Cancel task** in the editor leaves it.
    func dropTask(_ ref: TaskRef) {
        flushPendingEdits()
        guard var note = note(at: ref.notePath), var task = note.liveTask(for: ref.task) else { return sayTaskIsGone(ref) }
        // Build 425: a second press on the row as it fades is not dropped (and logged) again.
        guard task.status != .cancelled else { return }
        task.status = .cancelled
        guard note.replace(task: task) else { return }
        if saveSettling(note) {
            logPutAway(.dropped, title: ref.task.title, notePath: note.relativePath, noteTitle: note.displayTitle,
                       taskID: ref.task.id)
        }
    }

    func makeNextAction(_ ref: TaskRef) {
        flushPendingEdits()
        guard var note = note(at: ref.notePath), let live = note.liveTask(for: ref.task) else { return sayTaskIsGone(ref) }
        guard note.setNextAction(live) else { return }
        saveSettling(note)
    }

    func clearNextAction(_ ref: TaskRef) {
        flushPendingEdits()
        guard var note = note(at: ref.notePath), let live = note.liveTask(for: ref.task) else { return sayTaskIsGone(ref) }
        var task = live
        task.title = Note.removingTag(Note.nextActionTag, from: task.title)
        guard note.replace(task: task, previousTitle: live.title) else { return }
        saveSettling(note)
    }

    /// Moves a task (with its subtasks) to another note. Its id travels with it, so the
    /// reminder follows on the next sync.
    /// True when it is there and gone from here.
    @discardableResult
    func moveTask(_ ref: TaskRef, to path: String) -> Bool {
        guard path != ref.notePath else { return false }
        flushPendingEdits()
        guard let vault else {
            errorMessage = "\u{201C}\(ref.task.title)\u{201D} was not moved: no folder of notes is open."
            return false
        }
        // Build 433: said in words. A note can go between opening the list and the tap (another
        // device, iCloud).
        guard let source = note(at: ref.notePath) else {
            errorMessage = "\u{201C}\(ref.task.title)\u{201D} was not moved: the note it was in is no longer there."
            return false
        }
        guard let target = note(at: path) else {
            errorMessage = "\u{201C}\(ref.task.title)\u{201D} was not moved: that place is no longer there. Choose another one."
            return false
        }
        do {
            // The target is written first, so a failure can leave the task in two places but
            // never in none. See Vault.move.
            let move = try vault.move(task: source.liveTask(for: ref.task) ?? ref.task, from: source, to: target)
            reloadSettling()
            log("moved task \"\(ref.task.title)\" \(ref.notePath) -> \(path)")
            rememberFiledPlace(path)
            if move.leftInSource {
                errorMessage = "\u{201C}\(ref.task.title)\u{201D} was added to \(move.target.displayTitle), but "
                    + "\(source.displayTitle) changed at the same moment and still has it. Remove the one you do not want."
            } else {
                flash("Moved to \(move.target.displayTitle)", showing: .note(move.target.relativePath))
            }
            return !move.leftInSource
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Build 331: the places a task was last moved to on this device, newest first. **File it**
    /// in the Inbox shows the first three on top (`FilingOrder`). Kept per device, like the
    /// recent notes: what he files on the phone says little about the Mac.
    @Published private(set) var recentFilingPaths: [String] =
        UserDefaults.standard.stringArray(forKey: AppModel.recentFilingKey) ?? []
    static let recentFilingKey = "filing.recentPlaces"

    /// Internal since round 352: filing many Inbox lines at once (`fileInboxLines`) remembers
    /// the place too.
    func rememberFiledPlace(_ path: String) {
        recentFilingPaths = FilingOrder.remembering(path, in: recentFilingPaths)
        UserDefaults.standard.set(recentFilingPaths, forKey: Self.recentFilingKey)
    }

    /// What **File it** offers before the whole list, for this line.
    func filingOffer(for ref: TaskRef, among places: [Note]) -> FilingOrder.Offer {
        filingOffer(for: ref, among: places.map { FilingOrder.Place(path: $0.relativePath, title: $0.displayTitle) })
    }

    func filingOffer(for ref: TaskRef, among places: [FilingOrder.Place]) -> FilingOrder.Offer {
        var shortList = FilingOrder.shortList
        #if DEBUG
        // The screen tests' notes have two places only; they must still see the groups.
        if TestVault.isWanted { shortList = 0 }
        #endif
        return FilingOrder.offer(for: ref.task.title, places: places,
                                 recentPaths: recentFilingPaths, shortList: shortList)
    }

    /// Build 332: the line **Search…** in **File it** was pressed for: the search page is up.
    @Published var filingSearch: TaskRef?
    /// Build 433: **Search…** in **In area**, **Part of** or **Serves** was pressed: that list is up.
    @Published var listSearch: NoteListSearch?

    // Round 350 (capture-inbox)
    /// The Inbox line **Snooze until…** was pressed for: the day window is up (`SnoozeSheetHost`).
    @Published var snoozeAsking: TaskRef?
    /// The Inbox's **Select** mode (pick 31) and the lines ticked in it (`TaskRef.triageID`).
    @Published var inboxSelecting = false
    @Published var inboxPickedIDs: Set<String> = []

    /// Whether **File it** offers **Search…**: with the groups, from seven places on.
    func filingOffersSearch(among places: [Note]) -> Bool { offersSearch(places.count) }

    /// Build 433: lists of chips and Apple's own pickers change into a list with a search field
    /// when they hold more than this.
    static let longList = 10

    /// Whether a menu with this many names has **Search…** on top: from seven on, one limit for
    /// every menu (build 433).
    func offersSearch(_ count: Int) -> Bool {
        var shortList = FilingOrder.shortList
        #if DEBUG
        if TestVault.isWanted { shortList = 0 }
        #endif
        return count > shortList
    }

    // MARK: One thing (build 332)

    /// Build 332: what **Not now** set aside on the **One thing** page, for today only
    /// (`OneNextThing.setAside`). Kept per device: it is a mood of the moment, not a fact
    /// about the task, and nothing is written into a note.
    @Published private(set) var oneThingAside: Set<String> = OneNextThing.setAside(
        UserDefaults.standard.stringArray(forKey: AppModel.oneThingAsideKey) ?? [],
        writtenOn: UserDefaults.standard.string(forKey: AppModel.oneThingDayKey), today: .today())
    static let oneThingAsideKey = "oneThing.setAside"
    static let oneThingDayKey = "oneThing.setAsideDay"

    /// Every task the page would show, one after another (`OneNextThing`): overdue, the one
    /// longest ago first; then due today by time; then Today's own next actions.
    var oneThingQueue: [OneNextThing.Pick] {
        let today = DateOnly.today()
        let aside = OneNextThing.setAside(Array(oneThingAside),
                                          writtenOn: UserDefaults.standard.string(forKey: Self.oneThingDayKey), today: today)
        return OneNextThing.queue(in: index, today: today).filter { !aside.contains(OneNextThing.key(for: $0.ref)) }
    }

    /// **Not now**: this task is not shown again on the page today.
    func setAsideOneThing(_ ref: TaskRef) {
        let today = DateOnly.today()
        var aside = OneNextThing.setAside(Array(oneThingAside),
                                          writtenOn: UserDefaults.standard.string(forKey: Self.oneThingDayKey), today: today)
        aside.insert(OneNextThing.key(for: ref))
        writeOneThingAside(aside, today)
    }

    /// **Show them again**: what was set aside today comes back.
    func clearOneThingAside() { writeOneThingAside([], .today()) }

    private func writeOneThingAside(_ aside: Set<String>, _ today: DateOnly) {
        oneThingAside = aside
        UserDefaults.standard.set(aside.sorted(), forKey: Self.oneThingAsideKey)
        UserDefaults.standard.set(today.description, forKey: Self.oneThingDayKey)
    }

    /// Opens the Time Blocks section with a block prepared for this task.
    func blockTime(for ref: TaskRef) {
        let title = Note.removingTag(Note.nextActionTag, from: ref.task.title)
        var lines = ["From \(ref.noteTitle)"]
        // Build 421: a project's link carries its hidden id, so it opens after a rename too.
        if let note = note(at: ref.notePath) {
            lines.append(link(to: note))
        } else if let encoded = ref.noteTitle.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed) {
            lines.append("amspara://\(encoded)")
        }
        timeBlockDraft = TimeBlockDraft(title: title, notes: lines.joined(separator: "\n"))
        show(section: .timeBlocks, notePath: nil)
    }

    /// False when the line was not added; the message then carries the words, and the caller
    /// keeps them in its field.
    func addTask(_ title: String, to path: String) -> Bool {
        flushPendingEdits()
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        if var note = note(at: path) {
            note.append(task: TaskParser.normalized(TaskItem(title: trimmed)))
            if saveSettling(note) { return true }
        } else {
            errorMessage = "The note is not here just now."
        }
        errorMessage = (errorMessage.map { $0 + "\n\n" } ?? "") + "Not added: \u{201C}\(trimmed)\u{201D}"
        return false
    }

    func addSubtask(_ title: String, to parent: TaskRef) {
        flushPendingEdits()
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let lost = "Not added: \u{201C}\(trimmed)\u{201D}"
        guard var note = note(at: parent.notePath), let live = note.liveTask(for: parent.task) else {
            return sayTaskIsGone(parent, lost: lost)
        }
        note.appendSubtask(TaskParser.normalized(TaskItem(title: trimmed)), to: live)
        if !saveSettling(note) { errorMessage = (errorMessage.map { $0 + "\n\n" } ?? "") + lost }
    }

    /// Renames a task in place, keeping its id, date, tags and subtasks.
    func renameTask(_ ref: TaskRef, to title: String) {
        flushPendingEdits()
        var trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        // The #next marker lives in the title but is shown as a badge, so it is never in the
        // field being edited. Put it back rather than let a rename clear the next action.
        if ref.task.tags.contains(Note.nextActionTag),
           !trimmed.localizedCaseInsensitiveContains("#" + Note.nextActionTag) {
            trimmed += " #" + Note.nextActionTag
        }
        // Build 428: nor is #milestone; a rename must not turn a milestone into a task.
        if ref.task.isMilestone { trimmed = Milestones.title(named: trimmed) }
        guard trimmed != ref.task.title else { return }
        let lost = "Not saved: \u{201C}\(Note.removingTag(Note.nextActionTag, from: trimmed))\u{201D}"
        guard var note = note(at: ref.notePath), let live = note.liveTask(for: ref.task) else {
            return sayTaskIsGone(ref, lost: lost)
        }
        var task = live
        task.title = trimmed
        guard note.replace(task: task, previousTitle: live.title) else { return sayTaskIsGone(ref, lost: lost) }
        if !save(note) { errorMessage = (errorMessage.map { $0 + "\n\n" } ?? "") + lost }
    }

    /// Removes a task and everything indented under it. Only the Inbox calls it, and it does not
    /// ask first (his answer, 2 November 2026): the message has an **Undo** instead (build 277),
    /// which puts the lines back, their `^t` id included, without writing over anything.
    @discardableResult
    func deleteTask(_ ref: TaskRef) -> Bool {
        flushPendingEdits()
        guard let current = note(at: ref.notePath),
              let live = current.liveTask(for: ref.task),
              let removal = current.removingTaskBlock(for: live), saveSettling(removal.note) else { return false }
        log("deleted task \"\(ref.task.title)\" from \(ref.notePath)")
        flash("Removed \u{201C}\(ref.task.shownTitle)\u{201D}", offering: .deletion(removal.record))
        return true
    }

    /// Turns a captured line into a note of its own and takes it out of the list it came from.
    /// What stood under the line, and the line itself when it says more than its words (a date),
    /// go into the new note's Tasks (`linesForNoteOfItsOwn`, audit finding 6).
    func makeNote(from ref: TaskRef, kind: ParaKind) {
        flushPendingEdits()
        guard let vault, let source = note(at: ref.notePath) else { return }
        guard let live = source.liveTask(for: ref.task), let copied = source.taskBlock(for: live),
              let taskLines = source.linesForNoteOfItsOwn(from: live) else {
            errorMessage = VaultError.taskNotFound(ref.task.title).localizedDescription
            return
        }
        let title = Note.removingTag(Note.nextActionTag, from: live.title)
        // The note is made first, with those lines in it. If the title is already taken, or the
        // write fails, the line is still in the list it came from; the other order would lose it.
        let made: Note
        do {
            made = try vault.createNote(kind: kind, title: title, taskLines: taskLines)
        } catch {
            errorMessage = error.localizedDescription
            return
        }
        // Read before the line goes, so its `^t` id is known to live on in the new note.
        reload()
        // Only the very lines that were copied are taken out: a small step that arrived just now
        // is not in the new note.
        if let now = note(at: ref.notePath), now.taskBlock(for: live) == copied,
           let removal = now.removingTaskBlock(for: live), save(removal.note) {
            let written = note(at: made.relativePath) ?? made
            flash("\u{201C}\(title)\u{201D} is a note of its own now.", offering: .madeNote(removal.record, written))
        } else {
            errorMessage = "\u{201C}\(title)\u{201D} is a note now, but \(source.displayTitle) could not be changed "
                + "and still has the line too. Remove the one you do not want."
        }
        show(section: .kind(kind), notePath: made.relativePath)
    }

    /// Writes `order:` into the notes of one kind so the list keeps the arrangement.
    /// Numbered in tens, so a note dropped between two others still fits.
    func reorder(_ kind: ParaKind, from source: IndexSet, to destination: Int) {
        reorder(notes.filter { $0.kind == kind }, from: source, to: destination)
    }

    /// The same for one row of a nested list: sub-areas are numbered among themselves,
    /// so arranging a family never disturbs the areas around it.
    func reorder(_ listed: [Note], from source: IndexSet, to destination: Int) {
        var listed = listed
        listed.move(fromOffsets: source, toOffset: destination)
        arrange(listed)
    }

    /// A drag inside one group of the Projects list (build 253). The group's projects trade
    /// places among the slots they already hold in the whole list, so the other groups — and the
    /// Inbox's **File it** column and the **Move to** menu, which list projects in this order —
    /// keep theirs.
    func reorderProjects(in group: [Note], from source: IndexSet, to destination: Int) {
        let whole = notes.filter { $0.kind == .project }
        arrange(ProjectOrder.moving(group, within: whole, from: source, to: destination))
    }

    private func refreshSidebarCounts() {
        let counts = index.sidebarCounts(today: .today(), config: config)
        if counts != sidebarCounts { sidebarCounts = counts }
    }

    private func refreshProjectGroups() {
        projectGroupsDay = DateOnly.today()
        // Audit finding 38: said only when it differs. Every save and every tick came through
        // here, and each one redrew every screen for a list that was the same as before.
        // Build 424: "stalled" reads the number of quiet days from the settings (14 by default).
        let groups = index.projectGroups(notes.filter { $0.kind == .project }, today: projectGroupsDay,
                                         stalledAfter: config.staleProjectDays)
        if groups != projectGroups { projectGroups = groups }
    }

    /// Writes `order:` in tens down `listed`, into every note whose number changes.
    private func arrange(_ listed: [Note]) {
        flushPendingEdits()
        guard let vault else { return }
        var wanted: [String: Int] = [:]
        for (index, note) in listed.enumerated() where note.sortOrder != (index + 1) * 10 {
            wanted[note.relativePath] = (index + 1) * 10
        }
        let result = vault.saveEach(listed) { note in
            guard let order = wanted[note.relativePath] else { return nil }
            var updated = note
            updated.frontmatter.set("order", "\(order)")
            return updated.markingArranged()
        }
        reload()
        // One message for the lot: a failed save used to raise its own, so a shaky folder
        // meant a stack of identical alerts.
        if !result.isComplete {
            log("could not renumber: \(result.failed)")
            errorMessage = result.failed.count == 1
                ? "One note could not be written, so the order is not quite as you left it."
                : "\(result.failed.count) notes could not be written, so the order is not quite as you left it."
        }
    }

    // MARK: Templates and snippets

    /// The blocks of task lines from `Templates/Snippets.md`.
    @Published private(set) var snippets: [Snippet] = [] { didSet { stateGeneration &+= 1 } }
    /// Tags made but not put on anything yet. A tag with nothing carrying it has nowhere to
    /// live in a markdown vault, so those few are kept in the vault's own state folder.
    @Published private(set) var knownTags: [String] = [] { didSet { stateGeneration &+= 1 } }
    /// Which template the Templates section is showing, shared by its two columns.
    @Published var templateSelection: String?

    /// The lines the Area templates ask under `## Standard` (build 271), so an area whose
    /// section holds only that question reads as having no standard. Set by `refreshSnippets()`,
    /// which already reads every template; not `@Published`, because the views that read it
    /// are redrawn by the same refresh. Read by `standard(of:)` in `AreaStandardView.swift`.
    private(set) var standardPlaceholders: [String] = []

    /// The lines the Goal templates ask under `## Why` (build 277), so a goal whose section holds
    /// only that question reads as having no reason. Set by `refreshSnippets()` beside the
    /// Standard's, and not `@Published` for the same reason. Read by `reason(of:)` in
    /// `AspirationReasonView.swift`.
    private(set) var reasonPlaceholders: [String] = []

    /// Every template file with the kind of note it makes.
    @Published private(set) var templates: [TemplateFile] = [] { didSet { stateGeneration &+= 1 } }

    var templateNames: [String] { templates.map(\.name) }

    /// The templates that make one kind of note, the default first.
    func templates(for kind: ParaKind) -> [TemplateFile] {
        vault?.templates(for: kind) ?? []
    }

    func createTemplate(named name: String, kind: ParaKind) {
        guard let vault else { return }
        do {
            let made = try vault.createTemplate(named: name, kind: kind)
            refreshSnippets()
            templateSelection = made.name
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func renameTemplate(named name: String, to newName: String) {
        // Typed words go into the file before it gets its new name. When that is refused they
        // go with it to the new name, or the closing editor would make the old file again.
        flushPendingEdits()
        guard let vault else { return }
        openEditors.letGo(name)
        do {
            try vault.renameTemplate(named: name, to: newName)
            unsavedTemplates.rename(name, to: Vault.sanitizeFileName(newName.trimmingCharacters(in: .whitespacesAndNewlines)),
                                    in: vault.rootURL.path)
            storeUnsavedWords()
            refreshSnippets()
            if templateSelection == name {
                templateSelection = Vault.sanitizeFileName(newName.trimmingCharacters(in: .whitespaces))
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteTemplate(named name: String) {
        // Saved first, so the closing editor has nothing left that would make the file anew.
        // What could not be saved goes with it: the question said so (`hasUnsavedWords`).
        flushPendingEdits()
        guard let vault else { return }
        openEditors.letGo(name)
        do {
            try vault.deleteTemplate(named: name)
            unsavedTemplates.drop(name, in: vault.rootURL.path)
            storeUnsavedWords()
            refreshSnippets()
            if templateSelection == name { templateSelection = templates.first?.name }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// A template's words for its editor, read off the main thread.
    func readTemplate(named name: String) async -> TemplateRead {
        guard let vault else { return .unreadable }
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        let read = await AppModel.offMain { () -> TemplateRead in
            guard let own = try? Vault(rootURL: root, config: config) else { return .unreadable }
            return own.readTemplate(named: name)
        }
        // Not there, but iCloud has not said yet what is: never shown as empty.
        return read == .none && filesMayStillBeListed ? .coming : read
    }

    /// What became of a template's save.
    enum TemplateSaved: Equatable {
        case saved
        /// The file holds these words now; the editor shows them.
        case replaced(String)
        /// The template was gone; the typed words are in a template of this name now.
        case movedTo(String)
        /// Nothing was written, for this reason; the editor keeps its text.
        case failed(String)

        var isFailed: Bool {
            if case .failed = self { return true }
            return false
        }
    }

    /// `announce` is off while typing is being saved in the background: neither "Saved" nor a
    /// refusal interrupts him then. The editor shows a refusal as a quiet line.
    func saveTemplate(named name: String, text: String, startedFrom: String, announce: Bool = true) -> TemplateSaved {
        guard let vault else { return .failed("No folder of notes is open.") }
        do {
            let done = try vault.saveTemplate(named: name, text: text, startedFrom: startedFrom)
            refreshSnippets()
            switch done {
            case .saved:
                if announce { flash("Saved the \(name) template") }
                return .saved
            case .merged(let both):
                if announce { flash("Saved the \(name) template") }
                return .replaced(both)
            case .copied(let copy, let now):
                errorMessage = "The \(name) template was changed outside the app while you were editing it. Your version is saved as \u{201C}\(copy)\u{201D} next to it; the template now shows the other version."
                return .replaced(now)
            case .movedTo(let copy):
                errorMessage = "The \(name) template is no longer in your notes folder (it may have been removed or renamed on another device). What you typed is saved as \u{201C}\(copy)\u{201D}."
                return .movedTo(copy)
            }
        } catch {
            log("template \(name) not saved: \(error.localizedDescription)")
            if announce { errorMessage = "The \(name) template is not saved. \(error.localizedDescription) Your words are kept." }
            return .failed(error.localizedDescription)
        }
    }

    /// The editor of this template is closing: saved now, or kept for a later try.
    func saveClosingTemplate(_ words: UnsavedWords, by editor: UUID) {
        if words.root == vaultPath,
           !saveTemplate(named: words.place, text: words.text, startedFrom: words.startedFrom, announce: false).isFailed {
            releaseUnsaved(by: editor)
            return
        }
        let onDevice = keepUnsaved(words, forTemplateBy: editor)
        if words.root == vaultPath { sayKept(words.place, onDevice: onDevice) }
    }

    @discardableResult
    func keepUnsaved(_ words: UnsavedWords, forTemplateBy editor: UUID) -> Bool {
        unsavedTemplates.release(editor)
        unsavedTemplates.keep(words)
        return storeUnsavedWords()
    }

    func refreshSnippets() {
        // The stamp first, the files after it (`FilesStamp`): never the other way round.
        templatesStampRead = vault?.templatesStamp
        snippets = vault?.snippets() ?? []
        templates = vault?.templates() ?? []
        knownTags = vault?.knownTags() ?? []
        standardPlaceholders = vault?.areaStandardPlaceholders(among: templates) ?? []
        reasonPlaceholders = vault?.goalReasonPlaceholders(among: templates) ?? []
    }

    /// Build 337: a re-read of the notes reads the templates, the snippets and the unused tags
    /// again only when their files are not the ones read last time (every template was read in
    /// full three times at each of the sixty-odd re-reads). Everything that changes them here
    /// asks `refreshSnippets()` itself, as before.
    private func refreshSnippetsIfChanged() {
        guard vault?.templatesStamp != templatesStampRead else { return }
        refreshSnippets()
    }
    private var templatesStampRead: FilesStamp?

    /// Drops a snippet's lines into a note's Tasks, dates and answers filled in.
    func insert(_ snippet: Snippet, answers: [String: String], into path: String) {
        flushPendingEdits()
        guard var note = note(at: path) else { return }
        let lines = Snippets.filled(snippet, answers: answers)
        guard !lines.isEmpty else { return }
        note.appendTaskBlock(lines)
        guard save(note) else { return }
        flash("Added \u{201C}\(snippet.name)\u{201D}")
    }

    // MARK: The map's hand-placed boxes

    /// Where boxes have been parked, by note path. Unzoomed points from the top left.
    var pinnedMapPositions: [String: CGPoint] {
        var pinned: [String: CGPoint] = [:]
        for note in notes {
            guard let point = note.mapPosition else { continue }
            pinned[note.relativePath] = CGPoint(x: point.x, y: point.y)
        }
        return pinned
    }

    /// Parks a box, or takes the `map:` line out so the app places it again.
    func setMapPosition(_ note: Note, to point: CGPoint?) {
        flushPendingEdits()
        guard var updated = self.note(at: note.relativePath) else { return }
        if let point {
            updated.frontmatter.set("map", "\(Int(point.x.rounded())),\(Int(point.y.rounded()))")
        } else {
            guard updated.mapPosition != nil else { return }
            updated.frontmatter.remove("map")
        }
        guard save(updated.markingArranged()) else { return }
        reload()
    }

    /// Hands the whole map back to the automatic layout.
    func clearMapPositions() {
        flushPendingEdits()
        for note in notes where note.mapPosition != nil {
            guard var updated = self.note(at: note.relativePath) else { continue }
            updated.frontmatter.remove("map")
            _ = save(updated.markingArranged())
        }
        reload()
    }

    /// Points a note at the goal it serves (`goal:`), or clears the line.
    func setGoal(_ note: Note, to goal: Note?) {
        setLink("goal", on: note, to: goal)
    }

    /// Puts a project in an area (`area:`), or takes it out.
    func setArea(_ note: Note, to area: Note?) {
        setLink("area", on: note, to: area)
    }

    private func setLink(_ key: String, on note: Note, to target: Note?) {
        flushPendingEdits()
        guard var updated = self.note(at: note.relativePath),
              target?.relativePath != note.relativePath else { return }
        if let target {
            updated.frontmatter.set(key, target.displayTitle)
        } else {
            updated.frontmatter.remove(key)
        }
        guard save(updated) else { return }
        reload()
    }

    /// Rewrites a note's `tags:` line. The only thing in the app that writes it: until
    /// build 144 the Tags screen listed tags and nothing could add one, so the line had to be
    /// typed by hand. Typing it by hand still works — this writes the same line.
    func setTags(_ tags: [String], on note: Note) {
        flushPendingEdits()
        guard var updated = self.note(at: note.relativePath) else { return }
        let cleaned = TagName.cleaned(tags)
        // An empty list keeps the key and writes `tags:`, the convention the templates use,
        // rather than taking the line out of a note that had one.
        updated.frontmatter.set("tags", list: cleaned)
        guard save(updated) else { return }
        reload()
    }

    /// Adds the tag if the note lacks it, takes it away if it has it.
    func toggleTag(_ tag: String, on note: Note) {
        guard let clean = AppModel.cleanTag(tag) else { return }
        var tags = note.tags
        if let index = tags.firstIndex(where: { $0.lowercased() == clean.lowercased() }) {
            tags.remove(at: index)
        } else {
            tags.append(clean)
        }
        setTags(tags, on: note)
    }

    /// Every tag the app will offer: the ones in use, plus the ones made and not used yet.
    var allTagNames: [String] {
        var seen = Set<String>()
        var result: [String] = []
        for tag in index.allTags + knownTags where seen.insert(tag.lowercased()).inserted {
            result.append(tag)
        }
        return result.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    /// Every tag with its counts, the unused ones included so a tag you made is not invisible.
    func tagUses() -> [TagUse] {
        var uses = index.tagUses()
        let used = Set(uses.map { $0.tag.lowercased() })
        for tag in knownTags where !used.contains(tag.lowercased()) {
            uses.append(TagUse(tag: tag))
        }
        return uses.sorted { a, b in
            a.total == b.total
                ? a.tag.localizedCaseInsensitiveCompare(b.tag) == .orderedAscending
                : a.total > b.total
        }
    }

    /// Makes a tag without putting it on anything. It is remembered until it is used, and
    /// forgotten again the moment a note or a task carries it.
    func makeTag(_ raw: String) {
        guard let clean = AppModel.cleanTag(raw), let vault else { return }
        guard !allTagNames.contains(where: { $0.lowercased() == clean.lowercased() }) else {
            flash("#\(clean) already exists")
            return
        }
        // Build 414: said, not swallowed — the list may still be coming from iCloud.
        do {
            try vault.rememberTag(clean)
        } catch {
            errorMessage = "#\(clean) was not made: \(error.localizedDescription)"
            return
        }
        refreshSnippets()
        flash("Made #\(clean)")
    }

    /// Renames a tag everywhere, or removes it everywhere when `to` is nil.
    func changeTag(_ old: String, to new: String?) {
        flushPendingEdits()
        guard let vault else { return }
        // A note not here would keep the old tag while the message said every note was changed
        // (build 261, build 100's rule).
        if let reason = partVaultReason(for: "nothing was changed") {
            errorMessage = reason
            return
        }
        guard AppModel.cleanTag(old)?.lowercased() != Note.nextActionTag else {
            errorMessage = "#\(Note.nextActionTag) is how the app marks a next action. Renaming or removing it would break that."
            return
        }
        // Build 428: and `#milestone` puts a line into a project's Milestones.
        guard AppModel.cleanTag(old)?.lowercased() != Milestones.tag else {
            errorMessage = "#\(Milestones.tag) is how the app marks a milestone. Renaming or removing it would turn every milestone into a task."
            return
        }
        // `#waiting` has a meaning too (build 279): a tag-only waiting line would leave the Waiting
        // for list and could become a next action again.
        guard AppModel.cleanTag(old)?.lowercased() != WaitingFor.tag else {
            errorMessage = "#\(WaitingFor.tag) is how the app marks a line you are waiting on somebody for. Renaming or removing it would break the Waiting for list."
            return
        }
        // Round 350 (pick 44): `#easy`, `#medium` and `#hard` are the effort tags, with a row of
        // boxes in All actions of their own. Renaming one would split a task from its box.
        guard !TaskEnergy.isEnergyTag(old) else {
            errorMessage = "#\(AppModel.cleanTag(old) ?? old) is one of the three effort tags (easy, medium, hard). Renaming or removing it would break the Energy boxes in Actions."
            return
        }
        let target = new.flatMap(AppModel.cleanTag)
        if new != nil, target == nil { return }
        do {
            let result = try vault.changeTag(old, to: target)
            // Build 414: the list of tags made and not used yet is bookkeeping beside the
            // change itself. When it cannot be written (still coming from iCloud) the notes
            // are changed all the same, and he is told below instead of nothing being said.
            var listProblem: String?
            do {
                try vault.forgetTag(old)
                // Only worth remembering when nothing carried the old name: if notes were
                // written, the new name is in the vault already and needs no bookkeeping.
                if let target, result.saved.isEmpty { try vault.rememberTag(target) }
            } catch VaultError.listNotHereYet {
                listProblem = "The list of tags made and not used yet is still coming from iCloud and was left as it is."
            } catch {
                listProblem = "The list of tags made and not used yet could not be updated (\(error.localizedDescription))."
            }
            defer {
                if let listProblem {
                    log("tag list: \(listProblem)")
                    let own = errorMessage.flatMap { $0.hasPrefix("These notes could not be written") ? $0 + " " : nil }
                    errorMessage = (own ?? "The notes are changed. ") + listProblem
                }
            }
            reload()
            if result.isComplete {
                let where_ = result.saved.count == 1 ? "1 note" : "\(result.saved.count) notes"
                flash(target == nil ? "Removed #\(old) from \(where_)" : "Renamed #\(old) to #\(target!) in \(where_)")
            } else {
                errorMessage = "These notes could not be written and still have #\(old): " + result.failed.joined(separator: ", ")
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// A tag as it can be written in both places it is allowed: the `tags:` line and `#tag`
    /// on a task. No `#` **anywhere**, and no spaces — a tag with either could never be
    /// written on a task line, so "next week" becomes "next-week" rather than two half tags.
    ///
    /// Build 145 only stripped a *leading* `#`, so typing "Claude #Productivity" made the one
    /// tag "Claude-#Productivity", which the task parser can never match. Stripping every `#`
    /// is the only spelling that keeps the two ways of writing a tag interchangeable.
    /// Kept as a name the app's views already call. The rule itself lives in Core, where it
    /// can be tested (build 187, and build 146's note asking for exactly this).
    static func cleanTag(_ raw: String) -> String? { TagName.clean(raw) }

    /// Puts an area under another one, or takes it back out with nil.
    /// Areas only, one level: the note that becomes a parent loses any parent of its own.
    func setParent(_ note: Note, to parent: Note?) {
        flushPendingEdits()
        guard note.kind == .area, var updated = self.note(at: note.relativePath) else { return }
        if let parent {
            guard parent.kind == .area, parent.relativePath != note.relativePath else { return }
            updated.frontmatter.set("parent", parent.displayTitle)
            if var lifted = self.note(at: parent.relativePath), lifted.parent != nil {
                lifted.frontmatter.remove("parent")
                _ = save(lifted)
            }
        } else {
            updated.frontmatter.remove("parent")
        }
        guard save(updated) else { return }
        reload()
    }

    /// A note's own icon and the colour of its tile (build 274), written as `icon:` and
    /// `icon-colour:`. Both are the AMS-Icons package's own spellings, kept as text
    /// (`hand:bike`, `symbol:figure.run`, `blue`); Core decides what is written
    /// (`Note.settingIcon`, tested). Nil removes a line rather than writing it empty, and
    /// **setting or clearing an icon takes the old `emoji:` line away**: an icon replaces an
    /// emoji. The note is read back out of the model first (build 144), and the same choice
    /// again writes nothing: a save moves the file's date, clears the review's "no changes
    /// lately" and sends the note round iCloud for nothing (build 254's rule).
    ///
    /// **Projects, areas, goals (both kinds) and resources** (build 276), by `ParaKind.takesIcon`
    /// in Core, the same rule the **Icon…** button asks, so the button and this write cannot
    /// disagree (build 168). It reads `live.kind`, so a note in the Archive is refused: it keeps
    /// the icon it has and is not offered a new one. A work note is a resource by kind and is
    /// refused here, because it must gain no new door out of the work set (build 112).
    func setIcon(_ icon: String?, colour: String?, on note: Note) {
        flushPendingEdits()
        guard let live = self.note(at: note.relativePath), !isWorkNote(live) else { return }
        guard live.kind.takesIcon else { return }
        let updated = live.settingIcon(icon, colour: colour)
        guard updated != live else { return }
        guard save(updated) else { return }
        reload()
    }

    /// **Pinned notes** (build 393, his pick 2): `pinned: true` in the note's own settings block,
    /// decided by `PinRule` in Core. At most five; a sixth is refused with a word, not silently.
    var pinnedNotes: [Note] { PinRule.pinned(in: notes.filter { !isWorkNote($0) }) }

    func isPinned(_ note: Note) -> Bool {
        guard let live = self.note(at: note.relativePath) else { return false }
        return PinRule.isPinned(live)
    }

    func togglePin(_ note: Note) {
        flushPendingEdits()
        guard let live = self.note(at: note.relativePath), !isWorkNote(live) else { return }
        let makePinned = !PinRule.isPinned(live)
        if makePinned, !PinRule.canPin(in: notes.filter { !isWorkNote($0) }) {
            flash("\(PinRule.limit) notes are pinned. Unpin one first.")
            return
        }
        let updated = PinRule.setting(makePinned, on: live)
        guard updated != live else { return }
        guard save(updated) else { return }
        reload()
    }

    /// **Notebook** (build 343): the note's link to a Google notebook, written as `notebook:`.
    /// Core decides what is accepted (`NotebookLink.cleaned`) and what is written
    /// (`NotebookLink.setting`, tested); the same link again writes nothing. Nil removes it.
    func setNotebookLink(_ url: URL?, on note: Note) {
        flushPendingEdits()
        guard let live = self.note(at: note.relativePath) else { return }
        let updated = NotebookLink.setting(url, on: live)
        guard updated != live else { return }
        guard save(updated) else { return }
        reload()
        flash(url == nil ? "Notebook link removed." : "Notebook linked.")
    }

    #if os(macOS)
    /// **Send to notebook** on the Mac (build 343). There is no NotebookLM app on the Mac and
    /// Google lets no app add a source, so the note goes on the clipboard as plain text (the
    /// same words as Share… › As plain text) and the notebook opens in the browser, where
    /// **Add source › Copied text** takes it.
    func sendToNotebook(_ note: Note) {
        flushPendingEdits()
        guard let live = self.note(at: note.relativePath) else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(NoteShare.plainText(of: live.text), forType: .string)
        NSWorkspace.shared.open(NotebookLink.link(of: live) ?? NotebookLink.home)
        flash("Note copied. In the notebook, choose Add source, then Copied text, and paste.", seconds: 6)
    }
    #endif

    /// A project's own deadline, written as `due:`. Nothing in the app wrote that line before
    /// build 132, so the review's "past its due date" check had never once been able to fire
    /// and "due after its goal" would have been born dead.
    func setDeadline(_ note: Note, _ date: DateOnly?) {
        flushPendingEdits()
        guard var updated = self.note(at: note.relativePath) else { return }
        if let date {
            updated.frontmatter.set("due", date.description)
        } else {
            updated.frontmatter.remove("due")
        }
        guard save(updated) else { return }
        reload()
        // Build 368: a linked project's new deadline may mean the event moves too.
        askStewardMove(after: updated, newDue: date)
    }

    /// A goal's target date, written as `target:` (build 268). Before this build the line was
    /// written only when a goal was made, so a goal's date could not be moved from the app at
    /// all. Nil empties the line, as the goal template ships it. The note is read back out of
    /// the model first (build 144): a chip beside this one may have just saved it.
    func setTarget(_ note: Note, _ date: DateOnly?) {
        flushPendingEdits()
        guard let live = self.note(at: note.relativePath) else { return }
        let updated = GoalFields.settingTarget(date, on: live)
        // The same day again writes nothing (`setIcon`'s rule, build 254).
        guard updated != live else { return }
        guard save(updated) else { return }
        reload()
    }

    /// A goal with a date, moved between **This year** and **Long term** (build 276), written
    /// as `horizon:`. Until this build the line was written once, when the goal was made, though
    /// the Goals lists and the review read it. Core decides what is written
    /// (`Note.settingHorizon`, tested): an aspiration, any other kind of note and `.life` are
    /// refused there, so this function only has to find the live note.
    ///
    /// The note is read back out of the model first (build 144), and the same choice again
    /// writes nothing (`setTarget`'s rule, build 254). A work note gains no new door out of the
    /// work set (build 112).
    func setHorizon(_ horizon: GoalHorizon, on note: Note) {
        flushPendingEdits()
        guard let live = self.note(at: note.relativePath), !isWorkNote(live) else { return }
        let updated = live.settingHorizon(horizon)
        guard updated != live else { return }
        guard save(updated) else { return }
        reload()
    }

    /// What `setMeasure` answers when it did not write (review of 271): the measure is no
    /// longer the one the box opened on. `onFile` is what it says now; nil means it was removed.
    struct MeasureChangedMeanwhile: Equatable {
        let onFile: String?
    }

    /// A goal's measure, written as `measure:` (build 268): one line saying how you will know
    /// the goal is reached. **Nothing in the app wrote this line before**, though the Goals
    /// list, the chain and the goal's page all read it. Empty text empties the line.
    ///
    /// **`startedFrom` is the measure the box showed when it opened** (review of 271). When the
    /// note now holds another one — changed on the other device, or a newer copy from iCloud
    /// while the box stood open — nothing is written and the answer says what it is now; a
    /// second press then replaces it on purpose. The rule of `setWeekGoal` (264) and Close the
    /// day (261): a line he never saw is never replaced unseen. Nil means it was written, or
    /// that there was nothing to write.
    @discardableResult
    func setMeasure(_ text: String, on note: Note, startedFrom: String?) -> MeasureChangedMeanwhile? {
        flushPendingEdits()
        guard let live = self.note(at: note.relativePath) else { return nil }
        let value = GoalFields.cleaned(text)
        let wanted: String? = value.isEmpty ? nil : value
        let onFile: String? = live.measure
        if onFile != startedFrom && onFile != wanted {
            return MeasureChangedMeanwhile(onFile: onFile)
        }
        let updated = GoalFields.settingMeasure(text, on: live)
        guard updated != live else { return nil }
        guard save(updated) else { return nil }
        reload()
        return nil
    }

    func select(_ ref: TaskRef) {
        selectedNotePath = ref.notePath
    }

    // MARK: Daily notes

    var todayNote: Note? {
        guard let vault else { return nil }
        return note(at: vault.dailyNotePath(for: .today()))
    }

    /// The goal for a week (build 251), read from that week's note.
    func weekGoal(for week: WeekRef) -> String? {
        index.weekGoal(for: week)
    }

    /// Writes the goal for a week into its weekly note as `focus:`, or removes the line when
    /// the text is empty. **An empty goal never makes a weekly note**: asking nothing must not
    /// leave a file behind (the same rule as `planBlocks(for:)`, build 147).
    ///
    /// **Returns false when the goal could not be written** (build 261), so the box stays open
    /// with his words in it — likeliest when the week's note is still coming from iCloud.
    ///
    /// **`startedFrom` is the goal the box showed when he began typing** (review of 264). When
    /// the file now holds another one — written on the other device meanwhile, or arrived from
    /// iCloud while the box stood open — nothing is written and he is told what it says; a second
    /// **Done** then replaces it on purpose. The same rule build 261 gave Close the day: a line
    /// he never saw is never replaced unseen.
    @discardableResult
    func setWeekGoal(_ text: String, for week: WeekRef, startedFrom: String?) -> Bool {
        flushPendingEdits()
        guard let vault else { return false }
        let value = WeekGoal.cleaned(text)
        guard value != (weekGoal(for: week) ?? "") else { return true }
        let existed = vault.weeklyNoteExists(for: week)
        if value.isEmpty && !existed { return true }
        do {
            let note = try vault.weeklyNote(for: week)
            let onFile = WeekGoal.read(from: note)
            let wanted: String? = value.isEmpty ? nil : value
            // Only a note that was already there can hold a goal he never saw. One made a moment
            // ago carries whatever his Weekly template says, and that is not "your other device".
            if existed && onFile != startedFrom && onFile != wanted {
                let name = WeekLook.weekName(week, today: DateOnly.today())
                let what = onFile.map { "changed on your other device to \u{201C}\($0)\u{201D}" }
                    ?? "removed on your other device"
                errorMessage = "The goal for \(name) was \(what). Your words are still in the box. Done again puts yours in instead."
                reload()
                return false
            }
            let updated = WeekGoal.setting(value, on: self.note(at: note.relativePath) ?? note)
            guard save(updated) else { return false }
            reload()
            return true
        } catch {
            errorMessage = "Could not write the goal for the week: \(error.localizedDescription)"
            return false
        }
    }

    /// The day **Review done** was last pressed, on any device (round 8, build 315): the newest
    /// `review-done:` line in a weekly note.
    var lastWeeklyReview: DateOnly? { index.lastWeeklyReview() }

    /// **Review done**, at the end of the Weekly review: writes today into this week's note as
    /// `review-done:`. Makes the weekly note when there is none, because here he has said
    /// something. False when it could not be written, and the message says why.
    @discardableResult
    func markWeeklyReviewDone() -> Bool {
        flushPendingEdits()
        guard let vault else { return false }
        let today = DateOnly.today()
        guard lastWeeklyReview != today else { return true }
        do {
            let note = try vault.weeklyNote(for: WeekRef(containing: today))
            let updated = WeeklyReviewDone.setting(today, on: self.note(at: note.relativePath) ?? note)
            guard save(updated) else { return false }
            reload()
            return true
        } catch {
            errorMessage = "Could not write that the review is done: \(error.localizedDescription)"
            return false
        }
    }

    /// Shows the weekly note for a week, creating the file when it does not exist yet.
    func openWeeklyNote(for week: WeekRef) {
        guard let vault else { return }
        selectedWeek = week
        selectedDate = week.contains(selectedDate) ? selectedDate : week.monday
        do {
            let existed = vault.weeklyNoteExists(for: week)
            let note = try vault.weeklyNote(for: week)
            if !existed { reload() }
            selectedNotePath = note.relativePath
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Shows the daily note for a date, creating the file when it does not exist yet.
    func openDailyNote(for date: DateOnly) {
        guard let vault else { return }
        selectedDate = date
        selectedWeek = WeekRef(containing: date)
        selectedMonth = MonthRef(containing: date)
        do {
            let existed = vault.dailyNoteExists(for: date)
            let note = try vault.dailyNote(for: date)
            if !existed { reload() }
            selectedNotePath = note.relativePath
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: The day's plan

    /// The blocks in a day's `## Plan`. Empty when that daily note does not exist yet — asking
    /// for a plan must never write a file.
    func planBlocks(for day: DateOnly) -> [PlanBlock] {
        guard let vault, let note = note(at: vault.dailyNotePath(for: day)) else { return [] }
        return note.planBlocks
    }

    /// **Planned and worked** for a day (build 259): the blocks under `## Plan` beside the focus
    /// clock's lines under `## Worked`, both read from that daily note and never written.
    /// Empty when there is no daily note — asking must not make one. The tasks handed in are
    /// where work with no block finds its planned time: those finished today and every open
    /// one, since **Focus on this** can start on any of them. None when **Use task times** is
    /// off, so a hidden `~45m` does not appear here either.
    func plannedAndWorked(on day: DateOnly) -> PlannedAndWorked {
        guard let vault, let note = note(at: vault.dailyNotePath(for: day)) else {
            return PlannedAndWorked(blocks: [], worked: [])
        }
        let worked = note.workedSpans
        var tasks: [TaskItem] = []
        // The whole vault is read only when there is work to find a time for.
        if usesTaskTimes, !worked.isEmpty {
            let refs = index.tasksCompleted(on: day) + index.openTasks()
            tasks = refs.map(\.task)
        }
        return PlannedAndWorked(blocks: note.planBlocks, worked: worked, tasks: tasks)
    }

    /// True while iCloud has not sent that day's note to this device yet: its plan and its
    /// worked lines cannot be read, which is not the same as there being none (build 100).
    func dailyNoteIsWaitingForCloud(_ day: DateOnly) -> Bool {
        guard let vault else { return false }
        return notesWaitingForCloud.contains(vault.dailyNotePath(for: day))
    }

    /// The same question for a week's note, which holds the week's goal (build 263's review).
    func weeklyNoteIsWaitingForCloud(_ week: WeekRef) -> Bool {
        guard let vault else { return false }
        return notesWaitingForCloud.contains(vault.weeklyNotePath(for: week))
    }

    /// Rewrites a day's plan, making the daily note if there is none yet. This is the only
    /// place a plan is written; everything else goes through it.
    ///
    /// **Returns whether the plan was written** (build 261): a day's note still coming from
    /// iCloud is no longer waited for, so callers must not carry on — copy a block to Apple
    /// Calendar, say "Block removed" — as if it had been.
    @discardableResult
    func savePlan(_ blocks: [PlanBlock], for day: DateOnly) -> Bool {
        flushPendingEdits()
        guard let vault else { return false }
        do {
            let existed = vault.dailyNoteExists(for: day)
            let note = try vault.dailyNote(for: day)
            guard save(note.settingPlanBlocks(blocks)) else { return false }
            if !existed { reload() }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: Looking back on a day

    /// The line he wrote about a day, or an empty string.
    ///
    /// **Never writes.** Asking what a day says must not bring a daily note into being, which is
    /// the same rule `planBlocks(for:)` follows.
    func lookingBack(for day: DateOnly) -> String {
        guard let vault, let note = note(at: vault.dailyNotePath(for: day)) else { return "" }
        return note.lookingBack
    }

    /// Writes it, and makes the daily note only when there is something to write.
    ///
    /// Pressing **Done** in `CloseDayView` without typing anything must not leave a file behind,
    /// so nothing to say plus no note yet is simply nothing to do. Writing the same words twice
    /// is nothing to do either: `save` would otherwise stamp the file and send it round iCloud
    /// for no change at all.
    ///
    /// **Returns the reason when the words could not be written** (build 261), and nil when they
    /// were, or there was nothing to write. **Close the day** then stays open with the reason
    /// inside it, so what he typed is not thrown away — likeliest when the evening reminder
    /// starts the app and today's note has not come from iCloud yet.
    ///
    /// `shown` is what the field was filled with when the sheet opened. **A line on file that
    /// differs from it is never replaced or removed unseen** (build 261's review): with today's
    /// note still coming from iCloud the field opens empty, and the line may have been written on
    /// the other device. It is kept, and his new words go below it.
    func saveLookingBack(_ text: String, for day: DateOnly, shown: String) -> String? {
        flushPendingEdits()
        guard let vault else { return nil }
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let before = shown.trimmingCharacters(in: .whitespacesAndNewlines)
        // Nothing typed and nothing shown: nothing to write, even while the note is still coming.
        guard !clean.isEmpty || !before.isEmpty else { return nil }
        let existed = vault.dailyNoteExists(for: day)
        guard !clean.isEmpty || existed else { return nil }
        do {
            let note = try vault.dailyNote(for: day)
            let onFile = note.lookingBack
            // The rule for a line he never saw is `DayLog.words` (Core, tested), shared with
            // the week's line since build 272.
            let words = DayLog.words(typed: clean, shown: before, onFile: onFile)
            guard onFile.trimmingCharacters(in: .whitespacesAndNewlines)
                    != words.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
            guard save(note.settingLookingBack(words)) else {
                return "Your words could not be saved. They are still here; press Done to try again."
            }
            if !existed { reload() }
            return nil
        } catch VaultError.notDownloadedYet {
            return "Today's note is still coming from iCloud. Your words are still here; press Done again in a moment."
        } catch {
            return error.localizedDescription
        }
    }

    // MARK: Looking back on a week (build 272)

    // Reading the line needs no function here: step 7 reads it with the rest of the week, in
    // `WeekLook.line` (Core, tested), which never writes — asking what a week says must not
    // bring a weekly note into being, the rule `lookingBack(for:)` follows for a day.

    /// Writes it, in the week's note under `## Looking back`, **after** the template's own
    /// `## Review` and its two questions, which are never touched. The same three rules as
    /// `saveLookingBack(_:for:shown:)`, because it is the same line in another kind of note:
    /// - **Words for nothing make no note.** Nothing to say and no weekly note yet is nothing to
    ///   do, and writing the same words twice is nothing to do either.
    /// - **A line on file that `shown` did not hold is never replaced or removed unseen**
    ///   (`DayLog.words`, Core, tested): it is kept and his new words go below it.
    /// - **The reason comes back when the words could not be written**, and nil otherwise, so
    ///   the box stays open with his words and says why — likeliest when the week's note is
    ///   still coming from iCloud (build 238: a screen's messages stay on that screen).
    ///
    /// **An older week's note is made if it is missing, but only when there are words.** That is
    /// what pressing ‹ in step 7 and writing a line there means.
    func saveLookingBack(_ text: String, forWeek week: WeekRef, shown: String) -> String? {
        flushPendingEdits()
        guard let vault else { return nil }
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let before = shown.trimmingCharacters(in: .whitespacesAndNewlines)
        // Nothing typed and nothing shown: nothing to write, even while the note is still coming.
        guard !clean.isEmpty || !before.isEmpty else { return nil }
        let existed = vault.weeklyNoteExists(for: week)
        guard !clean.isEmpty || existed else { return nil }
        do {
            let note = try vault.weeklyNote(for: week)
            let onFile = note.lookingBack
            let words = DayLog.words(typed: clean, shown: before, onFile: onFile)
            guard onFile.trimmingCharacters(in: .whitespacesAndNewlines)
                    != words.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
            // `save` loads the notes again by itself when the note is one it did not have yet.
            guard save(note.settingLookingBack(words)) else {
                return "Your words could not be saved. They are still here; press Done to try again."
            }
            return nil
        } catch VaultError.notDownloadedYet {
            let name = WeekLook.weekName(week, today: DateOnly.today())
            return "The note for \(name) is still coming from iCloud. Your words are still here; press Done again in a moment."
        } catch {
            return error.localizedDescription
        }
    }

    // MARK: First for tomorrow (build 236)

    /// The actions marked **First** in **Close the day**, read from the vault. Read again each
    /// time one of the two screens opens, so a mark made on the other device is seen.
    @Published private(set) var firstPicks = FirstPicks()

    func loadFirstPicks() {
        firstPicks = vault?.firstPicks() ?? FirstPicks()
    }

    // MARK: Picking on Today (build 335)

    /// **Start turns Today into picking** (build 335, his pick 3): the day the Start button was
    /// pressed on, or nil. Until 334 Start the day was a second page (a sheet); now Today's own
    /// list carries the Pick buttons while this is today (`TodayPicking.isOn`, Core, tested).
    @Published private(set) var pickingDay: DateOnly?
    /// What is picked, by `TodayPicking.key`. Kept here, not in the view, so the picks are still
    /// there after a look at another section or a note.
    @Published var todayPicks: Set<String> = []

    var isPickingToday: Bool { TodayPicking.isOn(since: pickingDay, today: .today()) }

    /// The Start button on Today's band. Picks left from an earlier day are dropped.
    func startPicking() {
        guard vault != nil else { return }
        loadFirstPicks()
        if !isPickingToday { todayPicks = [] }
        pickingDay = .today()
    }

    /// **Done** on the strip, the plan button, Start pressed again, Escape on the Mac.
    func stopPicking() {
        pickingDay = nil
        todayPicks = []
    }

    /// What used to open the Start the day page — Siri's **Start the Day** and a press on the
    /// morning reminder — now opens Today with picking on. A place, not a sheet, so it never
    /// has to wait for an open sheet to close.
    func openStartTheDay() {
        onceOpen {
            guard self.vault != nil else { return }
            self.openSection(.today)
            self.startPicking()
        }
    }

    /// Marks or unmarks one action for a day, and forgets the days that are over.
    func toggleFirst(_ ref: TaskRef, on day: DateOnly) {
        guard let vault else { return }
        do {
            // Build 414: from the list as it is on disk; refused while it is still coming
            // from iCloud, so the other device's marks are not written over.
            var picks = try vault.firstPicksForChange()
            picks.toggle(ref, on: day)
            picks.dropDays(before: DateOnly.today())
            try vault.saveFirstPicks(picks)
            firstPicks = picks
        } catch {
            errorMessage = "Could not keep the mark: \(error.localizedDescription)"
        }
    }

    @discardableResult
    func addPlanBlock(_ block: PlanBlock, on day: DateOnly) -> Bool {
        savePlan(planBlocks(for: day) + [block], for: day)
    }

    /// **Start the day** (build 233): the actions he picked become plan blocks in the free time
    /// left today, earliest first, and the answer is how many fitted. Each block is as long as
    /// its task's time since build 249 (`planLength(of:)`); a block that does not fit is left
    /// out without stopping the shorter ones after it.
    ///
    /// Free means clear of the plan's own blocks, of the calendar's timed events and, since
    /// build 277, of the day's other tasks that have a time of day (a call at 14:00 keeps its
    /// hour); all-day events take no hours. The search starts now, not at the top of the day — a
    /// block placed at 09:00 when it is already 11:00 would be a plan for a morning that has
    /// gone. **A picked task that has a time of day is placed at that time when it is free**
    /// (`DayPlan.starts(for:…)`, Core, tested), and its own hour is left out of the busy list,
    /// or it would be in its own way. One write for all of them, through `savePlan`, so the daily
    /// note is touched once.
    ///
    /// Nil when the plan could not be written (build 425): the message then says why, and it is
    /// not "nothing fitted".
    @discardableResult
    func planActions(_ refs: [TaskRef], on day: DateOnly) -> Int? {
        let wanted = refs.compactMap { ref -> (title: String, wish: PlanWish)? in
            let title = planBlockTitle(from: ref.task)
            guard !title.isEmpty else { return nil }
            return (title, PlanWish(length: planLength(of: ref.task), at: ownMinute(of: ref.task, on: day)))
        }
        guard !wanted.isEmpty, day.date() != nil else { return 0 }
        let existing = planBlocks(for: day)
        let starts = DayPlan.starts(for: wanted.map { $0.wish }, from: planningStart(on: day),
                                    until: 24 * 60, busy: planningBusy(on: day, excluding: refs))
        var added: [PlanBlock] = []
        for (item, start) in zip(wanted, starts) {
            guard let start else { continue }
            added.append(PlanBlock(start: start, end: start + item.wish.length, title: item.title))
        }
        guard !added.isEmpty else { return 0 }
        guard savePlan(existing + added, for: day) else { return nil }
        return added.count
    }

    /// **Build 249: a block is as long as its task's time**, one hour when it has none or when
    /// **Use task times** is off (the length every block had from build 233 to 248).
    func planLength(of task: TaskItem) -> Int {
        guard usesTaskTimes, let minutes = task.minutes else { return 60 }
        return minutes
    }

    /// Settings › Tasks › **Use task times** (build 248), read where no view can hand it in.
    var usesTaskTimes: Bool {
        UserDefaults.standard.object(forKey: TaskTimeSetting.key) as? Bool ?? true
    }

    /// Settings › **Working day ends**, minutes since midnight. 16:00 unless he changed it.
    /// **A measure, never a wall** (build 249): blocks still go into the evening, because he
    /// keeps his leisure tasks here as well.
    var workdayEnds: Int {
        UserDefaults.standard.object(forKey: WorkdaySetting.key) as? Int ?? WorkdaySetting.defaultEnd
    }

    /// Where planning starts on a day: 06:00, or now when the day is today — a block placed at
    /// 09:00 when it is already 11:00 would be a plan for a morning that has gone.
    func planningStart(on day: DateOnly) -> Int {
        var from = 6 * 60
        if day == DateOnly.today() {
            let now = Calendar.current.dateComponents([.hour, .minute], from: Date())
            from = max(from, (now.hour ?? 0) * 60 + (now.minute ?? 0))
        }
        return from
    }

    /// What is already taken on a day, in minutes since midnight: the plan's blocks and the
    /// timed calendar events. **One list for placing and for adding up** (build 249), so the
    /// sum in **Start the day** and where **Plan** puts the blocks cannot disagree.
    ///
    /// **Build 277: the day's tasks with a time of day are busy too**, each for its own length
    /// (`TimedTask.span`, half an hour when it has none), so **Start the day** never puts a block
    /// over a call. `excluding` holds the tasks being placed right now: a picked task's own hour
    /// is not busy, or it could never go where it is due, and the sum would count it twice.
    func planningBusy(on day: DateOnly, excluding picked: [TaskRef] = []) -> [Range<Int>] {
        var busy = planBlocks(for: day).map { $0.start..<max($0.start + 1, $0.end) }
        busy.append(contentsOf: timedEventSpans(on: day).map { $0.start..<max($0.start + 1, $0.end) })
        busy.append(contentsOf: index.timedTaskRanges(on: day, usesTaskTimes: usesTaskTimes,
                                                      excluding: Set(picked.map { $0.id })))
        return busy
    }

    /// The minute a task is due on this day, or nil when it has no time of day or is due on
    /// another day. Only a task due **on the day being planned** is placed at its time.
    private func ownMinute(of task: TaskItem, on day: DateOnly) -> Int? {
        guard task.dueDate == day, let time = task.dueTime else { return nil }
        return time.minutesSinceMidnight
    }

    /// The day's timed calendar events as minutes since midnight, cut to the day (build 273):
    /// **where an event is turned into minutes for the widget and the planning sum**. Placing
    /// blocks (`planningBusy`) and the **Today's plan** widget both read events through it, so
    /// a block can never land on a meeting the widget draws somewhere else. All-day events take
    /// no hours and are left out.
    ///
    /// **The cut itself is `EventDaySpan` in Core** (build 276, tested), and the **Plan** screen's
    /// Calendar lane and the Calendar section's day use the same type. Until then only this
    /// function made the cut, and the two day views drew an event from yesterday at its start
    /// time today (one rule, build 168). An event that started yesterday starts at 0; one that
    /// ends tomorrow ends at 24:00; minutes are the clock's own (build 238).
    func timedEventSpans(on day: DateOnly) -> [WidgetSnapshot.Span] {
        var spans: [WidgetSnapshot.Span] = []
        for event in events(on: day) where !event.isAllDay {
            let cut = EventDaySpan(start: event.start, end: event.end, on: day)
            spans.append(WidgetSnapshot.Span(title: event.title, start: cut.startMinute,
                                             end: max(cut.startMinute + 1, cut.endMinute)))
        }
        return spans
    }

    /// The sum at the foot of **Start the day** (build 249).
    func dayFit(for refs: [TaskRef], on day: DateOnly) -> DayFit {
        let picked = refs.reduce(0) { $0 + planLength(of: $1.task) }
        return DayFit(picked: picked, from: planningStart(on: day), workdayEnds: workdayEnds,
                      busy: planningBusy(on: day, excluding: refs))
    }

    /// False when it is still there; the message says why.
    @discardableResult
    func removePlanBlock(_ block: PlanBlock, on day: DateOnly) -> Bool {
        flushPendingEdits()
        guard let blocks = planBlocks(for: day).removing(block) else {
            errorMessage = PlanBlockWords.changedMeanwhile
            return false
        }
        let event = calendarBlock(for: block, on: day)
        guard savePlan(blocks, for: day) else { return false }
        // The tick said "this block is also in Apple Calendar". With the block gone there is
        // nothing for the event to be, so it goes too.
        if let event {
            // Build 425: said when it has happened. It was said before the event was looked for.
            Task {
                let gone = await deleteTimeBlock(event, saysNotFound: false)
                await loadPlanLinks(for: day)
                switch gone {
                case true?: flash("Block removed, and from Apple Calendar")
                case false?: flash("Block removed. Its event was not found in Apple Calendar.")
                case nil: flash("Block removed. Its event is still in Apple Calendar.")
                }
            }
        } else {
            flash("Block removed")
        }
        return true
    }

    /// Build 425: `previous` is the block as he saw it, found again by its words and times.
    private func replacePlanBlock(_ previous: PlanBlock, with block: PlanBlock, on day: DateOnly) -> Bool {
        flushPendingEdits()
        guard let blocks = planBlocks(for: day).changing(previous, to: block) else {
            errorMessage = PlanBlockWords.changedMeanwhile
            return false
        }
        return savePlan(blocks, for: day)
    }

    /// Saves a block from the planner's sheet and settles its Apple Calendar copy in the same
    /// breath. `previous` is nil for a new block, and `wanted` is where the tick was left.
    ///
    /// **One sequential place, deliberately.** The tie to an event is the block's day, start and
    /// title, so moving a block rewrites the key: a separate "save the block" and "untick the
    /// box" would race, and whichever ran second would look for a key the other had just
    /// changed. Here the event is found first, against the block as it still is.
    ///
    /// `written` is told whether the note took the block, before Apple Calendar is asked: the
    /// sheet closes only then (build 425).
    func savePlanBlock(_ block: PlanBlock, on day: DateOnly, replacing previous: PlanBlock?, inAppleCalendar wanted: Bool,
                       written told: (Bool) -> Void = { _ in }) async {
        let event = previous.flatMap { calendarBlock(for: $0, on: day) }
        let written = previous.map { replacePlanBlock($0, with: block, on: day) } ?? addPlanBlock(block, on: day)
        told(written)
        // No calendar write or delete for a block the note did not take (build 261).
        guard written else { return }
        if wanted {
            await putInAppleCalendar(block, on: day, replacing: event)
        } else if let event {
            await deleteTimeBlock(event)
            await loadPlanLinks(for: day)
        }
    }

    // MARK: A plan block in Apple Calendar

    /// The blocks PARAGON wrote to Apple Calendar, by the day they are on. Its own store, not
    /// `timeBlocks`: that one covers a week back to 60 days ahead, and the planner can be
    /// standing on any day at all.
    @Published private(set) var planBlocksInCalendar: [DateOnly: [TimeBlock]] = [:]

    func loadPlanLinks(for day: DateOnly) async {
        guard await ensureCalendarAccess() else { return }
        let found = calendarStore.timeBlocks(on: day).filter { PlanBlockLink.key(inNotes: $0.notes) != nil }
        if planBlocksInCalendar[day] != found { planBlocksInCalendar[day] = found }
    }

    /// The event this block was copied into, or nil when it is only in the note.
    func calendarBlock(for block: PlanBlock, on day: DateOnly) -> TimeBlock? {
        planBlocksInCalendar[day]?.first { PlanBlockLink.belongs($0.notes, to: block, on: day) }
    }

    func isInAppleCalendar(_ block: PlanBlock, on day: DateOnly) -> Bool {
        calendarBlock(for: block, on: day) != nil
    }

    /// Puts one block into Apple Calendar, or takes it out again. Nothing else about a plan
    /// ever leaves PARAGON; this is the one way out, and he asks for it a block at a time.
    func setInAppleCalendar(_ wanted: Bool, for block: PlanBlock, on day: DateOnly) async {
        let existing = calendarBlock(for: block, on: day)
        if wanted {
            await putInAppleCalendar(block, on: day, replacing: existing)
        } else if let existing {
            await deleteTimeBlock(existing)
            await loadPlanLinks(for: day)
        }
    }

    /// Writes the event. `replacing` keeps the same event when the block has been moved or
    /// renamed, so the one in Apple Calendar follows the plan rather than being left behind.
    private func putInAppleCalendar(_ block: PlanBlock, on day: DateOnly, replacing existing: TimeBlock?) async {
        guard let start = minutesIntoDay(day, minutes: block.start),
              let end = minutesIntoDay(day, minutes: block.start + block.minutes) else { return }
        await saveTimeBlock(replacing: existing,
                            title: block.title,
                            start: start,
                            end: end,
                            notes: PlanBlockLink.notes(for: block, on: day),
                            calendarID: nil)
        await loadPlanLinks(for: day)
    }

    private func minutesIntoDay(_ day: DateOnly, minutes: Int) -> Date? {
        guard let midnight = day.date() else { return nil }
        return Calendar.current.date(byAdding: .minute, value: minutes, to: midnight)
    }

    /// What the planner offers on the right: what is due on or before the day, then the next
    /// actions that are not already in that list.
    /// **Moved into Core in build 174** (`NoteIndex.actionsForPlanning(on:)`) so the planner's
    /// Actions column and the iPhone widget ask the question once. This stays as the way the
    /// app says it, and is the only caller inside the app.
    func actionsForPlanning(on day: DateOnly) -> [TaskRef] {
        index.actionsForPlanning(on: day)
    }

    /// Follows a `[[wikilink]]` or `related:` reference. Unknown titles become a new resource note.
    func open(reference: String) {
        // Preview and the editor must answer a link the same way: follow it, or offer to
        // make the note. Until build 118 this branch made a Resource without asking.
        if let path = selectedNotePath {
            openWikiLink(reference, from: path)
        } else if let target = index.note(matching: reference) {
            show(target)
        }
    }

    /// Navigates the way two clicks would: the section changes first, and the note is
    /// selected once the list for that section is on screen. Changing both in one
    /// pass from inside the detail column is what scrambled the window.
    func show(_ note: Note) {
        show(section: sidebarSection(for: note), notePath: note.relativePath)
    }

    /// A section the phone should push, and how many times it has been asked for.
    ///
    /// **A count, never a latch.** The Mac's three columns watch `section`, so setting it is
    /// the whole job there. On the phone a screen exists only once it has been pushed, and a
    /// flag that is only ever set once fires the first time and then sits there — exactly the
    /// fault build 122 found with `workRevealed`, where the second long press did nothing.
    struct SectionRequest: Equatable {
        var section: SidebarSection
        var count: Int
    }

    /// Set only by `openSection` (`AppModelNavigation.swift`).
    @Published var sectionRequest = SectionRequest(section: .inbox, count: 0)

    /// Round 8 (build 315): **Find in Note** was asked for from the Mac's menu (⌘F). A count,
    /// never a latch, like `sectionRequest`; the open note's screen hears it and shows the bar.
    @Published var findInNoteRequests = 0

    /// How often **Week** was pressed on the iPhone's Plan tab (build 312). The week slides in
    /// inside that tab (`PhoneStack` watches the count), so planning never leaves Plan.
    @Published private(set) var planWeekRequests = 0

    /// The week of this day, shown inside the Plan tab. iPhone only; the Mac opens Calendar.
    func openPlanWeek(for day: DateOnly) {
        selectedWeek = WeekRef(containing: day)
        planWeekRequests += 1
    }

    /// **Next free time** for one action (build 312): a plan block in the first gap of the day
    /// that holds it, by the same start and the same busy list **Start the day** uses. Answers
    /// the slot, or nil when the day has no room left — then nothing is written.
    /// Round 352: looked for inside Settings › **Working day ends** first (`DayPlan.nextFreeSlot`),
    /// and the slot says when it runs past it. `written` is false when the plan could not be saved.
    func planAtNextFreeTime(_ ref: TaskRef, on day: DateOnly) -> (slot: DayPlan.FreeSlot?, written: Bool) {
        let title = planBlockTitle(from: ref.task)
        guard !title.isEmpty else { return (nil, false) }
        let length = planLength(of: ref.task)
        guard let slot = DayPlan.nextFreeSlot(length: length, from: planningStart(on: day), workdayEnds: workdayEnds,
                                              busy: planningBusy(on: day, excluding: [ref])) else { return (nil, false) }
        return (slot, addPlanBlock(PlanBlock(start: slot.start, end: slot.start + length, title: title), on: day))
    }

    func show(section target: SidebarSection, notePath: String?) {
        afterUpdate {
            if self.section != target { self.section = target }
            self.afterUpdate {
                if self.selectedNotePath != notePath { self.selectedNotePath = notePath }
            }
        }
    }

    // MARK: The focus timer (build 256)

    /// The one session running on this device, or nil. Kept in the settings rather than the
    /// vault: a clock is about where he is, and only the finished lines under `## Worked` are
    /// his notes. Saved on every change, so closing the app never loses it — the drawing's
    /// test was exactly that: "Start a timer, close the app, open it again."
    @Published private(set) var focus: FocusSession? {
        didSet {
            if focus == nil {
                stopQuestionWaiting = false
                // Review of 410: nothing runs any more, so there is nothing to ask about.
                if clockWaiting != nil { clockWaiting = nil }
                if pomodoroWaiting != nil {
                    pomodoroWaiting = nil
                    flashAdding("No Pomodoro was started.")
                }
            }
            saveFocus()
            focusChanged()
        }
    }

    #if os(macOS)
    /// The running clock in the Mac's menu bar (build 257).
    private lazy var focusStatusItem = FocusStatusItem(model: self)
    /// Opens a fresh main window, for **Show PARAGON** in the menu bar clock's menu when the
    /// main window has been closed with \u{2318}W (build 257's review): activating the app alone
    /// never makes one. Handed in by `ContentView`, which can read `openWindow`.
    var openMainWindow: (() -> Void)?
    #endif

    /// **Stop** was pressed while another screen was open as a sheet — possible from the Mac's
    /// menu bar since build 257, where nothing covers the button. Swapping that screen for the
    /// stop question would throw away what was typed there, so the clock is stopped and the
    /// question waits for that screen to close (build 257's review).
    private var stopQuestionWaiting = false

    /// True while the stop question is open or waiting to open. The clock is stopped then, and
    /// **Pause** / **Go on** do nothing.
    var focusQuestionPending: Bool {
        activeSheet == .focusStop || stopQuestionWaiting
    }

    /// The screen a reminder asked for while it could not open (builds 257 and 270): the focus
    /// clock's question was open or waiting, or another screen was open as a sheet — **New
    /// Note**, say, with words typed in it. It opens a turn after that screen closes, rather than
    /// swapping it away (**Wait**, on the plan page he read): a sheet swapped for another throws
    /// away what was typed in it, and in a single update it is the change iOS has crashed on
    /// before (builds 232, 246). One slot: a second press, before the first was answered, waits
    /// in its place.
    ///
    /// **Build 257 called this `closeDayAfterFocusQuestion`**, a Bool for one screen. It holds
    /// the screen now, because the morning reminder asks for **Start the day** through the same
    /// path (`ContentView.answerReminder(opening:)`).
    private var waitingScreen: AppSheet?
    /// Build 425: the page he asked for himself while another was open (`openAsked`). A slot of
    /// its own, so it never takes the place of a waiting reminder; it opens after that one.
    private var askedPage: (sheet: AppSheet, preset: NewNotePreset?)?

    /// Build 375: a press of Record a Thought puts a waiting check card away; it comes back
    /// after the recording.
    func dropWaitingVoiceCheck() {
        if waitingScreen == .voiceCheck { waitingScreen = nil }
    }

    /// What `ContentView.answerReminder(opening:)` calls when the screen cannot open now.
    func openWhenFree(_ sheet: AppSheet) {
        waitingScreen = sheet
        // Nothing is open after all (it closed in the same turn): the usual turn later.
        openWaitingScreen()
    }

    /// A turn after a sheet closes, and after a waiting stop question has had its turn: the
    /// stop question is queued first, so when it opens this finds a sheet and waits again.
    private func openWaitingScreen() {
        // Not while the question "What is next for this goal?" is up either (build 271): it
        // is a dialog at the window's root, and a sheet opened over it is two presentations at
        // once. Closing the question calls this again (`whatNext`'s `didSet`).
        guard activeSheet == nil, whatNext == nil, stewardDone == nil,
              waitingScreen != nil || askedPage != nil else { return }
        afterUpdate {
            guard self.activeSheet == nil, self.whatNext == nil, self.stewardDone == nil else { return }
            guard let sheet = self.waitingScreen else {
                guard let asked = self.askedPage else { return }
                self.askedPage = nil
                // Quick capture works without a folder: its words are kept until one is open.
                guard self.vault != nil || asked.sheet == .quickCapture else { return }
                if let preset = asked.preset { self.newNotePreset = preset }
                self.activeSheet = asked.sheet
                return
            }
            // Cleared before the vault check: a press that can no longer be answered (the vault
            // was closed meanwhile) is dropped, never left to open a screen hours later.
            self.waitingScreen = nil
            guard self.vault != nil else { return self.openWaitingScreen() }
            self.activeSheet = sheet
        }
    }

    /// Build 425: a page asked for from outside the open one (⌘N, ⇧⌘N, the capture button of
    /// Control Center). It never takes the place of an open page, whose words would be lost: it
    /// opens when that one closes. `preset` is handed over only when it opens.
    func openAsked(_ sheet: AppSheet, preset: NewNotePreset? = nil) {
        if activeSheet == sheet { return }
        guard activeSheet != nil || focusQuestionPending || whatNext != nil || stewardDone != nil else {
            if let preset { newNotePreset = preset }
            activeSheet = sheet
            return
        }
        askedPage = (sheet, preset)
        openWaitingScreen()
        flash("It opens when this page is closed.")
    }

    /// **What is next for this goal?** (build 271): the question asked when a project ends and
    /// its goal is left with nothing working on it. Set only by `askWhatNext(afterEnding:)`,
    /// a turn after a status was saved, and cleared by the dialog (`WhatNextDialog`). While it
    /// is set a reminder's press waits (`ContentView.answerReminder(opening:)`), and closing it
    /// gives that press its turn.
    @Published var whatNext: WhatNextQuestion? {
        didSet { openWaitingScreen() }
    }

    // Build 368: the link to Finance Steward (`StewardBridge368.swift`).
    /// The keychain bridge (memory only in a test run) and what was last written to it.
    let stewardState = StewardBridgeState()
    /// Steward's event list as it was last read; nil until Steward has written one on this device.
    @Published var stewardEvents: EventBridge.EventList?
    /// Steward's list is there, in a newer form than this build reads: PARAGON needs the update.
    @Published var stewardNeedsNewerParagon = false

    // Build 369: the "Training:" line on Today (`TrainingReader.swift`, rules in Core `TrainingToday`).
    /// Where Triathlon Training's note is read from (memory only in a test run).
    let trainingSource: TrainingSource = TrainingReader.make()
    /// What Today shows after "Training: "; nil = no line at all.
    @Published private(set) var trainingLine: TrainingToday.Line?

    /// Reads the note OFF the main thread (the keychain can be slow) and publishes only a change.
    func refreshTraining() {
        let source = trainingSource
        Task.detached(priority: .utility) { [weak self] in
            let line = TrainingToday.line(fromCopies: source.read(), today: DateOnly.today().description, now: Date())
            await self?.publishTraining(line)
        }
    }

    private func publishTraining(_ line: TrainingToday.Line?) {
        if trainingLine != line { trainingLine = line }
    }
    /// "<event> is finished in Steward. Mark the project done?"
    @Published var stewardDone: StewardDoneQuestion? {
        didSet { openWaitingScreen() }
    }
    /// "Move the event in Steward to start on <day> too?"
    @Published var stewardMove: StewardMoveQuestion?

    /// What the New Note sheet starts with, handed over by **Add a project…** in the question
    /// above. **A plain variable, not `@Published`** (the plan's own correction): the sheet reads
    /// it once in `onAppear` through `takeNewNotePreset()` and clears it, and clearing a
    /// published value from inside a view's lifecycle is a publish during a view update, the
    /// fault `afterUpdate` exists for.
    var newNotePreset: NewNotePreset?

    /// What Quick capture starts with, handed over by an empty screen's button such as
    /// **Make a line wait…** (round 8, build 315). Plain for the same reason as the one above.
    var capturePreset: String?

    private func askWaitingStopQuestion() {
        guard activeSheet == nil, stopQuestionWaiting else { return }
        stopQuestionWaiting = false
        // A turn later, never in the update that closed the other sheet (build 246).
        afterUpdate {
            guard self.activeSheet == nil, let session = self.focus, session.isPaused else { return }
            self.activeSheet = .focusStop
        }
    }

    /// Everything outside the window that follows the clock (build 257): the notice when the
    /// planned time is up, and on the Mac the clock in the menu bar. Both are planted again from
    /// the session's dates on every change, so they can never disagree with the bar.
    private func focusChanged() {
        FocusNotice.plan(for: focus) { [weak self] message in
            guard let self else { return }
            // Added to a message already on screen ("12 min on … written under Worked."), never
            // put in its place (build 257's review).
            if let shown = self.lastCaptureMessage {
                self.flashKeepingUndo(shown + " " + message)
            } else {
                self.flash(message)
            }
        }
        #if os(macOS)
        focusStatusItem.show(focus)
        #endif
        // Build 317: and the iPhone's Lock Screen and Dynamic Island.
        syncFocusActivity()
    }

    private static let focusKey = "focusSession"

    /// Why the stop question's answer could not be written, shown **inside** that sheet: a
    /// sheet's messages belong in the sheet (build 238), and an alert raised while it closes
    /// is two presentations changing at once (build 246).
    @Published private(set) var focusProblem: String?

    private func loadFocus() {
        guard let data = defaults.data(forKey: Self.focusKey) else { return }
        // Set from a method, not in `init`'s own body, so `didSet` runs: a clock left running
        // when the app closed is back in the menu bar, and its notification planted, at launch.
        // **Never move this assignment into `init` itself**, where `didSet` is skipped.
        focus = try? JSONDecoder().decode(FocusSession.self, from: data)
    }

    private func saveFocus() {
        if let focus, let data = try? JSONEncoder().encode(focus) {
            defaults.set(data, forKey: Self.focusKey)
        } else {
            defaults.removeObject(forKey: Self.focusKey)
        }
    }

    /// Whether **Focus on this** is offered for a task: an open one, and **never in a work
    /// note**. The bar shows the title on every screen and the time is written into the ordinary
    /// daily note, so a work task would show through after **Hide** (build 112: hidden has to
    /// mean hidden).
    func canFocus(on ref: TaskRef) -> Bool {
        !ref.task.isDone && !(vault?.isWorkPath(ref.notePath) ?? false)
    }

    /// **Start the clock** on a task. `asking` false (Siri, Shortcuts: there is nobody to ask)
    /// replaces a running clock as before; on screen the question comes first (build 410, H1).
    func startFocus(on ref: TaskRef, asking: Bool = true) {
        guard canFocus(on: ref) else { return }
        beginFocus(asking: asking, FocusSession(notePath: ref.notePath, taskTitle: ref.task.title,
                                // With **Use task times** off no screen shows a time, so no
                                // time is planned either (build 257's review): no notification,
                                // no "of 45 min", no "Planned:" line.
                                title: planBlockTitle(from: ref.task),
                                plannedMinutes: usesTaskTimes ? ref.task.minutes : nil,
                                startedAt: Date(), taskID: ref.task.id, taskDue: ref.task.dueDate))
    }

    /// Build 409: **Start the clock** on a project's or an area's page — time for the whole
    /// note, not one task. Its lines under **Worked** end with the note's link, so they count
    /// in **Time spent** and **Where my time went** like a task's. Never on a Work note (the
    /// task rule), nor on one that is archived or over.
    func canFocus(onNote note: Note) -> Bool {
        [.project, .area].contains(note.declaredKind) && !note.isArchived && !note.isEnded
            && !(vault?.isWorkPath(note.relativePath) ?? false)
    }

    func startFocus(onNote note: Note) {
        guard canFocus(onNote: note) else { return }
        beginFocus(asking: true, FocusSession.onNote(path: note.relativePath, title: note.displayTitle, startedAt: Date()))
    }

    /// True while the clock runs on this whole note (its button then reads **Stop the clock**).
    func isFocusing(onNote note: Note) -> Bool {
        guard let focus, focus.wholeNote == true, let path = focus.notePath else { return false }
        return path == note.relativePath || index.note(nowAt: path)?.relativePath == note.relativePath
    }

    /// Build 409: the weekly time goal, written as `week-hours:` (`WeeklyTimeGoal`); nil takes it away.
    func setWeeklyGoal(_ note: Note, minutes: Int?) {
        flushPendingEdits()
        guard let live = self.note(at: note.relativePath) else { return }
        let updated = WeeklyTimeGoal.setting(minutes, on: live)
        guard updated != live else { return }
        guard save(updated) else { return }
        reload()
    }

    /// **Focus on this** on a block in the day's plan, from its menu in **Plan the day** or the
    /// clock button on **Today**'s **Now** line; its length is what was planned. When exactly one
    /// open task has the block's name (`NoteIndex.openTask(forBlock:on:)`, build 267), the clock
    /// is also tied to that task, so the stop question offers **Done, tick it off** and ticks it
    /// in its note — found again by its id, else by its words and date (`FocusSession.task(in:)`).
    /// Otherwise the clock is the block's alone and the answer is **Save the time**, as before.
    /// `title` stays the block's name either way, so its line under **Worked** meets the block
    /// on one row in **Planned and worked** (build 259). `day` is the plan's own day, so a
    /// repeating task's next copy, dated later, is never taken for it.
    /// "Exactly one open task has this name" is a question about the whole vault, so it is not
    /// asked while a note is still coming from iCloud: a second task with the same name could be
    /// in it, and the wrong one would be ticked (build 100's rule, as in `partVaultReason`). The
    /// clock is then the block's alone, as before.
    func startFocus(onBlock block: PlanBlock, on day: DateOnly, asking: Bool = true) {
        let tied: TaskRef? = notesWaitingForCloud.isEmpty ? index.openTask(forBlock: block, on: day) : nil
        if let ref = tied, canFocus(on: ref) {
            beginFocus(asking: asking, FocusSession(notePath: ref.notePath, taskTitle: ref.task.title, title: block.title,
                                    plannedMinutes: block.minutes, startedAt: Date(),
                                    taskID: ref.task.id, taskDue: ref.task.dueDate))
        } else {
            beginFocus(asking: asking, FocusSession(notePath: nil, taskTitle: block.title, title: block.title,
                                    plannedMinutes: block.minutes, startedAt: Date()))
        }
    }

    /// A second timer never runs beside the first: the one running is stopped and its time
    /// written down, as "not done", and the message says so rather than losing it in silence.
    /// Two exceptions, both from the review of build 256. A clock that has run for more than
    /// twelve hours was left running, and a day of 00:00–24:00 lines is not written without
    /// asking. And when its time cannot be written, it is **kept** and the new clock does not
    /// start — the measured time is never thrown away.
    ///
    /// **Build 410 (H1): asked first.** On screen a new clock never replaces a running one
    /// without his yes: the new one waits in `clockWaiting` and a question card asks (`ContentView`).
    private func beginFocus(asking: Bool, _ session: FocusSession) {
        if asking, let running = focus {
            // The same thing again: nothing to replace. A paused clock goes on.
            if running.notePath == session.notePath, running.title == session.title,
               running.wholeNote == session.wholeNote {
                if running.isPaused { resumeFocus() }
                flash("The clock is already running on \(running.title).")
                return
            }
            clockWaiting = session
            return
        }
        clockWaiting = nil
        guard endRunningClock(orSay: "the new one was not started") else { return }
        focus = session
        takePomodoroTime()
    }

    /// Writes the running clock's time before something else starts. False when it could not be
    /// written: the clock is then kept, paused, and the message says what was not done.
    private func endRunningClock(orSay consequence: String) -> Bool {
        if let running = focus {
            let now = Date()
            if running.workedSeconds(at: now) > FocusSession.forgottenAfter {
                flash("The clock on \(running.title) had run for over 12 hours, so its time was not written.")
            } else {
                let result = writeWorked(running, at: now)
                if let problem = result.problem {
                    // Kept and paused, so its stretches stop growing and a later Stop writes
                    // exactly what is missing (the lines already written are not added twice).
                    var kept = running
                    kept.pause(at: now)
                    focus = kept
                    errorMessage = problem + " The clock on \(running.title) is kept, paused, and \(consequence)."
                    return false
                }
                if result.minutes > 0 {
                    flash("\(result.minutes) min on \(running.title) written under Worked.")
                }
            }
            // The old clock has stopped, so its notification is out of date.
            FocusNotice.takeAwayDelivered()
        }
        return true
    }

    /// Build 429: PomoTimer on this device takes a task (`lookForPomoTimer`).
    @Published var pomoTimerThere = false
    /// Build 429: the task a Pomodoro was asked for while the clock is on, waiting for his answer.
    @Published var pomodoroWaiting: TaskRef?

    func stopClockForPomodoro() -> Bool {
        // The stop question is open or waiting: it is answered first.
        guard !focusQuestionPending else {
            flash("The clock\u{2019}s question comes first. No Pomodoro was started.")
            return false
        }
        guard endRunningClock(orSay: "no Pomodoro was started") else { return false }
        focus = nil
        return true
    }

    /// Build 410 (H1): the clock asked for while another one runs, waiting for his answer.
    @Published private(set) var clockWaiting: FocusSession?

    /// "Stop it and start …": the running clock's time is written, as before, then the new one starts.
    /// Review of 410: the new clock starts at the answer, not at the press, so the minutes the
    /// question was open are not counted twice; and a task ticked or removed meanwhile is not started.
    func replaceRunningClock() {
        guard var waiting = clockWaiting else { return }
        clockWaiting = nil
        if waiting.wholeNote == true {
            guard let path = waiting.notePath, let note = index.note(nowAt: path), canFocus(onNote: note) else {
                flash("\(waiting.title) can no longer get a clock, so nothing was changed.")
                return
            }
            // Re-review of 410: renamed or moved while the question was open.
            waiting = waiting.following(index) ?? waiting
        } else if waiting.hasTask, let path = waiting.notePath {
            guard let note = note(at: path) ?? index.note(nowAt: path), waiting.task(in: note.tasks) != nil else {
                flash("\(waiting.title) is no longer open, so nothing was changed.")
                return
            }
            waiting.notePath = note.relativePath
        }
        waiting.runs = []
        waiting.runningSince = Date()
        beginFocus(asking: false, waiting)
    }

    /// "Keep … running": the new clock is not started.
    func keepRunningClock() {
        clockWaiting = nil
    }

    func pauseFocus() {
        guard !focusQuestionPending else { return }
        focus?.pause(at: Date())
    }

    /// Refused while the stop question is open or waiting (build 257's review): going on from the
    /// Mac's menu bar would start a stretch the question does not count but the note would get,
    /// and plant the notification again behind it.
    func resumeFocus() {
        guard !focusQuestionPending else { return }
        focus?.resume(at: Date())
    }

    /// **Stop**: the clock stops at once, then one question. A stretch under half a minute is
    /// no line, so there is nothing to ask about and nothing is written.
    func stopFocus() {
        guard var session = focus else { return }
        // The question is already open: nothing more to stop, and clearing `focusProblem` would
        // take a write failure's explanation off the open sheet (build 257's second review).
        guard activeSheet != .focusStop else { return }
        focusProblem = nil
        // The clock has stopped, so a notification saying its time is up is out of date.
        FocusNotice.takeAwayDelivered()
        session.pause(at: Date())
        focus = session
        let spans = WorkLog.spans(from: session.runs, title: session.title)
        if spans.isEmpty {
            // Each stretch between pauses is written on its own, so the rule is per stretch —
            // three stretches of 25 seconds write nothing, though the clock showed 1:15.
            flash("Stopped. No stretch reached half a minute, so nothing was written.")
            // After the message: what the end of the clock says is added to it.
            focus = nil
            takePomodoroTime()
            return
        }
        if let open = activeSheet, open != .focusStop {
            stopQuestionWaiting = true
            syncFocusActivity()
            flash("The clock is stopped. Its question comes when you close the screen that is open.")
            return
        }
        afterUpdate { self.activeSheet = .focusStop }
    }

    /// The answer to the stop question. The time is written either way; **Done** also ticks the
    /// task off in its note.
    ///
    /// **When the time cannot be written, the clock is kept**, paused, so Stop can be pressed
    /// again later; nothing measured is thrown away. **Done ticks only the task the clock was
    /// started on** (`FocusSession.task(in:)`: its id, else its words and date), and says so
    /// when that task cannot be found rather than ticking another one.
    func finishFocus(done: Bool) {
        guard let session = focus else { return }
        let result = writeWorked(session, at: Date())
        if let problem = result.problem {
            focusProblem = problem + " The clock is kept, paused. Try again, or choose Don\u{2019}t save the time."
            return
        }
        focusProblem = nil
        activeSheet = nil
        if done, session.hasTask, let path = session.notePath {
            // Review 2 of 408: a project moved while the clock ran is found at its new place.
            if let note = note(at: path) ?? index.note(nowAt: path), let task = session.task(in: note.tasks) {
                toggle(TaskRef(notePath: note.relativePath, noteTitle: note.displayTitle, task: task))
            } else {
                flash("The time is saved. \(session.title) was not found in its note, so nothing was ticked.")
            }
        }
        focus = nil
        // Build 429: a Pomodoro kept while this clock was on waited for its lines.
        takePomodoroTime()
    }

    /// The third answer: the clock was left running by mistake. Nothing is written.
    func discardFocus() {
        focusProblem = nil
        focus = nil
        activeSheet = nil
        takePomodoroTime()
    }

    /// Settles a running clock before the vault changes or closes: written into the vault it
    /// ran in, or dropped when it had run for over twelve hours (the same rule as starting a new
    /// clock). False when its time could not be written; the vault must then stay as it is, so
    /// nothing measured is lost.
    private func settleFocusBeforeLeavingVault() -> Bool {
        fileWaitingCaptures()
        guard let running = focus, vault != nil else { return true }
        let now = Date()
        if running.workedSeconds(at: now) > FocusSession.forgottenAfter {
            focus = nil
            flash("The clock on \(running.title) had run for over 12 hours, so its time was not written.")
            return true
        }
        let result = writeWorked(running, at: now)
        if let problem = result.problem {
            var kept = running
            kept.pause(at: now)
            focus = kept
            errorMessage = problem + " Your notes were not changed, so the clock\u{2019}s time is not lost. Stop the clock first."
            return false
        }
        focus = nil
        return true
    }

    /// Writes a session's stretches under `## Worked`, each in its own day's note, making the
    /// note when there is none. Lines already in a note are not written twice, so trying again
    /// after a day failed adds only what is missing. A note changed on disk meanwhile is read
    /// again and the lines added to that, once. **It never raises an alert itself**: `problem`
    /// says what went wrong and each caller puts it where it can be seen (`focusProblem` in the
    /// stop sheet, `errorMessage` elsewhere).
    @discardableResult
    private func writeWorked(_ session: FocusSession, at now: Date) -> (minutes: Int, problem: String?) {
        flushPendingEdits()
        guard let vault else { return (0, "No notes folder is open.") }
        // Build 408: a task in a project, an area or a goal says so at the end of its line
        // (` · [[Garden shed]]`), so the time can be added up for that note (`TimeSpent`).
        // `nowAt`, `declaredKind` (review): a project renamed, moved or archived while the clock
        // ran is still the place.
        let home = session.notePath.flatMap { index.note(nowAt: $0) }
        let place = home.flatMap { [.project, .area, .goal].contains($0.declaredKind) ? WorkLog.placeName(for: $0) : nil }
        // Review of 409: a clock on a whole project renamed while it ran writes the new name.
        let title = session.wholeNote == true ? (home?.displayTitle ?? session.title) : session.title
        let dated = WorkLog.spans(from: session.allRuns(endingAt: now), title: title, place: place)
        var written = 0
        var problem: String?
        var changed = false
        for day in Set(dated.map(\.day)).sorted() {
            let spans = dated.filter { $0.day == day }.map(\.span)
            do {
                var note = try vault.dailyNote(for: day)
                for attempt in 0..<2 {
                    // Start, end and words, **not the place** (review of 408): a line written by
                    // build 407, or before the project was renamed, is the same stretch.
                    let already = note.workedSpans
                    let fresh = spans.filter { span in !already.contains { $0.isSameStretch(as: span) } }
                    guard !fresh.isEmpty else { break }
                    do {
                        try vault.save(note.addingWorkedSpans(fresh))
                        break
                    } catch VaultError.modifiedOnDisk where attempt == 0 {
                        note = try vault.loadNote(relativePath: note.relativePath)
                    }
                }
                written += spans.reduce(0) { $0 + $1.minutes }
                changed = true
            } catch {
                problem = "The time for \(DayWords.withWeekday(day)) could not be written: \(error.localizedDescription)"
            }
        }
        if changed { reload() }
        return (written, problem)
    }

    /// The place the message on screen can **Show**, or nil. Ends with the message, like the Undo offer.
    @Published var flashPlace: FlashPlace?

    /// Follows a `goal:` reference. Unlike a wikilink this never creates a note: a goal that
    /// does not exist is a typo or a goal still to be written, so say so and show the Goals list.
    func openGoal(reference: String) {
        log("goal link clicked: \(reference)")
        let goals = notes.filter { $0.kind == .goal }
        let match = Self.goal(matching: reference, in: goals)
        log("goal match: \(match?.relativePath ?? "none")")
        #if os(macOS)
        reportLayout("before goal link", after: 0)
        #endif
        if let match {
            show(match)
        } else {
            show(section: .kind(.goal), notePath: nil)
            flash("No goal is called \"\(reference)\". Check the goal: line, or create it with New \u{203A} Goal.")
        }
        #if os(macOS)
        reportLayout("after goal link", after: 1)
        #endif
    }

    /// Finds the goal a `goal:` line points at; the matching lives in `NoteIndex.goal(matching:)`.
    static func goal(matching reference: String, in goals: [Note]) -> Note? {
        NoteIndex(notes: goals).goal(matching: reference)
    }

    #if os(macOS)
    private var clickMonitor: Any?

    /// Logs every click with the AppKit view it landed on, then checks whether the window's
    /// content grew past the window and records the view tree if it did.
    private func installClickMonitor() {
        clickMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .leftMouseUp]) { [weak self] event in
            guard let self, let window = event.window, let content = window.contentView else { return event }
            let point = content.convert(event.locationInWindow, from: nil)
            let hit = content.hitTest(point)
            let kind = event.type == .leftMouseDown ? "mouseDown" : "mouseUp"
            let responder = window.firstResponder.map { String(describing: type(of: $0)) } ?? "nil"
            self.log("\(kind) at \(point) on \(hit.map { String(describing: type(of: $0)) } ?? "nil") firstResponder=\(responder)")
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(350))
                self.repairOverflow(after: kind)
            }
            return event
        }
    }

    /// The split view sizes itself from its columns' intrinsic content size, and a column
    /// whose SwiftUI content fills the space it is given reports "what I have, plus the
    /// toolbar inset" every time it is re-measured. Each change (a task added, a section
    /// opened) then grew the split view past the window. Dropping the columns' intrinsic
    /// sizing breaks that loop; the split view is laid out by the window alone.
    @discardableResult
    func tameSplitViewColumns(in window: NSWindow? = nil) -> Int {
        guard let window = window ?? NSApp.keyWindow ?? NSApp.windows.first(where: { $0.isVisible }),
              let content = window.contentView, let root = content.subviews.first else { return 0 }
        var changed = 0
        func walk(_ view: NSView, underSplit: Bool) {
            for sub in view.subviews {
                if sub is NSScrollView { continue }   // list rows and text views keep their sizing
                let inSplit = underSplit || sub is NSSplitView
                if inSplit, let host = sub as? IntrinsicSizingResettable, host.resetIntrinsicSizing() {
                    changed += 1
                }
                walk(sub, underSplit: inSplit)
            }
        }
        walk(root, underSplit: false)
        if changed > 0 {
            log("tamed \(changed) split view column(s)")
            content.needsLayout = true
        }
        return changed
    }

    private func repairOverflow(after cause: String) {
        guard let window = NSApp.keyWindow ?? NSApp.windows.first(where: { $0.isVisible }),
              let content = window.contentView, let host = content.subviews.first else { return }
        tameSplitViewColumns(in: window)
        let grown = host.subviews.first { $0.frame.height > content.bounds.height + 1 || $0.frame.minY < -1 }
        guard let grown else { return }
        log("OVERFLOW after \(cause): \(type(of: grown)) frame=\(grown.frame) in \(content.bounds.size)")
        log(layoutReport("overflow"))
        // Put the split view back where the window is; SwiftUI's next pass keeps it there
        // now that the columns no longer ask for more.
        grown.frame = CGRect(origin: .zero, size: content.bounds.size)
        grown.subviews.first?.frame = grown.bounds
        content.needsLayout = true
        content.layoutSubtreeIfNeeded()
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(300))
            self.log(self.layoutReport("after repair"))
        }
    }

    /// Records the window's view tree, so a layout that went wrong can be read from the
    /// diagnostics: which scroll view moved, and whether the content overflows.
    func reportLayout(_ label: String, after seconds: Double) {
        if seconds <= 0 { log(layoutReport(label)); return }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(seconds))
            log(layoutReport(label))
        }
    }

    private func layoutReport(_ label: String) -> String {
        guard let window = NSApp.keyWindow ?? NSApp.windows.first(where: { $0.isVisible }),
              let content = window.contentView else { return "LAYOUT \(label): no window" }
        var lines = ["LAYOUT \(label): window \(window.frame.size) content \(content.bounds.size) safeArea \(content.safeAreaInsets)"]
        func walk(_ view: NSView, depth: Int) {
            if depth <= 6 || view is NSScrollView {
                var line = String(repeating: "  ", count: depth) + "\(type(of: view)) frame=\(view.frame)"
                if let host = view as? IntrinsicSizingResettable {
                    line += " hosting(intrinsic=\((host as? NSView)?.intrinsicContentSize ?? .zero))"
                }
                if let scroll = view as? NSScrollView {
                    line += " visibleOrigin=\(scroll.documentVisibleRect.origin) insets=\(scroll.contentInsets) doc=\(scroll.documentView?.frame.size ?? .zero)"
                }
                lines.append(line)
            }
            if view is NSScrollView { return }
            for sub in view.subviews { walk(sub, depth: depth + 1) }
        }
        walk(content, depth: 0)
        return lines.prefix(80).joined(separator: "\n")
    }
    #endif

    /// Which sidebar row a note belongs to. **One place**, so every route to a note — a
    /// `[[link]]`, a Map box, a review row, a search result — lands in the room whose list
    /// holds it.
    ///
    /// **Build 199 split the goals in two.** An aspiration belongs to **Aspirations** and a
    /// goal with a date to **Goals**; sending either to the other room would show the note
    /// beside a list that does not contain it.
    func sidebarSection(for note: Note) -> SidebarSection {
        switch note.kind {
        case .inbox: return .inbox
        case .daily: return .calendar
        case .goal: return GoalWording.isAspiration(note) ? .aspirations : .kind(.goal)
        default: return .kind(note.kind)
        }
    }

    // MARK: Quick capture

    static let appGroupID = AppGroup.name(onMac: false)

    /// Shared with the share extension through the App Group; falls back to Application Support.
    /// That folder is still called "AMS PARA": it is a path, not a label, and renaming it would
    /// strand anything already queued there. Same reason the App Group keeps its old name.
    static var outboxURL: URL {
        // Audit finding 18: the Mac app is entitled to the prefixed folder only. (In a test run
        // `widgetContainerURL` is nil, so real captures are never taken into test notes.)
        #if os(macOS)
        let group = widgetContainerURL
        #else
        let group = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)
        #endif
        let base = group
            ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!.appendingPathComponent("AMS PARA", isDirectory: true)
        return base.appendingPathComponent("capture-outbox.jsonl")
    }

    /// Targets offered in the capture panel: Inbox, today's note, then every active project.
    var captureTargets: [CaptureTarget] {
        let projects = notes.filter { $0.kind == .project && !$0.isArchived && !$0.isEnded }
        return [CaptureTarget.inbox, .today] + projects.map { CaptureTarget.note(path: $0.relativePath) }
    }

    func captureTargetLabel(_ target: CaptureTarget) -> String {
        if case .note(let path) = target, let note = note(at: path) { return note.title }
        return target.label
    }

    /// Writes a capture straight into the vault, or parks it in the outbox when no vault is open.
    /// Runs a state change after the current SwiftUI update, so a view lifecycle
    /// callback never publishes while the view tree is being evaluated.
    func afterUpdate(_ work: @escaping () -> Void) {
        Task { @MainActor in work() }
    }

    /// The same for a press that needs the notes: a reminder, a widget, a link. Build 425: such
    /// a press can start PARAGON, and the notes in its own iCloud folder open later: a moment,
    /// or longer when iCloud has not brought them yet. The last press is kept for two minutes
    /// and answered when they open (`answerWaitingPress`); until then it was dropped.
    func onceOpen(_ work: @escaping () -> Void) {
        if waitsForOwnFolder {
            waitingPress = (Date(), work)
        } else {
            afterUpdate(work)
        }
    }

    /// No notes are open, and they are the ones in PARAGON's own folder: it opens them by itself.
    private var waitsForOwnFolder: Bool {
        vault == nil && (ownFolder.opening || settingsStore.bool(forKey: ownFolderKey))
    }

    private var waitingPress: (at: Date, work: () -> Void)?

    /// Called when the notes have been opened.
    func answerWaitingPress() {
        guard let press = waitingPress else { return }
        waitingPress = nil
        if WaitingPress.stillCounts(pressed: press.at, now: Date()) { afterUpdate(press.work) }
    }

    /// What became of a capture (build 414). Until then nothing was handed back, and every
    /// caller said "Saved" whatever had happened.
    enum CaptureResult {
        /// In its note.
        case filed
        /// In the waiting file; filed later.
        case kept
        /// Nowhere. The error message carries the words.
        case lost
    }

    @discardableResult
    func capture(_ item: CaptureItem) -> CaptureResult {
        guard let vault else {
            guard keepForLater(item) else { return .lost }
            lastCaptureMessage = "Saved, will be filed when a notes folder is open"
            return .kept
        }
        flushPendingEdits()
        handOverMarksInNotes = nil
        handOverMarksFiled = []
        do {
            // Build 421: into its project when the line names one (`fileHandOver`).
            let filing = try fileHandOver(item, in: vault, filesRoot: nil)
            reloadSettling()
            if let detour = filing.detour {
                flash(detour.message, seconds: 6)
            } else if let title = filing.addedTo {
                flash(filing.wasThere ? "Already in \(title)." : "Added to \(title)", showing: .note(filing.note.relativePath))
            } else if filing.wasThere {
                flash("Already in your notes: not added again.")
            } else {
                lastCaptureMessage = "Saved to \(filing.note.displayTitle)"
            }
            return .filed
        } catch VaultError.notDownloadedYet {
            // Not a failure to report as one (build 261): the note it belongs in is still coming
            // from iCloud, and the line is filed the moment it arrives.
            guard keepForLater(item) else { return .lost }
            lastCaptureMessage = "Saved. It goes into its note as soon as that note has come from iCloud."
            return .kept
        } catch {
            // Keep it for later rather than lose it.
            guard keepForLater(item) else { return .lost }
            errorMessage = "Could not file the capture now (\(error.localizedDescription)). It is kept and will be filed later."
            return .kept
        }
    }

    /// Puts a capture into the waiting file. Build 414: **"Saved" is only said when it is.**
    /// Until then a failed write here was swallowed and the message said "Saved" all the same.
    /// False when it could not be kept; the message then carries the words themselves, so
    /// they can still be copied.
    private func keepForLater(_ item: CaptureItem) -> Bool {
        do {
            try CaptureOutbox(fileURL: Self.outboxURL).append(item)
            return true
        } catch {
            log("capture not kept: \(error.localizedDescription)")
            // An older "Saved to …" still standing would be read as the answer to this one.
            lastCaptureMessage = nil
            errorMessage = "NOT saved: \u{201C}\(item.text)\u{201D} could not be kept (\(error.localizedDescription)). Copy it somewhere safe and try again."
            return false
        }
    }

    @discardableResult
    func capture(text: String, url: URL? = nil, target: CaptureTarget, asTask: Bool = true) -> CaptureResult {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty || url != nil else { return .filed }
        let result = capture(CaptureItem(text: trimmed, url: url, target: target, asTask: asTask))
        // Build 414: only what is somewhere counts as caught.
        if result != .lost { countCaught() }
        return result
    }

    // MARK: How many caught today

    /// One of the four small things he ticked in the build 158 preview. It earns its place
    /// beyond the pleasure of it: a number here is also how he knows the Inbox needs sorting.
    ///
    /// Counted per day on this device, in `UserDefaults` — not from the vault. A captured line
    /// carries no timestamp, so the vault simply cannot answer "how many today", and inventing
    /// one would mean writing something into every note to satisfy a caption.
    @Published private(set) var caughtToday = 0

    private let caughtDayKey = "captureCountDay"
    private let caughtCountKey = "captureCountToday"

    private func countCaught() {
        let today = DateOnly.today().description
        let defaults = UserDefaults.standard
        let onDay = defaults.string(forKey: caughtDayKey)
        let count = onDay == today ? defaults.integer(forKey: caughtCountKey) + 1 : 1
        defaults.set(today, forKey: caughtDayKey)
        defaults.set(count, forKey: caughtCountKey)
        caughtToday = count
    }

    /// Reads the stored count at launch, and forgets yesterday's.
    func loadCaughtToday() {
        let defaults = UserDefaults.standard
        caughtToday = defaults.string(forKey: caughtDayKey) == DateOnly.today().description
            ? defaults.integer(forKey: caughtCountKey) : 0
    }

    /// Build 318: every outbox the app empties. One on each platform: on the Mac the app, its
    /// Share extension and other apps all meet in the prefixed group folder. The unprefixed
    /// `group.…` folder is not listed: the sandbox refuses it to the Mac app.
    static var outboxURLs: [URL] { [outboxURL] }

    /// Build 420: this PARAGON's ability file in the app group (`Abilities`), so Seedboard and
    /// PomoTimer know which build is here and what it understands. Written at start and each
    /// time the waiting list is looked at; only when what it says changed.
    func noteAbilities() {
        let group = Self.outboxURL.deletingLastPathComponent()
        do {
            if try Abilities(build: BuildStamp.number, can: Abilities.paragon).write(named: Abilities.paragonFile, inGroup: group) {
                log("abilities: written for build \(BuildStamp.number)")
            }
        } catch {
            log("abilities: could not be written: \(error.localizedDescription)")
        }
    }

    /// Build 420: how many hand-over lines are kept because this build cannot read them
    /// (Settings › Quick capture). Read from the file each time it is asked: it is tiny.
    /// Read again after every look at the waiting list (`drainOutbox`) and when the Settings
    /// row appears; the two numbers are published, so the row follows without asking.
    func readUnreadHandOvers() {
        var kept = 0
        var damaged = 0
        for url in Self.outboxURLs {
            let here = CaptureOutbox(fileURL: url).unread
            kept += here.kept
            damaged += here.damaged
        }
        if kept != unreadHandOvers { unreadHandOvers = kept }
        if damaged != damagedHandOvers { damagedHandOvers = damaged }
        if kept > 0 { log("capture: \(kept) line\(kept == 1 ? "" : "s") this build cannot read, kept in \(CaptureOutbox.unreadFileName)") }
    }

    /// Files everything the share extension left in the outbox. Returns how many items were filed.
    @discardableResult
    func drainOutbox() -> Int {
        noteAbilities()
        lookForPomoTimer()
        noteShareProjects()
        guard let vault else { return 0 }
        // Build 425: left alone for a few seconds after a start or a return (`drainOutboxAtFront`).
        guard !frontPausePending else { return 0 }
        // Build 422: a Make project the app was closed in the middle of is finished or forgotten.
        finishMakeProjects()
        // Build 423: the same for an Undo of Make project that was closed in the middle.
        finishMakeProjectUndos()
        // Build 425: a rename the app was closed in the middle of gets its last links.
        finishRenames()
        // Build 429: last of all, so what it says is added to what this look says.
        defer { takePomodoroTime() }
        // Build 368: the same moments — the vault has opened, the app came to the front — are when
        // Finance Steward's messages are read and the project list is written again.
        defer { syncSteward() }
        // Build 425: a put-back whose reminders could not be looked at then.
        lookAtPutBacks()
        var filed = 0
        var kept = 0
        var ticked = 0
        var tickLines = 0
        var flushed = false
        // Build 421: what went into a project (title and place), and what took a detour.
        var added: [(title: String, path: String)] = []
        var detours: [HandOverDetour] = []
        var wereThere = 0
        handOverWaitingNow = []
        ticksGivenUp = []
        handOverMarksInNotes = nil
        // The notes are read again after every look, so what an earlier look filed is in
        // `handOverMarksInNotes` by now — or he removed it, and the key may come again.
        handOverMarksFiled = []
        // Build 421: what waited for the chooser when the app was closed is offered again.
        loadProjectPicks()
        showProjectChooserWhenFree()
        for url in Self.outboxURLs {
            let outbox = CaptureOutbox(fileURL: url)
            // Build 318 (review): one item at a time, each struck from the waiting file only
            // when it is filed or back in the outbox — an app closed half-way loses nothing
            // (`CaptureOutbox.drain(filing:)`). Anything that could not be filed (folder not
            // downloaded yet, no permission) goes back, and its files keep waiting with it.
            let result = outbox.drain { item in
                if !flushed { flushPendingEdits(); flushed = true }
                do {
                    // Build 341: a box ticked on a Seedboard board. It only ticks the one task it names;
                    // it never files anything new.
                    // Build 421: not a tick that waited more than a week for an update; that one
                    // is shown in the Inbox instead (`CaptureItem.lateForm`).
                    if let done = item.seedboardDone, !item.isLate() {
                        if try tickFromSeedboard(item, done, in: vault) { ticked += 1 }
                        tickLines += 1
                        return
                    }
                    // On the day it was captured, not the day it is filed: a line kept for a note
                    // still coming from iCloud may be filed after midnight (build 261).
                    // Build 318: shared pictures and PDFs wait beside the outbox (`filesURL`).
                    // Build 421: into its project when the line names one by its id.
                    let filing = try fileHandOver(item, in: vault, filesRoot: outbox.filesURL)
                    if let detour = filing.detour { detours.append(detour) }
                    if filing.wasThere { wereThere += 1 }
                    else if let title = filing.addedTo { added.append((title, filing.note.relativePath)) }
                } catch {
                    log("capture kept for later: \(error.localizedDescription)")
                    throw error
                }
            }
            filed += result.filed - tickLines
            tickLines = 0
            kept += result.kept.count
            // Build 318: files of a share that was closed half-way, once they are a day old.
            if FileManager.default.fileExists(atPath: outbox.filesURL.path) {
                // Build 420: also the files of a line this build cannot read, or that still
                // stands in a taken file: every id named anywhere in the waiting files.
                SharedFiles.sweep(root: outbox.filesURL, keeping: Set(outbox.peek().map(\.id)).union(result.kept.map(\.id))
                    .union(outbox.idsNamedInWaitingFiles()))
            }
        }
        // Build 420: counted (and said in the log) after each look, so Settings is never behind.
        readUnreadHandOvers()
        // Build 421 (second review): a line that waits for its project is not "kept for later"
        // with a reload at every look. It is said once, in its own words.
        let waiters = handOverWaitingNow.count
        let newWaiters = !handOverWaitingNow.isSubset(of: handOverWaitSaid)
        handOverWaitSaid.formUnion(handOverWaitingNow)
        // Said in the same message as whatever else this look did, so neither hides the other.
        let extra = [newWaiters ? Self.waitMessage(waiters) : "", SeedboardTick.givenUp(ticksGivenUp)]
            .filter { !$0.isEmpty }.joined(separator: " ")
        let waitWords = extra.isEmpty ? "" : " " + extra
        kept -= min(kept, waiters)
        guard filed + kept + ticked > 0 else {
            if !extra.isEmpty { flash(extra, seconds: 6) }
            return 0
        }
        // Build 425: a dated task ticked on a board must not go on ringing.
        if ticked > 0 { datesChangedHere() }
        reload()
        guard filed > 0 || kept > 0 else {
            if !extra.isEmpty { flash(extra, seconds: 6) }
            return 0
        }
        // Build 421: one thing that went into a project is named, with Show; a detour says why.
        if let detour = detours.first {
            let more = filed > 1 ? " (\(filed) filed in all)" : ""
            flash(detour.message + more + waitWords, seconds: 8)
        } else if filed == 1, kept == 0, wereThere == 0, let one = added.first {
            flash("Added to \(one.title)" + (waitWords.isEmpty ? "" : "." + waitWords), showing: .note(one.path))
        } else if filed > 0, filed == wereThere, kept == 0 {
            flash((filed == 1 ? "Already in your notes: not added again." : "\(filed) were in your notes already: not added again.") + waitWords)
        } else {
            lastCaptureMessage = kept == 0
                ? "\(filed) captured item\(filed == 1 ? "" : "s") filed"
                : "\(filed) filed, \(kept) kept for later"
            if !extra.isEmpty { lastCaptureMessage = (lastCaptureMessage ?? "") + "." + waitWords }
        }
        return filed
    }

    /// Handles `amspara://capture?...` and `amspara://<note title>` links.
    func handle(url: URL) {
        // Build 329: a link names a place, so the start screen steps aside.
        arrived(by: .link)
        // Round 350 (capture-inbox): the Control Center / Lock Screen buttons (Capture, Record).
        // Build 425: unless the link says it is a note's, for a note called "Mail" or "Capture".
        if !WidgetSnapshot.namesANote(url), handleCaptureControlLink(url) { return }
        // The **Today's plan** widget (build 273): Time Blocks, on today. Checked before anything
        // else, and with an empty host: a note link has the note's title as its host.
        if WidgetSnapshot.opensPlan(url) {
            // Never in the update that brought the link: it may land while SwiftUI is still
            // drawing the window it opened (a cold start from the widget).
            onceOpen {
                guard self.vault != nil else { return }
                self.plannerDay = DateOnly.today()
                self.show(section: .timeBlocks, notePath: nil)
            }
            return
        }
        // Round 8 (build 315): a number on the **What is waiting** widget opens its own list.
        // Overdue is the Overdue part of Today. `openSection`, so the phone goes there too.
        if let list = WidgetSnapshot.list(for: url) {
            onceOpen {
                guard self.vault != nil else { return }
                switch list {
                case .today, .overdue: self.openSection(.today)
                case .inbox: self.openSection(.inbox)
                case .review: self.openSection(.review)
                }
            }
            return
        }
        if let item = CaptureItem(url: url) {
            // Build 421: `…&pick=project` asks for the chooser — unless the link already names
            // its project (`targetID`), which goes straight in.
            if CaptureItem.asksForProjectChooser(url), item.targetID == nil {
                askForProject(item)
            } else if frontPausePending, keepForLater(item) {
                // Build 425: with the waiting list, a few seconds later (`drainOutboxAtFront`).
                lastCaptureMessage = "Saved. It goes into its note in a moment."
            } else {
                capture(item)
            }
            return
        }
        // `amspara://<note title>` opens an existing note; unknown titles go to search rather
        // than creating a note from a link someone else made.
        // Build 421: `?id=<project id>` is looked for first, so a link to a project still opens
        // after the project was renamed (`note(forLink:)`).
        if CaptureItem.isOurScheme(url.scheme), let host = WidgetSnapshot.title(inLink: url),
           WidgetSnapshot.namesANote(url) || (host.lowercased() != "capture" && host.lowercased() != "timeblock") {
            let open = {
                if let target = self.note(forLink: url) {
                    self.show(target)
                } else {
                    self.queryText = host
                    self.show(section: .search, notePath: nil)
                }
            }
            // At once when the notes are open, as before.
            if waitsForOwnFolder { onceOpen(open) } else { open() }
        }
    }

    // MARK: Search

    var searchQuery: SearchQuery { SearchQuery.parse(queryText) }

    /// **Kept until the words or the notes change** (build 330, the advisors' speed finding).
    /// This was worked out anew at every redraw of the Search page: every note's words put in
    /// small letters and looked through again, whatever had made the page redraw.
    ///
    /// Audit finding 37: for `searchedText`, which follows a typed letter after a fifth of a
    /// second (`SearchPause`), so a word typed quickly is looked for once, not once per letter.
    var searchHits: [SearchHit] {
        let stamp = SearchStamp(words: searchedText, notes: stateGeneration, pictures: pictureGeneration,
                                day: DateOnly.today())
        if let kept = searchKept, kept.stamp == stamp { return kept.hits }
        let hits = index.search(searchedQuery, pictureText: pictureText, archiveFolder: vault?.config.archiveFolder)
        searchKept = (stamp, hits)
        return hits
    }
    private struct SearchStamp: Equatable { var words: String; var notes: Int; var pictures: Int; var day: DateOnly }
    private var searchKept: (stamp: SearchStamp, hits: [SearchHit])?

    /// The query text the results are for. `queryText` itself is always what was typed or
    /// ticked, to the last letter: the field, the boxes, Save this search and the line that
    /// says what is being looked for all read that one. **Only the list of results reads this.**
    @Published private(set) var searchedText = ""
    private var searchPause = SearchPause()

    /// What the results on screen answer: `searchedText`, read as a query.
    var searchedQuery: SearchQuery { SearchQuery.parse(searchedText) }

    private func queryTextChanged() {
        switch searchPause.take(queryText, onSearchPage: section == .search) {
        case .now:
            if searchedText != searchPause.searched { searchedText = searchPause.searched }
        case .wait(let number):
            Task { @MainActor [weak self] in
                try? await Task.sleep(for: .milliseconds(Int(SearchPause.seconds * 1000)))
                guard let self, self.searchPause.waitEnded(number) else { return }
                self.searchedText = self.searchPause.searched
            }
        }
    }

    /// Return in the search field, or anything else that needs the results for every letter
    /// typed: the wait ends here.
    func searchNow() {
        if searchPause.catchUp() { searchedText = searchPause.searched }
    }

    /// How many notes hold these words, whatever the boxes say: for "Nothing matches", which
    /// asked at every redraw (audit finding 37). Kept like `searchHits`.
    func notesHolding(_ words: SearchQuery) -> Int {
        let stamp = SearchStamp(words: words.terms.joined(separator: "\n"), notes: stateGeneration,
                                pictures: pictureGeneration, day: DateOnly.today())
        if let kept = wordsKept, kept.stamp == stamp { return kept.count }
        let count = index.search(words, pictureText: pictureText, archiveFolder: vault?.config.archiveFolder).count
        wordsKept = (stamp, count)
        return count
    }
    private var wordsKept: (stamp: SearchStamp, count: Int)?
    private var pictureGeneration = 0

    /// Jumps to the Search section with a query, e.g. from a tag or a saved search.
    func search(_ text: String) {
        queryText = text
        section = .search
        selectedNotePath = nil
    }

    // MARK: Review

    /// The one way the app writes how a note stands (build 165), so the word in the file is
    /// always one `NoteStatus` knows. `.active` removes the line rather than writing
    /// `status: active`: a note that says nothing is active, and that is what a new note looks
    /// like — writing it back would mark every note he ever touches.
    ///
    /// **Build 262: it also keeps the end day in step** (`Note.settingStatus`, Core): an ending
    /// writes `ended:` with today, Active and On hold take it away. Every screen that changes
    /// how a note stands comes through here, which is why the day is written the same way from
    /// the status chip, the Projects list and the Weekly review. The note is read back out of
    /// the model first (build 144): the copy a menu was handed may be one save behind.
    func setStatus(_ status: NoteStatus, for note: Note) {
        flushPendingEdits()
        guard let live = self.note(at: note.relativePath) else { return }
        let updated = live.settingStatus(status, today: .today())
        guard updated != live else { return }
        guard save(updated) else { return }
        // **A project has just ended** (build 271): from not ended to Done, Missed or
        // Dropped, never Done → Missed and never a note that was archived (nothing was working
        // on the goal through it). If its goal is now left with nothing, ask what is next.
        if !live.isEnded, !live.isArchived, updated.isEnded {
            askWhatNext(afterEnding: updated)
        }
    }

    /// Changes the day a note ended (build 262), from the line under a finished project's
    /// header. Writes nothing when the day is the one already there.
    func setEndedDate(_ day: DateOnly, on note: Note) {
        flushPendingEdits()
        guard let live = self.note(at: note.relativePath) else { return }
        let updated = live.settingEndedDate(day)
        guard updated != live else { return }
        guard save(updated) else { return }
        reload()
    }

    /// Writes `reviewed:` with today's date: **I looked at it today**, from the top of a note,
    /// a right-click menu or the Weekly review.
    ///
    /// **Build 270: it reads the note back out of the model first** (build 144), because the
    /// copy a menu or a review row was handed may be one save behind, and saving that would put
    /// back what the save in between changed. **And it writes nothing when the line already
    /// says today**: a save moves the file's date, and the Weekly review's **No changes
    /// recently** counts that as a change, so pressing the button twice would make a quiet
    /// project look busy. `markAllReviewed` calls this once per project; each call reads the
    /// note the one before it saved, and nothing here reloads in between.
    func markReviewed(_ note: Note) {
        flushPendingEdits()
        guard let live = self.note(at: note.relativePath) else { return }
        let today = DateOnly.today()
        guard live.reviewedDate != today else { return }
        var updated = live
        updated.frontmatter.set("reviewed", today.description)
        save(updated)
    }

    /// One note's place on its review rhythm, read from the latest copy the model holds, or nil
    /// when it has none: a resource, an archived note, a note that has ended (build 270). The
    /// same answer the Weekly review gives, because `reviewSchedule` is built from it.
    func reviewDue(of note: Note) -> ReviewDue? {
        let live = self.note(at: note.relativePath) ?? note
        return index.reviewDue(of: live, rhythm: reviewRhythm)
    }

    /// The rhythm this vault is on (build 172).
    var reviewRhythm: ReviewRhythm { ReviewRhythm(config: config) }

    /// What is due for a look, the ones never looked at first.
    func dueForReview() -> [ReviewDue] { index.dueForReview(rhythm: reviewRhythm) }

    func markAllReviewed() {
        for health in index.review(config: config).projects {
            markReviewed(health.note)
        }
    }

    // MARK: Apple Calendar

    func events(on day: DateOnly) -> [CalendarEvent] {
        eventsByDay[day] ?? []
    }

    /// Asks for Calendar access the first time and loads the calendar list.
    @discardableResult
    func ensureCalendarAccess() async -> Bool {
        if calendarAccessGranted == nil {
            let granted = await calendarStore.requestAccess()
            calendarAccessGranted = granted
            log("calendar access \(granted ? "granted" : "refused")")
        }
        guard calendarAccessGranted == true else { return false }
        if calendars.isEmpty { readCalendars() }
        return true
    }

    /// Build 425: the permission as it is now, looked at when PARAGON comes to the front: he may
    /// have changed it in the system's settings meanwhile. **Never asks**, and does nothing
    /// before PARAGON has asked for the first time.
    func lookAtCalendarAccess() {
        guard let known = calendarAccessGranted, known != calendarStore.hasAccess else { return }
        calendarAccessGranted = !known
        log("calendar access is \(known ? "off" : "on") now")
        guard !known else { return }
        calendarStore.startAgain()
        readCalendars()
        Task { await refreshEvents() }
    }

    /// Loads a day's events from the chosen calendars.
    func loadEvents(for day: DateOnly) async {
        guard showsCalendarEvents, await ensureCalendarAccess() else { return }
        let events = calendarStore.events(on: day, calendarIDs: shownCalendarIDs)
        if eventsByDay[day] != events { eventsByDay[day] = events }
    }

    /// Calendar said something changed. Audit finding 39: its notices come in bursts, several
    /// within a moment for one change, and each one read every shown day and 67 days of time
    /// blocks again. Now the first notice starts a half-second wait and the ones that follow
    /// within it are answered by the same reading, which happens after the last of them was
    /// written. What the app changes itself is still read at once, by the code that changed it.
    private func calendarChangedSoon() {
        guard !calendarReadWaiting else { return }
        calendarReadWaiting = true
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(500))
            self?.calendarReadWaiting = false
            await self?.refreshEvents()
        }
    }

    /// Reloads every day shown so far and the time blocks, e.g. after Calendar reported a change.
    func refreshEvents() async {
        guard calendarAccessGranted == true else { return }
        readCalendars()
        for day in Array(eventsByDay.keys) { await loadEvents(for: day) }
        await loadTimeBlocks()
    }

    /// Opens the event in the Calendar app.
    func openInCalendar(_ event: CalendarEvent) {
        openInCalendar(eventIdentifier: event.eventIdentifier, start: event.start)
    }

    func openInCalendar(_ block: TimeBlock) {
        openInCalendar(eventIdentifier: block.eventIdentifier, start: block.start)
    }

    private func openInCalendar(eventIdentifier: String, start: Date) {
        #if os(macOS)
        if let url = URL(string: "ical://ekevent/\(eventIdentifier)") {
            NSWorkspace.shared.open(url)
        }
        #else
        if let url = URL(string: "calshow:\(start.timeIntervalSinceReferenceDate)") {
            UIApplication.shared.open(url)
        }
        #endif
    }

    // MARK: Time blocks

    func loadTimeBlocks() async {
        guard await ensureCalendarAccess() else { return }
        let now = Date()
        let from = Calendar.current.date(byAdding: .day, value: -7, to: now) ?? now
        let to = Calendar.current.date(byAdding: .day, value: 60, to: now) ?? now
        let blocks = calendarStore.timeBlocks(from: from, to: to)
        if blocks != timeBlocks { timeBlocks = blocks }
    }

    /// Creates or updates a block in Apple Calendar. Returns false when it could not be saved.
    @discardableResult
    func saveTimeBlock(replacing old: TimeBlock?, title: String, start: Date, end: Date, notes: String, calendarID: String?) async -> Bool {
        guard await ensureCalendarAccess() else {
            errorMessage = "PARAGON needs Calendar access to write time blocks. Allow it in \(DeviceWords.systemSettings) › Privacy & Security › Calendars."
            return false
        }
        let name = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return false }
        guard end > start else {
            errorMessage = "A time block has to end after it starts."
            return false
        }
        do {
            let block = try calendarStore.saveTimeBlock(replacing: old, title: name, start: start, end: end, notes: notes,
                                                        calendarID: calendarID ?? timeBlockCalendarID)
            log("time block \(old == nil ? "created" : "updated"): \(block.title) \(block.start)")
            await loadTimeBlocks()
            eventsByDay[block.day] = nil
            await loadEvents(for: block.day)
            flash(old == nil ? "Added to \(block.calendarTitle)" : "Time block updated", showing: .section(.timeBlocks))
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// True when the event is gone from Apple Calendar by this, false when it was not found there,
    /// nil when it could not be removed; the error message then says why (build 425).
    @discardableResult
    func deleteTimeBlock(_ block: TimeBlock, saysNotFound: Bool = true) async -> Bool? {
        guard calendarStore.hasAccess else {
            errorMessage = "PARAGON needs Calendar access to remove this event. Allow it in \(DeviceWords.systemSettings) › Privacy & Security › Calendars."
            return nil
        }
        do {
            let found = try calendarStore.deleteTimeBlock(block)
            log(found ? "time block deleted: \(block.title)" : "time block not found: \(block.title)")
            await loadTimeBlocks()
            eventsByDay[block.day] = nil
            await loadEvents(for: block.day)
            // `saysNotFound` false: the caller says it in its own message.
            if !found, saysNotFound { flash("\u{201C}\(block.title)\u{201D} was not found in Apple Calendar. Nothing was removed.") }
            return found
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    // MARK: Backups

    private static var backupsLook = 0

    func refreshBackups() {
        // Build 425 (VAULT-8): read off the main thread; the newest look wins.
        Self.backupsLook += 1
        let look = Self.backupsLook
        if let vault {
            let root: URL = vault.rootURL
            let config: VaultConfig = vault.config
            Task { [weak self] in
                let found: [VaultBackup] = await AppModel.away { (try? Vault(rootURL: root, config: config))?.backups() ?? [] }
                guard let self, Self.backupsLook == look, self.vault?.rootURL == root else { return }
                self.backups = found
            }
        } else {
            backups = []
        }
        // Build 325: inside backups another device made are fetched from iCloud, at most once
        // an hour, off the main thread, so a restore from them can start on this device.
        if let folder = vault?.backupsURL, Date().timeIntervalSince(lastBackupFetch) > 3600 {
            lastBackupFetch = Date()
            Task.detached(priority: .utility) { CloudFiles.fetchAll(under: folder) }
        }
        noteFirstUseDay()
        lastOutsideRestoreLine = defaults.string(forKey: lastOutsideRestoreVaultKey) == vault?.rootURL.path
            ? defaults.string(forKey: lastOutsideRestoreLineKey) : nil
        let stamp = defaults.double(forKey: lastOutsideBackupKey)
        let made = stamp > 0 ? Date(timeIntervalSince1970: stamp) : nil
        // Build 315 polish: the row never says "Not yet", or an older day, beside a restore
        // sheet that offers a newer copy (one another device put into the shared folder).
        lastOutsideBackup = [made, newestOutsideCopySeen].compactMap { $0 }.max()
        outsideBackupFolderName = defaults.data(forKey: outsideBackupBookmarkKey) == nil
            ? nil : defaults.string(forKey: outsideBackupNameKey)
        refreshSafety()
    }

    // MARK: Safety (build 326)

    /// Build 412: watches the devices folder of the open notes folder.
    /// Review of 412: the folder is **not made here** — on a new device iCloud may not have
    /// listed it yet, and a second "devices" folder would be a conflict copy. A missing folder
    /// is watched from the moment this device's own line is written (`noteThisDevice`).
    func watchDevices() {
        guard let vault, FileManager.default.fileExists(atPath: vault.devicesURL.path) else { return devicesWatcher.stop() }
        devicesWatcher.watch(vault.devicesURL)
    }
    func watchDevicesIfNotYet() {
        if !devicesWatcher.isWatching { watchDevices() }
    }

    /// A file in the devices folder changed: read the Safety lines again, unless nothing in it
    /// is different from the last look (this device's own daily line, an iCloud touch).
    private func devicesMayHaveChanged(folderGone: Bool) {
        // Review of 412: the folder itself was replaced or renamed — watch the one there now.
        if folderGone { watchDevices() }
        guard let vault, vault.devicesSignature() != devicesSeen else { return }
        refreshSafety()
    }

    /// Looks again at what Settings › Safety shows. **Only looks**: nothing is written. The
    /// small device files and the list of copies are read off the main thread; the rest is
    /// already known here. The rule is Core's `SafetyCheck`.
    func refreshSafety() {
        guard let vault else {
            if !safetyLines.isEmpty { safetyLines = [] }
            return
        }
        lastSafetyLook = Date()
        devicesSeen = vault.devicesSignature()
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        let id = deviceID
        let name = AppModel.deviceOwnName(kind: AppModel.deviceOwnKind)
        let build = BuildStamp.number
        let stamp = defaults.double(forKey: lastOutsideBackupKey)
        let outside = [stamp > 0 ? Date(timeIntervalSince1970: stamp) : nil, newestOutsideCopySeen].compactMap { $0 }.max()
        let paths = notes.map(\.relativePath)
        let lastSync = lastReport.map { $0.finishedAt ?? $0.startedAt }
        let conflicts = lastReport?.conflicts.count ?? 0
        // Review of 412: only the newest look may land (two can overlap and finish out of order).
        safetyLookNumber &+= 1
        let number = safetyLookNumber
        safetyAgainTask?.cancel()
        Task { [weak self] in
            let found: SafetyLook = await AppModel.away {
                guard let own = try? Vault(rootURL: root, config: config) else { return SafetyLook(devices: [], inside: nil, looks: [:]) }
                // `devices()` first: it asks iCloud for a line that is not here yet.
                let devices = own.devices()
                return SafetyLook(devices: devices, inside: own.backups().map(\.date).max(),
                                  looks: AppModel.readCopyLooks(root: root, paths: paths),
                                  stillComing: own.devicesStillComing())
            }
            guard let self, self.vault?.rootURL == root, number == self.safetyLookNumber else { return }
            // Review of 412: a device's line is on its way from iCloud. Its download changes
            // nothing the folder reports, so look again in 5 seconds (24 times at most). Meanwhile
            // a device known at the last look stays in the list as it was — it must not vanish,
            // or read as "older", for the seconds its line takes to arrive. Every other row
            // (copies, conflict copies, Reminders sync) is worked out fresh as always.
            var devices = found.devices
            if found.stillComing {
                if self.safetyDevicesRoot == root {
                    let here = Set(devices.map(\.deviceID))
                    devices += self.safetyDevices.filter { !here.contains($0.deviceID) }
                }
                if self.safetyAgainLeft > 0 {
                    self.safetyAgainTask = Task { [weak self] in
                        try? await Task.sleep(nanoseconds: 5_000_000_000)
                        guard !Task.isCancelled, let self else { return }
                        self.safetyAgainLeft -= 1
                        self.refreshSafety()
                    }
                }
            } else {
                self.safetyAgainLeft = 24
            }
            self.safetyDevices = devices
            self.safetyDevicesRoot = root
            // Build 423: a device on an older build can take an alarm off; Settings names it.
            let older = Alarms.olderDevices(devices, thisDeviceID: id)
            if older != self.olderAlarmDevices { self.olderAlarmDevices = older }
            let lines = SafetyCheck.lines(SafetyCheck.Facts(
                devices: devices, thisDeviceID: id, thisDeviceName: name, thisBuild: build,
                newestInsideCopy: found.inside, newestOutsideCopy: outside, notePaths: paths,
                lastSync: lastSync, syncConflicts: conflicts, looks: found.looks))
            if self.safetyLines != lines {
                self.safetyLines = lines
                self.log("safety: \(SafetyCheck.summary(lines).lowercased())")
            }
            self.watchSafetyWhileItWarns()
        }
    }

    /// Build 413: **while Safety warns, the devices folder is looked at every 5 seconds.** His
    /// try of 412: the "Safety: …" line at the foot of the side bar stayed until he pressed it.
    /// The folder watch of 412 sees a new or replaced file, but not one iCloud changes in place —
    /// and that is how a device already known brings its new build. A look is three files' names,
    /// sizes and dates (`devicesSignature`), no file is opened; it stops when the Devices line no longer warns.
    private var safetyPollTask: Task<Void, Never>?
    /// Review of 413: only while the **Devices** line warns — no other line can be cleared by a
    /// device's file, so a standing warning about copies costs nothing here.
    private var devicesLineWarns: Bool { safetyLines.contains { $0.kind == .devices && $0.needsALook } }
    private func watchSafetyWhileItWarns() {
        guard devicesLineWarns else {
            safetyPollTask?.cancel()
            safetyPollTask = nil
            return
        }
        guard safetyPollTask == nil else { return }
        safetyPollTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 5_000_000_000)
                guard !Task.isCancelled, let self else { return }
                guard let vault = self.vault, self.devicesLineWarns else {
                    self.safetyPollTask = nil
                    return
                }
                if vault.devicesSignature() != self.devicesSeen {
                    self.log("safety: a device's line changed, looking again")
                    self.refreshSafety()
                }
            }
        }
    }

    /// What `refreshSafety` reads from disk, off the main thread.
    private struct SafetyLook: Sendable {
        var devices: [VaultDevice]
        var inside: Date?
        var looks: [String: SafetyCheck.NoteLook]
        var stillComing = false
    }
    private var safetyLookNumber = 0
    private var safetyAgainLeft = 24
    private var safetyAgainTask: Task<Void, Never>?
    /// The devices of the last landed look, and the notes folder they belong to.
    private var safetyDevices: [VaultDevice] = []
    private var safetyDevicesRoot: URL?

    /// Build 379: reads each suspected copy and its original, so Safety can say whether the
    /// copy really differs. Only looks; off the main thread.
    nonisolated static func readCopyLooks(root: URL, paths: [String]) -> [String: SafetyCheck.NoteLook] {
        let known = Set(paths)
        var out: [String: SafetyCheck.NoteLook] = [:]
        for copy in SafetyCheck.strayCopies(among: paths) {
            guard let original = SafetyCheck.originalPath(of: copy, among: known) else { continue }
            for path in [copy, original] where out[path] == nil {
                let url = root.appendingPathComponent(path)
                let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
                let modified = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
                let text = size < 500_000 ? try? String(contentsOf: url, encoding: .utf8) : nil
                out[path] = SafetyCheck.NoteLook(size: size, modified: modified, text: text)
            }
        }
        return out
    }

    // MARK: The second copy, outside the vault (build 308, hardening-13)

    /// What this device is called in the Settings line about the second copy.
    static var thisDevice: String {
        #if os(macOS)
        return "this Mac"
        #else
        return UIDevice.current.userInterfaceIdiom == .pad ? "this iPad" : "this iPhone"
        #endif
    }

    /// The device's own storage for the second copy: the app's Application Support folder,
    /// which is not in iCloud Drive and not inside the vault.
    private var deviceBackupPlace: URL? {
        try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                     appropriateFor: nil, create: true)
    }

    /// The folder he chose for the second copy, or nil when none is chosen or it cannot be
    /// reached. Not `resolveBookmark`: that one re-stores a stale bookmark as the **vault's**.
    private func chosenBackupPlace() -> URL? {
        guard let data = defaults.data(forKey: outsideBackupBookmarkKey) else { return nil }
        var stale = false
        #if os(macOS)
        let options: URL.BookmarkResolutionOptions = [.withSecurityScope]
        #else
        let options: URL.BookmarkResolutionOptions = []
        #endif
        return try? URL(resolvingBookmarkData: data, options: options, relativeTo: nil, bookmarkDataIsStale: &stale)
    }

    /// He picked a folder (say, one in Dropbox) for the second copy. Remembered once; a copy
    /// is made there straight away, so he sees at once that it works.
    func chooseOutsideBackupFolder(_ url: URL) {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let chosen = url.standardizedFileURL.resolvingSymlinksInPath().path
        if let vault, chosen == vault.rootURL.path || chosen.hasPrefix(vault.rootURL.path + "/") {
            errorMessage = "Choose a folder outside your notes folder. A copy kept inside it would be lost together with it."
            return
        }
        #if os(macOS)
        let data = try? url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil)
        #else
        let data = try? url.bookmarkData(options: [.minimalBookmark], includingResourceValuesForKeys: nil, relativeTo: nil)
        #endif
        guard let data else {
            errorMessage = "PARAGON could not remember that folder. Choose another one."
            return
        }
        defaults.set(data, forKey: outsideBackupBookmarkKey)
        defaults.set(url.lastPathComponent, forKey: outsideBackupNameKey)
        outsideBackupProblem = nil
        newestOutsideCopySeen = nil
        refreshBackups()
        backUpOutside(reason: "manual", force: true)
    }

    /// Back to keeping the second copy on this device.
    func keepOutsideBackupOnDevice() {
        defaults.removeObject(forKey: outsideBackupBookmarkKey)
        defaults.removeObject(forKey: outsideBackupNameKey)
        outsideBackupProblem = nil
        newestOutsideCopySeen = nil
        refreshBackups()
        backUpOutside(reason: "manual", force: true)
    }

    /// True while the second copy is being made, so Settings can say so: the first one copies
    /// every picture and can take a while, and "Not yet" read as "not working".
    @Published private(set) var outsideBackupRunning = false

    /// Makes the second copy — notes, settings, pictures and sketches — outside the vault, on a
    /// thread of its own like the daily copy (never the main thread: with pictures this is the
    /// biggest copy the app makes). Once a day, after the daily copy; `force` for "Back up now"
    /// and for a folder just chosen. A chosen folder that cannot be reached is said in
    /// Settings, and the copy goes to this device meanwhile rather than nowhere.
    private func backUpOutside(reason: String, force: Bool = false) {
        guard let vault else { return }
        #if DEBUG
        if TestVault.isWanted { return }
        #endif
        let today = DateOnly.today().description
        // Once a day — but one that has never been made is always due (review round 3), whatever
        // the day's mark says: Settings showed "Not yet" beside a first copy inside the vault.
        let neverMade = defaults.double(forKey: lastOutsideBackupKey) == 0
        guard force || neverMade || defaults.string(forKey: lastOutsideBackupDayKey) != today else { return }
        guard !isRestoring else { return }
        if notes.isEmpty, !notesWaitingForCloud.isEmpty { return }
        // Audit finding 30a: the day's copy waits for notes still coming, as the inside one does.
        if !force, !mayMakeDailyCopy(partMadeToday: outsidePartDay == today) { return }
        guard !outsideBackupRunning else { return }
        let chosen = chosenBackupPlace()
        let wantedChosen = defaults.data(forKey: outsideBackupBookmarkKey) != nil
        guard let place = chosen ?? deviceBackupPlace else { return }
        outsideBackupRunning = true
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        Task { [weak self] in
            let outcome: Result<VaultBackup?, Error> = await AppModel.offMain {
                let scoped = chosen?.startAccessingSecurityScopedResource() ?? false
                defer { if scoped { chosen?.stopAccessingSecurityScopedResource() } }
                return Result { try Vault(rootURL: root, config: config).makeOutsideCopy(in: place, reason: reason) }
            }
            guard let self else { return }
            self.outsideBackupRunning = false
            guard self.vault?.rootURL == root else { return }
            switch outcome {
            case .success(let made):
                if made?.isWhole ?? true {
                    self.defaults.set(today, forKey: self.lastOutsideBackupDayKey)
                } else {
                    self.outsidePartDay = today
                }
                // Nothing changed since the last one: that copy is still the whole vault, so
                // the date shown stays the day it was made.
                if let made {
                    self.defaults.set(made.date.timeIntervalSince1970, forKey: self.lastOutsideBackupKey)
                    self.log("second copy saved: \(made.folderName)")
                } else if self.defaults.double(forKey: self.lastOutsideBackupKey) == 0 || force {
                    self.defaults.set(Date().timeIntervalSince1970, forKey: self.lastOutsideBackupKey)
                }
                self.outsideBackupProblem = (wantedChosen && chosen == nil)
                    ? "The folder you chose could not be reached, so this copy was kept on \(AppModel.thisDevice). Choose the folder again."
                    : nil
            case .failure(let error):
                self.log("second copy failed: \(error.localizedDescription)")
                self.outsideBackupProblem = "The second copy could not be made: \(error.localizedDescription)"
            }
            self.refreshBackups()
        }
    }

    /// Shows the second copies in Finder (Mac).
    func showOutsideBackupsInFinder() {
        #if os(macOS)
        guard let place = chosenBackupPlace() ?? deviceBackupPlace else { return }
        let scoped = place.startAccessingSecurityScopedResource()
        defer { if scoped { place.stopAccessingSecurityScopedResource() } }
        let folder = Vault.outsideBackupsURL(in: place)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        NSWorkspace.shared.activateFileViewerSelecting([folder])
        #endif
    }

    // MARK: Round 9 (build 316): what the last restore did, and the first day of use

    /// What the last **Restore from the outside copy** did, in one line that stays in Settings
    /// ("Restored 15 notes from 2026-11-13 08:57"). Until build 316 the only sign was a short
    /// message in the main window. Kept on this device, for this vault folder.
    @Published private(set) var lastOutsideRestoreLine: String?
    private let lastOutsideRestoreLineKey = "lastOutsideRestoreLine"
    private let lastOutsideRestoreVaultKey = "lastOutsideRestoreVault"

    private func rememberOutsideRestore(_ line: String, root: URL) {
        defaults.set(line, forKey: lastOutsideRestoreLineKey)
        defaults.set(root.path, forKey: lastOutsideRestoreVaultKey)
        lastOutsideRestoreLine = line
    }

    // MARK: One restore at a time, and nothing beside it (audit finding 30b)

    /// The copy being put back, on disk while that lasts: found at the next start, it means
    /// PARAGON was closed in the middle of it.
    private let restoreUnderWayKey = "restoreUnderWay"
    private let restoreUnderWayVaultKey = "restoreUnderWayVault"

    /// Held like a sync for the whole restore, so the timed sync, a tap on Sync now and the
    /// re-reads all wait: a sync that met half the notes put back would take the missing lines
    /// for removed actions. And every save through the app's own `Vault` is refused meanwhile.
    private func holdForRestore(in vault: Vault) {
        isSyncing = true
        isRestoring = true
        restoreCancelled = false
        restoreStage = backupIsBeingMade ? .waitingForBackup : .copying
        vault.isHeldForRestore = true
    }

    private func letGoAfterRestore(in vault: Vault) {
        restoreLongWait?.cancel()
        restoreLongWait = nil
        restoreStage = nil
        vault.isHeldForRestore = false
        isSyncing = false
        isRestoring = false
        defaults.removeObject(forKey: restoreUnderWayKey)
        defaults.removeObject(forKey: restoreUnderWayVaultKey)
        planWhatWaitedWhileHeld()   // build 425
    }

    /// Where the restore stands, for the cover (`RestoringCover`) and Settings.
    @Published private(set) var restoreStage: RestoreStage?
    private var restoreCancelled = false
    private var restoreLongWait: Task<Void, Never>?

    private var backupIsBeingMade: Bool { dailyBackupRunning || outsideBackupRunning || backupsOffMain > 0 }

    /// **Cancel** on the cover: only while it still waits for a backup. Nothing was touched yet.
    func cancelRestore() {
        guard restoreStage?.mayCancel == true else { return }
        restoreCancelled = true
    }

    /// Waits until no backup is being made: one that ran beside the restore would hold half of
    /// each. True when the copying may start **now** — only then is the mark "restore under way"
    /// written, so a restore that never began is never told as one that was cut off. Otherwise
    /// everything is let go and he is told why: he cancelled, or a backup still ran after two
    /// minutes.
    private func readyToCopy(_ backup: VaultBackup, in vault: Vault) async -> Bool {
        var patience = FrontPatience(limit: 120)
        while !patience.isOver, !restoreCancelled, backupIsBeingMade {
            if restoreStage != .waitingForBackup { restoreStage = .waitingForBackup }
            try? await Task.sleep(for: .milliseconds(500))
            patience.waited(0.5, inFront: Self.runsInFront)
        }
        // From here to the return nothing else runs on the main thread: no Cancel in between.
        if restoreCancelled || backupIsBeingMade {
            letGoAfterRestore(in: vault)
            if restoreCancelled { flash("Cancelled. Nothing was restored.") } else { errorMessage = AppModel.restoreWaitsForBackup }
            drainOutbox()   // lines caught meanwhile were kept
            return false
        }
        restoreStage = .copying
        defaults.set(DayWords.plainWithTime(backup.date), forKey: restoreUnderWayKey)
        defaults.set(vault.rootURL.path, forKey: restoreUnderWayVaultKey)
        restoreLongWait = Task { @MainActor [weak self] in
            var patience = FrontPatience(limit: RestoreStage.longCopy)
            while !patience.isOver, !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                patience.waited(1, inFront: Self.runsInFront)
            }
            guard !Task.isCancelled, let self, self.restoreStage == .copying else { return }
            self.log("the restore takes longer than \(Int(RestoreStage.longCopy)) seconds")
            self.restoreStage = .takingLong
        }
        return true
    }

    /// On the iPhone and iPad: PARAGON is not in the background. A Mac app runs all the time.
    private static var runsInFront: Bool {
        #if os(iOS)
        return UIApplication.shared.applicationState != .background
        #else
        return true
        #endif
    }

    static let restoreWaitsForBackup = "A backup is still being made, so nothing was restored. Try again when it has finished."

    /// Says once that the last restore was cut off, and takes away what it left half-written.
    private func sayIfARestoreWasCutOff() {
        guard let vault, !isRestoring, let stamp = defaults.string(forKey: restoreUnderWayKey),
              defaults.string(forKey: restoreUnderWayVaultKey) == vault.rootURL.path else { return }
        defaults.removeObject(forKey: restoreUnderWayKey)
        defaults.removeObject(forKey: restoreUnderWayVaultKey)
        log("the last restore was cut off")
        let words = "PARAGON was closed while it put back the copy of \(stamp), so some notes may be from that copy and others as they were. No note was removed. To finish, restore that copy again. To go back, restore the last copy made before that. Both are in Settings \u{203A} Backups."
        errorMessage = errorMessage.map { "\($0)\n\n\(words)" } ?? words
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        Task {
            _ = await AppModel.offMain { () -> Bool in
                (try? Vault(rootURL: root, config: config))?.clearRestoreLeftovers()
                return true
            }
        }
    }

    /// True while a restore from the outside copy is at work. It holds `isSyncing` so nothing
    /// else starts; this says which of the two it is, so the sync line reads "Restoring…".
    @Published private(set) var isRestoring = false

    /// The first day PARAGON was used on this device, for **No weekly review yet** on Today.
    /// None was kept before build 316, so it is noted now: today, or the day of the oldest
    /// backup inside the vault when that is earlier (he has used the app at least since then).
    private let firstUseDayKey = "firstUseDay"

    var firstUseDay: DateOnly? { defaults.string(forKey: firstUseDayKey).flatMap { DateOnly($0) } }

    private func noteFirstUseDay() {
        guard vault != nil, defaults.string(forKey: firstUseDayKey) == nil else { return }
        let oldest = backups.map(\.date).min().map { DateOnly($0) }
        let day = [DateOnly.today(), oldest].compactMap { $0 }.min() ?? DateOnly.today()
        defaults.set(day.description, forKey: firstUseDayKey)
    }

    /// **No weekly review yet** on Today (`WeeklyReviewDone.isNoneYetDue`): never while notes
    /// are still coming from iCloud, because a review noted in one of them is not known yet.
    var showsNoWeeklyReviewYet: Bool {
        guard vault != nil, notesWaitingForCloud.isEmpty else { return false }
        return WeeklyReviewDone.isNoneYetDue(last: lastWeeklyReview, firstUse: firstUseDay, today: .today())
    }

    // MARK: Restore from the outside copy (build 315)

    /// What "Restore from the outside copy…" found, for its sheet. Nothing has been changed
    /// while this is on screen.
    struct OutsideRestoreChoice: Equatable {
        enum Finding: Equatable {
            case looking
            case none
            /// The copies that may be put back into this vault, newest first (round 8).
            case copies([OutsideCopy])
        }
        var finding: Finding
        /// Where the copy is kept, in his words: "on this Mac", "in the folder “Dropbox”".
        var placeWords: String
        /// The vault the copy would be put back into: its folder's name.
        var vaultName: String
        /// The folder name of the copy chosen in the list; the newest to begin with.
        var selected: String?

        var selectedCopy: OutsideCopy? {
            guard case .copies(let copies) = finding else { return nil }
            return copies.first { $0.id == selected } ?? copies.first
        }
    }

    static let restoreWaitsForSync = "A sync is running, so nothing was restored. Try again when it has finished."

    @Published private(set) var outsideRestoreChoice: OutsideRestoreChoice?

    /// The date of the newest outside copy the restore sheet found, so **Last made** in
    /// Settings agrees with it. Forgotten when another folder is chosen.
    private var newestOutsideCopySeen: Date?

    /// Where the outside copies are, and the chosen folder when that is it (it needs its
    /// access opened around every read).
    private func outsidePlace() -> (place: URL, chosen: URL?)? {
        #if DEBUG
        // The screen tests never look into the real copies: theirs live in a throwaway folder.
        if TestVault.isWanted {
            return (FileManager.default.temporaryDirectory.appendingPathComponent("paragon-test-outside", isDirectory: true), nil)
        }
        #endif
        let chosen = chosenBackupPlace()
        guard let place = chosen ?? deviceBackupPlace else { return nil }
        return (place, chosen)
    }

    /// Looks for the newest outside copy, off the main thread (counting its notes walks the
    /// whole copy), and shows the question. Changes nothing.
    func lookAtOutsideCopy() {
        guard let vault, let (place, chosen) = outsidePlace() else { return }
        let words = (chosen != nil ? outsideBackupFolderName.map { "in the folder \u{201C}\($0)\u{201D}" } : nil)
            ?? "on \(AppModel.thisDevice)"
        outsideRestoreChoice = OutsideRestoreChoice(finding: .looking, placeWords: words,
                                                    vaultName: vault.rootURL.lastPathComponent)
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        var makeOneFirst = false
        #if DEBUG
        makeOneFirst = TestVault.isWanted
        #endif
        Task { [weak self] in
            let copies: [OutsideCopy] = await AppModel.offMain {
                let scoped = chosen?.startAccessingSecurityScopedResource() ?? false
                defer { if scoped { chosen?.stopAccessingSecurityScopedResource() } }
                guard let copyOfVault = try? Vault(rootURL: root, config: config) else { return [] }
                if makeOneFirst { _ = try? copyOfVault.makeOutsideCopy(in: place, reason: "daily") }
                // Only this vault's copies, and the unmarked ones from before build 315.
                return copyOfVault.outsideCopiesForRestore(in: place)
            }
            guard let self, self.outsideRestoreChoice != nil, self.vault?.rootURL == root else { return }
            self.outsideRestoreChoice?.selected = copies.first?.id
            self.outsideRestoreChoice?.finding = copies.isEmpty ? .none : .copies(copies)
            self.newestOutsideCopySeen = copies.first?.backup.date
            self.refreshBackups()
        }
    }

    /// A press on a copy in the list. Changes nothing but the choice.
    func chooseOutsideCopy(_ copy: OutsideCopy) {
        guard case .copies = outsideRestoreChoice?.finding else { return }
        outsideRestoreChoice?.selected = copy.id
    }

    func cancelOutsideRestore() {
        outsideRestoreChoice = nil
    }

    /// His yes: saves what the vault holds now (inside the vault and beside the outside copy),
    /// puts the copy back, and reads the vault again. Off the main thread: with pictures this
    /// is as big as the copy itself. Nothing is deleted.
    func restoreOutsideCopy() {
        guard let vault, let backup = outsideRestoreChoice?.selectedCopy?.backup,
              let (place, chosen) = outsidePlace() else { return }
        // Review round 8: never while a sync is at work, and no sync starts while this runs.
        guard !isSyncing else {
            outsideRestoreChoice = nil
            errorMessage = AppModel.restoreWaitsForSync
            return
        }
        // The same rule as `restore` (build 261): never while part of the vault is still coming.
        if let reason = partVaultReason(for: "nothing was restored") {
            outsideRestoreChoice = nil
            errorMessage = reason
            return
        }
        fileWaitingCaptures()
        flushPendingEdits()
        // The sheet goes: the cover says how it stands and has Cancel, and on the Mac an open
        // sheet would keep PARAGON from quitting.
        outsideRestoreChoice = nil
        // The restore works off the main thread for up to a minute (`holdForRestore`).
        holdForRestore(in: vault)
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        let device: String = deviceID
        Task { [weak self] in
            guard await self?.readyToCopy(backup, in: vault) == true else { return }
            let outcome: Result<RestoreResult, Error> = await AppModel.offMain {
                let scoped = chosen?.startAccessingSecurityScopedResource() ?? false
                defer { if scoped { chosen?.stopAccessingSecurityScopedResource() } }
                return Result { try Vault(rootURL: root, config: config).restoreOutsideCopy(backup, in: place, deviceID: device) }
            }
            guard let self else { return }
            // Let go on every way out, a failed restore included.
            self.letGoAfterRestore(in: vault)
            guard self.vault?.rootURL == root else { return }
            let stamp = DayWords.plainWithTime(backup.date)
            switch outcome {
            case .success(let result):
                self.log("restored outside copy \(backup.folderName): \(result.written) files, \(result.failed.count) not written")
                // The settings came back with the copy: read them from the file again.
                self.vault?.reloadConfig()
                self.selectedNotePath = nil
                self.reload()
                self.drainOutbox()   // lines caught meanwhile were kept
                // Build 316: the same words stay in Settings, under the button.
                self.rememberOutsideRestore(result.line(stamp: stamp), root: root)
                self.refreshBackups()
                if result.isComplete, result.written == 0 {
                    self.errorMessage = "Nothing was put back: the outside copy from \(stamp) held no files that could be restored. Your notes are as they were."
                } else if result.isComplete {
                    self.flash(result.line(stamp: stamp))
                } else {
                    self.errorMessage = "Restored \(result.written) of \(result.written + result.failed.count) files. "
                        + "\(result.failed.count) could not be written and still hold what they held before: "
                        + result.failed.prefix(5).joined(separator: ", ")
                }
            case .failure(let error):
                self.log("outside copy not restored: \(error.localizedDescription)")
                self.rememberOutsideRestore("The copy of \(stamp) was not restored. Nothing was changed.", root: root)
                self.errorMessage = "The outside copy could not be restored, and nothing was changed: \(error.localizedDescription)"
            }
        }
    }

    /// Saves a copy unless the vault is unchanged since the last one. Returns what was saved.
    @discardableResult
    func backUp(reason: String) -> VaultBackup? {
        guard let vault else { return nil }
        flushPendingEdits()
        // A file iCloud has not sent is a file that cannot be copied, and a backup missing
        // notes without saying so is worse than none.
        fetchCloudFiles()
        do {
            let made = try vault.makeBackup(reason: reason)
            if let made { log("backup saved: \(made.folderName)") }
            refreshBackups()
            return made
        } catch {
            log("backup failed: \(error.localizedDescription)")
            errorMessage = "The backup could not be saved: \(error.localizedDescription)"
            return nil
        }
    }

    func backUpNow() {
        Task { [weak self] in
            guard let self else { return }
            switch await self.backUpOffMain(reason: "manual") {
            case .made(let made):
                self.flash("Backup saved: \(made.noteCount) note\(made.noteCount == 1 ? "" : "s")"
                           + (made.missingWords.map { ", \($0): still coming from iCloud" } ?? ""))
            case .unchanged:
                self.flash("Nothing changed since the last backup")
            case .failed:
                break
            }
            self.backUpOutside(reason: "manual", force: true)
        }
    }

    /// How many copies `backUpOffMain` is making right now; a restore waits for them.
    private var backupsOffMain = 0

    // MARK: The day's copy while notes are still coming (audit finding 30a)

    /// Since when the day's copy waits, and for which folder. Kept on the device: a wait that
    /// began anew with every start never came to its end when he opens PARAGON for minutes only.
    private var dailyCopyWaitsSince: Date? {
        get {
            guard let vault, defaults.string(forKey: "dailyCopyWaitsVault") == vault.rootURL.path else { return nil }
            return defaults.object(forKey: "dailyCopyWaitsSince") as? Date
        }
        set {
            defaults.set(newValue, forKey: "dailyCopyWaitsSince")
            defaults.set(newValue == nil ? nil : vault?.rootURL.path, forKey: "dailyCopyWaitsVault")
        }
    }
    private var dailyCopyRetry: Task<Void, Never>?
    /// The day a copy with notes missing was made, inside and outside: one such copy a day.
    private var insidePartDay: String? {
        get { defaults.string(forKey: "insidePartDay") }
        set { defaults.set(newValue, forKey: "insidePartDay") }
    }
    private var outsidePartDay: String? {
        get { defaults.string(forKey: "outsidePartDay") }
        set { defaults.set(newValue, forKey: "outsidePartDay") }
    }
    /// What Settings says while the day's copy waits; nil when it does not.
    @Published private(set) var dailyCopyWaitWords: String?

    /// The folder is closed or another one opened: the wait belonged to the old one.
    private func forgetDailyCopyWait() {
        dailyCopyRetry?.cancel()
        dailyCopyRetry = nil
        dailyCopyWaitsSince = nil
        insidePartDay = nil
        outsidePartDay = nil
        dailyCopyWaitWords = nil
    }

    /// `DailyCopy.isDue`; when it is not, looks again in five minutes, also on a Mac left open.
    private func mayMakeDailyCopy(partMadeToday: Bool) -> Bool {
        let waiting = notesWaitingForCloud.count
        let stored = dailyCopyWaitsSince
        let since = DailyCopy.waitsSince(stored: stored, waiting: waiting, now: Date())
        if since != stored { dailyCopyWaitsSince = since }
        let waited = since.map { Date().timeIntervalSince($0) } ?? 0
        if DailyCopy.isDue(waiting: waiting, waitedFor: waited, partMadeToday: partMadeToday) {
            if dailyCopyWaitWords != nil { dailyCopyWaitWords = nil }
            return true
        }
        // Once a copy with gaps is made there is no hour to name: its row says what is missing.
        let words = partMadeToday ? nil : since.map {
            DailyCopy.words(waiting: waiting, until: DayWords.time($0.addingTimeInterval(DailyCopy.longestWait)))
        }
        if dailyCopyWaitWords != words { dailyCopyWaitWords = words }
        if dailyCopyRetry == nil {
            log("the day's backup waits: \(waiting) notes still coming")
            dailyCopyRetry = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(300))
                guard !Task.isCancelled else { return }
                self?.dailyCopyRetry = nil
                self?.backUpDaily()
            }
        }
        return false
    }

    enum BackupOutcome { case made(VaultBackup), unchanged, failed }

    /// The same copy as `backUp(reason:)`, made on a thread of its own (build 307, hardening-08):
    /// the before-sync copy ran on the main thread and froze the app for seconds while every
    /// note was copied — the daily copy had been moved off it in build 281, this one was left.
    /// Like `backUpDaily`, a `Vault` of its own is made from the plain folder URL.
    /// Build 425: a copy that failed before a quiet sync has been said (`saysCopyFailed`).
    private var quietCopyFailureSaid = false

    func backUpOffMain(reason: String, quietSync: Bool = false) async -> BackupOutcome {
        guard let vault else { return .failed }
        guard !isRestoring else {
            errorMessage = VaultError.restoreUnderWay.localizedDescription
            return .failed
        }
        backupsOffMain += 1
        defer { backupsOffMain -= 1 }
        flushPendingEdits()
        fetchCloudFiles()
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        let outcome: Result<VaultBackup?, Error> = await AppModel.offMain {
            Result { try Vault(rootURL: root, config: config).makeBackup(reason: reason) }
        }
        guard self.vault?.rootURL == root else { return .failed }
        switch outcome {
        case .success(let made):
            refreshBackups()
            // The second copy too, if the day's has not been made (or none ever): in the
            // background, never waited for.
            if reason != "manual" { backUpOutside(reason: "daily") } // "Back up now" makes its own
            quietCopyFailureSaid = false
            guard let made else { return .unchanged }
            log("backup saved: \(made.folderName)")
            return .made(made)
        case .failure(let error):
            log("backup failed: \(error.localizedDescription)")
            // Build 425: before a sync nobody pressed it is said once, not after every changed date.
            // Its own memory (a sync that works afterwards must not bring the alert back at the
            // next changed date): cleared only when a copy has worked.
            if QuietSyncAfterChange.saysCopyFailed(quiet: quietSync, saidAlready: quietCopyFailureSaid) {
                errorMessage = "The backup could not be saved: \(error.localizedDescription)"
            }
            if quietSync { quietCopyFailureSaid = true }
            return .failed
        }
    }

    /// One copy a day, made at launch and when a vault is opened.
    ///
    /// **On a thread of its own since build 281.** Until then `backUp(reason:)` ran here, on the
    /// main thread, five seconds after launch: copying some 1,400 files out of an iCloud Drive
    /// folder took several seconds, and the first screen froze for them (his 9 November test:
    /// "the app start freezes 5 to 10 seconds"). The copy needs nothing from this object but
    /// the folder, so a `Vault` of its own is made on the GCD thread from the plain URL — the
    /// same shape as `fetchCloudFiles`: a `Vault` is a class the main thread changes, so this
    /// one's is never handed across. The day is marked done when the copy comes back, whatever
    /// it found, as before; a folder changed meanwhile is left alone (`rootURL` is compared).
    private func backUpDaily() {
        guard let vault else { return }
        let today = DateOnly.today().description
        guard defaults.string(forKey: lastBackupDayKey) != today else {
            refreshBackups()
            backUpOutside(reason: "daily")
            return
        }
        // Not while nothing but notes still coming from iCloud is here (build 261): the copy
        // would hold nothing, and the day would be marked done anyway. The background pass calls
        // this again when notes arrive.
        guard !isRestoring else { return }
        if notes.isEmpty, !notesWaitingForCloud.isEmpty { return }
        guard mayMakeDailyCopy(partMadeToday: insidePartDay == today) else { return }
        guard !dailyBackupRunning else { return }
        // Build 414: after a failed copy, not again before a quarter of an hour has gone.
        if let failed = dailyBackupFailed, failed.day == today, Date().timeIntervalSince(failed.at) < 900 { return }
        dailyBackupRunning = true
        flushPendingEdits()
        // A file iCloud has not sent is a file that cannot be copied, and a backup missing
        // notes without saying so is worse than none.
        fetchCloudFiles()
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        let asked = Date().addingTimeInterval(-60)  // a copy's date is its minute
        Task { [weak self] in
            let outcome: Result<VaultBackup?, Error> = await AppModel.offMain {
                Result { try Vault(rootURL: root, config: config).makeBackup(reason: "daily") }
            }
            guard let self else { return }
            self.dailyBackupRunning = false
            guard self.vault?.rootURL == root else { return }
            switch outcome {
            case .success(let made):
                // Build 414: the day is marked done here, when there is a copy (or nothing
                // changed) — no longer "whatever it found".
                // Audit finding 30a: a copy with notes missing leaves the day open for a whole one.
                if made?.isWhole ?? true {
                    self.defaults.set(today, forKey: self.lastBackupDayKey)
                } else {
                    self.insidePartDay = today
                }
                self.dailyBackupFailed = nil
                // Build 425: only a copy made now; one handed back because it is tried again
                // later (`CopyCheck.saysUnchanged`) was saved before.
                if let made, made.date >= asked { self.log("backup saved: \(made.folderName)") }
                self.refreshBackups()
            case .failure(let error):
                // Build 414: a copy that failed leaves the day open and is tried again in a
                // quarter of an hour. He is told once a day, not at every try.
                self.log("backup failed: \(error.localizedDescription)")
                if self.dailyBackupFailed?.day != today {
                    self.errorMessage = "The backup could not be saved: \(error.localizedDescription) PARAGON tries again in a quarter of an hour."
                }
                self.dailyBackupFailed = (today, Date())
                // Nothing else calls this again on a Mac that is left open.
                Task { @MainActor [weak self] in
                    try? await Task.sleep(for: .seconds(905))
                    guard let self, self.vault?.rootURL == root else { return }
                    self.backUpDaily()
                }
            }
            self.backUpOutside(reason: "daily")
        }
    }

    /// Whether the day's copy is being made on its thread, so a second call while it runs (the
    /// background pass, a vault opened twice) does not start a second copy.
    private var dailyBackupRunning = false
    /// Build 414: the day and the moment the day's copy last failed, so it is tried again —
    /// but not at every look, and he is told only once that day.
    private var dailyBackupFailed: (day: String, at: Date)?

    func restore(_ backup: VaultBackup) {
        guard let vault else { return }
        // Review round 8: never while a sync is at work on the same notes.
        guard !isSyncing else {
            errorMessage = AppModel.restoreWaitsForSync
            return
        }
        // A restore reaches across the whole vault like a sync (build 261). Notes still coming
        // from iCloud are exactly what made a full vault look empty in build 100 — a moment
        // when restoring is tempting and wrong.
        if let reason = partVaultReason(for: "nothing was restored") {
            errorMessage = reason
            return
        }
        fileWaitingCaptures()
        flushPendingEdits()
        // Audit finding 30b: off the main thread, and nothing else saves or syncs meanwhile.
        holdForRestore(in: vault)
        let root: URL = vault.rootURL
        let config: VaultConfig = vault.config
        let device: String = deviceID
        Task { [weak self] in
            guard await self?.readyToCopy(backup, in: vault) == true else { return }
            let outcome: Result<RestoreResult, Error> = await AppModel.offMain {
                Result { try Vault(rootURL: root, config: config).restore(backup, deviceID: device) }
            }
            guard let self else { return }
            self.letGoAfterRestore(in: vault)
            guard self.vault === vault else { return }
            switch outcome {
            case .success(let result): self.restored(backup, result)
            case .failure(let error):
                self.errorMessage = "The backup could not be restored: \(error.localizedDescription)"
            }
        }
    }

    private func restored(_ backup: VaultBackup, _ result: RestoreResult) {
        log("restored \(backup.folderName): \(result.written) files, \(result.failed.count) not written")
        // The settings came back with the copy: read them from the file again.
        vault?.reloadConfig()
        selectedNotePath = nil
        reload()
        drainOutbox()   // lines caught meanwhile were kept
        refreshBackups()
        if result.isComplete, result.written == 0 {
            // Build 307 (hardening-02): "Restored 0 files" read like success.
            errorMessage = "Nothing was put back: the copy \(backup.folderName) held no files that could be restored. Your notes are as they were."
        } else if result.isComplete {
            flash("Restored \(result.written) file\(result.written == 1 ? "" : "s") from \(backup.folderName)")
        } else {
            // The rest of the vault is restored; these files are still as they were.
            errorMessage = "Restored \(result.written) of \(result.written + result.failed.count) files. "
                + "\(result.failed.count) could not be written and still hold what they held before: "
                + result.failed.prefix(5).joined(separator: ", ")
        }
    }

    func showBackupsInFinder() {
        #if os(macOS)
        guard let vault else { return }
        try? FileManager.default.createDirectory(at: vault.backupsURL, withIntermediateDirectories: true)
        NSWorkspace.shared.activateFileViewerSelecting([vault.backupsURL])
        #endif
    }

    // MARK: Sync

    /// Rehearses a sync on a copy of the vault and a copy of Reminders, so the report shows
    /// exactly what a real sync would do without changing anything.
    func previewSync() async {
        guard let vault, !isSyncing else { return }
        // The same rule as `syncNow` (build 261): a rehearsal of part of the vault reports on
        // something that is not his vault.
        if let reason = partVaultReason(for: "the rehearsal was not started") {
            errorMessage = reason
            return
        }
        flushPendingEdits()
        isSyncing = true
        defer { planWhatWaitedWhileHeld() }   // build 425: runs after the line below
        defer { isSyncing = false }
        let temporary = FileManager.default.temporaryDirectory
            .appendingPathComponent("ams-para-preview-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: temporary) }
        do {
            guard try await remindersStore.requestAccess() else {
                errorMessage = "PARAGON needs full access to Reminders. You can grant it in \(DeviceWords.systemSettings) › Privacy & Security › Reminders."
                return
            }
            // Audit finding 39: every note is copied on another thread. Here it held the whole
            // app until the last file was written. It is a rehearsal on a copy: a note saved
            // while the copy runs is in it as it was before or after that save.
            let root: URL = vault.rootURL
            let config: VaultConfig = vault.config
            let failed: String? = await AppModel.offMain { () -> String? in
                do {
                    try Vault(rootURL: root, config: config).copyContents(to: temporary)
                    return nil
                } catch {
                    return error.localizedDescription
                }
            }
            if let failed {
                errorMessage = failed
                return
            }
            guard self.vault?.rootURL == root else { return }
            let rehearsal = try Vault(rootURL: temporary)
            let store = InMemoryRemindersStore()
            let lists = try await remindersStore.listNames()
            var records: [ReminderRecord] = []
            for list in lists { records += try await remindersStore.reminders(inList: list) }
            store.seed(lists: lists, records: records)
            let engine = SyncEngine(vault: rehearsal, store: store, deviceID: deviceID, config: vault.config)
            // A rehearsal on copies: it shows a mass change, it never needs a yes for one.
            let report = try await engine.run(allowMassChanges: true)
            reportToShow = report
            reportIsPreview = true
            activeSheet = .syncReport
            log("sync preview: \(report.summary)")
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func showLastReport() {
        guard let lastReport else { return }
        reportToShow = lastReport
        reportIsPreview = false
        activeSheet = .syncReport
    }

    /// A sync was asked for while notes were still coming from iCloud (build 283). The first
    /// `reload()` that finds the whole vault here starts it; nothing has to be pressed again.
    @Published private(set) var syncWaitsForCloud = false
    /// Set by a press on the sync line (build 285): Settings scrolls to Reminders sync once.
    @Published var settingsJumpToSync = false
    /// Build 394: words a Jump row asks Settings to put in its search field. Settings takes them once.
    @Published var settingsSearchRequest: String?
    /// Build 400 (his 398 try-out, 3.1): Jump asks for the Settings window by raising this;
    /// `OpensSettingsWindow` answers with SwiftUI's openSettings. The old AppKit selector
    /// (showSettingsWindow:) does nothing on current macOS, so Return on a Setting row did nothing.
    @Published var settingsWindowRequest = 0
    /// Build 405: the question the Ask your notes page opens with (from a Jump row), or empty.
    @Published var askQuestion = ""
    /// Build 405: a note was opened from Ask your notes. A count, never a latch: the iPhone
    /// hears it and chooses the tab that can show a note.
    @Published var askNoteOpened = 0
    /// Build 300: the iPhone sync button's "Sync settings…" asks the tab in front to push Settings.
    @Published var phoneSyncSettingsRequests = 0

    /// Build 307 (hardening-05): a sync that would cancel or delete a lot stopped before changing
    /// anything, and this is what it would do. Shown as a question with **Do it** and **Cancel**.
    @Published var massChangeQuestion: MassChangeSummary?
    /// Build 307 (hardening-12): a note went to Deleted and still has open reminders.
    @Published var reminderQuestion: ReminderQuestion?
    /// Audit 49: every note deleted gets its own question, one after the other.
    private var reminderQuestions = SyncWait.Questions<ReminderQuestion>()

    func askAboutReminders(_ question: ReminderQuestion) {
        reminderQuestions.ask(question)
        if reminderQuestion == nil { reminderQuestion = reminderQuestions.current }
    }

    /// The question on screen went away; the next one comes when its alert is off the screen.
    func reminderQuestionClosed() {
        guard reminderQuestion != nil else { return }
        reminderQuestion = nil
        reminderQuestions.answered()
        nextReminderQuestion()
    }

    /// Build 425: a note that is back needs its reminders; nothing is asked about them.
    func dropReminderQuestions(answeredBy back: Note) {
        let isAbout: (ReminderQuestion) -> Bool = { PutBack.place(of: $0.note, among: [back]) != nil }
        reminderQuestions.drop(where: isAbout)
        guard let shown = reminderQuestion, isAbout(shown) else { return }
        reminderQuestion = nil
        nextReminderQuestion()
    }

    private func nextReminderQuestion() {
        guard reminderQuestions.current != nil else { return }
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(600))
            guard let self, self.reminderQuestion == nil else { return }
            self.reminderQuestion = self.reminderQuestions.current
        }
    }

    /// Audit 21: the last sync stopped to ask and has not been answered. The sync ring says so
    /// until a sync finishes; before, one line showed for two seconds and a half, and the ring
    /// went on saying "Synced" with the old time.
    @Published private(set) var syncStoppedToAsk = false

    /// Build 425: `afterChange` marks the quiet sync after a changed date (it may do without a
    /// new copy of the notes when one younger than an hour is there). What follows a sync is
    /// planned here, in one place, when the run is over.
    func syncNow(force: Bool = false, quietly: Bool = false, allowMassChanges: Bool = false, afterChange: Bool = false) async {
        guard vault != nil, !isSyncing else { return }
        let end = SyncEndBox()
        // Before the first wait: "no further" said from here on is for this run.
        syncStop.clear()
        let changesAtStart = changeSyncCount
        let removalDueAtStart = removalSyncDue
        await runSync(force: force, quietly: quietly, allowMassChanges: allowMassChanges, afterChange: afterChange, end: end)
        guard !isSyncing else { return }
        planAfterSync(end.value, changesAtStart: changesAtStart, removalDueAtStart: removalDueAtStart)
    }

    /// How a run ended, written by `runSync` for `syncNow`.
    private final class SyncEndBox { var value = QuietSyncAfterChange.End.notRun }

    private func runSync(force: Bool, quietly: Bool, allowMassChanges: Bool, afterChange: Bool, end: SyncEndBox) async {
        guard let vault, !isSyncing else { return }
        // Build 319: the notes have left this folder (or are being moved): no Reminders sync
        // from here, or two folders would both talk to the same lists.
        // Review of build 319: asked afresh before EVERY sync, not taken from the last
        // 30-second look. A sync right after launch (the timer, an intent in a background
        // start, the wait for iCloud ending) ran before the first look and would have synced
        // the folder the notes had left.
        await refreshOwnFolder()
        guard self.vault === vault, !isSyncing else { return }
        // Build 425: iOS's time was up before the run began.
        if !syncStop.mayGoOn {
            end.value = .toldToStop
            return
        }
        if ownFolder.holdsSync {
            end.value = .held
            if !quietly { flash("Reminders sync is paused: your notes are in another folder now.") }
            return
        }
        // Never sync half a vault. A note that has not arrived from iCloud has no tasks as far
        // as this device can see, and while the engine is careful never to delete a reminder
        // whose note it could not read, a sync in that state is needless risk and produces a
        // report full of warnings. Wait until the vault is all here (build 106).
        // Since build 261 also while a note is being updated: the engine would write task ids
        // into the older copy, over the newer version iCloud has not brought yet.
        // Since build 283 it waits rather than refusing with an alert: nothing has gone wrong,
        // and `reload()` starts it once `SyncWait.step` says the vault is all here.
        if !force, SyncWait.step(waiting: notesWaitingForCloud.count,
                                 updating: notesBeingUpdated.count) == .keepWaiting {
            let alreadyWaiting = syncWaitsForCloud
            syncWaitsForCloud = true
            end.value = .held
            log("sync waits: \(notesWaitingForCloud.count) waiting, \(notesBeingUpdated.count) being updated")
            if !quietly, !alreadyWaiting { flash(SyncWait.message) }
            return
        }
        syncWaitsForCloud = false
        // Build 414: never on the standard settings standing in for the folder's own, which
        // are still coming from iCloud — other lists, another conflict rule, nothing kept apart.
        if vault.reloadConfigIfChanged() { objectWillChange.send() }
        if vault.configIsStandIn {
            takeInSmallFilesThatArrived()
            // Started again by `reload()` once the settings are here.
            syncWaitsForCloud = true
            end.value = .held
            log("sync waits: the folder's settings are still coming from iCloud")
            if !quietly { flash("Reminders sync waits: this folder's settings are still coming from iCloud.") }
            return
        }
        flushPendingEdits()
        // Marked before the copy, which now runs on its own thread (build 307): a second tap
        // while it is being made must not start a second sync.
        isSyncing = true
        defer { isSyncing = false }
        // Build 425: from here every way out is an end; the ones below say which.
        end.value = .failed
        // Build 425 (SYNC-10): a sync that has not ended after five minutes says so. It is
        // not ended by force: it may still be alive, and two at once are worse than a wait.
        // Counted in time awake: after hours held still by iOS the line is not said on
        // waking, only when the sync is still running after another look.
        let stillRunning = Task { [weak self] in
            var awake: TimeInterval = 0
            while awake < SyncRunLimit.saysStillRunningAfter {
                let slice = min(30, SyncRunLimit.saysStillRunningAfter - awake)
                let began = Date()
                try? await Task.sleep(for: .seconds(slice))
                guard !Task.isCancelled else { return }
                awake = QuietSyncAfterChange.awake(soFar: awake, sliceSet: slice, sliceTook: Date().timeIntervalSince(began))
            }
            guard !Task.isCancelled, let self, self.isSyncing else { return }
            self.log("sync: " + SyncRunLimit.stillRunningWords)
            self.flash(SyncRunLimit.stillRunningWords)
        }
        defer { stillRunning.cancel() }
        // Review round 8: with the settings as the file holds them now (the other device may
        // have set a list apart since this one last read them).
        if vault.reloadConfigIfChanged() { objectWillChange.send() }
        // Build 425: the quiet sync after a changed date does without a new copy when a whole
        // one younger than an hour is there; a timed sync and one he presses always make theirs.
        let newestCopy = backups.filter(\.isWhole).map(\.date).max()
        if backsUpBeforeSync, !afterChange || QuietSyncAfterChange.makesCopyFirst(newestWholeCopy: newestCopy, now: Date()) {
            _ = await backUpOffMain(reason: "sync", quietSync: quietly)
        }
        guard self.vault === vault else { return }
        do {
            guard try await remindersStore.requestAccess() else {
                sayQuietSyncProblem("PARAGON needs full access to Reminders. You can grant it in \(DeviceWords.systemSettings) › Privacy & Security › Reminders.", quietly: quietly)
                return
            }
            // The sync works off the main thread, so it gets a vault object of its own (hardening-19);
            // what the screen shows afterwards comes from `reload()`, on the main actor, from the app's own.
            let engineVault = try Vault(rootURL: vault.rootURL, config: vault.config)
            engineVault.isArriving = vault.isArriving   // audit finding 31
            let engine = SyncEngine(vault: engineVault, store: remindersStore,
                                    deviceID: deviceID, config: vault.config)
            // Build 332: what was deleted on this device goes without the two-minute wait.
            // Build 425 (SYNC-9): not one removed a moment ago, while its Undo is still offered.
            let toldRemoved = RemovedHere.handedToSync(removedHereDates, wait: QuietSyncAfterRemoval.waitAfterDelete - 1)
            engine.removedHere = toldRemoved
            // Build 425: the changed dates this sync reads; one changed while it runs is not among them.
            let changesRead = changeSyncCount
            engine.mayGoOn = syncStop.asking
            let report: SyncReport
            switch try await engine.sync(allowMassChanges: allowMassChanges) {
            case .finished(let finished):
                report = finished
                end.value = .finished(changesRead: changesRead, notedForNextRun: finished.tasksNotedForNextRun)
                syncStoppedToAsk = false
                quietSyncProblemSaid = nil
                restartedAfterStop = false
                // Handled, whatever became of each: the reminder is gone, or the task was
                // in a note after all. What he removed while the sync ran stays for the next,
                // and so does a removal Reminders refused: it is still his own.
                guard self.vault === vault else { return }
                if removedHere.isSubset(of: toldRemoved) { removalSyncDue = nil } // no quiet sync of its own for those
                setRemovedHere(removedHere.subtracting(toldRemoved.subtracting(finished.removalsNotDone)))
                // Build 334: a delete made while this sync ran gets its own quiet sync
                // (build 425: planned in `planAfterSync`, when this run is over).
            case .needsConfirmation(let summary):
                // The brake (build 307): nothing was changed. A sync he started asks at once;
                // the timed one never does it by itself — it says so and waits for **Sync now**.
                end.value = .askedFirst
                guard self.vault === vault else { return }
                log("sync stopped: \(summary.message)")
                let saidBefore = syncStoppedToAsk
                syncStoppedToAsk = true
                if quietly {
                    if !saidBefore { flash("Sync stopped: it would change \(summary.total) tasks. Sync now shows them.") }
                } else {
                    afterUpdate { self.massChangeQuestion = summary }
                }
                return
            }
            guard self.vault === vault else { return }
            let failedBefore = lastReport?.writesFailed ?? 0
            lastReport = report
            for warning in report.warnings { log("sync: \(warning)") }
            // Audit 22: the rest was synced; what was refused is said, and tried again next time.
            if report.writesFailed > 0, !quietly || failedBefore == 0 {
                flash("Synced, but \(report.writesFailed) change\(report.writesFailed == 1 ? "" : "s") could not be written. The next sync tries again.")
            }
            // Build 423: a list clash holds only its own note. The rest is synced; the question
            // comes after it — at once when he started the sync, once in words when it was timed.
            if !report.listsToJoin.isEmpty, !allowMassChanges {
                let question = MassChangeSummary(heldJoins: report.listsToJoin)
                let names = Set(report.listsToJoin.map(\.listName))
                if quietly {
                    if !names.isSubset(of: heldJoinsSaid) {
                        flash("Synced. \(names.count == 1 ? "One note was" : "\(names.count) notes were") held back: Sync now asks about \(names.count == 1 ? "it" : "them").")
                    }
                } else {
                    afterUpdate { self.massChangeQuestion = question }
                }
                heldJoinsSaid = names
            } else {
                heldJoinsSaid = []
            }
            // Build 331: a reminder whose task line is gone waits two minutes before it is
            // deleted (the task may be on its way to another note). One quiet sync is planned
            // for the end of that wait, so a task he deleted does not keep its reminder until
            // something else happens to start a sync.
            goneFollowUp?.cancel()
            if report.isWaiting {
                log("sync: \(report.remindersWaitingToGo) reminder(s) wait before they are deleted, \(report.tasksWaitingToCancel) task(s) before they are cancelled")
                goneFollowUp = Task { [weak self] in
                    try? await Task.sleep(for: .seconds(SyncEngine.standardGoneGrace + 5))
                    guard !Task.isCancelled else { return }
                    await self?.syncNow(quietly: true)
                }
            }
            reload()
            refreshSafety()
            refreshAlarms()
            await forgetDeletedListsKeptApart(in: vault)
        } catch SyncEngineError.stopped(let reason) {
            // Build 425 (SYNC-5): the run was held still for long (or told to end) and stopped
            // before its next write. Nothing is wrong; one fresh run follows when the app is
            // awake again, never a second one in a row.
            log("sync stopped half-way (\(reason.rawValue)); nothing was written from the old reading")
            end.value = reason == .toldToStop ? .toldToStop : .heldTooLong
            guard self.vault === vault else { return }
            reload()
            refreshAlarms()
            if SyncRunLimit.startsAfresh(after: reason), !restartedAfterStop {
                restartedAfterStop = true
                afterUpdate { [weak self] in Task { await self?.syncNow(quietly: true) } }
            }
        } catch {
            sayQuietSyncProblem(error.localizedDescription, quietly: quietly)
            if self.vault === vault {
                reload()
                refreshAlarms()
            }
        }
    }

    /// Build 425 (SYNC-8): what a sync could not do. A sync he pressed always says it; a timed
    /// one says the same thing once, not every 15 minutes, until a sync has finished again.
    private var quietSyncProblemSaid: String?
    /// Build 425 (SYNC-5): one fresh run was already started after a run that stopped half-way.
    private var restartedAfterStop = false

    private func sayQuietSyncProblem(_ words: String, quietly: Bool) {
        log("sync problem\(quietly ? " (timed)" : ""): \(words)")
        guard !quietly || QuietSyncProblem.says(words, lastSaid: quietSyncProblemSaid) else { return }
        quietSyncProblemSaid = quietly ? words : nil
        errorMessage = words
    }

    /// Review round 8: a list this device set apart that is no longer in Reminders is forgotten,
    /// so a later list with the same name is asked about like any new one. Lists set apart on
    /// the other device are left to that device.
    private func forgetDeletedListsKeptApart(in vault: Vault) async {
        guard !vault.config.listsKeptApart.isEmpty, let lists = try? await remindersStore.lists(),
              self.vault === vault else { return }
        vault.reloadConfigIfChanged()
        let here = Set(lists.map(\.id).filter { !$0.isEmpty })
        let kept = ListsKeptApart.droppingDeleted(deviceID: deviceID, deviceListIDs: here, from: vault.config.listsKeptApart)
        guard kept != vault.config.listsKeptApart else { return }
        let gone = vault.config.listsKeptApart.filter { !kept.contains($0) }.map(\.name).joined(separator: ", ")
        var changed = vault.config
        changed.listsKeptApart = kept
        // Build 414: a tidy-up nobody asked for says nothing when the settings cannot be
        // written just now (an older copy, a newer one coming); the next sync tries again.
        do {
            try vault.save(config: changed)
            objectWillChange.send()
        } catch {
            log("kept-apart tidy-up waits: \(error.localizedDescription)")
            return
        }
        log("kept apart no longer (list deleted in Reminders): \(gone)")
    }

    /// Build 331: the one quiet sync planned for reminders that wait before they are deleted.
    private var goneFollowUp: Task<Void, Never>?

    private func scheduleAutoSync() {
        autoSyncTask?.cancel()
        autoSyncTask = nil
        let minutes = autoSyncMinutes
        guard minutes > 0, vault != nil else { return }
        autoSyncTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(minutes * 60))
                guard !Task.isCancelled else { break }
                await self?.syncNow(quietly: true)
            }
        }
    }
}

#if os(macOS)
/// Lets any NSHostingView, whatever its content type, drop its intrinsic content size.
@MainActor protocol IntrinsicSizingResettable: AnyObject {
    /// Returns true when something changed.
    func resetIntrinsicSizing() -> Bool
}

extension NSHostingView: IntrinsicSizingResettable {
    func resetIntrinsicSizing() -> Bool {
        guard !sizingOptions.isEmpty else { return false }
        sizingOptions = []
        invalidateIntrinsicContentSize()
        return true
    }
}
#endif


/// The device id's second home (build 307). A plain generic-password item, this device only.
enum DeviceIDKeychain {
    /// Named by bundle id, so the Mac Debug build (….dev) never picks up the real app's id.
    private static var service: String { "PARAGON device id \(Bundle.main.bundleIdentifier ?? "")" }

    private static var query: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: "deviceID",
         kSecAttrSynchronizable as String: false]
    }

    static func read() -> String? {
        var q = query
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data, let id = String(data: data, encoding: .utf8), !id.isEmpty else { return nil }
        return id
    }

    static func write(_ id: String) {
        SecItemDelete(query as CFDictionary)
        var q = query
        q[kSecValueData as String] = Data(id.utf8)
        q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(q as CFDictionary, nil)
    }
}
