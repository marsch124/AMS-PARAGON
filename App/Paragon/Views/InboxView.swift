import SwiftUI
import ParagonCore
#if os(iOS)
// For the row colour below. Every other file here that names a UIColor imports UIKit
// explicitly, so this one does too rather than relying on SwiftUI to bring it along.
import UIKit
#endif

/// What the Inbox screen is working with. Both columns read it from here.
/// `@MainActor` because everything here touches `AppModel`, which is main-actor bound.
@MainActor
enum InboxItems {
    static func note(_ model: AppModel) -> Note? { model.notes(in: .inbox).first }

    /// The open, top-level lines waiting to be sorted, **the newest first** (build 367: "the
    /// sorting order has to be the latest on top"). A capture is written at the end of the
    /// Inbox note, so this is the file's order turned round (`InboxOrder`); the file is not
    /// changed. Everything that walks the lines reads this one list, so the arrow keys, "the
    /// next line after this one" and the Mac's **File it** column all follow the same order.
    static func waiting(_ model: AppModel) -> [TaskRef] {
        guard let note = note(model) else { return [] }
        let lines = note.awaitingTasks().filter { !$0.isSubtask }
            .map { TaskRef(notePath: note.relativePath, noteTitle: note.displayTitle, task: $0) }
        return InboxOrder.newestFirst(lines)
    }

    static func selected(_ model: AppModel) -> TaskRef? {
        waiting(model).first { $0.triageID == model.inboxSelection }
    }

    /// Where a line can go: the active projects, then the areas with their sub-areas
    /// underneath them, in the same order as the sidebar list.
    static func destinations(_ model: AppModel) -> [Note] {
        let projects = model.notes.filter { $0.kind == .project && isActive($0) }
        let areas = model.index.areasInFamilyOrder().filter(isActive)
        return projects + areas
    }

    static func isActive(_ note: Note) -> Bool {
        !note.isArchived && !note.isEnded
    }

    static func projects(_ model: AppModel) -> [Note] {
        model.notes.filter { $0.kind == .project && isActive($0) }
    }

    /// The areas as families, so the column can draw sub-areas under the area they belong to.
    static func areaBranches(_ model: AppModel) -> [AreaBranch] {
        model.index.areaTree()
            .filter { isActive($0.area) }
            .map { AreaBranch(area: $0.area, subAreas: $0.subAreas.filter(isActive)) }
    }

    /// Moves a line on and selects whatever follows it, so sorting keeps its rhythm.
    static func file(_ ref: TaskRef, into path: String, model: AppModel) {
        let ids = waiting(model).map(\.triageID)
        let after = ids.firstIndex(of: ref.triageID).map { $0 + 1 } ?? 0
        movePick(to: after < ids.count ? ids[after] : nil, model: model) { model.moveTask(ref, to: path) }
    }

    /// The pick goes to `next` when the work was saved, and stays where it was when not. It is
    /// set before the work, because a pick follows its line through the change (`RowIdentity`).
    static func movePick(to next: String?, model: AppModel, when work: () -> Bool) {
        let before = model.inboxSelection
        model.inboxSelection = next
        if !work() { model.inboxSelection = before }
    }

    /// His own press on a line (or an arrow key): the line's choices take the place of the note
    /// that was open. A pick that only follows its changed line does not come here, so an open
    /// note stays open while he types.
    static func closeOpenNote(_ model: AppModel) {
        model.afterUpdate {
            model.inboxShowsNote = false
            model.selectedNotePath = nil
        }
    }
}

extension TaskRef {
    /// Identifies a line while it sits in the list, also when a line is added above it.
    var triageID: String { id }
}

/// The Inbox section's middle column. There is only ever one inbox note, so a list of notes
/// would be a list of one; this is the thing you actually came to do — capture at the top,
/// then sort what is waiting, one line at a time.
struct InboxTriageView: View {
    @EnvironmentObject private var model: AppModel
    @State private var newItem = ""
    /// Build 316: date words in the capture field that he took away with the chip's x.
    @State private var ignoredDateWords: String?
    /// How many lines are waiting for the place name (audit finding 48).
    @State private var findingPlace = 0
    @State private var pickingDateFor: TaskRef?
    @FocusState private var captureFocused: Bool
    @Environment(\.phoneLook) private var phoneLook

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var isPhone: Bool { sizeClass == .compact }
    #else
    /// A plain stub, so the body never carries an `#if` in the middle of a modifier chain
    /// (build 148's lesson). The Mac's quadrant lives in the **File it** column instead.
    private var isPhone: Bool { false }
    #endif

    #if os(iOS)
    /// The colour a row has when nothing is selected. Handing it to **every** row is what
    /// stops the list painting its own fill over the line you are on. It is named per
    /// platform, and **the two platforms need opposite answers**: on iOS an inset-grouped
    /// list's white card *is* the row background, so `Color.clear` there would show the grey
    /// page behind the row.
    ///
    /// Review round 4: on the iPhone that card is the app's own — the surface with the
    /// Inbox's colour over it (`PhoneCardFill`); on the iPad it is Apple's card, as before.
    private var plainRowFill: PhoneCardFill? { PhoneCardFill(tint: SidebarSection.inbox.tint) }
    #else
    /// On the Mac it is the other way round: the **list** paints the background and a row is
    /// transparent to begin with, so clear is the plain state and naming an `NSColor` would
    /// be guessing at a shade that is already there.
    private var plainRowFill: Color? { .clear }
    #endif

    /// **The line you are on stays bright and the rest step back.** His words, after build
    /// 216 moved the buttons off the fill: *"Why grey out the buttons. You should grey out
    /// the other items in the list."* He is right — a fill marks a line by covering it,
    /// which is the wrong way round when the line is the thing you are reading.
    ///
    /// **On both platforms since build 218** ("do the mac too"). It is the one list in the
    /// app that marks a selection this way, and that is deliberate rather than an oversight:
    /// the Inbox is a screen you work straight down, one line at a time, which is not what
    /// the other lists are for. The screen test still passes because it waits for the
    /// `isSelected` trait and never for a colour (build 191).
    private func dimmed(_ ref: TaskRef) -> Bool {
        // Only while the picked line is really there: a pick that leads nowhere dims nothing.
        ref.triageID != model.inboxSelection && selected != nil
    }

