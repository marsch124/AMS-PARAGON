import SwiftUI
import ParagonCore

/// Step 8 of the Weekly review, **Look back at the week** (build 263). He chose it from the
/// plan page (https://claude.ai/artifact/RyZxairjYDdB7KoxiuGZ3S): the week's goal, the tasks
/// finished each day, the lines written in **Close the day**, the time on the focus timer, the
/// projects that ended, and what the work served. Every part of it was already in his notes;
/// the evening lines in particular were saved and never shown again.
///
/// `WeekLook` (Core, tested) decides every number; this only draws them.
///
/// **No row here carries a `.tag`.** The review's `List` has a selection, and these rows hold
/// buttons of their own — the arrows, a day's line, an ended project. A tagged row would take
/// their click (builds 71–74), and an untagged one also never takes the selection fill, so the
/// explicit colours below stay readable (build 201).
///
/// **Build 266: the heading names the week the step shows.** It said "8. Look back at the
/// week" while, on a Monday, the summary above it said "9 tasks finished in the last 7 days" —
/// and he could not tell which week the step was about. It now says "8. Look back at last week"
/// (or "this week", or "week 41"), through `WeekLook.weekName`, the one place a week is named
/// in a sentence (build 264), and it follows the arrows. The step folds like every other part
/// of the review; folded, nothing below the heading is worked out at all.
struct WeekLookStep: View {
    @EnvironmentObject private var model: AppModel
    /// The week the arrows chose, or nil for the one `WeekLook.weekToShow(today:)` picks. Kept
    /// by `ReviewView`, whose state is certain to outlive a scroll of the list.
    @Binding var chosenWeek: WeekRef?
    /// Whether the step is open. `ReviewView` keeps it with every other part of the review in
    /// one stored string, so **Open all** and this heading can never disagree.
    @Binding var isOpen: Bool

    private var thisWeek: WeekRef { WeekRef(containing: DateOnly.today()) }
    /// Worked out each time, so a Mac left open from Tuesday to Wednesday moves on by itself.
    private var shownWeek: WeekRef { chosenWeek ?? WeekLook.weekToShow(today: DateOnly.today()) }
    /// "this week" or "that week", for every sentence that names the week shown. On Monday and
    /// Tuesday the step opens on last week, and a sentence saying "this week" about it would
    /// contradict the heading above it (review of 263).
    private var weekWords: String { shownWeek == thisWeek ? "this week" : "that week" }

    /// "8. Look back at last week" — the week shown, named the way step 9 and **Calendar ›
    /// Week** name a week, so it changes with the arrows.
    private var heading: String {
        "8. Look back at " + WeekLook.weekName(shownWeek, today: DateOnly.today())
    }

