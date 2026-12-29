import SwiftUI
import ParagonCore

/// Content column for the Calendar section: a day picker, a week overview or a month grid.
struct CalendarView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        VStack(spacing: 0) {
            Picker("View", selection: $model.calendarMode) {
                ForEach(AppModel.CalendarMode.allCases) { mode in
                    Text(mode.label).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(10)
            Divider()
            switch model.calendarMode {
            case .day: DayCalendarView()
            case .week: WeekOverviewView()
            case .month: MonthOverviewView()
            case .notes: DailyNotesListView()
            }
        }
        // Build 318: Day, Week, Month and Notes fade into each other (0.2 s).
        .animation(Motion.page, value: model.calendarMode)
    }
}

/// The day view: a header for the selected day, a month grid of our own with week numbers
/// and per-day dots, and the day itself below — its events, what is due, what got done.
struct DayCalendarView: View {
    @EnvironmentObject private var model: AppModel
    @State private var gridMonth: MonthRef = .current()
    /// The month grid is off by default and remembered: thirty-one dated cells take more of
    /// the column than the day itself, and the day is what the screen is for. His words:
    /// "alla datum, ett till 31, tar upp alldeles för mycket plats".
    @AppStorage("showsMonthGrid") private var showsMonthGrid = false

    var body: some View {
        let day = model.selectedDate
        let overview = model.index.dayOverview(for: day)
        VStack(spacing: 0) {
            header(day: day, overview: overview)
            Divider()
            if showsMonthGrid {
                MonthGrid(month: gridMonth,
                          selected: day,
                          previous: { gridMonth = gridMonth.adding(months: -1) },
                          next: { gridMonth = gridMonth.adding(months: 1) },
                          pick: { picked in model.afterUpdate { model.openDailyNote(for: picked) } })
                Divider()
            }
            dayContents(day: day, overview: overview)
        }
        // Build 318: a fold kept in the settings carries no movement by itself; this gives it one (0.2 s).
        .animation(Motion.fold, value: showsMonthGrid)
        .focusable()
        .focusEffectDisabled()   // the same ring as the Inbox's, build 197
        .onKeyPress(.leftArrow) { move(days: -1); return .handled }
        .onKeyPress(.rightArrow) { move(days: 1); return .handled }
        .onAppear { gridMonth = MonthRef(containing: day) }
        .onChange(of: model.selectedDate) { _, new in
            let month = MonthRef(containing: new)
            if month != gridMonth { gridMonth = month }
        }
        .task(id: day) { await model.loadEvents(for: day) }
    }

    private func move(days: Int) {
        let next = model.selectedDate.adding(days: days, calendar: WeekRef.calendar)
        model.afterUpdate { model.openDailyNote(for: next) }
    }

    /// "Week 37 · 3 due · 2 events". A plain function, not a view builder: it is only text.
    private func summary(day: DateOnly, overview: DayOverview) -> String {
        let events = model.events(on: day).count
        var parts = [DayWords.week(day)]
        if !overview.due.isEmpty { parts.append("\(overview.due.count) due") }
        if events > 0 { parts.append(events == 1 ? "1 event" : "\(events) events") }
        if !overview.completed.isEmpty { parts.append("\(overview.completed.count) done") }
        if overview.due.isEmpty && events == 0 && overview.completed.isEmpty { parts.append("nothing planned") }
        return parts.joined(separator: " · ")
    }

