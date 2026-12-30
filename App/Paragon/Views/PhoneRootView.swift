import SwiftUI
import ParagonCore

#if os(iOS)
/// The iPhone layout: five tabs — Today, Plan, Actions, Inbox and Browse — each tab a stack
/// that pushes the note editor. Used when the window is compact; iPad and Mac keep the columns.
///
/// **Build 183** made Plan the day and All actions tabs of their own and turned Quick capture
/// into a button on Today. It also made the tabs swipeable, with a page-style `TabView` and a
/// bar of our own.
///
/// **Build 232 went back to the system's own tab bar, his choice.** The swipe crashed the app:
/// both crash reports Apple sent (builds 227 and 228) end in an assertion inside
/// `-[UINavigationBar layoutSubviews]`. A page view keeps all five pages alive side by side,
/// each with its own `NavigationStack` and so its own navigation bar, and iOS 27 lost track of
/// which bar owned which title while a page slid or a sheet closed. The system `TabView` gives
/// each tab its own navigation controller the way UIKit expects, so that cannot happen. The
/// price is the swipe; tapping a tab does the same thing, and the Inbox badge is the system's.
struct PhoneRootView: View {
    @EnvironmentObject private var model: AppModel
    @State private var tab: Tab = .today

    /// Before the tab bar exists, so its first badge is already drawn in the Inbox's colour.
    init() { PhoneRootView.colourTheInboxCount() }

    enum Tab: Int, Hashable, CaseIterable, Identifiable {
        case today, plan, actions, inbox, browse
        /// A page of its own for the Jump field. **Not in the bar** and unused since build 393:
        /// Browse is the round search button, and a sixth place folds Browse into "More".
        case search

        var id: Int { rawValue }

        /// The five tabs of the bar, in order; `search` stands beside the bar.
        static let regular: [Tab] = [.today, .plan, .actions, .inbox, .browse]

        /// Also what the screen tests press (`app.tabBars.buttons[title]`): the system's tab bar
        /// carries no identifier of our own, so these words are the one place a test has to
        /// match what he sees (build 232). Rename a tab and `ScreenTests.tabTitles` with it.
        var title: String {
            switch self {
            case .today: return "Today"
            case .plan: return "Plan"
            case .actions: return "Actions"
            case .inbox: return "Inbox"
            case .browse: return "Browse"
            case .search: return "Search"
            }
        }

        var symbol: String {
            switch self {
            case .today: return "sun.max"
            case .plan: return SidebarSection.timeBlocks.markName
            case .actions: return SidebarSection.allActions.markName
            case .inbox: return "tray"
            // Build 393: Browse is the round search button, so it wears the magnifier.
            // Build 400: places + search (folder with a magnifier), not a bare magnifier.
            case .browse: return "browse"
            case .search: return SidebarSection.search.markName
            }
        }

        /// The section this tab stands on, or nil for Browse, which has none of its own.
        /// Read back from `SidebarSection` rather than spelled again, so the tab and the row
        /// it replaces cannot drift (build 168).
        var section: SidebarSection? {
            switch self {
            case .today: return .today
            case .plan: return .timeBlocks
            case .actions: return .allActions
            case .inbox: return .inbox
            case .browse, .search: return nil
            }
        }
    }

    var body: some View {
        tabs
        // Build 310: the chosen tab wears its part's colour (it was Apple's blue on every tab).
        .tint((tab.section?.tint ?? Theme.fallbackTint).ink)
        .modifier(TabBarSlidesAway())
        // A section asked for from another tab — the **Week** button on **Plan** is the first
        // (build 225). Browse is the tab that can hold any section, so the request chooses it
        // here and `PhoneStack` pushes the screen in the same turn.
        // Build 405: a note opened from Ask your notes is shown by Browse, whose stack can push it.
        .onChange(of: model.askNoteOpened) { _, _ in
            if tab != .browse { tab = .browse }
        }
        .onChange(of: model.sectionRequest) { _, request in
            guard request.count > 0 else { return }
            // Round 8 (build 315): a section that is a tab of its own (Today, Inbox) is shown
            // on that tab, back at its first screen; every other one is pushed on Browse.
            let wanted = Tab.allCases.first { $0.section == request.section } ?? .browse
            if tab != wanted { tab = wanted }
        }
        // A widget's link can start the app from cold: the request is then already made when
        // this screen first appears, and `onChange` never hears of it.
        // Review round 8: a section that is no tab of its own (the weekly review, from the
        // widget's number or from the reminder) chooses Browse, whose stack pushes it when it
        // appears. It used to stay on Today.
        .onAppear {
            let request = model.sectionRequest
            guard request.count > 0 else { return }
            let wanted = Tab.allCases.first { $0.section == request.section } ?? .browse
            if tab != wanted { tab = wanted }
        }
    }

