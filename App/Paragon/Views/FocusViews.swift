import SwiftUI
import ParagonCore
#if os(iOS)
import UIKit
#endif

/// False where no `FocusBar` is drawn: the **Start the day** and **Close the day** sheets and the
/// Mac's separate **Plan the day** window. **Focus on this** is left out there, because a clock
/// started where its bar cannot be seen would run unseen (build 256's review). Read where the
/// rows are built and handed down, never inside a context menu.
private struct FocusBarShownKey: EnvironmentKey {
    static let defaultValue = true
}

extension EnvironmentValues {
    var focusBarShown: Bool {
        get { self[FocusBarShownKey.self] }
        set { self[FocusBarShownKey.self] = newValue }
    }
}

/// The bar that shows while the focus timer runs (build 256): the task, the clock against the
/// time planned, **Pause** and **Stop**. Drawn from the page he loved
/// (https://claude.ai/artifact/G9Mpn5nAQtx4ByLXtptDZX): a dark rounded bar with an orange dot,
/// above the tabs on the phone and at the foot of the window on the Mac.
///
/// **The clock is worked out from dates every second**, never counted (`FocusSession`), so it is
/// right after the app was closed or the Mac slept. `TimelineView` redraws it; nothing in the
/// model ticks.
struct FocusBar: View {
    @EnvironmentObject private var model: AppModel
    /// On the phone the bar would ride up on top of the keyboard and take another 60 points
    /// from every screen with a text field, so it steps aside while the keyboard is up.
    @State private var keyboardUp = false

    /// When the clock now running was started, or nil with no clock. `KeyboardWatch` closes the
    /// keyboard when it changes (build 258), so a clock just started is never hidden behind it.
    private var clockStart: Date? {
        guard let session = model.focus else { return nil }
        return session.runs.first?.start ?? session.runningSince
    }

