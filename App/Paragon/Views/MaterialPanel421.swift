import SwiftUI
import UniformTypeIdentifiers
import ParagonCore
#if os(iOS)
import UIKit
#else
import AppKit
#endif

/// SwiftUI has a type of the same name (its see-through backgrounds). In this app `Material` is
/// the project's; a name of the app's own wins over both imports, in every file.
typealias Material = ParagonCore.Material

/// Build 421: the **Material** panel on a project's page. It shows the lines of the project's
/// `## Material` section (`Material`, in the Core) in groups, opens each with one tap, and adds
/// more. Nothing is kept here: the note's own lines are the only list.
struct MaterialPanel: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    let note: Note
    /// Where the note was before, so a file still opens after the project was moved (build 420).
    let places: LinkPlaces?
    /// Opens a picture or a PDF of the notes folder, the way the note's text does.
    let openFile: (String) -> Void

    @AppStorage("materialFolded") private var folded = false
    @State private var addingLink = false
    @State private var choosingFiles = false
    /// Read from Seedboard's ability file when the panel appears and when the app comes back.
    @State private var offersMindMap = false

    var body: some View {
        let groups = Material.groups(in: note)
        let count = groups.reduce(0) { $0 + $1.lines.count }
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
                        }
                    }
                    if !groups.isEmpty && !note.isOnlyForReading {
                        Text(Self.removeHint).font(Txt.label).foregroundStyle(Theme.soft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !note.isOnlyForReading { addButtons }
                }
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("material.open")
            }
        }
        // A fold kept in the settings carries no movement by itself (build 318).
        .animation(Motion.fold, value: folded)
        .task(id: scenePhase) { offersMindMap = model.seedboardOpensProjectMaps }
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
            if !note.isOnlyForReading {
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

    private func open(_ line: Material.Line) {
        if let url = line.url { return openLink(url) }
        guard URL(string: line.address)?.scheme == nil else {
            model.errorMessage = "PARAGON cannot open this kind of link:\n\n\(line.address)"
            return
        }
        // The address is read by the same code as a picture or PDF line of the note, so a file
        // is also found from the places the project had before.
        guard let file = SharedFiles.attachment(inLine: "![file](\(line.address))",
                                                notePath: note.relativePath, places: places)?.path,
              let root = model.vault?.rootURL else {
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
            Button { addingLink = true } label: { AddCapsule(title: "Add link", tint: note.tint) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("material.add.link")
                .sheet(isPresented: $addingLink) {
                    MaterialLinkSheet(path: note.relativePath, tint: note.tint)
                        .environmentObject(model)
                }
            Button { choosingFiles = true } label: { AddCapsule(title: "Add file", tint: note.tint) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("material.add.file")
                .fileImporter(isPresented: $choosingFiles, allowedContentTypes: [.png, .jpeg, .heic, .gif, .pdf],
                              allowsMultipleSelection: true) { result in
                    switch result {
                    case .success(let urls):
                        model.addMaterialFiles(urls, toProjectAt: note.relativePath)
                    case .failure(let error):
                        model.errorMessage = "The file could not be read. (\(error.localizedDescription))"
                    }
                }
            if offersMindMap {
                Button(action: addMindMap) { AddCapsule(title: "Add mind map", tint: note.tint) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("material.add.map")
            }
        }
        .padding(.top, 2)
    }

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

/// A small full-colour capsule with a plus and white words.
private struct AddCapsule: View {
    let title: String
    let tint: Color

    var body: some View {
        HStack(spacing: 4) {
            MarkImage("plus", text: .footnote)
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

// MARK: - Add file

extension AppModel {
    /// Copies pictures and PDFs into the notes folder (Pictures, Attachments), as a dropped or
    /// shared file is, and adds one line for each to the project's Material, in one save. The
    /// originals stay where they are; a file that is there is never written over. When the
    /// project cannot be saved the copies are taken out again.
    func addMaterialFiles(_ urls: [URL], toProjectAt path: String) {
        guard !urls.isEmpty else { return }
        flushPendingEdits()
        guard let vault, var note = note(at: path) else {
            errorMessage = "The project is not here just now. No file was added."
            return
        }
        var problems: [String] = []
        var copies: [URL] = []
        for url in urls.prefix(SharedFiles.maxItems) {
            let original = url.lastPathComponent
            guard SharedFiles.accepts(original) else {
                problems.append("\u{201C}\(original)\u{201D} was not added: only pictures (PNG, JPEG, HEIC, GIF) and PDFs can be added.")
                continue
            }
            do {
                let copy = try Self.copyIntoNotes(url, root: vault.rootURL)
                copies.append(copy)
                // The file's own name, not the plain "Picture": it is what the panel shows.
                let words = SharedFiles.isPDF(original) ? "" : (copy.lastPathComponent as NSString).deletingPathExtension
                let link = SharedFiles.link(toFile: copy.lastPathComponent, fromNote: note.relativePath, words: words)
                let address = link.range(of: "](", options: .backwards).map { String(link[$0.upperBound...].dropLast()) } ?? ""
                Material.add(line: "- " + link, address: Material.cleanAddress(address), to: &note)
            } catch {
                problems.append("\u{201C}\(original)\u{201D} could not be saved. Check that your notes folder is reachable and try again. (\(error.localizedDescription))")
            }
        }
        if urls.count > SharedFiles.maxItems {
            problems.append("Only the first \(SharedFiles.maxItems) files were taken. Add the other \(urls.count - SharedFiles.maxItems) in a second go.")
        }
        if !copies.isEmpty {
            note = note.withProjectIDWritten(taking: index.idToWrite(for: note))
            if saveSettling(note) {
                flash(copies.count == 1 ? "Added to Material." : "\(copies.count) files added to Material.")
            } else {
                for copy in copies { try? FileManager.default.removeItem(at: copy) }
                // `save` has said why; the files are named so he knows what to add again.
                let names = urls.prefix(SharedFiles.maxItems).map(\.lastPathComponent).joined(separator: ", ")
                problems = [errorMessage, "Not added: \(names)"].compactMap { $0 }
            }
        }
        if !problems.isEmpty { errorMessage = problems.joined(separator: "\n\n") }
    }

    /// One file into its folder under a free name. `copyItem` refuses a name that is taken, so a
    /// file that arrived since the listing (iCloud) is never written over: the next name is tried.
    private static func copyIntoNotes(_ source: URL, root: URL) throws -> URL {
        let reading = source.startAccessingSecurityScopedResource()
        defer { if reading { source.stopAccessingSecurityScopedResource() } }
        let fm = FileManager.default
        let folder = root.appendingPathComponent(SharedFiles.folder(for: source.lastPathComponent), isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        var taken = SharedFiles.takenNames(in: (try? fm.contentsOfDirectory(atPath: folder.path)) ?? [])
        var lastError: Error = CocoaError(.fileWriteFileExists)
        for _ in 0..<5 {
            let name = SharedFiles.freeName(for: SharedFiles.safeName(source.lastPathComponent), taken: taken)
            let target = folder.appendingPathComponent(name)
            do {
                try fm.copyItem(at: source, to: target)
                return target
            } catch {
                lastError = error
                guard fm.fileExists(atPath: target.path), fm.fileExists(atPath: source.path) else { throw error }
                taken.insert(name)
            }
        }
        throw lastError
    }
}
