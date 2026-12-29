import SwiftUI
import ParagonCore

// Build 424 — the section **Projects** on Today (it replaces **Next actions**).
//
// One row per running project: its name, "5 of 8" with a green bar, the days left to its
// deadline behind the pennant, an orange "Stalled 16 days" when stalled, and its next task with
// **Start the clock**. Which projects, in what order, how many, what is counted and when one is
// stalled or late is all decided in Core (`TodayProjects`, `TaskCount`, `Stalled`, `ProjectLate`,
// `ProjectLine`); this file only draws it.
//
// **A row is the project's summary, not a task list.** It names the project's real next task
// also when that task stands under Overdue or Due today (those two lists are always complete).
// Folding the section away therefore never hides a task that is due.

/// The rows of the section, and **Show all N** under them. Rows of Today's own `List`, so they
/// scroll with it and each is a card on the iPhone.
struct TodayProjectRows: View {
    /// Every running project, in Today's order.
    let all: [ProjectLine]
    /// The ones drawn now (`TodayProjects.shown`).
    let shown: [ProjectLine]
    @Binding var showingAll: Bool
    let picking: Bool
    let isPhone: Bool
    /// While picking: the titles already in today's plan, and the tasks drawn above under
    /// **Marked first last evening**.
    var plannedAt: [String: Int] = [:]
    var markedAbove: Set<String> = []
    /// The task list a task stands in on this page, by its id ("Overdue", "Due today", …).
    var listedUnder: [String: String] = [:]

    var body: some View {
        ForEach(shown) { line in
            TodayProjectRow(line: line, picking: picking, isPhone: isPhone,
                            plannedAt: plannedAt, markedAbove: markedAbove, listedUnder: listedUnder)
                .tag(line.note.relativePath)
        }
        // "Show all 12": a small button, never a strip. Only with more than five projects, and
        // not while picking: then every project shows, so no pick is ever folded out of sight.
        if !picking, let more = TodayProjects.showAllText(count: all.count) {
            Button {
                withAnimation(Motion.fold) { showingAll.toggle() }
            } label: {
                Text(showingAll ? TodayProjects.showFewerText : more)
                    .font(Txt.label.weight(.semibold))
                    .foregroundStyle(ParaKind.project.tint.ink)
                    .padding(.vertical, 2)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .help(showingAll ? "Show only the five projects that need you most"
                             : "Show every running project. The five on top are the ones that need you most.")
            .accessibilityIdentifier("today.projects.showAll")
        }
    }
}

/// One running project on Today.
struct TodayProjectRow: View {
    @EnvironmentObject private var model: AppModel
    /// False where no focus bar is drawn: the clock button is then left out, because a clock
    /// started where its bar cannot be seen would run unseen (build 256).
    @Environment(\.focusBarShown) private var focusBarShown
    let line: ProjectLine
    let picking: Bool
    let isPhone: Bool
    var plannedAt: [String: Int] = [:]
    var markedAbove: Set<String> = []
    var listedUnder: [String: String] = [:]
    @Environment(\.dynamicTypeSize) private var typeSize
    /// True for a moment after the next task changed: the new row takes no tap yet.
    @State private var settling = false

    private var path: String { line.note.relativePath }

    /// The next task as Today's lists hold it.
    private var nextRef: TaskRef? {
        line.nextTask.map { TaskRef(notePath: path, noteTitle: line.note.displayTitle, task: $0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                SmallProjectMark(line: line)
                    .centredOnFirstLine()
                Text(line.note.title)
                    .font(Txt.listTitle)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("today.project.name.\(path)")
            }
            // Whole facts move to the next line in a narrow column; none is ever cut in two.
            WrappingHStack(spacing: 10, lineSpacing: 3) {
                if line.total > 0 { count }
                if let deadline = line.deadline { deadlineFact(deadline) }
                if showsOverdue {
                    // `MarkWords`, never a `Label`: in a list a label parts the mark from its
                    // words, and held to its own width it drew the mark alone (picture of 424).
                    MarkWords(ProjectLine.overdueText(line.overdueCount), "exclamationmark.triangle")
                        .fixedSize()
                        .foregroundStyle(Theme.late.ink)
                .accessibilityIdentifier("today.project.overdue.\(path)")
                }
                if let days = line.stalledDays {
                    StalledCapsule(days: days, identifier: "today.project.stalled.\(path)")
                }
            }
            .font(Txt.label)
            .foregroundStyle(.soft)
            next
        }
        .padding(.vertical, 2)
        // Every row's dividing line starts at the card's own edge (they started at four places).
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("today.project.\(path)")
    }

