import SwiftUI
import ParagonCore

/// The built-in manual: "How it works" and the version history, both markdown files in the
/// app bundle (`Docs/`). Rendered with a small renderer that knows headings, bullets,
/// paragraphs and fenced code, which is all the documents use.
struct HelpView: View {
    enum Page: String, CaseIterable, Identifiable, Codable, Hashable {
        case howItWorks = "How it works"
        /// The app's own words, one or two sentences each (build 228). His idea: *"It's getting
        /// rather complicated, right?"* It lives in Help, not Settings, because Settings is for
        /// choices and this is something you read — Settings only carries a row that opens it.
        case words = "Words"
        case versionHistory = "Version history"
        /// Build 330: the full specification, which **How it works** was until then (72,525
        /// words). **How it works** is now the short guide, `Docs/Guide.md`; this page shows
        /// the long text unchanged, for the day he wants the exact rule.
        case everyDetail = "Every detail"

        var id: String { rawValue }

        /// The word on the switch. The list of versions is called "What's new" everywhere
        /// (round 8, build 315); the raw value stays, because an open Help window is remembered by it.
        var title: String { self == .versionHistory ? "What\u{2019}s new" : rawValue }

        var fileName: String {
            switch self {
            case .howItWorks: return "Guide"
            case .everyDetail: return "HowItWorks"
            case .versionHistory: return "VersionHistory"
            case .words: return "Words"
            }
        }
    }

    @State var page: Page = .howItWorks

    var body: some View {
        VStack(spacing: 0) {
            Picker("Page", selection: $page) {
                ForEach(Page.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(10)
            Divider()
            HelpDocument(fileName: page.fileName, title: page == .versionHistory ? page.title : nil)
                .id(page)
                .transition(.opacity)
        }
        // Build 318: the two pages fade into each other (0.2 s).
        .animation(Motion.page, value: page)
        .frame(minWidth: 480, minHeight: 400)
    }
}

/// One markdown document from the bundle, as a title and a list of sections you can open
/// one at a time. A manual you scroll is a manual you do not read; this one is a contents
/// page you drill into, with a search box that filters it.
struct HelpDocument: View {
    let fileName: String
    /// A title that stands in place of the document's own first line ("What's new").
    var title: String? = nil
    /// False where a navigation bar above the page already says its name (the iPhone).
    var showsTitle = true
    @State private var open: Set<String> = []
    @State private var search = ""
    /// Build 393 (pick 21): the screen he was on, and a request to open its part of the Guide.
    @ObservedObject private var desk = HelpDesk.shared

    private var document: HelpParts {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "md"),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            return HelpParts(title: fileName,
                             intro: [.paragraph("The document \(fileName).md is missing from this build.")],
                             sections: [])
        }
        return HelpParts(text: text)
    }

    private var query: String { search.trimmingCharacters(in: .whitespaces) }

    private var sections: [HelpSection] {
        guard !query.isEmpty else { return document.sections }
        return document.sections.filter { $0.matches(query) }
    }

    /// While searching, everything that matched is open: the answer should be on screen,
    /// not behind another click.
    private func isOpen(_ section: HelpSection) -> Bool {
        !query.isEmpty || open.contains(section.id)
    }

    private func binding(for section: HelpSection) -> Binding<Bool> {
        Binding(get: { isOpen(section) },
                set: { wanted in
                    if wanted { open.insert(section.id) } else { open.remove(section.id) }
                })
    }

    /// The Guide part for the screen he was on (How it works only).
    private var aboutPart: HelpSection? {
        guard fileName == "Guide", let key = desk.screenKey,
              let heading = HelpPlace.heading(forKey: key, in: document.sections.map(\.title)) else { return nil }
        return document.sections.first { $0.title == heading }
    }

