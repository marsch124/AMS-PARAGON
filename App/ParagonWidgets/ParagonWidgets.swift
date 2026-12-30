import WidgetKit
import SwiftUI
import ParagonCore
// The light and dark colours of `WidgetLook` are made with the platform's own colour type
// (build 272). The widget builds for the iPhone and for the Mac, so each gets its own.
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

/// PARAGON on the iPhone's Home Screen and Lock Screen (build 174), and in the Mac's
/// Notification Centre and on the Mac desktop (build 178).
///
/// **The Mac half is why this exists at all.** The widget shipped for the iPhone in 174; he
/// then said he uses the widget on the Mac only. The PARAGON widget the Mac could offer him
/// came from the phone over iPhone Mirroring, which Apple does not provide in the EU, so it
/// could only ever draw a blank box. A Mac widget has to come from the Mac app.
///
/// **The widget reads one small file and nothing else.** The vault is a folder he picked, held
/// as a security-scoped bookmark that only the app can resolve, and a widget gets a few
/// milliseconds and nobody to ask for permission. So `AppModel.writeWidgetSnapshot()` puts a
/// `WidgetSnapshot` into the shared App Group container a few seconds after a change to the
/// notes that alters what is drawn here (build 271; before it, only on `reload()`), and this
/// target draws that. It never opens a note, never parses markdown and never writes anything.
///
/// **What it does when there is nothing to draw is half the design** (build 100's rule, on a
/// home screen): no file at all means the app has never been opened on this phone, and it says
/// so; a snapshot from yesterday says the app has not been opened today rather than drawing
/// yesterday's list as if it were this morning's; an empty list is the good news that nothing
/// is waiting, and says that.

// MARK: - The timeline

struct ParagonEntry: TimelineEntry {
    var date: Date
    /// Nil means the file was not there at all — a different answer from "nothing to do".
    var snapshot: WidgetSnapshot?
    /// Whether the shared folder could be reached at all (build 177).
    ///
    /// **This is a third answer, and the app cannot fix it.** If the App Group is not switched
    /// on for this build of the widget, `containerURL` is nil and there is nothing to read no
    /// matter how often PARAGON is opened. Before 177 that looked exactly like "the app has
    /// never run here", and he was told to open the app again — which could never have worked.
    var folderFound: Bool = true
    /// Tasks ticked on a widget that PARAGON has not written into their notes yet (build 317).
    var ticks: [WidgetTick] = []
    /// Audit 49: a press on a tick circle a moment ago could not be written down.
    var pressNotSaved = false
}

extension ParagonEntry {
    /// The entry for one moment, read from the shared file. **The one place the file is read**
    /// (build 273): the widgets that draw the actions and the counts and the **Today's plan**
    /// widget all start here, so they cannot disagree about whether the shared folder is there.
    /// A different answer for a missing folder and for a missing file, never a blank (build 177).
    static func read(at date: Date) -> ParagonEntry {
        guard let container = FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: ParagonWidgetBundle.appGroupID) else {
            return ParagonEntry(date: date, snapshot: nil, folderFound: false)
        }
        return ParagonEntry(date: date,
                            snapshot: WidgetSnapshot.read(fromContainer: container),
                            folderFound: true,
                            ticks: WidgetTickQueue(container: container).pending())
    }
}

struct ParagonProvider: TimelineProvider {
    /// What the widget gallery shows while he is choosing one — on the Mac, the list under
    /// Edit Widgets. Real-looking lines rather than his own, which are not readable from here.
    func placeholder(in context: Context) -> ParagonEntry {
        ParagonEntry(date: Date(), snapshot: ParagonProvider.example)
    }

