import SwiftUI
import ParagonCore

/// Everything due today or overdue, plus undated tasks marked `!!` or `!!!`.
struct TodayView: View {
    /// Build 330: from this many overdue tasks on, the heading gets its kind line.
    static let manyOverdue = 10
    @EnvironmentObject private var model: AppModel
    // Open by default, and its own key per platform, so folding it on the phone cannot
    // fold it on the Mac (build 161's pair). Build 121 still holds: the fold is one press
    // away and the count stays in the heading, so the day's events can never go missing
    // without saying so.
    @AppStorage("todayCalendarFolded") private var deskCalendarFolded = false
    @AppStorage("todayCalendarFoldedPhone") private var phoneCalendarFolded = false
    /// Build 291: Next actions (since build 424: Projects), Overdue and Due today fold like
    /// Calendar, remembered by name.
    @AppStorage("todayFoldedSections") private var foldedSections = ""
    /// Build 424: **Show all N** under the five projects that need him most. Not remembered:
    /// Today opens with the five again.
    @State private var showingAllProjects = false
    /// Build 312: how often picking was started, up to one past `HintRule.timesShown`. The
    /// explanation shows by itself the first three times, then waits behind the info button.
    /// The key is the old Start the day page's, so nobody sees the paragraph three times again.
    @AppStorage("startDayHintOpens") private var hintOpens = 0
    @AppStorage(TaskTimeSetting.key) private var useTaskTimes = true
    /// Build 393 (pick 7): a press on the band's "due today" or "overdue" asks the list to scroll
    /// to that section. A count, so a second press on the same part scrolls again.
    @State private var jumpRequest = JumpRequest(section: "", count: 0)
    /// Build 393 (pick 23): how often each swipe was used on this device.
    @AppStorage(SwipeUses.doneKey) private var swipeDoneUses = 0
    @AppStorage(SwipeUses.tomorrowKey) private var swipeTomorrowUses = 0

    /// The row the swipe line goes under: the first task row of the list as it is drawn. iPhone
    /// and iPad only, and never while picking (swipes are off then).
    private func swipeHintTarget(picking: Bool, sections: [(String, [TaskRef])]) -> String? {
        #if os(iOS)
        guard SwipeHintRule.shows(doneUses: swipeDoneUses, tomorrowUses: swipeTomorrowUses, picking: picking) else { return nil }
        for (name, refs) in sections where sectionOpen(name).wrappedValue {
            if let first = refs.first { return first.id }
        }
        return nil
        #else
        return nil
        #endif
    }

    private struct JumpRequest: Equatable {
        let section: String
        let count: Int
    }

    /// Opens the section if it is folded, then asks the list to scroll to it.
    private func jump(to section: String) {
        sectionOpen(section).wrappedValue = true
        jumpRequest = JumpRequest(section: section, count: jumpRequest.count + 1)
    }

    /// The band's counts as two buttons ("5 due today · 3 overdue"): each part scrolls the list
    /// to its section. A part with nothing in it is left out, and nothing is said while picking
    /// (the list is a different list then).
    @ViewBuilder
    private func bandJumps(due: Int, overdue: Int, picking: Bool) -> some View {
        if !picking, due > 0 || overdue > 0 {
            HStack(spacing: 4) {
                if due > 0 {
                    bandJump("\(due) due today", section: "Due today", identifier: "today.band.due")
                }
                if due > 0, overdue > 0 {
                    Text("\u{00B7}").font(Txt.label).foregroundStyle(.white.opacity(0.7))
                }
                if overdue > 0 {
                    bandJump("\(overdue) overdue", section: "Overdue", identifier: "today.band.overdue")
                }
            }
            .padding(.top, 2)
        }
    }

