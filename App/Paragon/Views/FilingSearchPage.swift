import SwiftUI
import ParagonCore

/// Build 332: **File it** with a search field. With many projects and areas a menu is a long
/// scroll, and a menu cannot hold a field to type in, so a long list opens this small page
/// instead: the field on top (always shown, cursor in it at once), the same three groups
/// under it as `FilingPlaces` draws — Suggested, Recent, All projects and areas — filtered
/// by what he types with `FilingOrder.matching`, the one rule the Core tests cover.
///
/// Pressing Return files to the first place shown, once something is typed; with an empty
/// field it files nothing. A tap on a row is the action, so there is
/// no Save button; Cancel (Escape on the Mac) closes it and files nothing.
struct FilingSearchPage: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    /// The lines to file: one, or the ticked ones (build 433).
    let refs: [TaskRef]
    let places: [FilingOrder.Place]
    /// "File it" from the Inbox, "Move to" from a task's menu (build 433).
    var title = "File it"
    var allTitle = "All projects and areas"
    /// What a tap does; nil moves the one line.
    var fileAll: ((FilingOrder.Place) -> Void)?
    var focusAtOnce = true

    init(ref: TaskRef, places: [Note]) {
        self.init(refs: [ref], places: places.map { FilingOrder.Place(path: $0.relativePath, title: $0.displayTitle) })
    }

    init(refs: [TaskRef], places: [FilingOrder.Place], title: String = "File it",
         allTitle: String = "All projects and areas", fileAll: ((FilingOrder.Place) -> Void)? = nil) {
        self.refs = refs
        self.places = places
        self.title = title
        self.allTitle = allTitle
        self.fileAll = fileAll
    }

    @State private var query = ""
    /// The filing, done once the page is gone: a line that could not be moved is said in an alert
    /// of the window, which cannot come up behind a sheet.
    @State private var waiting: (() -> Void)?
    @FocusState private var focused: Bool

    private var tint: Color { SidebarSection.inbox.tint }
    /// Suggested goes by the words of one line, so several lines have Recent only, as in their menu.
    private var wholeOffer: FilingOrder.Offer {
        guard let first = refs.first else { return FilingOrder.Offer() }
        let offer = model.filingOffer(for: first, among: places)
        return refs.count == 1 ? offer : FilingOrder.Offer(recent: offer.recent)
    }
    private var offer: FilingOrder.Offer { wholeOffer.matching(query) }
    private var whole: [FilingOrder.Place] { FilingOrder.matching(places, query) }
    /// Whether the groups have headings: not when there is nothing to group (the menu's rule).
    private var grouped: Bool {
        !wholeOffer.isEmpty
    }
    private var firstPlace: FilingOrder.Place? {
        offer.suggested.first ?? offer.recent.first ?? whole.first
    }
    private var taskTitle: String {
        guard refs.count == 1, let ref = refs.first else { return "\(refs.count) lines" }
        return Note.removingTag(Note.nextActionTag, from: ref.task.title)
    }

    var body: some View {
        content
            .tint(tint)
            .onAppear { if focusAtOnce { focused = true } }
            .onDisappear { if let act = waiting { waiting = nil; DispatchQueue.main.async(execute: act) } }
        #if os(macOS)
            .frame(minWidth: 420, minHeight: 460)
        #endif
    }

    @ViewBuilder
    private var content: some View {
        #if os(macOS)
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Text(title)
                    .font(Txt.sectionTitle)
                    .foregroundStyle(tint.ink)
                    .lineLimit(1)
                Spacer(minLength: 12)
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .quietSheetButton()
                    .controlSize(.large)
                    .accessibilityIdentifier("file.search.cancel")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            Divider()
            page
        }
        #else
        NavigationStack {
            page
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                            .accessibilityIdentifier("file.search.cancel")
                    }
                }
        }
        #endif
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(taskTitle)
                .font(Txt.listSecond)
                .foregroundStyle(.soft)
                .lineLimit(1)
                .truncationMode(.tail)
                .padding(.horizontal, 16)
                .accessibilityIdentifier("file.search.task")
            field
            list
        }
        .padding(.top, 10)
    }

    private var field: some View {
        HStack(spacing: 8) {
            MarkImage("magnifyingglass")
                .foregroundStyle(.soft)
            TextField("Search projects and areas", text: $query)
                .textFieldStyle(.plain)
                .focused($focused)
                .submitLabel(.done)
                .onSubmit {
                    if let first = FilingOrder.placeForReturn(firstPlace, query: query) { file(first) }
                }
                .accessibilityIdentifier("file.search.field")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.primary.opacity(0.34), lineWidth: 1))
        .padding(.horizontal, 16)
    }

    private var list: some View {
        List {
            if offer.suggested.isEmpty && offer.recent.isEmpty && whole.isEmpty {
                Text("No project or area with these words.")
                    .font(Txt.list)
                    .foregroundStyle(.soft)
                    .accessibilityIdentifier("file.search.none")
            }
            if !offer.suggested.isEmpty {
                Section("Suggested") {
                    ForEach(offer.suggested, id: \.path) { row($0, "file.search.suggested.") }
                }
            }
            if !offer.recent.isEmpty {
                Section("Recent") {
                    ForEach(offer.recent, id: \.path) { row($0, "file.search.recent.") }
                }
            }
            if !whole.isEmpty {
                if grouped {
                    Section(allTitle) {
                        ForEach(whole, id: \.path) { row($0, "file.search.row.") }
                    }
                } else {
                    ForEach(whole, id: \.path) { row($0, "file.search.row.") }
                }
            }
        }
        .listStyle(.plain)
        .environment(\.defaultMinListRowHeight, 0)
        #if os(iOS)
        .scrollDismissesKeyboard(.interactively)
        #endif
    }

    private func row(_ place: FilingOrder.Place, _ idPrefix: String) -> some View {
        Button { file(place) } label: {
            Text(place.title)
                .font(Txt.list)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Rows as tall as their words: the list's own 11 points above and below are too many.
        .listRowInsets(EdgeInsets(top: 7, leading: 16, bottom: 7, trailing: 16))
        .accessibilityIdentifier(idPrefix + place.title)
    }

    private func file(_ place: FilingOrder.Place) {
        // A second tap while the page closes changes nothing.
        guard waiting == nil else { return }
        if let fileAll {
            waiting = { fileAll(place) }
        } else if let ref = refs.first {
            waiting = { [model] in model.moveTask(ref, to: place.path) }
        }
        dismiss()
    }
}