    /// "5 of 8" behind a small green bar: the ONE count (`TaskCount`).
    private var count: some View {
        HStack(spacing: 5) {
            ZStack(alignment: .leading) {
                Capsule().fill(ParaKind.project.tint.opacity(0.2))
                Capsule().fill(ParaKind.project.tint)
                    .frame(width: 40 * CGFloat(line.done) / CGFloat(max(line.total, 1)))
            }
            .frame(width: 40, height: 5)
            Text(TaskCount(done: line.done, total: line.total).ofText)
                .monospacedDigit()
                .lineLimit(1)
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ProjectLine.progressText(done: line.done, total: line.total))
        .accessibilityIdentifier("today.project.count.\(path)")
    }

    /// The pennant and the one wording of a project's date; the late colour once it has passed.
    private func deadlineFact(_ deadline: DateOnly) -> some View {
        MarkWords(ProjectLine.deadlineText(deadline, today: .today()), "deadline")
            .fixedSize()
            .foregroundStyle(line.deadlinePassed ? AnyShapeStyle(Theme.late.ink) : AnyShapeStyle(.soft))
            .accessibilityIdentifier("today.project.deadline.\(path)")
    }

    /// "2 overdue" — only when the late task is not the one shown right under it with its date.
    private var showsOverdue: Bool {
        guard line.overdueCount > 0 else { return false }
        // The row under it draws a passed deadline in the late colour, and a passed do-day only
        // when the task has no deadline (build 316). Only then does "the task show it".
        let today = DateOnly.today()
        let drawnLate = line.nextTask.map { task in
            if let deadline = task.deadline { return deadline < today }
            return task.dueDate.map { $0 < today } ?? false
        } ?? false
        return !(drawnLate && line.overdueCount == 1)
    }

    /// **Where Start the clock stands: a fixed rule, never `ViewThatFits`.** The task's title
    /// can be renamed in place, and a row that measures itself may swap its two layouts while
    /// the field is open, which closes the field at once (review of 424). So the rule reads
    /// only what does not change while he types: beside the task on the iPhone when the saved
    /// title has at most 14 letters, the task shows no time at its right end and the text is at
    /// most Apple's standard size; under the task in every other case — always on the Mac and
    /// the iPad, whose Today column may be 220 points narrow. The button is never cut to "Start".
    static let besideUpTo = 14
    private func clockBeside(_ ref: TaskRef) -> Bool {
        isPhone && ref.task.title.count <= Self.besideUpTo && ref.task.minutes == nil
            && ref.task.who == nil && typeSize <= .large
    }