    func getSnapshot(in context: Context, completion: @escaping (ParagonEntry) -> Void) {
        completion(context.isPreview
                   ? ParagonEntry(date: Date(), snapshot: ParagonProvider.example)
                   : currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ParagonEntry>) -> Void) {
        // Now, and midnight: nothing in the snapshot changes on its own during a day — the app
        // calls `reloadAllTimelines()` whenever the vault does — but "today" does, and a list
        // from yesterday is exactly what this widget must not show (audit finding 19). While a
        // press could not be recorded, one more entry takes that message away again (49).
        let now = currentEntry()
        let until = WidgetPressTrouble.shownUntil()
        let midnight = Calendar.current.nextDate(after: Date(),
                                                 matching: DateComponents(hour: 0, minute: 1),
                                                 matchingPolicy: .nextTime) ?? Date().addingTimeInterval(3600)
        var moments = WidgetSnapshot.dayEntryDates(from: now.date)
        if let until, until > now.date { moments.append(until) }
        let entries = moments.sorted().map { moment -> ParagonEntry in
            var entry = now
            entry.date = moment
            entry.pressNotSaved = until.map { moment < $0 } ?? false
            return entry
        }
        completion(Timeline(entries: entries, policy: .after(midnight)))
    }

    /// Named `currentEntry`, never `entry`: `let entry = entry()` would be a local
    /// shadowing the method inside its own initial value (build 150).
    private func currentEntry() -> ParagonEntry {
        ParagonEntry.read(at: Date())
    }

    static let example = WidgetSnapshot(
        day: .today(),
        written: Date(),
        dueToday: 3,
        overdue: 1,
        inboxCount: 2,
        dueForReview: 1,
        items: [
            .init(id: "1", title: "Book the hotel", noteTitle: "Jönköping 70.3", noteKind: "project",
                  dueText: "today", isOverdue: false, serves: "Still racing at seventy",
                  servesIsGoal: true, url: "amspara://", notePath: "Projects/Example.md"),
            .init(id: "2", title: "Long ride, 3 h", noteTitle: "Base training", noteKind: "project",
                  dueText: "1 day over", isOverdue: true, serves: "Endurance",
                  servesIsGoal: false, url: "amspara://", notePath: "Projects/Example.md"),
            .init(id: "3", title: "Order the new saddle", noteTitle: "Bike", noteKind: "project",
                  dueText: nil, isOverdue: false, serves: "Still racing at seventy",
                  servesIsGoal: true, url: "amspara://", notePath: "Projects/Example.md"),
        ]
    )
}

// MARK: - Colours and symbols

/// The app's own colours and symbols, spelled once here.
///
/// **A widget is a separate target and cannot see the app's asset catalogue or its
/// `SidebarSection`**, so these are written out. That is a real risk of drift, and the comment
/// is the guard: the values match `Assets.xcassets` and `ChainSymbol`, and a change to either
/// belongs here in the same build — the lesson build 168 paid for.
///
/// **Build 272: every value was checked against the catalogue, and four had drifted.** The
/// goal gold was #A8781C (the catalogue's `GoalTint` is #A7811A), the project green #2E7A4F
/// (`ProjectTint` is #2E7D5B), and the area and resource colours were a shade off as well. All
/// of them were one value used in light and dark mode, while the catalogue has a lighter
/// colour for dark mode. Each line below now carries both values, and the comment at the end
/// of the line names the colour set it copies, in the app's own spelling. **A test in
/// `Core/Tests` (`WidgetLookTests`) reads this table and the catalogue and fails when a value
/// differs**, so the next drift is caught in CI and not in a screenshot.
///
/// Not carried: the deeper gold of an aspiration (`AspirationTint`). The snapshot says whether
/// an action serves a goal, not which kind of goal, so the widget draws both in `GoalTint`.
enum WidgetLook {
    static let goal = Color(lightHex: 0x8F6E10, darkHex: 0xE5BE55)       // GoalTint
    static let project = Color(lightHex: 0x2E7D5B, darkHex: 0x5FBF92)    // ProjectTint
    static let area = Color(lightHex: 0xC2417C, darkHex: 0xF07FB2)       // AreaTint
    static let resource = Color(lightHex: 0x2C6FB5, darkHex: 0x6FAEE8)   // ResourceTint
    static let inbox = Color(lightHex: 0x5E7D12, darkHex: 0xB4D25A)      // InboxTint
    static let calendar = Color(lightHex: 0x6B4EA8, darkHex: 0xA98FE0)   // CalendarTint
    static let archive = Color(lightHex: 0x6E6E73, darkHex: 0x9A9AA2)    // ArchiveTint
    static let attention = Color.orange
    /// Late, the same colour as in the app: `Theme.late` in `App/Paragon/Views/Look.swift`,
    /// which is `Theme.attention` (D4640A by day, FFA23A by night). Build 424: ONE colour for
    /// late, his pick from one picture; orange until he picks. The widget cannot read the app's
    /// `Theme`, so **these two values are the widget's own copy: change them together with
    /// `Theme.late`**. It was the system orange in the first 424, and red from 352 to 423.
    static let overdue = Color(lightHex: 0xD4640A, darkHex: 0xFFA23A)

