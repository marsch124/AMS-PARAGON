import SwiftUI
import ParagonCore

/// Build 393 (his pick 1): **Jump to…** — one small field that goes to a screen or a note by
/// its name. A panel over the window on the Mac and the iPad (Go › Jump to…, ⌘J), a whole page
/// behind the search button of the iPhone's tab bar.
///
/// The rows are `JumpRule`'s (Core): the part's mark in its colour, the name, and a small grey
/// word for what it is. The last row is always **Search all notes for "…"**, which opens the
/// existing Search with those words in it. Up and Down move, Return goes, Escape closes.
struct JumpField: View {
    enum Style { case panel, page }

    @EnvironmentObject private var model: AppModel
    let style: Style
    /// The panel closes itself before it goes anywhere; the page has nothing to close.
    var close: () -> Void = {}
    /// Called just before a row's action runs (nil for the Search all row): the iPhone uses it to
    /// leave the search tab for the one that can show a note.
    var willOpen: (JumpRule.Target?) -> Void = { _ in }

    @State private var typed = ""
    @State private var chosen = 0
    @FocusState private var focused: Bool

    /// One row under the field.
    private enum Row: Identifiable {
        case target(JumpRule.Target)
        /// Build 405: "Ask your notes: <typed words>".
        case ask
        case searchAll

        var id: String {
            switch self {
            case .target(let target): return target.id
            case .ask: return "jump.ask"
            case .searchAll: return "jump.searchAll"
            }
        }
    }

    private var rows: [Row] {
        // Build 405: with words typed, the line before the last one asks the notes about them.
        let asks: [Row] = typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? [] : [.ask]
        return model.jumpTargets(typed: typed).map(Row.target) + asks + [.searchAll]
    }

    var body: some View {
        VStack(spacing: 0) {
            fieldLine
            if style == .page { pageHint }
            Divider()
            ScrollView {
                VStack(spacing: 2) {
                    ForEach(Array(rows.enumerated()), id: \.element.id) { position, row in
                        rowButton(row, position: position)
                    }
                }
                .padding(Theme.gap)
            }
        }
        #if os(macOS)
        .frame(width: 440, height: 360)
        #else
        .frame(maxWidth: style == .panel ? 440 : .infinity)
        .frame(minHeight: style == .panel ? 360 : 0)
        #endif
        .background(style == .page ? AnyShapeStyle(Color.clear) : AnyShapeStyle(.background))
        .onAppear {
            if style == .page { typed = "" }
            focused = true
        }
        .onChange(of: typed) { _, _ in chosen = 0 }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("jump.panel")
    }

    private var fieldLine: some View {
        HStack(spacing: 8) {
            MarkImage(SidebarSection.search.markName, size: Marks.bar)
                .foregroundStyle(.soft)
            TextField("Jump to a screen or a note", text: $typed)
                .textFieldStyle(.plain)
                .font(Txt.value)
                .focused($focused)
                .submitLabel(.go)
                .onSubmit { choose(at: chosen) }
                .onKeyPress(.downArrow) { move(1); return .handled }
                .onKeyPress(.upArrow) { move(-1); return .handled }
                #if os(iOS)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                #endif
                .accessibilityIdentifier("jump.field")
            if style == .panel {
                Button("Cancel") { close() }
                    .keyboardShortcut(.cancelAction)
                    .accessibilityIdentifier("jump.cancel")
            }
        }
        .padding(.horizontal, style == .page ? 10 : 12)
        .padding(.vertical, style == .page ? 8 : 10)
        // Build 394 (his 393 try-out: "I did not understand where to type"): on the iPhone page
        // the field is a filled, rounded box, like the system's search fields, with a line
        // under it that says what to type.
        .background {
            if style == .page {
                RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.fieldFill)
            }
        }
        .padding(.horizontal, style == .page ? 16 : 0)
        .padding(.top, style == .page ? 10 : 0)
    }

    /// Build 394: the one line under the iPhone field.
    private var pageHint: some View {
        Text("Type a name: a screen (Today), a note, or a part of Settings (sync). Or tap a row below.")
            .font(Txt.label)
            .foregroundStyle(.soft)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 4)
            .accessibilityIdentifier("jump.hint")
    }

    private func move(_ step: Int) {
        let last = rows.count - 1
        chosen = min(max(chosen + step, 0), last)
    }

    private func rowButton(_ row: Row, position: Int) -> some View {
        Button { choose(at: position) } label: {
            HStack(spacing: 8) {
                rowMark(row)
                Text(rowTitle(row))
                    .font(Txt.list)
                    .lineLimit(1)
                Spacer(minLength: 6)
                if let word = rowWord(row) {
                    Text(word)
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(position == chosen ? rowTint(row).opacity(0.16) : Color.clear,
                        in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier(of: row))
    }

    private func identifier(of row: Row) -> String {
        switch row {
        case .target(let target): return "jump.row.\(target.title)"
        case .ask: return "jump.ask"
        case .searchAll: return "jump.searchAll"
        }
    }

    private func rowTitle(_ row: Row) -> String {
        switch row {
        case .target(let target): return target.title
        case .ask: return AskNotes.jumpLine(typed)
        case .searchAll:
            let words = typed.trimmingCharacters(in: .whitespacesAndNewlines)
            return words.isEmpty ? "Search all notes" : "Search all notes for \u{201C}\(words)\u{201D}"
        }
    }

    private func rowWord(_ row: Row) -> String? {
        if case .target(let target) = row { return target.kindWord }
        return nil
    }

    private func section(of target: JumpRule.Target) -> SidebarSection? {
        SidebarSection.all.first { "screen:" + $0.key == target.id }
    }

    private func rowTint(_ row: Row) -> Color {
        switch row {
        case .searchAll: return SidebarSection.search.tint
        case .ask: return Theme.askTint
        case .target(let target):
            if target.isScreen { return section(of: target)?.tint ?? Theme.fallbackTint }
            return model.note(at: target.id)?.tint ?? Theme.fallbackTint
        }
    }

    @ViewBuilder
    private func rowMark(_ row: Row) -> some View {
        switch row {
        case .searchAll:
            PartMark(markName: SidebarSection.search.markName, color: SidebarSection.search.tint)
        case .ask:
            PartMark(markName: "ask.notes", color: Theme.askTint)
        case .target(let target):
            if target.isScreen {
                PartMark(markName: section(of: target)?.markName ?? "gear",
                         color: section(of: target)?.tint ?? Theme.fallbackTint)
            } else if let note = model.note(at: target.id) {
                PartMark(note: note)
            } else {
                PartMark(markName: "doc.text", color: Theme.fallbackTint)
            }
        }
    }

    /// Return, or a press on a row. The panel closes first and the move follows two turns later,
    /// so a sheet is never changed in the same update that opens a screen.
    private func choose(at position: Int) {
        let all = rows
        guard all.indices.contains(position) else { return }
        let words = typed
        switch all[position] {
        case .searchAll:
            willOpen(nil)
            close()
            model.afterUpdate { model.afterUpdate { model.jumpSearchAll(words) } }
        case .ask:
            // Build 405: the Ask your notes page opens with these words and asks at once.
            close()
            model.afterUpdate { model.afterUpdate { model.openAsk(words) } }
        case .target(let target):
            willOpen(target)
            close()
            model.afterUpdate { model.afterUpdate { model.jump(to: target) } }
        }
    }
}
