import SwiftUI
import ParagonCore
import MetricKit
#if os(macOS)
import AppKit
#endif

@main
struct ParagonApp: App {
    // The one model (build 317): the actions in Shortcuts and Siri use the same one, also
    // when the system has started the app in the background and no window exists.
    @StateObject private var model = AppModel.shared
    // Only so the reminders' delegate is in place before launch finishes: a press on a
    // notification can start the app from cold (builds 234 and 270).
    #if os(iOS)
    @UIApplicationDelegateAdaptor(ReminderAppDelegate.self) private var reminderDelegate
    #else
    @NSApplicationDelegateAdaptor(ReminderAppDelegate.self) private var reminderDelegate
    #endif
    @AppStorage("showMenuBarItem") private var showMenuBarItem = true
    @AppStorage("showSyncMenuBarItem") private var showSyncMenuBarItem = true
    static let plannerWindowID = "planner"
    /// Build 394: the picture run asks for night; only together with the test vault.
    static let picturesAtNight: Bool = {
        let args = ProcessInfo.processInfo.arguments
        return args.contains("-paragon-night") && args.contains("-paragon-test-vault")
    }()
    /// Build 422: the picture run asks for day on a Mac that is set to dark; test vault only.
    static let picturesByDay: Bool = {
        let args = ProcessInfo.processInfo.arguments
        return args.contains("-paragon-day") && args.contains("-paragon-test-vault")
    }()
    /// The main window's name, so the menu bar clock's **Show PARAGON** can open a fresh one when
    /// it was closed (build 257's review).
    static let mainWindowID = "main"
    /// The Map's own window on the Mac (build 285): one only, big, beside the main window.
    static let mapWindowID = "map"

