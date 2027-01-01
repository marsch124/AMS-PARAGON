import SwiftUI
import ParagonCore

/// The right-hand column while the Calendar section is open: the day drawn as a schedule,
/// or the daily note. Everywhere else the column is the note editor, unchanged.
struct CalendarDetailView: View {
    @EnvironmentObject private var model: AppModel
    @AppStorage("calendarDetailShowsNote") private var showsNote = false

    var body: some View {
        VStack(spacing: 0) {
            // Build 159: the segmented Picker became the app's own two-state control, the
            // same one the Edit pencil uses. The heading says which of the two you are
            // looking at, so nothing is lost by the button carrying one symbol only.
            HStack(spacing: 8) {
                SectionLabel(title: showsNote ? "Note" : "Schedule",
                             count: nil,
                             markName: showsNote ? "doc.text" : "clock",
                             tint: ParaKind.daily.tint)
                #if !os(macOS)
                noteToggle
                #endif
            }
            .padding(8)
            Divider()
            content
        }
        #if os(macOS)
        // 1.0: the Note/Schedule switch is a toolbar item on the Mac (the reviewer's point).
        .toolbar {
            ToolbarItem(placement: .primaryAction) { noteToggle }
        }
        #endif
        .onChange(of: model.selectedNotePath) { _, path in
            // Picking a note in the middle column means you want to read it.
            if path != nil { showsNote = true }
        }
    }

    private var noteToggle: some View {
        StateToggle(markName: "doc.text", title: "Note",
                    isOn: showsNote, tint: ParaKind.daily.tint) {
            showsNote.toggle()
        }
        .accessibilityIdentifier("calendar.noteToggle")
    }

    @ViewBuilder
    private var content: some View {
        if showsNote {
            if let path = model.selectedNotePath, model.note(at: path) != nil {
                NoteEditorView(path: path)
                    .id(path)
            } else {
                EmptyStateView(title: "No note for this day yet",
                               markName: "doc.text",
                               message: "Open or create the daily note from the list on the left, and it appears here.",
                               tint: ParaKind.daily.tint,
                               actionTitle: "Start this day\u{2019}s note",
                               action: { model.openDailyNote(for: model.selectedDate) },
                               actionIdentifier: "calendar.empty.startNote")
            }
        } else {
            DayScheduleView(day: model.selectedDate)
        }
    }
}

/// One thing that sits somewhere on the day: a calendar event, a time block of yours, or a
/// task with a time on it. Kept as one type so the timeline can lay them out together.
struct ScheduleItem: Identifiable {
    enum Kind: Equatable {
        case event
        case block(String)
        case task
    }

    var id: String
    var title: String
    var start: Date
    var end: Date
    var color: Color
    var kind: Kind
    var subtitle: String

    var isBlock: Bool { if case .block = kind { return true } else { return false } }
}

/// What the one sheet in the schedule is showing.
private enum ScheduleSheet: Identifiable {
    case new(Date?)
    case edit(TimeBlock)

    var id: String {
        switch self {
        case .new: return "new"
        case .edit(let block): return block.id
        }
    }
}

/// The day as a timeline: hours down the side, events and time blocks in place, a line for
/// now. Drop a task on an hour to block that hour for it.
struct DayScheduleView: View {
    @EnvironmentObject private var model: AppModel
    let day: DateOnly

    @State private var sheet: ScheduleSheet?

    private static let hourHeight: CGFloat = 46
    private static let gutter: CGFloat = 52
    private let calendar = Calendar.current

