import SwiftUI
import ParagonCore

/// Plan the day: the calendar, your own blocks, and the day's actions.
///
/// He drew this and chose its shape twice from previews — first the three parts and a shared
/// hour ruler (https://claude.ai/code/artifact/82be810e-11ca-4c7b-8fc2-3863ff07cfbd), then where
/// they sit (https://claude.ai/code/artifact/c8934eb1-0b1e-46ca-a3e7-4a3a90b2a5ae): the actions
/// in the **middle column** and the day's two lanes in the **detail column** of the ordinary
/// window, with the floating window kept as an extra.
///
/// So the screen is two pieces that also work apart:
/// - `PlannerActionsView` — the middle column.
/// - `PlannerDayView` — the detail column: the header, the hours, the two lanes.
/// - `PlannerView` — both side by side, for the ⇧⌘P window and for the phone.
///
/// The day they show is `AppModel.plannerDay`, not each view's own state, or the two columns
/// would drift apart.
///
/// A block is deliberately **not** a calendar event and **not** a task. It says where he means
/// to be, and it is a line in the daily note under `## Plan`. Nothing here writes to Apple
/// Calendar — that is `TimeBlocksView`, and it is reached from the header button.
/// The name a plan block takes from a task.
///
/// `#next` is a mark, not part of the name, so it comes off — exactly as `blockTime` strips it
/// for an Apple Calendar block (build 174's rule). His own tags stay: those carry information.
///
/// **One place, because there are two ways in.** The ⊕ button in the Actions column has written
/// the raw title since build 149, so a dropped task and a pressed ⊕ would have put different
/// words into the daily note for the same task (build 168's rule). **Start the day** (build 233)
/// is the third way in, which is why this is no longer private to this file. The rule itself
/// moved into Core as `TaskItem.planTitle` (build 259), because **Planned and worked** matches a
/// block to the clock's lines by this very name and has to be tested.
func planBlockTitle(from task: TaskItem) -> String {
    task.planTitle
}

struct PlannerView: View {
    @EnvironmentObject private var model: AppModel

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var isPhone: Bool { sizeClass == .compact }
    #else
    private var isPhone: Bool { false }
    #endif

    /// The action whose tile was tapped: the small menu is about this one (build 312).
    @State private var tapped: TaskRef?
    /// The action **Pick a time…** was chosen for; the day's own block sheet takes it from here.
    @State private var picking: TaskRef?

    /// **Next free time**: placed, and the message says where — or says there is no room.
    private func placeAtNextFreeTime(_ ref: TaskRef) {
        // Round 352: the words come from Core, and say when the block runs past the working day.
        let (slot, written) = model.planAtNextFreeTime(ref, on: model.plannerDay)
        if let message = DayPlan.nextFreeMessage(slot, written: written, workdayEnds: model.workdayEnds) {
            model.flash(message)
        }
    }

    var body: some View {
        if isPhone {
            VStack(spacing: 0) {
                // **The actions, pinned above the hours** (build 227). On the phone the whole
                // day — about 800 points — stood above the Actions list, so an action could only
                // reach an hour by being dragged up the entire page, and his test of build 222
                // found no way to do it at all. The tray stays put while the hours scroll under
                // it: scroll to the hour, then drag. It is the week screen's own tray, which his
                // test of 225 proved drags on the iPhone. The full list stays at the foot for
                // ticking, the task menu and the ⊕ button — the tray is for placing, the list for
                // working, which is why one action in both is not two doors into one room.
                TaskTray(items: model.actionsForPlanning(on: model.plannerDay),
                         title: "Actions",
                         dropHint: "Drag this onto an hour",
                         caption: "Tap one for a time, or hold and drag it onto an hour.",
                         shown: 6,
                         identifier: "plan.tray",
                         onTap: { tapped = $0 })
                // Build 312: a tap asks where it goes. Dragging stays as the other way.
                .confirmationDialog(tapped?.task.shownTitle ?? "",
                                    isPresented: Binding(get: { tapped != nil },
                                                         set: { if !$0 { tapped = nil } }),
                                    titleVisibility: .visible,
                                    presenting: tapped) { ref in
                    Button("Next free time") { placeAtNextFreeTime(ref) }
                        .accessibilityIdentifier("plan.tile.nextFree")
                    Button("Pick a time\u{2026}") { picking = ref }
                        .accessibilityIdentifier("plan.tile.pickTime")
                    Button("Cancel", role: .cancel) {}
                }
                // One scroll for the whole page, never two inside each other (build 127).
                ScrollView {
                    VStack(spacing: 0) {
                        PlannerDayView(scrolls: false, picking: $picking)
                        Divider().padding(.vertical, 10)
                        PlannerActionsView(scrolls: false)
                    }
                }
            }
        } else {
            HStack(spacing: 0) {
                PlannerDayView(scrolls: true)
                Divider()
                PlannerActionsView(scrolls: true)
                    .frame(width: 290)
            }
        }
    }
}

// MARK: The day: hours, calendar, blocks

/// The detail column: the day's header and its two lanes.
struct PlannerDayView: View {
    @EnvironmentObject private var model: AppModel
    /// False in the Mac's separate Plan the day window, which has no timer bar (build 256).
    @Environment(\.focusBarShown) private var focusBarShown
    /// False when a parent is already scrolling, so the phone never nests two scroll views.
    var scrolls: Bool = true
    /// The action the phone's tray asked a time for (**Pick a time…**, build 312). Taken once,
    /// then set back to nil. Nothing on the Mac sets it.
    var picking: Binding<TaskRef?> = .constant(nil)
    @Environment(\.phoneLook) private var phoneLook

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var isPhone: Bool { sizeClass == .compact }
    #else
    private var isPhone: Bool { false }
    #endif

    @State private var editing: PlanBlock?
    @State private var draftTitle = ""
    @State private var draftStart = 9 * 60
    @State private var draftMinutes = 60
    @State private var draftInCalendar = false
    /// Build 425: Save was pressed and the note has not answered yet; why it said no.
    @State private var savingDraft = false
    @State private var draftProblem: String?
    @State private var sheet: PlannerSheet?

    /// Six in the morning to eleven at night covers a day without making the column a mile long.
    private let firstHour = 6
    private let lastHour = 23
    private let hourHeight: CGFloat = 44

