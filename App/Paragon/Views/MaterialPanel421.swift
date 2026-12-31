import SwiftUI
import UniformTypeIdentifiers
import ParagonCore
#if os(iOS)
import UIKit
#else
import AppKit
#endif
#if os(iOS)
import VisionKit
#endif

/// SwiftUI has a type of the same name (its see-through backgrounds). In this app `Material` is
/// the project's; a name of the app's own wins over both imports, in every file.
typealias Material = ParagonCore.Material

/// Build 421: the **Material** panel on a project's page. It shows the lines of the project's
/// `## Material` section (`Material`, in the Core) in groups, opens each with one tap, and adds
/// more. Nothing is kept here: the list is the note's own lines and, since build 427, what lies
/// in the project's own folder (`ProjectFiles`).
struct MaterialPanel: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    let note: Note
    /// Where the note was before, so a file still opens after the project was moved (build 420).
    let places: LinkPlaces?
    /// Opens a picture or a PDF of the notes folder, the way the note's text does.
    let openFile: (String) -> Void
    /// Build 427: a file he wants out of the folder; the page asks first.
    let askToRemove: (ProjectFiles.Item, Material.Line?) -> Void

    @AppStorage("materialFolded") private var folded = false
    @State private var addingLink = false
    @State private var choosingFiles = false
    /// Read from Seedboard's ability file when the panel appears and when the app comes back.
    @State private var offersMindMap = false
    /// Build 427: what lies in the project's folder, read when the panel appears, when PARAGON
    /// comes back and when the folder changes.
    @State private var items: [ProjectFiles.Item] = []
    @State private var watcher = FolderWatcher()
    @State private var adding = false
    /// Raised to read the folder again. Never `look()` from a closure: it would run on the panel
    /// as it was then, before the project had its folder.
    @State private var looks = 0
    @State private var itemPaths: Set<String> = []
    @State private var withoutBackup = 0
    /// Pressed while in iCloud: looked at again every few seconds until it is here.
    @State private var asked: Set<String> = []
    @State private var allFiles = false
    /// iPhone and iPad: a file shown in Quick Look, from the top of the notes folder.
    @State private var previewed: String?
    #if os(iOS)
    @State private var scanning = false
    @State private var scanned: [UIImage] = []
    /// A scan that could not be put into the folder: kept, and offered again.
    @State private var unsavedScan: URL?
    #endif

    private var canChange: Bool { note.declaredKind == .project && !note.isOnlyForReading && !note.isArchived }

    /// The lines that name a file of the project's folder, by that file: one row, not two.
    private var linesOfItems: [String: Material.Line] {
        guard !items.isEmpty else { return [:] }
        var found: [String: Material.Line] = [:]
        for line in Material.lines(in: note) where line.kind == .file {
            if let path = path(of: line), itemPaths.contains(path), found[path] == nil { found[path] = line }
        }
        return found
    }

    var body: some View {
        let named = linesOfItems
        let own = Set(named.values.map(\.id))
        let groups = Material.Kind.allCases.compactMap { kind -> (kind: Material.Kind, lines: [Material.Line])? in
            let lines = Material.lines(in: note).filter { $0.kind == kind && !own.contains($0.id) }
            return lines.isEmpty && !(kind == .file && !items.isEmpty) ? nil : (kind, lines)
        }
        let count = groups.reduce(0) { $0 + $1.lines.count } + items.count
        VStack(alignment: .leading, spacing: 6) {
            FoldButton(isOpen: Binding(get: { !folded }, set: { folded = !$0 }), accessibilityName: "Material") {
                SectionLabel(title: "Material", count: count, markName: nil, tint: note.tint)
            }
            .accessibilityIdentifier("material.panel")
            if !folded {
                VStack(alignment: .leading, spacing: 6) {
                    if groups.isEmpty {
                        Text("Nothing yet. Add a page, a video or a file, or share it to PARAGON from any app.")
                            .font(Txt.label).foregroundStyle(Theme.soft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(groups, id: \.kind) { group in
                        VStack(alignment: .leading, spacing: 0) {
                            Text(group.kind.title).font(Txt.label).foregroundStyle(Theme.soft)
                            ForEach(group.lines) { line in row(line) }
                            if group.kind == .file { itemRows(named) }
                        }
                    }
                    if let words = backupWords {
                        Text(words).font(Txt.label).foregroundStyle(Theme.soft)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("material.backups")
                    }
                    if !groups.isEmpty && canChange {
                        Text(Self.removeHint).font(Txt.label).foregroundStyle(Theme.soft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if canChange || note.projectFilesPlace != nil { addButtons }
                }
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("material.open")
            }
        }
        // A fold kept in the settings carries no movement by itself (build 318).
        .animation(Motion.fold, value: folded)
        .task(id: scenePhase) { offersMindMap = model.seedboardOpensProjectMaps }
        .task(id: Look(place: note.projectFilesPlace, root: model.vault?.rootURL, front: scenePhase == .active, looks: looks)) { await look() }
        .onDisappear {
            watcher.stop()
            watcher.onChange = nil
        }
        .attachmentPreview($previewed)
    }

    // MARK: The project's folder (build 427)

    private struct Look: Equatable {
        var place: String?
        var root: URL?
        var front: Bool
        var looks: Int
    }

    /// Reads the folder's names away from the main thread, and watches it for the next change.
    private func look() async {
        guard let place = note.projectFilesPlace, let root = model.vault?.rootURL else {
            watcher.stop()
            items = []
            itemPaths = []
            withoutBackup = 0
            return
        }
        let folder = root.appendingPathComponent(place, isDirectory: true)
        var tries = 0
        while !Task.isCancelled {
            // Watched before it is read, so nothing falls between the two. The project's line can
            // arrive before its folder does: then this tries again.
            if !watcher.isWatching {
                let again = $looks
                let watching = watcher
                watcher.onChange = { [weak watching] gone in
                    if gone { watching?.stop() }
                    again.wrappedValue += 1
                }
                watcher.watch(folder)
            }
            let (found, left) = await AppModel.awayFromMain {
                ProjectFiles.clearUnfinished(in: folder)
                return (ProjectFiles.items(at: place, root: root), ProjectFiles.notInBackups(at: place, root: root))
            }
            guard !Task.isCancelled else { return }
            if found != items {
                items = found
                itemPaths = Set(found.map(\.path))
            }
            if left != withoutBackup { withoutBackup = left }
            // A file that has come changes no name in the folder, so the watcher is silent. Only
            // the files that were away are asked about, and the whole is read again when one came.
            let away = found.filter { !$0.isHere && !$0.isFolder }.map(\.path)
            guard scenePhase == .active, !away.isEmpty || !watcher.isWatching else { return }
            var came = false
            while !came && !Task.isCancelled {
                tries += 1
                let soon = tries < 45 && away.contains(where: asked.contains)
                try? await Task.sleep(for: .seconds(soon ? 4 : 30))
                guard !Task.isCancelled else { return }
                let watched = watcher.isWatching
                came = await AppModel.awayFromMain {
                    (!watched && FileManager.default.fileExists(atPath: folder.path))
                        || away.contains { !CloudFiles.isOnItsWay(root.appendingPathComponent($0)) }
                }
            }
        }
    }

    private static let shownFiles = 8
    /// More rows than this make the page slow; the folder itself shows them all.
    private static let mostFiles = 200

    @ViewBuilder
    private func itemRows(_ named: [String: Material.Line]) -> some View {
        ForEach(Array(items.prefix(allFiles ? Self.mostFiles : Self.shownFiles))) { item in
            itemRow(item, line: named[item.path])
        }
        if items.count > Self.shownFiles {
            Button(allFiles ? "Show the newest \(Self.shownFiles)" : items.count > Self.mostFiles ? "Show the newest \(Self.mostFiles)" : "Show all \(items.count)") { allFiles.toggle() }
                .buttonStyle(.plain)
                .font(Txt.label.weight(.semibold))
                .foregroundStyle(note.tint)
                .padding(.vertical, Self.rowPad)
                .accessibilityIdentifier("material.allFiles")
        }
    }

    private func itemRow(_ item: ProjectFiles.Item, line: Material.Line?) -> some View {
        Button { open(item) } label: {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                MarkImage(item.isFolder ? "folder" : "material.file")
                    .foregroundStyle(note.tint)
                    .accessibilityHidden(true)
                Text(line?.title ?? item.name)
                    .font(Txt.list)
                    .foregroundStyle(Color.primary)
                    .lineLimit(2)
                    .truncationMode(.middle)
                    .multilineTextAlignment(.leading)
                if !item.isHere {
                    Text("in iCloud").font(Txt.label).foregroundStyle(Theme.soft).fixedSize()
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, Self.rowPad)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens it")
        .accessibilityIdentifier("material.item")
        .contextMenu {
            if canChange {
                Button { askToRemove(item, line) } label: { MarkLabel("Remove file\u{2026}", "trash", size: 16) }
            }
        }
    }

    private func open(_ item: ProjectFiles.Item) {
        guard let root = model.vault?.rootURL else { return }
        let url = root.appendingPathComponent(item.path)
        if item.isFolder { return model.showFolder(url) }
        guard CloudFiles.exists(url) else {
            model.errorMessage = "\u{201C}\(item.name)\u{201D} is not in the project\u{2019}s folder any more."
            return
        }
        guard !CloudFiles.isOnItsWay(url) else {
            CloudFiles.startDownload(url)
            asked.insert(item.path)
            looks += 1
            model.errorMessage = "\u{201C}\(item.name)\u{201D} is coming from iCloud now. Try again in a moment; a large file takes longer."
            return
        }
        if SharedFiles.accepts(item.name) { return openFile(item.path) }
        #if os(macOS)
        if !NSWorkspace.shared.open(url) {
            model.errorMessage = "No app on this Mac opens \u{201C}\(item.name)\u{201D}."
        }
        #else
        previewed = item.path
        #endif
    }

    /// Honest about what the backups leave out.
    private var backupWords: String? {
        let left = withoutBackup
        guard left > 0 else { return nil }
        return (left == 1 ? "1 file here is" : "\(left) files here are")
            + " not in PARAGON\u{2019}s backups. They hold pictures, PDFs and text only."
    }

    #if os(macOS)
    private static let removeHint = "Right-click a line to remove it."
    #else
    private static let removeHint = "Hold a line to remove it."
    #endif

    // MARK: One line

    @ViewBuilder
    private func row(_ line: Material.Line) -> some View {
        Group {
            if line.address.isEmpty || onlyOnTheMac(line) {
                rowLabel(line)
            } else {
                Button { open(line) } label: { rowLabel(line) }
                    .buttonStyle(.plain)
                    .accessibilityHint("Opens it")
            }
        }
        .accessibilityIdentifier("material.line")
        .contextMenu {
            if canChange {
                Button { model.removeMaterial(line, fromProjectAt: note.relativePath) } label: {
                    MarkLabel("Remove from Material", "minus", size: 16)
                }
            }
        }
    }

    private func rowLabel(_ line: Material.Line) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            MarkImage(line.kind.markName)
                .foregroundStyle(note.tint)
                .accessibilityHidden(true)
            Text(line.title)
                .font(Txt.list)
                .foregroundStyle(Color.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            if onlyOnTheMac(line) {
                Text("on the Mac").font(Txt.label).foregroundStyle(Theme.soft).fixedSize()
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, Self.rowPad)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    #if os(macOS)
    private static let rowPad: CGFloat = 2
    #else
    private static let rowPad: CGFloat = 5
    #endif

    /// File Mate is a Mac app: its links do nothing on the iPhone and iPad.
    private func onlyOnTheMac(_ line: Material.Line) -> Bool {
        #if os(macOS)
        return false
        #else
        return URL(string: line.address)?.scheme?.lowercased() == "amsfilemate"
        #endif
    }

    /// The picture or PDF a line means. The address is read by the same code as a picture or
    /// PDF line of the note, so a file is also found from the places the project had before.
    private func path(of line: Material.Line) -> String? {
        SharedFiles.attachment(inLine: "![file](\(line.address))", notePath: note.relativePath, places: places)?.path
    }

    private func open(_ line: Material.Line) {
        if let url = line.url { return openLink(url) }
        guard URL(string: line.address)?.scheme == nil else {
            model.errorMessage = "PARAGON cannot open this kind of link:\n\n\(line.address)"
            return
        }
        guard let file = path(of: line), let root = model.vault?.rootURL else {
            model.errorMessage = "\u{201C}\(line.title)\u{201D} cannot be opened here. PARAGON opens pictures and PDFs from your notes folder."
            return
        }
        let url = root.appendingPathComponent(file)
        let name = (file as NSString).lastPathComponent
        switch AttachmentFiles.presence(of: url) {
        case .here:
            openFile(file)
        case .coming:
            CloudFiles.startDownload(url)
            model.errorMessage = "\u{201C}\(name)\u{201D} is still on its way from iCloud. Try again in a moment."
        case .missing:
            model.errorMessage = "\u{201C}\(name)\u{201D} is not in your notes any more."
        }
    }

    /// Never silent: when no app here takes the link, PARAGON says so (as for Steward).
    private func openLink(_ url: URL) {
        openURL(url) { ok in
            guard !ok else { return }
            model.afterUpdate { model.errorMessage = Self.notOnDevice(url) }
        }
    }

    private static func notOnDevice(_ url: URL) -> String {
        switch url.scheme?.lowercased() ?? "" {
        case "seedboard": return "AMS Seedboard is not on this device."
        case "amsmail", "amsmailcompanion": return "AMS Mail Companion is not on this device."
        case "amsfilemate": return "AMS File Mate is not on this device."
        case "message", "mailto": return "No mail app on this device could open this mail."
        case "http", "https": return "This page could not be opened:\n\n\(url.absoluteString)"
        default: return "The app for this link is not on this device."
        }
    }

    // MARK: Add

    private var addButtons: some View {
        WrappingHStack(spacing: 6, lineSpacing: 6) {
            if canChange {
                Button { addingLink = true } label: { AddCapsule(title: "Add link", tint: note.tint) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("material.add.link")
                    .sheet(isPresented: $addingLink) {
                        MaterialLinkSheet(path: note.relativePath, tint: note.tint)
                            .environmentObject(model)
                    }
                Button { choosingFiles = true } label: { AddCapsule(title: adding ? "Adding\u{2026}" : "Add file", tint: note.tint) }
                    .buttonStyle(.plain)
                    .disabled(adding)
                    .accessibilityIdentifier("material.add.file")
                    .fileImporter(isPresented: $choosingFiles, allowedContentTypes: [.item],
                                  allowsMultipleSelection: true) { result in
                        switch result {
                        case .success(let urls): add(urls)
                        case .failure(let error):
                            model.errorMessage = "The file could not be read. (\(error.localizedDescription))"
                        }
                    }
                #if os(iOS)
                if VNDocumentCameraViewController.isSupported { scanButton }
                #endif
                if offersMindMap {
                    Button(action: addMindMap) { AddCapsule(title: "Add mind map", tint: note.tint) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("material.add.map")
                }
            }
            Button { model.openProjectFolder(ofProjectAt: note.relativePath) } label: {
                AddCapsule(title: "Open folder", tint: note.tint, mark: "folder")
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("material.folder")
        }
        .padding(.top, 2)
    }

    private func add(_ urls: [URL], named name: String? = nil, done: @escaping ([URL]) -> Void = { _ in }) {
        adding = true
        model.addProjectFiles(urls, named: name, toProjectAt: note.relativePath) { failed in
            adding = false
            looks += 1
            done(failed)
        }
    }

    #if os(iOS)
    private var scanButton: some View {
        Button {
            if let file = unsavedScan { return putScan(file) }
            if !scanned.isEmpty { return keepScan() }
            // The folder first: a scan must not end without a place.
            if model.settledFilesPlace(forProjectAt: note.relativePath) != nil { scanning = true }
        } label: { AddCapsule(title: unsavedScan == nil && scanned.isEmpty ? "Scan" : "Save the scan again", tint: note.tint, mark: "scan.list") }
            .buttonStyle(.plain)
            .disabled(adding)
            .accessibilityIdentifier("material.scan")
            // The pages are written after the camera has closed (audit finding 56).
            .fullScreenCover(isPresented: $scanning, onDismiss: keepScan) {
                DocumentScanner(onScanned: { images in
                    scanned = images
                    scanning = false
                }, onCancel: { scanning = false })
                .ignoresSafeArea()
            }
    }

    private func keepScan() {
        guard !scanned.isEmpty else { return }
        let pages = scanned
        adding = true
        Task {
            guard let file = await ScanWriter.pdf(of: pages) else {
                adding = false
                model.errorMessage = "The scan could not be saved. Check that there is room on this device." + Self.keepsScan
                return
            }
            scanned = []
            putScan(file)
        }
    }

    private static let keepsScan = " Press \u{201C}Save the scan again\u{201D} before you leave this project."

    private func putScan(_ file: URL) {
        add([file], named: ProjectFiles.scanName(at: Date())) { failed in
            unsavedScan = failed.first
            if !failed.isEmpty { model.errorMessage = (model.errorMessage ?? "The scan could not be saved.") + Self.keepsScan }
            if failed.isEmpty { try? FileManager.default.removeItem(at: file) }
        }
    }
    #endif

    private func addMindMap() {
        model.flushPendingEdits()
        guard let now = model.note(at: note.relativePath), let link = model.mindMapLink(for: now) else {
            model.errorMessage = "The mind map could not be added just now. Try again in a moment."
            return
        }
        guard model.addMaterial(title: "Mind map", address: link.absoluteString, toProjectAt: now.relativePath) else { return }
        openLink(link)
    }
}

/// A small full-colour capsule with a plus (or another mark) and white words.
private struct AddCapsule: View {
    let title: String
    let tint: Color
    var mark = "plus"

    var body: some View {
        HStack(spacing: 4) {
            MarkImage(mark, text: .footnote)
            Text(title).font(Txt.label.weight(.semibold))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .foregroundStyle(Color.white)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(tint.deep, in: Capsule())
        .contentShape(Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
    }
}

extension Material.Kind {
    /// The one mark of each kind, the same wherever a kind is shown.
    var markName: String {
        switch self {
        case .mindMap: return "material.map"
        case .file: return "material.file"
        case .page: return "material.page"
        case .mail: return "material.mail"
        case .other: return "material.other"
        }
    }
}

// MARK: - Add link

/// One link for the project's Material: paste it, name it if you like, Add.
private struct MaterialLinkSheet: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    let path: String
    let tint: Color
    @State private var link = ""
    @State private var name = ""
    /// Said on the sheet itself: an alert of the page behind could not come up over it.
    @State private var problem: String?
    @State private var added = false

    /// What is typed as an address. "www.…" is how people write a page's address.
    private var address: String {
        let typed = Material.cleanAddress(link)
        return typed.lowercased().hasPrefix("www.") ? "https://" + typed : typed
    }

    private var canAdd: Bool {
        guard let url = URL(string: address), MarkdownLinks.mayOpen(url) else { return false }
        if ["http", "https"].contains(url.scheme?.lowercased() ?? "") { return !(url.host ?? "").isEmpty }
        // "https:" alone, or any app's name with nothing after it, leads nowhere.
        return address.count > (url.scheme?.count ?? 0) + 1
    }

    private var hint: String {
        if address.isEmpty { return "Copy a link in any app, then press Paste." }
        if canAdd { return "Goes to \(Material.kind(ofAddress: address).title)" }
        if let url = URL(string: address), url.scheme != nil, !MarkdownLinks.mayOpen(url) {
            return "PARAGON cannot open this kind of link."
        }
        return "Not a whole link yet. A page's link starts with https://"
    }

    var body: some View {
        content
            .sheetChrome(title: "Add link", tint: tint, actionTitle: "Add", canAct: canAdd,
                         actionIdentifier: "material.link.add", cancel: { dismiss() }, act: add)
            #if os(iOS)
            .presentationDetents([.medium, .large])
            #endif
    }

    @ViewBuilder private var content: some View {
        #if os(iOS)
        // Scrolls, so nothing is cut at the largest text size.
        ScrollView { form.padding(14) }
        #else
        form.padding(20).frame(width: 420)
        #endif
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Link").font(Txt.label).foregroundStyle(Theme.soft)
            HStack(spacing: 8) {
                TextField("https://", text: $link)
                    .textFieldStyle(.roundedBorder)
                    .font(Txt.value)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    #endif
                    .accessibilityLabel("Link")
                    .accessibilityIdentifier("material.link.field")
                Button("Paste", action: paste)
                    .buttonStyle(.filled(tint))
                    .fixedSize()
                    .accessibilityIdentifier("material.link.paste")
            }
            Text(hint).font(Txt.label).foregroundStyle(Theme.soft)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("material.link.group")
            if let problem {
                Text(problem).font(Txt.label).foregroundStyle(Theme.attention)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("material.link.problem")
            }
            Text("Name (optional)").font(Txt.label).foregroundStyle(Theme.soft)
                .padding(.top, 6)
            TextField("Its own name when empty", text: $name)
                .textFieldStyle(.roundedBorder)
                .font(Txt.value)
                .accessibilityLabel("Name (optional)")
                .accessibilityIdentifier("material.link.name")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onChange(of: link) { _, _ in problem = nil }
    }

    private func paste() {
        #if os(macOS)
        let copied = NSPasteboard.general.string(forType: .string)
        #else
        let board = UIPasteboard.general
        let copied = board.hasURLs ? board.url?.absoluteString : board.string
        #endif
        let words = (copied ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !words.isEmpty else {
            problem = "There is no link to paste. Copy one first."
            return
        }
        // A link inside copied words ("Look at this: https://…") is taken out of them.
        let found = Material.line(text: words, url: nil).address
        link = found.isEmpty ? words.components(separatedBy: .newlines).first ?? words : found
        problem = nil
    }

    private func add() {
        // Once: a second tap of a double tap would say "Already in Material." over "Added".
        guard canAdd, !added else { return }
        added = true
        problem = nil
        defer { if problem != nil { added = false } }
        let before = model.errorMessage
        if model.addMaterial(title: name, address: address, toProjectAt: path) { return dismiss() }
        if let said = model.errorMessage, said != before {
            // Not written: the reason stays on the sheet, with the link and the name.
            model.errorMessage = before
            problem = said
        } else {
            // "Already in Material." was said.
            dismiss()
        }
    }
}