    /// The tab bar: four tabs and the round search button, which is Browse (build 393). From iOS 26
    /// the form with `Tab { }`; older systems keep five `.tabItem` tabs. (`SwiftUI.Tab`, because
    /// this view has a `Tab` of its own.) The Jump page opens from the field at the top of Browse
    /// (`PhoneRoute.jump`).
    @ViewBuilder
    private var tabs: some View {
        if #available(iOS 26.0, *) {
            TabView(selection: $tab) {
                SwiftUI.Tab(value: Tab.today) { tabBody(.today) } label: { tabLabel(.today) }
                    .badge(0)
                SwiftUI.Tab(value: Tab.plan) { tabBody(.plan) } label: { tabLabel(.plan) }
                    .badge(0)
                SwiftUI.Tab(value: Tab.actions) { tabBody(.actions) } label: { tabLabel(.actions) }
                    .badge(0)
                // Zero draws no badge, so only the Inbox ever shows a number.
                SwiftUI.Tab(value: Tab.inbox) { tabBody(.inbox) } label: { tabLabel(.inbox) }
                    .badge(model.count(for: .inbox))
                // Build 393 (his pick 3, his answer on 8 Dec: "Yes, Browse"): Browse IS Apple's round
                // search button beside the bar — four tabs and the button. Never a sixth place:
                // seen on screen (iOS 26.5 and 27), the bar holds five, the search button counts as
                // one, and a sixth folds Browse and Search into a "More" tab.
                SwiftUI.Tab(value: Tab.browse, role: .search) { tabBody(.browse) } label: { tabLabel(.browse) }
            }
        } else {
            TabView(selection: $tab) {
                ForEach(Tab.regular) { item in
                    tabBody(item)
                        .tabItem { tabLabel(item) }
                        // Zero draws no badge, so only the Inbox ever shows a number.
                        .badge(item == .inbox ? model.count(for: .inbox) : 0)
                        .tag(item)
                }
            }
        }
    }

    private func tabLabel(_ item: Tab) -> some View {
        // Build 400 (his ask): 28 points (was 24); the bar keeps its height.
        Label { Text(item.title) } icon: { Marks.image(item.symbol, size: 28) }
    }

    /// One tab's page with what every tab has: its colour, and the focus timer's bar above the tabs.
    @ViewBuilder
    private func tabBody(_ item: Tab) -> some View {
        page(for: item)
            // 1.0: colour with meaning — the bar items and buttons of a tab wear the
            // tab's colour, not the system blue.
            // Build 310: Browse and anything with no part of its own wear the app's
            // own purple, never Apple's blue.
            .tint((item == .search ? SidebarSection.search.tint : (item.section?.tint ?? Theme.fallbackTint)).ink)
            // The focus timer's bar, above the tabs on every page (build 256). Nothing
            // while no timer runs.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                FocusBar()
            }
    }

    /// Build 310: the number on the Inbox tab is white on the Inbox's own colour. Apple's red
    /// badge said "trouble", and red here means overdue or danger (build 182's rule). Only the
    /// Inbox tab ever shows a number, so the one colour is right for every badge there is.
    static func colourTheInboxCount() { _ = inboxCountColoured }

    /// Once for the life of the app.
    private static let inboxCountColoured: Bool = {
        let ground = ShadeRule.ground(day: SidebarSection.inbox.tint.shades.day)
        let colour = UIColor(red: ground.red, green: ground.green, blue: ground.blue, alpha: 1)
        UITabBarItem.appearance().badgeColor = colour
        // The badge colour alone is not enough: seen on screen, the number stayed red until
        // the bar's own appearance carried it too. Apple's default background, so the bar
        // looks as it did.
        let bar = UITabBarAppearance()
        bar.configureWithDefaultBackground()
        for item in [bar.stackedLayoutAppearance, bar.inlineLayoutAppearance, bar.compactInlineLayoutAppearance] {
            item.normal.badgeBackgroundColor = colour
            item.selected.badgeBackgroundColor = colour
        }
        UITabBar.appearance().standardAppearance = bar
        UITabBar.appearance().scrollEdgeAppearance = bar
        return true
    }()

    /// One page. A `switch` inside a `@ViewBuilder` is fine; a `var` would not be (build 58).
    @ViewBuilder
    private func page(for item: Tab) -> some View {
        switch item {
        case .today:
            PhoneStack(section: item.section, isActive: tab == item) {
                TodayView()
                    // Review round 4: the app's page behind Today, as behind every section.
                    .phonePage()
                    .navigationTitle("Today")
                    // Build 385: the heading and the sync mark share the top line, as on the
                    // Inbox, Plan and Actions.
                    .navigationBarTitleDisplayMode(.inline)
                    .modifier(HidesTheBarTitle())
                    // Build 312 (review round 6, his pick A): the **+** left the top-left
                    // corner, the hardest spot for a thumb, and floats bottom right above the
                    // tabs (`PhoneCaptureButton`, still named `capture.open`).
                    .phoneCaptureButton(stepsAsideWhilePicking: true)
                    .toolbar { PhoneSectionBarItems(section: .today) }
            }
        case .plan:
            PhoneStack(section: item.section, isActive: tab == item) {
                // Its own section, never "whatever is current" (build 229): the pager keeps
                // every page alive, so a list that followed `model.section` became a copy of
                // whichever page was in front.
                NoteListView(fixed: item.section)
                    // Build 384: the same top line as the Inbox: heading, count, sync mark.
                    .navigationBarTitleDisplayMode(.inline)
                    .modifier(HidesTheBarTitle())
                    .toolbar { PhoneSectionBarItems(section: .timeBlocks) }
                    .environment(\.phoneTopLine, true)
            }
        case .actions:
            PhoneStack(section: item.section, isActive: tab == item) {
                // Its own section, never "whatever is current" (build 229): the pager keeps
                // every page alive, so a list that followed `model.section` became a copy of
                // whichever page was in front.
                NoteListView(fixed: item.section)
                    .phoneCaptureButton()
                    .navigationBarTitleDisplayMode(.inline)
                    .modifier(HidesTheBarTitle())
                    .toolbar { PhoneSectionBarItems(section: .allActions) }
                    .environment(\.phoneTopLine, true)
            }
        case .inbox:
            PhoneStack(section: item.section, isActive: tab == item) {
                // Its own section, never "whatever is current" (build 229): the pager keeps
                // every page alive, so a list that followed `model.section` became a copy of
                // whichever page was in front.
                NoteListView(fixed: item.section)
                    .phoneCaptureButton()
                    // Build 383 (his Inbox ideas): the heading and the sync mark share the
                    // top line, moved up, and the green band is gone.
                    .navigationBarTitleDisplayMode(.inline)
                    .modifier(HidesTheBarTitle())
                    .toolbar { PhoneSectionBarItems(section: .inbox) }
                    .environment(\.phoneTopLine, true)
            }
        case .browse:
            PhoneStack(section: item.section, isActive: tab == item) {
                PhoneBrowseView()
            }
        case .search:
            // Build 393 (pick 3): the Jump field as a whole page, the cursor already in it. A note
            // is shown by the Browse tab, whose stack can push it; a screen is chosen by the
            // section request, as everywhere else.
            PhoneJumpPage(willOpen: { target in
                if let target, !target.isScreen { tab = .browse }
            })
        }
    }
}

