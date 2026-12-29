import SwiftUI
import ParagonCore

/// The weekly review: inbox, overdue work, and a health check of every active project and area.
///
/// **Build 266: every part under the summary folds, and starts folded.** His words after the
/// first week with steps 7 and 8: *"it's so many lines. I would say it's like 50 lines or
/// more, and that is a bit scary."* The first look is now the summary and one short heading per
/// part. Each heading says how many things are in its part, so nothing is hidden by folding it
/// (build 100), and **Open all** / **Close all** in the summary does every part at once.
struct ReviewView: View {
    @EnvironmentObject private var model: AppModel
    /// The week step 7 looks at once its arrows are pressed (build 263). Kept here rather than
    /// in the step itself: this view's state certainly outlives a scroll of the list.
    @State private var lookedWeek: WeekRef?
    /// The parts he has opened, one id per line (`ReviewView.parts`). **Folded by default**: the
    /// review's length was the whole complaint. One string for every part, steps 7 and 8
    /// included, so there is one answer to "is this open" — and its own key per platform, so
    /// opening a step on the phone does not open it on the Mac (build 161's pair).
    @AppStorage("reviewOpenParts") private var deskOpenText = ""
    @AppStorage("reviewOpenPartsPhone") private var phoneOpenText = ""
    // Round 352: true once he has opened or folded a part himself on this platform. From then
    // on a visit starts with the parts he left open (`ReviewOpening.openAtStartOfVisit`).
    @AppStorage("reviewOpenPartsByHand") private var deskChoseByHand = false
    @AppStorage("reviewOpenPartsByHandPhone") private var phoneChoseByHand = false
    /// Build 331: the loose tasks became step 3 and old steps 3 to 8 became 4 to 9. True once
    /// the two remembered texts above have been mapped to the new numbers (done once).
    @AppStorage("reviewStepsRenumbered331") private var stepsRenumbered = false
    /// **Build 312: the first part with something to do opens by itself**, once per visit
    /// (`ReviewOpening`, Core, tested). False until that has been done. `@State`, so it lasts
    /// while this screen is alive — the phone's push into a note and back is the same visit —
    /// and starts again the next time the review is opened. After it, what he opens and closes
    /// by hand is left alone.
    @State private var visitStarted = false
    /// The numbered step he is at (1 to 10), for the strip at the top (build 393).
    @State private var atStep = 1
    /// Build 394: where the strip ends on screen, the line a heading has to reach to be "here".
    @State private var stripBottom: CGFloat = 0
    /// Build 394: a press on a chip settles the step for a moment, while the list scrolls there.
    @State private var jumpedAt = Date.distantPast
    /// Build 394: where the headings stood once the list had come to rest after a chip press.
    /// The step chosen holds until the list moves away from there (he scrolls himself).
    @State private var restingTops: [String: CGFloat]?
    @State private var holdingChosen = false

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var isPhone: Bool { sizeClass == .compact }
    #else
    /// A plain stub, so the body never carries an `#if` in the middle of a modifier chain
    /// (build 148's lesson, and build 160's about this pair).
    private var isPhone: Bool { false }
    #endif

    /// Every part that folds, in the order they are drawn. The id is also the screen test's
    /// name for the heading: `review.part.<id>`.
    static let parts = ["due", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "noGoal"]

    /// The aspirations among the review's goals, and the dated goals. Two plain functions
    /// rather than work done inside the body: a `@ViewBuilder` takes views and nothing else
    /// (build 58).
    private func aspirations(_ report: ReviewReport) -> [GoalHealth] {
        report.goals.filter { ($0.note.horizon ?? .year) == .life }
    }

    private func datedGoals(_ report: ReviewReport) -> [GoalHealth] {
        report.goals.filter { ($0.note.horizon ?? .year) != .life }
    }

