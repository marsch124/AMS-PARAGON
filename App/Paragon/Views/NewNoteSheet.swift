import SwiftUI
import ParagonCore

/// The six things this sheet can make. Five are kinds of note; the sixth writes a line
/// into the Inbox instead of making anything.
///
/// It is its own type rather than `ParaKind` because a capture is not a kind of note, and
/// pretending it is would put it in the sidebar, the Map and the review.
///
/// **An Aspiration is a button of its own since build 199**, his ask: *"We need a sixth
/// button."* Before it, an aspiration was a **Goal** with a chip below reading "What kind of
/// goal", so the one word he most wanted to reach was a setting inside something else. It
/// writes `horizon: life`, which is what that chip wrote — no vault touched, nothing to
/// migrate. Aspiration and Goal share `ParaKind.goal`, so nothing else in the app has to
/// know there are two buttons.
enum NewThing: String, CaseIterable, Identifiable {
    case aspiration, goal, project, area, resource, capture

    var id: String { rawValue }

    /// The name on the button. **"Capture", not "Quick capture"** — six buttons in one row
    /// is not wide enough for the long name, and he agreed to the short one.
    var name: String {
        switch self {
        case .aspiration: return GoalWording.aspiration
        case .goal: return "Goal"
        case .project: return "Project"
        case .area: return "Area"
        case .resource: return "Resource"
        case .capture: return "Inbox"
        }
    }

    /// The kind of note it makes. A capture has none; nothing may read this without first
    /// asking `isCapture`.
    var kind: ParaKind {
        switch self {
        case .aspiration, .goal: return .goal
        case .project: return .project
        case .area: return .area
        case .resource: return .resource
        case .capture: return .inbox
        }
    }

    /// The `horizon:` line a new goal note carries. Nil for everything that is not a goal.
    var horizon: GoalHorizon? {
        switch self {
        case .aspiration: return .life
        case .goal: return .year
        default: return nil
        }
    }

    var isCapture: Bool { self == .capture }

    /// Capture wears the **Inbox** tint, not a new colour: that is where it goes, and a tint
    /// in this app is a claim about what a thing is (build 169).
    var tint: Color { kind.tint }

    /// The button to start on when the sheet opens from a section. **Written out rather than
    /// matched on `kind`**: Aspiration and Goal share `.goal`, so a search by kind would land
    /// on whichever came first in `allCases` and the Goals row would open the sheet on
    /// Aspiration (build 199).
    static func forSection(_ section: SidebarSection?) -> NewThing? {
        switch section {
        // Today's **+** starts on Capture (build 230, his ask): Today is where the day's loose
        // ends turn up, so the quickest thing is the first thing offered. The other five are
        // one press away at the top of the same screen.
        case .today?: return .capture
        case .aspirations?: return .aspiration
        case .kind(.goal)?: return .goal
        case .kind(.project)?: return .project
        case .kind(.area)?: return .area
        case .kind(.resource)?: return .resource
        default: return nil
        }
    }
}

