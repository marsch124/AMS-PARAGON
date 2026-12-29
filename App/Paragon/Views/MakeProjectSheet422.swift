import SwiftUI
import ParagonCore

/// Build 422: **Make project** — one page that turns an idea into a project (his picks 1, 2,
/// 10 and 11 of the plan "from idea to project").
///
/// His own words stand at the top. Under them a name and the few questions: Done when, Why,
/// First step, What could stop it, and the deadline. Each question has **Answer by voice**.
/// **Make project** makes the lot in one go (`AppModel.makeProject`); **Cancel** makes nothing
/// and leaves the idea where it is.
///
/// - The main button is always in full colour. Pressed without a name it makes nothing, says
///   so under the name and puts the cursor there.
/// - Return in a text box is a new line (in the name: on to the first question). It never
///   makes the project: on the Mac that is ⌘Return, as the grey line at the foot says.
struct MakeProjectSheet: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.scenePhase) private var scenePhase

    @State private var name = ""
    @State private var doneWhen = ""
    @State private var why = ""
    @State private var firstStep = ""
    @State private var obstacles = ""
    @State private var deadline: DateOnly?
    @State private var deadlinePick: DeadlinePick?
    @State private var pickedDay = Date()
    @State private var shared = false
    @State private var showsAllWords = false
    @State private var problem: String?
    @State private var offersMindMap = false
    @State private var loaded = false

    @StateObject private var dictation = CaptureDictation()
    /// The question the microphone writes into, and what it last wrote there.
    @State private var listening: Question?
    @State private var spoken: String?
    @FocusState private var focus: Field?

    private var tint: Color { ParaKind.project.tint }
    private var draft: MakeProjectDraft? { model.makeProjectDraft }
    private var person: String { model.makeProjectSharesWith }

    enum Question: String, CaseIterable, Hashable {
        case doneWhen, why, firstStep, obstacles

        var title: String {
            switch self {
            case .doneWhen: return MakeProject.doneWhenHeading
            case .why: return MakeProject.whyHeading
            case .firstStep: return MakeProject.firstStepHeading
            case .obstacles: return MakeProject.obstaclesHeading
            }
        }

        var hint: String {
            switch self {
            case .doneWhen: return "What is true when it is finished?"
            case .why: return "What is it good for?"
            case .firstStep: return "The first thing to do. It becomes the first task."
            case .obstacles: return "Risks, limits, open questions"
            }
        }
    }

    enum Field: Hashable {
        case name
        case question(Question)
    }

    enum DeadlinePick: String, CaseIterable, Hashable {
        case twoWeeks, month, threeMonths, day

        var title: String {
            switch self {
            case .twoWeeks: return "2 weeks"
            case .month: return "1 month"
            case .threeMonths: return "3 months"
            case .day: return "Pick a date\u{2026}"
            }
        }

        func date(from today: Date, calendar: Calendar = DateOnly.calendar) -> Date? {
            switch self {
            case .twoWeeks: return calendar.date(byAdding: .day, value: 14, to: today)
            case .month: return calendar.date(byAdding: .month, value: 1, to: today)
            case .threeMonths: return calendar.date(byAdding: .month, value: 3, to: today)
            case .day: return nil
            }
        }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ideaBox
                    nameRow
                    ForEach(Question.allCases, id: \.self) { question in
                        questionRow(question)
                    }
                    deadlineRow
                    sharedRow
                    mindMapLine
                }
                .padding(pagePad)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollDismissesKeyboard(.interactively)
            // The calendar opens below the pills: the page moves so it is seen whole.
            .onChange(of: deadlinePick) { _, pick in
                guard pick == .day else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(Motion.scroll) { proxy.scrollTo(Self.calendarID, anchor: .bottom) }
                }
            }
        }
        #if os(macOS)
        // The keys stay in sight under the page, whatever is scrolled.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Text("Return: new line \u{00B7} \u{2318}Return: Make project \u{00B7} Esc: Cancel")
                .font(Txt.label)
                .foregroundStyle(Theme.soft)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, pagePad)
                .padding(.vertical, 6)
                .background(.bar)
        }
        .frame(width: 520, height: 700)
        #endif
        .sheetChrome(title: "Idea to project", tint: tint, actionTitle: "Make project",
                     actionIdentifier: "makeProject.make", returnActs: false,
                     cancel: cancel, act: make)
        .interactiveDismissDisabled()
        .tint(tint.ink)
        .onAppear(perform: load)
        .onDisappear { dictation.stop() }
        .task(id: scenePhase) { offersMindMap = model.seedboardOpensProjectMaps }
        .onChange(of: name) { _, _ in problem = nil }
        // He typed into the box the microphone writes into: his typing wins, listening stops.
        .onChange(of: listeningText) { _, now in
            if listening != nil, dictation.isListening, let spoken, now != spoken { stopListening() }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("makeProject.page")
    }

    private static let calendarID = "makeProject.calendar.place"

    private var pagePad: CGFloat {
        #if os(macOS)
        return 20
        #else
        return 14
        #endif
    }

    // MARK: The idea

    private var ideaBox: some View {
        let words = draft?.words ?? ""
        return VStack(alignment: .leading, spacing: 4) {
            Text("Your idea")
                .font(Txt.label.weight(.semibold))
                .foregroundStyle(SidebarSection.inbox.tint.ink)
            if !words.isEmpty {
                Text(words)
                    .font(Txt.value)
                    .lineLimit(showsAllWords ? nil : 4)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
                    .accessibilityIdentifier("makeProject.words")
                if words.count > 220 {
                    Button(showsAllWords ? "Show less" : "Show all") { showsAllWords.toggle() }
                        .buttonStyle(.borderless)
                        .font(Txt.label.weight(.semibold))
                        .foregroundStyle(SidebarSection.inbox.tint.ink)
                        .accessibilityIdentifier("makeProject.words.all")
                }
            }
            if let remark = draft?.remark {
                Text(remark)
                    .font(Txt.label)
                    .foregroundStyle(Theme.soft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(SidebarSection.inbox.tint.opacity(0.10), in: RoundedRectangle(cornerRadius: 9))
    }

    // MARK: The name

    private var nameRow: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Name")
                .font(Txt.label.weight(.semibold))
                .foregroundStyle(tint.ink)
            TextField("The project's name", text: $name)
                .textFieldStyle(.roundedBorder)
                .font(Txt.value)
                .focused($focus, equals: .name)
                .onSubmit { focus = .question(.doneWhen) }
                .accessibilityIdentifier("makeProject.name")
            if let problem {
                Text(problem)
                    .font(Txt.label.weight(.semibold))
                    .foregroundStyle(Theme.attention.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("makeProject.problem")
            }
        }
    }

    // MARK: The questions

    private func questionRow(_ question: Question) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 8) {
                Text(question.title)
                    .font(Txt.label.weight(.semibold))
                    .foregroundStyle(tint.ink)
                Spacer(minLength: 8)
                Button { pressVoice(question) } label: {
                    VoiceFace(isOn: listening == question && dictation.isListening, tint: tint)
                }
                .buttonStyle(.plain)
                .help("Speak, and PARAGON writes your answer into the box")
                .accessibilityIdentifier("makeProject.voice.\(question.rawValue)")
            }
            answerBox(question)
            if listening == question, let said = dictation.problem {
                Text(said)
                    .font(Txt.label)
                    .foregroundStyle(Theme.attention.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("makeProject.voice.problem")
            }
        }
    }

    @ViewBuilder
    private func answerBox(_ question: Question) -> some View {
        #if os(macOS)
        // A text editor, so Return is a new line; a text field would take Return as "done".
        ZStack(alignment: .topLeading) {
            TextEditor(text: binding(question))
                .font(Txt.value)
                .scrollContentBackground(.hidden)
                .focused($focus, equals: .question(question))
                // Tab goes to the next question (⇧Tab back) and never types a tab into the answer.
                .onKeyPress(keys: [.tab, KeyEquivalent("\u{19}")]) { press in
                    let all = Question.allCases
                    guard let i = all.firstIndex(of: question) else { return .ignored }
                    let back = press.modifiers.contains(.shift) || press.key == KeyEquivalent("\u{19}")
                    let next = back ? i - 1 : i + 1
                    focus = next < 0 ? .name : (next < all.count ? .question(all[next]) : .name)
                    return .handled
                }
                .frame(height: 40)
                .accessibilityIdentifier("makeProject.\(question.rawValue)")
            if text(question).isEmpty {
                Text(question.hint)
                    .font(Txt.value)
                    .foregroundStyle(Theme.soft.opacity(0.75))
                    .padding(.leading, 5)
                    .allowsHitTesting(false)
            }
        }
        .padding(4)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Color.secondary.opacity(0.3), lineWidth: 1))
        #else
        TextField(question.hint, text: binding(question), axis: .vertical)
            .lineLimit(1...6)
            .textFieldStyle(.roundedBorder)
            .font(Txt.value)
            .focused($focus, equals: .question(question))
            .accessibilityIdentifier("makeProject.\(question.rawValue)")
        #endif
    }

    private func binding(_ question: Question) -> Binding<String> {
        switch question {
        case .doneWhen: return $doneWhen
        case .why: return $why
        case .firstStep: return $firstStep
        case .obstacles: return $obstacles
        }
    }

    private func text(_ question: Question) -> String { binding(question).wrappedValue }

    /// The words of the box the microphone writes into ("" when it writes into none).
    private var listeningText: String { listening.map(text) ?? "" }

    // MARK: Answer by voice

    private func pressVoice(_ question: Question) {
        let wasListeningHere = listening == question && dictation.isListening
        stopListening()
        guard !wasListeningHere else { return }
        let base = text(question).trimmingCharacters(in: .whitespacesAndNewlines)
        let start = base.isEmpty ? "" : base + " "
        listening = question
        spoken = text(question)
        focus = nil
        dictation.toggle { words in
            guard listening == question else { return }
            // Typed while it was still getting ready: the typing stays, listening stops.
            if let spoken, text(question) != spoken { stopListening(); return }
            let next = start + words
            spoken = next
            binding(question).wrappedValue = next
        }
    }

    private func stopListening() {
        dictation.stop()
        // The box and its problem line stay known until another question is pressed, so a
        // sentence about the microphone does not vanish with the press that caused it.
        spoken = nil
    }

    // MARK: The deadline

    private var deadlineRow: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Text("Deadline")
                    .font(Txt.label.weight(.semibold))
                    .foregroundStyle(tint.ink)
                Text(deadline?.description ?? "none")
                    .font(Txt.label)
                    .foregroundStyle(deadline == nil ? Theme.soft : Color.primary)
                    .accessibilityIdentifier("makeProject.deadline")
            }
            // Four short pills in one row; at a large text size they wrap to two rows.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { pills(DeadlinePick.allCases) }
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) { pills([.twoWeeks, .month]) }
                    HStack(spacing: 6) { pills([.threeMonths, .day]) }
                }
            }
            if deadlinePick == .day {
                DatePicker("Deadline", selection: $pickedDay, in: Date()..., displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .frame(maxWidth: 340)
                    .onChange(of: pickedDay) { _, day in deadline = DateOnly(day) }
                    .accessibilityIdentifier("makeProject.deadline.calendar")
                    .id(Self.calendarID)
            }
        }
    }

    @ViewBuilder
    private func pills(_ picks: [DeadlinePick]) -> some View {
        ForEach(picks, id: \.self) { pick in
            let chosen = deadlinePick == pick
            Button { choose(pick) } label: {
                Text(pick.title)
                    .font(Txt.label.weight(.semibold))
                    .lineLimit(1)
                    .foregroundStyle(chosen ? Color.white : Color.primary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(chosen ? tint.deep : Color.clear, in: Capsule())
                    .overlay(Capsule().strokeBorder(chosen ? Color.clear : Color.secondary.opacity(0.45), lineWidth: 1))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(chosen ? .isSelected : [])
            .accessibilityIdentifier("makeProject.deadline.\(pick.rawValue)")
        }
    }

    /// A press on the chosen pill takes the deadline away again.
    private func choose(_ pick: DeadlinePick) {
        if deadlinePick == pick {
            deadlinePick = nil
            deadline = nil
            return
        }
        deadlinePick = pick
        if let date = pick.date(from: Date()) {
            deadline = DateOnly(date)
        } else {
            deadline = DateOnly(pickedDay)
        }
    }

    // MARK: Shared, and the mind map

    private var sharedRow: some View {
        VStack(alignment: .leading, spacing: 3) {
            Toggle(isOn: $shared) {
                MarkLabel("Shared with \(person)", "people")
                    .font(Txt.value)
            }
            // A switch on the Mac too (its own default is a tick box).
            .toggleStyle(.switch)
            .tint(Theme.sharedTint.ink)
            .accessibilityIdentifier("makeProject.shared")
            Text("\(person) gets its tasks once you share its list in Apple Reminders. Share\u{2026} on the project page says how.")
                .font(Txt.label)
                .foregroundStyle(Theme.soft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var mindMapLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            MarkImage("material.map", text: .footnote)
                .foregroundStyle(offersMindMap ? tint.ink : Theme.soft)
            Text(offersMindMap
                 ? "Its mind map goes into Material, filled with these answers."
                 : "No mind map yet: Seedboard on this device is missing or too old. After its update, Add mind map on the project page makes it.")
                .font(Txt.label)
                .foregroundStyle(Theme.soft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("makeProject.map")
    }

    // MARK: Cancel and Make project

    private func load() {
        guard !loaded else { return }
        loaded = true
        name = draft?.name ?? ""
        // The name is there already when the idea gave one; the cursor starts where he writes.
        // On the Mac the first question takes the keys, so a press on Space never lands on Cancel.
        #if os(macOS)
        DispatchQueue.main.async { focus = name.isEmpty ? .name : .question(.doneWhen) }
        #else
        DispatchQueue.main.async { focus = name.isEmpty ? .name : nil }
        #endif
    }

    private func cancel() {
        dictation.stop()
        model.cancelMakeProject()
    }

    private func make() {
        dictation.stop()
        guard let draft else {
            model.cancelMakeProject()
            return
        }
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            problem = "Give the project a name."
            focus = .name
            return
        }
        let answers = MakeProject.Answers(name: name, doneWhen: doneWhen, why: why, firstStep: firstStep,
                                          obstacles: obstacles, deadline: deadline,
                                          sharedWith: shared ? [person] : [])
        if let said = model.makeProject(from: draft, answers: answers) {
            problem = said
            focus = .name
        }
    }
}

/// **Answer by voice** on a question: a small capsule in the project's colour; while the
/// microphone listens it is filled and says **Stop**.
private struct VoiceFace: View {
    let isOn: Bool
    let tint: Color

    var body: some View {
        MarkLabel(isOn ? "Stop" : "Answer by voice", isOn ? "stop.fill" : "mic", text: .footnote)
            .font(Txt.label.weight(.semibold))
            .lineLimit(1)
            .foregroundStyle(isOn ? Color.white : tint.capsuleWords)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(isOn ? tint.deep : tint.opacity(0.14), in: Capsule())
            .overlay(Capsule().strokeBorder(isOn ? Color.clear : tint.opacity(0.55), lineWidth: 1))
            .contentShape(Capsule())
    }
}
