import SwiftUI
import FoundationModels
import ParagonCore

// Build 405 (his pick): **Ask your notes**. He types a question; `AskNotes` (Core) picks the
// notes that fit with the app's own search and cuts them to size; Apple's on-device model
// (`FoundationModels`, as the meeting notes use it) writes a short answer from ONLY those
// notes; the page lists the notes as links. Nothing leaves the device, and the page says so.

/// The on-device model, asked about the notes.
enum AskModel {
    /// Checked the way the voice notes check it (`VoiceWordsSupport`).
    /// False on a system before 26, which has no such model.
    static var isAvailable: Bool {
        guard #available(iOS 26.0, macOS 26.0, *) else { return false }
        return SystemLanguageModel.default.availability == .available
    }

    /// The answer, or nil when the model gave none within a minute and a half. A second try
    /// with the three best notes follows a first that failed (too much to read at once).
    @MainActor
    static func answer(to question: String, from sources: [AskNotes.Source]) async -> String? {
        await VoiceRace.first(within: 90, otherwise: String?.none) { @MainActor () async -> String? in
            if let first = await write(question, sources) { return first }
            guard sources.count > 3 else { return nil }
            return await write(question, Array(sources.prefix(3)))
        }
    }

    @MainActor
    private static func write(_ question: String, _ sources: [AskNotes.Source]) async -> String? {
        guard #available(iOS 26.0, macOS 26.0, *) else { return nil }
        let session = LanguageModelSession(instructions: AskNotes.instructions)
        do {
            let reply = try await session.respond(to: AskNotes.prompt(question: question, sources: sources))
            let words = reply.content.trimmingCharacters(in: .whitespacesAndNewlines)
            return words.isEmpty ? nil : words
        } catch {
            return nil
        }
    }
}

extension AppModel {
    /// Opens the Ask your notes page, with a question (a Jump row) or empty. Never over another sheet.
    func openAsk(_ question: String = "") {
        guard vault != nil else { return }
        askQuestion = question.trimmingCharacters(in: .whitespacesAndNewlines)
        if activeSheet == nil { activeSheet = .ask }
    }

    /// The notes a question takes. Work is kept apart: nothing from a Work note is read.
    func askSources(for question: String) -> [AskNotes.Source] {
        AskNotes.sources(for: question, in: index, pictureText: pictureText,
                         archiveFolder: vault?.config.archiveFolder,
                         leavingOut: { self.isWorkNote($0) })
    }
}

/// The page: the question field, **Ask**, the answer, **From these notes**, **Done**.
struct AskNotesPage: View {
    @EnvironmentObject private var model: AppModel

    @State private var question = ""
    @State private var asked = ""
    @State private var answer: String?
    /// One plain line in place of an answer: no notes, no model, or no answer this time.
    @State private var notice: String?
    @State private var sources: [AskNotes.Source] = []
    @State private var working = false
    @State private var run = 0
    @FocusState private var focused: Bool

