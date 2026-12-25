import SwiftUI
import ParagonCore
import AMSKeys

// Build 381: the shared "All keys" window (the AMS-Keys package) with PARAGON's keys. ⇧⌘? (Help ▸ All Keys,
// also on an iPad with a keyboard) and Settings › Help › All keys open it. The keys are fixed, so the window
// has no Open Settings button. Its Help opens PARAGON's How it works. Done or Escape closes it.

@MainActor
final class KeysDesk: ObservableObject {
    static let shared = KeysDesk()
    @Published var showKeys = ProcessInfo.processInfo.arguments.contains("-paragon-keys")   // build 397: pictures only
    /// iPhone and iPad: "How it works" over the window, after Help was pressed in the keys.
    @Published var showGuide = false

    #if os(macOS)
    private static var monitor: Any?
    /// Build 382: ⇧⌘? is macOS's own key for "open the Help menu"; the system takes it before the menu item is
    /// asked, so the key did nothing in build 381. Caught here, ahead of the menus. One monitor for the whole app,
    /// installed once (the main window is the only one that can show the sheet).
    static func installKeyCatcher() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
            let key = event.charactersIgnoringModifiers
            if flags == [.command, .shift], key == "?" || key == "/" {
                Task { @MainActor in KeysDesk.shared.showKeys.toggle() }
                return nil
            }
            return event
        }
    }
    #endif
}

struct AllKeysWindow: View {
    let done: () -> Void
    let openGuide: () -> Void
    #if os(macOS)
    @Environment(\.openWindow) private var openWindow
    #endif

    private var groups: [KeysGroup] {
        AllKeys.cards.map { c in
            // PARAGON draws no stock symbols: the package's symbol column is left empty.
            KeysGroup(title: c.title, rows: c.lines.map { KeysRow(id: $0.id, symbol: "", title: $0.title, key: $0.key) })
        }
    }

    var body: some View {
        KeysWindow(groups: groups, tint: Theme.fallbackTint,
                   openHelp: {
                       done()
                       #if os(macOS)
                       openWindow(id: "help", value: HelpView.Page.howItWorks)
                       #else
                       openGuide()
                       #endif
                   },
                   done: done)
    }
}

/// On the main window: the All keys sheet (⇧⌘?), and on iPhone and iPad the guide it can open.
struct AllKeysHost: ViewModifier {
    @ObservedObject private var desk = KeysDesk.shared
    @State private var guideWanted = false
    func body(content: Content) -> some View {
        content
            #if os(macOS)
            .onAppear { KeysDesk.installKeyCatcher() }
            #endif
            // Audit finding 56: the guide opens when this sheet has gone, not after a guessed wait.
            .sheet(isPresented: $desk.showKeys, onDismiss: {
                if guideWanted { guideWanted = false; desk.showGuide = true }
            }) {
                AllKeysWindow(done: { desk.showKeys = false }, openGuide: { guideWanted = true })
            }
            #if !os(macOS)
            .sheet(isPresented: $desk.showGuide) {
                NavigationStack {
                    HelpDocument(fileName: "Guide", showsTitle: false)
                        .navigationTitle("How it works")
                        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { desk.showGuide = false } } }
                }
            }
            #endif
    }
}

/// Settings › Help › All keys. Its own sheet, since Settings is itself a sheet on the iPhone.
struct AllKeysRow: View {
    @State private var showKeys = false
    @State private var showGuide = false
    @State private var guideWanted = false

    var body: some View {
        Button("All keys") { showKeys = true }
            .accessibilityIdentifier("settings.allKeys")
            .sheet(isPresented: $showKeys, onDismiss: {
                if guideWanted { guideWanted = false; showGuide = true }
            }) {
                AllKeysWindow(done: { showKeys = false }, openGuide: { guideWanted = true })
            }
            #if !os(macOS)
            .sheet(isPresented: $showGuide) {
                NavigationStack {
                    HelpDocument(fileName: "Guide", showsTitle: false)
                        .navigationTitle("How it works")
                        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showGuide = false } } }
                }
            }
            #endif
    }
}