    private func bandJump(_ words: String, section: String, identifier: String) -> some View {
        Button { jump(to: section) } label: {
            Text(words)
                .font(Txt.label)
                .foregroundStyle(.white)
                .underline(true, color: .white.opacity(0.45))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help("Goes to \(section) in the list below.")
        .accessibilityIdentifier(identifier)
    }

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var isPhone: Bool { sizeClass == .compact }
    #else
    /// A plain stub, so the body never carries an `#if` in the middle of a modifier chain
    /// (build 148's lesson, and build 160's about this pair).
    private var isPhone: Bool { false }
    #endif

    /// Open unless its name is in `foldedSections` (names joined by "|").
    private func sectionOpen(_ name: String) -> Binding<Bool> {
        Binding(get: { !foldedSections.split(separator: "|").contains(Substring(name)) },
                set: { open in
                    var names = Set(foldedSections.split(separator: "|").map(String.init))
                    if open { names.remove(name) } else { names.insert(name) }
                    foldedSections = names.sorted().joined(separator: "|")
                })
    }

    private func foldHeader(_ title: String, count: Int? = nil, tint: Color) -> some View {
        FoldButton(isOpen: sectionOpen(title), accessibilityName: title) {
            SectionLabel(title: title, count: count, tint: tint)
        }
        .textCase(nil)
        .id("today.section.\(title)")
    }

    private var calendarFolded: Binding<Bool> {
        isPhone ? $phoneCalendarFolded : $deskCalendarFolded
    }

    var body: some View {
        let index = model.index
        let today = DateOnly.today()
        // Build 424: one row per running project, the ones that need him first (`TodayProjects`,
        // Core), read from the Projects list the model already keeps.
        let projects = TodayProjects.ordered(ProjectOverview.lines(of: model.projectGroups, includeEnded: false))
        // **Build 335: Start turns this list into the picking list.** Nothing below moves; the
        // rows get a Pick in front, and what was marked First last evening comes first, once.
        let picking = model.isPickingToday
        // While picking EVERY project shows (no "Show the first 5"): a pick must never drop out
        // of sight, and a task marked First may belong to project 6 or later.
        let shownProjects = picking ? projects : TodayProjects.shown(projects, showingAll: showingAllProjects)
        // The task lists are complete, as before build 424: every task whose day has come
        // stands under Overdue or Due today, whatever project it belongs to (`TodayTasks`). A
        // project's row is the project's summary and may name a task that a list holds.
        let all = TodayTasks(index: index, today: today)
        let allOverdue = all.overdue
        let allDueToday = all.dueToday
        let allImportant = all.important
        let allFromTodayNote = all.fromTodayNote
        // Picked in a project's row: only a next task that no list holds, of ANY project.
        let allProjectNext = all.nextTasksOnlyInRows(of: projects)
        let listedUnder = all.sectionByID
        let picks = PickingLists(picking: picking,
                                 marks: model.firstPicks,
                                 today: today,
                                 fromTodayNote: allFromTodayNote,
                                 projectNext: allProjectNext,
                                 overdue: allOverdue,
                                 dueToday: allDueToday,
                                 important: allImportant)
        let fromTodayNote = picks.fromTodayNote
        let overdue = picks.overdue
        let dueToday = picks.dueToday
        let important = picks.important
        let plannedAt = picking ? plannedStarts(on: today) : [:]
        // The swipe line goes under a plain task row; a project's row is not one.
        let hintID = swipeHintTarget(picking: picking, sections: [
            ("From today's note", fromTodayNote), ("Overdue", overdue),
            ("Due today", dueToday), ("Important, no date", important)])

        // **The date is one short grey line, outside the List (builds 219 and 220).** 219
        // deleted the row it used to live in, because a full-width list row for a date and a
        // count repeated what the screen already said. He then asked for the date itself
        // back, and picked this shape. **It has to sit outside the `List` to be small at
        // all**: inside one it would be a row again, and a row has a minimum height whatever
        // is written in it — build 213's whole lesson. The count did not come back: the
        // **Due today** section names those tasks a few lines further down.
        VStack(alignment: .leading, spacing: 0) {
            // **On the phone, notes still coming from iCloud are named here** (build 261). Since
            // 261 the app no longer waits for them at launch, so for a moment after a start the
            // lists below can be short; the Mac says so at the foot of its sidebar, and the phone
            // has no sidebar. A read failure must never look like an absence (build 100).
            if isPhone, let warning = model.vaultWarning {
                VaultWarningBar(text: warning) { model.fetchMissingNotes() }
                    .padding(.bottom, Theme.tight)
            }
            // Build 300: the phone's sync line (284–299) is gone — the sync button at the top
            // right carries it now as a clock ring (PhoneSyncButton).
            // **Close the day sits beside the date, not in the window's toolbar.** A control
            // that governs a column belongs in that column next to its own name (build 167),
            // and the date row build 220 put here is that name. It costs no new furniture: the
            // right half of that row was empty.
            // **Build 282, the band**: the same row, now on Today's purple with the title in
            // white above the date and the day's one number under it. The two buttons keep
            // their place at the row's right end. The phone's title stays in its bar.
            VStack(alignment: .leading, spacing: 2) {
            // **Review round 3: the Mac's date was cut to "Thursday, 12 No…".** The three buttons
            // never give way (they are symbols at a fixed size), so in a narrow column the date
            // was what lost. On the Mac the date now has a line of its own under the title and
            // the buttons, the whole width of the band; the phone keeps its one row, where
            // "Thursday 2026-11-12" beside three symbols always fits.
            HStack(alignment: .center, spacing: 8) {
                Group {
                    if isPhone {
                        bandDate
                    } else {
                        Text("Today").font(Txt.pageTitle).foregroundStyle(.white)
                    }
                }
                .lineLimit(1)
                .layoutPriority(1)
                Spacer(minLength: 8)
                // **Start the day and Close the day are a pair** (build 233), so they sit side by
                // side. Symbols only, on every screen (build 247): he asked for the words to go.
                // Their names stay as the spoken title and the Mac's tooltip (build 159).
                dayButtons
            }
            if !isPhone {
                bandDate
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            // Build 393 (pick 7): the day's two counts, each one a way down the list.
            bandJumps(due: allDueToday.count, overdue: allOverdue.count, picking: picking)
            // Build 291 put today's note on a second row as a worded white button; build 304
            // (his ask, a screenshot) made it a small round button beside Start and Close the
            // day, so the band is one row and shorter.
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("today.band")
            .band(SidebarSection.today.tint, vertical: isPhone ? 6 : 8)
            .padding(.bottom, picking ? 0 : Theme.tight)
            // Build 335: the dark strip sits right under the band while picking.
            if picking {
                PickingStrip()
                    .padding(.bottom, Theme.tight)
            }
            // **Now and Then, the day's plan in two short lines** (build 266), outside the
            // `List` for the same reason the date is (build 220). Nothing at all on a day with
            // no plan, or once the last block is over, so Today is then as short as before.
            NowAndNextLines()
            // **Training, one line** (build 369): what AMS Triathlon Training says for today, read only.
            // Nothing at all when there is no note for today. A press opens it in Triathlon.
            if !picking, let training = model.trainingLine {
                TrainingLine(line: training)
                    .padding(.horizontal, Theme.gutter + 6)
                    .padding(.bottom, Theme.tight)
            }
            // **The goal for this week, one line under the date** (build 251), outside the
            // `List` for the same reason the date is (build 220). Nothing at all when no goal is
            // written: an empty line asking for one every morning would be a nag, and the week
            // screen is where it is written. **Start the day** draws the same line (build 265),
            // so it is one shared view, `WeekGoalLine`.
            // Build 335: while picking the morning card carries it, so it is not said twice.
            if !picking, let weekGoal = model.weekGoal(for: .current()) {
                WeekGoalLine(goal: weekGoal, identifier: "today.weekGoal")
                    .padding(.horizontal, Theme.gutter + 6)
                    .padding(.bottom, Theme.tight)
            }
            // **The weekly review is late, one line** (round 8, build 315): only when a review
            // was recorded and it is more than seven days old (`WeeklyReviewDone.isLate`, Core).
            // A press opens the review. Outside the `List` like the lines above it.
            if let last = model.lastWeeklyReview, WeeklyReviewDone.isLate(last: last, today: today) {
                Button { model.openSection(.review) } label: {
                    MarkLabel(WeeklyReviewDone.lateLine(last: last, today: today),
                              SidebarSection.review.markName, text: .footnote)
                        .font(Txt.label)
                        .foregroundStyle(SidebarSection.review.tint.ink)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("today.reviewLate")
                .padding(.horizontal, Theme.gutter + 6)
                .padding(.bottom, Theme.tight)
            } else if model.showsNoWeeklyReviewYet {
                // Build 316: a week of use and no review ever recorded. Same line, same press.
                Button { model.openSection(.review) } label: {
                    MarkLabel(WeeklyReviewDone.noneYetLine, SidebarSection.review.markName, text: .footnote)
                        .font(Txt.label)
                        .foregroundStyle(SidebarSection.review.tint.ink)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("today.reviewNoneYet")
                .padding(.horizontal, Theme.gutter + 6)
                .padding(.bottom, Theme.tight)
            }
            ScrollViewReader { proxy in
            List(selection: model.noteSelection) {
                if picking {
                    pickingTop(on: today, marked: picks.marked, plannedAt: plannedAt,
                               somethingToPick: !picks.all.isEmpty)
                }
                Group {
                if model.showsCalendarEvents {
                    Section {
                        // **The message is never folded away.** With Calendar access off, the
                        // body is the only thing that says why there are no events, and hiding a
                        // reason behind a chevron is build 100's fault in a new place.
                        if !calendarFolded.wrappedValue || model.calendarAccessGranted == false {
                            CalendarEventRows(date: today, compact: true)
                        }
                    } header: {
                        FoldButton(isOpen: calendarOpen, accessibilityName: "Calendar") {
                            SectionLabel(title: "Calendar",
                                         count: model.events(on: today).count,
                                         markName: SidebarSection.calendar.markName,
                                         tint: SidebarSection.calendar.tint)
                        }
                    }
                }
                // Build 291: the heading with its Open button moved into the band; the tasks
                // written in today's note keep a section, only when there are some.
                if !fromTodayNote.isEmpty {
                    Section {
                        if sectionOpen("From today's note").wrappedValue { rows(fromTodayNote, picking: picking, plannedAt: plannedAt, hintAfter: hintID) }
                    } header: {
                        foldHeader("From today's note", tint: SidebarSection.today.tint)
                    }
                }
                // **Build 424: Projects, where Next actions stood.** One row per running
                // project; nothing at all with no running project (no empty row).
                if !projects.isEmpty {
                    Section {
                        if sectionOpen(TodayProjects.title).wrappedValue {
                            TodayProjectRows(all: projects, shown: shownProjects,
                                             showingAll: $showingAllProjects,
                                             picking: picking, isPhone: isPhone,
                                             plannedAt: plannedAt,
                                             markedAbove: Set(picks.marked.map(StartDay.key)),
                                             listedUnder: listedUnder)
                        }
                    } header: {
                        foldHeader(TodayProjects.title, count: projects.count, tint: ParaKind.project.tint)
                            .accessibilityIdentifier("today.projects")
                    }
                }
                if !overdue.isEmpty {
                    Section {
                        if sectionOpen("Overdue").wrappedValue {
                            // Build 330 (the advisors' round): a long list from earlier days
                            // gets one kind line and the way out, not only a number.
                            if overdue.count >= TodayView.manyOverdue {
                                Text("It happens. The two buttons beside the heading move them all to today or to tomorrow.")
                                    .font(Txt.label)
                                    .foregroundStyle(.soft)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .accessibilityIdentifier("today.overdue.kind")
                            }
                            rows(overdue, picking: picking, plannedAt: plannedAt, hintAfter: hintID)
                        }
                    } header: {
                        // A `WrappingHStack`, never a plain one: a heading and two buttons in a
                        // narrow middle column would squeeze until the words broke mid-word
                        // (build 138). The buttons govern this section, so they belong in its
                        // own header rather than the window's toolbar (build 167), and
                        // `.textCase(nil)` keeps a `List` from shouting them (build 214).
                        WrappingHStack(spacing: 8, lineSpacing: 6) {
                            FoldButton(isOpen: sectionOpen("Overdue"), accessibilityName: "Overdue") {
                                // Build 424: the one late colour (`Theme.late`); it was the
                                // evening's lilac here.
                                SectionLabel(title: "Overdue", count: overdue.count, tint: Theme.late)
                            }
                            // **The Inbox's own two symbols, not new ones.** `InboxQuadrant`
                            // has drawn `sun.max` for today and `sunrise` for tomorrow since
                            // build 215, with the words beside them, so these are already
                            // learnt — and two screens that set a date must not use different
                            // pictures for it (build 168). The words live on as the spoken
                            // label and the Mac's tooltip (build 159).
                            // **Both offer an Undo** (build 277): the press gives every task the
                            // same date, and each had its own, which nobody could put back by
                            // hand. The identifiers are for the screen test.
                            HeaderActionButton(spokenTitle: "Move every overdue task to today",
                                               markName: "sun.max",
                                               tint: ParaKind.daily.tint,
                                               identifier: "today.overdue.today") {
                                model.moveTasks(allOverdue, to: today, offersUndo: true)
                            }
                            HeaderActionButton(spokenTitle: "Move every overdue task to tomorrow",
                                               markName: "sunrise",
                                               tint: ParaKind.daily.tint,
                                               identifier: "today.overdue.tomorrow") {
                                model.moveTasks(allOverdue, to: today.adding(days: 1), offersUndo: true)
                            }
                        }
                        .textCase(nil)
                        .id("today.section.Overdue")
                    }
                }
                Section {
                    if !sectionOpen("Due today").wrappedValue {
                        EmptyView()
                    } else if dueToday.isEmpty {
                        // Build 291: a few calm words, no instructions.
                        Text("Nothing due today")
                            .font(Txt.label)
                            .foregroundStyle(.soft)
                    } else {
                        rows(dueToday, picking: picking, plannedAt: plannedAt, hintAfter: hintID)
                    }
                } header: {
                    foldHeader("Due today", count: dueToday.count, tint: SidebarSection.today.tint)
                }
                if !important.isEmpty {
                    Section {
                        if sectionOpen("Important, no date").wrappedValue { rows(important, picking: picking, plannedAt: plannedAt, hintAfter: hintID) }
                    } header: {
                        foldHeader("Important, no date", count: important.count, tint: SidebarSection.today.tint)
                    }
                }
                // Round 350 (pick 43): one older Resource, once a day.
                if !picking {
                    OldNoteSection(day: today)
                }
                }
                // Review round 4: on the iPhone each row is a card in the part's colour.
                .phoneCard(SidebarSection.today.tint)
            }
            // Build 335: the field **Add an action for today** is a row of this list while picking;
            // dragging the list down puts the keyboard away, as on the old page (build 265).
            .scrollDismissesKeyboard(.interactively)
            // Build 318: the fold is remembered in the settings, which do not carry a movement by themselves.
            .animation(Motion.fold, value: foldedSections)
            .animation(Motion.fold, value: calendarFolded.wrappedValue)
            .animation(Motion.fold, value: showingAllProjects)
            .onChange(of: jumpRequest) { _, request in
                guard request.count > 0 else { return }
                // A turn later, so a section that was folded has opened first.
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(80))
                    withAnimation(Motion.fold) { proxy.scrollTo("today.section.\(request.section)", anchor: .top) }
                }
            }
            }
            // Build 335: the foot while something is picked — does it fit, and the plan button.
            if picking {
                PickingFoot(day: today,
                            refs: TodayPicking.chosen(model.todayPicks, in: picks.all, key: StartDay.key))
            }
        }
        // Today's events are what the blocks are fitted around, so they are read fresh when
        // picking starts rather than trusted from earlier (build 238).
        .task(id: EventsKey(day: today, picking: picking)) { await model.loadEvents(for: today) }
        .onAppear { model.refreshTraining() }
        .onChange(of: picking) { _, on in
            if on { hintOpens = HintRule.counting(hintOpens) }
        }
        .escapeLeavesPicking(model)
    }

    /// When the day's events are read again: a new day, or picking started.
    private struct EventsKey: Hashable {
        let day: DateOnly
        let picking: Bool
    }

    /// The titles already in today's plan, so an action that is already there says so instead
    /// of offering to go in a second time.
    private func plannedStarts(on day: DateOnly) -> [String: Int] {
        var result: [String: Int] = [:]
        for block in model.planBlocks(for: day) where result[block.title] == nil {
            result[block.title] = block.start
        }
        return result
    }

    /// **The top of the list while picking** (build 335): the morning card, the field for a new
    /// action, the explanation, and what was marked **First** last evening. Rows of the list, so
    /// they scroll with it and a small iPhone keeps room for the tasks.
    @ViewBuilder
    private func pickingTop(on today: DateOnly, marked: [TaskRef], plannedAt: [String: Int],
                            somethingToPick: Bool) -> some View {
        Section {
            if MorningCard.hasSomething(model, on: today) {
                MorningCard(day: today)
                    .listRowSeparator(.hidden)
                    .phoneCard(Theme.morningTint)
            }
            PickingAddField(day: today)
                .listRowSeparator(.hidden)
                .phoneCard(SidebarSection.today.tint)
            if somethingToPick {
                HintParagraph(text: StartDay.instructions(usesTaskTimes: useTaskTimes),
                              opens: hintOpens, tint: Theme.morningTint, identifier: "startDay.how",
                              place: .picking)
                    .listRowSeparator(.hidden)
                    .phoneCard(SidebarSection.today.tint)
            }
        }
        if !marked.isEmpty {
            Section {
                rows(marked, picking: true, plannedAt: plannedAt)
            } header: {
                SectionLabel(title: "Marked first last evening", count: marked.count,
                             tint: Theme.morningTint)
                    .textCase(nil)
            }
            .phoneCard(SidebarSection.today.tint)
        }
    }

    /// `FoldButton` asks whether the box is **open**; the stored value says whether it is
    /// folded, so the two are the same question read the other way round.
    private var calendarOpen: Binding<Bool> {
        Binding(get: { !calendarFolded.wrappedValue },
                set: { calendarFolded.wrappedValue = !$0 })
    }

    /// A plain `if` over two whole `ForEach`es, so a row keeps its identity while picking
    /// goes on and off around it.
    @ViewBuilder
    private func rows(_ refs: [TaskRef], picking: Bool = false, plannedAt: [String: Int] = [:],
                      hintAfter: String? = nil) -> some View {
        if picking {
            ForEach(refs) { ref in
                PickingRow(ref: ref, large: isPhone,
                           plannedAt: plannedAt[planBlockTitle(from: ref.task)])
                    .tag(ref.notePath)
            }
        } else {
            ForEach(refs) { ref in
                // Build 393 (pick 23): one faint line under the first row, until both swipes are
                // learnt. Inside the task's own row (seen on screen: as a row of its own it stood
                // a whole empty row lower).
                let hinted = ref.id == hintAfter
                TaskRow(ref: ref, showNote: true) { model.toggle(ref) }
                    .tag(ref.notePath)
                    .padding(.bottom, hinted ? 20 : 0)
                    .overlay(alignment: .bottomLeading) {
                        if hinted {
                            Text(SwipeHintRule.words)
                                .font(Txt.label)
                                .foregroundStyle(.faint)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .accessibilityIdentifier("today.swipeHint")
                        }
                    }
            }
        }
    }

    /// The morning and evening buttons, symbols only.
    /// "Thursday 2026-11-12", the one date style (`DayWords`).
    private var bandDate: some View {
        Text(DayWords.withWeekday(DateOnly.today()))
            .font(Txt.label)
            .foregroundStyle(.white)
            .accessibilityIdentifier("today.band.date")
    }

    private var dayButtons: some View {
        // **Build 312 (flow-04, his pick C): one small word under each pill** — Note, Start,
        // Close — drawn the way the sync ring's word is (the same small size, one point under
        // the mark), in the band's own white. The pills and their places are unchanged.
        HStack(alignment: .top, spacing: 6) {
            // Build 332 (his pick 3): a fourth small button, left of the three he placed, opens
            // the calm page with only the one next task.
            HeaderActionButton(title: nil,
                               spokenTitle: "One thing: only the one next task",
                               markName: OneThingView.symbol,
                               tint: SidebarSection.today.tint,
                               onBand: true, caption: "One",
                               identifier: "today.one") {
                model.activeSheet = .oneThing
            }
            HeaderActionButton(title: nil,
                               spokenTitle: model.todayNote == nil ? "Create today's note" : "Open today's note",
                               markName: "calendar",
                               tint: SidebarSection.today.tint,
                               onBand: true, caption: "Note",
                               identifier: "today.note") {
                model.openDailyNote(for: .today())
            }
            // Build 335: Start turns this list into the picking list; pressed again, it leaves.
            HeaderActionButton(title: nil,
                               spokenTitle: model.isPickingToday
                                   ? "Leave picking: nothing is planned"
                                   : "Start the day: pick the actions that matter most and put them in today's plan",
                               markName: StartDay.symbol,
                               tint: Theme.morningTint,
                               strong: true, onBand: true, isOn: model.isPickingToday,
                               caption: "Start") {
                if model.isPickingToday { model.stopPicking() } else { model.startPicking() }
            }
            .accessibilityIdentifier("today.startDay")
            HeaderActionButton(title: nil,
                               spokenTitle: "Close the day: what you finished, what did not happen, and one line about it",
                               markName: CloseDayView.symbol,
                               tint: Theme.eveningTint, onBand: true, caption: "Close") {
                model.activeSheet = .closeDay
            }
            .accessibilityIdentifier("today.closeDay")
        }
        .fixedSize()
    }
}

/// **Now and Then** (build 266): the block of today's plan you are in, and the one after it, as
/// two short lines under the date. **Now** carries a small clock button that starts the focus
/// timer on that block; **Then** has no button. His words, from the plan page: **Then**, not
/// "Next", because **Next actions** a few lines lower already means the `#next` task, and one
/// word with two meanings on one screen is build 176's fault. And **two lines**, not one.
///
/// Plan blocks only, read through `model.planBlocks(for:)`, which never writes a file. Which
/// block is now and which comes next is decided in Core (`NowAndNext`, tested), so the Mac
/// widget can name the same block (build 273). In this file because `HeaderActionButton` is
/// private to it.
private struct NowAndNextLines: View {
    @EnvironmentObject private var model: AppModel
    /// False where no focus bar is drawn: the clock button is then left out, because a clock
    /// started where its bar cannot be seen would run unseen (build 256).
    @Environment(\.focusBarShown) private var focusBarShown

    var body: some View {
        // `.everyMinute`, never a sleep loop like `NowLine`'s: the lines change on the minute a
        // block starts or ends, not up to 59 seconds late. The day is read from the timeline's
        // own date, so at midnight the lines move on to the new day's plan by themselves.
        TimelineView(.everyMinute) { context in
            lines(current(at: context.date), on: DateOnly(context.date))
        }
    }

    /// A plain function, never worked out inside the view builder (build 58).
    private func current(at date: Date) -> NowAndNext {
        NowAndNext(blocks: model.planBlocks(for: DateOnly(date)),
                   minute: NowAndNext.minute(of: date))
    }

    /// Nothing at all when there is nothing to say: no plan today, or the last block is over.
    /// A note still coming from iCloud reads as no plan here; the vault warning on **Today**
    /// (phone) and at the foot of the sidebar (Mac) already says why (build 261).
    /// `day` is the plan's own day, the one the lines were read from, handed on to the clock
    /// button so the block's task is looked for on that day (build 267).
    @ViewBuilder
    private func lines(_ state: NowAndNext, on day: DateOnly) -> some View {
        if !state.isEmpty {
            VStack(alignment: .leading, spacing: 3) {
                if let now = state.now {
                    nowRow(now, on: day)
                }
                if let next = state.next {
                    thenRow(next)
                }
            }
            .padding(.horizontal, Theme.gutter + 6)
            .padding(.bottom, Theme.tight)
        }
    }

    /// **Now 09:30 – 11:00 Write the offer**, and the clock button on the right. The word and
    /// the time keep their width; only the title gives way in a narrow column (build 138).
    private func nowRow(_ block: PlanBlock, on day: DateOnly) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            // The words are one element with one sentence, so both platforms read them the same
            // (build 253's shape). The button beside them keeps its own.
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("Now")
                    .fontWeight(.semibold)
                    .foregroundStyle(Theme.planBlockTint.ink)
                    .fixedSize()
                Text(block.timeText)
                    .monospacedDigit()
                    .foregroundStyle(.soft)
                    .fixedSize()
                Text(block.title)
                    .lineLimit(1)
                    .layoutPriority(-1)
            }
            .font(Txt.label)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Self.nowWords(block))
            .accessibilityIdentifier("today.now")
            Spacer(minLength: 6)
            nowControl(for: block, on: day)
        }
    }

    /// **Then 11:00 Call Anna**, all in grey, and no button: it is only what comes after.
    private func thenRow(_ block: PlanBlock) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text("Then")
                .fontWeight(.semibold)
                .fixedSize()
            Text(block.startText)
                .monospacedDigit()
                .fixedSize()
            Text(block.title)
                .lineLimit(1)
                .layoutPriority(-1)
        }
        .font(Txt.label)
        .foregroundStyle(.soft)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.thenWords(block))
        .accessibilityIdentifier("today.next")
    }

    /// The clock button, or — while the focus timer already runs on this block — the timer's
    /// mark in its place (round 352; it was a dot): orange while it runs, grey while paused. **Never a button that does nothing**
    /// (build 175). The clock is matched to the block by name, the way **Planned and worked**
    /// matches them (build 259), so a clock started on the task the block was made from counts.
    /// The button goes through the same `startFocus(onBlock:on:)` as the block's menu in **Plan
    /// the day**, so one rule decides in both places whether the clock can tick a task off
    /// (builds 168, 267).
    @ViewBuilder
    private func nowControl(for block: PlanBlock, on day: DateOnly) -> some View {
        if let session = model.focus, session.wholeNote != true, NowAndNext.sameName(session.title, block.title) {
            // Round 352: the timer's own mark, not a dot — a dot means "which part" here.
            MarkImage("timer", size: 13)
                .foregroundStyle(session.isPaused ? Color.secondary : Theme.planBlockTint)
                .accessibilityElement()
                .accessibilityLabel(Self.runningWords(session))
                .accessibilityIdentifier("today.now.running")
                .help(Self.runningWords(session))
        } else if focusBarShown {
            // `timer`, the symbol **Focus on this** already has on every menu.
            HeaderActionButton(spokenTitle: "Start the clock on \(block.title)",
                               markName: "timer",
                               tint: Theme.planBlockTint) {
                model.startFocus(onBlock: block, on: day)
            }
            .fixedSize()
            .accessibilityIdentifier("today.now.focus")
        }
    }

    private static func nowWords(_ block: PlanBlock) -> String {
        "Now: \(block.startText) to \(block.endText), \(block.title)"
    }

    private static func thenWords(_ block: PlanBlock) -> String {
        "Then: \(block.startText), \(block.title)"
    }

    private static func runningWords(_ session: FocusSession) -> String {
        session.isPaused ? "The focus timer is on this, paused" : "The focus timer is on this"
    }
}