    /// Opens a part of the Guide and scrolls to it, after the page has laid itself out.
    private func openPart(_ section: HelpSection, _ proxy: ScrollViewProxy) {
        search = ""
        open.insert(section.id)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(Motion.scroll) { proxy.scrollTo(section.id, anchor: .top) }
        }
    }

    /// A request from the Help menu: open the part for the screen he was on.
    private func answerRequest(_ proxy: ScrollViewProxy) {
        guard fileName == "Guide", desk.request else { return }
        desk.request = false
        if let section = aboutPart { openPart(section, proxy) }
    }

    var body: some View {
        ScrollViewReader { proxy in
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                #if os(iOS)
                // The contents list's first row: the part for the screen he was on.
                if query.isEmpty, let about = aboutPart, let name = desk.screenName {
                    Button { openPart(about, proxy) } label: {
                        MarkLabel("About \(name)", "questionmark.circle")
                            .font(Txt.sectionTitle.weight(.semibold))
                    }
                    .accessibilityIdentifier("help.aboutThisScreen")
                    Divider()
                }
                #endif
                if showsTitle {
                    Text(title ?? document.title)
                        .font(Txt.pageTitle.bold())
                }
                ForEach(Array(document.intro.enumerated()), id: \.offset) { _, block in
                    render(block)
                }
                if sections.isEmpty {
                    Text("Nothing in this page matches \u{201C}\(query)\u{201D}.")
                        .foregroundStyle(.soft)
                        .padding(.top, 8)
                }
                ForEach(sections) { section in
                    DisclosureGroup(isExpanded: binding(for: section)) {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(Array(section.blocks.enumerated()), id: \.offset) { _, block in
                                render(block)
                            }
                        }
                        .padding(.top, 6)
                        .padding(.leading, 2)
                    } label: {
                        Text(section.title)
                            .font(Txt.sectionTitle.weight(.semibold))
                    }
                    .id(section.id)
                    Divider()
                }
            }
            .frame(maxWidth: 720, alignment: .leading)
            .padding(20)
            .textSelection(.enabled)
        }
        .safeAreaInset(edge: .top) {
            HStack(spacing: 8) {
                MarkImage("magnifyingglass")
                    .foregroundStyle(.soft)
                TextField("Search this page", text: $search)
                    .textFieldStyle(.roundedBorder)
                if !query.isEmpty {
                    Button("Clear") { search = "" }
                        .buttonStyle(.borderless)
                }
                Button(open.isEmpty ? "Open all" : "Close all") {
                    open = open.isEmpty ? Set(document.sections.map(\.id)) : []
                }
                .buttonStyle(.borderless)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(.bar)
        }
        .onAppear { answerRequest(proxy) }
        .onChange(of: desk.request) { _, _ in answerRequest(proxy) }
        }
        #if os(iOS)
        // Round 9 (build 316): a small title in the bar. Pushed from Settings the page took
        // Settings' large title, which left an empty band of about 100 points above the
        // search field; the page writes its own title under the field anyway.
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    @ViewBuilder
    private func render(_ block: HelpBlock) -> some View {
        switch block {
        case .title(let text):
            Text(text).font(Txt.pageTitle.bold()).padding(.bottom, 4)
        case .heading(let text):
            Text(text).font(Txt.sectionTitle.weight(.semibold)).padding(.top, 10)
        case .subheading(let text):
            Text(text).font(Txt.listTitle).padding(.top, 8)
        case .paragraph(let text):
            Text(Self.inline(text))
        case .bullets(let items):
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("•").foregroundStyle(.soft)
                        Text(Self.inline(item))
                    }
                }
            }
            .padding(.leading, 4)
        case .code(let text):
            Text(text)
                .font(Txt.mono)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 6))
        case .picture(let name, let caption):
            GuidePicture(name: name, caption: caption)
        }
    }

    /// Bold, italics and `code` inside a line.
    private static func inline(_ text: String) -> AttributedString {
        (try? AttributedString(markdown: text, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)))
            ?? AttributedString(text)
    }
}

// `HelpBlock` and `HelpBlock.parse` live in Core (`Markdown/HelpBlock.swift`) since build 272,
// where a hard-wrapped bullet is tested. This file only draws what they return.

/// One `##` section of a help document: its heading and everything under it.
struct HelpSection: Identifiable {
    let title: String
    let blocks: [HelpBlock]

    var id: String { title }

