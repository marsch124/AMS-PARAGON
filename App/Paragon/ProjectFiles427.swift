import SwiftUI
import ParagonCore
#if os(iOS)
import UIKit
#else
import AppKit
#endif

/// Build 427: what the Material panel asks the model to do with the project's own folder
/// (`ProjectFiles`, in the Core).
extension AppModel {
    /// The project's folder, settled and written into the project at its first use. Nil when it
    /// could not be written; the error says why.
    func settledFilesPlace(forProjectAt path: String) -> String? {
        flushPendingEdits()
        guard let vault, var note = note(at: path) else {
            errorMessage = "The project is not here just now. Try again in a moment."
            return nil
        }
        if let place = note.projectFilesPlace { return place }
        // A newer version of the project is on its way: it may name the folder already.
        do { try vault.stopWhileNewerCopyComes(path) } catch {
            errorMessage = "A newer version of this project is coming from iCloud. Try again in a moment."
            return nil
        }
        guard let place = vault.projectFilesPlace(for: note, among: notes) else {
            errorMessage = "This project has a line \u{201C}files:\u{201D} of your own at its top. PARAGON uses that line for the project\u{2019}s folder. Give yours another name, then try again."
            return nil
        }
        note = note.withProjectIDWritten(taking: index.idToWrite(for: note)).withProjectFilesPlace(place)
        return saveSettling(note) ? place : nil
    }

    /// Copies files of any kind into the project's folder, away from the main thread: a film may
    /// take a minute. The originals stay where they are. `done` gets the files that are not in.
    func addProjectFiles(_ urls: [URL], named name: String? = nil, toProjectAt path: String,
                         done: @escaping (_ failed: [URL]) -> Void) {
        guard !urls.isEmpty, let root = vault?.rootURL, let place = settledFilesPlace(forProjectAt: path) else { return done(urls) }
        #if os(iOS)
        // Leaving PARAGON gives the copy some more seconds. One that is cut off all the same
        // leaves nothing that looks like the file (`ProjectFiles.add`).
        var pass = UIBackgroundTaskIdentifier.invalid
        pass = UIApplication.shared.beginBackgroundTask { UIApplication.shared.endBackgroundTask(pass); pass = .invalid }
        #endif
        Task { @MainActor in
            let problems: [(url: URL, words: String)] = await Self.awayFromMain {
                urls.compactMap { url -> (url: URL, words: String)? in
                    let reading = url.startAccessingSecurityScopedResource()
                    defer { if reading { url.stopAccessingSecurityScopedResource() } }
                    do {
                        _ = try ProjectFiles.add(url, named: name, to: place, root: root)
                        return nil
                    } catch {
                        return (url, "\u{201C}\(name ?? url.lastPathComponent)\u{201D} was not added. (\(error.localizedDescription))")
                    }
                }
            }
            let added = urls.count - problems.count
            if added > 0 { flash(added == 1 ? "Added to the project\u{2019}s folder." : "\(added) files added to the project\u{2019}s folder.") }
            if !problems.isEmpty { errorMessage = problems.map(\.words).joined(separator: "\n\n") }
            done(problems.map(\.url))
            #if os(iOS)
            if pass != .invalid { UIApplication.shared.endBackgroundTask(pass) }
            #endif
        }
    }

    /// Opens the project's folder in Finder or Files; made now when it is not there yet.
    func openProjectFolder(ofProjectAt path: String) {
        guard let root = vault?.rootURL, let place = settledFilesPlace(forProjectAt: path) else { return }
        let folder = root.appendingPathComponent(place, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        } catch {
            errorMessage = "The project\u{2019}s folder could not be made. (\(error.localizedDescription))"
            return
        }
        showFolder(folder)
    }

    func showFolder(_ folder: URL) {
        #if os(macOS)
        if !NSWorkspace.shared.open(folder) { errorMessage = "Finder could not open the folder." }
        #else
        var parts = URLComponents(url: folder, resolvingAgainstBaseURL: false)
        parts?.scheme = "shareddocuments"
        guard let url = parts?.url else { return }
        UIApplication.shared.open(url) { [weak self] ok in
            if !ok { self?.errorMessage = "The Files app could not open the folder. You find it there under your notes folder, \u{201C}\(ProjectFiles.rootFolder)\u{201D}." }
        }
        #endif
    }

    /// Takes a file out of the project's folder, into the Trash, with the line that named it.
    /// True when it is gone from the folder.
    @discardableResult
    func removeProjectFile(_ item: ProjectFiles.Item, line: Material.Line?, fromProjectAt path: String) -> Bool {
        guard let root = vault?.rootURL else { return false }
        let url = root.appendingPathComponent(item.path)
        do {
            try FileManager.default.trashItem(at: url, resultingItemURL: nil)
        } catch {
            guard CloudFiles.exists(url) else { return true }
            errorMessage = "\u{201C}\(item.name)\u{201D} could not be removed here. Press Open folder and remove it there. (\(error.localizedDescription))"
            return false
        }
        if let line {
            flushPendingEdits()
            if var note = note(at: path), Material.remove(line, from: &note) != nil { saveSettling(note) }
        }
        #if os(macOS)
        flash("\u{201C}\(item.name)\u{201D} is in the Trash.")
        #else
        flash("\u{201C}\(item.name)\u{201D} is in Recently Deleted, in Files.")
        #endif
        return true
    }

    /// Blocking file work on a thread of its own, the answer handed back.
    nonisolated static func awayFromMain<T: Sendable>(_ work: @escaping @Sendable () -> T) async -> T {
        await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async { continuation.resume(returning: work()) }
        }
    }
}

#if os(iOS)
/// The scanned pages as one PDF, in a file to be copied into the project's folder.
enum ScanWriter {
    /// Each page as a JPEG of its own, longest side as long as an A4 page. Nil when it could
    /// not be written.
    static func pdf(of pages: [UIImage]) async -> URL? {
        await AppModel.awayFromMain { () -> URL? in
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("scan-\(UUID().uuidString).pdf")
            let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 595, height: 842))
            do {
                try renderer.writePDF(to: url) { context in
                    for page in pages {
                        autoreleasepool {
                            let scale = 842 / max(page.size.width, page.size.height, 1)
                            let box = CGRect(x: 0, y: 0, width: page.size.width * scale, height: page.size.height * scale)
                            context.beginPage(withBounds: box, pageInfo: [:])
                            let small = page.jpegData(compressionQuality: 0.7).flatMap(UIImage.init(data:)) ?? page
                            small.draw(in: box)
                        }
                    }
                }
                return url
            } catch {
                try? FileManager.default.removeItem(at: url)
                return nil
            }
        }
    }
}
#endif