/// The one door into making something: five buttons across the top — Goal, Project, Area,
/// Resource, Capture — then the name, then everything else as chips.
///
/// **Build 185, and the shape is his.** His words about the old sheet: *"This is a very sad
/// entry page. I would like to have: Goal, Project, Area, Resource, Quick Capture — all five
/// with buttons at the top, then we can have the name field."* Pressing **Capture** swaps the
/// lower half for the capture screen, so one sheet answers "I want to put something into
/// PARAGON" however the thought arrives.
///
/// **The capture half is not written twice.** It is `QuickCaptureView` with `embedded: true`,
/// the very view the menu bar item, ⇧⌘N and the phone's button use. Two capture screens that
/// could answer differently is the fault build 162 fixed for "what serves what".
///
/// **The settings are chips, not `Picker` rows** — he chose that from a preview
/// (https://claude.ai/artifact/67nAaem7sj89DyZGZBiXDQ). They use the app's two-state language
/// from build 142: set is the tint filled with a solid border, not set is grey with a dashed
/// one. A `Picker` row in a sheet reads as a form to fill in; a chip reads as a fact you can
/// press, which is what the note header has taught him everywhere else.
struct NewNoteSheet: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var isPhone: Bool { sizeClass == .compact }
    #else
    private var isPhone: Bool { false }
    #endif

    @State private var thing: NewThing = .project
    /// Build 299: the choice used last time, for screens with no kind of their own.
    @AppStorage("newNoteLastThing") private var lastThing = NewThing.project.rawValue
    @State private var title = ""
    @State private var target = ""
    /// The goal this note serves: an aspiration for a dated goal or an area, any goal for a
    /// project.
    @State private var servesGoal = ""
    @State private var parentArea = ""
    /// The area a new project is in, as its `area:` line will say it (build 269).
    @State private var inArea = ""
    @State private var template = ""
    /// Tags for the new note. His ask, build 187: he wants to see the tags he already has at
    /// the moment he is making the note, so he does not write a second one meaning the same.
    @State private var tags: [String] = []
    @FocusState private var nameFocused: Bool
    /// Round 9 (build 316): **Save** was pressed with no name; a red line under the field says so.
    @State private var nameMissing = false
    /// Why the note could not be made (the name is taken). The screen stays open with it.
    @State private var problem: String?
    /// What is typed under **Capture**, kept here so another tile does not throw it away.
    @State private var captureDraft = ""
    /// Build 433: a list is open over this screen, so Escape and Return wait for it.
    @State private var listOpen = false
    /// Build 425: the note made while words under **Capture** were still waiting: those stay.
    @State private var madeFirst: String?

    private var hasWords: Bool {
        canCreate || !captureDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            thingRow
            if thing.isCapture {
                if let madeFirst {
                    Text("\u{201C}\(madeFirst)\u{201D} is made. These words are not saved yet.")
                        .font(Txt.label)
                        .foregroundStyle(Theme.attention.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("new.captureLeft")
                }
                QuickCaptureView(embedded: true, staysOpen: canCreate, draft: $captureDraft)
            } else {
                notePane
            }
        }
        .hearsOpenLists($listOpen)
        .padding(isPhone ? 14 : 20)
        .frame(minWidth: sheetMinWidth)
        // The phone's sheet is the whole screen, so the content is pinned to the top and the
        // footer pushed to the foot. On the Mac the sheet takes the size of what is in it.
        .frame(maxWidth: fillOnPhone, maxHeight: fillOnPhone, alignment: .topLeading)
        // 1.0: Cancel and Create at the top right on the Mac (Escape, Return, ⌘S), in the
        // navigation bar on the iPhone. `SheetChrome` in Look.swift is the one shape.
        // Round 9 (build 316): **Save** keeps its full colour while the name is empty (it was
        // pale). Pressed with no name it saves nothing and puts the cursor in **Name**.
        .sheetChrome(title: "New", tint: tint(for: thing), actionTitle: "Save",
                     canAct: true, showsAction: !thing.isCapture,
                     cancel: { if !listOpen { dismiss() } }, act: create)
        // A swipe down is easily made by accident; with words in it, only Cancel closes this.
        .interactiveDismissDisabled(hasWords)
        .onChange(of: title) { _, _ in problem = nil }
        .onAppear {
            if let match = NewThing.forSection(model.section) {
                thing = match
            } else if let last = NewThing(rawValue: lastThing) {
                thing = last
            }
            // Opened by "What is next for this goal?" (build 271): the kind first, then the
            // goal, because choosing a kind clears the goal (`pick(_:)`). Taken once; the model
            // forgets it, so a later New Note starts plain.
            if let preset = model.takeNewNotePreset() {
                thing = preset.thing
                servesGoal = preset.servesGoal
            }
            template = defaultTemplateName
            // The sheet exists to be typed into. Focus does not always take in the same turn
            // the view appears, so it is asked for again on the next one.
            DispatchQueue.main.async { nameFocused = !thing.isCapture }
        }
        // Each kind has its own templates, so the choice starts again at its default.
        .onChange(of: thing) { _, new in
            template = defaultTemplateName
            lastThing = new.rawValue
        }
    }

    /// A phone sheet may not be given a minimum width wider than the phone (build 158).
    /// 480 rather than build 185's 420: six buttons across the top, not five (build 199).
    private var sheetMinWidth: CGFloat? { isPhone ? nil : 480 }

    /// Written out rather than a ternary with `nil` in one arm: `.infinity` is a member of
    /// `CGFloat`, not of `CGFloat?`, and there is no compiler here to settle it.
    private var fillOnPhone: CGFloat? {
        if isPhone { return CGFloat.infinity }
        return nil
    }

    // MARK: The six buttons

    /// **An `HStack`, not a `WrappingHStack`.** A chooser reads as a set of equal cells, and
    /// build 138's wrapping layout gives every child its natural width — which would leave
    /// six ragged buttons, some on a second line. Instead the sheet is 60pt wider on the Mac
    /// and each label is allowed to shrink a little on the phone.
    private var thingRow: some View {
        HStack(spacing: 6) {
            ForEach(NewThing.allCases) { choice in
                ThingChoice(thing: choice,
                            chosen: thing == choice,
                            symbol: symbol(for: choice),
                            tint: tint(for: choice)) { pick(choice) }
            }
        }
    }

    /// The star for an aspiration, the target for a goal with a date. The two are not the
    /// same thing (build 168), and these two buttons are where he first meets the difference.
    private func symbol(for choice: NewThing) -> String {
        switch choice {
        case .aspiration: return ChainSymbol.aspiration
        case .goal: return ChainSymbol.datedGoal
        case .capture: return "tray.and.arrow.down"
        default: return SidebarSection.kind(choice.kind).markName
        }
    }

    /// And its colour, decided with its symbol: the deeper gold goes with the star (build 189).
    private func tint(for choice: NewThing) -> Color {
        switch choice {
        case .aspiration: return ChainTint.aspiration
        case .goal: return ChainTint.datedGoal
        default: return choice.tint
        }
    }

    // MARK: Making a note

    private var notePane: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Name")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                TextField("What is it called?", text: $title)
                    .textFieldStyle(.seen)
                    .focused($nameFocused)
                    .onSubmit(create)
                    .accessibilityIdentifier("new.name")
                if nameMissing && !canCreate {
                    Text("Give it a name first.")
                        .font(Txt.label)
                        .foregroundStyle(Color.red)
                        .accessibilityIdentifier("new.name.missing")
                }
                if let problem {
                    Text(problem)
                        .font(Txt.label)
                        .foregroundStyle(Color.red)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("new.name.problem")
                }
            }

            Text(hint)
                .font(Txt.label)
                .foregroundStyle(.soft)
                .fixedSize(horizontal: false, vertical: true)

            // No fold. He tried build 119's "More" toggle and asked for everything to be
            // on screen at once (build 121), so the settings are simply here. There is always
            // at least the tags chip, so the divider is always earned.
            Divider()
            settingsChips

            if isPhone { Spacer(minLength: 12) }
        }
    }

    /// **Build 186, from his screenshot of the phone**: Cancel and Create were two blue words in
    /// the bottom corner. `SheetFooter` (Theme.swift) is where that is put right, for every
    /// sheet at once since build 191.
    private var footer: some View {
        SheetFooter(actionTitle: "Save", tint: tint(for: thing), canAct: true,
                    cancel: { dismiss() }, act: create)
    }

    private var canCreate: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty }

    /// What a note can be given as it is made, each one a chip you press. Only the chips that
    /// apply to the chosen kind are drawn, so the row stays short without anything folded away.
    private var settingsChips: some View {
        WrappingHStack(spacing: 8, lineSpacing: 8) {
            // **The "What kind of goal" chip is gone (build 199).** The button at the top now
            // says which kind is being made, and two controls for one state is build 165's
            // fault. A target date belongs to a goal with a date, so it keeps the family gold.
            if thing == .goal {
                DateChip(name: "Target",
                         emptyLabel: "Set a target date\u{2026}",
                         tint: ChainTint.datedGoal,
                         text: $target)
            }
            if let serves = serves {
                // The chip takes the colour of the thing it names, not of the note being made.
                PickerChip(name: serves.name,
                           emptyLabel: serves.empty,
                           noneLabel: "Nothing yet",
                           markName: ChainSymbol.datedGoal,
                           tint: servesGoal.isEmpty ? ChainTint.datedGoal
                               : ChainTint.forGoal(named: servesGoal, in: model.index),
                           options: serves.options,
                           choice: $servesGoal,
                           make: makeOption(serves))
            }
            if thing == .project {
                // **In area…** (build 269), the same choice as the button at the top of a
                // project. Never hidden when there are no areas yet: the list can make one
                // (build 203's rule — a control that vanishes removes the way to fill it).
                PickerChip(name: "In area",
                           emptyLabel: "In area\u{2026}",
                           noneLabel: "In no area",
                           markName: ChainSymbol.area,
                           tint: ParaKind.area.tint,
                           options: areaOptions,
                           choice: $inArea,
                           make: makeAreaOption(),
                           identifier: "new.inArea")
            }
            if thing == .area, !possibleParents.isEmpty {
                PickerChip(name: "Part of another area",
                           emptyLabel: "Part of\u{2026}",
                           noneLabel: "An area of its own",
                           markName: "arrow.turn.left.up",
                           tint: ParaKind.area.tint,
                           options: possibleParents.map { ChipOption(value: $0.displayTitle, label: $0.displayTitle) },
                           choice: $parentArea)
            }
            NewNoteTagsChip(model: model, tags: $tags)
            if templateChoices.count > 1 {
                PickerChip(name: "Template",
                           emptyLabel: "Template",
                           noneLabel: nil,
                           markName: SidebarSection.templates.markName,
                           tint: SidebarSection.templates.tint,
                           options: templateOptions,
                           choice: $template)
            }
        }
        .lineLimit(1)
    }

    /// What the **Serves…** chip offers differs per kind, so it is settled here rather than
    /// in the ViewBuilder (build 58).
    private struct ServesChoice {
        let name: String
        let empty: String
        let options: [ChipOption]
        /// What **Add** in this list makes. **The chip already says which kind it wants**, so
        /// making one is never a second question (build 165: two controls for one state).
        /// A project serves a goal with a date; a goal and an area serve an aspiration.
        /// The kinds this list can make, **the one the chip is for first** — that is the one
        /// Return commits.
        let makes: [GoalHorizon]
        let makePrompt: String
        let makeHint: String
    }

    private var serves: ServesChoice? {
        switch thing {
        // **No `guard` on the list being empty any more (build 203).** The chip used to
        // disappear when you had no goals yet, which is exactly when you most want to make
        // one — and the first project in a fresh vault could therefore serve nothing.
        case .goal:
            // One kind in the list, so no headings: the popover's own title already says
            // which (build 169 — a label that repeats the screen carries no information).
            return ServesChoice(name: "Serves aspiration",
                                empty: "Serves an aspiration\u{2026}",
                                options: aspirationOptions(grouped: false),
                                makes: [.life],
                                makePrompt: "Search or name a new aspiration",
                                makeHint: GoalWording.aspirationRule)
        case .project:
            // **Two headings, the goals with a date first** (build 204, his question about
            // nesting). A project delivers a dated goal, so those lead — the same ordering
            // rule `NoteGoalOptions` has followed since build 140, which this chip had never
            // picked up: it listed every goal note in vault order, stars and targets mixed.
            return ServesChoice(name: "Serves goal",
                                empty: "Serves a goal\u{2026}",
                                options: datedGoalOptions() + aspirationOptions(grouped: true),
                                makes: [.year, .life],
                                makePrompt: "Search or name a new one",
                                makeHint: "A new goal has no target date yet; set one on the goal itself.")
        // An area holds an aspiration — the other half of "no project or area serves this",
        // which the sheet has never been able to answer (build 134).
        case .area:
            return ServesChoice(name: "Serves aspiration",
                                empty: "Serves an aspiration\u{2026}",
                                options: aspirationOptions(grouped: false),
                                makes: [.life],
                                makePrompt: "Search or name a new aspiration",
                                makeHint: GoalWording.aspirationRule)
        default:
            return nil
        }
    }

    /// Built in a plain function, never inline in the ViewBuilder: a struct carrying a
    /// closure is where Swift's inference has given up before (builds 152 and 154).
    private func makeOption(_ serves: ServesChoice) -> PickerChip.MakeOption {
        var actions: [PickerChip.MakeAction] = []
        for horizon in serves.makes {
            actions.append(makeAction(horizon))
        }
        return PickerChip.MakeOption(prompt: serves.makePrompt, hint: serves.makeHint, actions: actions)
    }

    /// One button. A function each, never a `.map` with a closure inside a struct init: that
    /// is the inference cliff builds 152 and 154 both fell off.
    private func makeAction(_ horizon: GoalHorizon) -> PickerChip.MakeAction {
        let isAspiration = horizon == .life
        return PickerChip.MakeAction(title: isAspiration ? "Add aspiration" : "Add goal",
                                     symbol: isAspiration ? ChainSymbol.aspiration : ChainSymbol.datedGoal) { name in
            makeGoal(named: name, horizon: horizon)
        }
    }

    /// Makes the aspiration or the goal and hands back its **title**, which is what a `goal:`
    /// line carries and what `goalOptions` uses as its value — so the two cannot drift.
    ///
    /// **Build 272: the name is checked first, and every reason is said inside the popover.**
    /// A name already in use chooses that goal; before, `makeNoteQuietly` raised an alert
    /// behind the popover (builds 238 and 246), and for a goal of the *other* kind — the two
    /// share the `Goals` folder, so the file name is taken — it did that every time.
    private func makeGoal(named name: String, horizon: GoalHorizon) -> PickerChip.MakeOutcome {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return .problem("Write a name first.") }
        let check = ServingNote.check(goalNamed: trimmed, horizon: horizon, among: model.notes)
        if case .choose(let taken) = check { return .chosen(taken.title) }
        if let words = nameProblem(check) { return .problem(words) }
        do {
            guard let note = try model.makeNoteSayingWhy(kind: .goal, title: trimmed,
                                                         extraFrontmatter: [("horizon", horizon.rawValue)])
            else { return .problem("No folder of notes is open.") }
            return .chosen(note.title)
        } catch {
            return .problem(makeProblem(error, name: trimmed))
        }
    }

    /// What the box says when a name cannot be used. Nil for the two answers that need no
    /// words (`free`, and `choose`, which picks the note). Plain sentences, and the second
    /// one says *why* the note is not simply picked.
    private func nameProblem(_ check: NameCheck) -> String? {
        switch check {
        case .free, .choose:
            return nil
        case .otherKind(let note):
            return "\u{201C}\(note.displayTitle)\u{201D} is already \(kindWords(of: note)). Use another name."
        case .ended(let note):
            return "\u{201C}\(note.displayTitle)\u{201D} is already \(kindWords(of: note)). "
                + "It is \(note.noteStatus.label.lowercased()), so it is not in the list. Use another name."
        }
    }

    /// "an area", "an aspiration" or "a goal with a date": the words the rest of the app uses
    /// (`GoalWording`), with the article.
    private func kindWords(of note: Note) -> String {
        if note.kind == .area { return "an area" }
        return (note.horizon ?? .year) == .life ? "an aspiration" : "a goal with a date"
    }

    /// Why the vault would not make the note, in words for the box (the same three reasons
    /// **Add a project…** gives). `makeNoteQuietly` put them in an alert instead.
    private func makeProblem(_ error: Error, name: String) -> String {
        if let vaultError = error as? VaultError {
            switch vaultError {
            case .noteAlreadyExists:
                // A note still coming from iCloud is not in the list yet, so only the vault
                // can say the name is taken.
                return "\u{201C}\(name)\u{201D} is already in the folder. It may still be coming from iCloud. "
                    + "Use another name."
            case .invalidTitle:
                return "That name cannot be used for a file. Use letters and numbers."
            default:
                break
            }
        }
        return error.localizedDescription
    }

    /// **`NoteIndex` decides what is in these lists and what order they come in**, so this
    /// picker cannot disagree with the Aspirations and Goals screens (build 162's rule). It
    /// also fixes something nobody had reported: `allGoals` was every goal note that was not
    /// archived, so a goal already marked **Done**, **Missed** or **Dropped** was still
    /// offered as something new work could serve.
    private func datedGoalOptions() -> [ChipOption] {
        goalOptions(model.index.datedGoals(), group: "Goals with a date")
    }

    private func aspirationOptions(grouped: Bool) -> [ChipOption] {
        goalOptions(model.index.aspirations(), group: grouped ? "Aspirations" : nil)
    }

    private func goalOptions(_ notes: [Note], group: String? = nil) -> [ChipOption] {
        notes.map {
            ChipOption(value: $0.title, label: $0.title, symbol: ChainSymbol.forGoal($0),
                       group: group, tint: ChainTint.forGoal($0))
        }
    }

    /// Every area that is not put away, each sub-area after its own area and named
    /// "Health › Yoga" — the same list and the same words as **In area…** on a project. The
    /// value is the area's title, which is what its `area:` line carries.
    private var areaOptions: [ChipOption] {
        model.index.areasInFamilyOrder().filter { !$0.isArchived }.map { area in
            ChipOption(value: area.displayTitle, label: ProjectAreaWording.name(of: area, in: model.index))
        }
    }

    /// One button, **Add area**: a list that lets you choose an area has to let you make one.
    /// A plain function, like `makeOption(_:)` above (builds 152 and 154).
    private func makeAreaOption() -> PickerChip.MakeOption {
        PickerChip.MakeOption(prompt: "Search or name a new area", hint: nil, actions: [makeAreaAction()])
    }

    private func makeAreaAction() -> PickerChip.MakeAction {
        PickerChip.MakeAction(title: "Add area", symbol: ChainSymbol.area) { name in
            makeArea(named: name)
        }
    }

    /// Makes the area without leaving this screen, and hands back the title its `area:` line
    /// will carry — the same value `areaOptions` uses, so the new one is chosen at once.
    private func makeArea(named name: String) -> PickerChip.MakeOutcome {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return .problem("Write a name first.") }
        // A name already in use chooses that area instead of failing: `makeNoteQuietly` would
        // raise an alert behind this sheet and its popover (builds 238 and 246). Found by the
        // review of build 269. **Build 272: every other reason is said in the popover too**,
        // and an area that is put away is said to be, not chosen — the list does not offer it.
        let check = ServingNote.check(areaNamed: trimmed, among: model.notes)
        if case .choose(let taken) = check { return .chosen(taken.displayTitle) }
        if let words = nameProblem(check) { return .problem(words) }
        do {
            guard let note = try model.makeNoteSayingWhy(kind: .area, title: trimmed)
            else { return .problem("No folder of notes is open.") }
            return .chosen(note.displayTitle)
        } catch {
            return .problem(makeProblem(error, name: trimmed))
        }
    }

    private var templateOptions: [ChipOption] {
        templateChoices.map {
            ChipOption(value: $0.name, label: $0.isDefault ? "\($0.name) (default)" : $0.name)
        }
    }

    /// Switching kind starts the extras again: a goal picked for a project must not follow
    /// you to an area, and a chip would otherwise show a choice you never made.
    private func pick(_ choice: NewThing) {
        guard choice != thing else { return }
        thing = choice
        problem = nil
        servesGoal = ""
        parentArea = ""
        inArea = ""
        target = ""
        // The name field may not exist yet in this turn — coming back from Capture it is
        // only being made now — so the focus is asked for on the next one (build 119).
        DispatchQueue.main.async { nameFocused = !choice.isCapture }
    }

    /// The templates that make this kind of note. More than one and you get to choose.
    private var templateChoices: [TemplateFile] {
        thing.isCapture ? [] : model.templates(for: thing.kind)
    }

    private var defaultTemplateName: String { templateChoices.first?.name ?? "" }

    /// Areas a new one can be made under. One level, so only the areas that are not
    /// already sub-areas themselves.
    private var possibleParents: [Note] {
        model.index.areaTree().map(\.area).filter { !$0.isArchived }
    }

    /// One sentence. The full description of each kind lives in the manual, which is
    /// searchable; a paragraph here was read once and skipped ever after.
    private var hint: String {
        switch thing {
        case .project: return "An outcome with an end. Its tasks are mirrored to a Reminders list of the same name."
        case .area: return "An ongoing responsibility with a standard to keep. Its tasks go to Reminders too."
        case .aspiration: return "\(GoalWording.aspirationRule) Never synced to Reminders \u{2014} the work lives in the goals with dates that point at it."
        case .goal: return "\(GoalWording.datedGoalRule) Not synced to Reminders; its work lives in projects."
        default: return "Reference material. No dates, no Reminders \u{2014} link it from wherever it is useful with [[brackets]]."
        }
    }

    private func create() {
        guard !thing.isCapture, !listOpen else { return }
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            // Nothing to save yet: the cursor goes to the name, and the field says what is missing.
            nameMissing = true
            nameFocused = true
            return
        }
        let kind = thing.kind
        var extra: [(String, String)] = []
        if kind == .area, !parentArea.isEmpty {
            extra.append(("parent", parentArea))
        }
        if (kind == .area || kind == .project), !servesGoal.isEmpty {
            extra.append(("goal", servesGoal))
        }
        // `set` replaces the template's own empty `area:` line rather than adding a second.
        if kind == .project, !inArea.isEmpty {
            extra.append(("area", inArea))
        }
        if let horizon = thing.horizon {
            extra.append(("horizon", horizon.rawValue))
            let t = target.trimmingCharacters(in: .whitespaces)
            if horizon != .life, DateOnly(t) != nil { extra.append(("target", t)) }
            if horizon != .life, !servesGoal.isEmpty { extra.append(("goal", servesGoal)) }
        }
        let chosen = templateChoices.contains { $0.name == template } ? template : nil
        // Closed only when the note is there. The reason is said here, not in an alert behind
        // this sheet, and everything he chose is still on screen.
        do {
            guard let note = try model.makeNoteSayingWhy(kind: kind, title: trimmed, extraFrontmatter: extra,
                                                         tags: tags, template: chosen) else {
                problem = "No folder of notes is open."
                return
            }
            model.show(note)
            // Build 425: words typed under Capture are not thrown away with the page.
            guard captureDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                madeFirst = trimmed
                title = ""
                tags = []
                thing = .capture
                return
            }
            dismiss()
        } catch {
            problem = makeProblem(error, name: trimmed)
            nameFocused = true
        }
    }
}