/// A short button beside a section's own name, in the shape the header controls elsewhere
/// already have (build 167: a control that governs a section belongs in that section's
/// header, not in the window's toolbar).
///
/// It carries as few words as the heading beside it allows — one where the heading already
/// carries the noun (**Create** under *Today's note*), two or three where it has to say what
/// it will do (**Move to tomorrow** under *Overdue*). The whole sentence is still said out
/// loud and shown as the Mac's tooltip — build 159's rule: a control that shrinks hands its
/// words to the row it sits in, it does not lose them.
private struct HeaderActionButton: View {
    /// Nil for a button that is only its symbol. One of `title` and `markName` is always
    /// given; a button with neither would be an invisible press.
    var title: String?
    let spokenTitle: String
    /// Optional: two buttons side by side with one symbol between them would be two icons
    /// that look alike, which is usually a sign one of them should not be there (build 154).
    /// The words already say where the tasks are going, so the pair over **Overdue** has none.
    var markName: String?
    let tint: Color
    /// A full-strength border and bolder words, for the one button on a row that should stand
    /// out (**Start the day**, build 241). Still no fill: a tinted fill means "this is on"
    /// in build 142's two-state language, and this is an action, not a state.
    var strong = false
    /// On a screen's band (build 282): a white circle with the mark in its colour.
    var onBand = false
    /// Build 335, on the band only: the button's mode is on (Start while picking) — the pill is
    /// filled in the button's own colour with the mark in white.
    var isOn = false
    /// One small word under the pill (build 312), for the band's three symbol-only buttons.
    /// Part of the button, so a press on the word counts too.
    var caption: String?
    /// For the screen tests (build 277); empty when the button has no name of its own.
    var identifier = ""
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            if let caption {
                // The sync ring's shape (`SyncRingMark`): mark, one point, the small word.
                VStack(spacing: 1) {
                    pill
                    Text(caption)
                        .font(Txt.tiny)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .fixedSize()
                }
                .contentShape(Rectangle())
            } else {
                pill
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spokenTitle)
        .accessibilityIdentifier(identifier)
        .help(spokenTitle)
    }

    private var pill: some View {
            label
                .font(Txt.label.weight(strong ? .bold : .semibold))
                .lineLimit(1)
                // Build 310: on the band's white circle the mark is always the deep day
                // shade; the bright night shade on white nearly vanished (2 to 1).
                .foregroundStyle(onBand ? (isOn ? Color.white : tint.deep) : tint.ink)
                // Build 401, his "larger, but no more screen": on the iPhone the band's marks
                // are 22 points (were 17) and the pill's inside room shrinks by the same, so
                // each pill keeps its old outside size.
                .padding(.horizontal, onBand && Marks.isPhoneSized ? 6 : 9)
                .padding(.vertical, onBand && Marks.isPhoneSized ? 1.5 : 4)
                .background(onBand ? (isOn ? tint.deep : Color.white) : Color.clear, in: Capsule())
                .overlay(Capsule().strokeBorder(onBand ? Color.white.opacity(isOn ? 1 : 0)
                                                       : tint.opacity(strong ? 1 : 0.55),
                                                lineWidth: strong ? 1.5 : 1))
                // The tap area is the label, so the padding goes inside it (build 186).
                .contentShape(Capsule())
    }

    /// Views only, so the `@ViewBuilder` rule holds (build 58). Nothing hangs off this
    /// button, so an `if` changing the subtree's identity costs nothing here — unlike the
    /// popovers build 202 had to keep still.
    @ViewBuilder private var label: some View {
        if let title, let markName {
            MarkLabel(title, markName)
        } else if let title {
            Text(title)
        } else if let markName {
            if onBand && Marks.isPhoneSized {
                MarkImage(markName, size: Marks.bar)
            } else {
                MarkImage(markName)
            }
        }
    }
}