    var body: some Scene {
        WindowGroup(id: ParagonApp.mainWindowID) {
            ContentView()
                .environmentObject(model)
                // A link opened while this window is up (a click on the Today's plan widget)
                // goes to this window and does not make a second one (build 276).
                .modifier(TakesLinksInOpenWindow())
                // Audit finding 30b: while a backup is put back, the window says so.
                .modifier(RestoringCover(model: model))
                .onAppear { StartRecord.firstScreen() }
                #if os(macOS)
                .modifier(OpensSettingsWindow(model: model))
                #endif
                // Build 317: a press on a note in the system search opens it here.
                .modifier(SystemSearchLink(model: model))
                // Build 381: the All keys window (AllKeysWindow.swift).
                .modifier(AllKeysHost())
                // Build 394: the How it works pictures by night (`-paragon-night`, test vault only).
                .preferredColorScheme(ParagonApp.picturesAtNight ? .dark : (ParagonApp.picturesByDay ? .light : nil))
                #if os(macOS)
                // The Mac's windows follow the app's appearance, not the colour scheme asked for.
                .onAppear {
                    if ParagonApp.picturesAtNight { NSApp.appearance = NSAppearance(named: .darkAqua) }
                    else if ParagonApp.picturesByDay { NSApp.appearance = NSAppearance(named: .aqua) }
                }
                #endif
                #if !os(macOS)
                // Build 393: the sheet that Help › About this screen opens.
                .modifier(HelpAboutHost())
                #endif
        }
        .commands {
            // `replacing:`, not `after:`. A WindowGroup puts its own "New Window" in this
            // group with ⌘N already on it, and the system item wins: adding a second ⌘N
            // after it meant ⌘N opened an empty second window and never the sheet
            // (build 120). Replacing the group takes New Window out and gives ⌘N back.
            CommandGroup(replacing: .newItem) {
                Button("New…") { model.activeSheet = .newNote }
                    .keyboardShortcut("n", modifiers: [.command])
                    .disabled(model.vault == nil)
                Button("Quick Capture…") { model.activeSheet = .quickCapture }
                    .keyboardShortcut("n", modifiers: [.command, .shift])
                #if os(macOS)
                // Build 365: Record a Thought on the Mac (⌥⌘R), and into today's note.
                RecordThoughtCommands()
                // Build 403: the mails chosen in Apple Mail become Inbox tasks.
                Button("Send Mail to PARAGON") { MailBridge.send(model: model) }
                #endif
                // Round 9 (build 316): no dots; it opens no dialog.
                Button("Search Everywhere") { model.section = .search }
                    .keyboardShortcut("f", modifiers: [.command, .shift])
                    .disabled(model.vault == nil)
                Button("Sync with Reminders") { Task { await model.syncNow() } }
                    .keyboardShortcut("r", modifiers: [.command, .shift])
                    .disabled(model.vault == nil || model.isSyncing)
                // The Work section's shortcut. Deliberately not ⌥⌘W, which macOS keeps for
                // closing every window, and deliberately not named in the manual.
                Button(model.workRevealed ? "Hide Work" : "Work") {
                    if model.workRevealed { model.hideWork() } else { model.revealWork() }
                }
                .keyboardShortcut("w", modifiers: [.command, .control])
                .disabled(model.vault == nil)
            }
            // Its own menu, so the shortcuts work wherever the focus happens to be — the
            // toolbar buttons only exist while a note is open.
            CommandMenu("Go") {
                // Build 393 (pick 1): one small field that goes to a screen or a note by name.
                // Build 394 (his pick): ⌘J — J for Jump. ⌘K is All Keys, as in his other apps.
                Button("Jump to\u{2026}") { model.toggleJump() }
                    .keyboardShortcut("j", modifiers: [.command])
                    .disabled(model.vault == nil)
                // Build 405 (his pick): a question, answered on the device from his notes.
                // ⇧⌘A — A for Ask; no other menu line of PARAGON has it.
                Button("Ask Your Notes\u{2026}") { model.openAsk() }
                    .keyboardShortcut("a", modifiers: [.command, .shift])
                    .disabled(model.vault == nil)
                Divider()
                #if os(macOS)
                // The planner is the Time Blocks section itself since build 150. This is the
                // extra he asked to keep: the same three parts in a window of their own, which
                // can stay up while a note is open in the main window.
                PlannerMenuButton()
                    .disabled(model.vault == nil)
                MapMenuButton()
                    .disabled(model.vault == nil)
                Divider()
                #endif
                // Arrows, not the browsers' \u{2318}[ and \u{2318}]: on a Swedish keyboard those
                // brackets are \u{2325}8 and \u{2325}9, so the shortcut would be a three-finger
                // chord and the menu would advertise a key he does not have.
                // Round 7 (build 314): ⌘1 to ⌘5 for the sidebar's first five rows.
                // Round 8 (build 315): ⌘6 Projects and ⌘7 Weekly review follow them.
                ForEach(Array(SidebarGroups.numbered.enumerated()), id: \.offset) { index, key in
                    if let section = SidebarSection.all.first(where: { $0.key == key }) {
                        Button(section.title) { model.section = section }
                            .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: [.command])
                            .disabled(model.vault == nil)
                    }
                }
                Divider()
                #if os(macOS)
                // Not ⌥⌘W (macOS closes every window with it) and not ⌃⌘W (Work).
                Button("Close Note") { model.closeNote() }
                    .keyboardShortcut(.upArrow, modifiers: [.command, .control])
                    .disabled(!WindowColumns.canCloseNote(section: model.section?.key, noteOpen: model.selectedNotePath != nil))
                #endif
                // Build 393 (pick 6): the note open now, shown on the Map (no key of its own).
                Button("Show on the Map") {
                    if let note = model.note(at: model.selectedNotePath) { model.showOnMap(note) }
                }
                .disabled(model.note(at: model.selectedNotePath).map { !model.hasMapBox($0) } ?? true)
                Button("Back") { model.goBack() }
                    .keyboardShortcut(.leftArrow, modifiers: [.command, .control])
                    .disabled(!model.canGoBack)
                Button("Forward") { model.goForward() }
                    .keyboardShortcut(.rightArrow, modifiers: [.command, .control])
                    .disabled(!model.canGoForward)
            }
            #if os(macOS)
            // Round 8 (build 315): Edit › Find in Note, with Apple's own find bar over the
            // note's text. ⌘F here; ⇧⌘F stays Search Everywhere (round 7). ⌘G and ⇧⌘G are the
            // Mac's own keys for next and previous.
            CommandGroup(after: .textEditing) {
                Button("Find in Note") { model.findInNote() }
                    .keyboardShortcut("f", modifiers: [.command])
                    .disabled(model.selectedNotePath == nil)
                Button("Find Next") { NoteFind.run(.next) }
                    .keyboardShortcut("g", modifiers: [.command])
                    .disabled(model.selectedNotePath == nil)
                Button("Find Previous") { NoteFind.run(.previous) }
                    .keyboardShortcut("g", modifiers: [.command, .shift])
                    .disabled(model.selectedNotePath == nil)
            }
            // Build 287/288: Format › Bold, Italic, Strikethrough, Heading, sent to the note's text view.
            CommandGroup(replacing: .textFormatting) {
                Button("Bold") { NSApp.sendAction(#selector(LinkingTextView.paragonBold(_:)), to: nil, from: nil) }
                    .keyboardShortcut("b", modifiers: [.command])
                Button("Italic") { NSApp.sendAction(#selector(LinkingTextView.paragonItalic(_:)), to: nil, from: nil) }
                    .keyboardShortcut("i", modifiers: [.command])
                Button("Strikethrough") { NSApp.sendAction(#selector(LinkingTextView.paragonStrike(_:)), to: nil, from: nil) }
                    .keyboardShortcut("x", modifiers: [.command, .shift])
                Button("Heading") { NSApp.sendAction(#selector(LinkingTextView.paragonHeading(_:)), to: nil, from: nil) }
                    .keyboardShortcut("h", modifiers: [.command, .option])
            }
            #endif
            CommandGroup(replacing: .help) {
                #if os(macOS)
                HelpMenuButtons()
                #else
                // Build 393 (pick 21): the iPad's keyboard menu; the part for the screen he is on.
                Button("About this screen") { HelpDesk.shared.askAboutThisScreen() }
                    .accessibilityIdentifier("help.aboutThisScreen")
                #endif
                // Build 382: ⇧⌘? (caught in AllKeysHost, the system keeps it for its own Help menu otherwise) opens the All keys window (it was How PARAGON Works's key).
                // Build 394: ⌘K, as in his other apps; ⇧⌘? still opens it (caught in AllKeysHost).
                Button("All Keys") { KeysDesk.shared.showKeys = true }
                    .keyboardShortcut("k", modifiers: [.command])
                Button("Copy Diagnostics") { model.copyDiagnostics() }
                    // Not ⌥⌘D: that is macOS's own "hide the Dock" and never reaches the app.
                    .keyboardShortcut("d", modifiers: [.command, .control])
            }
        }
        #if os(macOS)
        // The extra window, opened from Go \u{203a} Plan the Day. The planner itself is the
        // Time Blocks section; this keeps a copy of it up while a note is open. The iPhone has
        // no windows, and no need of one: there the section is the whole planner.
        Window("Plan", id: ParagonApp.plannerWindowID) {
            PlannerView()
                .environmentObject(model)
                // This window has no timer bar, so no Focus on this (build 256).
                .environment(\.focusBarShown, false)
                .frame(minWidth: 720, minHeight: 480)
                .modifier(HandsInMainWindowOpener(model: model))
                .modifier(RestoringCover(model: model))
        }
        .defaultSize(width: 900, height: 620)
        // Build 285, his ask: the Map in a window of its own, so it has the whole width a
        // drawing needs instead of the middle column. `Window`, not `WindowGroup`: there is
        // only ever one, and asking again brings it to the front.
        Window("Map", id: ParagonApp.mapWindowID) {
            MapView(ownWindow: true)
                .environmentObject(model)
                .environment(\.focusBarShown, false)
                .frame(minWidth: 640, minHeight: 420)
                .modifier(HandsInMainWindowOpener(model: model))
                .modifier(RestoringCover(model: model))
        }
        .defaultSize(width: 1200, height: 800)
        MenuBarExtra(isInserted: $showMenuBarItem) {
            VStack(spacing: 0) {
                QuickCaptureView(compact: true)
                Divider()
                // Build 365: Record a Thought from the menu bar window.
                MacRecordRow()
                Divider()
                // Build 403: the mails chosen in Mail, into the Inbox.
                MacMailRow()
            }
            .environmentObject(model)
            .modifier(HandsInMainWindowOpener(model: model))
        } label: {
            // Build 387: the hand-drawn capture tray in PARAGON coral, with no words (the
            // `Text` here was drawn beside the tray and made the icon 181 wide).
            Image(nsImage: MenuBarSyncLabel.tray())
                .accessibilityLabel("PARAGON quick capture")
        }
        .menuBarExtraStyle(.window)
        // Build 303: the sync clock ring, its own item beside the capture tray.
        MenuBarExtra(isInserted: $showSyncMenuBarItem) {
            MenuBarSyncMenu()
                .environmentObject(model)
        } label: {
            MenuBarSyncLabel()
                .environmentObject(model)
        }
        .menuBarExtraStyle(.menu)
        Settings {
            SettingsView()
                .environmentObject(model)
                .modifier(HandsInMainWindowOpener(model: model))
                // The restore is started here; its Cancel and Quit are here too.
                .modifier(RestoringCover(model: model))
        }
        WindowGroup("PARAGON Help", id: "help", for: HelpView.Page.self) { page in
            HelpView(page: page.wrappedValue ?? .howItWorks)
                .modifier(HandsInMainWindowOpener(model: model))
        }
        .defaultSize(width: 720, height: 640)
        #endif
    }
}

/// Makes the main window the one that takes a link while it is open (build 276).
///
/// **Without this modifier SwiftUI makes a new window for every link.** Its own rule, from the
/// documentation of `handlesExternalEvents`: it sends an event to the first open scene that
/// prefers to handle it, then to the first that can, and "if it finds neither — including when
/// you don't add this view modifier — SwiftUI creates a new scene for the event". Nobody has
/// seen it, but a click on the **Today's plan** widget (build 273, `amspara:///plan`) would have
/// opened a second PARAGON window beside the one already up.
///
/// - **`"*"` matches any link**, and the Mac's `amspara://` links are all handled in one place
///   (`AppModel.handle(url:)`), so the main window does not need to tell them apart.
/// - **Only this scene carries it.** **Plan the day**, Help and Settings never prefer or allow a
///   link, so they never start receiving the main window's links.
/// - **With no main window open, nothing changes**: the event creates a new scene of the first
///   scene declaration without a `handlesExternalEvents(matching:)`, which is this window group.
/// - **The menu bar clock's Show PARAGON is not an external event** (it uses `openWindow`), so it
///   is not touched.
/// - A modifier, so no `#if` sits in the middle of the scene's chain (build 148). The iPhone has
///   one scene and the documentation says it ignores this modifier there; it is left off so the
///   iPad, where nobody has reported a second window, is not changed in a build about the Mac.
struct TakesLinksInOpenWindow: ViewModifier {
    func body(content: Content) -> some View {
        #if os(macOS)
        content.handlesExternalEvents(preferring: ["*"], allowing: ["*"])
        #else
        content
        #endif
    }
}

#if os(macOS)
/// Help menu items that open the help window on the chosen page.
struct HelpMenuButtons: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        // Build 393 (pick 21): How it works with the part for the screen he is on open.
        Button("About This Screen") {
            HelpDesk.shared.askAboutThisScreen()
            openWindow(id: "help", value: HelpView.Page.howItWorks)
        }
        .accessibilityIdentifier("help.aboutThisScreen")
        Button("How PARAGON Works") { openWindow(id: "help", value: HelpView.Page.howItWorks) }
        Button("Words in PARAGON") { openWindow(id: "help", value: HelpView.Page.words) }
        Button("What\u{2019}s New") { openWindow(id: "help", value: HelpView.Page.versionHistory) }
        Button("Every Detail") { openWindow(id: "help", value: HelpView.Page.everyDetail) }
    }
}

/// The Mac's Settings row for the list of words. Settings is its own window there, so the row
/// opens the Help window on that page rather than pushing a screen (build 228).
struct WordsWindowButton: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button("Words in PARAGON") { openWindow(id: "help", value: HelpView.Page.words) }
    }
}

/// A Settings row on the Mac that opens the Help window on one page (round 8, build 315).
struct HelpWindowButton: View {
    let page: HelpView.Page
    let label: String
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button(label) { openWindow(id: "help", value: page) }
    }
}
#endif

#if os(macOS)
/// Every Mac scene hands `openWindow` to the model, not only the main window (build 257's third
/// review): a launch that brings back only **Plan the day** or Help has no main window, and the
/// menu bar clock's **Show PARAGON** must still be able to open one. A Dock click would not:
/// it opens a window only when none is visible.
struct HandsInMainWindowOpener: ViewModifier {
    let model: AppModel
    @Environment(\.openWindow) private var openWindow

    func body(content: Content) -> some View {
        content.onAppear {
            if model.openMainWindow == nil {
                model.openMainWindow = { [openWindow] in openWindow(id: ParagonApp.mainWindowID) }
            }
        }
    }
}

/// Opens the planner window from the Go menu. Its own view because `openWindow` is read from
/// the environment, which a `View` has and the `App` struct does not — the same shape as
/// `HelpMenuButtons`.
/// Go › Map (build 285): opens the Map's own window, or brings it to the front.
struct MapMenuButton: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button("Map") { openWindow(id: ParagonApp.mapWindowID) }
            .keyboardShortcut("m", modifiers: [.command, .shift])
    }
}

