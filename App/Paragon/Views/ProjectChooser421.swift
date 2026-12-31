import SwiftUI
import ParagonCore

/// Build 421: **the project chooser.** Another app (Mail Companion, WatchLater, File Mate, a
/// Shortcut) handed something to PARAGON and asked where it belongs:
/// `amspara://capture?text=…&pick=project`. One tap on a project adds it there; the message at
/// the foot of the window then says "Added to <project>".
///
/// What is handed over waits in `AppModel.projectPicks` (kept over a restart) until he picked
/// a project, the Inbox, or Cancel. The page cannot be swiped away: closing it is a decision.
struct ProjectChooserSheet: View {
    @EnvironmentObject private var model: AppModel
    @State private var typed = ""
    @State private var projects: [ShareProjects.Project] = []
    @FocusState private var searching: Bool

    private var tint: Color { ParaKind.project.tint }
    /// More projects than this are never drawn at once: the field finds the rest.
    private let shownAtMost = 40

    private var item: CaptureItem? { model.projectPicks.first }
    private var matches: [ShareProjects.Project] { ShareProjects.matching(typed, in: projects) }

    /// The words of the thing on its way, without its link.
    private var words: String {
        guard let item else { return "" }
        let line = Material.line(text: item.text, url: item.url).line
        let made = Note(relativePath: "x.md", kind: .project, body: "## \(Material.heading)\n\(line)\n")
        return Material.lines(in: made).first?.title ?? item.text
    }

    var body: some View {
        NavigationStack {
            list
                .navigationTitle("Add to a project")
                #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
                #endif
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { model.dropProjectPick(for: item?.id) }
                            .keyboardShortcut(.cancelAction)
                            .accessibilityIdentifier("pick.cancel")
                    }
                }
        }
        .tint(tint.ink)
        .interactiveDismissDisabled()
        .onAppear { projects = model.projectsToPick }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("pick.page")
        #if os(macOS)
        .frame(width: 440, height: 500)
        #endif
    }

    private var list: some View {
        // The thing these rows were drawn for: a tap carries it, not whatever is first when
        // the tap runs.
        let shown = item?.id
        return List {
            Section {
                Text(words)
                    .font(Txt.value)
                    .lineLimit(3)
                    .accessibilityIdentifier("pick.words")
                if model.projectPicks.count > 1 {
                    Text("\(model.projectPicks.count - 1) more after this one")
                        .font(Txt.label)
                        .foregroundStyle(Theme.soft)
                }
            } header: {
                Text("To add")
            }
            Section {
                if projects.count > 6 {
                    TextField("Find a project", text: $typed)
                        .textFieldStyle(.seen)
                        .focused($searching)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("pick.search")
                }
                ForEach(matches.prefix(shownAtMost)) { project in
                    row(project.title, id: "pick.project." + project.id, color: tint) { model.pickProject(project, for: shown) }
                }
                if matches.count > shownAtMost {
                    Text("\(matches.count - shownAtMost) more: type a few letters to find one.")
                        .font(Txt.label)
                        .foregroundStyle(Theme.soft)
                }
                if projects.isEmpty {
                    Text("No running project yet.")
                        .font(Txt.label)
                        .foregroundStyle(Theme.soft)
                } else if matches.isEmpty {
                    Text("No project with these words.")
                        .font(Txt.label)
                        .foregroundStyle(Theme.soft)
                }
            } header: {
                #if os(macOS)
                Text("Click a project to add it there")
                #else
                Text("Tap a project to add it there")
                #endif
            }
            Section {
                row("Inbox", id: "pick.inbox", color: ParaKind.inbox.tint) { model.pickInbox(for: shown) }
            } header: {
                Text("Or decide later")
            }
        }
        #if os(macOS)
        .listStyle(.inset)
        #endif
    }

    /// One row: the name, and a full-colour **Add** at the right so the tap says what it does.
    /// The whole row is the button.
    private func row(_ title: String, id: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .font(Txt.value)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Text("Add")
                    .font(Txt.label.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(color.deep, in: Capsule())
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }
}