    private var inbox: Note? { InboxItems.note(model) }
    private var items: [TaskRef] { InboxItems.waiting(model) }
    /// Build 299: notes captured into the Inbox, listed under the tasks.
    /// Build 367: the newest first, like the tasks above them.
    private var notes: [InboxNotes.Line] { inbox.map { InboxOrder.newestFirst(InboxNotes.lines(in: $0.text)) } ?? [] }
    /// Build 383: the notes list folds (remembered), and unfolded it shows this many first.
    @AppStorage("inbox.notesFolded") private var notesFolded = false
    @State private var showAllNotes = false
    private static let notesPreview = 3
    private var visibleNotes: [InboxNotes.Line] {
        showAllNotes || notes.count <= Self.notesPreview ? notes : Array(notes.prefix(Self.notesPreview))
    }
    private var selected: TaskRef? { InboxItems.selected(model) }
    private var snoozedCount: Int { InboxItems.snoozedCount(model) }

    /// What the empty Inbox says; with snoozed lines it also says they are not gone (build 100).
    private var inboxZeroMessage: String {
        let base = "Nothing left to sort. Anything you capture — here, from the menu bar, or from the share sheet on the phone — lands in this list."
        if snoozedCount == 0 { return base }
        let later: String = snoozedCount == 1 ? " 1 snoozed line comes back later." : " \(snoozedCount) snoozed lines come back later."
        return base + later
    }

    /// Round 352: when every line is snoozed, how many and when the first comes back.
    private var allSnoozedText: String {
        let tasks: [TaskItem] = inbox?.tasks ?? []
        return InboxSnooze.allSnoozedText(count: snoozedCount,
                                          firstBack: InboxSnooze.firstBack(tasks, on: DateOnly.today()))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Build 385: on the iPhone the round + above the tabs takes new lines, so the
            // field's row (and its line) is gone; the Snooze sheet host stays.
            if phoneLook {
                Color.clear.frame(height: 0).modifier(SnoozeSheetHost())
            } else {
                captureBar
                    // Round 350: the day window of **Snooze until… › Pick a day…** (pick 30).
                    .modifier(SnoozeSheetHost())
                Divider()
            }
            if items.isEmpty, notes.isEmpty, model.inboxIsComingFromCloud {
                // Not "Inbox zero": the Inbox note has not reached this device yet (build 261),
                // and an empty Inbox is something this app may only say when it knows.
                EmptyStateView(title: "Still coming from iCloud",
                               markName: "icloud.and.arrow.down",
                               message: "The Inbox note has not reached this device yet. Its lines appear here as soon as it arrives. What you add now is kept and filed then.",
                               tint: .orange,
                               actionTitle: "Ask iCloud again",
                               action: { model.fetchMissingNotes() },
                               warns: true)
            } else if items.isEmpty, notes.isEmpty, snoozedCount > 0 {
                // Round 352: not "Inbox zero" when lines are only put aside. Say when they come
                // back, and offer the same **Bring back** as the row at the foot of the list.
                EmptyStateView(title: "All lines are snoozed",
                               markName: "tray",
                               message: allSnoozedText,
                               tint: SidebarSection.inbox.tint,
                               actionTitle: "Bring back",
                               action: { model.bringSnoozedBack() },
                               hint: allSnoozedText,
                               actionIdentifier: "inbox.snoozed.bringBack")
            } else if items.isEmpty, notes.isEmpty {
                EmptyStateView(title: "Inbox zero",
                               markName: "tray",
                               message: inboxZeroMessage,
                               // Build 387: Inbox zero is PARAGON's own "all clear", in coral.
                               tint: Theme.signature,
                               actionTitle: "Capture something\u{2026}",
                               action: { model.activeSheet = .quickCapture },
                               actionIdentifier: "inbox.empty.capture")
            } else {
                // Round 9 (build 316): not inside the iPhone layout, where the band above
                // already says "1 waiting" and this line said "1 to sort" right under it.
                if !phoneLook { header }
                // Round 350 (pick 31): **Select**, then file many lines at once.
                InboxSelectBar(items: items)
                List(selection: Binding(get: { model.inboxSelection }, set: { pick($0) })) {
                    ForEach(items, id: \.triageID) { ref in
                        InboxRow(ref: ref)
                            .tag(ref.triageID)
                            .listRowBackground(plainRowFill)
                            .opacity(dimmed(ref) ? 0.45 : 1)
                        // The quadrant is a row of its own and carries no `.tag`, so it can
                        // never take a selection fill (build 201) and a press on it never
                        // means "pick a different line".
                        if isPhone, ref.triageID == model.inboxSelection {
                            // Build 312: on the phone **File it** opens the projects and
                            // areas at once. Everything else is on the line's long press.
                            InboxQuadrant(ref: ref, pickDate: { pickingDateFor = ref }, filesDirectly: true)
                                // Lines up under the words, past the tick.
                                .padding(.leading, 23)
                                .listRowBackground(plainRowFill)
                                .listRowSeparator(.hidden)
                        }
                    }
                    // Build 299: notes captured into the Inbox, under the tasks.
                    // Build 383 (his Inbox ideas): the notes no longer fill the page — the
                    // heading folds them away, and unfolded they show the newest three first.
                    if !notes.isEmpty {
                        Section {
                            if !notesFolded {
                                ForEach(visibleNotes, id: \.self) { line in
                                    InboxNoteRow(line: line,
                                                 makeProject: { model.startMakeProject(fromInboxNote: line) },
                                                 makeTask: { changeInbox { InboxNotes.makingTask($0, line: line) } },
                                                 delete: { if let inbox { model.removeInboxNote(line, from: inbox.relativePath) } },
                                                 open: { title in model.openWikiLink(title, from: model.vault?.config.inboxFile ?? "Inbox.md") })
                                        .listRowBackground(plainRowFill)
                                }
                                if notes.count > Self.notesPreview {
                                    Button(showAllNotes ? "Show fewer" : "Show all \(notes.count)") {
                                        showAllNotes.toggle()
                                    }
                                    .buttonStyle(.borderless)
                                    .font(Txt.label.weight(.semibold))
                                    .foregroundStyle(SidebarSection.inbox.tint.ink)
                                    .frame(maxWidth: .infinity)
                                    .listRowBackground(plainRowFill)
                                    .accessibilityIdentifier("inbox.notes.showAll")
                                }
                            }
                        } header: {
                            Button { notesFolded.toggle() } label: {
                                HStack(spacing: 6) {
                                    Text("Notes").font(Txt.label.weight(.semibold))
                                    Text("\(notes.count)").font(Txt.label).monospacedDigit()
                                    Spacer(minLength: 0)
                                    MarkImage(notesFolded ? "chevron.down" : "chevron.up", size: 16)
                                }
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(RoundedRectangle(cornerRadius: 8).fill(SidebarSection.inbox.tint))
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .textCase(nil)
                            .accessibilityLabel(notesFolded ? "Notes, folded" : "Notes, open")
                            .accessibilityIdentifier("inbox.notes")
                        }
                    }
                    // Round 350 (pick 30): snoozed lines are out of the list; say so, and
                    // give a way to bring them back.
                    if snoozedCount > 0 {
                        InboxSnoozedRow(count: snoozedCount)
                            .listRowBackground(plainRowFill)
                    }
                }
                // Round 9 (build 316): dragging the list puts the keyboard away. It stayed
                // up and covered the tabs and the round +.
                .scrollDismissesKeyboard(.immediately)
            }
        }
        .focusable()
        // Keeps the keyboard focus (the single keys below need it) but not the ring the Mac
        // draws around a focused view: at launch this column is the first thing on screen and
        // took the focus, so a thick ring in the Mac's accent colour sat around the whole
        // Inbox until something else was clicked (build 197).
        .focusEffectDisabled()
        .onKeyPress(.upArrow) { move(-1) }
        .onKeyPress(.downArrow) { move(1) }
        .onKeyPress(KeyEquivalent("t")) { act { model.setDueDate($0, .today()) } }
        .onKeyPress(KeyEquivalent("m")) { act { model.setDueDate($0, .today().adding(days: 1)) } }
        .onKeyPress(KeyEquivalent("d")) { act { model.toggle($0) } }
        .onKeyPress(.delete) { act { model.deleteTask($0) } }
        // Build 398 (his ask): R or Return renames the picked line, which stays picked.
        .onKeyPress(KeyEquivalent("r")) { renameSelected() }
        .onKeyPress(.return) { renameSelected() }
        .onAppear {
            model.afterUpdate {
                model.inboxShowsNote = false
                model.selectedNotePath = nil
            }
        }
        .onDisappear {
            model.inboxSelecting = false
            model.inboxPickedIDs = []
        }
        .sheet(item: $pickingDateFor) { ref in
            TaskDatePicker(ref: ref, isPresented: Binding(get: { pickingDateFor != nil },
                                                         set: { if !$0 { pickingDateFor = nil } }),
                           tint: SidebarSection.inbox.tint)
        }
    }