/// One of the five, in its own colour. A row of these rather than a segmented picker: the
/// colours are the same ones the sidebar and the Map use, so the choice is recognised rather
/// than read.
private struct ThingChoice: View {
    let thing: NewThing
    let chosen: Bool
    let symbol: String
    let tint: Color
    let choose: () -> Void

    var body: some View {
        Button(action: choose) {
            VStack(spacing: 5) {
                // Round 5: an unchosen tile is not faded. Its icon is the part's own line
                // colour at full strength on a clear ground; the filled disc and the frame
                // are what say "this one".
                if chosen {
                    KindBadge(kind: thing.kind, size: 18, markName: symbol, tint: tint)
                } else {
                    MarkImage(symbol, size: 16)
                        .foregroundStyle(tint.ink)
                        .frame(width: 18, height: 18)
                        .accessibilityLabel(thing.kind.displayName)
                }
                Text(thing.name)
                    .font(Txt.label)
                    .fontWeight(chosen ? .semibold : .regular)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            // Round 9 (build 316): 5 points at each side (it was 2), so "Aspiration" and
            // "Resource" no longer touch the tile's edge; the word shrinks a little sooner.
            .padding(.horizontal, 5)
            .foregroundStyle(tint.capsuleWords)
            .background(tint.opacity(chosen ? 0.12 : 0), in: RoundedRectangle(cornerRadius: 9))
            .overlay(
                RoundedRectangle(cornerRadius: 9)
                    .strokeBorder(chosen ? tint : Color.secondary.opacity(0.3),
                                  lineWidth: chosen ? 1.5 : 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 9))
        }
        .buttonStyle(.plain)
        // "Make a new aspiration" rather than "Make a aspiration": six names now, and one of
        // them starts with a vowel.
        .help(thing.isCapture ? "Write a line straight into the Inbox" : "Add a new \(thing.name.lowercased())")
        // "new.project" and so on, for the screen tests (build 192).
        .accessibilityIdentifier("new.\(thing.rawValue)")
    }
}

// MARK: The chips

/// One line in a chip's list. A struct rather than a tuple, because a `ForEach` id is a key
/// path and a key path cannot address a tuple member (build 61).
struct ChipOption: Identifiable {
    let value: String
    let label: String
    var symbol: String? = nil
    /// The heading this option sits under. **Nil for a list with no headings**, which is what
    /// Template and "Part of another area" pass, so those are unchanged (build 204).
    var group: String? = nil
    /// Its own colour, when one option's colour is not the chip's. An aspiration is a deeper
    /// gold than a goal with a date, and the two sit in one list here — build 189's rule that
    /// the colour and the symbol are decided in one breath.
    var tint: Color? = nil

