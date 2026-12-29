import SwiftUI
import ParagonCore

// Build 424 — the section **Projects** on Today (it replaces **Next actions**).
//
// One row per running project: its name, "5 of 8" with a green bar, the days left to its
// deadline behind the pennant, an orange "Stalled 16 days" when stalled, and its next task with
// **Start the clock**. Which projects, in what order, how many, what is counted and when one is
// stalled is all decided in Core (`TodayProjects`, `TaskCount`, `Stalled`, `ProjectLine`); this
// file only draws it.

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

    var body: some View {
        ForEach(shown) { line in
            TodayProjectRow(line: line, picking: picking, isPhone: isPhone,
                            plannedAt: plannedAt, markedAbove: markedAbove)
                .tag(line.note.relativePath)
        }
        // "Show all 12": a small button, never a strip. Only with more than five projects.
        if let more = TodayProjects.showAllText(count: all.count) {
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
        let nextIsLate = line.nextTask?.dueDate.map { $0 < DateOnly.today() } ?? false
        return !(nextIsLate && line.overdueCount == 1)
    }

    /// The next task and its button; while picking, the task with **Pick** in front; else what
    /// the project needs, in the words of its row in the Projects list.
    @ViewBuilder
    private var next: some View {
        if let ref = nextRef {
            if picking {
                if markedAbove.contains(StartDay.key(ref)) {
                    Text("Its next task stands under Marked first, above.")
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    PickingRow(ref: ref, large: isPhone, plannedAt: plannedAt[planBlockTitle(from: ref.task)],
                               showNote: false)
                }
            } else {
                // Side by side when the whole task and the button fit; else the button goes
                // under the task. It is never cut to "Start" (the 220 to 280 point column of
                // the Mac and the iPad, and the largest text size).
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        task(ref)
                        clock(ref, under: false)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        task(ref)
                        clock(ref, under: true)
                            .padding(.leading, 30)
                    }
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

    private func task(_ ref: TaskRef) -> some View {
        TaskRow(ref: ref, showNote: false, ownClockButton: false) { model.toggle(ref) }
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
    /// action", "No tasks yet": the words the Projects list uses.
    private var needWords: String {
        switch line.need {
        case .next: return ""
        case .allFinished(let count): return ProjectLine.finishedText(count: count) + " \u{00B7} No next action"
        case .waitingOnly(let count): return ProjectLine.waitingText(count: count) + " \u{00B7} No next action"
        case .noTasks: return "No tasks yet"
        }
    }
}
