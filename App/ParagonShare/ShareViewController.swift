import SwiftUI
import UniformTypeIdentifiers
import ImageIO
import ParagonCore
#if os(iOS)
import UIKit
#else
import AppKit
#endif

/// Share › PARAGON, on the iPhone, the iPad and (build 318) the Mac: text, links, pictures and
/// PDFs from any app's share sheet.
///
/// **It never writes into the vault** — only the app holds the permission for that folder. It
/// leaves one line in the App Group's outbox, and copies shared pictures and PDFs beside it
/// (`SharedFiles`: by file, never through memory, since an extension is given little of it).
/// The app files everything the next time it is in front.
#if os(iOS)
final class ShareViewController: UIViewController {
    private var model: ShareModel?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let model = ShareModel(context: extensionContext)
        self.model = model
        let host = UIHostingController(rootView: ShareCaptureView(model: model))
        addChild(host)
        host.view.frame = view.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(host.view)
        host.didMove(toParent: self)
        model.load()
    }
}
#else
final class ShareViewController: NSViewController {
    private var model: ShareModel?

    override func loadView() {
        let model = ShareModel(context: extensionContext)
        self.model = model
        let host = NSHostingView(rootView: ShareCaptureView(model: model))
        host.frame = NSRect(x: 0, y: 0, width: 420, height: 480)
        view = host
        preferredContentSize = host.frame.size
        model.load()
    }
}
#endif

/// One picture or PDF, copied and waiting for the app.
struct StagedFile: Identifiable {
    let id: Int
    /// Its path from the `capture-files` folder: what the outbox item names.
    let relative: String
    let name: String
    let bytes: Int64
    let thumb: CGImage?
    var isPDF: Bool { SharedFiles.isPDF(name) }
}

@MainActor
final class ShareModel: ObservableObject {
    @Published var text = ""
    /// The links that were shared, in order. Each becomes an item of its own (`split(over:)`).
    @Published var urls: [URL] = []
    @Published var files: [StagedFile] = []
    /// What could not be kept, in plain words, one line each.
    @Published var problems: [String] = []
    @Published var loading = true
    @Published var target: CaptureTarget = .inbox
    @Published var asNote = false
    /// Build 421: the projects a share can go straight into, as the app listed them last.
    @Published private(set) var projects: [ShareProjects.Project] = []
    /// No list yet: this PARAGON was not opened since it began to write one.
    @Published private(set) var projectsMissing = false
    @Published var projectSearch = ""
    /// The project the share was just added to: the sheet says so before it closes.
    @Published private(set) var addedTo: String?

    private weak var context: NSExtensionContext?
    private let itemID = UUID()

    init(context: NSExtensionContext?) {
        self.context = context
        if container == nil {
            problems.append("PARAGON\u{2019}s shared folder is not available. Open PARAGON once and try again.")
        }
    }

    /// The App Group folder the app reads. The Mac spells the same group with the Team ID in
    /// front (a sandboxed Mac app cannot join it otherwise).
    private nonisolated static var groupID: String {
        #if os(macOS)
        return "D24ENP83QQ.group.com.schabbauer.amspara"
        #else
        return "group.com.schabbauer.amspara"
        #endif
    }