    var id: String { value }
}

/// A setting you press, drawn in the app's two-state language (build 142): chosen is the
/// tint filled with a solid border, not chosen is grey with a dashed one.
private struct ChipLabel: View {
    let text: String
    let markName: String
    let tint: Color
    let isSet: Bool

    var body: some View {
        MarkLabel(text, markName, text: .body)
            .font(Txt.value)
            .lineLimit(1)
            .foregroundStyle(isSet ? tint.capsuleWords : Color.primary.opacity(0.62))
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .background(tint.opacity(isSet ? 0.16 : 0), in: Capsule())
            .overlay(
                Capsule().strokeBorder(isSet ? tint.opacity(0.8) : Color.secondary.opacity(0.55),
                                       style: StrokeStyle(lineWidth: isSet ? 1.3 : 1.2,
                                                          dash: isSet ? [] : [4, 3]))
            )
            .contentShape(Capsule())
    }
}

/// One choice out of a list. A popover and not a `Menu`: `ProjectDeadlineChip` and
/// `NoteTagsChip` are both built this way and are known to behave on both platforms, and a
/// popover can hold a heading saying what is being chosen.
private struct PickerChip: View {
    /// What is being chosen. The heading of the popover, and the tooltip.
    let name: String
    /// The chip's words while nothing is chosen.
    let emptyLabel: String
    /// The first row, for choosing nothing. Nil when there must always be an answer.
    let noneLabel: String?
    let markName: String
    let tint: Color
    let options: [ChipOption]
    @Binding var choice: String
    /// Making one from inside the list, when this list is one that can be added to. Nil when
    /// the choices are fixed (build 203).
    var make: MakeOption? = nil
    /// The name the screen tests find it by. Put on the button itself, before the popover,
    /// the shape the time button has (build 249). Nil for the chips no test looks for.
    var identifier: String? = nil
    @State private var showing = false
    @State private var draft = ""
    /// Why the last press made nothing (build 272). Said inside the popover, and cleared as
    /// soon as the name changes or the list is opened again.
    @State private var notice: String? = nil