    var body: some View {
        let items = timedItems()
        let range = hourRange(items)
        VStack(spacing: 0) {
            #if !os(macOS)
            header
            Divider()
            #endif
            untimedStrip
            ScrollView {
                timeline(items: items, range: range)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
            }
        }
        #if os(macOS)
        // 1.0: **Block time** is a toolbar item on the Mac, beside the Note/Schedule switch; the
        // heading above already says Schedule, so the page's own header row is not drawn.
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                blockTimeButton
                    .labelStyle(.titleAndIcon)
            }
        }
        #endif
        .task(id: day) {
            await model.loadEvents(for: day)
            await model.loadTimeBlocks()
        }
        .sheet(item: $sheet) { kind in
            switch kind {
            case .new(let start):
                TimeBlockSheet(block: nil, day: day, start: start) { sheet = nil }
            case .edit(let block):
                TimeBlockSheet(block: block, day: day, start: nil) { sheet = nil }
            }
        }
    }

    // MARK: Pieces

    @ViewBuilder
    private var header: some View {
        HStack {
            Text("Schedule")
                .font(Txt.label.weight(.medium))
            Spacer()
            blockTimeButton
                .buttonStyle(.bordered)
                .tint(Theme.planBlockTint)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    private var blockTimeButton: some View {
        Button {
            sheet = .new(defaultStart())
        } label: {
            MarkLabel("Block time", "plus")
        }
        .help("Reserve a block of time on this day")
        .accessibilityIdentifier("calendar.blockTime")
    }

    /// All-day events and tasks due today without a time, so they are not lost off the clock.
    @ViewBuilder
    private var untimedStrip: some View {
        let chips = untimedChips()
        if !chips.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(chips) { chip in
                        HStack(spacing: 5) {
                            Circle().fill(chip.color).frame(width: 6, height: 6)
                            Text(chip.title).font(Txt.label).lineLimit(1)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.quaternary, in: Capsule())
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
            Divider()
        }
    }

    @ViewBuilder
    private func timeline(items: [ScheduleItem], range: ClosedRange<Int>) -> some View {
        let laidOut = lanes(for: items)
        GeometryReader { geometry in
            let width = max(80, geometry.size.width - Self.gutter)
            ZStack(alignment: .topLeading) {
                hourGrid(range: range, width: width)
                ForEach(laidOut) { placed in
                    ScheduleItemView(item: placed.item)
                        .frame(width: max(40, (width - 6) / CGFloat(placed.lanes)) - 4,
                               height: max(Self.shortestCard, height(of: placed.item)))
                        .offset(x: Self.gutter + (width - 6) / CGFloat(placed.lanes) * CGFloat(placed.lane),
                                y: offset(of: placed.item.start, in: range))
                        .onTapGesture { open(placed.item) }
                }
                // Build 180: the same component the planner draws, so the two cannot drift.
                // `range.upperBound` is the hour after the last one drawn, hence the -1.
                NowLine(isToday: day == .today(),
                        firstHour: range.lowerBound,
                        lastHour: range.upperBound - 1,
                        hourHeight: Self.hourHeight,
                        leading: Self.gutter)
            }
        }
        .frame(height: CGFloat(range.upperBound - range.lowerBound) * Self.hourHeight)
    }

    @ViewBuilder
    private func hourGrid(range: ClosedRange<Int>, width: CGFloat) -> some View {
        VStack(spacing: 0) {
            ForEach(range.lowerBound..<range.upperBound, id: \.self) { hour in
                HStack(alignment: .top, spacing: 0) {
                    Text(hourText(hour))
                        .font(Txt.listSecond)
                        .foregroundStyle(.faint)
                        .frame(width: Self.gutter - 6, alignment: .trailing)
                        .padding(.trailing, 6)
                        .offset(y: -5)
                    VStack(spacing: 0) {
                        Divider()
                        Spacer(minLength: 0)
                    }
                }
                .frame(height: Self.hourHeight)
                .contentShape(Rectangle())
                .acceptsTaskDrop { ref in blockTime(for: ref, at: hour) }
                .onTapGesture(count: 2) { sheet = .new(date(hour: hour)) }
            }
        }
    }

    // MARK: Data

    /// **Each item is drawn where it lies on this day** (build 276): `shown(_:_:)` cuts it with
    /// `EventDaySpan`, the same cut the Plan screen's Calendar lane and the widget use. An event
    /// that began at 23:00 yesterday starts at the top of today instead of at 23:00, and one that
    /// ends tomorrow ends at the bottom instead of running off the grid. **The subtitle keeps the
    /// real times**, because "23:00 to 02:00" is true of the event.
    private func timedItems() -> [ScheduleItem] {
        var items: [ScheduleItem] = []
        for event in model.events(on: day) where !event.isAllDay {
            if event.isTimeBlock, let block = model.timeBlocks.first(where: { $0.id == event.id }) {
                let cut = shown(block.start, block.end)
                items.append(ScheduleItem(id: block.id, title: block.title, start: cut.start, end: cut.end,
                                          color: SidebarSection.timeBlocks.tint, kind: .block(block.id),
                                          subtitle: timeText(block.start, block.end)))
            } else {
                let cut = shown(event.start, event.end)
                items.append(ScheduleItem(id: event.id, title: event.title, start: cut.start, end: cut.end,
                                          color: event.color, kind: .event,
                                          subtitle: timeText(event.start, event.end)))
            }
        }
        // **The same query as Plan and Start the day** (build 277, `timedTasks(on:)`), and the same
        // length: the task's own `~45m`, else half an hour. A task of 45 minutes was drawn as 30
        // here and as 45 on Plan, which is how two screens come to disagree about one task.
        for ref in model.index.timedTasks(on: day) {
            guard let start = ref.task.dueMoment(calendar: calendar) else { continue }
            let length = TimedTask.minutes(of: ref.task, usesTaskTimes: model.usesTaskTimes)
            let cut = shown(start, start.addingTimeInterval(Double(length) * 60))
            items.append(ScheduleItem(id: "task-\(ref.notePath)-\(ref.task.lineIndex)", title: ref.task.shownTitle,
                                      start: cut.start, end: cut.end,
                                      color: ParaKind.daily.tint, kind: .task, subtitle: ref.noteTitle))
        }
        return items.sorted { $0.start < $1.start }
    }

    /// The part of a stretch of time that lies on this day (build 276), as dates. A function
    /// returning a labelled pair rather than the Core type, so the callers stay short.
    private func shown(_ start: Date, _ end: Date) -> (start: Date, end: Date) {
        let cut = EventDaySpan(start: start, end: end, on: day, calendar: calendar)
        return (cut.start, cut.end)
    }

    private struct Chip: Identifiable {
        var id: String
        var title: String
        var color: Color
    }

    private func untimedChips() -> [Chip] {
        var chips: [Chip] = []
        for event in model.events(on: day) where event.isAllDay {
            chips.append(Chip(id: event.id, title: event.title, color: event.color))
        }
        for ref in model.index.openTasks(dueOn: day) where ref.task.dueTime == nil {
            chips.append(Chip(id: "\(ref.notePath)-\(ref.task.lineIndex)", title: ref.task.shownTitle, color: ParaKind.daily.tint))
        }
        return chips
    }

    /// The height a card is never drawn below, and the time that height stands for.
    private static let shortestCard: CGFloat = 18
    private static let shortestTime = TimeInterval((shortestCard + 2) / hourHeight * 3600)

    /// Overlapping items are put side by side: each one takes the first lane that is free. Two
    /// short ones close together overlap on screen though not by the clock (`ScheduleLanes`).
    private func lanes(for items: [ScheduleItem]) -> [PlacedItem] {
        let places = ScheduleLanes.places(for: items.map { ($0.start, $0.end) }, shortest: Self.shortestTime)
        return zip(items, places).map { PlacedItem(item: $0, lane: $1.lane, lanes: $1.lanes) }
    }

    private func hourRange(_ items: [ScheduleItem]) -> ClosedRange<Int> {
        var low = 7
        var high = 19
        for item in items {
            low = min(low, calendar.component(.hour, from: item.start))
            high = max(high, hourAfter(item.end))
        }
        return max(0, low - 1)...min(24, max(high, low + 6))
    }

    /// The hour after the one an item ends in. An item cut at the end of the day ends at the
    /// next midnight (build 276), whose clock reads 00:00 and would draw the day only as far
    /// as the hour after midnight; on another day than this one it is the last hour, 24.
    private func hourAfter(_ end: Date) -> Int {
        if let first = day.date(calendar: calendar), !calendar.isDate(end, inSameDayAs: first) {
            return 24
        }
        return calendar.component(.hour, from: end) + 1
    }

    // MARK: Geometry

    private func offset(of date: Date, in range: ClosedRange<Int>) -> CGFloat {
        let minutes = CGFloat(calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date))
        return (minutes - CGFloat(range.lowerBound * 60)) / 60 * Self.hourHeight
    }

    private func height(of item: ScheduleItem) -> CGFloat {
        CGFloat(item.end.timeIntervalSince(item.start) / 3600) * Self.hourHeight - 2
    }

    // MARK: Actions

    private func open(_ item: ScheduleItem) {
        switch item.kind {
        case .block(let id):
            if let block = model.timeBlocks.first(where: { $0.id == id }) { sheet = .edit(block) }
        case .event:
            if let event = model.events(on: day).first(where: { $0.id == item.id }) { model.openInCalendar(event) }
        case .task:
            break
        }
    }

    private func blockTime(for ref: TaskRef, at hour: Int) {
        guard let start = date(hour: hour) else { return }
        let notes = "From [[\(ref.noteTitle)]]"
        Task {
            await model.saveTimeBlock(replacing: nil, title: ref.task.title, start: start,
                                      end: start.addingTimeInterval(3600), notes: notes, calendarID: nil)
        }
    }

    private func date(hour: Int) -> Date? {
        guard let base = day.date(calendar: calendar) else { return nil }
        return calendar.date(bySettingHour: min(23, hour), minute: 0, second: 0, of: base)
    }

    private func defaultStart() -> Date? {
        day == .today() ? date(hour: calendar.component(.hour, from: Date()) + 1) : date(hour: 9)
    }

    // MARK: Text

    private func hourText(_ hour: Int) -> String {
        // 24 hours, whatever the device's region says (`DayWords`).
        String(format: "%02d:00", hour % 24)
    }

    private func timeText(_ start: Date, _ end: Date) -> String {
        "\(DayWords.time(start, calendar: calendar))–\(DayWords.time(end, calendar: calendar))"
    }
}