    /// True when the heading or any line inside mentions what was typed.
    func matches(_ query: String) -> Bool {
        if title.localizedCaseInsensitiveContains(query) { return true }
        return blocks.contains { $0.text.localizedCaseInsensitiveContains(query) }
    }
}

/// A help document split into its title, whatever comes before the first heading, and
/// the sections themselves.
struct HelpParts {
    let title: String
    let intro: [HelpBlock]
    let sections: [HelpSection]

    init(title: String, intro: [HelpBlock], sections: [HelpSection]) {
        self.title = title
        self.intro = intro
        self.sections = sections
    }

    init(text: String) {
        var title = ""
        var intro: [HelpBlock] = []
        var sections: [HelpSection] = []
        var heading: String?
        var blocks: [HelpBlock] = []

        func close() {
            if let heading {
                sections.append(HelpSection(title: heading, blocks: blocks))
            } else {
                intro = blocks
            }
            blocks = []
        }

        for block in HelpBlock.parse(text) {
            switch block {
            case .title(let text):
                if title.isEmpty { title = text } else { blocks.append(block) }
            case .heading(let text):
                close()
                // Round 9 (build 316): "13 November 2026" in a heading reads 2026-11-13.
                heading = HelpDates.plain(text)
            default:
                blocks.append(block)
            }
        }
        close()

        self.title = title
        self.intro = intro
        self.sections = sections
    }
}

/// Build 393 (pick 21): what the Help menu needs to know. `AppModel` keeps the screen he is on
/// here (`screenKey`, the `SidebarSection.key`, and `screenName`, its words); **About this
/// screen** sets `request`, and How it works opens that screen's part and scrolls to it.
/// Shared, because the Mac's Help window is its own scene and has no model.
@MainActor
final class HelpDesk: ObservableObject {
    static let shared = HelpDesk()
    @Published var screenKey: String?
    @Published var screenName: String?
    /// True from the menu press until How it works has answered it.
    @Published var request = false
    /// iPhone and iPad: How it works as a sheet (the Help menu of a keyboard).
    @Published var showGuide = false

    /// Help menu › About this screen.
    func askAboutThisScreen() {
        request = true
        #if !os(macOS)
        showGuide = true
        #endif
    }
}

#if !os(macOS)
/// On the main window of the iPhone and iPad: the sheet **About this screen** opens.
struct HelpAboutHost: ViewModifier {
    @ObservedObject private var desk = HelpDesk.shared
    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $desk.showGuide) {
                NavigationStack {
                    HelpDocument(fileName: "Guide", showsTitle: false)
                        .navigationTitle("How it works")
                        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { desk.showGuide = false } } }
                }
            }
    }
}
#endif


/// Build 394: a picture of the real screen in How it works — the day or the night picture by
/// the device's look, at most 300 points tall, its words under it. A press shows it bigger,
/// with Done (Escape on the Mac).
struct GuidePicture: View {
    let name: String
    let caption: String
    @Environment(\.colorScheme) private var scheme
    @State private var big = false

    private var image: Image? {
        let file = name + (scheme == .dark ? "-night" : "-day")
        guard let url = Bundle.main.url(forResource: file, withExtension: "png") else { return nil }
        #if os(macOS)
        return NSImage(contentsOf: url).map { Image(nsImage: $0) }
        #else
        return UIImage(contentsOfFile: url.path).map { Image(uiImage: $0) }
        #endif
    }

    var body: some View {
        if let image {
            VStack(alignment: .leading, spacing: 4) {
                Button { big = true } label: {
                    image.resizable().scaledToFit()
                        .frame(maxHeight: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Theme.line))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(caption + ". Press to see it bigger.")
                .accessibilityIdentifier("guide.picture.\(name)")
                Text(caption + " \u{00B7} press to see it bigger").font(Txt.label).foregroundStyle(.soft)
            }
            .padding(.vertical, 4)
            .sheet(isPresented: $big) {
                NavigationStack {
                    image.resizable().scaledToFit().padding()
                        .navigationTitle(caption)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") { big = false }.keyboardShortcut(.cancelAction)
                            }
                        }
                }
                #if os(macOS)
                .frame(minWidth: 520, minHeight: 640)
                #endif
            }
        }
    }
}