    private var day: DateOnly { model.plannerDay }
    private var blocks: [PlanBlock] { model.planBlocks(for: day) }
    private var laneHeight: CGFloat { CGFloat(lastHour - firstHour + 1) * hourHeight }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            if scrolls {
                ScrollView { lanesRow }
            } else {
                lanesRow
            }
        }
        .navigationTitle("Plan")
        #if os(macOS)
        // 1.0 (the reviewer's point): on the Mac a page's actions live in the window's toolbar,
        // not inside the page. The same six buttons with the same names; the header keeps the
        // day's name and its summary.
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                previousDayButton
                todayButton
                nextDayButton
                blockButton
                    .labelStyle(.titleAndIcon)
                weekButton
                    .labelStyle(.titleAndIcon)
                calendarBlocksButton
            }
        }
        #endif
        .task(id: day) {
            await model.loadEvents(for: day)
            // Which of this day's blocks he has copied into Apple Calendar. Asked per day: the
            // planner can stand on any date, and `timeBlocks` only covers the coming weeks.
            await model.loadPlanLinks(for: day)
        }
        // **Pick a time…** from the phone's tray: the block sheet that **+ Block** opens, with
        // the action's name and length filled in and the next free time as the start.
        .onChange(of: picking.wrappedValue?.id) { _, _ in
            guard let ref = picking.wrappedValue else { return }
            picking.wrappedValue = nil
            let length = model.planLength(of: ref.task)
            // Round 352: the same search as Next free time, working day first.
            let slot: DayPlan.FreeSlot? = DayPlan.nextFreeSlot(length: length, from: model.planningStart(on: day),
                                                               workdayEnds: model.workdayEnds,
                                                               busy: model.planningBusy(on: day))
            let start = slot?.start ?? nextFreeStart()
            startNewBlock(at: start, titled: planBlockTitle(from: ref.task), minutes: length)
        }
        // One sheet for all of it, keyed by what is being shown (build 44).
        .sheet(item: $sheet) { which in
            switch which {
            case .block: editorSheet
            case .calendarBlocks: calendarBlocksSheet
            }
        }
    }

    // MARK: Header

    /// **One row when it fits, two when it does not** (build 226). Build 225 added **Week** to a
    /// row of fixed-size buttons, and the only thing left that could give way was the day's
    /// name — so on the phone it was squeezed to "Mon-day…" and the count to "no block…".
    /// Build 138's fault exactly, and mine. `ViewThatFits` tries the single row first and falls
    /// back to the name above the buttons, on any width and with no `isPhone` in it — the ⇧⌘P
    /// window can be narrow too.
    private var header: some View {
        #if os(macOS)
        // The buttons are in the window's toolbar (1.0); the page keeps the day.
        titleBlock
            .frame(maxWidth: .infinity, alignment: .leading)
            // Build 393 (pick 22): the day starts where the lanes' words start.
            .padding(.leading, Self.laneContentStart)
            .padding(.trailing, 12)
            .padding(.vertical, 8)
        #else
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                titleBlock
                Spacer(minLength: 6)
                controls
            }
            VStack(alignment: .leading, spacing: 8) {
                titleBlock
                controls
            }
        }
        .padding(.leading, Self.laneContentStart)
        .padding(.trailing, 12)
        .padding(.vertical, 8)
        #endif
    }

    /// Build 393 (pick 22): where the lanes' words start, measured from the page's left edge:
    /// the hour column, then the lane title's own inset. The day header starts here too
    /// (it was 12; "Calendar" 42; the hour labels end at 28).
    private static let hoursWidth: CGFloat = 34
    private static let laneLabelInset: CGFloat = 8
    private static let laneContentStart: CGFloat = hoursWidth + laneLabelInset

    /// One line each, never two: `ViewThatFits` measures the single-line width, so the row is
    /// only chosen when the whole name fits beside the buttons — and when it does not, the name
    /// gets a line of its own and still needs only one.
    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(dayTitle)
                .font(Txt.listTitle)
                .lineLimit(1)
            if !summary.isEmpty {
                Text(summary)
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .lineLimit(1)
            }
        }
    }

    /// The phone's and the iPad's row of buttons, inside the page. On the Mac the same buttons
    /// are toolbar items (`body`).
    private var controls: some View {
        HStack(spacing: 10) {
            HStack(spacing: 2) {
                previousDayButton
                todayButton
                nextDayButton
            }
            .buttonStyle(.borderless)
            .fixedSize()
            blockButton
                .fixedSize()
            weekButton
                .fixedSize()
            moreMenu
                .buttonStyle(.borderless)
                .fixedSize()
        }
    }

    /// Build 312: the last button in the row was a picture with no word. It is now the
    /// three-rings **More** mark every other menu wears, and the menu says what it opens.
    /// The Mac's toolbar keeps its own button, with its tooltip.
    private var moreMenu: some View {
        Menu {
            Button {
                sheet = .calendarBlocks
            } label: {
                MarkLabel("Blocks in Apple Calendar", "calendar.badge.clock")
            }
            .accessibilityIdentifier("plan.calendarBlocks")
        } label: {
            MarkImage("ellipsis.circle", size: Marks.tap)
        }
        .accessibilityLabel("More")
        .accessibilityIdentifier("plan.more")
    }

    private var previousDayButton: some View {
        Button { move(-1) } label: { MarkImage("chevron.left", size: Marks.tap) }
            .help("The day before")
            .accessibilityLabel("The day before")
            .accessibilityIdentifier("plan.previousDay")
    }

    private var todayButton: some View {
        Button("Today") { model.plannerDay = .today() }
            .disabled(day == .today())
            .accessibilityIdentifier("plan.today")
    }

    private var nextDayButton: some View {
        Button { move(1) } label: { MarkImage("chevron.right", size: Marks.tap) }
            .help("The day after")
            .accessibilityLabel("The day after")
            .accessibilityIdentifier("plan.nextDay")
    }

    private var blockButton: some View {
        Button {
            startNewBlock(at: nextFreeStart())
        } label: {
            MarkLabel("Block", "plus")
        }
        .help("Add a block to this day's plan")
        .accessibilityIdentifier("plan.block")
    }

    /// **The way in to the week, and deliberately not a sidebar row of its own.** Calendar →
    /// Week has been a full week screen since long before build 225, and a second row pointing
    /// at it would be two doors into one room (build 166). What it lacked was a short way in
    /// from where the day is already being planned.
    private var weekButton: some View {
        Button {
            // Build 312: on the iPhone the week slides in inside the Plan tab, and the back
            // arrow leads here again. Everywhere else it is still Calendar › Week.
            if isPhone {
                model.openPlanWeek(for: day)
            } else {
                model.calendarMode = .week
                model.selectedWeek = WeekRef(containing: day)
                model.openSection(.calendar)
            }
        } label: {
            MarkLabel("Week", "calendar")
        }
        .accessibilityIdentifier("plan.week")
        .help("Plan the whole week: spread work across the seven days")
    }

    private var calendarBlocksButton: some View {
        Button {
            sheet = .calendarBlocks
        } label: {
            MarkImage("calendar.badge.clock", size: Marks.tap)
        }
        .help("The other kind of block: real events in Apple Calendar")
        .accessibilityLabel("Calendar blocks")
        .accessibilityIdentifier("plan.calendarBlocks")
    }

    private var dayTitle: String {
        DayWords.withWeekday(day)
    }

    /// Plain text, built outside the ViewBuilder.
    private var summary: String {
        var parts: [String] = []
        // Round 9 (build 316): on the iPhone, for today, the band above already counts the
        // blocks ("No time blocks today"), so this line does not say it again ("No blocks yet").
        if !(phoneLook && day == DateOnly.today()) {
            parts.append(blocks.isEmpty ? "No blocks yet" : (blocks.count == 1 ? "1 block" : "\(blocks.count) blocks"))
        }
        let events = model.events(on: day).filter { !$0.isAllDay }.count
        if events > 0 { parts.append(events == 1 ? "1 event" : "\(events) events") }
        return parts.joined(separator: " \u{00b7} ")
    }

    private func move(_ days: Int) {
        model.plannerDay = day.adding(days: days, calendar: WeekRef.calendar)
    }

    // MARK: The lanes

    private var lanesRow: some View {
        HStack(alignment: .top, spacing: 0) {
            hours
            lane(title: "Calendar", tint: SidebarSection.calendar.tint, placements: placedEvents)
            Divider()
            lane(title: "Time blocks", tint: Theme.planBlockTint, placements: placedPlan,
                 takesDrops: true)
        }
    }

    private var hours: some View {
        VStack(alignment: .trailing, spacing: 0) {
            ForEach(firstHour...lastHour, id: \.self) { hour in
                Text(String(format: "%02d", hour))
                    .font(Txt.listSecond.monospacedDigit())
                    .foregroundStyle(.faint)
                    .frame(height: hourHeight, alignment: .top)
                    .padding(.trailing, 6)
            }
        }
        .frame(width: Self.hoursWidth)
        .padding(.top, 26)
    }

    /// One titled column of hour rules with its items on top.
    ///
    /// Items are placed with `.offset` inside a top-leading stack, **never `.position`**: a
    /// positioned view claims its parent's whole size and swallows every click in it (build 85).
    /// Their width comes from `GeometryReader`, because two things at the same hour share it.
    /// `takesDrops` belongs to the **Time blocks** lane alone. The Calendar lane is read only —
    /// nothing in PARAGON writes to Apple Calendar without being asked (build 33) — and a target
    /// that accepts a drop and then does nothing is worse than no target (build 175).
    private func lane(title: String, tint: Color, placements: [PlannerPlacement],
                      takesDrops: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel(title: title, count: nil, tint: tint)
                .padding(.horizontal, Self.laneLabelInset)
                .padding(.bottom, 6)
                .frame(height: 26, alignment: .bottom)
            GeometryReader { geometry in
                ZStack(alignment: .topLeading) {
                    VStack(spacing: 0) {
                        ForEach(firstHour...lastHour, id: \.self) { hour in
                            VStack(spacing: 0) {
                                Divider()
                                Spacer(minLength: 0)
                            }
                            // Each hour is its own cell of exactly `hourHeight`, which is the
                            // same layout the even spacers drew and is now a thing a task can
                            // be dropped on. The cells are first in the `ZStack`, so a card
                            // always keeps its own click (builds 71-74).
                            .frame(height: hourHeight)
                            .modifier(HourDrop(active: takesDrops,
                                               perform: { ref in blockOut(ref, at: hour) }))
                        }
                    }
                    .frame(height: laneHeight)
                    ForEach(placements) { placed in
                        let box = slot(placed, width: geometry.size.width)
                        if let block = placed.block {
                            PlanBlockCard(block: block,
                                          inCalendar: model.isInAppleCalendar(block, on: day),
                                          x: box.x, width: box.width,
                                          hourHeight: hourHeight,
                                          firstHour: firstHour, lastHour: lastHour,
                                          edit: { startEditing(block) },
                                          change: { start, minutes in change(block, start: start, minutes: minutes) },
                                          remove: { model.removePlanBlock(block, on: day) },
                                          setInCalendar: { wanted in
                                              Task { await model.setInAppleCalendar(wanted, for: block, on: day) }
                                          },
                                          openEvent: openEventAction(for: block),
                                          focus: focusAction(for: block))
                        } else if let task = placed.task {
                            taskCard(placed, task: task, x: box.x, width: box.width)
                        } else {
                            item(placed, tint: tint, x: box.x, width: box.width)
                        }
                    }
                    // Last in the stack, so it lies over the cards, and hit testing is off so it
                    // can never take a card's click (builds 71-74).
                    NowLine(isToday: day == .today(),
                            firstHour: firstHour,
                            lastHour: lastHour,
                            hourHeight: hourHeight,
                            leading: 4)
                }
            }
            .frame(height: laneHeight)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Where one item sits across the lane. Two events at the same time stand side by side at
    /// half the width, three at a third, and so on — the same rule the Calendar section's
    /// schedule has used since build 61.
    private func slot(_ placed: PlannerPlacement, width: CGFloat) -> (x: CGFloat, width: CGFloat) {
        let usable = max(40, width - 12)
        let each = usable / CGFloat(max(1, placed.lanes))
        return (4 + each * CGFloat(placed.lane), max(30, each - 3))
    }

    /// An event from Apple Calendar. Read only: nothing here writes to the calendar.
    private func item(_ placed: PlannerPlacement, tint: Color, x: CGFloat, width: CGFloat) -> some View {
        PlanCardFace(title: placed.title, time: placed.time, startTime: placed.startTime,
                     height: placed.height, tint: tint, filled: false)
            .frame(width: width, height: placed.height)
            .offset(x: x, y: placed.top)
    }

    /// A task that has a time of day, at its hour (build 277). It sits in the right-hand lane
    /// with the plan blocks and shares the width with them, but it is **not a plan block and
    /// must not look like one**: no orange, no grip, and it cannot be moved. Pressing it opens
    /// the task's note.
    private func taskCard(_ placed: PlannerPlacement, task: TaskRef, x: CGFloat, width: CGFloat) -> some View {
        PlanTaskCard(title: placed.title, time: placed.time, startTime: placed.startTime,
                     noteTitle: task.noteTitle, height: placed.height,
                     open: { openNote(of: task) })
            .frame(width: width, height: placed.height)
            .offset(x: x, y: placed.top)
    }

    /// Shows the note a task lives in, the way the Actions column's **Open …** does.
    private func openNote(of ref: TaskRef) {
        guard let note = model.note(at: ref.notePath) else { return }
        model.show(note)
    }

    /// **Focus on this** for a block's menu, or nil where no timer bar can be seen. A function
    /// for the same reason as `openEventAction(for:)`. The planner's own day goes with it, so the
    /// block's task is looked for on that day (build 267). Read into a constant first, so the
    /// closure keeps the day the menu was opened on.
    private func focusAction(for block: PlanBlock) -> (() -> Void)? {
        guard focusBarShown else { return nil }
        let shownDay = day
        return { model.startFocus(onBlock: block, on: shownDay) }
    }

    /// "Open in Calendar", but only when the block really has a copy out there. Written as a
    /// function rather than a `map` on the optional: a closure that returns a closure is the
    /// kind of thing Swift's inference gives up on, and there is no compiler in this container.
    private func openEventAction(for block: PlanBlock) -> (() -> Void)? {
        guard let event = model.calendarBlock(for: block, on: day) else { return nil }
        return { model.openInCalendar(event) }
    }

    /// Moves or resizes a block and keeps its Apple Calendar copy with it, through the one
    /// sequential path (build 151): a move rewrites the key the event is found by.
    private func change(_ block: PlanBlock, start: Int, minutes: Int) {
        var moved = block
        moved.start = start
        moved.end = start + minutes
        let wanted = model.isInAppleCalendar(block, on: day)
        Task { await model.savePlanBlock(moved, on: day, replacing: block, inAppleCalendar: wanted) }
    }

    // MARK: Where things sit

    private func top(forMinutes minutes: Int) -> CGFloat {
        CGFloat(minutes - firstHour * 60) / 60 * hourHeight
    }

    /// The smallest a card is drawn: one line of words. A 3- or 5-minute block is far shorter
    /// than that on an hour of 44 points.
    private let shortestCard: CGFloat = 22

    private func height(forMinutes minutes: Int) -> CGFloat {
        max(shortestCard, CGFloat(minutes) / 60 * hourHeight)
    }

    /// Where a span's card **ends on screen**, in minutes: a short block's card reaches past its
    /// own end, so the next block would be drawn over it. Lanes are shared by this end, not the
    /// written one, so short blocks sit side by side instead of covering each other (build 260,
    /// when 3 and 5 minutes became choices).
    private func drawnEnd(of span: PlannerSpan) -> Int {
        let shortest = Int((shortestCard / hourHeight * 60).rounded(.up))
        return max(span.end, span.start + shortest)
    }

    /// The day's timed events, **cut to the day** (build 276). The cut is `EventDaySpan` in Core,
    /// the same one the Calendar section's day and the widget use: a meeting that began at 23:00
    /// yesterday starts at the top of today, and one that ends tomorrow ends at 24:00. Before
    /// this the clock time of the start was used as it stood, so an event from yesterday was
    /// drawn at 23:00 today, and one ending tomorrow (an end before its start) was drawn half
    /// an hour long. An event with no length at all still gets half an hour.
    ///
    /// **Then held to the hours this lane draws.** The lane starts at 06:00 and ends at 24:00,
    /// and nothing clips it, so a card that began above 06:00 would hang over the heading and
    /// take its words out of sight. The drawn box is the part from 06:00 on; the words keep the
    /// event's own times on this day (`wordsStart`, `wordsEnd`). An event wholly before 06:00 has
    /// nothing to draw here and is left out: the hours it lies in are not on this screen.
    private var placedEvents: [PlannerPlacement] {
        let windowStart = firstHour * 60
        let windowEnd = (lastHour + 1) * 60
        let spans: [PlannerSpan] = model.events(on: day).compactMap { event in
            guard !event.isAllDay else { return nil }
            let cut = EventDaySpan(start: event.start, end: event.end, on: day)
            var end = cut.endMinute
            if end <= cut.startMinute { end = min(cut.startMinute + 30, EventDaySpan.minutesInDay) }
            let from = max(cut.startMinute, windowStart)
            let to = min(end, windowEnd)
            guard to > from else { return nil }
            return PlannerSpan(id: event.id, start: from, end: to, title: event.title, block: nil,
                               wordsStart: cut.startMinute, wordsEnd: end)
        }
        return place(spans)
    }

    /// The plan's blocks and, since build 277, the day's tasks that have a time of day, placed
    /// together so overlapping ones share the width. Tasks come from `timedTasks(on:)` (Core),
    /// the one query Start the day and the Calendar section's day use as well.
    private var placedPlan: [PlannerPlacement] {
        var spans: [PlannerSpan] = blocks.map {
            PlannerSpan(id: "block-\($0.index)", start: $0.start, end: $0.end, title: $0.title, block: $0)
        }
        spans.append(contentsOf: timedTaskSpans)
        return place(spans)
    }

    /// The open tasks due on this day with a time of day, drawn from that time for their own
    /// length (`TimedTask.span`: the task's `~45m`, else half an hour), cut at midnight.
    ///
    /// **A task a plan block already stands for is not drawn twice**: Start the day puts a
    /// picked task into the plan at its time, and a card beside its own block would halve the
    /// width of both. A block stands for it when it has the task's name (compared the way
    /// **Planned and worked** compares names) and lies over the task's hour. Held to the hours
    /// the lane draws, as events are: a task that ends at or before 06:00 has no place here and
    /// is left out (one that starts before 06:00 and ends after it is drawn from 06:00); it is
    /// still in the Actions list.
    private var timedTaskSpans: [PlannerSpan] {
        let windowStart = firstHour * 60
        let windowEnd = (lastHour + 1) * 60
        let planned = blocks
        var spans: [PlannerSpan] = []
        for ref in model.index.timedTasks(on: day) {
            guard let range = TimedTask.span(of: ref.task, usesTaskTimes: model.usesTaskTimes) else { continue }
            let name = planBlockTitle(from: ref.task)
            let covered = planned.contains { block in
                NowAndNext.sameName(block.title, name) && block.start < range.upperBound && block.end > range.lowerBound
            }
            if covered { continue }
            let from = max(range.lowerBound, windowStart)
            let to = min(range.upperBound, windowEnd)
            guard to > from else { continue }
            spans.append(PlannerSpan(id: "task-\(ref.id)", start: from, end: to, title: ref.task.shownTitle,
                                     block: nil, wordsStart: range.lowerBound, wordsEnd: range.upperBound,
                                     task: ref))
        }
        return spans
    }

    /// Spans that overlap share the width. Sorted by start, then greedily given the first lane
    /// whose last item has finished; a gap with nothing running closes the group off. "Finished"
    /// is where its card ends on screen (`drawnEnd`), so a short card is never covered.
    private func place(_ spans: [PlannerSpan]) -> [PlannerPlacement] {
        var result: [PlannerPlacement] = []
        var group: [(span: PlannerSpan, lane: Int)] = []
        var laneEnds: [Int] = []

        func flush() {
            let count = max(1, laneEnds.count)
            for pair in group {
                result.append(PlannerPlacement(span: pair.span,
                                               top: top(forMinutes: pair.span.start),
                                               height: height(forMinutes: max(1, pair.span.end - pair.span.start)),
                                               lane: pair.lane,
                                               lanes: count))
            }
            group.removeAll()
            laneEnds.removeAll()
        }

        for span in spans.sorted(by: { $0.start == $1.start ? $0.end < $1.end : $0.start < $1.start }) {
            let end = drawnEnd(of: span)
            if let latest = laneEnds.max(), span.start >= latest { flush() }
            if let free = laneEnds.firstIndex(where: { $0 <= span.start }) {
                laneEnds[free] = end
                group.append((span, free))
            } else {
                laneEnds.append(end)
                group.append((span, laneEnds.count - 1))
            }
        }
        flush()
        return result
    }

    // MARK: Making and changing a block

    /// Just after the last block, so a new one lands somewhere sensible.
    private func nextFreeStart() -> Int {
        guard let last = blocks.map(\.end).max() else { return 9 * 60 }
        return min(last, lastHour * 60)
    }

    /// A task dragged from the **Actions** column becomes an hour's block at the hour it was
    /// dropped on. The Calendar section's day has taken task drops since build 61; the planner,
    /// the newer screen, never had it — the same drift as the Map's vocabulary before build 170.
    ///
    /// **It makes a plan block, never a Time Block.** Build 147 keeps those two apart on
    /// purpose: a plan block is a `TB:` line in the daily note and never leaves PARAGON, and
    /// whether a block is also in Apple Calendar stays his choice, per block, from the card
    /// (build 151). So this calls `addPlanBlock` rather than `savePlanBlock`: with no previous
    /// block and no calendar wanted, that whole async path reduces to this one write.
    ///
    /// **No sheet.** The point of the drag is that it is finished when you let go; a sheet would
    /// make it slower than the ⊕ button that is already there. The card can be dragged and
    /// resized afterwards (build 152), and the message says what happened rather than asking
    /// first — the same reasoning as build 221's overdue buttons.
    private func blockOut(_ ref: TaskRef, at hour: Int) {
        let title = planBlockTitle(from: ref.task)
        guard !title.isEmpty else { return }
        let start = hour * 60
        guard model.addPlanBlock(PlanBlock(start: start, end: start + 60, title: title), on: day) else { return }
        model.flash("Added to your plan at \(PlanBlock.clock(start)).")
    }

    private func startNewBlock(at start: Int, titled title: String = "", minutes: Int = 60) {
        editing = nil
        draftTitle = title
        draftStart = start
        draftMinutes = minutes
        draftInCalendar = false
        savingDraft = false
        draftProblem = nil
        sheet = .block
    }

    private func startEditing(_ block: PlanBlock) {
        editing = block
        draftTitle = block.title
        draftStart = block.start
        draftMinutes = block.minutes
        draftInCalendar = model.isInAppleCalendar(block, on: day)
        savingDraft = false
        draftProblem = nil
        sheet = .block
    }

    private var editorSheet: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(editing == nil ? "New block" : "Edit block")
                .font(Txt.listTitle)
            TextField("What is this time for?", text: $draftTitle)
                .textFieldStyle(.roundedBorder)
            // Build 152, at his word: "the time editing process is very crude". Two long
            // dropdowns became the system's own time field, a row of lengths, and one line
            // saying what that adds up to — so the answer is visible without opening anything.
            HStack(spacing: 10) {
                Text("Starts")
                    .foregroundStyle(.soft)
                DatePicker("", selection: startTime, displayedComponents: .hourAndMinute)
                    .labelsHidden()
                Button {
                    draftStart = max(firstHour * 60, draftStart - 15)
                } label: {
                    MarkImage("minus")
                }
                .accessibilityLabel("15 minutes earlier")
                .help("15 minutes earlier")
                Button {
                    draftStart = min((lastHour + 1) * 60 - 15, draftStart + 15)
                } label: {
                    MarkImage("plus")
                }
                .accessibilityLabel("15 minutes later")
                .help("15 minutes later")
                Spacer(minLength: 0)
            }
            .buttonStyle(.borderless)
            VStack(alignment: .leading, spacing: 6) {
                Text("For how long")
                    .foregroundStyle(.soft)
                WrappingHStack(spacing: 6, lineSpacing: 6) {
                    ForEach(lengthChoices, id: \.self) { minutes in
                        LengthChip(title: PlannerDayView.durationLabel(minutes),
                                   isOn: draftMinutes == minutes) { draftMinutes = minutes }
                    }
                }
                .lineLimit(1)
            }
            Text(draftSummary)
                .font(Txt.value.weight(.semibold))
                .foregroundStyle(Theme.planBlockTint.ink)
            Toggle("Also put this block in Apple Calendar", isOn: $draftInCalendar)
            Text(draftInCalendar
                 ? "An event is written to the calendar under Settings \u{203a} Apple Calendar \u{203a} Time blocks go to. Change the block here and the event follows it; remove the block, or take the tick off, and the event goes."
                 : "A block is only for you. It is a line in this day's note under Plan, it never becomes a task, and nothing outside PARAGON sees it.")
                .font(Txt.label)
                .foregroundStyle(.soft)
                .fixedSize(horizontal: false, vertical: true)
            if let draftProblem {
                Text(draftProblem)
                    .font(Txt.label)
                    .foregroundStyle(Theme.attention.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("planner.block.problem")
            }
            HStack {
                if let editing {
                    Button("Remove", role: .destructive) {
                        if model.removePlanBlock(editing, on: day) { sheet = nil } else { sayInSheet("Not removed. ") }
                    }
                }
                Spacer()
                Button("Cancel") { sheet = nil }
                    .keyboardShortcut(.cancelAction)
                    .quietSheetButton()
                Button("Save", action: saveDraft)
                    .buttonStyle(.filled(Theme.planBlockTint))
                    .keyboardShortcut(.defaultAction)
                    .disabled(draftTitle.trimmingCharacters(in: .whitespaces).isEmpty || savingDraft)
            }
        }
        .padding(18)
        .frame(minWidth: 360)
        // A swipe down is easily made by accident; with something changed only Cancel closes this.
        .interactiveDismissDisabled(draftChanged)
    }

    private var calendarBlocksSheet: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Blocks in Apple Calendar")
                    .font(Txt.listTitle)
                Spacer()
                Button("Done") { sheet = nil }
            }
            .padding(14)
            Divider()
            TimeBlocksView()
        }
        .frame(minWidth: 420, minHeight: 460)
    }

    /// The start time as a `Date` on this day, for the system's own time field. Written back as
    /// minutes since midnight, which is all a `PlanBlock` ever holds.
    private var startTime: Binding<Date> {
        Binding(get: { dateOnDay(minutes: draftStart) ?? Date() },
                set: { chosen in
                    let parts = WeekRef.calendar.dateComponents([.hour, .minute], from: chosen)
                    draftStart = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
                })
    }

    private func dateOnDay(minutes: Int) -> Date? {
        guard let midnight = day.date() else { return nil }
        return WeekRef.calendar.date(byAdding: .minute, value: minutes, to: midnight)
    }

    /// "09:30 \u2013 11:00 \u00b7 1 h 30 min". Built outside the ViewBuilder.
    private var draftSummary: String {
        "\(PlanBlock.clock(draftStart)) \u{2013} \(PlanBlock.clock(draftStart + draftMinutes)) \u{00b7} \(PlannerDayView.durationLabel(draftMinutes))"
    }

    static let durations = [15, 30, 45, 60, 90, 120, 180, 240]

    /// The lengths offered, plus the block's own if a drag left it on something in between —
    /// otherwise no chip would be lit and the row would look like it had lost the answer.
    private var lengthChoices: [Int] {
        var all = PlannerDayView.durations
        if !all.contains(draftMinutes) {
            all.append(draftMinutes)
            all.sort()
        }
        return all
    }

    static func durationLabel(_ minutes: Int) -> String {
        minutes < 60 ? "\(minutes) min"
            : (minutes % 60 == 0 ? "\(minutes / 60) h" : "\(minutes / 60) h \(minutes % 60) min")
    }

    private var draftChanged: Bool {
        guard let editing else { return !draftTitle.trimmingCharacters(in: .whitespaces).isEmpty }
        return draftTitle != editing.title || draftStart != editing.start || draftMinutes != editing.minutes
    }

    /// The app's own message would stand behind the sheet.
    private func sayInSheet(_ what: String) {
        draftProblem = what + (model.errorMessage ?? "Try again.")
        model.errorMessage = nil
    }

    private func saveDraft() {
        let title = draftTitle.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty, !savingDraft else { return }
        savingDraft = true
        draftProblem = nil
        let made = PlanBlock(start: draftStart, end: draftStart + draftMinutes, title: title,
                             index: editing?.index ?? 0)
        // The note and the event are settled in one call, in order: moving a block changes the
        // key the event is found by, so the two cannot be done side by side.
        let previous = editing
        let wanted = draftInCalendar
        let on = day
        // Build 425: closed only when the note has the block.
        Task {
            await model.savePlanBlock(made, on: on, replacing: previous, inAppleCalendar: wanted) { written in
                savingDraft = false
                if written { sheet = nil } else { sayInSheet("Not saved. ") }
            }
        }
    }
}