    private var tint: Color { Theme.askTint }
    private var canAsk: Bool {
        !working && !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        content
            .tint(tint.ink)
            .onAppear {
                question = model.askQuestion
                model.askQuestion = ""
                if question.isEmpty { focused = true } else { ask() }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("ask.page")
        #if os(macOS)
            .frame(width: 520, height: 520)
        #endif
    }

    private func close() {
        run += 1
        model.activeSheet = nil
    }

    @ViewBuilder
    private var content: some View {
        #if os(macOS)
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                MarkImage("ask.notes", size: 20)
                    .foregroundStyle(tint.ink)
                Text(AskNotes.title)
                    .font(Txt.sectionTitle)
                    .foregroundStyle(tint.ink)
                    .lineLimit(1)
                Spacer(minLength: 12)
                Button("Done") { close() }
                    .keyboardShortcut(.cancelAction)
                    .quietSheetButton()
                    .controlSize(.large)
                    .fixedSize()
                    .accessibilityIdentifier("ask.done")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            Divider()
            page
        }
        #else
        NavigationStack {
            page
                .navigationTitle(AskNotes.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { close() }
                            .keyboardShortcut(.cancelAction)
                            .accessibilityIdentifier("ask.done")
                    }
                }
        }
        #endif
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.gap) {
                fieldLine
                Text(AskNotes.privacyLine)
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .accessibilityIdentifier("ask.privacy")
                if working {
                    HStack(spacing: Theme.gap) {
                        ProgressView()
                            .controlSize(.small)
                        Text(sources.count == 1 ? "Reading 1 note\u{2026}" : "Reading \(sources.count) notes\u{2026}")
                            .font(Txt.list)
                            .foregroundStyle(.soft)
                    }
                    .accessibilityIdentifier("ask.working")
                }
                if let answer {
                    Text(answer)
                        .font(Txt.value)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .accessibilityIdentifier("ask.answer")
                }
                if let notice {
                    Text(notice)
                        .font(Txt.list)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("ask.notice")
                }
                if !sources.isEmpty {
                    Text(AskNotes.sourcesHeading)
                        .font(Txt.label.weight(.semibold))
                        .foregroundStyle(tint.ink)
                        .padding(.top, Theme.tight)
                        .accessibilityIdentifier("ask.sources")
                    VStack(spacing: 2) {
                        ForEach(sources) { sourceRow($0) }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }

    private var fieldLine: some View {
        HStack(spacing: Theme.gap) {
            HStack(spacing: Theme.gap) {
                MarkImage("ask.notes", size: 20)
                    .foregroundStyle(tint.ink)
                TextField(AskNotes.fieldHint, text: $question)
                    .textFieldStyle(.plain)
                    .font(Txt.value)
                    .focused($focused)
                    .submitLabel(.go)
                    .onSubmit { ask() }
                    .accessibilityIdentifier("ask.field")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Theme.fieldFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Color.primary.opacity(0.33)))
            Button { ask() } label: {
                Text("Ask")
                    .lineLimit(1)
                    .fixedSize()
            }
            .buttonStyle(.filled(tint))
            .controlSize(.large)
            .disabled(!canAsk)
            .accessibilityIdentifier("ask.button")
        }
    }

    /// One note the answer was written from: its part's mark, its name and what it is. A press
    /// closes the page and opens the note.
    private func sourceRow(_ source: AskNotes.Source) -> some View {
        let note = model.note(at: source.path)
        return Button { open(source) } label: {
            HStack(spacing: Theme.gap) {
                if let note {
                    PartMark(note: note)
                } else {
                    PartMark(markName: "doc.text", color: Theme.fallbackTint)
                }
                Text(source.title)
                    .font(Txt.list)
                    .underline()
                    .foregroundStyle((note?.tint ?? Theme.fallbackTint).ink)
                    .lineLimit(1)
                Spacer(minLength: 6)
                if let note {
                    Text(AppModel.jumpKindWord(note))
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("ask.source.\(source.title)")
    }

    private func open(_ source: AskNotes.Source) {
        guard let note = model.note(at: source.path) else { return }
        close()
        model.askNoteOpened += 1
        // Two turns later, so a sheet is never changed in the update that opens a screen.
        model.afterUpdate { model.afterUpdate { model.show(note) } }
    }

    /// **Ask**, or Return in the field. The notes are found first and listed whatever happens
    /// next; the page always says in one line why there is no answer.
    private func ask() {
        let words = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !words.isEmpty, !working else { return }
        run += 1
        let mine = run
        asked = words
        answer = nil
        notice = nil
        sources = model.askSources(for: words)
        guard !sources.isEmpty else {
            notice = AskNotes.noNotesLine
            return
        }
        guard AskModel.isAvailable else {
            notice = AskNotes.noModelLine
            return
        }
        working = true
        let reading = sources
        Task { @MainActor in
            let written = await AskModel.answer(to: words, from: reading)
            guard mine == run else { return }
            working = false
            if let written { answer = written } else { notice = AskNotes.failedLine }
        }
    }
}