    @ViewBuilder
    private var captureBar: some View {
        VStack(alignment: .leading, spacing: 4) {
            captureRow
            // Build 316: a date read from plain words, shown before it is added.
            // Round 9: it starts where the field starts, past the mark, in the Inbox's colour.
            HStack(spacing: 8) {
                MarkImage("tray.and.arrow.down")
                    .hidden()
                    .frame(height: 1)
                    .accessibilityHidden(true)
                PlainDateChip(text: newItem, ignored: $ignoredDateWords, tint: SidebarSection.inbox.tint)
                if findingPlace > 0 {
                    Text("Saving\u{2026}")
                        .font(Txt.label)
                        .foregroundStyle(SidebarSection.inbox.tint.ink)
                        .accessibilityIdentifier("inbox.saving")
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private var captureRow: some View {
        HStack(spacing: 8) {
            MarkImage("tray.and.arrow.down")
                .foregroundStyle(SidebarSection.inbox.tint)
            // Round 9 (build 316): the app's own field on the iPhone, as **Add a task…**.
            TextField("Capture something…", text: $newItem)
                .modifier(DateFieldLook(isPhone: isPhone))
                .focused($captureFocused)
                // Return adds the line. On the empty field it adds nothing and, on the
                // iPhone, the keyboard goes away as it did up to build 315.
                .onSubmit(capture)
            // Round 9 (build 316): the main button keeps its full colour while the field
            // is empty (it was pale). A press with nothing typed puts the cursor in the field.
            Button("Add", action: pressAdd)
                .buttonStyle(.filled(SidebarSection.inbox.tint))
                .accessibilityIdentifier("inbox.add")
        }
    }

    @ViewBuilder
    private var header: some View {
        HStack {
            SectionLabel(title: items.count == 1 ? "1 to sort" : "\(items.count) to sort",
                         count: nil, markName: "tray.full", tint: SidebarSection.inbox.tint)
            Spacer()
            #if os(macOS)
            // The keys exist on the Mac only; on the phone the line only wrapped beside the heading.
            Text("T today · M tomorrow · D done · R rename · ⌫ remove")
                .font(Txt.listSecond)
                .foregroundStyle(.faint)
            #endif
        }
        .padding(.horizontal, Theme.rowEdge) // build 346: on the rows' edge, as the list under it
        .padding(.vertical, 4)
    }

    // MARK: Doing things

    /// Build 299: Make task on a captured note — the Inbox note's text, changed.
    private func changeInbox(_ change: (String) -> String) {
        guard let inbox else { return }
        let new = change(inbox.text)
        if new != inbox.text { model.saveText(new, forNoteAt: inbox.relativePath) }
    }

    /// **Add**: with nothing typed it puts the cursor in the field, once — only the button
    /// does that. Return on the empty field must let go of the field, or the keyboard can
    /// never be put away (the first pictures of build 316).
    private func pressAdd() {
        guard !newItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            if !captureFocused { captureFocused = true }
            return
        }
        capture()
    }

    private func capture() {
        let text = newItem.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        // Build 316: date words that were read ("tomorrow 14:00") are saved as the date mark.
        let line: String = PlainDateChip.line(text, ignoring: ignoredDateWords)
        // Round 352: with **Add the place name** on (Settings), the same look-up as Quick
        // capture: a few seconds at most, and with no answer the line is saved as written.
        // The place goes at the end of the words; `addTask` moves the date mark behind it.
        if CapturePlace.isOn {
            // The field is empty at once, so the next line can be typed while the place is
            // found. A line that was refused comes back in front of what was typed since.
            newItem = ""
            ignoredDateWords = nil
            findingPlace += 1
            CapturePlace.shared.wait(in: model) { place in
                findingPlace -= 1
                if !file(CaptureLines.placed(line, at: place)) {
                    newItem = TypedField.puttingBack([text], typedSince: newItem, separator: " ")
                }
            }
        } else if file(line) {
            newItem = ""
            ignoredDateWords = nil
        }
    }

    /// Into the Inbox note; while that has not come from iCloud, the line is kept and filed when
    /// it is here (`AppModel.capture` says so). False when it is nowhere: it stays in the field.
    private func file(_ line: String) -> Bool {
        if let inbox { return model.addTask(line, to: inbox.relativePath) }
        return model.capture(text: line, target: .inbox) != .lost
    }

    /// Runs a single-key action on the selected line, unless you are typing in the capture box.
    private func act(_ work: @escaping (TaskRef) -> Bool) -> KeyPress.Result {
        guard !captureFocused, !model.inboxRenaming, let ref = selected else { return .ignored }
        let ids = items.map(\.triageID)
        let after = ids.firstIndex(of: ref.triageID).map { $0 + 1 } ?? 0
        InboxItems.movePick(to: after < ids.count ? ids[after] : ids.last, model: model) { work(ref) }
        InboxItems.closeOpenNote(model)
        return .handled
    }

    private func renameSelected() -> KeyPress.Result {
        guard !captureFocused, !model.inboxRenaming, let ref = selected else { return .ignored }
        model.inboxRenameRequest = ref.triageID
        return .handled
    }

    private func move(_ delta: Int) -> KeyPress.Result {
        guard !captureFocused, !items.isEmpty else { return .ignored }
        let ids = items.map(\.triageID)
        let current = model.inboxSelection.flatMap { ids.firstIndex(of: $0) } ?? -1
        let next = min(max(current + delta, 0), ids.count - 1)
        pick(ids[next])
        return .handled
    }

    private func pick(_ id: String?) {
        let changed = id != model.inboxSelection
        model.inboxSelection = id
        guard changed, id != nil else { return }
        // Round 9 (build 316): pressing a line on the iPhone puts the keyboard away too.
        if isPhone, captureFocused { captureFocused = false }
        InboxItems.closeOpenNote(model)
    }
}

/// One line waiting to be sorted, with everything you might do to it.
struct InboxRow: View {
    @EnvironmentObject private var model: AppModel
    let ref: TaskRef
    @State private var editing = false
    @State private var draft = ""
    @FocusState private var fieldFocused: Bool

    var body: some View {
        HStack(spacing: 8) {
            if model.inboxSelecting {
                // Round 350 (pick 31): while selecting, the tick picks the line for filing.
                InboxPickButton(ref: ref)
            } else {
                Button {
                    model.toggle(ref)
                } label: {
                    MarkImage("circle")
                        .rowTint(SidebarSection.inbox.tint)
                }
                .buttonStyle(.plain)
                .help("Mark as done")
            }

            VStack(alignment: .leading, spacing: 2) {
                if editing {
                    TextField("Title", text: $draft)
                        .textFieldStyle(.seen)
                        .focused($fieldFocused)
                        .onSubmit(commit)
                        // Escape = Cancel: the old words stay.
                        .onKeyPress(.escape) { model.inboxRenaming = false; editing = false; return .handled }
                        .accessibilityIdentifier("inbox.renameField")
                        // Build 400: clicking away saves too, and frees R / Return again.
                        .onChange(of: fieldFocused) { _, focused in
                            if !focused, editing { commit() }
                        }
                } else {
                    // Build 367: two lines, and the whole of it for the line that is picked, so a
                    // long line can be read right above the buttons that decide about it.
                    TaskTitleText(Note.removingTag(Note.nextActionTag, from: ref.task.title))
                        .lineLimit(InboxOrder.titleLines(picked: isSelected))
                }
                // Round 9 (build 316): the date and the deadline on one small line, each mark
                // 5 points from its words and the first mark under the first letter of the
                // title (as `Label`s the marks stood 12 points to the right of it).
                if !editing, ref.task.dueDate != nil || ref.task.deadline != nil {
                    WrappingHStack(spacing: RowFact.gap, lineSpacing: 2) {
                        if let due = ref.task.dueDate {
                            // With the time of day when it has one (build 277): the At line can be
                            // reached from the Inbox's **Pick a date**, so this row has to show it.
                            RowFact(ref.task.dueText ?? due.description, ref.task.dueTime == nil ? "calendar" : "clock")
                                .rowTint(due < .today() ? Theme.late.ink : .secondary)
                        }
                        DeadlineLabel(task: ref.task)
                    }
                    .font(Txt.listSecond)
                    .foregroundStyle(.soft)
                }
            }
            Spacer(minLength: 6)
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
        // Nothing here may take the row's click: `.draggable` and `.onTapGesture` both do, and
        // between them they cost builds 71 to 74 — a line could no longer be picked at all.
        // Renaming is on the menu instead, and a line is filed by clicking a destination.
        // Build 367: **a long press shows the whole text**, above the menu (his words: "I need to
        // be able to long press it and show the whole text. Otherwise, I cannot tell if it
        // should be today, tomorrow, or do."). The same press as before, so still nothing here
        // takes the row's click. The Mac's right-click shows no such card; there the whole
        // text is in the picked line and in the **File it** column.
        .contextMenu {
            InboxLineMenu(ref: ref, rename: startEditing)
        } preview: {
            InboxWholeText(ref: ref)
        }
        // **Build 306 (his pick): swipe an Inbox line from the right to move it to tomorrow**,
        // the same button task rows got in build 305, with an Undo in the message. Open lines
        // only. A swipe action takes no click, so a line can still be picked (builds 71–74).
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            if !ref.task.isDone && ref.task.status != .cancelled {
                Button {
                    model.moveTasks([ref], to: DateOnly.today().adding(days: 1),
                                    offersUndo: true, message: "Moved to tomorrow.")
                } label: {
                    Label {
                        Text("Tomorrow")
                    } icon: {
                        Marks.templateImage("sunrise", size: 20)
                    }
                }
                .tint(Theme.eveningTint)
                .accessibilityIdentifier("inbox.swipeTomorrow.\(ref.task.title)")
            }
        }
        // The row is one thing to accessibility, named by its line, and it says out loud
        // whether it is the selected one (build 191). That is what lets a screen test check
        // the very fault of builds 71 to 74 — a line that cannot be picked — and it is also
        // what VoiceOver should have been told all along.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("inbox.\(ref.task.title)")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        .onChange(of: model.inboxRenameRequest) { _, _ in takeRenameRequest() }
    }

    private var isSelected: Bool { model.inboxSelection == ref.triageID }

    /// Build 398: the R / Return keys and the File it title's menu ask through the model.
    private func takeRenameRequest() {
        guard model.inboxRenameRequest == ref.triageID else { return }
        model.inboxRenameRequest = nil
        startEditing()
    }

    private func startEditing() {
        draft = Note.removingTag(Note.nextActionTag, from: ref.task.title)
        model.inboxRenaming = true
        editing = true
        fieldFocused = true
    }

    private func commit() {
        model.inboxRenaming = false
        editing = false
        model.renameTask(ref, to: draft)
    }

}

/// Build 331: the places a line can be filed to, as the rows of a menu. **Suggested** (places
/// whose name shares a telling word with the line) and **Recent** (where he last filed) come
/// first; the whole list follows in its usual order, so nothing is ever hidden. With six
/// places or fewer there are no groups (`FilingOrder`). One view for the phone's **File it**
/// and the long press's **Move to**, so the two cannot come to differ.
struct FilingPlaces: View {
    @EnvironmentObject private var model: AppModel
    let ref: TaskRef
    let places: [Note]

    var body: some View {
        let offer = model.filingOffer(for: ref, among: places)
        // Build 332 (his pick 1): the menu stays as it was; one row on top opens the page
        // with the search field (`FilingSearchPage`). Only with a list long enough to search.
        if model.filingOffersSearch(among: places) {
            Button { model.filingSearch = ref } label: { MarkLabel("Search\u{2026}", "magnifyingglass") }
                .accessibilityIdentifier("file.search.open")
        }
        if !offer.suggested.isEmpty {
            Section("Suggested") {
                ForEach(offer.suggested, id: \.path) { place in
                    Button(place.title) { model.moveTask(ref, to: place.path) }
                        .accessibilityIdentifier("file.suggested.\(place.title)")
                }
            }
        }
        if !offer.recent.isEmpty {
            Section("Recent") {
                ForEach(offer.recent, id: \.path) { place in
                    Button(place.title) { model.moveTask(ref, to: place.path) }
                        .accessibilityIdentifier("file.recent.\(place.title)")
                }
            }
        }
        if offer.isEmpty {
            all
        } else {
            Section("All projects and areas") { all }
        }
    }

    private var all: some View {
        ForEach(places) { note in
            Button(note.displayTitle) { model.moveTask(ref, to: note.relativePath) }
        }
    }
}

/// Build 367: the whole text of a line, shown above its menu on a long press (iPhone and iPad).
/// A picture of the words, not a place to press: iOS draws it and takes it away with the menu.
struct InboxWholeText: View {
    let ref: TaskRef

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TaskTitleText(Note.removingTag(Note.nextActionTag, from: ref.task.title))
                .font(Txt.value)
                .foregroundStyle(Color.primary)
                .fixedSize(horizontal: false, vertical: true)
            if let due = ref.task.dueDate {
                MarkLabel(ref.task.dueText ?? due.description, ref.task.dueTime == nil ? "calendar" : "clock", text: .footnote)
                    .font(Txt.label)
                    .foregroundStyle(due < .today() ? Theme.late.ink : Theme.soft)
            }
        }
        .padding(16)
        .frame(width: 330, alignment: .leading)
        .background(Theme.surface)
        .accessibilityIdentifier("inbox.wholeText")
    }
}

/// Everything else a line can have done to it. **One list, two callers** — the line's own
/// context menu and the quadrant's **File it** button — so the two can never come to offer
/// different things (build 168's rule about one thing drawn in two places).
struct InboxLineMenu: View {
    @EnvironmentObject private var model: AppModel
    let ref: TaskRef
    /// Renaming needs a field to type in, and that field belongs to the line's own row. Nil
    /// in the **File it** column, where the line on the left still carries Rename… on its
    /// context menu.
    var rename: (() -> Void)?