    /// The day in words, its week number, and what it holds.
    @ViewBuilder
    private func header(day: DateOnly, overview: DayOverview) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                // A narrow column squeezes an HStack's children until the text inside breaks
                // (build 138), and this row gained a button. Both lines stop at two.
                // Round 9 (build 316): a date is never cut in two. In a narrow column it
                // keeps one line and shrinks a little (it wrapped at 280 points).
                Text(dayTitle(day))
                    .font(Txt.sectionTitle.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Text(summary(day: day, overview: overview))
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .lineLimit(2)
            }
            Spacer(minLength: 6)
            // Build 142's rule: one symbol, lit when the thing is on. The calendar either
            // shows the month or it does not, and the button says which.
            StateToggle(markName: "calendar", title: "Month", isOn: showsMonthGrid,
                        tint: SidebarSection.calendar.tint) {
                withAnimation(Motion.fold) { showsMonthGrid.toggle() }
            }
            HStack(spacing: 2) {
                Button { move(days: -1) } label: { MarkImage("chevron.left") }
                    .help("Previous day")
                    .accessibilityLabel("Previous day")
                Button("Today") { model.afterUpdate { model.openDailyNote(for: .today()) } }
                    .disabled(day == .today())
                Button { move(days: 1) } label: { MarkImage("chevron.right") }
                    .help("Next day")
                    .accessibilityLabel("Next day")
            }
            .buttonStyle(.borderless)
            .fixedSize()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    /// What the selected day actually holds, rather than a list of every daily note.
    @ViewBuilder
    private func dayContents(day: DateOnly, overview: DayOverview) -> some View {
        List(selection: model.noteSelection) {
            Group {
            if model.showsCalendarEvents {
                Section {
                    CalendarEventRows(date: day)
                } header: {
                    Heading(text: "Events", color: SidebarSection.calendar.tint).textCase(nil)
                }
            }
            Section {
                if overview.due.isEmpty {
                    Text("Nothing due")
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                }
                ForEach(overview.due) { ref in
                    TaskRow(ref: ref, showNote: true) { model.toggle(ref) }
                        .tag(ref.notePath)
                }
            } header: {
                Heading(text: "Due", color: SidebarSection.calendar.tint).textCase(nil)
            }
            if !overview.undated.isEmpty {
                Section("In the daily note") {
                    ForEach(overview.undated) { ref in
                        TaskRow(ref: ref, showNote: false) { model.toggle(ref) }
                            .tag(ref.notePath)
                    }
                }
            }
            if !overview.completed.isEmpty {
                Section("Done") {
                    ForEach(overview.completed) { ref in
                        TaskRow(ref: ref, showNote: true) { model.toggle(ref) }
                            .tag(ref.notePath)
                    }
                }
            }
            Section {
                // Round 9 (build 316), the designer's list: on the iPhone this button made
                // the note and did not open it, and **Open the daily note** did nothing. A
                // press on the row also made the list clear its selection, and that came
                // after the note was opened, so the note closed again at once. The note is
                // now opened one turn later, after the list has had its say.
                Button {
                    model.afterUpdate { model.afterUpdate { model.openDailyNote(for: day) } }
                } label: {
                    MarkLabel(overview.dailyNotePath == nil ? "Create the daily note" : "Open the daily note", "doc.text")
                }
                .accessibilityIdentifier("calendar.day.dailyNote")
                .tag(overview.dailyNotePath ?? "")
            }
            }
            // Review round 4: on the iPhone each row is a card in the part's colour.
            .phoneCard(SidebarSection.calendar.tint)
        }
    }

    private func dayTitle(_ date: DateOnly) -> String {
        DayWords.withWeekday(date)
    }
}

/// A month laid out by hand: week numbers down the left, a cell per day with dots for what
/// it holds. Apple's graphical DatePicker cannot show any of that and sizes itself.
struct MonthGrid: View {
    @EnvironmentObject private var model: AppModel
    let month: MonthRef
    let selected: DateOnly
    let previous: () -> Void
    let next: () -> Void
    let pick: (DateOnly) -> Void

    /// Monday first, English whatever the device's region (`DayWords`).
    private static let weekdaySymbols = ["M", "T", "W", "T", "F", "S", "S"]