struct PlannerMenuButton: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        // Round 9 (build 316): no dots; it opens a window, not a dialog (as "Map" beside it).
        Button("Plan") { openWindow(id: ParagonApp.plannerWindowID) }
            .keyboardShortcut("p", modifiers: [.command, .shift])
    }
}
#endif

/// Audit finding 30b: while a backup is being put back, nothing can be typed or ticked, and the
/// window says why. The saves themselves are refused by `Vault.isHeldForRestore`.
struct RestoringCover: ViewModifier {
    @ObservedObject var model: AppModel

    #if os(macOS)
    static let quits = true

    /// A sheet that is open on any window would keep macOS from quitting.
    static func letSheetsQuit() {
        for window in NSApplication.shared.windows where window.preventsApplicationTerminationWhenModal {
            window.preventsApplicationTerminationWhenModal = false
            letQuit.add(window)
        }
    }

    /// The windows `letSheetsQuit` changed, held weakly.
    private static let letQuit = NSHashTable<NSWindow>.weakObjects()

    /// The restore has ended: a sheet keeps macOS from quitting again, as before it.
    static func holdSheetsAgain() {
        for window in letQuit.allObjects { window.preventsApplicationTerminationWhenModal = true }
        letQuit.removeAllObjects()
    }
    #else
    static let quits = false
    #endif