/// One hour of a lane as a drop target, or plainly itself.
///
/// A `ViewModifier` rather than an `if` in the middle of a modifier chain — the shape build 148
/// settled on, since a chain cannot be branched and an optional closure passed down through
/// `.map` is where this project has watched inference give up before (builds 152, 154).
private struct HourDrop: ViewModifier {
    let active: Bool
    let perform: (TaskRef) -> Void

    func body(content: Content) -> some View {
        if active {
            content
                .contentShape(Rectangle())
                .acceptsTaskDrop(perform)
        } else {
            content
        }
    }
}

// MARK: The cards

/// What a block or an event looks like. One view for both lanes, so they cannot drift apart.
///
/// **It is told its height and draws to fit it** (build 226). It used to draw the time and the
/// name on two lines whatever room it had, and nothing clipped it — so a 25- or 40-minute event
/// was taller than its own slot and printed its name over the next card. His screenshot showed
/// "Swim 40" written across "06:40 – 07:05".
private struct PlanCardFace: View {
    let title: String
    let time: String
    /// Only the start, for a card too short for two lines.
    let startTime: String
    /// The height the lane gives this card, which decides one line or two.
    let height: CGFloat
    let tint: Color
    let filled: Bool
    var alsoAnEvent: Bool = false

    /// Two caption lines and the padding come to about 38 points, so anything shorter gets
    /// one line: the start and the name, the way a calendar app draws a short event.
    private static let twoLineHeight: CGFloat = 40