    private var projects: [Note] { InboxItems.destinations(model) }

    var body: some View {
        Menu("Move to") {
            FilingPlaces(ref: ref, places: projects)
        }
        .disabled(projects.isEmpty)
        // Build 422: an idea becomes a project on one page (name, the few questions, deadline).
        Button("Make project\u{2026}") { model.startMakeProject(from: ref) }
            .accessibilityIdentifier("inbox.line.makeProject")
        Menu("Turn into a note") {
            Button("Project") { model.makeNote(from: ref, kind: .project) }
            Button("Area") { model.makeNote(from: ref, kind: .area) }
            Button("Resource") { model.makeNote(from: ref, kind: .resource) }
            Button("Goal") { model.makeNote(from: ref, kind: .goal) }
        }
        Divider()
        Button("Block time for this…") { model.blockTime(for: ref) }
        Button("Remove the date") { model.setDueDate(ref, nil) }
            .disabled(ref.task.dueDate == nil)
        // Round 350 (pick 30): put the line aside until a later day.
        InboxSnoozeMenu(ref: ref)
        if let rename {
            Button("Rename…") { rename() }
        }
        Divider()
        Button("Remove", role: .destructive) { model.deleteTask(ref) }
    }
}

/// The four things you do to a line, as a two-by-two of buttons with a word under each
/// symbol. His ask, in his words: *"maybe we could put the four buttons in a quadrant so that
/// they can be a bit larger and a bit cooler."*
///
/// **Two places draw it and never both at once** (he picked shapes B and C from a preview,
/// https://claude.ai/artifact/6iM9P8KrBH2mcTSmURxdLN): the **File it** column on the Mac,
/// where the line being sorted already lives, and inside the selected line itself on the
/// phone, which has no third column.
///
/// The three date buttons use build 142's two-state language — the tint filled with a solid
/// border for the one the line is already set to, a thin solid grey border for the others —
/// so the quadrant also says where the line stands. **Off is never dashed** (build 281's rule
/// for `StateToggle`, carried here in round 352; `LookRulesTests` checks it). **File it** has
/// the same grey border: it opens a menu and is never "on".
struct InboxQuadrant: View {
    @EnvironmentObject private var model: AppModel
    let ref: TaskRef
    /// Opens the date sheet. The state lives in whichever column drew the quadrant, because
    /// the sheet belongs to that screen (build 44: one `.sheet` per screen, never two).
    let pickDate: () -> Void
    var rename: (() -> Void)?
    /// **Build 312, the phone only.** File it opens the list of projects and areas at once:
    /// tap the line, tap File it, tap the project — three taps, where it was four with
    /// **Move to** one menu deeper. Turn into a note, Block time, Remove the date, Rename and
    /// Delete are all on the line's long press (`InboxRow`'s context menu), so nothing is lost.
    var filesDirectly = false