    private var chosen: ChipOption? { options.first { $0.value == choice } }
    @FocusState private var searching: Bool

    /// Build 433: a list with more than six names, and every list one can add to, has one field on
    /// top that narrows the list as he types.
    private var hasField: Bool { make != nil || options.count > FilingOrder.shortList }
    private var typed: Bool { !PickSearch.fold(draft).isEmpty }
    /// Worked out when the words change, never once per row.
    @State private var hits: [PickItem<String>] = []
    /// The value of the row Return takes: never its place, which changes when the options do.
    @State private var marked: String?

    /// The options shown.
    private var matches: [ChipOption] {
        guard typed else { return options }
        let byValue = Dictionary(options.map { ($0.value, $0) }, uniquingKeysWith: { first, _ in first })
        return hits.compactMap { byValue[$0.id] }
    }

    private func find() {
        hits = typed ? PickSearch.hits(draft, in: options.map { PickItem(id: $0.value, name: $0.label) }) : []
        marked = typed ? SearchLists.forReturn(draft, hits: hits, canMake: make != nil) : nil
    }

    private func move(_ step: Int) -> KeyPress.Result {
        let shown = matches.map(\.value)
        guard !shown.isEmpty else { return .ignored }
        let now = shown.firstIndex { $0 == marked }
        marked = shown[now.map { min(max($0 + step, 0), shown.count - 1) } ?? (step > 0 ? 0 : shown.count - 1)]
        return .handled
    }