/// An item with the lane it was given, so overlapping things sit side by side.
struct PlacedItem: Identifiable {
    var item: ScheduleItem
    var lane: Int
    var lanes: Int

    var id: String { item.id }
}

/// One block drawn on the timeline.
struct ScheduleItemView: View {
    let item: ScheduleItem

    var body: some View {
        HStack(alignment: .top, spacing: 5) {
            RoundedRectangle(cornerRadius: 2)
                .fill(item.color)
                .frame(width: 3)
            VStack(alignment: .leading, spacing: 1) {
                Text(item.title)
                    .font(Txt.label.weight(item.isBlock ? .semibold : .regular))
                    .lineLimit(2)
                Text(item.subtitle)
                    .font(Txt.listSecond)
                    .foregroundStyle(.soft)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 3)
        .padding(.horizontal, 5)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(item.color.opacity(item.isBlock ? 0.22 : 0.12), in: RoundedRectangle(cornerRadius: 5))
        .overlay {
            RoundedRectangle(cornerRadius: 5)
                .strokeBorder(item.color.opacity(item.isBlock ? 0.55 : 0.25), lineWidth: 1)
        }
        .contentShape(Rectangle())
        .help(item.title + " · " + item.subtitle)
    }
}

/// Create or change one time block, from the schedule.
struct TimeBlockSheet: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    let block: TimeBlock?
    let day: DateOnly
    let start: Date?
    let done: () -> Void

