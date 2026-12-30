import SwiftUI
import ParagonCore

/// The evening step: what you finished, what did not happen, and one line about the day.
///
/// He asked for it in the same breath as three other things — *"to make my day more efficient
/// and in harmony"* — and picked this shape from a drawing of three
/// (https://claude.ai/artifact/NrbS7bxiaBin21sLjwzvEg), shape **A**: a screen you open on
/// purpose, work down, and **finish**.
///
/// **Why not at the foot of Today** (shape B): builds 213, 214 and 219 were all about making
/// that screen shorter, and a new box on it would undo some of that. **Why not its own sidebar
/// row** (shape C): the phone's five tabs are full, so it would sit inside **Browse** — two taps
/// away, every evening.
///
/// It is a sheet, through the app's single `.sheet` (build 44), so it can never argue with
/// another one.
struct CloseDayView: View {
    @EnvironmentObject private var model: AppModel

    /// What he has written, loaded once from the note and written back only on **Done**.
    @State private var lookingBack = ""
    /// `onAppear` runs again when the sheet is re-laid-out, and reading the note a second time
    /// would throw away what he has typed since.
    @State private var loaded = false
    /// Build 312: how often this sheet has been opened (see `HintParagraph`). Counted once per
    /// opening, under the same `loaded` guard as the note.
    @AppStorage("closeDayHintOpens") private var hintOpens = 0
    /// Why the words could not be saved, shown in the sheet (build 261). A sheet's messages
    /// belong in the sheet (build 238), and closing it would have thrown the words away.
    @State private var saveProblem: String?
    /// What the field was filled with, so a line on file the field never showed is never
    /// written over (build 261's review).
    @State private var shownLookingBack = ""
    /// The one field on the sheet; on the Mac the cursor starts in it (1.0).
    @FocusState private var lookingBackFocused: Bool

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var isPhone: Bool { sizeClass == .compact }
    #else
    private var isPhone: Bool { false }
    #endif

    private var day: DateOnly { DateOnly.today() }
    private var tint: Color { Theme.eveningTint }

    /// Still open and dated today or earlier. Undated tasks are deliberately left out: a task
    /// with no date was never promised to this day, so it did not "not happen".
    private var leftovers: [TaskRef] { model.index.openTasks(dueOnOrBefore: day, byDeadlineToo: false) }

    private var tomorrow: DateOnly { day.adding(days: 1) }

    private var finished: [TaskRef] { model.index.tasksCompleted(on: day) }

    /// Tomorrow's list is the planner's own question for tomorrow (build 174) — the same list
    /// **Start the day** will show in the morning — **without today's leftovers**, which are
    /// drawn above with their own buttons. Pressing **Tomorrow** on one moves it down here.
    private var tomorrowActions: [TaskRef] {
        let left = Set(leftovers.map(\.id))
        return model.actionsForPlanning(on: tomorrow).filter { !left.contains($0.id) }
    }

    /// Everything dated tomorrow, then at most this many next actions: one per project would
    /// otherwise push the line about the day off the bottom of a phone (build 213's lesson).
    /// An action already marked **First** is always shown, so a mark can always be taken off.
    private let nextActionsShown = 6

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            heading
            Divider()
            ScrollView {
                // Build 237, his order: the three things to act on first — what was left over,
                // tomorrow, and the line about today — and what the day achieved at the foot,
                // where it can be read at leisure once the work is done.
                VStack(alignment: .leading, spacing: 18) {
                    if leftovers.isEmpty {
                        allClear
                    } else {
                        didNotHappen
                    }
                    tomorrowSection
                    lookingBackField
                    Divider()
                    whatYouDid
                    PlannedWorkedSection(table: model.plannedAndWorked(on: day),
                                         clockOn: model.focus?.title,
                                         waitingForCloud: model.dailyNoteIsWaitingForCloud(day))
                }
                .padding(isPhone ? 14 : 20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        // One name the screen test can wait for: what it is really checking is that this view
        // builds at all, on both platforms (build 190). Accessibility only — nothing here takes
        // a press.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("closeDay.screen")
        .frame(minWidth: isPhone ? nil : 480)
        .frame(maxWidth: fillOnPhone, maxHeight: fillOnPhone, alignment: .topLeading)
        .sheetChrome(title: "Close the day", tint: tint, actionTitle: "Done",
                     cancel: { close() }, act: { finish() })
        // A swipe down is easily made by accident; with words not saved, only Cancel closes this.
        .interactiveDismissDisabled(lookingBack != shownLookingBack)
        #if os(macOS)
        // 1.0: the cursor starts in the first field, so the first key pressed types (the sheet
        // used to open with the focus ring on Cancel). Escape still cancels.
        .defaultFocus($lookingBackFocused, true)
        .onAppear { DispatchQueue.main.async { lookingBackFocused = true } }
        #endif
        .onAppear {
            model.loadFirstPicks()
            guard !loaded else { return }
            hintOpens = HintRule.counting(hintOpens)
            lookingBack = model.lookingBack(for: day)
            shownLookingBack = lookingBack
            loaded = true
        }
        .task { await model.loadEvents(for: tomorrow) }
    }

    /// Written out rather than a ternary with `nil` in one arm: `.infinity` is a member of
    /// `CGFloat`, not of `CGFloat?`, and there is no compiler here to settle it (build 199).
    private var fillOnPhone: CGFloat? {
        if isPhone { return CGFloat.infinity }
        return nil
    }

    /// Filled, like the morning's cup (build 245): an outline in a toolbar-sized button carries
    /// almost none of its tint (build 156). One place, so the button and this heading agree.
    static let symbol = "moon.fill"

    private var heading: some View {
        // 1.0: the title is in the bar above; this line is the day.
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(DayWords.withWeekday(day))
                .font(Txt.label)
                .foregroundStyle(.soft)
        }
        .padding(.horizontal, isPhone ? 14 : 20)
        .padding(.vertical, 12)
    }