    /// Return takes the marked row: the very name typed, or one reached with an arrow key.
    /// Otherwise it makes the kind this list is for, as it always did.
    private func pressReturn() {
        if let marked, matches.contains(where: { $0.value == marked }) {
            choice = marked
            draft = ""
            showing = false
        } else if typed, let first = make?.actions.first {
            commitDraft(first)
        }
    }

    /// What the buttons under the field do. A struct rather than loose parameters, so a list
    /// that cannot be added to passes nothing at all.
    struct MakeOption {
        /// The placeholder in the field.
        let prompt: String
        /// One line under the buttons saying what will be made. Nil for none.
        let hint: String?
        /// **One button per kind this list can make.** Two on a project's **Serves goal**,
        /// because that list offers both kinds to pick from — and a list that lets you choose
        /// an aspiration has to let you make one (build 204, his question).
        let actions: [MakeAction]
    }

    /// One button: what it is called, its symbol, and what it makes.
    struct MakeAction: Identifiable {
        let title: String
        let symbol: String
        /// Makes the thing and says which value to choose, or why nothing was made.
        let make: (String) -> MakeOutcome

        var id: String { title }
    }

    /// What pressing a make button came to (build 272). **A reason is handed back and said in
    /// the popover**, never put in an alert: an alert raised behind a popover is two
    /// presentations at once (builds 238 and 246), and the field keeps the owner's words so a
    /// second try costs nothing — the shape `AddServingNoteBox` has had since build 269.
    enum MakeOutcome {
        /// Made, or already there: choose this value and close the list.
        case chosen(String)
        /// Nothing was made. Plain words for the popover.
        case problem(String)
    }

