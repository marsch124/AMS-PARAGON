import SwiftUI
import ParagonCore

/// The row **Search…** on top of a long menu: a glass and the word, the same in every menu.
struct MenuSearchRow: View {
    let id: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { MarkLabel("Search\u{2026}", "magnifyingglass") }
            .accessibilityIdentifier(id)
        Divider()
    }
}

/// Shows the list a menu's **Search…** asked for: one more sheet of the main window, like the one
/// for `filingSearch`; they are never up together. No view of its own: the split view must stay the
/// window's first subview (`MainWindowMarker`).
struct ListSearchHost: ViewModifier {
    @EnvironmentObject private var model: AppModel

    func body(content: Content) -> some View {
        content.sheet(item: $model.listSearch) { ask in
            ListSearchPage(ask: ask).environmentObject(model)
        }
    }
}

/// **In area**, **Part of** or **Serves** with a search field. A tap on a name is the action, as
/// in the menu, so there is no Save; Cancel (Escape on the Mac) changes nothing.
struct ListSearchPage: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    let ask: NoteListSearch

    /// The choice, written once the page is gone: what goes wrong is said in an alert of the
    /// window, which cannot come up behind a sheet.
    @State private var waiting: (() -> Void)?

    /// Read back from the model: the copy handed in may be one behind (build 144).
    private var live: Note { model.note(at: ask.note.relativePath) ?? ask.note }

    private var tint: Color {
        switch ask {
        case .area, .parent: return ParaKind.area.tint
        case .goal: return ChainTint.datedGoal
        }
    }

    private var items: [PickItem<String>] {
        switch ask {
        case .area: return SearchLists.areas(ProjectAreaOptions.areas(in: model.index), index: model.index)
        case .parent: return SearchLists.parents(AreaParentOptions.candidates(for: live, in: model.index), index: model.index)
        case .goal: return SearchLists.goals(model.index.goalChoices(for: live))
        }
    }

    /// The path of the note that is set now; "none" only when the line is really empty, never
    /// when it names something that is not here (build 100).
    private var chosen: Set<String> {
        switch ask {
        case .area:
            if let now = model.index.area(of: live) { return [now.relativePath] }
            return live.area == nil ? [SearchLists.none] : []
        case .parent:
            if let now = model.index.parentArea(of: live) { return [now.relativePath] }
            return live.parent == nil ? [SearchLists.none] : []
        case .goal:
            if let now = live.goal.flatMap({ model.index.goal(matching: $0) }) { return [now.relativePath] }
            return live.goal == nil ? [SearchLists.none] : []
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(ask.title)
                        .font(Txt.sectionTitle)
                        .foregroundStyle(tint.ink)
                    Text(live.displayTitle)
                        .font(Txt.listSecond)
                        .foregroundStyle(.soft)
                        .lineLimit(1)
                }
                Spacer(minLength: 12)
                #if os(macOS)
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .quietSheetButton()
                    .accessibilityIdentifier(ask.key + "-cancel")
                #endif
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)
            SearchPickList(items: items, chosen: chosen, tint: tint.ink, key: ask.key, pick: pick, close: { dismiss() })
        }
        #if os(macOS)
        .frame(width: 340)
        #endif
        .onDisappear { if let act = waiting { waiting = nil; DispatchQueue.main.async(execute: act) } }
    }

    /// The choice already ticked writes nothing: a save moves the file's date (build 254).
    private func pick(_ path: String) {
        let note = live
        let picked = path == SearchLists.none ? nil : model.note(at: path)
        if !chosen.contains(path), picked != nil || path == SearchLists.none {
            waiting = { [model, ask] in
                switch ask {
                case .area: model.setArea(note, to: picked)
                case .parent: model.setParent(note, to: picked)
                case .goal: model.setGoal(note, to: picked)
                }
            }
        }
        dismiss()
    }
}

/// The calendars an event can go to. Apple's own picker with the calendars' colours while they are
/// few; from `AppModel.longList` on, the list with a search field (the account says which is which).
struct CalendarPick: View {
    let title: String
    let calendars: [CalendarInfo]
    /// The words for "none chosen here"; nil where a calendar is always named.
    var noneLabel: String?
    var showsTitle = true
    let key: String
    @Binding var calendarID: String?
    @State private var open = false

    var body: some View {
        if calendars.count > AppModel.longList {
            SearchPickButton(title: showsTitle ? title : nil, items: items, chosen: [calendarID ?? ""],
                             tint: SidebarSection.calendar.tint.ink, key: key, isOpen: $open) { calendarID = $0.isEmpty ? nil : $0 }
                .reportsOpenList(open)
        } else {
            Picker(title, selection: $calendarID) {
                if let noneLabel { Text(noneLabel).tag(String?.none) }
                ForEach(calendars) { calendar in
                    Group {
                        if showsTitle {
                            Text(calendar.title)
                        } else {
                            Label {
                                Text(calendar.title)
                            } icon: {
                                MarkImage("circle.fill").foregroundStyle(calendar.color)
                            }
                        }
                    }
                    .tag(Optional(calendar.id))
                }
            }
        }
    }

    private var items: [PickItem<String>] {
        (noneLabel.map { [PickItem(id: "", name: $0, pinned: true)] } ?? [])
            + calendars.map { PickItem(id: $0.id, name: $0.title, detail: $0.sourceTitle) }
    }
}

/// **Choose tags…** in the filters of Search and All actions, in place of a wall of boxes: tick
/// any number, with a search field. The ticked ones stay as boxes beside it, to untick.
struct TagFilterButton: View {
    let tags: [String]
    let ticked: [String]
    let key: String
    let toggle: (String) -> Void

    var body: some View {
        SearchPickButton(items: tags.map { PickItem(id: $0, name: $0, symbol: "number") },
                         chosen: Set(tags.filter { tag in ticked.contains { $0.lowercased() == tag.lowercased() } }),
                         several: true, label: "Choose tags\u{2026}", tint: SidebarSection.tags.tint.ink,
                         key: key, pick: toggle)
            .font(Txt.label)
            .fixedSize()
    }
}

/// Whether a list is open over this page. Every button that opens one reports its own state and
/// the page hears them together, so two lists never share a flag and a closed one cannot leave it on.
struct OpenListKey: PreferenceKey {
    static let defaultValue = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) { value = value || nextValue() }
}

extension View {
    /// On the button: its list is open.
    func reportsOpenList(_ open: Bool) -> some View { preference(key: OpenListKey.self, value: open) }
    /// On the page: Escape and Return wait while any of its lists is open.
    func hearsOpenLists(_ open: Binding<Bool>) -> some View {
        onPreferenceChange(OpenListKey.self) { now in open.wrappedValue = now }
    }
}