    func body(content: Content) -> some View {
        content
            #if os(macOS)
            .onChange(of: model.isRestoring) { _, restoring in
                if !restoring { Self.holdSheetsAgain() }
            }
            #endif
            .disabled(model.isRestoring)
            .overlay {
                if model.isRestoring {
                    let stage: RestoreStage = model.restoreStage ?? .copying
                    VStack(spacing: 8) {
                        VStack(spacing: 8) {
                            ProgressView()
                            Text(stage.headline)
                                .font(Txt.sectionTitle)
                                .multilineTextAlignment(.center)
                            Text(stage.detail(quits: Self.quits))
                                .font(Txt.list)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("restoring.cover")
                        // Outside the disabled notes, so these can be pressed.
                        if stage.mayCancel {
                            Button("Cancel", role: .cancel) { model.cancelRestore() }
                                .keyboardShortcut(.cancelAction)
                                .quietSheetButton()
                                .accessibilityIdentifier("restoring.cancel")
                        }
                        #if os(macOS)
                        if stage == .takingLong {
                            Button("Quit PARAGON") {
                                Self.letSheetsQuit()
                                NSApplication.shared.terminate(nil)
                            }
                                .onAppear { Self.letSheetsQuit() }   // ⌘Q as well
                                .buttonStyle(.filled(Theme.fallbackTint))
                                .accessibilityIdentifier("restoring.quit")
                        }
                        #endif
                    }
                    .padding(20)
                    .frame(maxWidth: 340)
                    .background(Theme.canvas, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.secondary.opacity(0.3), lineWidth: 1))
                    .padding(20)
                }
            }
    }
}

