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

    /// Audit finding 39: read and split once per document (`HelpKept`). This was done anew
    /// every time the page asked — three times or more per redraw, so per letter typed into
    /// its search — and "What's new" is three quarters of a megabyte.
    private var document: HelpParts {
        if let kept = HelpKept.parts(of: fileName) { return kept }
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "md"),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            return HelpParts(title: fileName,
                             intro: [.paragraph("The document \(fileName).md is missing from this build.")],
                             sections: [])
        }
        let parts = HelpParts(text: text)
        HelpKept.keep(parts, of: fileName)
        return parts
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
                                render(block, lines: Self.lines(in: section))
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
                    .accessibilityIdentifier("help.search")
                if !query.isEmpty {
                    Button("Clear") { search = "" }
                        .buttonStyle(.borderless)
                }
                Button(open.isEmpty ? "Open all" : "Close all") {
                    open = open.isEmpty ? Set(document.sections.map(\.id)) : []
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("help.openAll")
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

    /// Build 406: the lines of a part, shown again beside its picture when it is seen bigger.
    private static func lines(in section: HelpSection) -> [String] {
        section.blocks.flatMap { block -> [String] in
            if case .bullets(let items) = block { return items }
            return []
        }
    }

    @ViewBuilder
    private func render(_ block: HelpBlock, lines: [String] = []) -> some View {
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
            GuideLinesView(items: items)
        case .code(let text):
            Text(text)
                .font(Txt.mono)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 6))
        case .picture(let name, let caption):
            GuidePicture(name: name, caption: caption, lines: lines)
        }
    }

    /// Bold, italics and `code` inside a line.
    static func inline(_ text: String) -> AttributedString {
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

/// What the Help pages have read from the app's own files (audit finding 39). Those files
/// are part of the app and cannot change while it runs, so what was read once stays true.
enum HelpKept {
    private static let lock = NSLock()
    private static var documents: [String: HelpParts] = [:]

    static func parts(of fileName: String) -> HelpParts? {
        lock.lock()
        defer { lock.unlock() }
        return documents[fileName]
    }

    static func keep(_ parts: HelpParts, of fileName: String) {
        lock.lock()
        defer { lock.unlock() }
        documents[fileName] = parts
    }

    /// The Guide's pictures, by file name with "-day" or "-night". The system empties it when
    /// memory runs short.
    #if os(macOS)
    static let pictures = NSCache<NSString, NSImage>()
    #else
    static let pictures = NSCache<NSString, UIImage>()
    #endif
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


/// Build 406: the circle with a number, on a guide picture and in front of its line. Black by
/// day, white by night, so it reads on both pictures.
struct GuideNumber: View {
    let n: Int
    var size: CGFloat = 20
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Text("\(n)")
            .font(size >= 24 ? Txt.listTitle : Txt.pill.weight(.bold))
            .foregroundStyle(scheme == .dark ? Color.black : Color.white)
            .frame(width: size, height: size)
            .background(Circle().fill(scheme == .dark ? Color.white : Color.black))
            .overlay(Circle().strokeBorder(scheme == .dark ? Color.black.opacity(0.5) : Color.white.opacity(0.7), lineWidth: 1))
            .accessibilityHidden(true)
    }
}

/// Build 406: the one-sentence lines of a guide part. "1. …" lines start with their circle,
/// "- …" lines with a quiet dot.
struct GuideLinesView: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    if let n = GuideLine.number(of: item) {
                        GuideNumber(n: n, size: 18).alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 4 }
                    } else {
                        Text("\u{2022}").foregroundStyle(.soft).frame(width: 18)
                    }
                    Text(HelpDocument.inline(GuideLine.words(of: item)))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.leading, 2)
    }
}

/// Build 406: the circles of every guide picture (`Docs/Pictures/guide-marks.json`), read once.
enum GuidePictureMarks {
    static let all: [String: [GuideMark]] = {
        guard let url = Bundle.main.url(forResource: "guide-marks", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [:] }
        return GuideMarks.parse(data)
    }()

    static func marks(_ name: String) -> [GuideMark] { GuideMarks.usable(all[name] ?? []) }
}