    private var oneLine: Bool { height < Self.twoLineHeight }

    var body: some View {
        content
            .padding(.horizontal, 6)
            .padding(.vertical, oneLine ? 2 : 4)
            // Fill exactly the slot the lane hands over. The face used to size itself, which is
            // how its background grew past the slot on a short event.
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(tint.opacity(filled ? 0.18 : 0.12), in: RoundedRectangle(cornerRadius: 7))
            .overlay(
                RoundedRectangle(cornerRadius: 7)
                    .strokeBorder(tint.opacity(filled ? 0.5 : 0.28), lineWidth: 1)
            )
            // Whatever happens inside, nothing reaches the next card.
            .clipShape(RoundedRectangle(cornerRadius: 7))
    }

    /// Views only, so the `@ViewBuilder` rule holds (build 58).
    @ViewBuilder private var content: some View {
        if oneLine {
            HStack(spacing: 4) {
                Text(startTime)
                    .font(Txt.listSecond.monospacedDigit())
                    .foregroundStyle(tint.capsuleWords.opacity(0.85))
                    .fixedSize()
                if alsoAnEvent {
                    calendarMark
                }
                Text(title)
                    .font(Txt.label.weight(filled ? .semibold : .regular))
                    .foregroundStyle(tint.capsuleWords)
                    .lineLimit(1)
            }
        } else {
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 3) {
                    Text(time)
                        .font(Txt.listSecond.monospacedDigit())
                        .foregroundStyle(tint.capsuleWords.opacity(0.85))
                    if alsoAnEvent {
                        calendarMark
                    }
                    Spacer(minLength: 0)
                }
                Text(title)
                    .font(Txt.label.weight(filled ? .semibold : .regular))
                    .foregroundStyle(tint.capsuleWords)
                    .lineLimit(3)
                Spacer(minLength: 0)
            }
        }
    }

    private var calendarMark: some View {
        MarkImage("calendar", text: .footnote)
            .foregroundStyle(SidebarSection.calendar.tint)
    }
}