    /// The options split under their headings, in the order they were handed over. Worked out
    /// here rather than in the body: a `@ViewBuilder` takes views, not loops (build 58).
    private var grouped: [OptionGroup] {
        // `heading`, never `name`: this struct already has a `name` and a local of the same
        // name inside it is how build 150 lost an afternoon.
        var order: [String] = []
        var byHeading: [String: [ChipOption]] = [:]
        for option in matches {
            let heading = typed ? "" : option.group ?? ""
            if byHeading[heading] == nil { order.append(heading) }
            byHeading[heading, default: []].append(option)
        }
        var groups: [OptionGroup] = []
        for heading in order {
            groups.append(OptionGroup(name: heading.isEmpty ? nil : heading,
                                      options: byHeading[heading] ?? []))
        }
        return groups
    }

    /// A struct, not a tuple: a `ForEach` id is a key path and a key path cannot address a
    /// tuple member (build 61, sixth time).
    struct OptionGroup: Identifiable {
        let name: String?
        let options: [ChipOption]

        var id: String { name ?? "" }
    }

    var body: some View {
        Button {
            showing = true
        } label: {
            ChipLabel(text: chosen?.label ?? emptyLabel,
                      markName: chosen?.symbol ?? markName,
                      tint: tint,
                      isSet: chosen != nil)
                .helpWhenClosed(name, open: showing)
        }
        .buttonStyle(.plain)
        // The words on the chip, set explicitly so both platforms read the same sentence.
        .accessibilityLabel(chosen?.label ?? emptyLabel)
        .accessibilityIdentifier(identifier ?? "")
        .reportsOpenList(showing)
        .popover(isPresented: $showing) { list }
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name)
                .font(Txt.label.weight(.semibold))
            if hasField {
                TextField(make?.prompt ?? "Search by name", text: $draft)
                    .textFieldStyle(.seen)
                    .autocorrectionDisabled()
                    .focused($searching)
                    .onSubmit(pressReturn)
                    .submitScope()
                    .onKeyPress(.downArrow) { move(1) }
                    .onKeyPress(.upArrow) { move(-1) }
                    // A reason belongs to the name it was given for.
                    .onChange(of: draft) { _, _ in notice = nil; find() }
                    .accessibilityIdentifier("new.pick.search")
            }
            if let make = make {
                // The same shape the tag list has had since build 145: a field at the top for
                // the one you have not made yet. His ask — *"Would it be possible to add a
                // Goal from this picker?"* — and leaving the sheet to make it was the only
                // answer before, which is this project's oldest recurring fault (132, 134,
                // 140, 144, 165, 167): the answer belongs where the question is asked.
                HStack(spacing: 6) {
                    ForEach(make.actions) { action in
                        Button { commitDraft(action) } label: {
                            MarkLabel(action.title, action.symbol)
                        }
                        .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    Spacer(minLength: 0)
                }
                // **The hint gets a line of its own.** Sharing a row with the button squeezed
                // it until it read "Made without a target date; set one on…" — build 138, and
                // his screenshot caught it before I did.
                if let hint = make.hint {
                    Text(hint)
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // **Why nothing was made (build 272).** Orange is what this app means by "look
                // at this" and never red (build 167); on its own line, like the hint (build 138).
                if let notice {
                    Text(notice)
                        .font(Txt.label)
                        .foregroundStyle(Theme.attention.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("pick.notice")
                }
                Divider()
            }
            if typed, matches.isEmpty {
                Text("Nothing has \u{201C}\(draft.trimmingCharacters(in: .whitespaces))\u{201D} in it.")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .accessibilityIdentifier("new.pick.none")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    if let noneLabel, !typed {
                        row(ChipOption(value: "", label: noneLabel))
                    }
                    ForEach(grouped) { group in
                        if let name = group.name {
                            Text(name.uppercased())
                                .font(Txt.listSecond.weight(.semibold))
                                .foregroundStyle(.soft)
                                .padding(.top, 6)
                        }
                        ForEach(group.options) { option in
                            row(option)
                        }
                    }
                }
            }
            .frame(maxHeight: 240)
        }
        .padding(14)
        // 320, not 290: his goal titles were cut at "Be open, curious and flexible…".
        .frame(width: 320)
        .onAppear {
            notice = nil
            draft = ""
            find()
            // A long list is ready to type in; a short one leaves the keyboard down.
            if options.count > FilingOrder.shortList { DispatchQueue.main.async { searching = true } }
        }
        // The notes can change under an open list (iCloud, another window).
        .onChange(of: options.map { [$0.value, $0.label] }) { _, _ in find() }
        .presentationCompactAdaptation(.popover)
        // **The gold line under the first row was macOS, not us (build 202).** A plain
        // Button inside a popover takes keyboard focus the moment it opens, and the ring is
        // drawn in the user's accent colour — orange on his Mac — so it read as a second
        // selection arguing with the tick beside it. Same fault as build 197's yellow square
        // round the Inbox, in a new place.
        .focusEffectDisabled()
    }