/// Build 394, picture guide since 406: a picture of the real screen in How it works — the day
/// or the night picture by the device's look, its numbered circles on it, at most 340 points
/// tall. A press shows it bigger, with its lines beside it and Done (Escape on the Mac).
struct GuidePicture: View {
    let name: String
    let caption: String
    var lines: [String] = []
    @Environment(\.colorScheme) private var scheme
    @State private var big = false

    private var loaded: (image: Image, ratio: CGFloat)? {
        let file = name + (scheme == .dark ? "-night" : "-day")
        // Audit finding 39: a picture read once is kept while there is room for it
        // (`HelpKept`), not read from the app's files again at every redraw of the page.
        #if os(macOS)
        if let picture = HelpKept.pictures.object(forKey: file as NSString) {
            return (Image(nsImage: picture), picture.size.width / picture.size.height)
        }
        #else
        if let picture = HelpKept.pictures.object(forKey: file as NSString) {
            return (Image(uiImage: picture), picture.size.width / picture.size.height)
        }
        #endif
        for kind in ["jpg", "png"] {
            guard let url = Bundle.main.url(forResource: file, withExtension: kind) else { continue }
            #if os(macOS)
            if let picture = NSImage(contentsOf: url), picture.size.height > 0 {
                HelpKept.pictures.setObject(picture, forKey: file as NSString)
                return (Image(nsImage: picture), picture.size.width / picture.size.height)
            }
            #else
            if let picture = UIImage(contentsOfFile: url.path), picture.size.height > 0 {
                HelpKept.pictures.setObject(picture, forKey: file as NSString)
                return (Image(uiImage: picture), picture.size.width / picture.size.height)
            }
            #endif
        }
        return nil
    }

    private func marked(_ image: Image, circle: CGFloat) -> some View {
        image.resizable().scaledToFit()
            .overlay {
                GeometryReader { box in
                    ForEach(GuidePictureMarks.marks(name), id: \.n) { mark in
                        GuideNumber(n: mark.n, size: circle)
                            .position(x: box.size.width * mark.x, y: box.size.height * mark.y)
                    }
                }
            }
    }

    var body: some View {
        if let (image, ratio) = loaded {
            VStack(alignment: .leading, spacing: 6) {
                Button { big = true } label: {
                    // The border hugs the picture: as wide as the picture is at 340 points tall.
                    marked(image, circle: 18)
                        .aspectRatio(ratio, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Theme.line))
                        .frame(maxWidth: 340 * ratio, maxHeight: 340)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(caption + ". Press to see it bigger.")
                .accessibilityIdentifier("guide.picture.\(name)")
                Button { big = true } label: {
                    Text("Tap to see it bigger")
                        .font(Txt.label)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Capsule().fill(Color.secondary.opacity(0.14)))
                }
                .buttonStyle(.plain)
                .foregroundStyle(.soft)
                .accessibilityIdentifier("guide.bigger.\(name)")
            }
            .padding(.vertical, 4)
            #if os(macOS)
            .sheet(isPresented: $big) { viewer(image).frame(minWidth: 760, minHeight: 680) }
            #else
            .fullScreenCover(isPresented: $big) { viewer(image) }
            #endif
        }
    }

    /// The picture as large as the window allows, its lines beside it (wide) or under it.
    private func viewer(_ image: Image) -> some View {
        NavigationStack {
            GeometryReader { box in
                let wide = box.size.width > box.size.height * 0.9
                ScrollView {
                    if wide {
                        HStack(alignment: .top, spacing: 20) {
                            marked(image, circle: 26)
                                .frame(maxHeight: max(0, box.size.height - 24))
                            GuideLinesView(items: lines).frame(maxWidth: 360, alignment: .leading)
                        }
                        .padding(12)
                    } else {
                        VStack(alignment: .leading, spacing: 14) {
                            marked(image, circle: 26)
                                .frame(maxWidth: .infinity)
                            GuideLinesView(items: lines)
                        }
                        .padding(12)
                    }
                }
            }
            .navigationTitle(caption)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { big = false }
                        .keyboardShortcut(.cancelAction)
                        .accessibilityIdentifier("guide.viewer.done")
                }
            }
        }
    }
}
