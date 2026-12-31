import SwiftUI
import ParagonCore

// Build 428 — Milestones (release R7 of the plan "from idea to project"): a thin line from the
// day the project was made to its deadline with a diamond for each milestone, and a row for each
// with its day and the days left. The rules are `Milestones` in the Core.

/// A diamond. Hollow: ahead. Filled: reached.
private struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.midX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
            p.closeSubpath()
        }
    }
}

private struct DiamondMark: View {
    let isReached: Bool
    let colour: Color
    let size: CGFloat

    var body: some View {
        Diamond()
            .fill(isReached ? colour : Theme.canvas)
            .overlay(Diamond().stroke(colour, style: StrokeStyle(lineWidth: 1.9, lineJoin: .round)))
            .frame(width: size, height: size)
    }
}

struct MilestonesPanel: View {
    @EnvironmentObject private var model: AppModel
    let note: Note
    /// Writes what is still being typed in the note, before a line of it changes.
    let beforeChange: () -> Void

    @AppStorage("milestonesFolded") private var folded = false
    @State private var showsAll = false
    @State private var window: MilestoneWindow?
    /// Read again when a new day begins while the page is open.
    @State private var today = DateOnly.today()

    private var canChange: Bool { !note.isOnlyForReading && !note.isArchived }

    var body: some View {
        let tasks = note.tasks
        let all = Milestones.list(in: tasks)
        VStack(alignment: .leading, spacing: 6) {
            FoldButton(isOpen: Binding(get: { !folded }, set: { folded = !$0 }), accessibilityName: "Milestones") {
                SectionLabel(title: "Milestones", count: all.count, markName: nil, tint: note.tint)
            }
            .accessibilityIdentifier("milestones.panel")
            if !folded {
                VStack(alignment: .leading, spacing: 6) {
                    if all.isEmpty {
                        Text("Nothing yet. A milestone is a day when something must be ready.")
                            .font(Txt.label).foregroundStyle(Theme.soft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let line = Milestones.line(tasks: tasks, created: note.createdDate, deadline: note.dueDate, today: today) {
                        MilestoneLine(line: line, tint: note.tint, showsLate: note.isRunningProject)
                    }
                    if note.isRunningProject, let words = Milestones.afterDeadlineText(tasks, deadline: note.dueDate) {
                        Text(words).font(Txt.label).foregroundStyle(Theme.late.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("milestones.afterDeadline")
                    }
                    if !all.isEmpty { rows(all, today: today) }
                    if canChange {
                        if all.contains(where: { !$0.isDone }) {
                            Text("Press a diamond when it is reached, the words to change them.")
                                .font(Txt.label).foregroundStyle(Theme.soft)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Button {
                            beforeChange()
                            window = MilestoneWindow(task: nil)
                        } label: { AddCapsule(title: "Add milestone", tint: note.tint) }
                            .buttonStyle(.plain)
                            .padding(.top, 2)
                            .accessibilityIdentifier("milestones.add")
                    }
                }
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("milestones.open")
            }
        }
        .animation(Motion.fold, value: folded)
        .onAppear { today = .today() }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in today = .today() }
        .sheet(item: $window) { one in
            MilestoneSheet(path: note.relativePath, tint: note.tint, task: one.task, deadline: note.dueDate)
                .environmentObject(model)
        }
    }

    private static let limit = 8

    private func rows(_ all: [TaskItem], today: DateOnly) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach((showsAll ? all : Milestones.shown(all, limit: Self.limit))
                .map { TaskRef(notePath: note.relativePath, noteTitle: note.title, task: $0) }) { ref in
                row(ref, today: today)
            }
            if all.count > Self.limit {
                Button(showsAll ? "Show fewer" : "Show all \(all.count)") { showsAll.toggle() }
                    .buttonStyle(.plain)
                    .font(Txt.label.weight(.semibold))
                    .foregroundStyle(note.tint)
                    .padding(.vertical, 3)
                    .accessibilityIdentifier("milestones.all")
            }
        }
    }

    private func row(_ ref: TaskRef, today: DateOnly) -> some View {
        let task = ref.task
        let name = Milestones.name(of: task)
        let late = note.isRunningProject && Milestones.isLate(task, today: today)
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Button {
                beforeChange()
                model.toggle(ref)
            } label: {
                DiamondMark(isReached: task.status == .done, colour: task.status == .cancelled ? .secondary : late ? Theme.late.ink : note.tint, size: 16)
                    .frame(width: 24, height: 26)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!canChange)
            .centredOnFirstLine()
            .accessibilityLabel("Reached")
            .accessibilityValue(task.isDone ? "done" : "not done")
            .accessibilityIdentifier("milestone.tick.\(name)")
            Button {
                beforeChange()
                window = MilestoneWindow(task: task)
            } label: {
                VStack(alignment: .leading, spacing: 1) {
                    Text(name.isEmpty ? "Milestone" : name)
                        .font(Txt.list)
                        .strikethrough(task.isDone)
                        .foregroundStyle(task.isDone ? Color.secondary : Color.primary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    WrappingHStack(spacing: RowFact.gap, lineSpacing: 2) {
                        if let day = task.dueText { RowFact(day, task.dueTime == nil ? "calendar" : "clock") }
                        Text(Milestones.timeText(task, today: today))
                            .lineLimit(1).fixedSize()
                            .foregroundStyle(late ? Theme.late.ink : Theme.soft)
                        AlarmFact(shown: model.alarmShown(for: ref), due: task.dueDate)
                    }
                    .font(Txt.label)
                    .foregroundStyle(Theme.soft)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!canChange)
            .accessibilityHint(canChange ? "Changes it" : "")
            .accessibilityIdentifier("milestone.\(name)")
        }
        .padding(.vertical, 2)
        .contextMenu {
            if canChange {
                Button {
                    beforeChange()
                    model.errorMessage = nil
                    if !model.deleteTask(ref), model.errorMessage == nil { model.sayTaskIsGone(ref) }
                } label: { MarkLabel("Remove milestone", "trash", size: 16) }
            }
        }
    }
}

/// What the window is open for: a new milestone, or one to change.
private struct MilestoneWindow: Identifiable {
    let id = UUID()
    let task: TaskItem?
}

/// The thin line of time: diamonds, the deadline's pennant, and the word "today" over its place.
private struct MilestoneLine: View {
    let line: Milestones.Line
    let tint: Color
    /// Only a running project is late.
    let showsLate: Bool

    private static let inset: CGFloat = 9
    private static let middle: CGFloat = 36

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                let room = max(geo.size.width - 2 * Self.inset, 1)
                ZStack(alignment: .topLeading) {
                    Capsule().fill(tint.opacity(0.45))
                        .frame(width: geo.size.width, height: 2)
                        .offset(y: Self.middle - 1)
                    if let today = line.today {
                        let x = Self.inset + room * today
                        Rectangle().fill(Color.primary)
                            .frame(width: 1.5, height: 20)
                            .position(x: x, y: Self.middle - 10)
                        Text("today").font(Txt.label).foregroundStyle(Color.primary).fixedSize()
                            // Never over the edge at either end.
                            .position(x: min(max(x, 24), geo.size.width - 24), y: 7)
                    }
                    if let deadline = line.deadline {
                        MarkImage("deadline", size: 18)
                            .foregroundStyle(tint)
                            // Above the line, so a diamond on the same day covers nothing of it.
                            .position(x: Self.inset + room * deadline, y: Self.middle - 15)
                    }
                    ForEach(line.points) { point in
                        DiamondMark(isReached: point.isReached, colour: point.isLate && showsLate ? Theme.late.ink : tint, size: 12)
                            .position(x: Self.inset + room * point.at, y: Self.middle)
                    }
                }
            }
            .frame(height: 45)
            HStack {
                Text(DayWords.plain(line.start))
                Spacer()
                Text(DayWords.plain(line.end))
            }
            .font(Txt.label.monospacedDigit())
            .foregroundStyle(Theme.soft)
        }
        // A drawing with fixed places: its words stop growing here; the rows below grow on.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("From \(DayWords.plain(line.start)) to \(DayWords.plain(line.end)), \(line.points.filter(\.isReached).count) of \(line.points.count) milestones reached")
        .accessibilityIdentifier("milestones.line")
    }
}

