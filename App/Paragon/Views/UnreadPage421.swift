import SwiftUI
import ParagonCore

/// Build 421: Settings › Quick capture › Hand-overs not read › **Show**. The lines other apps
/// handed over that this build cannot read, each with **Remove**. Removing the last one closes
/// the page.
struct UnreadPage: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var rows: [Row] = []
    @State private var removing: Row?
    /// The question's second sentence, worked out when Remove is pressed.
    @State private var warning = ""
    @State private var failed = false

    /// A kept line and the waiting list it stands in.
    private struct Row: Identifiable {
        struct ID: Hashable { var url: URL; var line: UnreadLine.ID }
        var outbox: CaptureOutbox
        var line: UnreadLine
        var id: ID { ID(url: outbox.fileURL, line: line.id) }
    }

    var body: some View {
        NavigationStack {
            list
                .navigationTitle("Hand-overs not read")
                #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
                #endif
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                            .keyboardShortcut(.cancelAction)
                            .accessibilityIdentifier("unread.done")
                    }
                }
        }
        .onAppear {
            model.readUnreadHandOvers()
            read()
        }
        // PARAGON looked at the waiting list while the page is open.
        .onChange(of: model.unreadHandOvers) {
            read()
            if rows.isEmpty { dismiss() }
        }
        .confirmationDialog("Remove this hand-over?",
                            isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
                            titleVisibility: .visible, presenting: removing) { row in
            Button("Remove", role: .destructive) { remove(row) }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text(warning)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("unread.page")
        #if os(macOS)
        .frame(width: 440, height: 460)
        #endif
    }

    private var list: some View {
        List {
            Section {
                Text("Lines other apps handed to PARAGON that this version could not read. They are kept until you remove them or an update can read them.")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                if failed {
                    Text("It could not be removed. It is still kept; try again.")
                        .font(Txt.label)
                        .foregroundStyle(Color.red)
                }
            }
            Section {
                ForEach(rows) { row($0) }
            }
        }
        #if os(macOS)
        .listStyle(.inset)
        #endif
    }

    private func row(_ row: Row) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(origin(row.line))
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                Text(row.line.words.isEmpty ? "No words can be read" : row.line.words)
                    .font(Txt.value)
                    .lineLimit(3)
                if row.line.isDamaged {
                    Text("Damaged, cut off half-way")
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                }
            }
            Spacer(minLength: 8)
            Button("Remove") {
                warning = UnreadRemoval.message(files: row.outbox.waitingFiles(of: row.line))
                removing = row
            }
            .buttonStyle(.borderless)
            .font(Txt.label)
            .foregroundStyle(Color.red)
            .accessibilityIdentifier("unread.remove")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("unread.line")
    }

    /// `Seedboard · 28 Dec 2026`.
    private func origin(_ line: UnreadLine) -> String {
        [line.app ?? "From another app", line.dayWords()].compactMap { $0 }.joined(separator: " \u{00B7} ")
    }

    private func read() {
        rows = AppModel.outboxURLs.flatMap { url -> [Row] in
            let outbox = CaptureOutbox(fileURL: url)
            return outbox.unreadLines().map { Row(outbox: outbox, line: $0) }
        }
    }

    private func remove(_ row: Row) {
        do {
            try row.outbox.removeUnread(row.line)
            failed = false
        } catch {
            failed = true
        }
        read()
        model.readUnreadHandOvers()
        if rows.isEmpty { dismiss() }
    }
}