/// A task that has a time of day, drawn at its hour on **Plan** (build 277).
///
/// **It is a fixed point in the day, not one of his blocks, and it must not look like one.**
/// Orange means a plan block (build 152: a colour is a claim), and a plan block can be moved and
/// resized; a task with a time cannot. So this card is neutral ink with a thin solid border and
/// a faint tint, and it has the task's own circle — the sign everywhere in this app for a
/// task — with its time. **One gesture only: a press**, which opens the task's note.
///
/// It is told its height and draws to fit it, as `PlanCardFace` does: one line under 40 points
/// (the time and the name), two above, clipped to its rounded box so a short card never prints
/// over the next one (build 226). The circle is a picture; ticking a task is done in the Actions
/// list, where `TaskRow` has the real control.
private struct PlanTaskCard: View {
    let title: String
    /// "14:00 – 14:30", for a card with room for two lines.
    let time: String
    /// Only the start, for a card too short for two lines.
    let startTime: String
    let noteTitle: String
    let height: CGFloat
    let open: () -> Void

    private var oneLine: Bool { height < 40 }

    var body: some View {
        Button(action: open) {
            face
        }
        .buttonStyle(.plain)
        .help("Open \(noteTitle)")
        .accessibilityLabel("\(title), at \(startTime)")
        // Named for the screen tests. Accessibility only.
        .accessibilityIdentifier("plan.task.\(title)")
    }