    /// Makes it, chooses it, and closes the list. Nothing is opened: `makeNoteQuietly` leaves
    /// the window behind the sheet where it was.
    private func commitDraft(_ action: MakeAction) {
        let name = draft.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        switch action.make(name) {
        case .chosen(let value):
            notice = nil
            draft = ""
            choice = value
            showing = false
        case .problem(let words):
            // The list stays open and the name stays in the field (build 272).
            notice = words
        }
    }

    private func isMarked(_ option: ChipOption) -> Bool {
        marked == option.value
    }

    private func row(_ option: ChipOption) -> some View {
        Button {
            choice = option.value
            showing = false
        } label: {
            HStack(spacing: 8) {
                MarkImage(choice == option.value ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(choice == option.value ? tint : Color.secondary)
                if let symbol = option.symbol {
                    MarkImage(symbol)
                        .foregroundStyle(option.tint ?? tint)
                }
                Text(option.label)
                    .lineLimit(2)
                Spacer(minLength: 0)
            }
            .background(isMarked(option) ? tint.opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("new.pick.row.\(option.label)")
    }
}

/// The tags a new note is given, with every tag the vault already knows in the list.
///
/// **Build 187, his ask:** *"It's not always too easy to know what tags I have defined, and I
/// don't want two tags the same meaning, but slightly different names."* The list is
/// `TagChoices`, the very one the note header's tag chip opens, so the two can never offer
/// different tags — and each row says how much of the vault carries that tag, which is how a
/// near-duplicate shows itself.
private struct NewNoteTagsChip: View {
    @ObservedObject var model: AppModel
    @Binding var tags: [String]
    @State private var showing = false

    var body: some View {
        Button {
            showing = true
        } label: {
            ChipLabel(text: tags.isEmpty ? "Tags\u{2026}" : tags.map { "#\($0)" }.joined(separator: " "),
                      markName: SidebarSection.tags.markName,
                      tint: SidebarSection.tags.tint,
                      isSet: !tags.isEmpty)
                .helpWhenClosed("Tags for this note", open: showing)
        }
        .buttonStyle(.plain)
        .reportsOpenList(showing)
        .popover(isPresented: $showing) {
            TagChoices(model: model, title: "Tags for this note", chosen: $tags)
        }
    }
}

/// A date, chosen the one way this app chooses dates: `DateChoiceView`, where the field is
/// read and not the calendar (builds 136 and 137).
private struct DateChip: View {
    let name: String
    let emptyLabel: String
    let tint: Color
    @Binding var text: String
    @State private var picking = false

    private var current: DateOnly? { DateOnly(text.trimmingCharacters(in: .whitespaces)) }

    var body: some View {
        Button {
            picking = true
        } label: {
            ChipLabel(text: current.map { "\(name) \(DayWords.plain($0))" } ?? emptyLabel,
                      markName: "flag.checkered",
                      tint: tint,
                      isSet: current != nil)
                .helpWhenClosed(name, open: picking)
        }
        .buttonStyle(.plain)
        .popover(isPresented: $picking) {
            DateChoiceView(current: current,
                           clearTitle: current == nil ? nil : "Clear",
                           cancel: { picking = false }) { chosen in
                text = chosen?.description ?? ""
                picking = false
            }
        }
    }
}

extension ParaKind {
    /// "project", not "Projects". `displayName` names the list a note lands in, which is the
    /// wrong word for the single note you are about to make.
    var singularName: String {
        switch self {
        case .inbox: return "inbox note"
        case .project: return "project"
        case .area: return "area"
        case .resource: return "resource"
        case .archive: return "archived note"
        case .daily: return "daily note"
        case .goal: return "goal"
        }
    }
}

/// What a `[[link]]` to a note that does not exist yet offers: make that note.
///
/// The title is the link's own words and cannot be changed here — changing it would leave
/// the link pointing at nothing, which is the very thing this sheet is for. All that is left
/// to decide is what kind of note it should be. A link inside a work note makes a work note,
/// so the two sets stay apart without the sheet having to ask.
struct NoteFromLinkSheet: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var kind: ParaKind = .resource
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var isPhone: Bool { sizeClass == .compact }
    #else
    private var isPhone: Bool { false }
    #endif

    /// The work notes' own colour for a link inside a work note, else the chosen kind's.
    private var tint: Color {
        model.linkToCreate?.isWork == true ? SidebarSection.work.tint : kind.tint
    }

    /// A phone sheet may not be given a minimum width wider than the phone (build 158).
    private var sheetMinWidth: CGFloat? { isPhone ? nil : 380 }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(linkTitle)
                .font(Txt.sectionTitle.weight(.semibold))
                .textSelection(.enabled)
            if model.linkToCreate?.isWork == true {
                Text("A work note, kept with the rest of your work notes.")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
            } else {
                Picker("Type", selection: $kind) {
                    Text("Goal").tag(ParaKind.goal)
                    Text("Project").tag(ParaKind.project)
                    Text("Area").tag(ParaKind.area)
                    Text("Resource").tag(ParaKind.resource)
                }
                .pickerStyle(.segmented)
            }
            Text("The link becomes a real link as soon as the note is there.")
                .font(Txt.label)
                .foregroundStyle(.soft)
        }
        .padding(isPhone ? 14 : 20)
        .frame(minWidth: sheetMinWidth)
        .sheetChrome(title: "Add this note", tint: tint, actionTitle: "Save",
                     cancel: cancel, act: create)
    }

    private var linkTitle: String { model.linkToCreate?.title ?? "" }

    private func create() {
        model.createNoteFromLink(kind: kind)
        dismiss()
    }

    private func cancel() {
        model.linkToCreate = nil
        dismiss()
    }
}