/// **Today's sections while picking** (build 335). Not picking: every list is as it was. Picking:
/// what was marked **First** last evening is taken out of the sections and comes first, once
/// (`TodayPicking.withoutMarked`, Core, tested).
private struct PickingLists {
    let marked: [TaskRef]
    let fromTodayNote: [TaskRef]
    /// Build 424: the next tasks of the project rows that no list below holds (until 423:
    /// Next actions). Of every running project, so a mark First is found in project 6 too.
    let projectNext: [TaskRef]
    let overdue: [TaskRef]
    let dueToday: [TaskRef]
    let important: [TaskRef]

    /// Everything that can be picked, in the order the list shows it.
    var all: [TaskRef] { marked + fromTodayNote + projectNext + overdue + dueToday + important }

    init(picking: Bool, marks: FirstPicks, today: DateOnly,
         fromTodayNote: [TaskRef], projectNext: [TaskRef], overdue: [TaskRef],
         dueToday: [TaskRef], important: [TaskRef]) {
        let everything = fromTodayNote + projectNext + overdue + dueToday + important
        let marked = picking ? marks.split(everything, on: today).first : []
        func rest(_ rows: [TaskRef]) -> [TaskRef] {
            marked.isEmpty ? rows : TodayPicking.withoutMarked(rows, marked: marked, key: StartDay.key)
        }
        self.marked = marked
        self.fromTodayNote = rest(fromTodayNote)
        self.projectNext = rest(projectNext)
        self.overdue = rest(overdue)
        self.dueToday = rest(dueToday)
        self.important = rest(important)
    }
}

