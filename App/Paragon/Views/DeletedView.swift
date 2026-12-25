import SwiftUI
import ParagonCore

/// The Deleted section: notes you removed, newest first, with a way back.
/// They sit in a hidden folder inside the vault, so this works the same on the Mac
/// and on the phone, and nothing here is synced to Reminders.
struct DeletedView: View {
    @EnvironmentObject private var model: AppModel
    /// What the question is about, fixed when it is asked: a note that arrives while it is
    /// open is not removed with the others.
    @State private var emptying: [DeletedNote] = []
    @State private var removing: DeletedNote?

    @Environment(\.phoneListQuery) private var phoneQuery
    private var listed: [DeletedNote] { model.deletedNotes.filter { $0.title.matchesListSearch(phoneQuery) } }

    var body: some View {
        Group {
            if listed.isEmpty, !model.deletedNotes.isEmpty {
                CalmEmptyView(text: "Nothing found", tint: SidebarSection.deleted.tint,
                              icon: AnyView(MarkImage("magnifyingglass")))
            } else if listed.isEmpty {
                EmptyStateView(title: "Nothing deleted",
                               markName: "trash",
                               message: "Notes you delete wait here for \(AppModel.deletedKeptForDays) days, so a mistake is never final. Tasks are not kept here — only whole notes.",
                               hint: "A note you delete is kept here for \(AppModel.deletedKeptForDays) days")
            } else {
                List {
                    Group {
                    Section {
                        ForEach(listed) { deleted in
                            DeletedRow(deleted: deleted) { removing = deleted }
                        }
                    } footer: {
                        Text("Kept for \(AppModel.deletedKeptForDays) days, then cleared out.")
                            .font(Txt.label)
                    }
                    }
                    // Review round 4: on the iPhone each row is a card in the part's colour.
                    .phoneCard(SidebarSection.deleted.tint)
                }
            }
        }
        .navigationTitle("Deleted")
        .toolbar {
            if !listed.isEmpty {
                ToolbarItem {
                    Button("Empty") { emptying = listed }
                        .help("Remove everything listed here for good")
                        .accessibilityIdentifier("deleted.empty")
                }
            }
        }
        .questionCard(isPresented: Binding(get: { !emptying.isEmpty }, set: { if !$0 { emptying = [] } }),
                      title: emptyTitle, message: emptyMessage, mainTitle: "Remove for good", destructive: true,
                      cardID: "deleted.emptyCard", mainID: "deleted.emptyConfirm", secondID: "deleted.emptyCancel") {
            model.removeForGood(emptying)
        }
        .questionCard(isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
                      title: "Remove \u{201C}\(removing?.title ?? "")\u{201D} for good?",
                      message: "This cannot be undone.", mainTitle: "Remove for good", destructive: true,
                      cardID: "deleted.removeCard", mainID: "deleted.removeConfirm", secondID: "deleted.removeCancel") {
            if let removing { model.removeForGood([removing]) }
        }
        .onAppear { model.refreshDeleted() }
    }

    private var emptyTitle: String {
        emptying.count == 1 ? "Remove \u{201C}\(emptying[0].title)\u{201D} for good?"
                            : "Remove these \(emptying.count) notes for good?"
    }

    /// With a search on, only what is listed goes, and the card says what stays.
    private var emptyMessage: String {
        let others = model.deletedNotes.count - emptying.count
        guard others > 0 else { return "This cannot be undone." }
        return "This cannot be undone. The \(others) not listed here \(others == 1 ? "stays" : "stay") in Deleted."
    }
}

struct DeletedRow: View {
    @EnvironmentObject private var model: AppModel
    let deleted: DeletedNote
    /// Asks first; the list has the question.
    let remove: () -> Void

    private var when: String {
        guard deleted.deletedAt != .distantPast else { return "Deleted" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        formatter.locale = Locale(identifier: "en")   // the app is English on every device
        return "Deleted \(formatter.localizedString(for: deleted.deletedAt, relativeTo: Date()))"
    }

    var body: some View {
        HStack(spacing: 10) {
            // Build 310: Deleted mixes every part, so the row shows the part's icon, not a dot.
            PartMark(markName: SidebarSection.kind(deleted.kind).markName, color: deleted.kind.tint)
            VStack(alignment: .leading, spacing: 3) {
                Text(deleted.title)
                    .font(Txt.listTitle)
                    .lineLimit(1)
                Text("\(deleted.kind.displayName) · \(when)")
                    .font(Txt.label)
                    .foregroundStyle(.soft)
            }
            Spacer(minLength: 6)
            Button("Put back") { model.putBack(deleted) }
                // Two buttons in one list row: `.borderless`, or one press presses both.
                .buttonStyle(.borderless)
                .help("Return it to \(deleted.originalPath.isEmpty ? "its folder" : deleted.originalPath)")
            Button(action: remove) {
                MarkImage("trash")
            }
            .buttonStyle(.borderless)
            .help("Remove this one for good")
            .accessibilityLabel("Remove this one for good")
            .accessibilityIdentifier("deleted.remove")
        }
        .padding(.vertical, 2)
        .contextMenu {
            Button("Put back") { model.putBack(deleted) }
            Button("Remove for good", role: .destructive, action: remove)
        }
    }
}