    var body: some View {
        Section {
            if isOpen {
                content(model.index.weekLook(for: shownWeek))
            }
        } header: {
            ReviewPartHeading(title: heading, isOpen: $isOpen, part: "8")
        } footer: {
            if isOpen {
                Text("A day's line opens that day's note. The arrows show earlier weeks. **How was the week?** keeps one line about the week in that week's note.")
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// The step's rows. A function, so the week is only worked out while the step is open; the
    /// rows are each their own row in the list, as they were when they sat in the body.
    @ViewBuilder
    private func content(_ look: WeekLook) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            weekBar
            goalBox(look.goal)
            WeekDayBars(look: look)
            finishedLine(look)
        }
        .padding(.vertical, 4)

        if eveningLines(look).isEmpty {
            Text("No evening lines \(weekWords). **Close the day** writes them.")
                .font(Txt.label)
                .foregroundStyle(.soft)
        } else {
            ForEach(eveningLines(look)) { line in
                EveningLineRow(line: line)
            }
        }

        // **Build 272: How was the week?** Under the days' lines, one for the week itself. It
        // belongs to the week shown, so pressing ‹ gives it the older week's note.
        WeekLineBox(week: shownWeek, line: look.line)
            .padding(.vertical, 4)

        let went = model.whereTimeWent(for: shownWeek)
        VStack(alignment: .leading, spacing: 8) {
            timerLine(look, went: went)
            // Build 409: the week's clock time per area, and each weekly time goal.
            // Build 410 (H3): worked out once with the time count, not here on every redraw.
            WhereTimeWentBox(went: went,
                             weekWords: weekWords, showsGoals: shownWeek == thisWeek,
                             stillCounting: model.timeSpentStillCounting || !model.timeSpentRead)
            ForEach(look.endedProjects) { project in
                EndedProjectRow(project: project, weekWords: weekWords)
            }
            if !look.finished.isEmpty {
                SectionLabel(title: "What it served", tint: SidebarSection.review.tint)
                    .padding(.top, 4)
                ForEach(servedShown(look)) { served in
                    ServedRow(served: served)
                }
                if let more = servedMore(look) {
                    Text(more)
                        .font(Txt.value)
                        .foregroundStyle(.soft)
                }
            }
        }
        .padding(.vertical, 4)

        // Build 100's rule: a note not yet on this device must never read as a quiet week.
        if !model.notesWaitingForCloud.isEmpty {
            MarkLabel(cloudText, "icloud", text: .body)
                .font(Txt.value)
                .foregroundStyle(Theme.attention.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: The parts

    private var weekBar: some View {
        HStack(spacing: 8) {
            Button {
                chosenWeek = shownWeek.adding(weeks: -1)
            } label: {
                MarkImage("chevron.left", size: Marks.tap)
                    .frame(width: 30, height: 28)
                    .contentShape(Rectangle())
            }
            // Borderless, or on the phone a press anywhere in the row would press every
            // button in it.
            .buttonStyle(.borderless)
            .accessibilityLabel("Earlier week")
            .accessibilityIdentifier("review.lookBack.earlier")

            Text(DayWords.weekSpan(shownWeek))
                .font(Txt.value.weight(.semibold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(maxWidth: .infinity)
                .accessibilityLabel(DayWords.weekSpan(shownWeek))
                .accessibilityIdentifier("review.lookBack")

            Button {
                chosenWeek = shownWeek.adding(weeks: 1)
            } label: {
                MarkImage("chevron.right", size: Marks.tap)
                    .frame(width: 30, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            // Nothing has happened yet in a week to come.
            .disabled(shownWeek.monday >= thisWeek.monday)
            .accessibilityLabel("Later week")
            .accessibilityIdentifier("review.lookBack.later")
        }
    }

    /// The goal written for the week, in the gold of the goal box it was written in, or a
    /// dashed grey box saying none was — the two states `WeekGoalBox` already draws. While the
    /// week's own note is still coming from iCloud it says that instead, in orange: "no goal"
    /// is not something this device can know yet (build 100's rule, review of 263).
    private func goalBox(_ goal: String?) -> some View {
        let tint = ParaKind.goal.tint
        let waiting = goal == nil && model.weeklyNoteIsWaitingForCloud(shownWeek)
        let missing = waiting ? "The week's note is still coming from iCloud."
                              : "No goal was written for \(weekWords)."
        return VStack(alignment: .leading, spacing: 2) {
            // Named as Calendar › Week names it ("Goal for last week"), so the two boxes never call
            // one week by two names; the sentences below keep "that week" (review of 264).
            Text(WeekLook.goalTitle(for: shownWeek, today: DateOnly.today()))
                .font(Txt.listSecond.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(goal == nil ? Color.secondary : tint.ink)
            Text(goal ?? missing)
                .font(goal == nil ? .callout : .callout.weight(.semibold))
                .foregroundStyle(goal != nil ? Color.primary : (waiting ? Theme.attention.ink : Color.secondary))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(RoundedRectangle(cornerRadius: 10).fill(goal == nil ? Color.clear : tint.opacity(0.10)))
        .overlay(GoalBoxBorder(isSet: goal != nil, tint: tint))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("review.lookBack.goal")
    }

    @ViewBuilder
    private func finishedLine(_ look: WeekLook) -> some View {
        if let text = look.finishedText {
            CountPill(text: text, markName: "checkmark.circle", tint: .green)
        } else {
            Text("No task was ticked off \(weekWords)")
                .font(Txt.label)
                .foregroundStyle(.soft)
        }
    }

    /// Review of 410: once the time count has landed, the line says the same total the rows of
    /// Where my time went add up to (one count); before that, the week's own figure.
    private func timerLine(_ look: WeekLook, went: WhereTimeWent) -> some View {
        let words = model.timeSpentRead
            ? (went.total > 0 ? "\(TaskTime.total(went.total)) on the focus timer" : nil)
            : look.workedText
        return MarkLabel(words ?? "The focus timer was not used \(weekWords).", "timer", text: .body)
            .font(Txt.value)
            .foregroundStyle(words == nil ? Color.secondary : Color.primary)
    }

    // MARK: Worked out, never in the body (build 58)

    /// The days with an evening line, and the days whose note is still coming from iCloud —
    /// those say so rather than look like an evening with nothing written.
    private func eveningLines(_ look: WeekLook) -> [EveningLine] {
        look.days.compactMap { record -> EveningLine? in
            let text = record.lookingBack
                .split(whereSeparator: \.isNewline)
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
                .joined(separator: " ")
            if !text.isEmpty {
                return EveningLine(day: record.day, text: text, path: record.dailyNotePath, waiting: false)
            }
            if model.dailyNoteIsWaitingForCloud(record.day) {
                return EveningLine(day: record.day, text: "Still coming from iCloud", path: nil, waiting: true)
            }
            return nil
        }
    }

    /// What the week's work served, with the days' own notes as one row: a week of tasks ticked
    /// in daily notes would otherwise be seven rows of dates pushing the goals out of the six
    /// shown (review of 263). `ServedCount.mergingDailyNotes` (Core, tested) decides it.
    private func served(_ look: WeekLook) -> [ServedCount] {
        ServedCount.mergingDailyNotes(model.index.servedCounts(of: look.finished))
    }

    /// At most six: the point is where the week went, not a second list of everything.
    private func servedShown(_ look: WeekLook) -> [ServedCount] {
        Array(served(look).prefix(6))
    }

    private func servedMore(_ look: WeekLook) -> String? {
        let left = served(look).count - 6
        return left > 0 ? "\u{2026}and \(left) more" : nil
    }

    private var cloudText: String {
        let count = model.notesWaitingForCloud.count
        let notes = count == 1 ? "1 note is" : "\(count) notes are"
        return "\(notes) still coming from iCloud, so these numbers may still grow."
    }
}

/// **How was the week?** (build 272), the box under the evening lines in step 8. He said yes
/// on the plan page (https://claude.ai/artifact/RyZxairjYDdB7KoxiuGZ3S, question 3): the words
/// go into that week's note under `## Looking back`, the heading **Close the day** uses for a
/// day, and not under the template's own `## Review`, whose two questions then can never be
/// taken for his words.
///
/// Edited in place like the goal box in step 9 and **Calendar › Week**: press it, write, press
/// **Done**. `DayLog` (Core, tested) owns the section, `AppModel.saveLookingBack(_:forWeek:
/// shown:)` the three rules of writing it.
///
/// - **It belongs to the week shown.** Press ‹ and it is that older week's note; a half-typed
///   line is dropped when the week changes.
/// - **Empty words take the heading away again**, and make no weekly note when there is none.
/// - **While the week's note is still coming from iCloud** the box says so in orange and cannot
///   be pressed: "nothing written" is not something this device knows yet (build 100). A write
///   that fails after the box was opened keeps it open with his words and the reason in it
///   (builds 238, 261).
///
/// Untagged, like every row in the step (builds 71 to 74): it holds buttons of its own. The
/// buttons in the editor are `.borderless`, or on the phone one press would press them all.
struct WeekLineBox: View {
    @EnvironmentObject private var model: AppModel
    let week: WeekRef
    /// What the week's note holds now: `WeekLook.line`.
    let line: String
    @State private var editing = false
    @State private var draft = ""
    /// What the box showed when typing began. `saveLookingBack` keeps a line on file that this
    /// did not hold, instead of replacing it unseen (build 261's rule, `DayLog.words`).
    @State private var shown = ""
    /// Why the words could not be written, shown in the box beside them.
    @State private var problem: String?
    @FocusState private var focused: Bool

    /// Written out: a struct with `private @State` properties does not offer its memberwise
    /// initializer to other files (build 229).
    init(week: WeekRef, line: String) {
        self.week = week
        self.line = line
    }

    private static let title = "How was the week?"
    /// The review's own indigo (teal until build 395): looking back is the review's idea (build 223).
    private var tint: Color { SidebarSection.review.tint }
    private var hasLine: Bool { !line.isEmpty }
    /// The week's note is on its way from iCloud, so an empty line is not known to be empty.
    private var waiting: Bool { !hasLine && model.weeklyNoteIsWaitingForCloud(week) }
    /// "last week", "this week", "week 41": the one place a week is named (build 264).
    private var weekName: String { WeekLook.weekName(week, today: DateOnly.today()) }

    private var restingText: String {
        if hasLine { return line }
        if waiting { return "The week's note is still coming from iCloud." }
        return "No line about \(weekName) yet."
    }

    /// One sentence for a screen reader and for the screen test, on both platforms (builds 196,
    /// 253).
    private var spoken: String {
        let what = hasLine ? line : (waiting ? "still coming from iCloud" : "not written yet")
        return Self.title + ": " + what
    }

    var body: some View {
        Group {
            if editing {
                editor
            } else {
                resting
            }
        }
        // A different week is a different note: never carry half-typed words across.
        .onChange(of: week) { _, _ in
            editing = false
            problem = nil
        }
    }

    private var resting: some View {
        Button {
            draft = line
            shown = line
            problem = nil
            editing = true
            DispatchQueue.main.async { focused = true }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(Self.title)
                    .font(Txt.listSecond.weight(.semibold))
                    .textCase(.uppercase)
                    .foregroundStyle(hasLine ? tint.ink : Color.secondary)
                Text(restingText)
                    .font(hasLine ? .callout.weight(.semibold) : .callout)
                    .foregroundStyle(hasLine ? Color.primary : (waiting ? Theme.attention.ink : Color.secondary))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 10).fill(hasLine ? tint.opacity(0.10) : Color.clear))
            .overlay(GoalBoxBorder(isSet: hasLine, tint: tint))
            .contentShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .disabled(waiting)
        .accessibilityLabel(spoken)
        .accessibilityIdentifier("review.weekLine")
        // Round 9 (build 316): no hover tip while the box is empty; its own words say the same.
        .help(hasLine ? "Changes the line about the week" : "")
    }

    /// **Cancel and Done sit above the field, in the heading's own line**, not below it: with
    /// the keyboard up on the phone the field is what the list scrolls into view, and a button
    /// under it can end up beneath the keyboard (build 231).
    private var editor: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(Self.title)
                    .font(Txt.listSecond.weight(.semibold))
                    .textCase(.uppercase)
                    .foregroundStyle(tint.ink)
                    .lineLimit(1)
                    .layoutPriority(-1)
                Spacer(minLength: 8)
                Button("Cancel") {
                    editing = false
                    problem = nil
                }
                .buttonStyle(.borderless)
                .fixedSize()
                .accessibilityIdentifier("review.weekLine.cancel")
                Button("Done", action: save)
                    .buttonStyle(.borderless)
                    .fontWeight(.semibold)
                    .fixedSize()
                    .accessibilityIdentifier("review.weekLine.done")
            }
            TextField("One line, if you feel like it", text: $draft, axis: .vertical)
                .lineLimit(1...5)
                .textFieldStyle(.plain)
                .focused($focused)
                .submitLabel(.done)
                .onSubmit(save)
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color.secondary.opacity(0.08)))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.secondary.opacity(0.35)))
                .accessibilityIdentifier("review.weekLine.field")
            Text("Goes into the note for \(weekName), under **Looking back**.")
                .font(Txt.listSecond)
                .foregroundStyle(.soft)
                .fixedSize(horizontal: false, vertical: true)
            if let problem {
                Text(problem)
                    .font(Txt.label)
                    .foregroundStyle(Theme.attention.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// **Done saves; Cancel does not.** When the words cannot be written the box stays open
    /// with them and says why (build 261): the week's note may be on its way from iCloud, and
    /// closing would throw them away.
    private func save() {
        if let reason = model.saveLookingBack(draft, forWeek: week, shown: shown) {
            problem = reason
        } else {
            problem = nil
            editing = false
        }
    }
}

/// Step 9 of the Weekly review, **Write the goal for …** (build 264): the week's goal box, for
/// the week you are about to work in (`WeekLook.goalWeek`, Core, tested). **The same
/// `WeekGoalBox` as Calendar › Week**, not a copy, so the two can never disagree about what the
/// goal is or how it is written (build 168). It does not follow step 8's arrows: looking at an
/// old week must not move what you are about to plan.
struct WeekGoalStep: View {
    /// Not read, but watched: it is what makes the body run again when the model publishes —
    /// at midnight among other times — so a review left open from Tuesday to Wednesday moves on
    /// to next week like step 8 does. A view with nothing to watch is drawn once (review of 264).
    @EnvironmentObject private var model: AppModel
    /// Whether the step is open, kept by `ReviewView` with the rest of the review (build 266).
    @Binding var isOpen: Bool

    var body: some View {
        let today = DateOnly.today()
        let week = WeekLook.goalWeek(today: today)
        Section {
            if isOpen {
                WeekGoalBox(week: week, identifier: "review.nextGoal", divided: false)
                    .padding(.vertical, 4)
                    // The field's **Cancel** and **Done** sit in one List row: borderless, or on the
                    // phone one press would press both. The box's own button keeps its `.plain`.
                    .buttonStyle(.borderless)
            }
        } header: {
            ReviewPartHeading(title: "9. Write the goal for \(WeekLook.weekName(week, today: today))",
                              isOpen: $isOpen, part: "9")
        } footer: {
            if isOpen {
                Text("It is shown on **Today** during that week, and at the top of **Calendar \u{203A} Week**.")
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// One evening's line, or a day still on its way from iCloud.
struct EveningLine: Identifiable {
    let day: DateOnly
    let text: String
    let path: String?
    let waiting: Bool

    var id: DateOnly { day }
}

/// The day's short name and what was written that evening. Pressing it opens that day's note
/// **without leaving the review** (build 135): on the Mac in the third column beside the
/// list, on the phone one screen deeper with the back arrow returning here.
private struct EveningLineRow: View {
    @EnvironmentObject private var model: AppModel
    let line: EveningLine

    var body: some View {
        Button {
            if let path = line.path {
                model.show(section: .review, notePath: path)
            }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(dayName)
                    .font(Txt.label.weight(.semibold))
                    .foregroundStyle(.soft)
                    .frame(width: 36, alignment: .leading)
                if line.waiting {
                    MarkLabel(line.text, "icloud", text: .body)
                        .font(Txt.value)
                        .foregroundStyle(Theme.attention.ink)
                } else {
                    Text(line.text)
                        .font(Txt.value)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(4)
                }
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(line.path == nil)
        .accessibilityIdentifier("review.lookBack.evening.\(line.day.description)")
    }

    private var dayName: String {
        DayWords.shortWeekday(line.day)
    }
}

/// "Ended this week: Fix the bike · Done", in the ending's own symbol and colour (build 165).
/// "that week" when the step shows an earlier one. Pressing it opens the project, staying in
/// the review.
private struct EndedProjectRow: View {
    @EnvironmentObject private var model: AppModel
    let project: EndedProject
    let weekWords: String

    var body: some View {
        Button {
            model.show(section: .review, notePath: project.path)
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                MarkImage(project.status.markName)
                    .foregroundStyle(project.status.tint(onNote: ParaKind.project.tint))
                    .frame(width: 18)
                Text("Ended \(weekWords):")
                    .foregroundStyle(.soft)
                Text(project.title)
                    .fontWeight(.medium)
                    .lineLimit(2)
                Text("\u{00B7} \(project.status.label)")
                    .foregroundStyle(project.status.tint(onNote: ParaKind.project.tint))
                Spacer(minLength: 0)
            }
            .font(Txt.value)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("review.lookBack.ended.\(project.path)")
    }
}

/// Seven columns, Monday to Sunday: the tasks finished that day as a green bar, the count above
/// it. **A day with none shows "–", never "0"** (build 141), a day still to come shows nothing
/// at all, and a day whose note is still coming from iCloud shows the cloud — "none" would be a
/// claim this device cannot make.
private struct WeekDayBars: View {
    @EnvironmentObject private var model: AppModel
    let look: WeekLook

    private let barArea: CGFloat = 40

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(look.days) { record in
                column(record)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("review.lookBack.days")
    }

    private func column(_ record: DayRecord) -> some View {
        let count = record.finished.count
        let future = record.day > DateOnly.today()
        let waiting = model.dailyNoteIsWaitingForCloud(record.day)
        return VStack(spacing: 3) {
            HStack(spacing: 1) {
                if waiting {
                    MarkImage("icloud")
                        .foregroundStyle(Theme.attention.ink)
                }
                Text(countText(count, future: future, waiting: waiting))
                    .monospacedDigit()
                    .foregroundStyle(count == 0 ? Color.secondary : Color.primary)
            }
            .font(Txt.listSecond.weight(.semibold))
            RoundedRectangle(cornerRadius: 3)
                .fill(barFill(count, future: future, waiting: waiting))
                .frame(height: barHeight(count))
                .frame(height: barArea, alignment: .bottom)
            Text(dayName(record.day))
                .font(Txt.listSecond)
                .foregroundStyle(.soft)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(record, count: count, future: future, waiting: waiting))
    }

    /// A day still to come, or one still coming from iCloud with nothing counted, draws no dash
    /// and no grey line: both are what "none" looks like, and neither day can say that.
    private func countText(_ count: Int, future: Bool, waiting: Bool) -> String {
        if future || (waiting && count == 0) { return " " }
        return count == 0 ? "\u{2013}" : "\(count)"
    }

    private func barHeight(_ count: Int) -> CGFloat {
        guard count > 0 else { return 2 }
        return max(4, barArea * CGFloat(count) / CGFloat(look.biggest))
    }

    private func barFill(_ count: Int, future: Bool, waiting: Bool) -> Color {
        if future || (waiting && count == 0) { return Color.clear }
        return count == 0 ? Color.secondary.opacity(0.25) : Color.green.opacity(0.85)
    }

    private func dayName(_ day: DateOnly) -> String {
        DayWords.shortWeekday(day)
    }

    private func spoken(_ record: DayRecord, count: Int, future: Bool, waiting: Bool) -> String {
        let name = DayWords.weekday(record.day)
        if future { return "\(name): still to come" }
        if waiting && count == 0 { return "\(name): still coming from iCloud" }
        switch count {
        case 0: return "\(name): no task finished"
        case 1: return "\(name): 1 task finished"
        default: return "\(name): \(count) tasks finished"
        }
    }
}

/// The goal box's frame: solid gold when a goal is written, dashed grey when not — the
/// language of build 142, the same two states `WeekGoalBox` draws.
private struct GoalBoxBorder: View {
    let isSet: Bool
    let tint: Color

    var body: some View {
        if isSet {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(tint.opacity(0.6), lineWidth: 1.2)
        } else {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Color.secondary.opacity(0.5), style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
        }
    }
}


/// Build 409: **Where my time went** — his pick 6b of build 408. The focus clock's time of the
/// week shown, per area at the top (an area under another counts in its parent), most first, as
/// bars in the area colour; then what went into no area; then every weekly time goal against its
/// hours. A row opens its note. Nothing at all in a week the clock was not used and no goal is set.
struct WhereTimeWentBox: View {
    @EnvironmentObject private var model: AppModel
    let went: WhereTimeWent
    let weekWords: String
    /// Review of 409: goals are today's, so they are only measured against this week.
    let showsGoals: Bool
    /// Review of 409: while the time is still being added up (just after a change, or while
    /// daily notes come from iCloud) the box says so, so a low figure never looks final.
    let stillCounting: Bool

    var body: some View {
        if !went.areas.isEmpty || went.outside > 0 || went.outsideLastWeek > 0 || (showsGoals && !went.goals.isEmpty) {
            VStack(alignment: .leading, spacing: 6) {
                SectionLabel(title: "Where my time went", tint: ParaKind.area.tint)
                    .padding(.top, 4)
                let most = max(1, went.areas.map(\.minutes).max() ?? 1, went.outside)
                ForEach(went.areas) { row in
                    Button { open(row) } label: {
                        bar(row.title, minutes: row.minutes, lastWeek: row.lastWeek,
                            share: Double(row.minutes) / Double(most), tint: ParaKind.area.tint)
                    }
                    .buttonStyle(.borderless)
                    .accessibilityIdentifier("review.timeWent.\(row.title)")
                }
                if went.outside > 0 || went.outsideLastWeek > 0 {
                    bar("Not in an area", minutes: went.outside, lastWeek: went.outsideLastWeek,
                        share: Double(went.outside) / Double(most), tint: Color.secondary)
                        .accessibilityIdentifier("review.timeWent.outside")
                }
                if !went.hasTimeThisWeek {
                    Text("The clock was not used \(weekWords).")
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                }
                if stillCounting {
                    Text("Still counting \u{2014} notes are being read.")
                        .font(Txt.label)
                        .foregroundStyle(Theme.attention.ink)
                }
                if showsGoals && !went.goals.isEmpty {
                    Text("Weekly time goals")
                        .font(Txt.label.weight(.semibold))
                        .foregroundStyle(.soft)
                        .padding(.top, 4)
                    ForEach(went.goals) { row in
                        // The id on the label: a Button hides the ids of what it holds (SwiftUI trap).
                        Button { open(row) } label: {
                            goalRow(row).accessibilityIdentifier("review.timeGoal.\(row.title)")
                        }
                        .buttonStyle(.borderless)
                    }
                }
            }
            .accessibilityIdentifier("review.timeWent")
        }
    }

    private func open(_ row: WhereTimeWent.Row) {
        model.show(section: .review, notePath: row.path)
    }

    /// "Home ▬▬▬▬▬ 3 h 20 min ↑" over "last week 2 h" — name, bar, hours, and (build 410, his
    /// pick 1) an arrow against the week before: up = more, down = less, none = the same.
    private func bar(_ title: String, minutes: Int, lastWeek: Int, share: Double, tint: Color) -> some View {
        let change = WhereTimeWent.Change(now: minutes, before: lastWeek)
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title)
                .font(Txt.value)
                .foregroundStyle(Color.primary)
                .lineLimit(1)
                .frame(width: 130, alignment: .leading)
            GeometryReader { proxy in
                Capsule().fill(tint)
                    .frame(width: minutes > 0 ? max(4, proxy.size.width * share) : 0, height: 8)
                    .frame(maxHeight: .infinity, alignment: .center)
            }
            .frame(height: 12)
            VStack(alignment: .trailing, spacing: 0) {
                HStack(spacing: 3) {
                    Text(TimeSpent.words(minutes: minutes))
                        .font(Txt.value.monospacedDigit())
                        .foregroundStyle(.secondary)
                    ChangeArrow(change: change)
                }
                Text(WhereTimeWent.lastWeekWords(lastWeek, shownIsThisWeek: showsGoals))
                    .font(Txt.label)
                    .foregroundStyle(.soft)
            }
            .fixedSize()
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(change == .more ? "more than before" : (change == .less ? "less than before" : "the same as before"))
    }

    /// "Garden shed · 2 h 10 min of 5 h" — a tick in place of the stopwatch once reached, in the
    /// note's own colour (green is already Projects).
    private func goalRow(_ row: WhereTimeWent.Row) -> some View {
        let goal = row.goal ?? 1
        let reached = row.minutes >= goal
        return HStack(spacing: 8) {
            // Build 424: the timer mark is copper everywhere; the tick keeps the note's colour.
            MarkImage(reached ? "checkmark.circle" : "timer", size: 17)
                .foregroundStyle(reached ? row.kind.tint : Theme.planBlockTint)
            Text(row.title)
                .font(Txt.value)
                .foregroundStyle(Color.primary)
                .lineLimit(1)
            Spacer(minLength: 8)
            Text("\(TimeSpent.words(minutes: row.minutes)) of \(TimeSpent.words(minutes: goal))")
                .font(Txt.value.monospacedDigit())
                .foregroundStyle(reached ? Color.primary : .secondary)
                .fixedSize()
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Build 410: the arrow beside an area's hours in **Where my time went** — up = more time than
/// the week before, down = less; the same hours get an "=" so every row says something. The
/// app's own hand-drawn down arrow, turned round for up; in the row's soft grey, since more or
/// less time is neither good nor bad by itself.
struct ChangeArrow: View {
    let change: WhereTimeWent.Change

    var body: some View {
        Group {
            switch change {
            case .more: MarkImage("arrow.down", size: 13).rotationEffect(.degrees(180))
            case .less: MarkImage("arrow.down", size: 13)
            case .same: Text("=").font(Txt.label.weight(.semibold))
            }
        }
        .foregroundStyle(.secondary)
        .frame(width: 14)
        .accessibilityHidden(true)
    }
}