    private var face: some View {
        content
            .padding(.horizontal, 6)
            .padding(.vertical, oneLine ? 2 : 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 7))
            .overlay(
                RoundedRectangle(cornerRadius: 7)
                    .strokeBorder(Color.primary.opacity(0.5), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 7))
            .contentShape(RoundedRectangle(cornerRadius: 7))
    }

    /// Views only, so the `@ViewBuilder` rule holds (build 58).
    @ViewBuilder private var content: some View {
        if oneLine {
            HStack(spacing: 4) {
                MarkImage("circle", text: .footnote)
                    .foregroundStyle(.soft)
                Text(startTime)
                    .font(Txt.listSecond.monospacedDigit())
                    .foregroundStyle(.soft)
                    .fixedSize()
                Text(title)
                    .font(Txt.label)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }
        } else {
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 3) {
                    MarkImage("circle", text: .footnote)
                        .foregroundStyle(.soft)
                    Text(time)
                        .font(Txt.listSecond.monospacedDigit())
                        .foregroundStyle(.soft)
                    Spacer(minLength: 0)
                }
                Text(title)
                    .font(Txt.label)
                    .foregroundStyle(.primary)
                    .lineLimit(3)
                Spacer(minLength: 0)
            }
        }
    }
}

/// One of his own blocks, which can be picked up and moved.
///
/// **Its own view because a live drag needs `@GestureState`** — the shape `MapNodeBox` has had
/// since build 83.
///
/// **One gesture on the card, not two** (build 85): a single `DragGesture(minimumDistance: 0)`
/// that decides in `onEnded` — no movement is a tap, which opens the sheet. The grip at the
/// foot is a *different* view, so its own drag never argues with the card's; it takes the press
/// with `highPriorityGesture` because it sits on top of the card.
///
/// **Dragging is macOS only, deliberately.** On the phone the lane is inside the page's scroll
/// view and a vertical drag belongs to that scroll. Taking it would be builds 71 to 74 in a new
/// place, and CI cannot catch it. The phone edits a block in the sheet, which is what build 152
/// rebuilt.
private struct PlanBlockCard: View {
    let block: PlanBlock
    let inCalendar: Bool
    let x: CGFloat
    let width: CGFloat
    let hourHeight: CGFloat
    let firstHour: Int
    let lastHour: Int
    let edit: () -> Void
    /// New start and new length, both in minutes.
    let change: (Int, Int) -> Void
    let remove: () -> Void
    let setInCalendar: (Bool) -> Void
    /// Set only when the block really has a copy in Apple Calendar.
    let openEvent: (() -> Void)?
    /// **Focus on this**: start the clock on the block (build 256). Nil where no timer bar is
    /// drawn — the Mac's separate Plan the day window.
    let focus: (() -> Void)?