    /// The days of the month padded with nils so every row is a Monday-to-Sunday week.
    private var rows: [[DateOnly?]] {
        let firstWeekday = month.firstDay.date(calendar: WeekRef.calendar)
            .map { WeekRef.calendar.component(.weekday, from: $0) } ?? 2
        let leading = (firstWeekday + 5) % 7
        var cells: [DateOnly?] = Array(repeating: nil, count: leading) + month.days.map { Optional($0) }
        while cells.count % 7 != 0 { cells.append(nil) }
        return stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<$0 + 7]) }
    }

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(month.title)
                    .font(Txt.label.weight(.medium))
                Spacer()
                Button { previous() } label: { MarkImage("chevron.left") }
                    .help("Previous month")
                Button { next() } label: { MarkImage("chevron.right") }
                    .help("Next month")
            }
            .buttonStyle(.borderless)
            .padding(.horizontal, 12)
            .padding(.top, 8)

            // Build 330: every day of the month from one walk through the tasks, not one walk
            // for each of the 35 to 42 days.
            let overviews = model.index.dayOverviews(for: rows.flatMap { $0 }.compactMap { $0 })
            Grid(horizontalSpacing: 2, verticalSpacing: 2) {
                GridRow {
                    Text("")
                        .frame(width: 22)
                    ForEach(Array(Self.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                        Text(symbol)
                            .font(Txt.listSecond)
                            .foregroundStyle(.soft)
                            .frame(maxWidth: .infinity)
                    }
                }
                ForEach(rows.indices, id: \.self) { row in
                    GridRow {
                        Text(weekNumber(of: rows[row]))
                            .font(Txt.listSecond)
                            .foregroundStyle(.faint)
                            .frame(width: 22)
                        ForEach(0..<7, id: \.self) { column in
                            if let date = rows[row][column] {
                                MonthGridCell(date: date,
                                              overview: overviews[date] ?? model.index.dayOverview(for: date),
                                              events: model.events(on: date).count,
                                              isSelected: date == selected)
                                    .onTapGesture { pick(date) }
                                    .acceptsTaskDrop { ref in model.setDueDate(ref, date) }
                            } else {
                                Color.clear.frame(height: 34)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 8)
        }
    }

    private func weekNumber(of row: [DateOnly?]) -> String {
        guard let day = row.compactMap({ $0 }).first else { return "" }
        return "\(WeekRef(containing: day).week)"
    }
}

/// One day in the month grid: the number, and dots for tasks, events and a daily note.
struct MonthGridCell: View {
    let date: DateOnly
    let overview: DayOverview
    let events: Int
    let isSelected: Bool

    private var isToday: Bool { date == .today() }

    var body: some View {
        VStack(spacing: 2) {
            Text("\(date.day)")
                .font(Txt.value)
                .fontWeight(isToday ? .bold : .regular)
                .foregroundStyle(isSelected ? Color.white : (isToday ? ParaKind.daily.tint.ink : Color.primary))
                .frame(width: 22, height: 20)
                // Round 352: a ring means a task's state in this app, so today is the date in
                // bold with a short line under it, in the colour the ring had.
                .background(alignment: .bottom) {
                    if isSelected {
                        Circle().fill(ParaKind.daily.tint.deep)
                    } else if isToday {
                        Capsule().fill(ParaKind.daily.tint)
                            .frame(width: 12, height: 2)
                    }
                }
            // Round 352: short bars, not dots — a dot means "which part" or "which calendar".
            // Events wear the Calendar's colour, not the Mac's accent colour. Tasks due wear
            // the text colour (the late colour when one is overdue), so the two bars never share a colour.
            HStack(spacing: 3) {
                if !overview.due.isEmpty {
                    Capsule().fill(overview.overdueCount > 0 ? Theme.late : Color.primary)
                        .frame(width: 7, height: 3)
                }
                if events > 0 {
                    Capsule().fill(SidebarSection.calendar.tint)
                        .frame(width: 7, height: 3)
                }
                if overview.dailyNotePath != nil {
                    Capsule().fill(Color.secondary.opacity(0.5))
                        .frame(width: 7, height: 3)
                }
            }
            .frame(height: 4)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 34)
        .contentShape(Rectangle())
        .help(helpText)
        .accessibilityLabel(helpText)
    }

    private var helpText: String {
        var parts: [String] = [DayWords.withWeekday(date)]
        if !overview.due.isEmpty { parts.append("\(overview.due.count) due") }
        if events > 0 { parts.append("\(events) events") }
        if overview.dailyNotePath != nil { parts.append("daily note") }
        return parts.joined(separator: ", ")
    }
}

/// Every daily and weekly note that exists, newest first: the month grid is for finding a
/// date, this is for finding what you wrote.
struct DailyNotesListView: View {
    @EnvironmentObject private var model: AppModel
    @State private var searchText = ""

    private var listed: [Note] {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return model.index.dailyNotes }
        return model.index.dailyNotes.filter {
            $0.displayTitle.localizedCaseInsensitiveContains(query) || $0.body.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        Group {
            if listed.isEmpty {
                EmptyStateView(title: searchText.isEmpty ? "No daily notes yet" : "Nothing found",
                               markName: "calendar",
                               message: searchText.isEmpty
                                   ? "A daily note is made the first time you write in a day. Pick a day in the month grid to start one."
                                   : "No daily or weekly note matches what you typed.",
                               tint: ParaKind.daily.tint,
                               actionTitle: searchText.isEmpty ? "Open today\u{2019}s note" : nil,
                               action: { model.openDailyNote(for: .today()) },
                               actionIdentifier: "calendar.empty.today")
            } else {
                List(selection: model.noteSelection) {
                    Group {
                    ForEach(listed) { note in
                        DailyNoteRow(note: note, preview: true)
                            .tag(note.relativePath)
                    }
                    }
                    // Review round 4: on the iPhone each row is a card in the part's colour.
                    .phoneCard(SidebarSection.calendar.tint)
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search the daily notes")
    }
}

struct DailyNoteRow: View {
    let note: Note
    /// The list of past notes shows the first line of prose, so a day is recognisable.
    var preview = false

    /// The first line that is not the heading, the frontmatter or a task.
    private var firstLine: String? {
        note.body.components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .first { line in
                !line.isEmpty && !line.hasPrefix("#") && !line.hasPrefix("-") && !line.hasPrefix(">")
            }
    }

    var body: some View {
        HStack(spacing: 10) {
            TintStripe(color: ParaKind.daily.tint, height: 30)
            VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(note.displayTitle)
                    .font(Txt.listTitle)
                if note.isWeeklyNote {
                    Text("week")
                        .font(Txt.listSecond)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(.quaternary, in: Capsule())
                }
            }
            // Build 424: the ONE count (`TaskCount`).
            let open = note.taskCount.open
            let total = note.taskCount.total
            Text(total == 0 ? "No tasks" : "\(open) open of \(total)")
                .font(Txt.label)
                .foregroundStyle(.soft)
            if preview, let firstLine {
                Text(firstLine)
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .lineLimit(2)
            }
            }
        }
        .padding(.vertical, 2)
    }
}

/// The seven days as one row of small cells: the week at a glance, and seven drop targets.
///
/// It is deliberately **not** a row of buttons. Each cell is a count and a place to drop a
/// task; a cell that looked pressable and then did nothing is worse than no control at all
/// (build 175). The day list below is where a day is worked in detail — this is the summary,
/// which is why one day appearing in both places is not two lists.
private struct WeekStrip: View {
    @EnvironmentObject private var model: AppModel
    let days: [DayOverview]

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 5) {
                ForEach(days) { day in
                    cell(day)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("week.strip")
            Divider()
        }
    }

    private func cell(_ day: DayOverview) -> some View {
        let isToday = day.date == .today()
        let tint = SidebarSection.calendar.tint
        return VStack(spacing: 2) {
            Text(name(day.date))
                .font(Txt.listSecond)
                .foregroundStyle(.soft)
                .lineLimit(1)
            // A dash, never a 0: an empty day is a day with room in it, not a score
            // (build 141's rule about a number that reads as an answer).
            Text(day.due.isEmpty ? "–" : "\(day.due.count)")
                .font(Txt.value.weight(day.due.isEmpty ? .regular : .semibold))
                // Both arms name their type: a bare `.primary` is ambiguous with
                // `Color.primary`, and there is no compiler here to settle it (build 200).
                .foregroundStyle(day.due.isEmpty
                                 ? AnyShapeStyle(HierarchicalShapeStyle.tertiary)
                                 : AnyShapeStyle(Color.primary))
                .monospacedDigit()
            // The task times added up (build 251). Grey whatever the total: he keeps leisure
            // tasks here too, so a long day is a fact, not a warning — the rule build 249 set
            // for the working day. Nothing at all when no time is written, never "0 min".
            Text(day.plannedMinutes > 0 ? TaskTime.label(day.plannedMinutes) : " ")
                .font(Txt.listSecond)
                .foregroundStyle(.soft)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 5)
        .background(RoundedRectangle(cornerRadius: 8)
            .fill(isToday ? tint.opacity(0.14) : Color.clear))
        .overlay(RoundedRectangle(cornerRadius: 8)
            .strokeBorder(isToday ? tint.opacity(0.55) : Color.secondary.opacity(0.25)))
        .contentShape(RoundedRectangle(cornerRadius: 8))
        .acceptsTaskDrop { ref in model.setDueDate(ref, day.date) }
        .help("Drop a task here to give it this day")
    }

    private func name(_ date: DateOnly) -> String {
        DayWords.shortWeekday(date)
    }
}

/// Seven days with what is due and what got done, plus the weekly note — and, since build 225,
/// a tray of unplaced work above a seven-cell strip you can drop it on.
struct WeekOverviewView: View {
    @EnvironmentObject private var model: AppModel

    /// The work waiting to be put on a day: every open task with **no date**, next actions
    /// first because those are the ones you most want to place.
    ///
    /// **A task inside a daily note is left out even when it has no date.** It is already on a
    /// day by being written there, and the seven sections below list it — so including it would
    /// draw one task twice on one screen (build 166's two doors, in miniature).
    ///
    /// A dated next action is left out too: it is already on the strip. The drawing offered
    /// "next actions and tasks with no date"; showing a dated one here would be the same task
    /// in two places, so the rule is the one the two halves agree on.
    private var toPlace: [TaskRef] {
        // Round 9 (build 316): an action that already has a block in this week's plan is
        // planned, so it is not listed here any more.
        let planned = model.selectedWeek.days.flatMap { model.planBlocks(for: $0).map(\.title) }
        let undated = model.index.openTasks().filter {
            $0.task.dueDate == nil && model.note(at: $0.notePath)?.kind != .daily
                && !NowAndNext.isPlanned($0.task.planTitle, among: planned)
        }
        let next = Set(model.index.nextActions().map(\.id))
        // Partitioned rather than sorted: Swift's sort is not stable, so a comparator that
        // returns false for every tie leaves the rest of the order unspecified.
        return undated.filter { next.contains($0.id) } + undated.filter { !next.contains($0.id) }
    }

    var body: some View {
        let overview = model.index.weekOverview(for: model.selectedWeek)
        VStack(spacing: 0) {
            HStack {
                Button { model.selectedWeek = model.selectedWeek.adding(weeks: -1) } label: { MarkImage("chevron.left") }
                Button("This week") { model.selectedWeek = .current() }
                Button { model.selectedWeek = model.selectedWeek.adding(weeks: 1) } label: { MarkImage("chevron.right") }
                Spacer()
                Text("\(overview.dueCount) due · \(overview.completedCount) done")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
            }
            .buttonStyle(.borderless)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            Divider()
            // Two strips above the seven days, which is what build 225 is. The week screen
            // already listed the days and already took a task dropped on a day heading; what
            // it could not do was **show the week at once** or give you anything to spread
            // **from**. He chose this shape over seven columns from a drawing
            // (https://claude.ai/artifact/NP3XCcxXPQmVT3iCXhXESh): seven columns leave each day
            // about two words wide on a Mac and cannot exist at all on a phone, which would
            // have meant two week screens to keep working for ever.
            // **The goal for the week first** (build 251): what the week is about, above the
            // work to spread over it. His choice from the drawing of the three Sunsama ideas
            // (https://claude.ai/artifact/G9Mpn5nAQtx4ByLXtptDZX).
            WeekGoalBox(week: model.selectedWeek)
            TaskTray(items: toPlace, title: "Not planned yet", dropHint: "Drag this onto a day",
                     identifier: "week.tray")
            WeekStrip(days: overview.days)
            List(selection: model.noteSelection) {
                Group {
                Section {
                    Button {
                        model.openWeeklyNote(for: overview.week)
                    } label: {
                        MarkLabel(overview.weeklyNotePath == nil ? "Create weekly note" : "Open weekly note", "calendar")
                    }
                    .tag(overview.weeklyNotePath ?? "")
                } header: {
                    Text(DayWords.weekSpan(overview.week))
                }
                ForEach(overview.days) { day in
                    Section {
                        if day.due.isEmpty && day.undated.isEmpty && day.completed.isEmpty {
                            Text("Nothing planned")
                                .font(Txt.label)
                                .foregroundStyle(.soft)
                        }
                        ForEach(day.due + day.undated) { ref in
                            TaskRow(ref: ref, showNote: true) { model.toggle(ref) }
                                .tag(ref.notePath)
                        }
                        if !day.completed.isEmpty {
                            Text("\(day.completed.count) done: " + day.completed.map(\.task.title).joined(separator: ", "))
                                .font(Txt.label)
                                .foregroundStyle(.soft)
                                .lineLimit(2)
                        }
                    } header: {
                        HStack {
                            Text(dayTitle(day.date))
                                .fontWeight(day.date == .today() ? .bold : .regular)
                            if day.dailyNotePath != nil {
                                MarkImage("doc.text", text: .footnote)
                            }
                            Spacer()
                            Button("Open day") { model.openDailyNote(for: day.date) }
                                .font(Txt.label)
                                .buttonStyle(.borderless)
                        }
                        .acceptsTaskDrop { ref in model.setDueDate(ref, day.date) }
                    }
                }
                }
                // Review round 4: on the iPhone each row is a card in the part's colour.
                .phoneCard(SidebarSection.calendar.tint)
            }
        }
    }

    private func dayTitle(_ date: DateOnly) -> String {
        DayWords.withWeekday(date)
    }
}

/// A month grid with per-day counts of due and completed tasks.
struct MonthOverviewView: View {
    @EnvironmentObject private var model: AppModel

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)
    /// Monday first, English whatever the device's region (`DayWords`).
    private let weekdaySymbols = ["M", "T", "W", "T", "F", "S", "S"]

    var body: some View {
        let overview = model.index.monthOverview(for: model.selectedMonth)
        // Weekday of the 1st (1 = Sunday … 7 = Saturday) turned into blank cells before it in a Monday-first grid.
        let firstWeekday = model.selectedMonth.firstDay.date(calendar: WeekRef.calendar).map { WeekRef.calendar.component(.weekday, from: $0) } ?? 2
        let leading = (firstWeekday + 5) % 7
        VStack(spacing: 0) {
            HStack {
                Button { model.selectedMonth = model.selectedMonth.adding(months: -1) } label: { MarkImage("chevron.left") }
                Button("This month") { model.selectedMonth = .current() }
                Button { model.selectedMonth = model.selectedMonth.adding(months: 1) } label: { MarkImage("chevron.right") }
                Spacer()
                Text(overview.month.title)
                    .font(Txt.listTitle)
            }
            .buttonStyle(.borderless)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            Divider()
            ScrollView {
                LazyVGrid(columns: columns, spacing: 2) {
                    ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                        Text(symbol)
                            .font(Txt.listSecond)
                            .foregroundStyle(.soft)
                    }
                    ForEach(0..<leading, id: \.self) { _ in Color.clear.frame(height: 44) }
                    ForEach(overview.days) { day in
                        MonthDayCell(day: day, isSelected: day.date == model.selectedDate)
                            .onTapGesture { model.openDailyNote(for: day.date) }
                            .acceptsTaskDrop { ref in model.setDueDate(ref, day.date) }
                    }
                }
                .padding(8)
                Text("\(overview.dueCount) tasks due this month, \(overview.completedCount) completed")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .padding(.bottom, 8)
            }
        }
    }
}

