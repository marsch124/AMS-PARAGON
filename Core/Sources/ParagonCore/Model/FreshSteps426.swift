import Foundation

/// Build 426, **fresh steps** (his choice, 30 Dec 2026): when a repeating task is ticked, the line
/// for next time gets all its small steps back, open; the finished one keeps its own with their
/// ticks. Until 425 the next line was written between the task and its steps, so the steps went
/// over to it as they were, ticked ones ticked.
///
/// ```
/// - [x] Clean the car >2026-12-27 @repeat(weekly) @done(…)
///     - [x] Vacuum @done(…)
///     - [-] Wash the mats @done(…)        ← was still open: not done this time
/// - [ ] Clean the car >2027-01-03 @repeat(weekly)
///     - [ ] Vacuum
///     - [ ] Wash the mats
/// ```
///
/// A step still open when its task is ticked is **called off in the finished one**. Left open, it
/// would stand in Actions twice and ring twice, once more every week. Its `@done` carries the
/// moment the task was ticked, which a step he calls off himself never has: opening the task
/// again opens exactly these steps.
extension Note {
    /// Writes the line for next time after everything that belongs to the ticked task `done`, and
    /// under it the fresh steps. Returns that line, and the marks (`^t…`) of all lines written.
    @discardableResult
    mutating func writeNextTime(_ next: TaskItem, after done: TaskItem, calendar: Calendar = DateOnly.calendar) -> (task: TaskItem, marks: [String]) {
        guard let live = tasks.first(where: { $0.lineIndex == done.lineIndex && $0.title == done.title }),
              let own = taskBlockLines(for: live) else {
            let one = insert(task: next, afterLine: done.lineIndex)
            return (one, one.id.map { [$0] } ?? [])
        }
        let place = relativePath.isEmpty ? nil : relativePath
        var taken = Set(tasks.compactMap(\.id))
        var written: [String] = [], marks: [String] = []
        var first = next.withIDForNewRepeat(avoiding: taken, in: place)
        first.lineIndex = (own.max() ?? live.lineIndex) + 1
        for line in [FreshLine(asLine: .step(first))] + freshSteps(of: live, next: next, calendar: calendar) {
            guard case .step(var step) = line.asLine else {
                if case .text(let words) = line.asLine { written.append(words) }
                continue
            }
            step = step.withIDForNewRepeat(avoiding: taken, in: place)
            if let id = step.id {
                taken.insert(id)
                marks.append(id)
            }
            written.append(step.serialized)
        }
        var current = lines
        for step in openSteps(under: live) {
            var off = step
            off.markCancelled()
            off.doneStamp = live.doneStamp
            current[step.lineIndex] = off.serialized
        }
        current.insert(contentsOf: written, at: min(first.lineIndex, current.count))
        lines = current
        return (first, marks)
    }

    /// Takes the line for next time out again when nobody has touched it or its steps since the
    /// tick, and opens the steps that were called off with the task. `ticked` is the task as it
    /// stood ticked; its own line is open again already. False when the next line stays.
    mutating func takeNextTimeBack(for ticked: TaskItem, calendar: Calendar = DateOnly.calendar) -> Bool {
        guard ticked.status == .done, let doneDate = ticked.doneDate,
              let live = tasks.first(where: { $0.lineIndex == ticked.lineIndex }), let own = taskBlockLines(for: live) else { return false }
        var current = lines
        let below = (own.max() ?? live.lineIndex) + 1
        var gone: [Int] = []
        if below < current.count, ticked.madeNextTime(current[below], calendar: calendar) {
            let hasOwn = own.count > 1
            if hasOwn, let next = ticked.nextOccurrence(completedOn: DateOnly(doneDate, calendar: calendar), calendar: calendar),
               let there = tasks.first(where: { $0.lineIndex == below }), let block = taskBlockLines(for: there) {
                func plain(_ line: String) -> String { TaskIDMasking.stripped(line) ?? line }
                let expected = freshSteps(of: ticked, next: next, calendar: calendar).map { plain($0.words) }
                // As it was written, step by step. Anything else is his work, and stays.
                if block.dropFirst().map({ plain(current[$0]) }) == expected { gone = block }
            } else if !hasOwn {
                // No steps, or a line written by a build before 426: the steps under it come home.
                gone = [below]
            }
        }
        if let stamp = ticked.doneStamp {
            for i in own.dropFirst() {
                guard var step = tasks.first(where: { $0.lineIndex == i }), step.status == .cancelled, step.doneStamp == stamp else { continue }
                step.markOpen()
                current[i] = step.serialized
            }
        }
        for i in gone.sorted(by: >) { current.remove(at: i) }
        lines = current
        return !gone.isEmpty
    }

    // MARK: The steps

    private func openSteps(under task: TaskItem) -> [TaskItem] {
        let own = Set(taskBlockLines(for: task)?.dropFirst() ?? [])
        return tasks.filter { own.contains($0.lineIndex) && !$0.isDone }
    }

    /// What stands under the line for next time: every step at every depth, open and without a
    /// mark, and the lines indented between them. A step's own day moves as far as the task's.
    private func freshSteps(of ticked: TaskItem, next: TaskItem, calendar: Calendar) -> [FreshLine] {
        guard let live = tasks.first(where: { $0.lineIndex == ticked.lineIndex }), let own = taskBlockLines(for: live) else { return [] }
        let steps = Dictionary(tasks.map { ($0.lineIndex, $0) }, uniquingKeysWith: { a, _ in a })
        let from = ticked.dueDate ?? ticked.deadline ?? ticked.doneDate.map { DateOnly($0, calendar: calendar) }
        let to = next.dueDate ?? next.deadline
        let days = from.flatMap { from in to.map { from.days(until: $0, calendar: calendar) } } ?? 0
        // A step that repeats by itself and was ticked has its own next line here already.
        var left = Set<Int>()
        for i in own.dropFirst() {
            guard let step = steps[i], step.status == .done, step.repeatRule != nil,
                  own.contains(where: { j in j > i && steps[j].map { $0.title == step.title && $0.parentLineIndex == step.parentLineIndex } == true }) else { continue }
            left.formUnion(taskBlockLines(for: step) ?? [i])
        }
        let current = lines
        return own.dropFirst().filter { !left.contains($0) }.map { i in
            guard var step = steps[i] else { return FreshLine(asLine: .text(current[i])) }
            step.markOpen()
            step.id = nil
            step.twin = 0
            step.since = nil
            step.moved = nil
            step.snooze = nil
            step.dueDate = step.dueDate?.adding(days: days, calendar: calendar)
            step.deadline = step.deadline?.adding(days: days, calendar: calendar)
            return FreshLine(asLine: .step(step))
        }
    }
}

private struct FreshLine {
    enum Line {
        case step(TaskItem)
        case text(String)
    }
    var asLine: Line
    var words: String {
        switch asLine {
        case .step(let step): return step.serialized
        case .text(let words): return words
        }
    }
}

extension TaskItem {
    /// True for a step that was still open when its repeating task was ticked. A step he calls
    /// off himself carries no `@done`.
    var wasLeftOver: Bool { status == .cancelled && doneStamp != nil }
}