    @GestureState private var shift: CGFloat = 0
    @GestureState private var stretch: CGFloat = 0

    #if os(macOS)
    private let canDrag = true
    #else
    private let canDrag = false
    #endif

    var body: some View {
        face
            .frame(width: width, height: height)
            .offset(x: x, y: top)
            .contextMenu { menu }
    }

    @ViewBuilder
    private var face: some View {
        let card = PlanCardFace(title: block.title, time: liveTime,
                                startTime: PlanBlock.clock(liveStart), height: height,
                                tint: Theme.planBlockTint, filled: true, alsoAnEvent: inCalendar)
        if canDrag {
            card
                .gesture(carry)
                .overlay(alignment: .bottom) { grip }
                .shadow(color: .black.opacity(moving ? 0.18 : 0), radius: moving ? 4 : 0, y: moving ? 2 : 0)
        } else {
            Button(action: edit) { card }
                .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private var menu: some View {
        if let focus {
            Button(action: focus) {
                MarkLabel("Start the clock", "timer")
            }
            Divider()
        }
        Button("Edit\u{2026}", action: edit)
        // A tick, not "Add to Apple Calendar": a control says which state you are in, never the
        // state you would get (build 142).
        Toggle("In Apple Calendar", isOn: Binding(get: { inCalendar }, set: setInCalendar))
        if let openEvent {
            Button("Open in Calendar", action: openEvent)
        }
        Divider()
        Button("Remove", role: .destructive, action: remove)
    }

    /// Picking the whole block up. No movement at all is a tap, and a tap opens the sheet.
    private var carry: some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($shift) { value, state, _ in state = value.translation.height }
            .onEnded { value in
                if abs(value.translation.height) < 4 {
                    edit()
                } else {
                    change(start(movedBy: value.translation.height), block.minutes)
                }
            }
    }

    /// The grip along the foot of the card: drag it to make the block longer or shorter.
    private var grip: some View {
        Capsule()
            .fill(Theme.planBlockTint.opacity(stretching ? 0.9 : 0.45))
            .frame(width: 26, height: 3)
            .padding(.bottom, 2)
            .frame(maxWidth: .infinity, minHeight: 10)
            .contentShape(Rectangle())
            .highPriorityGesture(
                DragGesture(minimumDistance: 2)
                    .updating($stretch) { value, state, _ in state = value.translation.height }
                    .onEnded { value in
                        change(block.start, length(changedBy: value.translation.height))
                    }
            )
    }

    // MARK: What it looks like right now

    private var moving: Bool { shift != 0 }
    private var stretching: Bool { stretch != 0 }

    private var liveStart: Int { moving ? start(movedBy: shift) : block.start }
    private var liveMinutes: Int { stretching ? length(changedBy: stretch) : block.minutes }
    private var liveTime: String {
        "\(PlanBlock.clock(liveStart)) \u{2013} \(PlanBlock.clock(liveStart + liveMinutes))"
    }

    private var top: CGFloat { CGFloat(liveStart - firstHour * 60) / 60 * hourHeight }
    private var height: CGFloat { max(22, CGFloat(liveMinutes) / 60 * hourHeight) }

    /// Where the block would start after a drag of this many points, snapped to five minutes
    /// and kept inside the hours the lane draws.
    private func start(movedBy points: CGFloat) -> Int {
        let wanted = snapped(block.start + minutes(in: points))
        return max(firstHour * 60, min(wanted, (lastHour + 1) * 60 - block.minutes))
    }

    /// How long the block would be after the grip is dragged this far. Never under a quarter of
    /// an hour, and never past the foot of the lane.
    private func length(changedBy points: CGFloat) -> Int {
        let wanted = snapped(block.minutes + minutes(in: points))
        return max(15, min(wanted, (lastHour + 1) * 60 - block.start))
    }

    private func minutes(in points: CGFloat) -> Int {
        Int((points / hourHeight * 60).rounded())
    }

    private func snapped(_ minutes: Int) -> Int {
        Int((Double(minutes) / 5).rounded()) * 5
    }
}

/// One of the lengths offered in the block sheet. A filled capsule when it is the one chosen,
/// a dashed outline when it is not — the same two states `StateToggle` uses everywhere else
/// (build 142): the control shows which one you are on, never which one you would get.
private struct LengthChip: View {
    let title: String
    let isOn: Bool
    let choose: () -> Void