/// Name and day of a milestone: a new one, or one to change (then with Remove).
private struct MilestoneSheet: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    let path: String
    let tint: Color
    let task: TaskItem?
    let deadline: DateOnly?
    @State private var name = ""
    /// Nil only for a milestone that came without a day (from a map, or typed in the note).
    @State private var day: DateOnly?
    @State private var problem: String?
    @State private var loaded = false
    @FocusState private var naming: Bool

    private var words: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        content
            .sheetChrome(title: task == nil ? "Add milestone" : "Milestone", tint: tint,
                         actionTitle: task == nil ? "Add" : "Save", canAct: !words.isEmpty,
                         actionIdentifier: "milestone.save", cancel: { dismiss() }, act: save)
            .onAppear {
                guard !loaded else { return }
                loaded = true
                if let task {
                    name = Milestones.name(of: task)
                    day = task.dueDate
                } else {
                    // A week ahead, but not past the deadline.
                    let today = DateOnly.today(), week = today.adding(days: 7)
                    day = deadline.map { $0 >= today ? min($0, week) : week } ?? week
                    naming = true
                }
            }
    }

    @ViewBuilder private var content: some View {
        #if os(iOS)
        ScrollView { form.padding(14) }
            .scrollDismissesKeyboard(.interactively)
        #else
        form.padding(20).frame(width: 360)
        #endif
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("What is ready then?").font(Txt.label).foregroundStyle(Theme.soft)
            TextField("Huts booked", text: $name)
                .textFieldStyle(.roundedBorder)
                .font(Txt.value)
                .focused($naming)
                .accessibilityLabel("What is ready then?")
                .accessibilityIdentifier("milestone.name")
            if let problem {
                Text(problem).font(Txt.label).foregroundStyle(Theme.attention)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let day {
                DatePicker("Day", selection: Binding(get: { day.date() ?? Date() }, set: { self.day = DateOnly($0) }),
                           displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .tint(tint.ink)
                if let deadline, day > deadline {
                    Text("After the deadline, \(DayWords.plain(deadline)).").font(Txt.label).foregroundStyle(Theme.late.ink)
                }
            } else {
                Button("Pick a day") { day = .today() }
                    .buttonStyle(.filled(tint))
                    .accessibilityIdentifier("milestone.pickDay")
            }
            if let task {
                Button("Remove milestone", role: .destructive) {
                    let title = model.note(at: path)?.title ?? ""
                    if model.deleteTask(TaskRef(notePath: path, noteTitle: title, task: task)) { dismiss() } else {
                        problem = model.errorMessage ?? "It could not be removed. The note may have changed; close this and look again."
                        model.errorMessage = nil
                    }
                }
                .accessibilityIdentifier("milestone.remove")
                .padding(.top, 4)
            }
        }
    }

    private func save() {
        guard !words.isEmpty else { return }
        problem = model.saveMilestone(task, named: words, on: day, inProjectAt: path)
        if problem == nil { dismiss() }
    }
}

extension AppModel {
    /// Adds a milestone, or changes `task`. Nil when it is written, else what to say in the
    /// window: an alert of the page behind could not come up over it.
    func saveMilestone(_ task: TaskItem?, named name: String, on day: DateOnly?, inProjectAt path: String) -> String? {
        flushPendingEdits()
        guard var note = note(at: path) else { return "The project is not here just now. Try again in a moment." }
        if let task {
            guard note.changeMilestone(task, name: name, day: day) else {
                return "This milestone is no longer in the project; the note may have changed."
            }
        } else {
            note.addMilestone(named: name, on: day)
        }
        guard !saveSettling(note) else { return nil }
        let why = errorMessage ?? "It could not be saved."
        errorMessage = nil
        return why
    }
}