    private nonisolated var container: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Self.groupID)
    }

    private var outbox: CaptureOutbox? {
        container.map { CaptureOutbox(fileURL: $0.appendingPathComponent("capture-outbox.jsonl")) }
    }

    var canSave: Bool {
        guard !loading, outbox != nil else { return false }
        return !files.isEmpty || !urls.isEmpty || !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: Projects (build 421)

    /// More projects than this get a search field; this many show while nothing is typed.
    static let projectsShown = 6
    private static let matchesShown = 30

    /// Never the whole list: it may hold a thousand.
    var shownProjects: [ShareProjects.Project] {
        let typed = projectSearch.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !typed.isEmpty else { return Array(projects.prefix(Self.projectsShown)) }
        return Array(ShareProjects.matching(typed, in: projects).prefix(Self.matchesShown))
    }

    private func loadProjects() {
        guard let container else { return }   // the red line already says so
        guard let list = ShareProjects.read(inGroup: container) else { projectsMissing = true; return }
        var seen = Set<String>()
        projects = list.projects.filter { seen.insert($0.id).inserted }
    }

    // MARK: Reading what was shared

    /// Build 425: the links and texts by their place in the share, so they keep their order and
    /// none is written over by the next one.
    private var links: [Int: URL] = [:]
    private var texts: [Int: String] = [:]

    func load() {
        loadProjects()
        let items = (context?.inputItems as? [NSExtensionItem]) ?? []
        let providers = items.flatMap { $0.attachments ?? [] }
        let title = items.first?.attributedContentText?.string ?? ""
        let group = DispatchGroup()
        var fileCount = 0
        var tooMany = 0
        for (index, provider) in providers.enumerated() {
            let pdf = provider.hasItemConformingToTypeIdentifier(UTType.pdf.identifier)
            let image = provider.hasItemConformingToTypeIdentifier(UTType.image.identifier)
            let fileURL = provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier)
            if pdf || image || fileURL {
                guard fileCount < SharedFiles.maxItems else { tooMany += 1; continue }
                fileCount += 1
                group.enter()
                if pdf || image {
                    let type = pdf ? UTType.pdf : UTType.image
                    let suggested = provider.suggestedName
                    // The file is only there while this block runs: it is copied inside it.
                    provider.loadFileRepresentation(forTypeIdentifier: type.identifier) { [weak self] url, error in
                        let result = Self.stage(url, suggested: suggested, index: index, itemID: self?.itemID, root: self?.container, error: error)
                        DispatchQueue.main.async { self?.took(result); group.leave() }
                    }
                } else {
                    provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { [weak self] item, error in
                        let url = (item as? URL) ?? (item as? Data).flatMap { URL(dataRepresentation: $0, relativeTo: nil) }
                        let reading = url?.startAccessingSecurityScopedResource() ?? false
                        let result = Self.stage(url, suggested: nil, index: index, itemID: self?.itemID, root: self?.container, error: error)
                        if reading { url?.stopAccessingSecurityScopedResource() }
                        DispatchQueue.main.async { self?.took(result); group.leave() }
                    }
                }
            } else if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                group.enter()
                provider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { [weak self] item, _ in
                    let url = (item as? URL) ?? (item as? Data).flatMap { URL(dataRepresentation: $0, relativeTo: nil) }
                    DispatchQueue.main.async {
                        if let url { self?.links[index] = url } else { self?.problems.append("A link could not be read. It is left out.") }
                        group.leave()
                    }
                }
            } else if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                group.enter()
                provider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) { [weak self] item, _ in
                    let words = (item as? String) ?? (item as? Data).flatMap { String(data: $0, encoding: .utf8) }
                    DispatchQueue.main.async {
                        if let words { self?.texts[index] = words } else { self?.problems.append("A text could not be read. It is left out.") }
                        group.leave()
                    }
                }
            }
        }
        group.notify(queue: .main) { [weak self] in
            guard let self else { return }
            for link in self.links.sorted(by: { $0.key < $1.key }).map(\.value) where !self.urls.contains(link) {
                self.urls.append(link)
            }
            var words: [String] = []
            for text in self.texts.sorted(by: { $0.key < $1.key }).map(\.value) where !words.contains(text) {
                words.append(text)
            }
            if !words.isEmpty { self.text = words.joined(separator: "\n") }
            // Only a share without files takes the sending app's title as its words: with a
            // picture it is usually a file name, and the words there are his to add.
            if self.text.isEmpty, self.files.isEmpty { self.text = title }
            self.text = self.text.trimmingCharacters(in: .whitespacesAndNewlines)
            self.files.sort { $0.id < $1.id }
            if tooMany > 0 {
                self.problems.append("PARAGON takes \(SharedFiles.maxItems) files at a time. \(tooMany) more \(tooMany == 1 ? "was" : "were") left out.")
            }
            self.loading = false
        }
    }

    private enum Staged {
        case file(StagedFile)
        case problem(String)
    }

    private func took(_ result: Staged) {
        switch result {
        case .file(let file): files.append(file)
        case .problem(let words): problems.append(words)
        }
    }

    /// Copies one shared file into the waiting folder. Runs on the queue the system hands the
    /// file over on, and touches nothing of the model.
    private nonisolated static func stage(_ url: URL?, suggested: String?, index: Int, itemID: UUID?, root: URL?, error: Error?) -> Staged {
        guard let url else {
            return .problem("One item could not be read\(error.map { " (\($0.localizedDescription))" } ?? "").")
        }
        guard let itemID, let root else { return .problem("\u{201C}\(url.lastPathComponent)\u{201D} could not be kept.") }
        // The name the sending app suggests (IMG_0412), with the kind of the file it handed over.
        var name = url.lastPathComponent
        if let suggested, !suggested.trimmingCharacters(in: .whitespaces).isEmpty {
            let hasKind = SharedFiles.accepts(suggested) || (suggested as NSString).pathExtension.lowercased() == url.pathExtension.lowercased()
            name = hasKind || url.pathExtension.isEmpty ? suggested : suggested + "." + url.pathExtension
        }
        var source = url
        var made: URL?
        defer { if let made { try? FileManager.default.removeItem(at: made) } }
        if !SharedFiles.accepts(name) {
            // A picture of a kind the notes do not show (WebP, TIFF …) is kept as a JPEG.
            guard UTType(filenameExtension: url.pathExtension)?.conforms(to: .image) == true,
                  let jpeg = jpegCopy(of: url) else {
                return .problem("\u{201C}\(name)\u{201D} was left out: PARAGON keeps pictures and PDFs.")
            }
            made = jpeg
            source = jpeg
            name = ((name as NSString).deletingPathExtension) + ".jpg"
        }
        do {
            let relative = try SharedFiles.stage(source, named: name, itemID: itemID, index: index,
                                                 root: root.appendingPathComponent(SharedFiles.stagingFolder, isDirectory: true))
            let staged = root.appendingPathComponent(SharedFiles.stagingFolder).appendingPathComponent(relative)
            let bytes = (try? staged.resourceValues(forKeys: [.fileSizeKey]).fileSize).flatMap { $0 }.map(Int64.init) ?? 0
            return .file(StagedFile(id: index, relative: relative, name: staged.lastPathComponent, bytes: bytes,
                                    thumb: SharedFiles.isPDF(relative) ? nil : small(staged, side: 120)))
        } catch {
            return .problem("\u{201C}\(name)\u{201D} could not be copied: \(error.localizedDescription)")
        }
    }

    /// A small picture read from the file without opening it at full size.
    private nonisolated static func small(_ url: URL, side: Int) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary) else { return nil }
        let options: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true,
                                        kCGImageSourceCreateThumbnailWithTransform: true,
                                        kCGImageSourceThumbnailMaxPixelSize: side]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    private nonisolated static let jpegLock = NSLock()

    /// A JPEG of a picture, longest side 3000, in the temporary folder.
    private nonisolated static func jpegCopy(of url: URL) -> URL? {
        // One at a time: each holds the whole picture in memory for a moment (up to 3000 × 3000),
        // and the system hands over several files at once. An extension is given little memory.
        jpegLock.lock()
        defer { jpegLock.unlock() }
        guard let image = small(url, side: 3000) else { return nil }
        let target = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".jpg")
        guard let destination = CGImageDestinationCreateWithURL(target as CFURL, UTType.jpeg.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: 0.9] as CFDictionary)
        return CGImageDestinationFinalize(destination) ? target : nil
    }

    // MARK: Save and Cancel

    /// True once the line is in the outbox: a second press on **Save** writes nothing more.
    private var saved = false

    func save() {
        // A share with files is written as note lines: a picture is not a task.
        let item = CaptureItem(id: itemID, text: words, url: urls.first, target: target,
                               asTask: files.isEmpty ? !asNote : false,
                               files: files.isEmpty ? nil : files.map(\.relative))
        if write(item) { context?.completeRequest(returningItems: nil) }
    }

    /// Build 421: one tap on a project. The target stays the Inbox: a PARAGON before 421 does
    /// not know `targetID` and files the line there.
    func add(to project: ShareProjects.Project) {
        guard canSave else { return }
        // A thing with a link is Material: also when the sending app gave the address as words.
        let isMaterial = !urls.isEmpty || !files.isEmpty || !Material.line(text: words, url: nil).address.isEmpty
        let item = CaptureItem(id: itemID, text: words, url: urls.first, target: .inbox,
                               asTask: files.isEmpty ? !asNote : false,
                               files: files.isEmpty ? nil : files.map(\.relative),
                               targetID: project.id,
                               as: isMaterial ? .material : (asNote ? nil : .task))
        guard write(item) else { return }
        addedTo = project.title
        let context = self.context
        Task {
            try? await Task.sleep(for: .milliseconds(900))
            context?.completeRequest(returningItems: nil)
        }
    }

    private var words: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Leaves the line in the outbox, once. False when it was there already or could not be written.
    private func write(_ item: CaptureItem) -> Bool {
        guard !saved, let outbox else { return false }
        do {
            try outbox.append(item.split(over: urls))
            saved = true
            return true
        } catch {
            let problem = "Could not be saved: \(error.localizedDescription)"
            if !problems.contains(problem) { problems.append(problem) }
            return false
        }
    }

    func cancel() {
        // The copies made for this share are taken away again — never after Save: the line in
        // the outbox names them.
        if !saved, let outbox {
            try? FileManager.default.removeItem(at: outbox.filesURL.appendingPathComponent(itemID.uuidString, isDirectory: true))
        }
        context?.cancelRequest(withError: NSError(domain: "ParagonShare", code: NSUserCancelledError))
    }
}