    /// **Build 236: be proud of the day** — his words. He chose the count and what the work
    /// served over every task by name: **Done** already lists the names, and a list of twelve
    /// lines reads as a report, while "Healthy body · 3" reads as a day that went somewhere.
    /// `NoteIndex.servedCounts(of:)` (Core, tested) decides the grouping.
    @ViewBuilder
    private var whatYouDid: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title: "What you did today", tint: Theme.eveningTint)
            // The count once, as the green capsule it has been since build 223; the section
            // headings below carry their own counts, so the old row of two capsules would only
            // have repeated them (build 169).
            CountPill(text: pillText(finished.count, "finished today"),
                      markName: "checkmark.circle", tint: ParaKind.project.tint)
            if finished.isEmpty {
                Text("No task was ticked off today. That is a day too.")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
            } else {
                ForEach(model.index.servedCounts(of: finished)) { served in
                    ServedRow(served: served)
                }
            }
        }
    }

    /// Tomorrow's calendar, then what is waiting, each with a **First** mark. The mark only
    /// marks — his choice: no block is made, and **Start the day** shows the marked ones at the
    /// top in the morning. Stored in the vault (`FirstPicks`, Core), so a mark made on the phone
    /// tonight is on the Mac tomorrow.
    private var tomorrowSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Two headings, his ask (build 239): "Tomorrow" alone did not say that the rows under
            // it were calendar events, and one heading over both the events and the actions
            // could only be true of one of them.
            if model.showsCalendarEvents {
                SectionLabel(title: "Tomorrow's events · " + tomorrowText, tint: Theme.eveningTint)
                CalendarEventRows(date: tomorrow, compact: true)
            }
            SectionLabel(title: "To do tomorrow", tint: Theme.eveningTint)
                .padding(.top, model.showsCalendarEvents ? 8 : 0)
            if tomorrowShown.isEmpty {
                Text("Nothing is planned for tomorrow yet")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
            } else {
                HintParagraph(text: "First, on the left, marks what comes first. Tomorrow morning it is at the top of the picking list.",
                              opens: hintOpens, tint: tint, identifier: "closeDay.how")
                ForEach(tomorrowShown) { ref in
                    // **First** in front of the row, larger (build 240): the tick circle came
                    // first before, and a press meant for the mark finished the task instead.
                    HStack(alignment: .top, spacing: 12) {
                        PickButton(isOn: model.firstPicks.isFirst(ref, on: tomorrow), tint: tint,
                                   onTitle: "First", offTitle: "First", large: true) {
                            model.toggleFirst(ref, on: tomorrow)
                        }
                        .accessibilityIdentifier("closeDay.first.\(ref.task.title)")
                        TaskRow(ref: ref, showNote: true) { model.toggle(ref) }
                    }
                }
                if tomorrowHidden > 0 {
                    Text(tomorrowHidden == 1 ? "…and 1 more next action." : "…and \(tomorrowHidden) more next actions.")
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                }
            }
        }
    }

    /// "Thursday 2026-10-01", the same form as the date at the top of the sheet.
    private var tomorrowText: String { DayWords.withWeekday(tomorrow) }

    /// Dated for tomorrow, and every marked one, always; then the first few next actions.
    private var tomorrowShown: [TaskRef] {
        let all = tomorrowActions
        let dated = all.filter { isForTomorrow($0) }
        let marked = all.filter { !isForTomorrow($0) && model.firstPicks.isFirst($0, on: tomorrow) }
        let others = all.filter { !isForTomorrow($0) && !model.firstPicks.isFirst($0, on: tomorrow) }
        return dated + marked + Array(others.prefix(nextActionsShown))
    }

    /// Dated tomorrow (or earlier and not a leftover). A next action dated next week is still
    /// only a next action here.
    private func isForTomorrow(_ ref: TaskRef) -> Bool {
        guard let due = ref.task.dueDate else { return false }
        return due <= tomorrow
    }

    private var tomorrowHidden: Int {
        max(0, tomorrowActions.count - tomorrowShown.count)
    }

    /// "1 task finished today", never "1 tasks".
    private func pillText(_ count: Int, _ tail: String) -> String {
        count == 1 ? "1 task \(tail)" : "\(count) tasks \(tail)"
    }

    /// Nothing open and dated is worth saying in words. An empty list with a heading over it
    /// reads as a screen that failed to load (build 100).
    private var allClear: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Nothing was left over")
                .font(Txt.value.weight(.semibold))
            Text("Everything with a date for today or earlier is done or dropped.")
                .font(Txt.label)
                .foregroundStyle(.soft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var didNotHappen: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title: "Did not happen", count: leftovers.count, tint: Theme.eveningTint)
            // Real `TaskRow`s: a tick here ticks the task in its own note, and the task menu and
            // the date popover come with it. Build 149's rule — reach for `TaskRow` for any list
            // of tasks, because a second one only repeats work and then drifts. Its `.draggable`
            // is safe: this is not a `List(selection:)` (builds 71 to 74).
            ForEach(leftovers) { ref in
                LeftoverRow(ref: ref, today: day, tint: tint)
            }
            if leftovers.count > 1 {
                Button("Move all \(leftovers.count) to tomorrow") {
                    model.moveTasks(leftovers, to: day.adding(days: 1))
                }
                .font(Txt.label)
                .padding(.top, 2)
            }
        }
    }

    private var lookingBackField: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(title: "How was today?", tint: Theme.eveningTint)
            TextField("One line, if you feel like it", text: $lookingBack, axis: .vertical)
                .lineLimit(1...5)
                .textFieldStyle(.plain)
                .focused($lookingBackFocused)
                .accessibilityIdentifier("closeDay.lookingBack")
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color.secondary.opacity(0.08)))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.secondary.opacity(0.35)))
            Text("Goes into today's daily note, under **Looking back**.")
                .font(Txt.listSecond)
                .foregroundStyle(.soft)
            if let saveProblem {
                Text(saveProblem)
                    .font(Txt.label)
                    .foregroundStyle(Theme.attention.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// **Done saves the line; Cancel does not.** The tick boxes and the Tomorrow buttons have
    /// already written their notes when they were pressed, so nothing there waits for this — the
    /// footer only decides the fate of the words in the field.
    ///
    /// **When the words cannot be written, the sheet stays open** and says why (build 261): a
    /// note still coming from iCloud is no longer waited for, and closing would lose them.
    private func finish() {
        if let problem = model.saveLookingBack(lookingBack, for: day, shown: shownLookingBack) {
            saveProblem = problem
            return
        }
        close()
    }

    private func close() {
        model.activeSheet = nil
    }
}

/// One fact about the day as a capsule.
///
/// Its own small view rather than the review's `ReviewStat`: that one is built around a week's
/// report and its worries. **Start the day** (build 233) is its second user, so it is no longer
/// private to this file. If a third screen ever wants it, that is the moment to move it into
/// `Theme.swift` — the note build 214 left about `HeaderActionButton`.
struct CountPill: View {
    let text: String
    let markName: String
    let tint: Color

    var body: some View {
        MarkLabel(text, markName, text: .footnote)
            .font(Txt.label.weight(.semibold))
            .foregroundStyle(tint.capsuleWords)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(tint.opacity(0.12)))
            .overlay(Capsule().strokeBorder(tint.opacity(0.45)))
    }
}