private extension View {
    /// The Mac: Escape leaves picking, as it cancelled the old Start the day page. Nothing on the
    /// iPhone and iPad.
    func escapeLeavesPicking(_ model: AppModel) -> some View {
        #if os(macOS)
        self.onExitCommand { if model.isPickingToday { model.stopPicking() } }
        #else
        self
        #endif
    }
}

/// **Training: Run 45 min** (build 369), one line. The words come from Triathlon's note (rules in Core,
/// `TrainingToday`). The whole line is a button that opens it in AMS Triathlon Training; the small
/// "opens another app" mark at its end says so, as it does on "Open in Steward". It never changes anything.
private struct TrainingLine: View {
    let line: TrainingToday.Line
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button { open() } label: {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                (Text("Training: ").fontWeight(.semibold).foregroundColor(Theme.planBlockTint.ink)
                    + Text(line.words))
                    .font(Txt.label)
                    .lineLimit(1)
                    .truncationMode(.tail)
                MarkImage("arrow.up.forward.app", text: .footnote)
                    .foregroundStyle(.soft)
                    .fixedSize()
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TrainingToday.spoken(line))
        .accessibilityHint("Opens it in AMS Triathlon Training")
        .accessibilityIdentifier("today.training")
    }

    /// Only a link of Triathlon's own scheme is ever opened.
    private func open() {
        guard line.link.lowercased().hasPrefix(TrainingToday.scheme), let url = URL(string: line.link) else { return }
        openURL(url)
    }
}