/// The page behind the search button of the tab bar (build 393, his pick 3).
struct PhoneJumpPage: View {
    var willOpen: (JumpRule.Target?) -> Void

    var body: some View {
        JumpField(style: .page, willOpen: willOpen)
            .frame(maxHeight: .infinity, alignment: .top)
            .phonePage()
    }
}

/// Sync with Reminders from the phone. The Mac has this in the window toolbar; without it
/// here the phone could only wait for auto sync, and iOS never asked for Reminders access.
///
/// Build 300, the clock ring: the button itself says where the sync stands, so the
/// "Synced at" pill on Today is gone. A ring round the button is full just after a sync and
/// runs down over two hours — green for the first hour, then yellow; a whole red ring when
/// the last sync had conflicts — with a small word under it (the time, "Yesterday", …).
/// Tap = Sync now, long press = the small menu (round 352; build 312 had made a tap the menu).
/// Build 300: the clock ring and the word under it are wider than the round glass iOS 26
/// draws behind a toolbar button, which cut the word off — so this one item has none.
struct PhoneSyncItem: ToolbarContent {
    var body: some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarItem(placement: .topBarTrailing) { PhoneSyncButton() }
                .sharedBackgroundVisibility(.hidden)
        } else {
            ToolbarItem(placement: .topBarTrailing) { PhoneSyncButton() }
        }
    }
}

/// Build 383: the Inbox's top line — **Inbox** on the left (with how many lines wait), the
/// sync mark on the right — in the one bar row, in place of the big title and the band.
struct PhoneSectionBarItems: ToolbarContent {
    let section: SidebarSection

    var body: some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarItem(placement: .topBarLeading) { PhoneSectionTitle(section: section) }
                .sharedBackgroundVisibility(.hidden)
        } else {
            ToolbarItem(placement: .topBarLeading) { PhoneSectionTitle(section: section) }
        }
        PhoneSyncItem()
    }
}

/// The bar's own centred title would say "Inbox" a second time beside the heading on the left.
/// Build 385: the floating tab bar shrinks while a list scrolls down and comes back when it
/// scrolls up, so it no longer covers the last rows.
struct TabBarSlidesAway: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.tabBarMinimizeBehavior(.onScrollDown)
        } else {
            content
        }
    }
}

struct HidesTheBarTitle: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.toolbar(removing: .title)
        } else {
            content
        }
    }
}

struct PhoneSectionTitle: View {
    @EnvironmentObject private var model: AppModel
    let section: SidebarSection

    var body: some View {
        // Build 384: the same top line on Plan and Actions. The number is the one the green
        // band said: lines waiting, open actions, or the blocks of today's plan.
        let waiting = section == .today ? 0 : section == .timeBlocks ? model.planBlocks(for: .today()).count : model.count(for: section)
        HStack(spacing: 8) {
            Text(section.title)
                .font(Txt.sectionTitle)
                .foregroundStyle(section.tint.ink)
            if waiting > 0 {
                Text("\(waiting)")
                    .font(Txt.pill)
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7).padding(.vertical, 2)
                    .background(Capsule().fill(section.tint))
                    .accessibilityLabel("\(waiting) waiting")
                    .accessibilityIdentifier(section == .inbox ? "inbox.waitingCount" : "\(section.key).topCount")
            }
        }
        .fixedSize()
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isHeader)
    }
}

struct PhoneSyncButton: View {
    @EnvironmentObject private var model: AppModel

