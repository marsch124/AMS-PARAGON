import Foundation

/// Which of the vault's open tasks the **All actions** screen shows.
///
/// **In Core, not in the view**, for the reason build 174 moved `actionsForPlanning(on:)` here:
/// this decides what a screen leaves out, and a rule that decides what you do not see is
/// exactly the kind that has to be testable. `ActionFilterTests` pins every answer below.
///
/// **The boxes mean what the Search screen's boxes mean** (build 157): within one row the
/// ticks are an **or**, between rows they are **and**ed, and nothing ticked means no
/// narrowing at all. Two screens that filter must not mean different things by a tick.
public struct ActionFilter: Equatable, Sendable {

    /// When the action is wanted.
    ///
    /// **`noDate` is one of the answers, never the absence of one.** The screen this replaces
    /// had "With a date" and "No date" as two of four choices in a Picker that could only hold
    /// one; here "everything with a date" is the other four ticked together, and "no date" is
    /// its own box. Nothing the old Picker could ask has been lost.
    public enum When: String, CaseIterable, Sendable, Identifiable, Codable {
        case overdue, today, soon, later, noDate

        public var id: String { rawValue }

        public var label: String {
            switch self {
            case .overdue: return "Overdue"
            case .today: return "Today"
            case .soon: return "Next 7 days"
            case .later: return "Later"
            case .noDate: return "No date"
            }
        }

        /// `soon` is the seven days **after** today, so today is counted once and only once.
        /// Overlapping boxes would make two ticks show the same task twice in the count.
        func matches(_ task: TaskItem, today: DateOnly) -> Bool {
            guard let due = task.dueDate else { return self == .noDate }
            switch self {
            case .overdue: return due < today
            case .today: return due == today
            case .soon: return due > today && due <= today.adding(days: 7)
            case .later: return due > today.adding(days: 7)
            case .noDate: return false
            }
        }
    }

    /// A mark the task carries on its own line.
    public enum Mark: String, CaseIterable, Sendable, Identifiable, Codable {
        case next, important
        /// Build 330: tasks put aside with `#someday`. They are left out of the list until
        /// this box is ticked (`apply`), so the pile he looks at is the one he means to do.
        case someday

        public var id: String { rawValue }

        public var label: String {
            switch self {
            case .next: return "Next action"
            case .important: return "Important"
            case .someday: return "Someday"
            }
        }

        func matches(_ task: TaskItem) -> Bool {
            switch self {
            case .next: return task.tags.contains { NoteIndex.normalized($0) == Note.nextActionTag }
            case .important: return task.priority > 0
            case .someday: return task.isSomeday
            }
        }
    }

    public var whens: Set<When>
    public var marks: Set<Mark>
    /// Normalized: lower case, no leading `#`, so a box and a task line can never disagree
    /// about what `#Travel` is (build 143's `normalized`, build 187's `TagName`).
    public var tags: Set<String>
    /// Round 350 (pick 44): `#easy`, `#medium`, `#hard`. A row of its own, an **or** inside the
    /// row and an **and** with the others, like every other row.
    public var energies: Set<TaskEnergy>
    /// Build 362 (his ask): the **Mine** box. When set, it holds his own name ("Your name",
    /// `VaultConfig.myName`) and only his actions are kept: those whose `@who(…)` is that name
    /// (any case), and those with no name at all — in his own projects nobody else does them.
    /// A task that names someone else (`@who(Anna)`) is left out. Nil = the box is not ticked.
    public var mine: String?
    /// Build 402 (his pick, "Anna's box"): one person he shares with. When set, only the
    /// actions named for that person (`@who(Anna)`, any case) are kept. Never set together
    /// with `mine`: the page unticks one when the other is ticked.
    public var person: String?

    public init(whens: Set<When> = [], marks: Set<Mark> = [], tags: Set<String> = [],
                energies: Set<TaskEnergy> = [], mine: String? = nil, person: String? = nil) {
        self.whens = whens
        self.marks = marks
        self.tags = Set(tags.map { NoteIndex.normalized($0) })
        self.energies = energies
        self.mine = mine.flatMap { SharedTasks.cleanName($0) }
        self.person = person.flatMap { SharedTasks.cleanName($0) }
    }

    public var isEmpty: Bool {
        whens.isEmpty && marks.isEmpty && tags.isEmpty && energies.isEmpty && mine == nil && person == nil
    }

    /// Build 402: whether `task` is named for `person` (any case). A task with no name is not.
    public static func isFor(_ task: TaskItem, person: String) -> Bool {
        guard let who = task.who.flatMap({ SharedTasks.cleanName($0) }),
              let name = SharedTasks.cleanName(person) else { return false }
        return who.lowercased() == name.lowercased()
    }