// MARK: - The start log (audit finding 35)

/// Writes the steps of each start (Core's `StartLog`) and keeps what Apple's MetricKit hands
/// over about crashes and freezes. Both stay in this device's own storage, outside the notes
/// folder and outside iCloud; nothing is sent anywhere.
@MainActor
enum StartRecord {
    nonisolated private static let folder: URL = FileManager.default
        .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("PARAGON starts", isDirectory: true)
    nonisolated static let log = StartLog(fileURL: folder.appendingPathComponent("starts.txt"))
    nonisolated private static let reportsFolder = folder.appendingPathComponent("Reports", isDirectory: true)
    private static var sawScreen = false
    private static var receiver: DiagnosticsReceiver?
    private static var observers: [NSObjectProtocol] = []

    private static var isOff: Bool {
        #if DEBUG
        return TestVault.isWanted
        #else
        return false
        #endif
    }

    static func begin() {
        guard !isOff else { return }
        log.begin(build: BuildStamp.number)
    }

    /// Before `begin`, and in the test runs, the log writes nothing.
    static func note(_ phase: StartPhase, count: Int? = nil) { log.note(phase, count: count) }

    /// The end of the model's `init`. What is not part of the start waits until it is over.
    static func initFinished() {
        note(.prepared)
        guard !isOff else { return }
        DispatchQueue.main.async {
            let receiver = DiagnosticsReceiver()
            self.receiver = receiver
            MXMetricManager.shared.add(receiver)
            #if os(iOS)
            let phases: [(Notification.Name, StartPhase)] = [
                (UIApplication.didEnterBackgroundNotification, .wentAway),
                (UIApplication.didReceiveMemoryWarningNotification, .memoryLow),
                (UIApplication.willTerminateNotification, .closed)]
            #else
            let phases: [(Notification.Name, StartPhase)] = [(NSApplication.willTerminateNotification, .closed)]
            #endif
            for (name, phase) in phases {
                observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { _ in
                    log.note(phase)
                })
            }
        }
    }

    static func firstScreen() {
        guard !sawScreen else { return }
        sawScreen = true
        note(.firstScreen)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(10))
            note(.settled)
        }
    }

    /// Apple's reports on this device, newest first.
    nonisolated static func reports() -> [URL] {
        ((try? FileManager.default.contentsOfDirectory(at: reportsFolder, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    /// Keeps the newest five.
    nonisolated static func keep(_ report: Data) {
        let fm = FileManager.default
        try? fm.createDirectory(at: reportsFolder, withIntermediateDirectories: true)
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HHmmss"
        let name = "Report \(formatter.string(from: Date())) \(UUID().uuidString.prefix(4)).json"
        try? report.write(to: reportsFolder.appendingPathComponent(name), options: .atomic)
        for old in reports().dropFirst(5) { try? fm.removeItem(at: old) }
    }
}

/// Apple calls this on a thread of its own, at the next start after a crash or a freeze.
final class DiagnosticsReceiver: NSObject, MXMetricManagerSubscriber {
    #if os(iOS)
    func didReceive(_ payloads: [MXMetricPayload]) {}
    #endif

    func didReceive(_ payloads: [MXDiagnosticPayload]) {
        for payload in payloads { StartRecord.keep(payload.jsonRepresentation()) }
    }
}
