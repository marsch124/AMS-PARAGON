import SwiftUI
import ParagonCore

/// Every tag in the vault, and what carries it.
///
/// Until build 143 a tag could only be reached through the **Tag** chip in Search, which
/// listed the names and nothing else — no counts, no way to see what a tag was actually on.
/// His own description of what a tag is decided the shape of this screen: "ett system för att
/// filtrera eller gruppera".
///
/// One screen, not a two-column one. A tag opens in place, so the Mac and the phone show the
/// same thing and there is no second route to keep working.
/// The tag screen's own "Find a tag" field, everywhere except the iPhone, where
/// `PhoneSectionScreen` adds the one field every list there has (build 324).
private struct OwnTagSearch: ViewModifier {
    @Binding var filter: String
    @Environment(\.phoneLook) private var phoneLook

    func body(content: Content) -> some View {
        if phoneLook { content } else { content.searchable(text: $filter, prompt: "Find a tag") }
    }
}

struct TagsView: View {
    @EnvironmentObject private var model: AppModel
    @State private var filter = ""
    /// Build 324: on the phone the screen's own field is the one `PhoneSectionScreen` adds.
    @Environment(\.phoneListQuery) private var phoneQuery
    @Environment(\.phoneLook) private var phoneLook
    private var phoneListSearch: Bool { phoneLook }
    /// Tags folded shut, by their lower-case name. Everything starts folded: the list is the
    /// point, and forty open tags is not a list.
    @State private var opened: Set<String> = []
    @State private var newTag = ""
    @State private var renaming: String?
    @State private var renameDraft = ""
    @State private var deleting: String?
    /// Round 350: the People page lives inside this screen, behind a switch along its top.
    @State private var showPeople = false

    private var uses: [TagUse] {
        let all = model.tagUses()
        if phoneListSearch { return all.filter { $0.tag.matchesListSearch(phoneQuery) } }
        let needle = NoteIndex.normalized(filter)
        guard !needle.isEmpty else { return all }
        return all.filter { $0.tag.lowercased().contains(needle) }
    }

    var body: some View {
        if showPeople {
            PeopleView(showPeople: $showPeople)
        } else {
            tagsBody
        }
    }