    var body: some View {
        VStack(spacing: 0) {
            if let session = model.focus, !keyboardUp {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    bar(session, now: context.date)
                }
                // Build 318: the bar comes up from the foot when a clock starts and goes back
                // down when it stops (0.25 s); it only fades with Reduce Motion.
                .transition(Motion.rise)
            }
        }
        .animation(Motion.arrive, value: model.focus != nil)
        .modifier(KeyboardWatch(up: $keyboardUp, clockStart: clockStart))
    }

    private func bar(_ session: FocusSession, now: Date) -> some View {
        HStack(spacing: 10) {
            // Paused: the bar's own page colour, faded. `Color.secondary` was the bar's ink at
            // half strength on that same ink, so the paused dot could not be seen (build 258).
            // Round 352: the timer's own mark, not a dot — a dot means "which part" here.
            MarkImage("timer", size: 14)
                .foregroundStyle(session.isPaused ? AnyShapeStyle(.background.opacity(0.55)) : AnyShapeStyle(Theme.planBlockTint))
            VStack(alignment: .leading, spacing: 1) {
                Text(session.title)
                    .font(Txt.label)
                    .lineLimit(1)
                clockLine(session, now: now)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            Button {
                if session.isPaused { model.resumeFocus() } else { model.pauseFocus() }
            } label: {
                round(session.isPaused ? "play.fill" : "pause.fill", main: true)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(session.isPaused ? "Go on" : "Pause")
            .accessibilityIdentifier("focus.pause")
            .help(session.isPaused ? "Go on with the clock" : "Pause the clock")
            Button {
                model.stopFocus()
            } label: {
                round("stop.fill")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Stop")
            .accessibilityIdentifier("focus.stop")
            .help("Stop, and write the time into today's note under Worked")
        }
        // The bar is the page's ink with the page's own colour on it, so it is dark in light
        // mode and light in dark mode, as the drawing has it.
        .foregroundStyle(.background)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(Color.primary, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .padding(.horizontal, 10)
        .padding(.bottom, 8)
        // One element holding the others, so the name lands on the bar and the two buttons
        // keep their own (build 191's shape for a row).
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("focus.bar")
    }

    @ViewBuilder
    private func clockLine(_ session: FocusSession, now: Date) -> some View {
        let clock = FocusSession.clock(session.workedSeconds(at: now))
        HStack(spacing: 4) {
            Text(clock)
                .font(Txt.label.weight(.bold).monospacedDigit())
            if let planned = session.plannedMinutes {
                Text("of " + TaskTime.label(planned))
                    .font(Txt.label)
            }
            if session.isPaused {
                Text("\u{00B7} paused")
                    .font(Txt.label)
            }
        }
        .accessibilityIdentifier("focus.clock")
    }

    /// Build 334: the main button (Pause / Go on) is full colour, the plan orange, as on the
    /// Lock Screen; Stop stays the quiet one. The mark keeps the bar's own ink, the page's
    /// colour: white on the deep day orange (4.4 to 1), near black on the light night orange
    /// (9 to 1). Not `planBlockTint.ink`: that is the orange as words, orange on orange here.
    private func round(_ symbol: String, main: Bool = false) -> some View {
        MarkImage(symbol, size: 16)
            .frame(width: 28, height: 28)
            .background(main ? AnyShapeStyle(Theme.planBlockTint) : AnyShapeStyle(.background.opacity(0.18)), in: Circle())
            .contentShape(Circle())
    }
}

/// Whether the phone's keyboard is up. A `ViewModifier`, so no `#if` sits in the middle of a
/// modifier chain (build 148); the Mac has no keyboard to step aside for.
///
/// **Starting a clock closes the keyboard** (build 258). His field test of 257: the bar only
/// came after he changed screen. He had just added a task in a note, the **Add a task…** field
/// kept the keyboard, and the bar was stepping aside for it — so a clock he had just started
/// could not be seen. The clock is the thing he asked to see, so the keyboard gives way to it —
/// twice, the second time after a popover or menu has closed. `up` is also set false there, so a
/// missed hide can never keep the bar away.
private struct KeyboardWatch: ViewModifier {
    @Binding var up: Bool
    let clockStart: Date?

    func body(content: Content) -> some View {
        #if os(iOS)
        content
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
                up = true
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                up = false
            }
            // A second chance, in case the keyboard went without the warning.
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in
                up = false
            }
            .onChange(of: clockStart) { _, start in
                guard start != nil else { return }
                up = false
                // The next turn: the press that started the clock may still be finishing.
                DispatchQueue.main.async {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                                    to: nil, from: nil, for: nil)
                }
                // Again once the time list or the task menu has finished closing: iOS may give
                // the field its keyboard back then, and the bar would hide again (build 258's
                // review). With nothing holding the keyboard, both are no-ops.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                                    to: nil, from: nil, for: nil)
                }
            }
        #else
        content
        #endif
    }
}

