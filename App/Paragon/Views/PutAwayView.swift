import SwiftUI
import ParagonCore

/// Build 393 (his pick 24): **Where did it go?** There are five ways to put a thing away — tick
/// it Done, put it aside for Someday, Drop it, Archive a note, Delete a note — and each lands in
/// a different place. This page lists what was put away ON THIS DEVICE, newest first (at most
/// 20, `PutAwayRule` in Core), with the one line that says where it is now and a **Put back**
/// button that calls the app's own undo of that thing. A press on the row opens where it is.
struct PutAwayView: View {
    @EnvironmentObject private var model: AppModel

    private var tint: Color { SidebarSection.putAway.tint }

    var body: some View {
        let rows = model.putAwayRows
        Group {
            if rows.isEmpty {
                EmptyStateView(title: "Where did it go?", markName: SidebarSection.putAway.markName,
                               message: "Nothing put away on this device yet.", tint: tint, warns: true)
                    .accessibilityIdentifier("putaway.empty")
            } else {
                List {
                    Group {
                        Section {
                            ForEach(rows) { row in
                                PutAwayRow(row: row)
                            }
                        } footer: {
                            Text("What you put away on this device. Done, Someday and Dropped tasks stay in their note; notes wait in the Archive and in Deleted. Put back returns it to where it was and leaves this list; the message names the place, and Show opens it.")
                                .font(Txt.label)
                        }
                    }
                    .phoneCard(tint)
                }
            }
        }
        .navigationTitle("Where did it go?")
        .onAppear { model.refreshDeleted() }
    }
}

/// One thing put away: its mark, its title, one grey line, and the way back.
struct PutAwayRow: View {
    @EnvironmentObject private var model: AppModel
    let row: PutAwayRule.Row

    private var entry: PutAwayEntry? { model.putAwayLog.first { $0.id == row.id } }

    private var markName: String {
        switch row.kind {
        case .done: return SidebarSection.done.markName
        case .someday: return "pause.circle"  // build 394: the task menu's Someday mark
        case .dropped: return "xmark.circle"
        case .archived: return SidebarSection.kind(.archive).markName
        case .deleted: return SidebarSection.deleted.markName
        }
    }

    private var tint: Color {
        switch row.kind {
        case .done: return SidebarSection.done.tint
        case .someday: return SidebarSection.allActions.tint
        case .dropped: return SidebarSection.putAway.tint
        case .archived: return ParaKind.archive.tint
        case .deleted: return SidebarSection.deleted.tint
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Button {
                if let entry { model.openWhereItIs(entry) }
            } label: {
                HStack(spacing: 10) {
                    PartMark(markName: markName, color: tint)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(row.title)
                            .font(Txt.listTitle)
                            .lineLimit(1)
                        Text(row.line)
                            .font(Txt.label)
                            .foregroundStyle(.soft)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 6)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("putaway.row.\(row.title)")
            if row.canPutBack {
                Button("Put back") {
                    if let entry { model.putBackFromLog(entry) }
                }
                .buttonStyle(.borderless)
                .tint(tint.ink)
                .help("Undo it: the task opens again, is not someday any more, or the note comes back")
                .accessibilityIdentifier("putaway.back.\(row.title)")
            }
        }
        .padding(.vertical, 2)
    }
}