    @State private var title = ""
    @State private var startDate = Date()
    @State private var minutes = 60
    @State private var notes = ""
    @State private var calendarID: String?
    @State private var saving = false
    /// Build 433: the calendars' list is open, so Escape and Return wait for it.
    @State private var listOpen = false
    /// Why the last press of Save wrote nothing.
    @State private var problem: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(block == nil ? "New time block" : "Time block")
                .font(Txt.listTitle)
            Form {
                // Build 430: a name at the left and a box that is seen, also on the Mac.
                LabeledContent("Title") {
                    TextField("Title", text: $title, prompt: Text("Write the report"))
                        .labelsHidden()
                        .multilineTextAlignment(.leading)
                        .textFieldStyle(.seen)
                }
                DatePicker("Starts", selection: $startDate)
                Picker("Length", selection: $minutes) {
                    ForEach([15, 30, 45, 60, 90, 120, 180, 240], id: \.self) { value in
                        Text(lengthLabel(value)).tag(value)
                    }
                }
                CalendarPick(title: "Calendar", calendars: model.calendars.filter(\.isWritable),
                             noneLabel: "Default", key: "timeblock.calendar", calendarID: $calendarID)
                LabeledContent("Notes") {
                    TextField("Notes", text: $notes, prompt: Text("Anything to remember"), axis: .vertical)
                        .lineLimit(2...4)
                        .labelsHidden()
                        .multilineTextAlignment(.leading)
                        .textFieldStyle(.seen)
                }
            }
            .formStyle(.grouped)
            if let problem {
                Text(problem)
                    .font(Txt.label)
                    .foregroundStyle(Theme.attention.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("timeblock.problem")
            }
            HStack {
                if let block {
                    Button("Remove", role: .destructive) {
                        saving = true
                        Task {
                            await model.deleteTimeBlock(block)
                            finish()
                        }
                    }
                    .disabled(saving)
                }
                Spacer()
                Button("Cancel") { if !listOpen { finish() } }
                    .keyboardShortcut(.cancelAction)
                    .quietSheetButton()
                    .disabled(saving)
                Button(block == nil ? "Add" : "Save") { if !listOpen { save() } }
                    .buttonStyle(.filled(Theme.planBlockTint))
                    .keyboardShortcut(.defaultAction)
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || saving)
            }
        }
        .hearsOpenLists($listOpen)
        .padding(16)
        .frame(minWidth: 380, minHeight: 380)
        // With words in it, only Cancel closes this.
        .interactiveDismissDisabled(saving || title != (block?.title ?? "") || notes != (block?.notes ?? ""))
        .onAppear(perform: load)
    }

    private func lengthLabel(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) min" }
        let hours = minutes / 60
        let rest = minutes % 60
        return rest == 0 ? "\(hours) h" : "\(hours) h \(rest) min"
    }

    private func load() {
        if let block {
            title = block.title
            startDate = block.start
            minutes = max(5, Int(block.end.timeIntervalSince(block.start) / 60))
            notes = block.notes
            calendarID = block.calendarID
        } else {
            startDate = start ?? day.date() ?? Date()
        }
    }

    private func save() {
        saving = true
        problem = nil
        let end = startDate.addingTimeInterval(TimeInterval(minutes * 60))
        Task {
            if await model.saveTimeBlock(replacing: block, title: title, start: startDate, end: end,
                                         notes: notes, calendarID: calendarID) {
                finish()
            } else {
                // Audit finding 48: not saved, so the sheet stays with everything in it and says
                // why. The app's own message would stand behind the sheet.
                saving = false
                problem = "Not saved. " + (model.errorMessage ?? "Try again.")
                model.errorMessage = nil
            }
        }
    }

    private func finish() {
        saving = false
        done()
        dismiss()
    }
}