/// The one question after **Stop** (build 256): was the task done? The time goes under
/// `## Worked` either way; **Done, tick it off** also ticks the task in its note.
struct FocusStopView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        if let session = model.focus {
            content(session)
        } else {
            // The sheet can outlive the session for a moment as it closes.
            Color.clear.frame(width: 1, height: 1)
        }
    }

    private func content(_ session: FocusSession) -> some View {
        let spans = WorkLog.spans(from: session.runs, title: session.title)
        let minutes = spans.reduce(0) { $0 + $1.span.minutes }
        let range = Self.range(of: spans)
        // A `String` first: a ternary of two literals handed straight to `Text` leaves Swift
        // choosing between two initialisers, and there is no compiler here to settle it.
        let headline: String = minutes == 1 ? "You worked 1 minute" : "You worked \(minutes) minutes"
        let quietAnswer: String = session.hasTask ? "Not done yet" : "Save the time"
        let days = Set(spans.map(\.day)).count
        let whereTo: String = days > 1 ? "the daily notes of those \(days) days" : "today's note"
        let forgotten = session.workedSeconds(at: Date()) > FocusSession.forgottenAfter
        return VStack(alignment: .leading, spacing: 12) {
            Text(headline)
                .font(Txt.sectionTitle.weight(.bold))
            Text(Self.sentence(session))
                .foregroundStyle(.soft)
                .fixedSize(horizontal: false, vertical: true)
            if let problem = model.focusProblem {
                // Why the last answer could not be written, here in the sheet rather than in an
                // alert behind it (builds 238, 246).
                Text(problem)
                    .font(Txt.value)
                    .foregroundStyle(Theme.attention.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if session.hasTask {
                Button {
                    model.finishFocus(done: true)
                } label: {
                    Text("Done, tick it off")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .foregroundStyle(.white)
                        .background(ParaKind.project.tint.deep, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("focus.done")
            }
            Button {
                model.finishFocus(done: false)
            } label: {
                Text(quietAnswer)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.secondary.opacity(0.15), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("focus.notDone")
            Text("Either way, \(range) goes into \(whereTo) under Worked.")
                .font(Txt.label)
                .foregroundStyle(.soft)
                .fixedSize(horizontal: false, vertical: true)
            if forgotten {
                // A clock left running overnight would write whole days of 00:00–24:00 lines.
                Text("The clock ran for over 12 hours. If it was left running by mistake, choose Don\u{2019}t save the time.")
                    .font(Txt.label)
                    .foregroundStyle(Theme.attention.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // The third answer (build 256's review): the time was not real, so nothing is
            // written. Quiet, below the two that write.
            Button {
                model.discardFocus()
            } label: {
                Text("Don\u{2019}t save the time")
                    .font(Txt.value)
                    .foregroundStyle(.soft)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("focus.discard")
        }
        .padding(20)
        .frame(minWidth: 300, idealWidth: 340)
        // Medium to start with, and pulled up to full height when the warning lines make it
        // taller than half a small iPhone.
        .presentationDetents([.medium, .large])
    }

    /// "on Write the offer for the shed. You planned 45 min."
    private static func sentence(_ session: FocusSession) -> String {
        let on = "on \(session.title)."
        guard let planned = session.plannedMinutes else { return on }
        // `total` in a sentence ("1 h 30 min"); the bar keeps the button's short "1 h 30".
        return on + " You planned \(TaskTime.total(planned))."
    }

    /// "08:02–08:54": the first start to the last end.
    private static func range(of spans: [DatedSpan]) -> String {
        guard let first = spans.first?.span, let last = spans.last?.span else { return "the time" }
        let from = PlanBlock.clock(first.start)
        let to = PlanBlock.clock(last.end == 1440 ? 0 : last.end)
        return "\(from)\u{2013}\(to)"
    }
}

/// Build 408: "Time spent: 2 h 10 min this week · 14 h 5 min in all" on the page of a project,
/// an area or a goal — the clock's lines under `## Worked`, added up (`TimeSpent`). Nothing at
/// all while no time was written for it. Words only, no button: there is nothing to press.
///
/// Build 409: with a **weekly time goal** the first line measures against it — "Time spent: 2 h
/// 10 min of 5 h this week" — over a thin bar in the note's own colour, and " · reached" once
/// reached (no new colour: green is already Projects). Then
/// the line shows even before any time was written ("0 min of 5 h this week").
///
/// Build 410 (S3): on a project or an area that is still open **the line itself sets the goal** —
/// a tap opens the same list of hours the separate chip had, and a word at its end says so
/// ("Set a goal…" / "Change…"). The chip is only left where there is no line yet.
struct TimeSpentFact: View {
    @ObservedObject var model: AppModel
    let note: Note

    /// Review of 409: an archived or ended note has no goal, so it shows none either.
    static func takesGoal(_ note: Note) -> Bool {
        [.project, .area].contains(note.declaredKind) && !note.isArchived && !note.isEnded
    }

    /// Whether the line is drawn: time was written for the note, or a goal is set.
    static func shows(_ note: Note, in model: AppModel) -> Bool {
        model.timeSpent.total(for: note.relativePath) != nil
            || (takesGoal(note) && WeeklyTimeGoal.minutes(of: note) != nil)
    }

    var body: some View {
        let total = model.timeSpent.total(for: note.relativePath)
        let goal = Self.takesGoal(note) ? WeeklyTimeGoal.minutes(of: note) : nil
        if total != nil || goal != nil {
            if Self.takesGoal(note) {
                #if os(macOS)
                // Review of 410: a Mac menu flattens a custom label (the bar and the second line
                // would go), so on the Mac the line stays as drawn and its last word is the menu.
                HStack(alignment: .top, spacing: 6) {
                    line(total: total, goal: goal, hint: nil)
                    Menu {
                        WeeklyGoalChoices(model: model, note: note, goal: goal)
                    } label: {
                        Text(goal == nil ? "Set a goal\u{2026}" : "Change\u{2026}")
                            .font(Txt.label.weight(.semibold))
                            .foregroundStyle(note.declaredKind.tint.ink)
                    }
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.hidden)
                    .fixedSize()
                    .accessibilityIdentifier("page.timeSpent.goal")
                }
                .help("The clock\u{2019}s time on this note and on everything under it. Set a goal\u{2026} chooses how many hours a week you mean to give it.")
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("page.timeSpent")
                #else
                Menu {
                    WeeklyGoalChoices(model: model, note: note, goal: goal)
                } label: {
                    line(total: total, goal: goal, hint: goal == nil ? "Set a goal\u{2026}" : "Change\u{2026}")
                }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .fixedSize()
                .help("The clock\u{2019}s time on this note and on everything under it. Tap to set how many hours a week you mean to give it.")
                .accessibilityIdentifier("page.timeSpent")
                #endif
            } else {
                line(total: total, goal: goal, hint: nil)
                    .help("The clock\u{2019}s time on this note and on everything under it, from the Worked lines in your daily notes")
                    .accessibilityIdentifier("page.timeSpent")
            }
        }
    }

    private func hinted(_ words: String, hint: String?) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(words)
            if let hint {
                Text(hint)
                    .font(Txt.label.weight(.semibold))
                    .foregroundStyle(note.declaredKind.tint.ink)
            }
        }
    }

    private func line(total: TimeSpent.Total?, goal: Int?, hint: String?) -> some View {
        let lines = Self.lines(total: total, goal: goal, stillCounting: model.timeSpentStillCounting)
        return HStack(alignment: .top, spacing: 6) {
            // Build 424: the timer mark is copper wherever it stands.
            MarkImage("timer", size: 17)
                .foregroundStyle(Theme.planBlockTint)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 2) {
                // Picture check of 410: at the end of the long first line the word ran off the
                // iPhone's edge, so it ends the LAST line (the shorter one).
                hinted(lines.first, hint: lines.second == nil ? hint : nil)
                if let goal {
                    // Build 424: copper, the clock's colour. A green bar is "tasks finished".
                    GoalBar(share: WeeklyTimeGoal.share(spent: total?.thisWeek ?? 0, goal: goal),
                            tint: Theme.planBlockTint)
                }
                if let second = lines.second { hinted(second, hint: hint) }
            }
        }
        .font(Txt.value)
        .foregroundStyle(.secondary)
        .fixedSize()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Picture check of 408: in the row of page facts the line was measured as one line and then
    /// wrapped, so "in all" ran into the Tags button. It is always two whole lines.
    static func lines(total: TimeSpent.Total?, goal: Int?, stillCounting: Bool) -> (first: String, second: String?) {
        let tail = stillCounting ? " \u{B7} still counting" : ""
        if let goal {
            let spent = total?.thisWeek ?? 0
            let first = "Time spent: " + WeeklyTimeGoal.progress(spent: spent, goal: goal) + (spent >= goal ? " \u{B7} reached" : "")
            guard let total else { return (first + tail, nil) }
            return (first, "\(TimeSpent.words(minutes: total.inAll)) in all\(tail)")
        }
        guard let total else { return ("", nil) }
        let words = TimeSpent.line(total, stillCounting: stillCounting)
            .components(separatedBy: " this week \u{00B7} ")
        return words.count == 2 ? (words[0] + " this week", words[1]) : (words[0], nil)
    }
}

/// The thin bar under "2 h 10 min of 5 h this week", in the clock's copper (build 424; it was
/// the note's colour), full once reached.
private struct GoalBar: View {
    let share: Double
    let tint: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.secondary.opacity(0.2))
                Capsule().fill(tint)
                    .frame(width: share > 0 ? max(4, proxy.size.width * share) : 0)
            }
        }
        .frame(width: 150, height: 4)
        .accessibilityHidden(true)
    }
}