    private var destinations: [Note] { InboxItems.destinations(model) }

    private var tint: Color { SidebarSection.inbox.tint }
    /// Both written out rather than compared as `dueDate == .today()`: the left side is an
    /// optional there, and leaning on Swift to find `today()` through it is the kind of
    /// inference that costs a whole build when there is no compiler in this container.
    private var today: DateOnly { DateOnly.today() }
    private var tomorrow: DateOnly { DateOnly.today().adding(days: 1) }

    /// A date that is neither today nor tomorrow, so the third button can light up too.
    private var hasOtherDate: Bool {
        guard let due = ref.task.dueDate else { return false }
        return due != today && due != tomorrow
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                button("sun.max", "Today", id: "today", isOn: ref.task.dueDate == today) {
                    model.setDueDate(ref, today)
                }
                button("sunrise", "Tomorrow", id: "tomorrow", isOn: ref.task.dueDate == tomorrow) {
                    model.setDueDate(ref, tomorrow)
                }
            }
            HStack(spacing: 6) {
                button("calendar", "Pick a date", id: "date", isOn: hasOtherDate, action: pickDate)
                Menu {
                    if !filesDirectly {
                        InboxLineMenu(ref: ref, rename: rename)
                    } else {
                        if destinations.isEmpty {
                            // An empty menu opens as nothing at all (build 100): say why.
                            Text("No project or area yet")
                        } else {
                            FilingPlaces(ref: ref, places: destinations)
                        }
                        // Round 352: the same **Snooze until…** as the line's long press, so
                        // the phone can put a line aside from the four buttons too.
                        Divider()
                        InboxSnoozeMenu(ref: ref)
                    }
                } label: {
                    face("tray.and.arrow.down", "File it", isOn: false)
                }
                .menuIndicator(.hidden)
                .accessibilityIdentifier("inbox.quad.file")
            }
        }
        // Reaches the Menu as well, which macOS would otherwise draw with a border of its own.
        .buttonStyle(.plain)
    }

    private func button(_ symbol: String, _ title: String, id: String,
                        isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            face(symbol, title, isOn: isOn)
        }
        .accessibilityIdentifier("inbox.quad.\(id)")
        .help(title)
    }

    private func face(_ symbol: String, _ title: String, isOn: Bool) -> some View {
        VStack(spacing: 3) {
            MarkImage(symbol)
            Text(title)
                .font(Txt.listSecond.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .foregroundStyle(isOn ? tint.capsuleWords : Color.primary.opacity(0.62))
        .background {
            if isOn {
                RoundedRectangle(cornerRadius: 9).fill(tint.opacity(0.18))
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 9)
                .strokeBorder(isOn ? tint.opacity(0.75) : Color.primary.opacity(0.3),
                              lineWidth: isOn ? 1.3 : 1.1)
        }
        .contentShape(RoundedRectangle(cornerRadius: 9))
    }
}

/// The Inbox section's right-hand column: the line you are sorting, and where it can go.
/// Drag a line onto a destination, or select it and click one.
struct InboxFileItView: View {
    @EnvironmentObject private var model: AppModel

    @State private var foldedAreas: Set<String> = []
    /// Build 291: the Projects and Areas groups fold away, remembered.
    @AppStorage("inboxProjectsFolded") private var projectsFolded = false
    @AppStorage("inboxAreasFolded") private var areasFolded = false
    /// The quadrant's **Pick a date**. This column's one and only sheet (build 44).
    @State private var pickingDate: TaskRef?
    /// Build 433: the words in the column's search field. While there are any, the list is flat.
    @State private var query = ""

    private var searching: Bool { !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    private var matches: [Note] {
        let all = destinations
        let found = FilingOrder.matching(all.map { FilingOrder.Place(path: $0.relativePath, title: $0.displayTitle) }, query)
        let byPath = Dictionary(all.map { ($0.relativePath, $0) }, uniquingKeysWith: { first, _ in first })
        return found.compactMap { byPath[$0.path] }
    }

    private var searchField: some View {
        HStack(spacing: 6) {
            TextField("Search projects and areas", text: $query, prompt: Text("Search projects and areas"))
                .textFieldStyle(.seen)
                .autocorrectionDisabled()
                .onSubmit {
                    if searching, let ref = selected, let first = matches.first {
                        InboxItems.file(ref, into: first.relativePath, model: model)
                    }
                }
                .accessibilityIdentifier("inbox.places.search")
            if !query.isEmpty {
                Button("Clear") { query = "" }
                    .buttonStyle(.borderless)
                    .font(Txt.label)
                    .accessibilityIdentifier("inbox.places.clear")
            }
        }
    }

    private var selected: TaskRef? { InboxItems.selected(model) }
    private var destinations: [Note] { InboxItems.destinations(model) }
    private var projects: [Note] { InboxItems.projects(model) }
    private var branches: [AreaBranch] { InboxItems.areaBranches(model) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Build 291: "File it" and its card only once a line is picked; before that the
            // grey "Pick a line on the left…" box said what the heading below already says.
            if selected != nil {
                SectionLabel(title: "File it", count: nil, markName: "tray.and.arrow.down",
                             tint: SidebarSection.inbox.tint)
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                selectedCard
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
            }
            // **Shape C, the Mac's half.** The lines on the left lost their four small grey
            // symbols; the quadrant lives here instead, right under the line it acts on and
            // above the places that line can go, so everything you can do to one line is in
            // one column.
            if let ref = selected {
                InboxQuadrant(ref: ref, pickDate: { pickingDate = ref })
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
            }
            SectionLabel(title: destinationsTitle, count: nil, markName: nil, tint: SidebarSection.inbox.tint)
                .padding(.horizontal, 16)
                .padding(.top, selected == nil ? 14 : 16)
            if destinations.isEmpty {
                Text("You have no active projects or areas yet. Make one from a line with the button below.")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
            }
            if model.filingOffersSearch(among: destinations) {
                searchField
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    if searching {
                        let found = matches
                        if found.isEmpty {
                            Text("No project or area with these words.")
                                .font(Txt.label)
                                .foregroundStyle(.soft)
                                .accessibilityIdentifier("inbox.places.none")
                        }
                        ForEach(found) { note in
                            DestinationRow(note: note, selected: selected)
                        }
                    }
                    if !projects.isEmpty, !searching {
                        foldLabel("Projects", count: projects.count, tint: ParaKind.project.tint,
                                  open: Binding(get: { !projectsFolded }, set: { projectsFolded = !$0 }))
                        if !projectsFolded {
                            ForEach(projects) { note in
                                DestinationRow(note: note, selected: selected)
                            }
                        }
                    }
                    if !branches.isEmpty, !searching {
                        foldLabel("Areas", count: branches.count, tint: ParaKind.area.tint,
                                  open: Binding(get: { !areasFolded }, set: { areasFolded = !$0 }))
                            .padding(.top, projects.isEmpty ? 0 : 8)
                        if !areasFolded {
                            ForEach(branches) { branch in
                                AreaDestinationGroup(branch: branch, selected: selected, folded: $foldedAreas)
                            }
                        }
                    }
                }
            // Build 318: a fold kept in the settings carries no movement by itself; this gives it one (0.2 s).
            .animation(Motion.fold, value: projectsFolded)
            .animation(Motion.fold, value: areasFolded)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
            }
            footer
                .padding(16)
        }
        // The line was filed or another one picked: the next one starts with the whole list.
        .onChange(of: selected?.triageID) { was, _ in if was != nil { query = "" } }
        .sheet(item: $pickingDate) { ref in
            TaskDatePicker(ref: ref, isPresented: Binding(get: { pickingDate != nil },
                                                         set: { if !$0 { pickingDate = nil } }))
        }
    }

    private var destinationsTitle: String {
        selected == nil ? "Where things go" : "\(DeviceWords.click) where it should go"
    }

    /// A coloured heading over each group. `SectionLabel` paints itself secondary, and the
    /// point here is that green means project and pink means area.
    private func foldLabel(_ title: String, count: Int, tint: Color, open: Binding<Bool>) -> some View {
        FoldButton(isOpen: open, accessibilityName: title) {
            Heading(text: title, color: tint, count: count)
        }
        .padding(.top, 4)
        .accessibilityIdentifier("inbox.fold.\(title)")
    }

    private func groupLabel(_ title: String, tint: Color) -> some View {
        Heading(text: title, color: tint)
            .padding(.top, 4)
    }

    @ViewBuilder
    private var selectedCard: some View {
        if let ref = selected {
            VStack(alignment: .leading, spacing: 6) {
                TaskTitleText(Note.removingTag(Note.nextActionTag, from: ref.task.title))
                    .font(Txt.sectionTitle)
                    .fixedSize(horizontal: false, vertical: true)
                    // Build 398: it had no menu at all. Right-click → Rename… opens the
                    // line's field on the left; the rest is the line's own menu.
                    .contextMenu {
                        Button("Rename\u{2026}") { model.inboxRenameRequest = ref.triageID }
                        Divider()
                        InboxLineMenu(ref: ref)
                    }
                    .accessibilityIdentifier("inbox.fileIt.title")
                if let due = ref.task.dueDate {
                    MarkLabel(ref.task.dueText ?? due.description, ref.task.dueTime == nil ? "calendar" : "clock", text: .footnote)
                        .font(Txt.label)
                        .foregroundStyle(due < .today() ? Theme.late.ink : Theme.soft)
                }
                if ref.task.deadline != nil {
                    DeadlineLabel(task: ref.task)
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(.quaternary.opacity(0.4), in: RoundedRectangle(cornerRadius: 10))
        } else {
            Text(DeviceWords.holds ? "Pick a line, then tap where it should go." : "Pick a line on the left, then click where it should go.")
                .font(Txt.value)
                .foregroundStyle(.soft)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(.quaternary.opacity(0.25), in: RoundedRectangle(cornerRadius: 10))
        }
    }

    @ViewBuilder
    private var footer: some View {
        VStack(alignment: .leading, spacing: 10) {
            Menu {
                Button("Project") { make(.project) }
                Button("Area") { make(.area) }
                Button("Resource") { make(.resource) }
            } label: {
                MarkLabel("New note from this line…", "plus")
            }
            .disabled(selected == nil)
            Button("Open the Inbox note") {
                model.inboxShowsNote = true
                model.selectedNotePath = InboxItems.note(model)?.relativePath
            }
            .buttonStyle(.borderless)
            .font(Txt.value)
        }
    }

    private func make(_ kind: ParaKind) {
        guard let ref = selected else { return }
        // Still in the list: no note was made of it, and it stays picked.
        InboxItems.movePick(to: nil, model: model) {
            model.makeNote(from: ref, kind: kind)
            return !InboxItems.waiting(model).contains { $0.triageID == ref.triageID }
        }
    }
}

/// An area with its sub-areas under it: the same cards, joined by a thin rail so a family
/// reads as one thing, and foldable when the list gets long.
struct AreaDestinationGroup: View {
    let branch: AreaBranch
    let selected: TaskRef?
    @Binding var folded: Set<String>

    private var isFolded: Bool { folded.contains(branch.area.relativePath) }

    private func toggle() {
        if isFolded {
            folded.remove(branch.area.relativePath)
        } else {
            folded.insert(branch.area.relativePath)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                DestinationRow(note: branch.area, selected: selected)
                if !branch.subAreas.isEmpty {
                    Button(action: toggle) {
                        MarkImage(isFolded ? "chevron.right" : "chevron.down", text: .footnote)
                            .foregroundStyle(.soft)
                            // The drawing is 12 points; the press area is 16 by 22. The negative
                            // padding keeps the row as tall as it was with the 16-point mark.
                            .frame(width: 16, height: 22)
                            .contentShape(Rectangle())
                            .padding(.vertical, -3)
                    }
                    .buttonStyle(.plain)
                    .help(isFolded ? "Show the sub-areas" : "Hide the sub-areas")
                }
            }
            if !branch.subAreas.isEmpty, !isFolded {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(branch.subAreas) { child in
                        HStack(spacing: 6) {
                            Rectangle()
                                .fill(.quaternary)
                                .frame(width: 10, height: 1)
                            DestinationRow(note: child, selected: selected)
                        }
                    }
                }
                .padding(.leading, 12)
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(.quaternary)
                        .frame(width: 1)
                        .padding(.vertical, 2)
                }
            }
        }
    }
}