    var body: some View {
        let report = model.index.review(config: model.config)
        let due = model.dueForReview()
        ScrollViewReader { proxy in
        List(selection: model.noteSelection) {
            Group {
            // **Never folded**: it is the week in one block, and it holds the one button that
            // opens or closes every part below it (build 167: a control that governs what a
            // column shows belongs in that column).
            Section {
                ReviewSummary(report: report, dueForReview: due.count)
                ReviewOpenAllButton(opensAll: anyFolded(report)) { openOrCloseAll(report) }
            }

            // **Build 172: the review rhythm.** Until now the app asked about one thing only —
            // a project not marked reviewed for a week. A goal could sit untouched for two
            // years and never be mentioned. This section is every level of the chain on its
            // own rhythm, set under Settings › Review rhythm.
            //
            // Buttons, not tagged rows: most of these notes are listed again further down, and
            // two rows carrying the same selection tag is what made the Inbox unusable in
            // builds 71 to 74.
            Section {
                if isOpen("due") {
                    if due.isEmpty {
                        MarkLabel("Everything has been looked at recently", "checkmark.circle")
                            .foregroundStyle(.soft)
                    } else {
                        ForEach(due) { item in
                            ReviewDueRow(item: item)
                        }
                    }
                }
            } header: {
                ReviewPartHeading(title: "Due for a look", count: due.count, toDo: due.count,
                                  isOpen: openBinding("due"), part: "due")
            } footer: {
                if isOpen("due") {
                    // "Looked at" everywhere (build 270, his answer 3a): the button at the top
                    // of a goal, an aspiration or an area says the same words.
                    Text("\(DeviceWords.holdARow) for **I looked at it today**, and it leaves this list. The same button is at the top of an aspiration, a goal or an area. Each level has its own rhythm, set under Settings \u{203A} Review rhythm.")
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Section {
                if isOpen("1") {
                    if report.inboxOpenTasks == 0 {
                        MarkLabel("Inbox is empty", "checkmark.circle")
                            .foregroundStyle(.soft)
                    } else {
                        Button {
                            model.show(section: .inbox, notePath: model.vault?.config.inboxFile)
                        } label: {
                            MarkLabel("\(report.inboxOpenTasks) open \(report.inboxOpenTasks == 1 ? "item" : "items") to file into projects or areas", "tray")
                        }
                    }
                }
            } header: {
                ReviewPartHeading(title: "1. Empty the inbox", count: report.inboxOpenTasks,
                                  toDo: report.inboxOpenTasks, isOpen: openBinding("1"), part: "1")
            }

            // **Every numbered step is always drawn, even when it is empty** (build 171).
            // They used to appear only when they had something in them, so the walk through
            // the review read 1, 2, 4 on a good week and you could not tell a step you had
            // finished from one the app had decided not to show you. Build 100's rule: an
            // absence has to say it is an absence. Folded (build 266), a step is still its
            // heading, and the heading still counts what is in it.
            // Build 331: the loose tasks are step 3. Wrapped with step 2 in a `Group` so this
            // list stays at ten children.
            Group {
            Section {
                if isOpen("2") {
                    if report.overdueTasks.isEmpty {
                        MarkLabel("Nothing is overdue", "checkmark.circle")
                            .foregroundStyle(.soft)
                    } else {
                        ForEach(report.overdueTasks) { ref in
                            TaskRow(ref: ref, showNote: true) { model.toggle(ref) }
                                .tag(ref.notePath)
                        }
                    }
                }
            } header: {
                ReviewPartHeading(title: "2. Reschedule or drop overdue tasks", count: report.overdueTasks.count,
                                  toDo: report.overdueTasks.count, isOpen: openBinding("2"), part: "2")
            }
            LooseTasksStep(isOpen: openBinding("3"))
            }

            // **Build 175, both from his test.** He asked for two things here: steps 3 to 5
            // named what to *do*, the way 1 and 2 already were, and aspirations kept apart
            // from goals — "Goals and aspirations are mixed. Is it possible to separate
            // them?" They are two different questions, asked at different speeds (the review
            // rhythm says so: a year against a quarter), so they are two steps.
            Section {
                if isOpen("4") {
                    if aspirations(report).isEmpty {
                        MarkLabel("No aspirations yet", ChainSymbol.aspiration)
                            .foregroundStyle(.soft)
                    } else {
                        ForEach(aspirations(report)) { health in
                            GoalHealthRow(health: health)
                                .tag(health.note.relativePath)
                        }
                    }
                }
            } header: {
                ReviewPartHeading(title: "4. Read the aspirations again", count: aspirations(report).count,
                                  toDo: toDo("4", report, due.count), isOpen: openBinding("4"), part: "4")
            } footer: {
                // Build 176: the rule in one line, where the two kinds sit side by side.
                // A title string and a footer cannot be given together (build 157).
                if isOpen("4") {
                    Text(GoalWording.aspirationRule)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Section {
                if isOpen("5") {
                    if datedGoals(report).isEmpty {
                        MarkLabel("No goals with a date yet", ChainSymbol.datedGoal)
                            .foregroundStyle(.soft)
                    } else {
                        ForEach(datedGoals(report)) { health in
                            GoalHealthRow(health: health)
                                .tag(health.note.relativePath)
                        }
                    }
                }
            } header: {
                ReviewPartHeading(title: "5. Check the goals with a date are on course", count: datedGoals(report).count,
                                  toDo: toDo("5", report, due.count), isOpen: openBinding("5"), part: "5")
            } footer: {
                if isOpen("5") {
                    Text(GoalWording.datedGoalRule)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Section {
                if isOpen("6") {
                    ForEach(report.projects) { health in
                        HealthRow(health: health)
                            .tag(health.note.relativePath)
                    }
                    if report.projects.isEmpty {
                        MarkLabel("No active projects", SidebarSection.kind(.project).markName)
                            .foregroundStyle(.soft)
                    }
                }
            } header: {
                // A plain `HStack`, not a `WrappingHStack`: a wrapping row places each item at
                // its one-line width, so a long heading would run off a narrow column instead
                // of breaking between words. The button keeps its own width and the heading
                // takes what is left (build 138).
                HStack(spacing: 8) {
                    ReviewPartHeading(title: "6. Give every project a next action", count: report.projects.count,
                                      toDo: toDo("6", report, due.count), isOpen: openBinding("6"), part: "6")
                    // Only while the step is open: it stamps every project in it, and a folded
                    // step has not been looked at yet.
                    if isOpen("6") {
                        Button("I looked at all of them") { model.markAllReviewed() }
                            .font(Txt.label)
                            .fixedSize()
                    }
                }
            }

            Section {
                if isOpen("7") {
                    if report.areas.isEmpty {
                        MarkLabel("No areas yet", SidebarSection.kind(.area).markName)
                            .foregroundStyle(.soft)
                    } else {
                        ForEach(report.areas) { health in
                            // Build 271: an area shows its Standard under its name, so it
                            // can be checked against what "good" looks like.
                            HealthRow(health: health, showsStandard: true)
                                .tag(health.note.relativePath)
                        }
                    }
                }
            } header: {
                ReviewPartHeading(title: "7. Look over the areas", count: report.areas.count,
                                  toDo: toDo("7", report, due.count), isOpen: openBinding("7"), part: "7")
            }

            // **Build 263: the review looks back as well as forward.** Steps 1 to 6 are all
            // about what comes next; this one is the week that has just gone, from his own
            // notes — including the evening lines **Close the day** saves and nothing showed
            // again.
            // **Build 264: and then forward again.** The walk ends by writing the goal for the
            // week about to start, in the same box as Calendar › Week. The two steps share a
            // `Group` so this list stays at ten children.
            Group {
                WeekLookStep(chosenWeek: $lookedWeek, isOpen: openBinding("8"))
                WeekGoalStep(isOpen: openBinding("9"))
                // Build 368: the events Finance Steward knows of, 8 weeks ahead. After step 9, before the end.
                StewardEventsStep(isOpen: openBinding("10"))
                // Round 8 (build 315): the walk has an end, and the end is recorded.
                ReviewDoneStep()
            }

            // **Last, and with no number** (build 171). It sat above step 1, which put a
            // question that is not part of the weekly walk in front of the walk itself. It
            // is a loose end to tidy when you have time, and it says so.
            if !report.projectsWithoutGoal.isEmpty {
                Section {
                    if isOpen("noGoal") {
                        // Buttons, not tagged HealthRows: these projects are listed again under
                        // step 6, and two rows carrying the same selection tag is exactly
                        // what made the Inbox unselectable in builds 71 to 74.
                        ForEach(report.projectsWithoutGoal) { health in
                            Button {
                                // Stay in Weekly review. On the Mac the note opens in the third
                                // column with this list still beside it, so the review can be
                                // worked straight down; on the phone it pushes one screen and the
                                // back arrow returns here. Jumping to the Projects section instead
                                // threw the review away and gave Back nowhere sensible to return to.
                                model.show(section: .review, notePath: health.note.relativePath)
                            } label: {
                                MarkLabel(health.note.displayTitle, "questionmark.circle")
                            }
                        }
                    }
                } header: {
                    ReviewPartHeading(title: "Projects with no goal", count: report.projectsWithoutGoal.count,
                                      isOpen: openBinding("noGoal"), part: "noGoal")
                } footer: {
                    // A Section footer in a narrow column is handed one line unless it is
                    // told it may grow downwards, and the sentence was cut at "Give one a g…".
                    if isOpen("noGoal") {
                        Text("These projects have nothing above them. That is fine for work you do for its own sake. If one should belong to a goal, open it and press Serves\u{2026} at the top. None of them counts as needing attention.")
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            }
            // Review round 4: on the iPhone each row is a card in the part's colour.
            .phoneCard(SidebarSection.review.tint)
        }
        // Build 318: a fold kept in the settings carries no movement by itself; this gives it one (0.2 s).
        .animation(Motion.fold, value: openText.wrappedValue)
        #if os(iOS)
        // Round 9 (build 316): the folded steps sit closer together on the iPhone (they were
        // about 66 points apart). Apple's compact spacing between the parts of a list.
        .listSectionSpacing(isPhone ? .compact : .default)
        #endif
        // For the screen test, which scrolls this list to reach step 7 (build 263).
        .accessibilityIdentifier("review.list")
        .onAppear { startVisit() }
        // Build 393 (pick 18): the step strip, always in reach at the top.
        // Build 394 (his 393 try-out: "one step too low after a jump"): the headings and the
        // strip are measured on the same (whole-screen) scale, and a heading counts as "here"
        // once it reaches the strip's lower edge. Before, a fixed 90 points from the top of the
        // list was used, which on the iPhone lies above the strip, so the step jumped to read
        // as the one before it.
        .onPreferenceChange(ReviewHeadingTops.self) { tops in
            guard Date().timeIntervalSince(jumpedAt) > 0.9 else { return }
            if holdingChosen {
                // The first report after the scroll is where it came to rest; the chosen step
                // stays until a heading has moved more than 30 points from there.
                guard let rest = restingTops else { restingTops = tops; return }
                let moved = tops.contains { key, top in rest[key].map { abs($0 - top) > 30 } ?? false }
                guard moved else { return }
                holdingChosen = false
                restingTops = nil
            }
            let at = ReviewStepStrip.stepAt(tops: tops, line: stripBottom + 24, before: atStep)
            if at != atStep { atStep = at }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            ReviewStepStrip(current: atStep,
                            steps: ReviewStepStrip.steps.map { part in
                                .init(part: part, finished: ReviewOpening.isTicked(toDo: toDo(part, report, due.count)))
                            }) { part in
                goTo(part, proxy)
            }
        }
        // After the strip's inset: only from out here is the strip a child whose edge is heard.
        .onPreferenceChange(ReviewStripBottom.self) { bottom in
            if bottom != stripBottom { stripBottom = bottom }
        }
        }
    }

    /// A press on a chip of the strip: the step opens when it is folded, and the list scrolls to it.
    private func goTo(_ part: String, _ proxy: ScrollViewProxy) {
        atStep = ReviewStepStrip.steps.firstIndex(of: part).map { $0 + 1 } ?? atStep
        jumpedAt = Date()
        holdingChosen = true
        restingTops = nil
        openBinding(part).wrappedValue = true
        // After the step has opened and laid itself out, or the scroll lands short.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(Motion.scroll) { proxy.scrollTo(ReviewStepStrip.scrollID(part), anchor: .top) }
        }
    }

    // MARK: What opens by itself (build 312)

    /// Every part in the order drawn, with how many things in it still want doing. **To do, not
    /// listed**: step 6 lists every project, and what is left to do there is the projects that
    /// need attention — the same number the orange pills count. Steps 7 and 8 and **Projects
    /// with no goal** count nothing to do (the last "never counts as needing attention").
    private func toDoParts(_ report: ReviewReport, due: Int) -> [ReviewOpening.Part] {
        [.init("due", toDo: due),
         .init("1", toDo: report.inboxOpenTasks),
         .init("2", toDo: report.overdueTasks.count),
         // Build 330 (step 9), moved to step 3 in build 331: the loose tasks never open by
         // themselves and never count as "to do" — an offer, not one more thing he is behind on.
         .init("3", toDo: nil),
         .init("4", toDo: aspirations(report).filter(\.needsAttention).count),
         .init("5", toDo: datedGoals(report).filter(\.needsAttention).count),
         .init("6", toDo: report.projectsNeedingAttention.count),
         .init("7", toDo: report.areas.filter(\.needsAttention).count),
         .init("8", toDo: nil), .init("9", toDo: nil), .init("10", toDo: nil), .init("noGoal", toDo: nil)]
    }

    private func toDo(_ part: String, _ report: ReviewReport, _ due: Int) -> Int? {
        toDoParts(report, due: due).first { $0.id == part }?.toDo
    }

    /// Once per visit: the parts he left open last time; while nothing is remembered, the
    /// first part with something to do is open, the others folded (round 352).
    private func startVisit() {
        if !stepsRenumbered {
            deskOpenText = ReviewOpening.renumberedForLooseStepFirst(deskOpenText)
            phoneOpenText = ReviewOpening.renumberedForLooseStepFirst(phoneOpenText)
            stepsRenumbered = true
        }
        guard !visitStarted else { return }
        let parts = toDoParts(model.index.review(config: model.config), due: model.dueForReview().count)
        let open = ReviewOpening.openAtStartOfVisit(parts: parts, leftOpen: Self.ids(in: openText.wrappedValue),
                                                    chosenByHand: choseByHand.wrappedValue)
        visitStarted = true
        openText.wrappedValue = open.sorted().joined(separator: "\n")
    }

    // MARK: Folding (build 266)

    /// The open set for this platform.
    private var openText: Binding<String> { isPhone ? $phoneOpenText : $deskOpenText }

    /// Round 352: whether he has opened or folded a part himself on this platform.
    private var choseByHand: Binding<Bool> { isPhone ? $phoneChoseByHand : $deskChoseByHand }

    private func isOpen(_ part: String) -> Bool {
        Self.ids(in: openText.wrappedValue).contains(part)
    }

    /// What a heading's `FoldButton` reads and writes. Every part goes through the same string,
    /// so **Open all** and a heading can never disagree.
    private func openBinding(_ part: String) -> Binding<Bool> {
        let text = openText
        let byHand = choseByHand
        return Binding(get: { Self.ids(in: text.wrappedValue).contains(part) },
                       set: { opening in
                           byHand.wrappedValue = true
                           text.wrappedValue = Self.storing(part, opening: opening, in: text.wrappedValue)
                       })
    }

    /// The parts drawn right now: **Projects with no goal** only while there are such projects,
    /// so a part that is not on screen can never make the button say **Open all**.
    private func shownParts(_ report: ReviewReport) -> [String] {
        report.projectsWithoutGoal.isEmpty ? Self.parts.filter { $0 != "noGoal" } : Self.parts
    }

    /// True while any part on screen is folded: the button then opens them all.
    private func anyFolded(_ report: ReviewReport) -> Bool {
        let opened = Self.ids(in: openText.wrappedValue)
        return shownParts(report).contains { !opened.contains($0) }
    }

    private func openOrCloseAll(_ report: ReviewReport) {
        choseByHand.wrappedValue = true
        openText.wrappedValue = anyFolded(report) ? Self.parts.joined(separator: "\n") : ""
    }

    private static func ids(in text: String) -> Set<String> {
        Set(text.split(separator: "\n").map(String.init))
    }

    private static func storing(_ part: String, opening: Bool, in text: String) -> String {
        var opened = Self.ids(in: text)
        if opening { opened.insert(part) } else { opened.remove(part) }
        return opened.sorted().joined(separator: "\n")
    }
}

/// The heading of one part of the Weekly review (build 266): **the whole line is the
/// button** (`FoldButton`, build 205), and the label fills the line, because a short button
/// beside a `Spacer` gets a wrong frame on the Mac (build 247).
///
/// **The heading counts what the part lists** — "2. Reschedule or drop overdue tasks · 3" — so
/// a folded part still says something is in it (build 100). **One rule everywhere: a number
/// when there is something, nothing when there is not.** Never "· 0": a zero beside a step reads
/// as a fault (builds 141, 171), and the part itself says "Nothing is overdue" once opened.
/// Steps 7 and 8 list nothing to work through, so they carry no number; step 7 names its week
/// instead.
///
/// The words keep the list's own look: on the phone a `List` writes a header in capitals, as it
/// did before the fold, so nothing about the heading changes but the arrow and the number.
struct ReviewPartHeading: View {
    let title: String
    let count: Int
    @Binding var isOpen: Bool
    /// "due", "1" … "9", "noGoal" — the id the open set keeps.
    let part: String

    /// How many things in the part still want doing; nil when the part counts none (build
    /// 312). At zero the heading carries a hand-drawn tick: this part is done.
    let toDo: Int?

    init(title: String, count: Int = 0, toDo: Int? = nil, isOpen: Binding<Bool>, part: String) {
        self.title = title
        self.count = count
        self.toDo = toDo
        self._isOpen = isOpen
        self.part = part
    }

    /// Round 9 (build 316): the count or the tick, never both ("… · 1 ✓").
    private var shown: String {
        ReviewOpening.heading(title, count: count, toDo: toDo)
    }

    /// Said aloud and readable by a test, beside the `isSelected` trait `FoldButton` gives an
    /// open box.
    private var state: String { isOpen ? "open" : "folded" }
    private var ticked: Bool { ReviewOpening.isTicked(toDo: toDo) }

    var body: some View {
        FoldButton(isOpen: $isOpen, accessibilityName: ticked ? shown + ", nothing left to do" : shown) {
            // Round 9 (build 316): the heading may take two lines (on the Mac it was cut to
            // "2. Reschedule or drop o…" beside an open note), and the tick sits at the end
            // of the line for every step. Before, it came straight after the words, so
            // after a heading of two lines it sat somewhere else than after one of one line.
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(shown)
                    .font(Txt.sectionTitle)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if ticked {
                    MarkImage("checkmark.circle", text: .subheadline)
                        .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 3 }
                }
            }
            .foregroundStyle(SidebarSection.review.tint.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityValue(state)
        .accessibilityIdentifier("review.part.\(part)")
        .background(GeometryReader { geometry in
            Color.clear.preference(key: ReviewHeadingTops.self,
                                   value: [part: geometry.frame(in: .global).minY])
        })
        .id(ReviewStepStrip.scrollID(part))
        #if os(macOS)
        .background(UnpinnedHeadings())
        #endif
    }
}

#if os(macOS)
/// Build 333: the review's headings scroll with the list on the Mac instead of sticking to
/// its top.
///
/// The Mac's list pins the heading of the part you are in to the top of the list while its
/// rows scroll under it. It does not push that heading out when the next one arrives: the
/// next heading slides UNDER it, so for a moment "2. Reschedule or drop overdue tasks" lay
/// over the top half of "3. Thin out the loose tasks" (seen 17 Nov 2026 in the 900 x 450
/// window; with the review folded, as it starts, every heading is followed by another one at
/// once). SwiftUI has no switch for this, the table underneath has: `floatsGroupRows`.
///
/// The view is nothing to look at. It sits behind a heading, walks up to the table it is in
/// and turns the pinning off. Every heading carries one, so whichever is drawn first does it,
/// and it is asked again at each update in case the list was rebuilt.
private struct UnpinnedHeadings: NSViewRepresentable {
    func makeNSView(context: Context) -> Finder { Finder() }
    func updateNSView(_ view: Finder, context: Context) { view.unpin() }

    final class Finder: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            unpin()
        }

        func unpin() {
            var above = superview
            while let view = above {
                if let table = view as? NSTableView {
                    if table.floatsGroupRows { table.floatsGroupRows = false }
                    return
                }
                above = view.superview
            }
        }
    }
}
#endif

/// **Review done**, the end of the walk (round 8, build 315). One filled button in the review's
/// colour and one quiet line saying when the review was last done; once pressed today, a tick
/// and **Review done today** in the review's colour instead of the button. The press writes today into
/// this week's note (`AppModel.markWeeklyReviewDone`); **Today** stops saying the review is late.
/// Never folded: it is one row, and it is the thing the walk leads to.
/// **Step 3: the loose tasks** (build 330, step 9 until build 331, from the advisors' round). The open tasks nothing
/// else in the week looks at (`NoteIndex.looseTasks`, Core): no date, not waiting, not put
/// aside, not a project's next action. Ten at a time, from the notes left alone longest, each
/// with three plain answers under it. Nothing here is counted against him: the heading says
/// how many there are, and the line under it says a few at a time is enough.
struct LooseTasksStep: View {
    @EnvironmentObject private var model: AppModel
    @Binding var isOpen: Bool

    private var tint: Color { SidebarSection.review.tint }

    var body: some View {
        let loose = model.index.looseTasks(inboxPath: model.vault?.config.inboxFile)
        Section {
            if isOpen {
                if loose.isEmpty {
                    MarkLabel("No loose tasks", "checkmark.circle")
                        .foregroundStyle(.soft)
                } else {
                    ForEach(loose.prefix(Someday.shownAtOnce)) { ref in
                        VStack(alignment: .leading, spacing: 2) {
                            TaskRow(ref: ref, showNote: true) { model.toggle(ref) }
                            HStack(spacing: 14) {
                                answer("Today", "loose.today.\(ref.task.title)") { model.setDueDate(ref, .today()) }
                                answer("Someday", "loose.someday.\(ref.task.title)") { model.setSomeday(ref, true) }
                                answer("Drop", "loose.drop.\(ref.task.title)") { model.dropTask(ref) }
                                Spacer(minLength: 0)
                            }
                            .padding(.leading, 30)
                        }
                        .tag(ref.notePath)
                    }
                }
            }
        } header: {
            ReviewPartHeading(title: "3. Thin out the loose tasks", count: loose.count,
                              isOpen: $isOpen, part: "3")
        } footer: {
            if isOpen, !loose.isEmpty {
                Text(LooseTasksStep.footer(count: loose.count))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func answer(_ title: String, _ id: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(.borderless)
            .font(Txt.label.weight(.semibold))
            .foregroundStyle(tint.ink)
            .accessibilityIdentifier(id)
    }

    static func footer(count: Int) -> String {
        let shown = min(count, Someday.shownAtOnce)
        let first = "Tasks with no date that nothing else looks at, from the notes you left alone longest."
        guard count > shown else { return first + " Give each a day, put it aside for someday, or drop it." }
        return first + " \(shown) of \(count) are shown. A few each week is enough."
    }
}

struct ReviewDoneStep: View {
    @EnvironmentObject private var model: AppModel

    private var tint: Color { SidebarSection.review.tint }

    var body: some View {
        let today = DateOnly.today()
        let last = model.lastWeeklyReview
        Section {
            HStack(spacing: 10) {
                if let last, last >= today {
                    // Build 315 polish: once pressed there is no pale button left over. A
                    // hand-drawn tick and the words, in the review's colour, until tomorrow.
                    HStack(spacing: 6) {
                        MarkImage("checkmark", text: .body)
                            .accessibilityHidden(true)
                        Text(Self.words(last: last, today: today))
                            .font(Txt.value.weight(.semibold))
                            .accessibilityIdentifier("review.done.last")
                    }
                    .foregroundStyle(tint.ink)
                    // Build 330 (the advisors' round): the review ends with a sentence, not
                    // only a tick.
                    Text("That is enough for this week.")
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                        .accessibilityIdentifier("review.done.enough")
                } else {
                    Button("Review done") { model.markWeeklyReviewDone() }
                        .buttonStyle(.filled(tint))
                        .accessibilityIdentifier("review.done")
                    Text(Self.words(last: last, today: today))
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                        .accessibilityIdentifier("review.done.last")
                }
                Spacer(minLength: 0)
            }
            .padding(.top, 2)
            // 17 Nov 2026: room under the last row on the Mac. Scrolled to its end, **Review
            // done** sat 16 points above the window's lower edge — the main button of the page
            // on the very rim — and GitHub's Mac pressed it there twice without the app hearing
            // it (the one screen test still red after build 331). With 40 points under it the
            // button ends 56 points above the edge. In the row itself: the Mac's list takes no
            // notice of `contentMargins` (tried, the button stayed where it was).
            .padding(.bottom, Self.roomUnder)
        }
    }

    #if os(macOS)
    private static let roomUnder: CGFloat = 42
    #else
    private static let roomUnder: CGFloat = 2
    #endif

    static func words(last: DateOnly?, today: DateOnly) -> String {
        guard let last else { return "No review recorded yet" }
        if last >= today { return "Review done today" }
        return "Last done \(DayWords.withWeekday(last))"
    }
}

/// **Open all** while any part of the review is folded, **Close all** once every part is open
/// (build 266). One button whose words say what it will do now. The same two words as the
/// button at the top of Help, which does the same thing to that page's sections — one action,
/// one pair of words (build 165).
struct ReviewOpenAllButton: View {
    /// True while anything is folded.
    let opensAll: Bool
    let action: () -> Void

    private var words: String { opensAll ? "Open all" : "Close all" }
    private var symbol: String { opensAll ? "chevron.down" : "chevron.up" }

    var body: some View {
        Button(action: action) {
            MarkLabel(words, symbol, text: .body)
                .font(Txt.value)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        // Borderless, so on the phone only this button answers a press in its row. The row
        // carries no `.tag`, so the colour never sits on a selection fill (build 201).
        .buttonStyle(.borderless)
        .foregroundStyle(SidebarSection.review.tint.ink)
        .accessibilityLabel(words)
        .accessibilityIdentifier("review.openAll")
    }
}

/// The week in one block: what moved, then one capsule for each thing that wants looking at.
///
/// **Build 171.** It was five `LabeledContent` rows — a name on the left and a bare number on
/// the right. That is a table, not a summary: every line looked equally important, and a zero
/// looked exactly like a fault. Now what moved is one plain sentence, each worry is an orange
/// capsule, and **when there is nothing to worry about one green capsule says so** rather than
/// four zeroes. Build 100's rule in a new place: an absence has to be visible, and it must not
/// be drawn as if it were a fault.
struct ReviewSummary: View {
    let report: ReviewReport
    /// How many notes are past their review rhythm (build 172).
    var dueForReview = 0

    /// One thing that wants looking at. **A struct, not a tuple**, because a `ForEach` id is a
    /// key path and a key path cannot address a tuple member — the same wall build 61 hit.
    struct Worry: Identifiable {
        var text: String
        var symbol: String
        var id: String { text }
    }

    /// The things that want looking at. A plain array built outside the body, because a
    /// `@ViewBuilder` takes views and nothing else (build 58).
    private var worries: [Worry] {
        var out: [Worry] = []
        if !report.overdueTasks.isEmpty {
            out.append(Worry(text: report.overdueTasks.count == 1 ? "1 task overdue"
                                                                   : "\(report.overdueTasks.count) tasks overdue",
                             symbol: "exclamationmark.triangle"))
        }
        let projects = report.projectsNeedingAttention.count
        if projects > 0 {
            out.append(Worry(text: projects == 1 ? "1 project needs attention"
                                                  : "\(projects) projects need attention",
                             symbol: SidebarSection.kind(.project).markName))
        }
        let goals = report.goalsNeedingAttention.count
        if goals > 0 {
            out.append(Worry(text: goals == 1 ? "1 goal needs attention"
                                               : "\(goals) goals need attention",
                             symbol: ChainSymbol.datedGoal))
        }
        if report.inboxOpenTasks > 0 {
            out.append(Worry(text: report.inboxOpenTasks == 1 ? "1 item in the Inbox"
                                                               : "\(report.inboxOpenTasks) items in the Inbox",
                             symbol: SidebarSection.inbox.markName))
        }
        if dueForReview > 0 {
            out.append(Worry(text: dueForReview == 1 ? "1 note due for a look"
                                                     : "\(dueForReview) notes due for a look",
                             symbol: "eye"))
        }
        if !report.projectsWithoutGoal.isEmpty {
            out.append(Worry(text: report.projectsWithoutGoal.count == 1
                                   ? "1 project serves no goal"
                                   : "\(report.projectsWithoutGoal.count) projects serve no goal",
                             symbol: "questionmark.circle"))
        }
        return out
    }

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var isPhone: Bool { sizeClass == .compact }
    #else
    private var isPhone: Bool { false }
    #endif

    /// The capsules. A plain function, so the two layouts below draw the same ones.
    @ViewBuilder
    private var stats: some View {
        if worries.isEmpty {
            ReviewStat(text: "Nothing needs attention", symbol: "checkmark.circle", tint: ParaKind.project.tint)
        } else {
            ForEach(worries) { worry in
                ReviewStat(text: worry.text, symbol: worry.symbol, tint: Theme.attention)
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            // The same wording Today uses, so the two screens name a day the same way.
            Text(DayWords.withWeekday(DateOnly.today()))
                .font(Txt.listTitle)
            Text(report.completedLast7Days == 1 ? "1 task finished in the last 7 days"
                                                : "\(report.completedLast7Days) tasks finished in the last 7 days")
                .font(Txt.label)
                .foregroundStyle(.soft)
            if isPhone {
                // Build 312: on the phone the capsules stand one under the other with their
                // words, as the Mac writes them. Side by side they were squeezed down to the
                // symbol alone.
                VStack(alignment: .leading, spacing: 5) { stats }
                    .lineLimit(1)
                    .accessibilityIdentifier("review.stats")
            } else {
                WrappingHStack(spacing: 6, lineSpacing: 5) { stats }
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 3)
    }
}

/// One capsule in the review's summary. The same two-state language the rest of the app uses
/// (build 142): a filled tint with a solid border for something that is true right now.
struct ReviewStat: View {
    let text: String
    let symbol: String
    let tint: Color

    var body: some View {
        MarkLabel(text, symbol, text: .footnote)
            .font(Txt.label)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(tint.opacity(0.16), in: Capsule())
            .overlay(Capsule().strokeBorder(tint, lineWidth: 1))
            .foregroundStyle(tint.capsuleWords)
    }
}

struct HealthRow: View {
    @EnvironmentObject private var model: AppModel
    let health: ProjectHealth
    /// Step 6 only (build 271): the area's Standard, or "No standard written yet", under
    /// its name. Step 5's project rows have none.
    var showsStandard = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                KindBadge(kind: health.note.kind, size: 20)
                MarkImage(health.needsAttention ? "exclamationmark.triangle.fill" : "checkmark.circle")
                    .rowTint(health.needsAttention ? Theme.attention.ink : health.note.tint)
                Text(health.note.title)
                    .font(Txt.listTitle)
                    .lineLimit(2)
            }
            if showsStandard {
                standardLine
            }
            WrappingHStack(spacing: 8, lineSpacing: 3) {
                // The Aspirations list's own words and eye (build 270, his answer 3a:
                // "Looked at" everywhere). "Never looked at" is a sentence, never a big number
                // (build 141). On this line, not beside the name: "looked at about a month ago"
                // kept its full width there and squeezed the name in the Mac's narrow middle
                // column (builds 138, 250). Here it wraps as one whole item.
                MarkLabel(ReviewWording.lookedAt(daysAgo: health.daysSinceReview), "eye")
                // Not for an area (build 276): the count is the area note's own tasks, and its
                // work lives in its projects, so "0 open" would sit beside a row with no
                // "No next action" flag. The two facts could not both be true of that row.
                if health.note.kind != .area {
                    MarkLabel("\(health.openTaskCount) open", "circle", text: .footnote)
                }
                if health.overdueTaskCount > 0 {
                    // Build 424: the triangle, the one mark of "N overdue" (it was a clock
                    // with an exclamation mark here), and the one wording.
                    MarkLabel(ProjectLine.overdueText(health.overdueTaskCount), "exclamationmark.triangle", text: .footnote)
                        .rowTint(Theme.late.ink)
                }
                // "In 7 days", not "this week": it counts back from today, and the step 7 week
                // is Monday to Sunday (review of 263).
                MarkLabel("\(health.completedLast7Days) done in 7 days", "checkmark", text: .footnote)
                if let due = health.note.dueDate {
                    // Build 424: the one wording and mark of a project's date ("Deadline in
                    // 11 days" behind the pennant), late colour once it has passed. It was the
                    // bare date behind a calendar, grey even when over.
                    MarkLabel(ProjectLine.deadlineText(due, today: .today()), "deadline", text: .footnote)
                        .rowTint(health.flags.contains(.pastDue) ? Theme.late.ink : Theme.soft)
                }
            }
            .font(Txt.label)
            .foregroundStyle(.soft)
            .lineLimit(1)
            if !health.flags.isEmpty {
                WrappingHStack(spacing: 6, lineSpacing: 3) {
                    ForEach(health.flags, id: \.self) { flag in
                        // Build 424: "Stalled 16 days" for a project (`ProjectHealth.words`).
                        Text(health.words(for: flag))
                            .font(Txt.listSecond)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(flag == .onHold ? Color.secondary.opacity(0.15) : Theme.attention.opacity(0.18), in: Capsule())
                            .rowTint(flag == .onHold ? Color.secondary : Theme.attention.capsuleWords)
                    }
                }
            }
        }
        .padding(.vertical, 3)
        .contextMenu {
            LookedAtMenuItem(model: model, note: health.note)
            if health.note.kind == .project {
                if health.flags.contains(.onHold) {
                    Button("Set active") { model.setStatus(NoteStatus.active, for: health.note) }
                } else {
                    Button("Put on hold") { model.setStatus(NoteStatus.onHold, for: health.note) }
                }
                // Three endings, not one (build 165). "Mark done" used to be the only way out,
                // so a project you gave up on was written down as one you finished.
                ForEach(NoteStatus.endings, id: \.self) { ending in
                    Button("Mark \(ending.label.lowercased())") { model.setStatus(ending, for: health.note) }
                }
                Button("Archive") { model.archive(health.note) }
            }
        }
    }

    /// **The area's Standard, in the row's grey** — only `.secondary` and a shape, no colour of
    /// its own, so the row stays readable when it is selected (builds 200, 201). Words are
    /// `AreaStandard`'s (Core, tested); a standard that is only the template's question reads
    /// as none. The row is a selectable one, so nothing here takes a click (builds 71–74).
    @ViewBuilder
    private var standardLine: some View {
        if let standard = model.standard(of: health.note) {
            Text("Standard: " + AreaStandard.firstSentence(of: standard))
                .font(Txt.label)
                .foregroundStyle(.soft)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("review.standard.\(health.note.relativePath)")
        } else {
            ProjectPill(fact: ProjectFact(id: "noStandard", text: "No standard written yet",
                                          markName: "circle.dashed", dashed: true))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("No standard written yet")
                .accessibilityIdentifier("review.standard.\(health.note.relativePath)")
        }
    }
}

struct GoalHealthRow: View {
    @EnvironmentObject private var model: AppModel
    let health: GoalHealth
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var isPhone: Bool { sizeClass == .compact }
    #else
    private var isPhone: Bool { false }
    #endif

    @ViewBuilder
    private var changedWords: some View {
        if let days = health.daysSinceActivity {
            Text(days == 0 ? "Changed today" : "Changed \(days)d ago")
                .font(Txt.label)
                .foregroundStyle(.soft)
                .lineLimit(1)
                .fixedSize()
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                // The star for an aspiration, the target for a goal with a date (build 171,
                // finishing what 168 and 170 did on the other screens) — or his own icon, when
                // he has chosen one (build 276).
                GoalMark(note: health.note, size: 20)
                Text(health.note.title)
                    .font(Txt.listTitle)
                    .lineLimit(2)
                if let horizon = health.note.horizon {
                    Text(horizon.label)
                        .font(Txt.listSecond)
                        .lineLimit(1)
                        .fixedSize()
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(health.note.tint.opacity(0.18), in: Capsule())
                        .rowTint(health.note.tint.capsuleWords)
                }
                Spacer(minLength: 6)
                // Build 325: on the iPhone "Changed …" moves to the second line, so a title
                // keeps the whole width ("Save 100 000 kr" broke inside the number).
                if !isPhone { changedWords }
            }
            if isPhone, health.daysSinceActivity != nil {
                HStack { changedWords; Spacer(minLength: 0) }
            }
            WrappingHStack(spacing: 8, lineSpacing: 3) {
                // One item, so the bar and its per cent always move to a new line together.
                GoalProgressBar(progress: health.progress, width: 54, showsCounts: false,
                                tint: ChainTint.forGoal(health.note))
                if let number = health.note.goalNumber {
                    // Build 318: the goal's own number, one item so bar and words wrap together.
                    GoalNumberLine(number: number, tint: ChainTint.forGoal(health.note))
                }
                if health.progress.projectsTotal > 0 {
                    MarkWords("\(health.progress.projectsDone) of \(health.progress.projectsTotal) \(health.progress.projectsTotal == 1 ? "project" : "projects") done", "flag")
                } else {
                    MarkWords("no projects yet", "flag")
                }
                MarkWords("\(health.areas.count) areas", "circle.grid.2x2")
                MarkWords("\(health.openTaskCount) open", "circle")
                MarkWords("\(health.completedLast30Days) done in 30d", "checkmark")
                if let target = health.note.targetDate {
                    MarkWords(target.description, "flag.checkered")
                }
            }
            .font(Txt.label)
            .foregroundStyle(.soft)
            .lineLimit(1)
            // Build 318: mark and words, always. In the phone's list the marks stood alone
            // ("flag, squares, circle, tick") because a list row may drop a label's words.
            .labelStyle(.titleAndIcon)
            if !health.flags.isEmpty {
                WrappingHStack(spacing: 6, lineSpacing: 3) {
                    ForEach(health.flags, id: \.self) { flag in
                        Text(flag.label)
                            .font(Txt.listSecond)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(flag == .achieved ? health.note.tint.opacity(0.18) : Color.orange.opacity(0.18), in: Capsule())
                            .rowTint(flag == .achieved ? health.note.tint.capsuleWords : Theme.attention.capsuleWords)
                    }
                }
            }
        }
        .padding(.vertical, 3)
        // **Build 171, and it is the seventh time.** The project rows have carried this menu
        // since build 165 and the goal rows carried nothing at all — so the review could ask
        // "nothing moved in 30 days" about a goal and offer no way to answer it. A screen that
        // asks a question has to put the answer one press away.
        .contextMenu {
            LookedAtMenuItem(model: model, note: health.note)
            if health.note.noteStatus.isOnHold {
                Button("Set active") { model.setStatus(NoteStatus.active, for: health.note) }
            } else {
                Button("Put on hold") { model.setStatus(NoteStatus.onHold, for: health.note) }
            }
            ForEach(NoteStatus.endings, id: \.self) { ending in
                Button("Mark \(ending.label.lowercased())") { model.setStatus(ending, for: health.note) }
            }
            if model.canArchive(health.note) {
                Button("Archive") { model.archive(health.note) }
            }
        }
    }
}

/// One note whose rhythm has come round (build 172).
///
/// It names **which level** it is — aspiration, goal, project or area — because the same note
/// title means nothing on its own once four kinds are in one list, and because the level is
/// what decides the rhythm behind the row.
struct ReviewDueRow: View {
    @EnvironmentObject private var model: AppModel
    let item: ReviewDue

    private var symbol: String {
        switch item.level {
        case .aspiration: return ChainSymbol.aspiration
        case .goal: return ChainSymbol.datedGoal
        case .project: return ChainSymbol.project
        case .area: return ChainSymbol.area
        }
    }

    /// The level's own colour, decided in the same breath as its symbol: an aspiration is the
    /// deeper gold since build 189, a goal with a date the family gold.
    private var tint: Color {
        switch item.level {
        case .aspiration: return ChainTint.aspiration
        case .goal: return ChainTint.datedGoal
        case .project: return ParaKind.project.tint
        case .area: return ParaKind.area.tint
        }
    }

    var body: some View {
        Button {
            // Stay in Weekly review, so the list is still beside the note (build 135).
            model.show(section: .review, notePath: item.note.relativePath)
        } label: {
            HStack(spacing: 8) {
                MarkImage(symbol)
                    .foregroundStyle(tint)
                    .frame(width: 18)
                VStack(alignment: .leading, spacing: 1) {
                    Text(item.note.displayTitle)
                        .lineLimit(2)
                    Text("\(item.level.label) \u{00B7} \(item.lastText)")
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                        .lineLimit(1)
                }
                Spacer(minLength: 6)
                Text(item.whenText)
                    .font(Txt.label)
                    .foregroundStyle(Theme.attention.ink)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .buttonStyle(.plain)
        .contextMenu {
            LookedAtMenuItem(model: model, note: item.note)
            Button("Open the note") { model.show(section: .review, notePath: item.note.relativePath) }
        }
    }
}

/// Where each heading of the review is, measured in the list's own space (build 393).
/// Build 394: the strip's lower edge on screen.
struct ReviewStripBottom: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

struct ReviewHeadingTops: PreferenceKey {
    static let defaultValue: [String: CGFloat] = [:]
    static func reduce(value: inout [String: CGFloat], nextValue: () -> [String: CGFloat]) {
        value.merge(nextValue()) { _, new in new }
    }
}

/// **Build 393 (pick 18): the step strip.** One slim line at the top of the Weekly review:
/// "Step 3 of 10" and one small numbered square for each numbered step. A press on a square
/// opens that step and scrolls to it. A square is filled in the review's colour with a white
/// figure when the step has nothing left to do (the tick its heading carries); the others are
/// soft. The step he is at has a bold figure. Squares, not dots and not rings: those marks
/// mean other things in this app.
struct ReviewStepStrip: View {
    struct Chip: Identifiable {
        let part: String
        let finished: Bool
        var id: String { part }
    }

    /// The numbered steps, in the order of the review.
    static let steps = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10"]
    /// Build 394 (his ask): the name of each step, shown in the strip beside its number.
    static let names = ["Empty the inbox", "Reschedule or drop overdue tasks", "Thin out the loose tasks",
                        "Read the aspirations again", "Check the goals with a date", "Give every project a next action",
                        "Look over the areas", "Look back at a week", "Write the goal for the week", "Events ahead"]
    static func scrollID(_ part: String) -> String { "review.scroll." + part }

    /// The step he is at: the last numbered step whose heading has reached the top of the list;
    /// the first step while none has.
    /// The list is lazy: a heading scrolled away is not drawn and has no place. Inside a long
    /// step, then, no heading is at the top; the step is the one before the first heading that
    /// can be seen. With no heading on screen at all the step stays as it was.
    static func stepAt(tops: [String: CGFloat], line: CGFloat = 90, before: Int = 1) -> Int {
        var at: Int?
        var firstSeen: Int?
        for (index, part) in steps.enumerated() {
            guard let top = tops[part] else { continue }
            if top <= line { at = index + 1 } else if firstSeen == nil { firstSeen = index + 1 }
        }
        if let at { return at }
        if let firstSeen { return max(1, firstSeen - 1) }
        return before
    }

    let current: Int
    let steps: [Chip]
    let go: (String) -> Void

    private var tint: Color { SidebarSection.review.tint }

    /// Build 394: a bigger square to press on the iPhone (28, was 22); the Mac keeps 22.
    #if os(macOS)
    static let square: CGFloat = 22
    #else
    static let square: CGFloat = 28
    #endif

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Build 394: the step's name under its number, so the strip is the step's heading.
            HStack(spacing: 6) {
                Text("Step \(current) of \(steps.count)")
                    .font(Txt.label.weight(.semibold))
                    .foregroundStyle(tint.ink)
                    .fixedSize()
                    .accessibilityIdentifier("review.strip.words")
                Text(Self.names.indices.contains(current - 1) ? Self.names[current - 1] : "")
                    .font(Txt.label)
                    .foregroundStyle(Color.primary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .accessibilityIdentifier("review.strip.name")
            }
            // Build 394: a plain row, not a sideways-scrolling one. On the iPhone a press on a
            // square inside the scrolling row did not reach the square it was on (square 8
            // opened nothing, and the list showed step 9). Ten squares fit an iPhone's width.
            HStack(spacing: 4) {
                    ForEach(Array(steps.enumerated()), id: \.element.id) { index, chip in
                        let isHere = index + 1 == current
                        Button { go(chip.part) } label: {
                            Text("\(index + 1)")
                                .font(isHere ? Txt.label.weight(.bold) : Txt.label)
                                .monospacedDigit()
                                .foregroundStyle(chip.finished ? Color.white : Color.primary)
                                .frame(width: Self.square, height: Self.square)
                                .background(chip.finished ? tint.deep : tint.opacity(isHere ? 0.30 : 0.14),
                                            in: RoundedRectangle(cornerRadius: 6))
                                .contentShape(RoundedRectangle(cornerRadius: 6))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Step \(index + 1)" + (chip.finished ? ", nothing left to do" : ""))
                        .accessibilityIdentifier("review.step.\(index + 1)")
                    }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface)
        .background(GeometryReader { geometry in
            Color.clear.preference(key: ReviewStripBottom.self, value: geometry.frame(in: .global).maxY)
        })
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.line).frame(height: 1) }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("review.strip")
    }
}
