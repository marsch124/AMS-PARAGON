import Foundation
import ParagonCore

/// Watches the vault's files in iCloud and says when something arrives.
///
/// Until build 106 the app found out that a note had come down by re-reading the vault every
/// ten seconds, because a file materialising does not change its modification date and nothing
/// else would notice. This is the way macOS means it to be done: a metadata query over the
/// vault's folder reports what iCloud is doing with each file, so the app is told rather than
/// asking. The poll stays as a backstop — a query that never reports (an external folder iCloud
/// declines to index, an old system) must not leave the app blind, and it is cheap.
@MainActor
final class CloudWatcher {
    /// Called when iCloud has changed something in the vault: a file downloaded, added or gone.
    var onChange: (() -> Void)?

    private var query: NSMetadataQuery?
    private var observers: [NSObjectProtocol] = []
    private var lastReport: Date?
    /// Audit finding 31: whether iCloud has given its first full report on the folder, and when
    /// it last said anything at all. Reports held back by `quietFor` count too.
    private(set) var hasGathered = false
    private(set) var lastHeard: Date?

    /// Reports no more often than this: a download of many files fires an update per file, and
    /// each report costs a re-read of the vault.
    private static let quietFor: TimeInterval = 2

    func watch(_ root: URL) {
        stop()
        let query = NSMetadataQuery()
        // The vault is a folder the user chose, not the app's own iCloud container, so it is an
        // "external" ubiquitous document as far as the system is concerned.
        query.searchScopes = [NSMetadataQueryAccessibleUbiquitousExternalDocumentsScope,
                              NSMetadataQueryUbiquitousDocumentsScope]
        query.predicate = NSPredicate(format: "%K BEGINSWITH %@", NSMetadataItemPathKey, root.path)
        query.valueListAttributes = [NSMetadataUbiquitousItemDownloadingStatusKey,
                                     NSMetadataUbiquitousItemPercentDownloadedKey]
        for name in [Notification.Name.NSMetadataQueryDidFinishGathering,
                     Notification.Name.NSMetadataQueryDidUpdate] {
            let observer = NotificationCenter.default.addObserver(forName: name, object: query,
                                                                 queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    if name == .NSMetadataQueryDidFinishGathering { self?.hasGathered = true }
                    self?.lastHeard = Date()
                    self?.report()
                }
            }
            observers.append(observer)
        }
        self.query = query
        query.start()
    }

    func stop() {
        query?.stop()
        query = nil
        observers.forEach(NotificationCenter.default.removeObserver)
        observers = []
        lastReport = nil
        hasGathered = false
        lastHeard = nil
    }

    private func report() {
        if let last = lastReport, Date().timeIntervalSince(last) < Self.quietFor { return }
        lastReport = Date()
        onChange?()
    }

}

/// Build 412: tells, a second after the last change, that a file came, went or was replaced in
/// one folder — the small folder where each device writes its build (`.ams-para/devices`). The
/// Devices line in Settings › Safety check then reads again by itself; before, it waited for
/// the page to be opened again or for up to five minutes. Only watches: nothing is written.
/// `onChange(true)`: the folder itself was removed or renamed, so the caller watches anew.
@MainActor
final class FolderWatcher {
    var onChange: ((Bool) -> Void)?
    private var source: DispatchSourceFileSystemObject?
    private var pending: Task<Void, Never>?
    private var gone = false
    var isWatching: Bool { source != nil }

    func watch(_ folder: URL) {
        stop()
        let descriptor = open(folder.path, O_EVTONLY)
        guard descriptor >= 0 else { return }
        let source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: descriptor, eventMask: [.write, .rename, .delete, .extend, .attrib, .link], queue: .main)
        source.setEventHandler { [weak self, weak source] in
            let flags = source?.data ?? []
            MainActor.assumeIsolated {
                if !flags.isDisjoint(with: [.delete, .rename]) { self?.gone = true }
                self?.changed()
            }
        }
        source.setCancelHandler { close(descriptor) }
        source.resume()
        self.source = source
    }

    func stop() {
        source?.cancel()
        source = nil
        pending?.cancel()
        pending = nil
        gone = false
    }

    private func changed() {
        pending?.cancel()
        pending = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            guard !Task.isCancelled, let self else { return }
            let gone = self.gone
            self.gone = false
            self.onChange?(gone)
        }
    }
}