/// **Planned and worked** (build 259), the last part of PARAGON Time and Focus, as drawn
/// (https://claude.ai/artifact/G9Mpn5nAQtx4ByLXtptDZX): each thing beside the time planned for
/// it and the time the focus clock measured, then **All of today**. `PlannedAndWorked` (Core,
/// tested) decides the rows; this only draws them.
///
/// **At the foot, after What you did today**, not between **Did not happen** and **How was
/// today?** as the drawing had it: build 237's order is his — what to act on first, the look
/// back on the day at the foot — and this is a look back.
///
/// **Worked longer than planned is orange and bold**, as drawn: it is the one number worth a
/// second look, and bold keeps it from resting on colour alone. A cell with nothing to say is a
/// dash, never a zero (build 141).
///
/// **Every empty or partial state says why** (build 100): a clock not stopped yet is not in the
/// note, and a note still coming from iCloud cannot be read — neither may look like "nothing".
private struct PlannedWorkedSection: View {
    let table: PlannedAndWorked
    /// The focus timer's task while it runs or is paused: its time is written to the note only
    /// when it is stopped, so the table cannot hold it yet.
    var clockOn: String?
    var waitingForCloud = false
    @AppStorage(TaskTimeSetting.key) private var useTaskTimes = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title: "Planned and worked", tint: Theme.eveningTint)
            if table.isEmpty {
                Text(emptyMessage)
                    .font(Txt.value)
                    .foregroundStyle(.soft)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                grid
                Text(caption)
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let clockOn {
                Text("The focus timer on \u{201C}\(clockOn)\u{201D} is not stopped yet. Its time is added here when you stop it.")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        // Accessibility only, for the screen test: nothing here takes a press.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("closeDay.plannedWorked")
    }

    /// `LocalizedStringKey`, so the bold words render; written as `if`, never a ternary of two
    /// literals inside `Text(…)`, which would make a plain `String` and show the asterisks.
    private var emptyMessage: LocalizedStringKey {
        if waitingForCloud {
            return "Today's note is still coming from iCloud, so the plan and the timer's times cannot be read yet."
        }
        if clockOn != nil {
            return "Nothing was planned in **Plan** today."
        }
        return "Nothing was planned in **Plan** today, and the focus timer was not used."
    }

    /// Names the task's own time only while **Use task times** is on: off, no task time is used.
    private var caption: LocalizedStringKey {
        if useTaskTimes {
            return "Planned is the block in **Plan**, or the task's own time. Worked is what the focus timer measured."
        }
        return "Planned is the block in **Plan**. Worked is what the focus timer measured."
    }

    /// Modifiers go on the cells and on the whole grid, **never on a `GridRow`**: a modified row
    /// is no longer a row to the grid, and would be drawn as one cell across every column.
    private var grid: some View {
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 14, verticalSpacing: 6) {
            GridRow {
                header("Task")
                header("Planned")
                    .gridColumnAlignment(.trailing)
                header("Worked")
                    .gridColumnAlignment(.trailing)
            }
            ForEach(table.rows) { row in
                GridRow {
                    Text(row.title)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    cell(row.planned)
                    cell(row.worked, over: row.isOver)
                }
            }
            Divider()
            GridRow {
                Text("All of today")
                    .bold()
                cell(table.plannedTotal)
                    .bold()
                cell(table.workedTotal)
                    .bold()
            }
        }
        .font(Txt.value)
    }

    /// Spelled like `SectionLabel`, as the drawing has it.
    private func header(_ title: String) -> some View {
        Text(title.uppercased())
            .font(Txt.label.weight(.semibold))
            .tracking(0.6)
            .foregroundStyle(.soft)
    }

    /// "45 min", "1 h 30" — the task's own time button's words (`TaskTime.label`). Returns a
    /// `Text`, so the totals can be made bold without leaving `Text`.
    private func cell(_ minutes: Int?, over: Bool = false) -> Text {
        guard let minutes else {
            return Text("\u{2013}").foregroundStyle(Theme.soft)
        }
        let text = Text(TaskTime.label(minutes)).monospacedDigit()
        return over ? text.foregroundStyle(Theme.attention.ink).bold() : text
    }
}