/// One place a line can be filed, as a click target and a drop target.
struct DestinationRow: View {
    @EnvironmentObject private var model: AppModel
    let note: Note
    let selected: TaskRef?
    @State private var hovering = false

    var body: some View {
        Button {
            if let selected { InboxItems.file(selected, into: note.relativePath, model: model) }
        } label: {
            HStack(spacing: 10) {
                TintStripe(color: note.kind.tint, height: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(note.displayTitle)
                        .lineLimit(1)
                    Text(subtitle)
                        .font(Txt.listSecond)
                        .foregroundStyle(.soft)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(background, in: RoundedRectangle(cornerRadius: 9))
            .overlay {
                RoundedRectangle(cornerRadius: 9)
                    .strokeBorder(.quaternary, lineWidth: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(selected == nil)
        .onHover { hovering = $0 }
        .acceptsTaskDrop { ref in InboxItems.file(ref, into: note.relativePath, model: model) }
        .help(selected == nil ? "Select a line on the left first" : "Move it to \(note.displayTitle)")
    }

    private var isSubArea: Bool { model.index.parentArea(of: note) != nil }

    /// Hovering while a line is picked shows where it would land; a sub-area otherwise sits
    /// on a faint tint of its own colour, so a family reads as a family.
    private var background: Color {
        if hovering, selected != nil { return Color.accentColor.opacity(0.10) }
        return isSubArea ? note.kind.tint.opacity(0.05) : .clear
    }

    private var subtitle: String {
        // Build 424: the ONE count (`TaskCount`).
        let open = note.taskCount.open
        let kind = note.kind == .project ? "Project" : (isSubArea ? "Sub-area" : "Area")
        return open == 0 ? kind : "\(kind) · \(TaskCount.openText(open))"
    }
}

/// Build 299: one note captured into the Inbox — its words, Make task, and the bin.
/// Build 422: **Make project…** in front of them (not on a picture or a PDF). A short note keeps
/// one line; a long one has its buttons on a line of their own under the words, at the right.
struct InboxNoteRow: View {
    let line: InboxNotes.Line
    var makeProject: (() -> Void)?
    let makeTask: () -> Void
    let delete: () -> Void
    var open: (String) -> Void = { _ in }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                // Build 318: a shared picture or PDF shows as itself and opens large on a press;
                // it is not something to make a task of.
                InboxNoteWords(text: line.text)
                buttons
            }
            VStack(alignment: .leading, spacing: 2) {
                InboxNoteWords(text: line.text)
                HStack(spacing: 8) {
                    Spacer(minLength: 0)
                    buttons
                }
            }
        }
        // `.contain` first: a name on a container alone hides the buttons inside from the
        // screen tests and VoiceOver.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("inbox.note")
    }

    @ViewBuilder
    private var buttons: some View {
        let isAttachment = InboxNoteWords.isAttachment(line.text)
        if let makeProject, !isAttachment {
            Button("Make project\u{2026}", action: makeProject)
                .buttonStyle(.filled(ParaKind.project.tint))
                .controlSize(.small)
                .fixedSize()
                .help("Turn this idea into a project: a name, a few questions, a deadline")
                .accessibilityIdentifier("inbox.note.makeProject")
        }
        if let link = VoiceThought.link(inInboxLine: line.text) {
            // Build 348: a line that leads to a note opens it; it is not made a task.
            Button("Open") { open(link.title) }
                .buttonStyle(.filled(SidebarSection.inbox.tint))
                .controlSize(.small)
                .fixedSize()
                .accessibilityIdentifier("inbox.note.open")
        } else if !isAttachment {
            Button("Make task", action: makeTask)
                .buttonStyle(.filled(SidebarSection.inbox.tint))
                .controlSize(.small)
                .fixedSize()
                .accessibilityIdentifier("inbox.note.makeTask")
        }
        // Build 383: only the bin, no word, but a wide tap area (44 pt) so a thumb hits it.
        Button(action: delete) {
            MarkImage("trash", size: Marks.tap)
                .frame(width: 44, height: 36)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Remove")
        .buttonStyle(.borderless)
        .foregroundStyle(.red)
        .padding(.trailing, -8)
        .help("Remove this note")
        .accessibilityIdentifier("inbox.note.delete")
    }
}