    private var finishedAt: Date? { model.lastReport.map { $0.finishedAt ?? $0.startedAt } }
    private var conflicts: Int { model.lastReport?.conflicts.count ?? 0 }

    var body: some View {
        // Build 312 (review round 6) made a plain tap open the small menu. Round 352 turned
        // it back, at his request: a tap is **Sync now**, a long press is the menu.
        Menu {
            SyncChoices {
                model.settingsJumpToSync = true
                model.phoneSyncSettingsRequests += 1
            }
        } label: {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                label(now: context.date)
            }
            // A Menu paints its label in the tab's tint, which turned the grey caption into
            // a pale colour that was hard to read; primary keeps it the grey it was.
            .foregroundStyle(Color.primary)
        } primaryAction: {
            // Round 352 (his choice): a tap syncs at once again, as build 300 meant; the
            // menu is a long press away. `primaryAction` gives a Menu exactly that pair.
            syncNow()
        }
        .buttonStyle(.plain)
        .tint(Color.primary)
        .disabled(model.vault == nil)
        // Build 301 (his ask): a gentle tap you can feel when a sync finishes — a soft one
        // when all is well, the warning buzz when it ended with conflicts.
        .sensoryFeedback(trigger: model.isSyncing) { was, now in
            guard was, !now else { return nil }
            return conflicts > 0 ? .warning : .impact(flexibility: .soft, intensity: 0.6)
        }
        .accessibilityIdentifier("sync.status")
    }

    private func label(now: Date) -> some View {
        SyncRingMark(now: now, axis: .vertical, ring: 26, showWord: false)
    }

    /// The tap: the same as the menu's **Sync now**, and nothing while a sync runs.
    private func syncNow() {
        guard !model.isSyncing else { return }
        Task { await model.syncNow() }
    }
}

/// One tab's navigation stack. Selecting a note anywhere in the model pushes the editor
/// on the active tab; going back clears the selection.
struct PhoneStack<Content: View>: View {
    @EnvironmentObject private var model: AppModel
    let section: SidebarSection?
    let isActive: Bool
    @ViewBuilder let content: () -> Content
    @State private var path: [PhoneRoute] = []
    /// The newest section request this stack has dealt with (review round 8), so the one made
    /// before the app was on screen is pushed once when Browse appears, and never again.
    @State private var requestsSeen = 0
    /// Build 425: this stack has looked once for a note chosen before it was built.
    @State private var lookedForNote = false

    /// This stack's name among the tabs' stacks (round 9, build 316).
    private var stackKey: String { section?.key ?? "browse" }
    /// The note on top of this stack, or nil when its top screen is not a note.
    private var shownNote: String? { Self.note(onTopOf: path) }

    private static func note(onTopOf path: [PhoneRoute]) -> String? {
        if case .note(let notePath)? = path.last { return notePath }
        return nil
    }

    /// This stack with every note under the path it has now: a renamed or archived note keeps
    /// its own page, and Back never shows an empty one (audit finding 43).
    private func followMoves() -> [PhoneRoute] {
        var now: [PhoneRoute] = []
        for route in path {
            var kept = route
            if case .note(let old) = route {
                kept = .note(model.noteMoves.current(old) { model.note(at: $0) != nil })
            }
            if now.last != kept { now.append(kept) }
        }
        if now != path { path = now }
        return now
    }