/// One thing the day's finished tasks went towards, with how many.
///
/// The goal's own star or target and its gold (`ChainSymbol` / `ChainTint`, build 189), an
/// area's pink, or the note's own kind: the same pictures and colours the rest of the app uses
/// for the same things (build 168).
///
/// Shared since build 263: the Weekly review's step 7 draws the week's work the same way, so
/// a goal looks the same on the evening of a day and at the end of the week.
///
/// **`compact: true` is a small capsule** (build 267): symbol, name and count in the thing's
/// own colour, for the Done diary, where a day carries several of them side by side in a
/// `WrappingHStack`. The same view in two sizes, like `CalendarEventRow(compact:)` (build 212),
/// never a second view that could drift. Close the day and the review keep the roomy form.
struct ServedRow: View {
    @EnvironmentObject private var model: AppModel
    let served: ServedCount
    let compact: Bool

    /// Written out, so the default for `compact` is certain and no caller has to change.
    init(served: ServedCount, compact: Bool = false) {
        self.served = served
        self.compact = compact
    }

    var body: some View {
        if compact {
            capsule
        } else {
            roomy
        }
    }

    private var capsule: some View {
        HStack(spacing: 4) {
            MarkImage(symbol, text: .callout)
            // A wrapping row places each item at its full width and never squeezes one, so the
            // whole capsule has to fit the narrowest column it lives in (builds 250, 255): the
            // Mac's middle column at its 220-point minimum leaves the card about 185 points.
            // 120 for the name plus the symbol, the count, the gaps and the padding is about
            // 167. A longer name ends in "…" inside the capsule; the count is never cut off.
            Text(served.title)
                .lineLimit(1)
                .frame(maxWidth: 120, alignment: .leading)
            Text("\(served.count)")
                .monospacedDigit()
                .foregroundStyle(.soft)
        }
        .font(Txt.label.weight(.medium))
        .foregroundStyle(tint.capsuleWords)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(Capsule().fill(tint.opacity(0.12)))
        .overlay(Capsule().strokeBorder(tint.opacity(0.35)))
    }