struct MonthDayCell: View {
    let day: DayOverview
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 2) {
            Text("\(day.date.day)")
                .font(Txt.label)
                .fontWeight(day.date == .today() ? .bold : .regular)
            HStack(spacing: 3) {
                if !day.due.isEmpty {
                    Text("\(day.due.count)")
                        .font(Txt.listSecond)
                        .padding(.horizontal, 4)
                        .background(day.overdueCount > 0 ? Theme.late.opacity(0.22) : ParaKind.daily.tint.opacity(0.25), in: Capsule())
                }
                if !day.completed.isEmpty {
                    HStack(spacing: 1) {
                        MarkImage("checkmark", size: 10)
                        Text("\(day.completed.count)")
                            .font(Txt.listSecond)
                    }
                    .foregroundStyle(.soft)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(day.completed.count) done")
                }
                if day.dailyNotePath != nil && day.due.isEmpty && day.completed.isEmpty {
                    // Round 352: a short bar, not a dot.
                    Capsule().fill(ParaKind.daily.tint).frame(width: 7, height: 3)
                }
            }
            .frame(height: 14)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 44)
        .background(isSelected ? ParaKind.daily.tint.opacity(0.20) : Color.clear, in: RoundedRectangle(cornerRadius: 6))
        .contentShape(Rectangle())
        .accessibilityLabel("\(DayWords.withWeekday(day.date)), \(day.due.count) due, \(day.completed.count) done")
    }
}