    /// The colour of each kind of note, as `ParaKind.tint` gives it in the app. All seven are
    /// here because `symbol(forKind:)` below already knows all seven: a task in the Inbox note
    /// used to get the Inbox's tray in the project green.
    static func tint(forKind raw: String) -> Color {
        switch raw {
        case "goal": return goal
        case "area": return area
        case "resource": return resource
        case "inbox": return inbox
        case "daily": return calendar
        case "archive": return archive
        default: return project
        }
    }

    static func symbol(forKind raw: String) -> String {
        switch raw {
        case "goal": return "target"
        case "area": return "circle.grid.2x2"
        case "resource": return "books.vertical"
        case "inbox": return "tray"
        case "daily": return "calendar"
        case "archive": return "archivebox"
        default: return "flag"
        }
    }
}

/// A colour with one value for light mode and another for dark, the way the app's asset
/// catalogue gives it (build 272). The widget's own catalogue (build 273) holds only
/// `PlanTint`, `CalendarTint` and `NowTint`, read by `PlanLook` in `TodayPlanWidget.swift`.
/// Every colour in `WidgetLook` is written as the hexadecimal numbers the app's catalogue
/// holds, and the system picks between the light and the dark value when it draws.
extension Color {
    init(lightHex light: UInt32, darkHex dark: UInt32) {
        #if canImport(UIKit)
        let provider: (UITraitCollection) -> UIColor = { traits in
            WidgetLookHex.uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        }
        self.init(uiColor: UIColor(dynamicProvider: provider))
        #else
        let provider: (NSAppearance) -> NSColor = { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return WidgetLookHex.nsColor(isDark ? dark : light)
        }
        self.init(nsColor: NSColor(name: nil, dynamicProvider: provider))
        #endif
    }
}

/// The hexadecimal number the catalogue holds, as a colour in the same sRGB space.
enum WidgetLookHex {
    static func components(_ value: UInt32) -> (red: Double, green: Double, blue: Double) {
        (Double((value >> 16) & 0xFF) / 255, Double((value >> 8) & 0xFF) / 255, Double(value & 0xFF) / 255)
    }

    #if canImport(UIKit)
    static func uiColor(_ value: UInt32) -> UIColor {
        let c = components(value)
        return UIColor(red: CGFloat(c.red), green: CGFloat(c.green), blue: CGFloat(c.blue), alpha: 1)
    }
    #else
    static func nsColor(_ value: UInt32) -> NSColor {
        let c = components(value)
        return NSColor(srgbRed: CGFloat(c.red), green: CGFloat(c.green), blue: CGFloat(c.blue), alpha: 1)
    }
    #endif
}

// MARK: - The line that is always there

/// The widget's own build number, read out of its own Info.plist.
///
/// The workflow sets `CFBundleShortVersionString` to `1.0.<build>` on every bundle, so this is
/// the build of **the widget**, not of the app beside it. That difference matters: a widget can
/// be left behind by an update, and then nothing else on the phone would say so.
enum WidgetBuild {
    static var number: String {
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        return short.split(separator: ".").last.map(String.init) ?? "?"
    }
}

/// One small line at the foot of every widget, saying what this widget found (build 177).
///
/// **His widget came up completely blank** and nothing anywhere could say which of three things
/// had happened: the extension not running at all, the shared folder not reachable, or the file
/// not written yet. This line answers all three at once — if it is on screen the extension is
/// running, and it names what it read. That is build 100's rule ("never let a read failure look
/// like an absence") applied to the one screen that cannot be asked any questions.
struct WidgetFoot: View {
    var entry: ParagonEntry