    private var tagsBody: some View {
        Group {
            if model.allTagNames.isEmpty {
                EmptyStateView(title: "No tags yet",
                               markName: SidebarSection.tags.markName,
                               message: "Write #travel, #waiting or any other word with a # in front of it, in a note or in a task. Or make one here and put it on a note later.",
                               tint: SidebarSection.tags.tint,
                               hint: "Write a word with # in front, like #travel, in a note or a task")
            } else {
                // A plain List, and every row a Button. Nothing is tagged for selection: one
                // note can carry two tags and would then appear twice, and two rows with the
                // same selection tag is what left the Inbox unclickable in builds 71 to 74.
                List {
                    Group {
                    ForEach(uses) { use in
                        Section {
                            if opened.contains(use.tag.lowercased()) {
                                contents(of: use.tag)
                            }
                        } header: {
                            header(for: use)
                        }
                    }
                    }
                    // Review round 4: on the iPhone each row is a card in the part's colour.
                    .phoneCard(SidebarSection.tags.tint)
                }
                .modifier(OwnTagSearch(filter: $filter))
                .overlay {
                    if phoneListSearch, uses.isEmpty {
                        CalmEmptyView(text: "Nothing found", tint: SidebarSection.tags.tint,
                                      icon: AnyView(MarkImage("magnifyingglass")))
                    }
                }
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { makeBar }
        .navigationTitle("Tags")
        // The same pair Templates has used since build 93: an alert whose only content is a
        // TextField (a macOS alert silently drops anything else), and a confirmation dialog
        // for the destructive one.
        .alert("Rename #\(renaming ?? "")",
               isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField("New name", text: $renameDraft)
            Button("Cancel", role: .cancel) { renaming = nil }
            Button("Rename") {
                if let renaming { model.changeTag(renaming, to: renameDraft) }
                renaming = nil
            }
        } message: {
            Text("Every note and every task that carries it is changed.")
        }
        .questionCard(isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                      title: "Remove #\(deleting ?? "") everywhere?",
                      message: "The tag is taken out of every note and every task. The notes and the tasks themselves are kept.",
                      mainTitle: "Remove", destructive: true,
                      cardID: "tag.deleteCard", mainID: "tag.deleteConfirm", secondID: "tag.deleteCancel") {
            if let deleting { model.changeTag(deleting, to: nil) }
        }
    }

    /// Making a tag before anything carries it. A tag with nothing on it has nowhere to live
    /// in a markdown vault, so the app remembers it in the vault's own state folder until a
    /// note or a task picks it up.
    private var makeBar: some View {
        VStack(spacing: 8) {
            TagsPeopleSwitch(showPeople: $showPeople)
            HStack(spacing: 8) {
                TextField("New tag", text: $newTag)
                    .textFieldStyle(.seen)
                    .onSubmit(make)
                Button("Add", action: make)
                    .disabled(AppModel.cleanTag(newTag) == nil)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private func make() {
        model.makeTag(newTag)
        newTag = ""
    }

    private func header(for use: TagUse) -> some View {
        let isOpen = opened.contains(use.tag.lowercased())
        return Button {
            withAnimation(Motion.fold) { toggle(use.tag) }
        } label: {
            HStack(spacing: 8) {
                MarkImage(isOpen ? "chevron.down" : "chevron.right", text: .footnote)
                    .foregroundStyle(.soft)
                    .frame(width: 12)
                Text("#\(use.tag)")
                    .font(Txt.listTitle)
                    .foregroundStyle(SidebarSection.tags.tint.ink)
                Spacer(minLength: 6)
                Text(summary(of: use))
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .lineLimit(1)
                    .fixedSize()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .textCase(nil)
        .contextMenu {
            Button("Rename\u{2026}") {
                renameDraft = use.tag
                renaming = use.tag
            }
            Button("Remove\u{2026}", role: .destructive) { deleting = use.tag }
            Divider()
            Button("Search for #\(use.tag)") {
                model.queryText = "#\(use.tag)"
                model.show(section: .search, notePath: nil)
            }
        }
    }

    /// Built outside the ViewBuilder, where a `var` is allowed.
    private func summary(of use: TagUse) -> String {
        guard !use.isUnused else { return "not used yet" }
        var parts: [String] = []
        if use.noteCount > 0 { parts.append("\(use.noteCount) \(use.noteCount == 1 ? "note" : "notes")") }
        if use.openTaskCount > 0 { parts.append("\(use.openTaskCount) open") }
        if use.finishedTaskCount > 0 { parts.append("\(use.finishedTaskCount) done") }
        return parts.joined(separator: " \u{00b7} ")
    }

    @ViewBuilder
    private func contents(of tag: String) -> some View {
        let notes = model.index.notesTagged(tag)
        let tasks = model.index.tasksTagged(tag)
        if notes.isEmpty && tasks.isEmpty {
            Text("Nothing carries this tag any more")
                .font(Txt.label)
                .foregroundStyle(.soft)
        }
        ForEach(notes) { note in
            Button {
                // Stay in Tags: on the Mac the note opens in the third column with this list
                // still beside it, on the phone the back arrow comes straight back here.
                model.show(section: .tags, notePath: note.relativePath)
            } label: {
                HStack(spacing: 8) {
                    KindBadge(kind: note.declaredKind, size: 18)
                    Text(note.displayTitle)
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        ForEach(tasks) { ref in
            TaskRow(ref: ref, showNote: true) { model.toggle(ref) }
        }
    }

    private func toggle(_ tag: String) {
        let key = tag.lowercased()
        if opened.contains(key) {
            opened.remove(key)
        } else {
            opened.insert(key)
        }
    }
}

/// The blocks of tasks kept in Templates/Snippets.md.
///
/// They had no row of their own before build 143: they were one line inside the Templates
/// list, and he asked twice where snippets are edited. The list says what is in the file; the
/// file itself is edited beside it on the Mac, and one tap away on the phone.
struct SnippetsView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        Group {
            if model.snippets.isEmpty {
                EmptyStateView(title: "No snippets yet",
                               markName: SidebarSection.snippets.markName,
                               message: "A snippet is a block of tasks you use again and again \u{2014} packing for a trip, closing a project. They live in one file, Templates \u{203a} Snippets, with a name above each block.",
                               tint: SidebarSection.snippets.tint,
                               hint: "Write one in Templates \u{203A} Snippets, with a name above each block")
            } else {
                List {
                    Group {
                    Section {
                        ForEach(model.snippets) { snippet in
                            VStack(alignment: .leading, spacing: 3) {
                                Text(snippet.name)
                                    .font(Txt.listTitle)
                                Text(firstLines(of: snippet))
                                    .font(Txt.label)
                                    .foregroundStyle(.soft)
                                    // Round 9 (build 316): three lines before it is cut (two before).
                                    .lineLimit(3)
                            }
                            .padding(.vertical, 2)
                        }
                    } footer: {
                        Text("Add one from the Snippet button beside Add a task in any note. To change them, edit the Snippets file. Each block has its name on the line above it.")
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    #if os(iOS)
                    Section {
                        NavigationLink("Edit the Snippets file", value: PhoneRoute.template(Snippets.fileName))
                    }
                    #endif
                    }
                    // Review round 4: on the iPhone each row is a card in the part's colour.
                    .phoneCard(SidebarSection.snippets.tint)
                }
            }
        }
        .navigationTitle("Snippets")
    }

    /// What the block contains, as one line of prose. Built outside the ViewBuilder.
    private func firstLines(of snippet: Snippet) -> String {
        let written = snippet.lines
            .map { Snippets.plainLook($0) }
            .filter { !$0.isEmpty }
        return written.isEmpty ? "Empty" : written.joined(separator: " \u{00b7} ")
    }
}

/// The note's tags, in the note's own header — and the one control in the app that writes
/// them.
///
/// Build 143 gave tags a screen of their own and left the same gap this project has now paid
/// for four times: the screen asked a question nothing could answer. A tag could only be put
/// on a note by typing the `tags:` line by hand. That still works; this writes the same line.
struct NoteTagsChip: View {
    @ObservedObject var model: AppModel
    let note: Note
    @State private var showing = false

    /// Read back from the model rather than kept: a toggle saves and reloads, and the copy
    /// handed to this view a moment ago is then one behind.
    private var live: Note { model.note(at: note.relativePath) ?? note }

    private var title: String {
        live.tags.isEmpty ? "Tags…" : live.tags.map { "#\($0)" }.joined(separator: " ")
    }

    /// The note's tags as something that can be written to. `setTags` cleans and de-duplicates,
    /// so the list that comes back may differ from the one handed in — which is the point.
    private var chosen: Binding<[String]> {
        Binding(get: { live.tags }, set: { model.setTags($0, on: live) })
    }

    var body: some View {
        Button {
            showing = true
        } label: {
            MarkLabel(title, "number")
                .contentShape(Rectangle())
                .helpWhenClosed("Add or remove this note's tags", open: showing)
        }
        .buttonStyle(.bordered)
        .foregroundStyle(live.tags.isEmpty ? Theme.soft : SidebarSection.tags.tint.ink)
        .accessibilityIdentifier("note.tags")
        .popover(isPresented: $showing) {
            TagChoices(model: model, title: "Tags on this note", chosen: chosen)
        }
    }
}

/// Every tag the vault knows, with a tick on the ones chosen, and a field to make a new one.
///
/// **One view, used by the note header and by the New note sheet (build 187).** His ask:
/// *"It's not always too easy to know what tags I have defined, and I don't want two tags the
/// same meaning, but slightly different names."* Seeing the whole list at the moment of
/// choosing is the answer to that, so the list has to be the same list in both places — two
/// of them is how the Map, the review and the goal dashboard came to give three answers to
/// "what serves what" before build 162.
///
/// **The counts are read once, in `onAppear`.** `tagUses()` walks every note and every task;
/// reading it from `body` would do that walk again on every keystroke in the new-tag field.
struct TagChoices: View {
    @ObservedObject var model: AppModel
    let title: String
    /// The sentence under the list. It differs by where the tags end up: a note keeps them on
    /// its `tags:` line, a capture keeps them in the words as `#tag`.
    var hint = "A tag can also be written straight into the note's tags: line, or as #tag on a task."
    @Binding var chosen: [String]
    @Environment(\.dismiss) private var dismiss
    @State private var totals: [String: Int] = [:]
    /// Every tag in the notes, read once like the counts (build 433).
    @State private var all: [String] = []

    /// Build 433: the shared list with a search field on top. What he types narrows the tags, so
    /// one that is there already is seen before a second one like it is made; **Add** under the
    /// field makes a new one.
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(Txt.label.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.top, 12)
            SearchPickList(items: items, chosen: Set(chosen.map { $0.lowercased() }), several: true,
                           tint: SidebarSection.tags.tint.ink, words: Self.words, key: "tags.pick",
                           add: addNew, pick: toggle, close: { dismiss() })
            Text("The number says how often a tag is used. " + hint)
                .font(Txt.label)
                .foregroundStyle(.soft)
                .lineLimit(nil)   // the row of buttons it opens from allows one line only
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
        }
        #if os(macOS)
        .frame(width: 340)
        #endif
        .presentationCompactAdaptation(.sheet)
        .onAppear {
            var counts: [String: Int] = [:]
            for use in model.tagUses() { counts[use.tag.lowercased()] = use.total }
            totals = counts
            all = model.allTagNames
        }
    }

    private static let words: PickWords = {
        var words = PickWords.english
        words.search = "Search or make a tag"
        words.empty = "No tags anywhere yet. Write the first one above."
        return words
    }()

    private var items: [PickItem<String>] {
        SearchLists.tags(offered, detail: countText)
    }

    /// How much of the vault carries it, so a tag that means the same as another one but is
    /// spelled differently stands out as the one with almost nothing on it. A number only: the
    /// search reads this line too, and words in it would match what he types.
    private func countText(for tag: String) -> String { "\(totals[tag.lowercased()] ?? 0)" }

    /// The chosen tags first, in their own order, then every other tag in the vault. Built
    /// outside the ViewBuilder, where a `var` is not allowed (build 58).
    private var offered: [String] {
        var seen = Set<String>()
        var result: [String] = []
        for tag in chosen where seen.insert(tag.lowercased()).inserted {
            result.append(tag)
        }
        for tag in all where seen.insert(tag.lowercased()).inserted {
            result.append(tag)
        }
        return result
    }

    private func isOn(_ tag: String) -> Bool {
        chosen.contains { $0.lowercased() == tag.lowercased() }
    }

    /// `tag` is the id of a row (small letters) or a new tag; what is written is its own spelling.
    private func toggle(_ tag: String) {
        chosen = SearchLists.toggledTag(tag, chosen: chosen, offered: offered)
    }

    private func addNew(_ typed: String) {
        guard let clean = TagName.clean(typed), !isOn(clean) else { return }
        // "#travel" typed where "Travel" exists is that tag, in its own spelling.
        toggle(clean)
    }
}