/// The goal for the week, at the top of the week screen (build 251).
///
/// **Set, it is gold with a solid border; not set, it is grey and dashed** — build 142's two
/// states, and gold because a week's goal is the goal family's colour. Pressing it turns it
/// into a field in place; Return or **Done** saves, **Cancel** puts it back. An empty field
/// saved removes the goal. No sheet: one line does not need a screen of its own.
///
/// **Build 264: one box in two places.** The Weekly review's step 8 draws this same box for the
/// week about to start, so a goal written there and one written here are the same line in the
/// same note. `title` defaults to the week's own name (`WeekLook.goalTitle`, Core) — before 264
/// it said "Goal for this week" whatever week the arrows had moved to. `identifier` names the
/// box, its field and its **Done** for the screen tests; `divided: false` drops the rule and the
/// padding a `List` row already gives.
struct WeekGoalBox: View {
    @EnvironmentObject private var model: AppModel
    let week: WeekRef
    let title: String?
    let identifier: String
    let divided: Bool
    @State private var editing = false
    @State private var draft = ""
    /// The goal the box showed when typing began; `setWeekGoal` refuses to write over a
    /// different one unseen (review of 264).
    @State private var startedFrom: String?
    @FocusState private var focused: Bool

    /// Written out: a struct with `private @State` properties does not offer its memberwise
    /// initializer to other files (build 229).
    init(week: WeekRef, title: String? = nil, identifier: String = "week.goal", divided: Bool = true) {
        self.week = week
        self.title = title
        self.identifier = identifier
        self.divided = divided
    }