    private var state: String {
        if !entry.folderFound { return "shared folder missing" }
        guard let snapshot = entry.snapshot else { return "nothing written yet" }
        return "written " + DayWords.time(snapshot.written)
    }

    /// Build 325: the line is for finding faults, so it shows only when something is wrong:
    /// no shared folder, no file, or a file from another day.
    private var somethingIsWrong: Bool {
        guard entry.folderFound, let snapshot = entry.snapshot else { return true }
        return snapshot.day != DateOnly(entry.date)
    }

    @ViewBuilder
    var body: some View {
        if somethingIsWrong {
            Text("PARAGON \(WidgetBuild.number) · \(state)")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                // Keeps its row when the card is full: without this the message above it wins the
                // space and the line that explains the message is the part that disappears.
                .layoutPriority(1)
        }
    }
}

// MARK: - The actions widget

struct ActionsWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: ParagonEntry
    /// One half of the wide **Today** widget (build 326): drawn as the large size, and the
    /// place a press outside a line opens is set once, by the wide widget itself.
    var insideWide = false

    /// Nil for a file from another day: its list is not drawn as today's (audit finding 19).
    private var current: WidgetSnapshot? { WidgetSnapshot.current(entry.snapshot, at: entry.date) }

    /// How many lines, and whether each has its second row — what the size can hold
    /// (`WidgetRows`, build 317: four two-row lines pushed the heading and the foot off the
    /// medium widget).
    private func rows(for count: Int) -> WidgetRows.Plan {
        switch family {
        case .systemSmall: return WidgetRows.plan(size: .small, count: count)
        case .systemMedium: return WidgetRows.plan(size: .medium, count: count)
        default: return WidgetRows.plan(size: .large, count: count)
        }
    }

    var body: some View {
        let plan = rows(for: current?.items.count ?? 0)
        // On the medium size "and 2 more" stands at the end of the foot: no row is left for it.
        let moreInFoot = family == .systemMedium
        return VStack(alignment: .leading, spacing: 6) {
            header
            if let snapshot = current, !snapshot.items.isEmpty {
                let ticked = snapshot.tickedIDs(entry.ticks)
                ForEach(snapshot.items.prefix(plan.rows)) { item in
                    // Round 8 (build 315): each line opens its own note. The small size can
                    // open one place only (Apple's rule), so there the whole widget opens Today.
                    // Build 317: on the medium and large sizes a tick circle comes first.
                    ActionLine(item: item, small: family == .systemSmall,
                               showsServes: plan.showsServes, ticked: ticked.contains(item.id))
                }
                if plan.more > 0, !moreInFoot {
                    Text("and \(plan.more) more")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            } else {
                emptyLine
            }
            Spacer(minLength: 0)
            HStack(spacing: 6) {
                if entry.pressNotSaved, family != .systemSmall {
                    Text(WidgetPressTrouble.words)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .layoutPriority(1)
                } else {
                    WidgetFoot(entry: entry)
                }
                if plan.more > 0, moreInFoot {
                    Spacer(minLength: 0)
                    Text("and \(plan.more) more")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .layoutPriority(2)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Anywhere that is not a line: Today, where these actions are.
        .widgetURL(insideWide ? nil : URL(string: WidgetSnapshot.link(toList: .today)))
    }

    private var header: some View {
        HStack(spacing: 5) {
            // Build 317: where the lines begin with a tick circle, the heading has Today's
            // sun in Today's colour — a circle here looked like one more thing to tick.
            // Build 325: the small size has the sun too, not the green circle.
            WidgetMark(name: "sun.max", size: family == .systemSmall ? 13 : 15)
                .foregroundStyle(WidgetLook.calendar)
                .widgetAccentable()
            Text(family == .systemSmall ? "Actions" : "Today's actions")
                .font(.caption.weight(.semibold))
            Spacer(minLength: 0)
            // Build 425: a line ticked here is not counted any more, though it is still drawn.
            if let snapshot = current?.settled(entry.ticks), snapshot.overdue > 0 {
                Text("\(snapshot.overdue) over")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(WidgetLook.overdue)
            }
        }
    }

    /// **Four different silences, said as four different things.** Drawing the same blank
    /// box for all of them is the fault build 100 is about. The first one is not about his
    /// vault at all: it is this widget being unable to reach the folder it shares with the
    /// app, and opening PARAGON again would not mend it (build 177).
    @ViewBuilder
    private var emptyLine: some View {
        if current != nil, entry.folderFound {
            Label { Text("Nothing due, nothing waiting") } icon: { WidgetMark(name: "checkmark.circle") }
                .font(.caption)
                .foregroundStyle(.secondary)
        } else {
            Text(emptyText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .minimumScaleFactor(0.9)
        }
    }

    /// **Short on the small widget** (build 179). His screenshot showed the four-line version
    /// filling a small widget completely and pushing `WidgetFoot` — the line that explains what
    /// is wrong — off the bottom. A message that crowds out its own explanation is worse than
    /// a shorter one.
    private var emptyText: String {
        let small = family == .systemSmall
        if !entry.folderFound {
            return small ? "Shared folder missing."
                         : "This widget cannot reach PARAGON's shared folder. Nothing you do on the phone will mend it."
        }
        if entry.snapshot == nil {
            return small ? "Open PARAGON once." : "Open PARAGON once and your actions appear here."
        }
        return WidgetSnapshot.oldDayText
    }
}

struct ActionRow: View {
    let item: WidgetSnapshot.Item
    var compact = false
    /// False where a tick circle in the kind's colour stands in front of the line (build 317).
    var showsKind = true
    /// Ticked on the widget and waiting for PARAGON to write it: struck through and grey.
    var ticked = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            if showsKind {
                WidgetMark(name: WidgetLook.symbol(forKind: item.noteKind))
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(WidgetLook.tint(forKind: item.noteKind))
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(item.title)
                    .font(.caption)
                    .strikethrough(ticked)
                    .foregroundStyle(ticked ? Color.secondary : Color.primary)
                    .lineLimit(compact ? 1 : 2)
                // The chain, in one line: the goal this is in aid of, else the area. A list of
                // actions without it is just a list (build 149).
                if !compact, let serves = item.serves {
                    Text(serves)
                        .font(.caption2)
                        .foregroundStyle(item.servesIsGoal ? WidgetLook.goal : WidgetLook.area)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 2)
            if let due = item.dueText {
                Text(due)
                    .font(.caption2.weight(item.isOverdue ? .semibold : .regular))
                    .foregroundStyle(item.isOverdue ? WidgetLook.overdue : .secondary)
                    .lineLimit(1)
            }
        }
    }
}

struct ActionsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "ParagonActions", provider: ParagonProvider()) { entry in
            ActionsWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Today's actions")
        .description("What is due today or earlier, then your next actions, and what each one serves.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - The small counts widget

struct CountsWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: ParagonEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            if let s = current {
                // Round 8 (build 315): each number opens its own list.
                WidgetLink(to: link(.today)) {
                    CountLine(number: s.dueToday, word: "due today",
                              symbol: "calendar", tint: WidgetLook.project)
                }
                WidgetLink(to: link(.overdue)) {
                    CountLine(number: s.overdue, word: "overdue",
                              symbol: "exclamationmark.triangle", tint: WidgetLook.overdue)
                }
                WidgetLink(to: link(.inbox)) {
                    CountLine(number: s.inboxCount, word: "in the Inbox",
                              symbol: "tray", tint: WidgetLook.resource)
                }
                WidgetLink(to: link(.review)) {
                    CountLine(number: s.dueForReview, word: "for a look",
                              symbol: "target", tint: WidgetLook.goal)
                }
            } else {
                Text(!entry.folderFound ? "This widget cannot reach PARAGON's shared folder."
                     : entry.snapshot == nil ? "Open PARAGON once and the counts appear here."
                     : WidgetSnapshot.oldDayText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            WidgetFoot(entry: entry)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // The small size can open one place only: the first list with something in it.
        .widgetURL(URL(string: WidgetSnapshot.link(toList: current?.firstWaitingList ?? .today)))
    }

    /// Without the tasks just ticked on a widget, as on the Lock Screen (build 425).
    private var current: WidgetSnapshot? {
        WidgetSnapshot.current(entry.snapshot, at: entry.date)?.settled(entry.ticks)
    }

    /// A line's own link on the medium size; nil on the small one, which has only `widgetURL`.
    private func link(_ list: WidgetList) -> String? {
        family == .systemSmall ? nil : WidgetSnapshot.link(toList: list)
    }
}

/// A line that opens its own place in PARAGON (round 8, build 315). With no link, or one that
/// is not a link at all, the line is drawn plain and the widget's own link takes the press.
struct WidgetLink<Content: View>: View {
    let destination: URL?
    let content: Content

    init(to link: String?, @ViewBuilder content: () -> Content) {
        self.destination = link.flatMap { URL(string: $0) }
        self.content = content()
    }

    var body: some View {
        if let destination {
            Link(destination: destination) { content }
                .buttonStyle(.plain)
        } else {
            content
        }
    }
}

struct CountLine: View {
    let number: Int
    let word: String
    let symbol: String
    let tint: Color

    var body: some View {
        HStack(spacing: 6) {
            WidgetMark(name: symbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(number == 0 ? Color.secondary : tint)
                .frame(width: 13)
            // A zero is grey and a number is not, so the one that wants him reads first.
            Text("\(number)")
                .font(.system(.callout, design: .rounded).weight(.semibold))
                .foregroundStyle(number == 0 ? Color.secondary : tint)
                .monospacedDigit()
            Text(word)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}

struct CountsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "ParagonCounts", provider: ParagonProvider()) { entry in
            CountsWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("What is waiting")
        .description("Due today, overdue, waiting in the Inbox, and due for a look.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - The bundle

@main
struct ParagonWidgetBundle: WidgetBundle {
    /// The shared folder this widget reads from. **Two spellings of one group** (build 178).
    ///
    /// **The old name on purpose** on iOS: the App Group is one of the four identifiers the
    /// rename to PARAGON deliberately kept, because it is enabled under this name in Apple's
    /// developer portal and the share extension already uses it.
    ///
    /// On the Mac the name must begin with the Team ID — a sandboxed Mac app cannot join a
    /// group spelled the iOS way, and the Mac App Store refuses one without the prefix. It is
    /// the same group, spelled as each platform requires.
    ///
    /// **This is written out here as well as in `AppModel.widgetGroupID`**, because a widget
    /// target cannot see the app's code. Like `WidgetLook` below, that is real drift risk: a
    /// change to one belongs in the same build as the change to the other.
    static var appGroupID: String {
        #if os(macOS)
        return "D24ENP83QQ.group.com.schabbauer.amspara"
        #else
        return "group.com.schabbauer.amspara"
        #endif
    }

    /// **Today's plan is registered on the Mac only** (build 273; his answer, 21 October: "Mac
    /// only" — he uses widgets on the Mac, and on the iPhone the Plan tab is one tap away). Two
    /// whole `body` declarations, one per platform, rather than an `#if` inside the result
    /// builder, which nothing here can check (no compiler in the container). The widget's own file compiles for
    /// both, so adding it to the iPhone later is one line here.
    #if os(macOS)
    var body: some Widget {
        ActionsWidget()
        CountsWidget()
        TodayPlanWidget()
        OneListWidget()
        TodayWideWidget()
    }
    #else
    // Build 317: **Today's plan** on the iPhone too, the Lock Screen widgets, and the focus
    // timer's Live Activity.
    var body: some Widget {
        ActionsWidget()
        CountsWidget()
        OneListWidget()
        TodayPlanWidget()
        LockWidget()
        FocusLiveActivityWidget()
        // Build 348: Record a thought.
        VoiceLiveActivityWidget()
        // Build 326: the wide Today widget, for the iPad's largest size.
        TodayWideWidget()
        // Round 350 (picks 21 and 33): the two buttons for Control Center and the Lock Screen.
        if #available(iOS 18.0, *) {
            CaptureControl()
            RecordThoughtControl()
        }
    }
    #endif
}