/// Build 409: **Weekly time goal** on a project's or an area's page — picked from a list, never
/// typed. Grey and "Set a weekly time goal…" until one is chosen; then "Goal: 5 h a week".
///
/// Build 410 (S3): only while the page has no Time spent line; once it has one, the line sets
/// the goal.
struct WeeklyGoalChip: View {
    @ObservedObject var model: AppModel
    let note: Note

    var body: some View {
        let goal = WeeklyTimeGoal.minutes(of: note)
        Menu {
            WeeklyGoalChoices(model: model, note: note, goal: goal)
        } label: {
            MarkLabel(goal.map { "Goal: " + WeeklyTimeGoal.perWeek($0) } ?? "Set a weekly time goal\u{2026}", "timer")
        }
        .menuStyle(.button)
        .buttonStyle(.bordered)
        .fixedSize()
        // Build 424: copper once a goal is set (the clock's colour; it was the note's).
        .foregroundStyle(goal == nil ? Theme.soft : Theme.planBlockTint.ink)
        .help("How many hours a week you mean to give this. The time line measures against it, and the weekly review shows it under Where my time went.")
        .accessibilityIdentifier("page.weeklyGoal")
    }
}

/// Build 410: the list of hours a week, one for the chip and the Time spent line alike.
struct WeeklyGoalChoices: View {
    @ObservedObject var model: AppModel
    let note: Note
    let goal: Int?