/// A sheet of paper with a folded corner, drawn: the PDF's mark.
/// Build 421: the tick of "Added to <project>", on the 24-point grid.
struct TickMark: Shape {
    func path(in rect: CGRect) -> Path {
        let u = min(rect.width, rect.height) / 24
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 7 * u, y: rect.minY + 12.5 * u))
        path.addLine(to: CGPoint(x: rect.minX + 10.6 * u, y: rect.minY + 16 * u))
        path.addLine(to: CGPoint(x: rect.minX + 17 * u, y: rect.minY + 8.5 * u))
        return path
    }
}

struct PageMark: Shape {
    func path(in rect: CGRect) -> Path {
        let sheet = rect.insetBy(dx: rect.width * 0.2, dy: rect.height * 0.12)
        let fold = sheet.width * 0.34
        var path = Path()
        path.move(to: CGPoint(x: sheet.maxX - fold, y: sheet.minY))
        path.addLine(to: CGPoint(x: sheet.minX, y: sheet.minY))
        path.addLine(to: CGPoint(x: sheet.minX, y: sheet.maxY))
        path.addLine(to: CGPoint(x: sheet.maxX, y: sheet.maxY))
        path.addLine(to: CGPoint(x: sheet.maxX, y: sheet.minY + fold))
        path.addLine(to: CGPoint(x: sheet.maxX - fold, y: sheet.minY))
        path.addLine(to: CGPoint(x: sheet.maxX - fold, y: sheet.minY + fold))
        path.addLine(to: CGPoint(x: sheet.maxX, y: sheet.minY + fold))
        return path
    }
}

