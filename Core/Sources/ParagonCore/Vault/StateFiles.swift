import Foundation

/// What one of the vault's small bookkeeping files is, right now (build 414).
///
/// The saved searches, the tags made and not used yet, the "first" picks and the settings are
/// each one small JSON file in the state folder, written whole. Until build 414 a file that
/// was **not on this device yet** read exactly like a file that was never made — as an empty
/// list — and the next change wrote that empty list, plus the one new row, over what the
/// other device had saved. A note has never been read that way (build 95, build 261); these
/// files now follow the same rule.
public enum StateFileRead<Value> {
    /// No file and no placeholder: nothing was ever saved. A change starts from nothing.
    case none
    /// The file is there but its contents are still with iCloud. iCloud has been asked for
    /// it. **Nothing may be written over it.**
    case coming
    /// Here, and read.
    case value(Value)
    /// Here, and it cannot be read or is not what it should be. There is nothing to protect:
    /// a change starts from nothing, as it always did.
    case unreadable

    /// What a screen shows: the value, or nothing.
    public var shown: Value? {
        if case .value(let value) = self { return value }
        return nil
    }

    public var isComing: Bool {
        if case .coming = self { return true }
        return false
    }
}

public extension Vault {
    /// Whether a file's contents are with iCloud and not on this device: a placeholder beside
    /// where it belongs, or the file marked "not downloaded". Metadata only — never waits.
    static func contentsNotHere(_ url: URL) -> Bool {
        let fm = FileManager.default
        if fm.fileExists(atPath: CloudFiles.placeholderURL(for: url).path) { return true }
        guard fm.fileExists(atPath: url.path) else { return false }
        // `isDataless`: an online-only file of Dropbox or another file provider.
        return CloudFiles.presence(of: url) == .away || CloudFiles.isDataless(url)
    }

    /// Reads one small JSON file of the state folder **without ever waiting for iCloud**: a
    /// file whose contents are not here is `.coming`, and iCloud is asked for it.
    func readStateFile<Value: Decodable>(_ url: URL, as type: Value.Type,
                                         decoder: JSONDecoder = JSONDecoder()) -> StateFileRead<Value> {
        if Vault.contentsNotHere(url) {
            CloudFiles.startDownload(url)
            return .coming
        }
        guard FileManager.default.fileExists(atPath: url.path) else { return .none }
        guard let data = try? Data(contentsOf: url),
              let value = try? decoder.decode(type, from: data) else { return .unreadable }
        return .value(value)
    }

    /// The same, for a change: the list to change, or nil to start from nothing. Throws
    /// `listNotHereYet` while the file is still coming, so the caller writes nothing.
    func stateFileForChange<Value: Decodable>(_ url: URL, as type: Value.Type, called name: String,
                                              decoder: JSONDecoder = JSONDecoder()) throws -> Value? {
        try stopIfHeld()
        switch readStateFile(url, as: type, decoder: decoder) {
        case .coming: throw VaultError.listNotHereYet(name)
        case .value(let value):
            // An older copy is here and iCloud holds a newer one: what would be written is
            // the old list plus this change, over the newer list that is on its way.
            if CloudFiles.presence(of: url) == .stale {
                CloudFiles.startDownload(url)
                throw VaultError.listNotHereYet(name)
            }
            return value
        case .none: return nil
        case .unreadable:
            // Here, but not readable as what it should be — damaged, or written by a newer
            // PARAGON. The change starts from nothing, as it always did; the file is set
            // aside first, so nothing is destroyed ("set aside, never delete").
            let aside = url.deletingLastPathComponent()
                .appendingPathComponent("\(url.lastPathComponent).unreadable-\(Int(Date().timeIntervalSince1970))")
            try? FileManager.default.copyItem(at: url, to: aside)
            return nil
        }
    }

    /// A text file's words when they are on this device, nil otherwise — **never a wait**
    /// (build 414). A file still with iCloud is asked for. For reads that run with every
    /// re-read of the vault, on the main thread: the snippets and the list of templates.
    func textIfHere(_ url: URL) -> String? {
        if Vault.contentsNotHere(url) {
            CloudFiles.startDownload(url)
            return nil
        }
        return try? String(contentsOf: url, encoding: .utf8)
    }

    /// The small files every device shares. `downloadCloudFiles()` leaves the state folder
    /// alone (backups and deleted notes are no business of a phone that never opens them), so
    /// until build 414 nothing ever asked iCloud for these.
    var sharedStateFiles: [URL] {
        [configURL,
         stateFolderURL.appendingPathComponent("searches.json"),
         stateFolderURL.appendingPathComponent("tags.json"),
         stateFolderURL.appendingPathComponent("first.json")]
    }

    /// Asks iCloud for the shared small files that are not on this device. Never waits.
    /// Returns the names asked for.
    @discardableResult
    func fetchStateFiles() -> [String] {
        var asked: [String] = []
        for url in sharedStateFiles where Vault.contentsNotHere(url) {
            CloudFiles.startDownload(url)
            asked.append(url.lastPathComponent)
        }
        return asked
    }
}