    /// Build 402: the people who get a box of their own beside Mine: everyone the shared
    /// projects are shared with, and everyone named on an action, without him (`me`), each
    /// once (the first spelling wins), in the order of the alphabet.
    public static func people(among refs: [TaskRef], sharedWith: [String], me: String) -> [String] {
        let own = SharedTasks.cleanName(me)?.lowercased()
        var out: [String] = []
        for name in sharedWith + refs.compactMap(\.task.who) {
            guard let clean = SharedTasks.cleanName(name), clean.lowercased() != own,
                  !out.contains(where: { $0.lowercased() == clean.lowercased() }) else { continue }
            out.append(clean)
        }
        return out.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    /// Build 402: the number on a person's box, worked out like `mineCount`: the open actions
    /// that would be listed with that box ticked (and Mine unticked), every other box as it is.
    public func personCount(_ person: String, among refs: [TaskRef], today: DateOnly,
                            matching extra: (TaskRef) -> Bool = { _ in true }) -> Int {
        guard let name = SharedTasks.cleanName(person) else { return 0 }
        var ticked = self
        ticked.mine = nil
        ticked.person = name
        return ticked.apply(to: refs, today: today).filter(extra).count
    }

    /// Build 362: whether `task` is his — named for him, or named for nobody.
    public static func isMine(_ task: TaskItem, me: String) -> Bool {
        guard let who = task.who.flatMap({ SharedTasks.cleanName($0) }) else { return true }
        guard let me = SharedTasks.cleanName(me) else { return false }
        return who.lowercased() == me.lowercased()
    }

    /// Build 365 (his ask): the number shown on the **Mine** box. The open actions that would be
    /// on the page if Mine were ticked, with every other box of this filter as it is now: it is
    /// exactly what he sees after ticking it (and, when it is already ticked, the number of
    /// actions listed; `extra` is the page's search words). Zero when nothing is his, and zero when there is no name to go by.
    public func mineCount(among refs: [TaskRef], me: String, today: DateOnly,
                          matching extra: (TaskRef) -> Bool = { _ in true }) -> Int {
        guard let name = mine ?? SharedTasks.cleanName(me) else { return 0 }
        var ticked = self
        ticked.mine = name
        ticked.person = nil
        return ticked.apply(to: refs, today: today).filter(extra).count
    }

    public func matches(_ ref: TaskRef, today: DateOnly) -> Bool {
        if let me = mine, !Self.isMine(ref.task, me: me) { return false }
        if let person, !Self.isFor(ref.task, person: person) { return false }
        if !whens.isEmpty, !whens.contains(where: { $0.matches(ref.task, today: today) }) { return false }
        if !marks.isEmpty, !marks.contains(where: { $0.matches(ref.task) }) { return false }
        if !energies.isEmpty {
            guard let own = ref.task.energy, energies.contains(own) else { return false }
        }
        if !tags.isEmpty {
            let own = Set(ref.task.tags.map { NoteIndex.normalized($0) })
            if own.isDisjoint(with: tags) { return false }
        }
        return true
    }

    public func apply(to refs: [TaskRef], today: DateOnly) -> [TaskRef] {
        // Build 330: what is put aside for someday shows only when it is asked for.
        let shown = marks.contains(.someday) ? refs : refs.filter { !$0.task.isSomeday }
        return isEmpty ? shown : shown.filter { matches($0, today: today) }
    }

    /// The tags worth offering as boxes: the ones actually on these actions, plus any already
    /// ticked.
    ///
    /// **The ticked ones are always included**, which is build 175's rule about a control that
    /// can show nothing chosen: a tag whose last action another row has just ruled out would
    /// otherwise vanish from the row while still narrowing the list, and there would be no box
    /// left to untick.
    public static func tagChoices(among refs: [TaskRef], including ticked: Set<String> = []) -> [String] {
        var found = Set(ticked.map { NoteIndex.normalized($0) })
        for ref in refs {
            for tag in ref.task.tags {
                let name = NoteIndex.normalized(tag)
                // `#next` has its own box under Marks. Two boxes for one thing is the fault
                // build 165 named: two words for one state, whichever is prettier.
                if name != Note.nextActionTag, name != Someday.tag, !TaskEnergy.isEnergyTag(name) { found.insert(name) }
            }
        }
        return found.sorted()
    }

    /// The filter in plain words, for the line shown while the boxes are folded away.
    ///
    /// **Never empty**, so the screen can always say what it is showing — build 157's rule
    /// that a search must never be invisible, in a new place.
    public var summary: String {
        var parts: [String] = []
        if mine != nil { parts.append("Mine") }
        if let person { parts.append(SharedTasks.possessive(person)) }
        if !whens.isEmpty {
            parts.append(When.allCases.filter { whens.contains($0) }.map(\.label).joined(separator: " or "))
        }
        if !marks.isEmpty {
            parts.append(Mark.allCases.filter { marks.contains($0) }.map(\.label).joined(separator: " or "))
        }
        if !energies.isEmpty {
            parts.append(TaskEnergy.allCases.filter { energies.contains($0) }.map(\.label).joined(separator: " or "))
        }
        if !tags.isEmpty {
            parts.append(tags.sorted().map { "#\($0)" }.joined(separator: " or "))
        }
        return parts.isEmpty ? "Every open action" : parts.joined(separator: " · ")
    }
}