    var body: some View {
        NavigationStack(path: $path) {
            content()
                .navigationDestination(for: PhoneRoute.self) { route in
                    switch route {
                    case .note(let notePath):
                        NoteEditorView(path: notePath)
                            .id(notePath)
                            .navigationBarTitleDisplayMode(.inline)
                    case .section(let section):
                        // Build 310: a screen opened from Browse wears its own part's colour.
                        PhoneSectionScreen(section: section)
                            .tint(section.tint.ink)
                    case .template(let name):
                        TemplateEditorView(name: name)
                            .id(name)
                            .navigationBarTitleDisplayMode(.inline)
                    case .settings:
                        SettingsView()
                            .navigationTitle("Settings")
                            .tint(Theme.fallbackTint.ink)
                    case .planWeek:
                        // Build 312: the Calendar's own week screen, pushed inside Plan.
                        PlanWeekScreen()
                    case .jump:
                        // Build 393: the Jump page steps aside before its target opens, so Back
                        // from the note or screen it chose lands on Browse, not on an empty field.
                        PhoneJumpPage(willOpen: { _ in path.removeAll { $0 == .jump } })
                            .navigationTitle("Jump")
                            .navigationBarTitleDisplayMode(.inline)
                    }
                }
        }
        .onAppear {
            if isActive, let section, model.section != section { model.section = section }
            // Build 425: the same for a note. A widget line or a link that starts the app may have
            // chosen its note before this stack was built. Looked at once, on an empty stack:
            // coming back to a tab later never pushes anything here.
            if !lookedForNote {
                lookedForNote = true
                if isActive, path.isEmpty, let selected = model.selectedNotePath,
                   !PhoneStackNotes.isShown(selected, besides: stackKey) { path.append(.note(selected)) }
            }
            // Review round 8: a request made before this stack existed (the app started from
            // a widget or a notification) was never heard by `onChange` below. Browse pushes it.
            let request = model.sectionRequest
            guard request.count > requestsSeen else { return }
            requestsSeen = request.count
            guard self.section == nil,
                  !PhoneRootView.Tab.allCases.contains(where: { $0.section == request.section }) else { return }
            if path.last != .section(request.section) { path.append(.section(request.section)) }
        }
        .onChange(of: isActive) { _, active in
            if active, let section, model.section != section { model.section = section }
            guard active else { return }
            // Round 9 (build 316): a note that is open on another tab stays on that tab.
            // Before, the tab that came to the front pushed whatever note was open, so
            // Today could show a note that had been opened in Browse.
            let followed = followMoves()
            let mine = Self.note(onTopOf: followed)
            if let selected = model.selectedNotePath, selected != mine {
                if PhoneStackNotes.isShown(selected, besides: stackKey) {
                    model.afterUpdate { model.selectedNotePath = mine }
                } else if followed.last != .note(selected) {
                    path = followed + [.note(selected)]
                }
            } else if model.selectedNotePath == nil, let mine {
                // Back on a tab that has a note open: the model follows what is on screen.
                model.afterUpdate { model.selectedNotePath = mine }
            }
        }
        // A template opens the same way a note does: the middle column picks one, this pushes it.
        .onChange(of: model.templateSelection) { _, selected in
            guard isActive, model.section == .templates else { return }
            if let selected {
                if case .template = path.last {
                    // The open one has another name now: in its place, not on top of it.
                    if path.last != .template(selected) { path[path.count - 1] = .template(selected) }
                } else {
                    path.append(.template(selected))
                }
            } else if case .template = path.last {
                path.removeLast()
            }
        }
        // Revealing Work has to open it here as well: the Mac's columns watch the section,
        // but on the phone a screen exists only once it has been pushed (build 117). The
        // Browse tab is the one with no section of its own.
        //
        // Driven by the *count* of requests, not by `workRevealed`: that flag changes on the
        // first long press and never again, so the second one went nowhere (build 122).
        // Build 300: "Sync settings…" on the sync button's long-press menu opens Settings at
        // the Reminders sync part, on the tab in front.
        .onChange(of: model.phoneSyncSettingsRequests) { _, _ in
            guard isActive else { return }
            if path.last != .settings { path.append(.settings) }
        }
        // Build 312: **Week** on Plan slides the week in here, on the Plan tab's own stack.
        .onChange(of: model.planWeekRequests) { _, _ in
            guard isActive, section == .timeBlocks else { return }
            if path.last != .planWeek { path.append(.planWeek) }
        }
        .onChange(of: model.workRequests) { _, _ in
            guard isActive, section == nil else { return }
            if path.last != .section(.work) { path.append(.section(.work)) }
        }
        // **No `isActive` guard here, unlike every other handler in this stack.** The request
        // arrives from a different tab, so Browse is not on screen yet when it lands; the
        // screen is pushed onto this stack and `PhoneRootView` switches to it in the same
        // turn. A guard would have made the button do nothing at all the first time.
        .onChange(of: model.sectionRequest) { _, request in
            guard request.count > 0 else { return }
            requestsSeen = request.count
            // Round 8: a tab asked for by name goes back to its own first screen.
            if let own = self.section {
                if own == request.section, !path.isEmpty { path.removeAll() }
                return
            }
            // Browse does not push a screen that is a tab of its own.
            guard !PhoneRootView.Tab.allCases.contains(where: { $0.section == request.section }) else { return }
            if path.last != .section(request.section) { path.append(.section(request.section)) }
        }
        // Hiding is still a change of the flag, and only ever in one direction.
        .onChange(of: model.workRevealed) { _, revealed in
            guard isActive, section == nil, !revealed else { return }
            if path.last == .section(.work) { path.removeLast() }
        }
        .onChange(of: model.selectedNotePath) { _, selected in
            guard isActive else { return }
            if let selected {
                let followed = followMoves()
                if followed.last != .note(selected) { path = followed + [.note(selected)] }
            } else if case .note = path.last {
                path.removeLast()
            }
        }
        .onChange(of: path) { _, newPath in
            PhoneStackNotes.shown[stackKey] = shownNote
            guard isActive else { return }
            let showsNote = newPath.contains { if case .note = $0 { return true } else { return false } }
            if !showsNote, model.selectedNotePath != nil { model.selectedNotePath = nil }
            let showsTemplate = newPath.contains { if case .template = $0 { return true } else { return false } }
            if !showsTemplate, model.templateSelection != nil { model.templateSelection = nil }
            if case .section(let section)? = newPath.last, model.section != section { model.section = section }
        }
    }
}

/// **How a section looks on the iPhone** (review round 4): the slim band in the part's colour
/// above it, as on Today, and the app's page behind it. Nothing outside the iPhone layout.
struct PhoneSectionLook: ViewModifier {
    @EnvironmentObject private var model: AppModel
    @Environment(\.phoneLook) private var phoneLook
    @Environment(\.phoneTopLine) private var topLine
    let section: SidebarSection?