    private var roomy: some View {
        HStack(spacing: 8) {
            MarkImage(symbol)
                .foregroundStyle(tint)
                .frame(width: 18)
            Text(served.title)
                .font(Txt.value.weight(.medium))
                .foregroundStyle(tint.ink)
                .lineLimit(2)
            Text(served.count == 1 ? "1 task" : "\(served.count) tasks")
                .font(Txt.value)
                .foregroundStyle(.soft)
            Spacer(minLength: 0)
        }
    }

    private var symbol: String {
        switch served.kind {
        case .goal: return ChainSymbol.forGoal(named: served.title, in: model.index)
        case .area: return ChainSymbol.area
        case .note(let kind): return SidebarSection.kind(kind).markName
        }
    }

    private var tint: Color {
        switch served.kind {
        case .goal: return ChainTint.forGoal(named: served.title, in: model.index)
        case .area: return ParaKind.area.tint
        case .note(let kind): return kind.tint
        }
    }
}

/// A task that did not happen, with **Tomorrow** and **Day…** beside it.
///
/// Its own view because **Day…** needs a popover of its own, and a popover is state that
/// belongs to one row (build 83's reason for `MapNodeBox`).
private struct LeftoverRow: View {
    @EnvironmentObject private var model: AppModel
    let ref: TaskRef
    let today: DateOnly
    let tint: Color
    @State private var choosingDay = false

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            TaskRow(ref: ref, showNote: true) { model.toggle(ref) }
            Button {
                model.moveTasks([ref], to: today.adding(days: 1))
            } label: {
                // The padding goes **inside** the label: a Button's tap area is its label, and
                // padding put outside only moves it (build 186).
                capsule("Tomorrow", colour: tint)
            }
            .buttonStyle(.plain)
            .help("Move this to tomorrow")
            Button {
                choosingDay = true
            } label: {
                capsule("Day…", colour: Theme.soft)
            }
            .buttonStyle(.plain)
            .help("Move this to another day")
            .popover(isPresented: $choosingDay) {
                // Round 8 (build 315): the task's date window, with its **At** line. A day
                // alone moves the task as before; a changed time is written with the day.
                DateTimeChoiceView(current: today.adding(days: 1), time: ref.task.dueTime,
                                   cancel: { choosingDay = false }) { chosen, at in
                    choosingDay = false
                    guard let chosen else { return }
                    if at == ref.task.dueTime {
                        model.moveTasks([ref], to: chosen)
                    } else {
                        model.setDue(ref, date: chosen, time: at)
                    }
                }
                .datePopoverRoom()
            }
        }
    }

    private func capsule(_ title: String, colour: Color) -> some View {
        Text(title)
            .font(Txt.label.weight(.semibold))
            .foregroundStyle(colour)
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .overlay(Capsule().strokeBorder(colour.opacity(0.55), lineWidth: 1))
            .contentShape(Capsule())
    }
}