    var body: some View {
            Section("Hours a week for \(note.displayTitle)") {
                ForEach(WeeklyTimeGoal.choices, id: \.self) { minutes in
                    Button {
                        model.setWeeklyGoal(note, minutes: minutes)
                    } label: {
                        if minutes == goal {
                            MarkLabel(TimeSpent.words(minutes: minutes), "checkmark")
                        } else {
                            Text(TimeSpent.words(minutes: minutes))
                        }
                    }
                }
            }
            if goal != nil {
                Button("No weekly goal") { model.setWeeklyGoal(note, minutes: nil) }
            }
    }
}

/// Build 409: **Start the clock** on a project's or an area's page — the focus clock for the
/// whole note, not one task (before, the clock started only from a task's menu, and he could not
/// find it). Full colour, in the note's own colour. While it runs on this note it reads **Stop
/// the clock** and asks the usual stop question.
struct NoteClockButton: View {
    @ObservedObject var model: AppModel
    let note: Note
    @Environment(\.focusBarShown) private var focusBarShown

    var body: some View {
        if focusBarShown, model.canFocus(onNote: note) {
            let running = model.isFocusing(onNote: note)
            Button {
                if running { model.stopFocus() } else { model.startFocus(onNote: note) }
            } label: {
                // Build 424: ONE mark and ONE colour for the clock — the timer, in the clock's
                // copper. It was a play triangle in the note's own colour (green or pink).
                MarkLabel(running ? "Stop the clock" : "Start the clock", running ? "stop.fill" : "timer")
                    .fontWeight(.semibold)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.planBlockTint.deep)
            .fixedSize()
            .help(running ? "Stop, and write the time into today\u{2019}s note under Worked"
                          : "Start the focus clock on this \(note.declaredKind == .area ? "area" : "project"). Stop writes the time into today\u{2019}s note.")
            .accessibilityIdentifier("page.clock")
        }
    }
}