    func body(content: Content) -> some View {
        if phoneLook {
            VStack(spacing: 0) {
                // Today draws its own band, with the day's buttons on it.
                if let section, section != .today, !(topLine && [.inbox, .timeBlocks, .allActions].contains(section)) {
                    PhoneBand(tint: section.tint, text: model.phoneBandText(for: section))
                        .padding(.bottom, Theme.tight)
                }
                content
            }
            .phonePage()
        } else {
            content
        }
    }
}

extension AppModel {
    /// The one fact a section's band says: a count the sidebar already keeps, or the date.
    /// Never the section's name — the navigation bar says that.
    func phoneBandText(for section: SidebarSection) -> String {
        let count = count(for: section)
        func inAll() -> String { count == 0 ? "Nothing here yet" : "\(count) in all" }
        switch section {
        case .inbox: return count == 0 ? "Nothing waiting" : "\(count) waiting"
        case .allActions: return count == 0 ? "Nothing open" : "\(count) open"
        case .timeBlocks:
            // Round 9 (build 316): the blocks of today's plan, the ones the Plan tab draws
            // and a tap adds. It counted the blocks in Apple Calendar, so it still said
            // "No time blocks today" right after a block was added.
            let blocks = planBlocks(for: .today()).count
            return blocks == 0 ? "No time blocks today" : blocks == 1 ? "1 time block today" : "\(blocks) time blocks today"
        case .done: return count == 0 ? "Nothing ticked today" : "\(count) ticked today"
        case .review:
            return count == 0 ? DayWords.weekAndYear(.current())
                : count == 1 ? "1 project needs a look" : "\(count) projects need a look"
        case .kind(.project):
            // Build 424: "running" is one thing in the whole app (`Note.isRunningProject`), the
            // number Today's Projects heading shows. It counted the projects on hold too.
            let running = sidebarCounts.runningProjects
            let onHold = sidebarCounts.liveProjects - running
            return (running == 0 ? "None running" : "\(running) running")
                + (onHold > 0 ? " \u{00B7} \(onHold) on hold" : "")
        case .kind(.goal): return count == 0 ? "None with a date yet" : "\(count) with a date"
        case .deleted: return count == 0 ? "Nothing removed" : "\(count) can be put back"
        case .templates: return templates.isEmpty ? "Nothing here yet" : "\(templates.count) in all"
        // The Calendar writes the day it shows right under the band, so the band says what
        // that day asks for instead of the date a second time.
        case .calendar:
            let due = sidebarCounts.dueByToday
            return due == 0 ? "Nothing due today" : "\(due) due by today"
        // Build 322: the Map and Search bands say something of their own, not only the date
        // (round 4's "a band fact should earn its place").
        case .map:
            let areas = sidebarCounts.notesByKind[.area] ?? 0
            let projects = sidebarCounts.liveProjects
            return "\(projects) \(projects == 1 ? "project" : "projects") in \(areas) \(areas == 1 ? "area" : "areas")"
        case .search: return "Notes, tasks and words"
        case .today: return DayWords.withWeekday(DateOnly.today())
        case .voiceNotes: return "Spoken notes, newest first"
        case .putAway: return "The last things you put away"
        case .recent, .snippets, .tags, .work, .aspirations, .kind: return inAll()
        }
    }
}

/// Which note each tab's stack has on top (round 9, build 316), so a tab coming to the front
/// can tell a note opened on another tab from one it is asked to open itself. Only what is on
/// screen now; nothing is kept between starts of the app.
@MainActor
enum PhoneStackNotes {
    static var shown: [String: String] = [:]

    static func isShown(_ notePath: String, besides stack: String) -> Bool {
        shown.contains { $0.key != stack && $0.value == notePath }
    }
}

enum PhoneRoute: Hashable {
    case note(String)
    case template(String)
    case section(SidebarSection)
    case settings
    /// The week, inside the Plan tab (build 312).
    case planWeek
    /// The Jump page, pushed from the field at the top of Browse (build 393).
    case jump
}

/// The Browse tab: every section as a row, plus Settings.
struct PhoneBrowseView: View {
    @EnvironmentObject private var model: AppModel

    /// Aspirations first, then the goals with a date: the order of the chain, two rows since
    /// build 199. Drawn as tiles (build 393).
    private static let paraParts: [SidebarSection] =
        [.aspirations, .kind(.goal), .kind(.project), .kind(.area), .kind(.resource), .kind(.archive)]

    private let groups: [(String, [SidebarSection])] = [
        // Aspirations first, then the goals with a date: that is the order of the chain, and
        // two rows since build 199.
        // Build 393 (his pick 15): this group is two rows of three coloured tiles (`paraTiles`),
        // so one screen holds Browse; the other groups stay rows.
        // Time Blocks and All actions are not here: they are tabs of their own since build
        // 183, and a second door into one room is what build 166 argued against.
        // Round 6 (build 312): Search is the field at the top of this screen and Recent is the
        // strip under it, so neither is a row down here any more.
        // Build 393 (his picks 11, 13, 24): this group has the Mac's name, Look back (the phone
        // also has a tab called Plan); Find is new; Where did it go? stands before Deleted.
        ("Find", SidebarSection.find),
        ("Look back", [.calendar, .review, .voiceNotes, .done, .putAway, .deleted]),
        ("Tools", SidebarSection.tools),
    ]