    /// The next task and its button; while picking, the task with **Pick** in front; else what
    /// the project needs, in the words of its row in the Projects list.
    @ViewBuilder
    private var next: some View {
        if let ref = nextRef {
            if picking {
                // Pick only where the task stands nowhere else on the page: a task under
                // Overdue or Due today is picked there, once; a marked one stands on top.
                if markedAbove.contains(StartDay.key(ref)) {
                    elsewhere(ref, "Marked first, above")
                } else if let section = listedUnder[ref.id] {
                    elsewhere(ref, section + ", below")
                } else {
                    PickingRow(ref: ref, large: isPhone, plannedAt: plannedAt[planBlockTitle(from: ref.task)],
                               showNote: false)
                        .id(ref.id)
                }
            } else if clockBeside(ref) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    task(ref)
                    clock(ref, under: false)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    task(ref)
                    clock(ref, under: true)
                        .padding(.leading, 30)
                }
            }
        } else {
            // The dashed circle stands in the column of a task's circle; the words may wrap.
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                MarkImage("circle.dashed", text: .footnote)
                    .frame(width: 22)
                Text(needWords)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(Txt.label)
            .foregroundStyle(.soft)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(needWords)
                .accessibilityIdentifier("today.project.noNext.\(path)")
        }
    }

    /// The project's next task: the same row as in a task list, so a late one shows its date
    /// in the late colour here as under Overdue and reads as the same thing. Its identifiers
    /// start with "today.project.task", because the task may stand in a list on this page too.
    private func task(_ ref: TaskRef) -> some View {
        // `.id`: the row belongs to ONE task. When the next task comes up, an open Rename field,
        // date window or Who? window of the task before closes with it and can never write into
        // the new one (review of 424). And for a moment the new row takes no tap, so a second
        // press meant for the task just ticked does not finish the next one too.
        TaskRow(ref: ref, showNote: false, ownClockButton: false, idPrefix: "today.project.task") { model.toggle(ref) }
            .id(ref.id)
            .allowsHitTesting(!settling)
            .onChange(of: ref.id) { _, _ in
                settling = true
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(700))
                    settling = false
                }
            }
    }

    /// While picking, for a next task that stands in a list of this page: its name and where
    /// to pick it. "Next: Call the insurer. Pick it under Overdue, below."
    private func elsewhere(_ ref: TaskRef, _ place: String) -> some View {
        let words = "Next: \(WidgetSnapshot.widgetTitle(ref.task.title)). Pick it under \(place)."
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            MarkImage("circle", text: .footnote)
                .frame(width: 22)
            Text(words)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(Txt.label)
        .foregroundStyle(.soft)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(words)
        .accessibilityIdentifier("today.project.pickElsewhere.\(path)")
    }

    /// **Start the clock**: the copper timer mark and the words, full colour. While the clock
    /// already runs on this task the same place says so and is no button (build 175: never a
    /// button that does nothing).
    @ViewBuilder
    private func clock(_ ref: TaskRef, under: Bool) -> some View {
        if let session = model.focus, session.wholeNote != true, session.notePath == ref.notePath,
           session.taskTitle == ref.task.title {
            MarkWords(session.isPaused ? "The clock is paused" : "The clock is running", "timer")
                .font(Txt.label)
                .foregroundStyle(session.isPaused ? Color.secondary : Theme.planBlockTint.ink)
                .fixedSize()
                .accessibilityIdentifier("today.project.clockRunning.\(path)")
        } else if focusBarShown, model.canFocus(on: ref) {
            Button {
                model.startFocus(on: ref)
            } label: {
                // The mark and the words as one row (see `MarkWords`). The words are never
                // cut: beside the task the button keeps its own width; when that does not fit
                // it goes under the task, and there the words wrap at the largest text sizes.
                HStack(spacing: 5) {
                    MarkImage("timer", text: .body)
                    Text("Start the clock")
                        .lineLimit(under ? 3 : 1)
                        .multilineTextAlignment(.leading)
                }
                .fixedSize(horizontal: !under, vertical: true)
            }
            .buttonStyle(.filled(Theme.planBlockTint))
            .help("Start the focus clock on \(ref.task.title)")
            .accessibilityIdentifier("today.project.clock.\(path)")
        }
    }

    /// "All 3 finished · No next action", "Its one open task is waiting for someone · No next
    /// action", "No next action", or "No tasks yet" for a note with no task line at all
    /// (`ProjectLine.noNextText`): the words the Projects list uses.
    private var needWords: String {
        switch line.need {
        case .next: return ""
        case .allFinished(let count): return ProjectLine.finishedText(count: count) + " \u{00B7} " + ProjectLine.noNextActionText
        case .waitingOnly(let count): return ProjectLine.waitingText(count: count) + " \u{00B7} " + ProjectLine.noNextActionText
        case .noTasks: return line.noNextText
        }
    }
}