    private var goal: String? { model.weekGoal(for: week) }
    private var tint: Color { ParaKind.goal.tint }
    private var shownTitle: String { title ?? WeekLook.goalTitle(for: week, today: DateOnly.today()) }
    /// "this week", "next week", "week 45": the box asks about the week it shows (review of 264).
    private var weekWords: String { WeekLook.weekName(week, today: DateOnly.today()) }
    /// No goal can be read because the week's note is still coming from iCloud. That is not
    /// "no goal" (build 100), and pressing would only fail, so the box says so and waits.
    private var waiting: Bool { goal == nil && model.weeklyNoteIsWaitingForCloud(week) }
    private var emptyText: String {
        waiting ? "The week's note is still coming from iCloud." : "What is \(weekWords) about? Not written yet."
    }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                if editing {
                    editor
                } else {
                    shown
                }
            }
            .padding(.horizontal, divided ? 12 : 0)
            .padding(.vertical, divided ? 8 : 0)
            if divided {
                Divider()
            }
        }
        // A different week is a different goal: never carry a half-typed one across.
        .onChange(of: week) { _, _ in editing = false }
    }

    private var shown: some View {
        Button {
            draft = goal ?? ""
            startedFrom = goal
            editing = true
            DispatchQueue.main.async { focused = true }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(shownTitle)
                    .font(Txt.listSecond.weight(.semibold))
                    .textCase(.uppercase)
                    .foregroundStyle(goal == nil ? Color.secondary : tint.ink)
                Text(goal ?? emptyText)
                    .font(goal == nil ? .callout : .callout.weight(.semibold))
                    .foregroundStyle(goal != nil ? Color.primary : (waiting ? Theme.attention.ink : Color.secondary))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 10).fill(goal == nil ? Color.clear : tint.opacity(0.10)))
            .overlay(border)
            .contentShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .disabled(waiting)
        // One sentence on both platforms, so a test and a screen reader hear the same words
        // (builds 196, 253).
        .accessibilityLabel(Text(shownTitle + ": " + (goal ?? (waiting ? "still coming from iCloud" : "not written yet"))))
        .accessibilityIdentifier(identifier)
        // Round 9 (build 316): no hover tip while the box is empty; its own words say the same.
        .help(goal == nil ? "" : "Changes what the week is about")
    }

    @ViewBuilder
    private var border: some View {
        if goal == nil {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Color.secondary.opacity(0.5), style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
        } else {
            RoundedRectangle(cornerRadius: 10).strokeBorder(tint, lineWidth: 1.3)
        }
    }

    private var editor: some View {
        HStack(spacing: 8) {
            TextField("What is \(weekWords) about?", text: $draft)
                .textFieldStyle(.roundedBorder)
                .focused($focused)
                .submitLabel(.done)
                .onSubmit(save)
                .accessibilityIdentifier(identifier + ".field")
            Button("Cancel") { editing = false }
            Button("Done", action: save)
                .fontWeight(.semibold)
                .accessibilityIdentifier(identifier + ".done")
        }
    }

    /// The box stays open with his words when they could not be written (build 261): the
    /// week's note may still be coming from iCloud, and closing it would throw them away. After
    /// a refusal, what the file holds now is what a second **Done** replaces — on purpose, since
    /// he has just been told what it says.
    private func save() {
        if model.setWeekGoal(draft, for: week, startedFrom: startedFrom) {
            editing = false
        } else {
            startedFrom = model.weekGoal(for: week)
        }
    }
}

/// **Plan the week**, inside the iPhone's Plan tab (build 312). It is the Calendar's own week
/// screen — one week view, two ways in — pushed onto Plan's stack, so the Plan tab stays lit
/// and the back arrow returns to Plan the day. Browse › Calendar › Week is as it was.
struct PlanWeekScreen: View {
    var body: some View {
        WeekOverviewView()
            .phonePage()
            .navigationTitle("Plan the week")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
    }
}