    var body: some View {
        List {
            // Round 6 (build 312): the search first, then the notes opened last. Both lie on
            // the page itself, not on a card, so they read as the head of the screen.
            Section {
                searchField
                askTile
                if !model.pinnedNotes.isEmpty {
                    pinnedBlock
                }
                if !recent.isEmpty {
                    recentStrip
                    allRecentRow
                }
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
            Group {
            Section("Goals and PARA") {
                paraTiles
                    .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            ForEach(groups, id: \.0) { group in
                Section(group.0) {
                    ForEach(group.1) { section in
                        NavigationLink(value: PhoneRoute.section(section)) {
                            Label {
                                HStack {
                                    Text(section.title)
                                    Spacer()
                                    let count = model.count(for: section)
                                    if count > 0 {
                                        Text("\(count)").foregroundStyle(.soft)
                                    }
                                }
                            } icon: {
                                BrowseRowIcon(mark: section.markName, tint: section.tint)
                            }
                        }
                        .accessibilityIdentifier("browse.\(section.key)")
                    }
                }
            }
            Section {
                NavigationLink(value: PhoneRoute.settings) {
                    Label { Text("Settings and Help") } icon: {
                        BrowseRowIcon(mark: "gear", tint: Theme.fallbackTint)
                    }
                }
            }
            Section {
                // The other way in, and the one that can actually be found: a long press here.
                // The title in the navigation bar is small and easy to miss (build 117).
                Text("PARAGON \(AppVersion.text)")
                    .font(Txt.label)
                    .foregroundStyle(.faint)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onLongPressGesture(minimumDuration: 1.2) { model.revealWork() }
                    .accessibilityIdentifier("browse.version")
            }
            // Only there once it has been asked for; see the long press below.
            if model.workRevealed {
                Section {
                    NavigationLink(value: PhoneRoute.section(.work)) {
                        Label {
                            HStack {
                                Text(SidebarSection.work.title)
                                Spacer()
                                Text("\(model.workNotes.count)").foregroundStyle(.soft)
                            }
                        } icon: {
                            BrowseRowIcon(mark: SidebarSection.work.markName, tint: SidebarSection.work.tint)
                        }
                    }
                }
            }
            }
            // Review round 4: Browse belongs to no part, so its cards wear the app's own purple.
            .phoneCard(Theme.fallbackTint)
        }
        .phonePage()
        // 1.0: Apple's large title, which shrinks as the list scrolls. The long press that
        // reveals Work lives on the version row at the foot of this list (build 117), which is
        // the way in that can actually be found; the title's own long press (build 112) is gone
        // with the inline title it needed.
        .navigationTitle("Browse")
        // Round 6 (build 312): Settings and Help one press away, at the top. Browse has no
        // other control in its bar, so this is the one the phone's bar has room for.
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink(value: PhoneRoute.settings) {
                    MarkImage("gear", size: 28) // build 401: was 22
                        .safetyDot(model.safetyNeedsALook)
                        .accessibilityLabel("Settings and Help")
                }
                .accessibilityIdentifier("browse.settings")
            }
        }
    }