    var body: some View {
        Button(action: choose) {
            Text(title)
                .font(Txt.label.weight(isOn ? .semibold : .regular))
                .foregroundStyle(isOn ? Theme.planBlockTint.capsuleWords : Theme.soft)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Theme.planBlockTint.opacity(isOn ? 0.2 : 0), in: Capsule())
                .overlay(
                    Capsule().strokeBorder(isOn ? Theme.planBlockTint.opacity(0.7) : Color.secondary.opacity(0.4),
                                           style: StrokeStyle(lineWidth: 1, dash: isOn ? [] : [3, 3]))
                )
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// What the planner's one sheet is showing.
private enum PlannerSheet: String, Identifiable {
    case block
    case calendarBlocks
    var id: String { rawValue }
}

/// A stretch of the day waiting to be placed. A struct, not a tuple: a `ForEach` id is a key
/// path, and a key path cannot address a tuple member (build 61).
private struct PlannerSpan {
    let id: String
    let start: Int
    let end: Int
    let title: String
    /// Set for a plan block, nil for a calendar event. Only a block can be pressed.
    let block: PlanBlock?
    /// The times the card's words say, when they differ from where it is drawn: an event that
    /// began before the first hour drawn keeps its own start in the words (build 276).
    var wordsStart: Int? = nil
    var wordsEnd: Int? = nil
    /// Set for a task with a time of day (build 277). It is pressed to open its note and is
    /// neither moved nor resized.
    var task: TaskRef? = nil
}

private struct PlannerPlacement: Identifiable {
    let span: PlannerSpan
    let top: CGFloat
    let height: CGFloat
    /// Which of the side-by-side slots this one takes, and how many there are.
    let lane: Int
    let lanes: Int

    var id: String { span.id }
    var title: String { span.title }
    var block: PlanBlock? { span.block }
    var task: TaskRef? { span.task }
    var time: String {
        let from = span.wordsStart ?? span.start
        let to = span.wordsEnd ?? span.end
        return "\(PlanBlock.clock(from)) \u{2013} \(PlanBlock.clock(to))"
    }
    var startTime: String { PlanBlock.clock(span.wordsStart ?? span.start) }
}

// MARK: The actions

/// The middle column: what could go into the day.
///
/// Real `TaskRow`s, so a tick here ticks the task in its own note, the task menu is the same one
/// as everywhere else, and a name can be changed on the spot. `TaskRow` is draggable, which is
/// safe because this list has no selection of its own (builds 71 to 74 were about
/// `List(selection:)`).
struct PlannerActionsView: View {
    @EnvironmentObject private var model: AppModel
    var scrolls: Bool = true

    private var day: DateOnly { model.plannerDay }
    private var actions: [TaskRef] { model.actionsForPlanning(on: day) }

    var body: some View {
        Group {
            if scrolls {
                ScrollView { rows }
            } else {
                rows
            }
        }
        // The window's name has to be the sidebar row you pressed. It said "Actions" while
        // Time Blocks was selected (build 155, his report). The heading inside the column still
        // says Actions, because that is what the column is.
        .navigationTitle("Plan")
    }

    @ViewBuilder
    private var rows: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            SectionLabel(title: "Actions", count: actions.isEmpty ? nil : actions.count,
                         tint: SidebarSection.allActions.tint)
                .padding(.horizontal, 10)
                .padding(.bottom, 2)
                .frame(height: 26, alignment: .bottom)
            Text("Due today or earlier, then your next actions.")
                .font(Txt.listSecond)
                .foregroundStyle(.soft)
                .padding(.horizontal, 10)
                .padding(.bottom, 6)
            Divider()
            if actions.isEmpty {
                Text("Nothing due today and no next actions. Give a task a date, or mark one as the next action.")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(12)
            }
            ForEach(actions) { ref in
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .top, spacing: 6) {
                        TaskRow(ref: ref, showNote: true, place: .plan) { model.toggle(ref) }
                        Button {
                            let start = nextFreeStart()
                            model.addPlanBlock(PlanBlock(start: start,
                                                         end: start + 60,
                                                         title: planBlockTitle(from: ref.task)),
                                               on: day)
                        } label: {
                            MarkImage("plus.circle")
                                .foregroundStyle(Theme.planBlockTint)
                        }
                        .buttonStyle(.plain)
                        .help("Add an hour's block for this")
                    }
                    servesLine(for: ref)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                Divider()
            }
        }
    }

    /// What the task is in aid of: the goal its note serves, or the area it sits in. This is the
    /// chain the app is built on — task, project, goal — and a list of actions without sight of
    /// it is just a list.
    @ViewBuilder
    private func servesLine(for ref: TaskRef) -> some View {
        if let serves = serves(ref) {
            MarkLabel(serves.title, serves.symbol, text: .footnote)
                .font(Txt.listSecond)
                .foregroundStyle(serves.tint.ink)
                .lineLimit(1)
                .padding(.leading, 22)
        }
    }

    private struct Serves {
        let title: String
        /// Star for an aspiration, target for a dated goal, the four squares for an area
        /// (build 168). It is worked out where the note is resolved, so this row never has to
        /// guess which kind of goal it is naming.
        let symbol: String
        /// Its colour, resolved with the symbol in the same breath: the deeper gold for an
        /// aspiration since build 189, the family gold for a goal with a date, pink for an area.
        let tint: Color
    }

    private func serves(_ ref: TaskRef) -> Serves? {
        guard let note = model.note(at: ref.notePath) else { return nil }
        if let goal = note.goal {
            return Serves(title: model.index.goal(matching: goal)?.displayTitle ?? goal,
                          symbol: ChainSymbol.forGoal(named: goal, in: model.index),
                          tint: ChainTint.forGoal(named: goal, in: model.index))
        }
        if let area = note.area {
            return Serves(title: model.index.area(named: area)?.displayTitle ?? area,
                          symbol: ChainSymbol.area, tint: ParaKind.area.tint)
        }
        return nil
    }

    private func nextFreeStart() -> Int {
        guard let last = model.planBlocks(for: day).map(\.end).max() else { return 9 * 60 }
        return min(last, 23 * 60)
    }
}