struct ShareCaptureView: View {
    @ObservedObject var model: ShareModel
    /// The Inbox's own blue-grey would need the app's theme; the share sheet wears PARAGON's
    /// project green, the colour of its main buttons.
    private let tint = Color(red: 0.20, green: 0.60, blue: 0.40)

    private var wordsPrompt: String { model.files.isEmpty ? "Text" : "A few words (optional)" }

    private var footnote: String {
        model.files.isEmpty
            ? "Filed into your notes the next time PARAGON opens on this device. Add >2026-09-10 for a date, !! for priority, #tags as usual."
            : "Filed into your notes the next time PARAGON opens on this device: pictures into the Pictures folder, PDFs into Attachments, with a line in the note. Until then they wait here."
    }

    @ViewBuilder private var fileRows: some View {
        ForEach(model.files) { file in
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6).fill(Color.secondary.opacity(0.12))
                    if let thumb = file.thumb {
                        Image(decorative: thumb, scale: 1).resizable().scaledToFill()
                    } else {
                        PageMark().stroke(Color.secondary, style: StrokeStyle(lineWidth: 1.9, lineCap: .round, lineJoin: .round))
                    }
                }
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                // A fine edge, so a white picture (a receipt, a page) keeps its shape on a white row.
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.25), lineWidth: 1))
                VStack(alignment: .leading, spacing: 1) {
                    Text(file.name).font(.subheadline).lineLimit(1).truncationMode(.middle)
                    Text((file.isPDF ? "PDF · " : "Picture · ") + ByteCountFormatter.string(fromByteCount: file.bytes, countStyle: .file))
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("share.file")
        }
    }

    @ViewBuilder private var problemRows: some View {
        ForEach(model.problems, id: \.self) { words in
            Text(words).font(.caption).foregroundStyle(.red)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var destination: some View {
        Picker("Save to", selection: $model.target) {
            Text("Inbox").tag(CaptureTarget.inbox)
            Text("Today\u{2019}s note").tag(CaptureTarget.today)
        }
        .pickerStyle(.segmented)
        .accessibilityIdentifier("share.target")
    }

    // MARK: Projects (build 421)

    private static let projectsHeader = "Or add to a project"

    private var hasProjectSearch: Bool { model.projects.count > ShareModel.projectsShown }
    @FocusState private var findingProject: Bool

    private var projectSearchField: some View {
        TextField("Find a project", text: $model.projectSearch)
            .textFieldStyle(.seen)
            .autocorrectionDisabled()
            .focused($findingProject)
            .accessibilityIdentifier("share.projects.search")
    }

    private var projectsMissingLine: some View {
        Text("Open PARAGON once to list your projects here.")
            .font(.caption).foregroundStyle(.secondary)
    }

    /// The whole row is the button; the full-colour **Add** says so.
    @ViewBuilder private var projectRows: some View {
        let shown = model.shownProjects
        ForEach(shown) { project in
            Button { model.add(to: project) } label: {
                HStack(spacing: 8) {
                    // `Color.primary`: inside a button plain `.primary` would be the tint.
                    Text(project.title).foregroundStyle(Color.primary)
                        .lineLimit(1).truncationMode(.middle)
                    Spacer(minLength: 0)
                    Text("Add")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 10).padding(.vertical, 2)
                        .background(tint, in: Capsule())
                        .fixedSize()
                }
                .contentShape(Rectangle())
                .opacity(model.canSave ? 1 : 0.5)
            }
            #if os(macOS)
            .buttonStyle(.plain)
            #endif
            .disabled(!model.canSave)
            .accessibilityIdentifier("share.project.\(project.id)")
        }
        if shown.isEmpty {
            Text("No project found").font(.caption).foregroundStyle(.secondary)
        }
    }

    /// In place of the form for a moment, then the sheet closes.
    private func confirmation(_ title: String) -> some View {
        VStack(spacing: 8) {
            // A drawn tick on a full-colour circle: this app has no stock icons (LookRulesTests).
            TickMark()
                .stroke(.white, style: StrokeStyle(lineWidth: 3.2, lineCap: .round, lineJoin: .round))
                .frame(width: 40, height: 40)
                .background(tint, in: Circle())
                .accessibilityHidden(true)
            Text("Added to \(title)").font(.headline)
                .multilineTextAlignment(.center).lineLimit(3).truncationMode(.middle)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("share.added")
    }

    var body: some View {
        if let title = model.addedTo { confirmation(title) } else { form }
    }

    #if os(iOS)
    private var form: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(wordsPrompt, text: $model.text, axis: .vertical)
                        .lineLimit(1...8)
                        .textFieldStyle(.seen)
                        .accessibilityIdentifier("share.words")
                    ForEach(model.urls, id: \.self) { url in
                        Text(url.absoluteString)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                if model.loading || !model.files.isEmpty || !model.problems.isEmpty {
                    Section {
                        if model.loading {
                            HStack(spacing: 8) { ProgressView(); Text("Getting what you shared\u{2026}").foregroundStyle(.secondary) }
                        }
                        fileRows
                        problemRows
                    }
                }
                // The explanation is the foot of this part, not a card of its own.
                Section {
                    destination
                    if model.files.isEmpty {
                        Toggle("As note, not task", isOn: $model.asNote)
                    }
                } header: {
                    Text("Save to")
                } footer: {
                    Text(footnote)
                }
                if model.projectsMissing {
                    Section { projectsMissingLine }
                } else if !model.projects.isEmpty {
                    Section {
                        if hasProjectSearch { projectSearchField }
                        projectRows
                    } header: {
                        Text(Self.projectsHeader)
                    } footer: {
                        Text("One tap adds it to the project. It shows on your other devices after PARAGON was opened on this device.")
                    }
                }
            }
            // The parts sit close together: the whole sheet is in view with the keyboard up.
            .listSectionSpacing(.compact)
            .navigationTitle("PARAGON")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { model.cancel() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    // The main button: full colour, white word.
                    Button("Save") { model.save() }
                        .fontWeight(.semibold)
                        .buttonStyle(.borderedProminent)
                        .disabled(!model.canSave)
                }
            }
        }
        .tint(tint)
    }
    #else
    /// A handful of rows is as tall as its words; a searchable list scrolls.
    @ViewBuilder private var projectPart: some View {
        if model.projectsMissing {
            projectsMissingLine
        } else if !model.projects.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(Self.projectsHeader).font(.caption).foregroundStyle(.secondary)
                if hasProjectSearch { projectSearchField.textFieldStyle(.seen) }
                if model.projects.count > 4 {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) { projectRows }
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxHeight: 130)
                } else {
                    VStack(alignment: .leading, spacing: 4) { projectRows }
                }
            }
        }
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("PARAGON").font(.headline)
            TextField(wordsPrompt, text: $model.text, axis: .vertical)
                .lineLimit(1...8)
                .textFieldStyle(.seen)
                .accessibilityIdentifier("share.words")
            ForEach(model.urls, id: \.self) { url in
                Text(url.absoluteString).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
            if model.loading {
                HStack(spacing: 8) { ProgressView().controlSize(.small); Text("Getting what you shared\u{2026}").foregroundStyle(.secondary) }
            }
            if !model.files.isEmpty || !model.problems.isEmpty {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        fileRows
                        problemRows
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 132)
            }
            HStack(spacing: 10) {
                Text("Save to").foregroundStyle(.secondary)
                destination.labelsHidden().fixedSize()
                Spacer(minLength: 0)
            }
            if model.files.isEmpty {
                Toggle("As note, not task", isOn: $model.asNote)
            }
            projectPart
            Text(footnote)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            HStack {
                Spacer()
                // Escape is Cancel, Return is Save.
                Button("Cancel") { model.cancel() }
                    .keyboardShortcut(.cancelAction)
                // Not while he types in "Find a project": Return there must not save to the Inbox.
                Button("Save") { model.save() }
                    .keyboardShortcut(findingProject ? nil : .defaultAction)
                    .buttonStyle(.borderedProminent)
                    .tint(tint)
                    .disabled(!model.canSave)
            }
        }
        .padding(16)
        .frame(width: 420, height: 480, alignment: .topLeading)
    }
    #endif
}