    /// Build 393 (his pick 15): the six kinds as 2 rows of 3 equal tiles — the part's mark
    /// (large, white) and its name on its colour, with its count. A tap does what the row did.
    private var paraTiles: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
            ForEach(Self.paraParts) { section in
                paraTile(section)
            }
        }
    }

    private func paraTile(_ section: SidebarSection) -> some View {
        let count = model.count(for: section)
        // Buttons, not links (seen on screen, build 393): six links in ONE list row all fired as
        // one — every tile opened Archive — and the list drew a chevron after each.
        return Button { model.openSection(section) } label: {
            VStack(spacing: 3) {
                MarkImage(section.markName, size: 26)
                    .foregroundStyle(Color.white)
                Text(section.title)
                    .font(Txt.label.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(Color.white)
                Text(count > 0 ? "\(count)" : " ")
                    .font(Txt.listSecond.monospacedDigit())
                    .lineLimit(1)
                    .foregroundStyle(Color.white.opacity(0.8))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 4)
            .background(section.tint.deep, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(count > 0 ? "\(section.title), \(count)" : section.title)
        .accessibilityIdentifier("browse.\(section.key)")
    }

    /// Build 393 (his pick 2): the pinned notes, under the search field and above the recent
    /// strip: the note's small icon tile and its title, one press opens it.
    private var pinnedBlock: some View {
        let tint = SidebarSection.kind(.resource).tint
        return VStack(alignment: .leading, spacing: 4) {
            Text("Pinned")
                .font(Txt.label.weight(.semibold))
                .foregroundStyle(tint)
                .padding(.horizontal, 4)
            ForEach(model.pinnedNotes, id: \.relativePath) { note in
                Button {
                    model.noteSelection.wrappedValue = note.relativePath
                } label: {
                    HStack(spacing: Theme.gap) {
                        NoteIconTile(note: note, fallbackTint: note.tint, size: 22)
                            .accessibilityHidden(true)
                        Text(note.displayTitle)
                            .font(Txt.list)
                            .lineLimit(1)
                            .foregroundStyle(Color.primary)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background { PhoneCardFill(tint: tint) }
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button("Unpin") { model.togglePin(note) }
                }
                .accessibilityIdentifier("pinned.row.\(note.displayTitle)")
            }
        }
        .padding(.top, Theme.gap)
    }

    /// The notes on the strip: `BrowseRule` says how many.
    private var recent: [Note] { BrowseRule.recentStrip(model.recentNotes) }

    /// Round 352: the strip shows five; this row opens the whole Recent list (up to forty), the
    /// same list the Mac has in its sidebar, with **Clear** in its top bar.
    private var allRecentRow: some View {
        NavigationLink(value: PhoneRoute.section(.recent)) {
            HStack(spacing: Theme.gap) {
                Text("All recent notes")
                    .font(Txt.label)
                Spacer(minLength: 0)
                Text("\(model.recentNotes.count)")
                    .font(Txt.label)
                    .foregroundStyle(.faint)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .foregroundStyle(.soft)
            .contentShape(Rectangle())
        }
        .accessibilityIdentifier("browse.recent.all")
    }

    /// The one search, at the top (round 6, his pick). It looks like a field and opens the
    /// Search screen with the keyboard up, so the words, the boxes and the results are the
    /// ones Search has always had and there is no second search to keep in step. It carries
    /// the name the Search row had, so the screen tests still find their way.
    private var searchField: some View {
        // Build 393 (his pick 1): the field opens the Jump page — a screen or a note by name,
        // and its last row, "Search all notes", leads into the Search screen it opened before.
        NavigationLink(value: PhoneRoute.jump) {
            HStack(spacing: Theme.gap) {
                MarkImage(SidebarSection.search.markName)
                Text("Search or jump to…")
                Spacer(minLength: 0)
            }
            .foregroundStyle(.soft)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // It is drawn as a field; the list's own arrow beside it made it narrower (seen on screen).
        .navigationLinkIndicatorVisibility(.hidden)
        .accessibilityLabel("Search or jump to")
        .accessibilityIdentifier("browse.\(SidebarSection.search.key)")
    }

    /// Build 405 (his pick): **Ask your notes**, a tile in its own leaf green under the search
    /// field: the mark large and white, like the six tiles below. It opens the question page.
    private var askTile: some View {
        Button { model.openAsk() } label: {
            HStack(spacing: Theme.gap) {
                MarkImage("ask.notes", size: 26)
                Text(AskNotes.title)
                    .font(Txt.label.weight(.semibold))
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .foregroundStyle(Color.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(Theme.askTint.deep, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .padding(.top, Theme.gap)
        .accessibilityIdentifier("browse.ask")
    }

    /// The notes opened last, one press each (round 6): a single line that scrolls sideways,
    /// each note with its part's mark and colour and the name every list shows for it.
    private var recentStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(Array(recent.enumerated()), id: \.element.relativePath) { place, note in
                    Button {
                        model.noteSelection.wrappedValue = note.relativePath
                    } label: {
                        HStack(spacing: Theme.tight) {
                            PartMark(note: note)
                            Text(note.displayTitle)
                                .font(Txt.label)
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .frame(maxWidth: 150)
                                .fixedSize(horizontal: true, vertical: false)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background { PhoneCardFill(tint: note.tint) }
                        .clipShape(Capsule())
                        .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("browse.recent.\(place)")
                }
            }
        }
        .padding(.top, Theme.gap)
    }
}

/// A section opened from Browse: the same list as the middle column on the Mac.
struct PhoneSectionScreen: View {
    @EnvironmentObject private var model: AppModel
    let section: SidebarSection
    /// Build 324: the field you pull down in a list. Apple's own `.searchable`.
    @State private var query = ""

    /// Only the screens that are a list of rows. The Inbox, Today, Calendar, Review, Map, Plan,
    /// Search, Templates and Snippets are not (the Search screen has its own field).
    private var isSearchable: Bool {
        switch section {
        case .kind, .aspirations, .allActions, .done, .recent, .deleted, .tags, .work, .voiceNotes: return true
        default: return false
        }
    }

    var body: some View {
        if isSearchable {
            NoteListView(fixed: section)
                .onAppear { if model.section != section { model.section = section } }
                .environment(\.phoneListQuery, query)
                .searchable(text: $query,
                            placement: .navigationBarDrawer(displayMode: .automatic),
                            prompt: "Search in \(section.title)")
                // Build 328: no identifier on the whole list. `section.search` here was handed
                // to every element inside it that had none of its own (Done's squares, their
                // fold button, the caption), so a test could not find them by their own names.
                // The field is found by its words, "Search in <list>".
        } else {
            NoteListView(fixed: section)
                .onAppear { if model.section != section { model.section = section } }
        }
    }
}
#endif


/// Build 400 (his words on the Browse list: "too small freeking icons !!!"): a row's mark large
/// and white on a tile of the part's own colour, as in Apple's Settings — 30-point tile, 20-point
/// mark (was a 17-point coloured mark with no tile). The rows are no taller.
struct BrowseRowIcon: View {
    let mark: String
    let tint: Color

    var body: some View {
        // Build 401 (his "a tad larger, less room inside"): 26-point mark on a 32-point tile
        // (was 20 on 30).
        MarkImage(mark, size: 26)
            .foregroundStyle(.white)
            .frame(width: 32, height: 32)
            .background(tint, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
    }
}
