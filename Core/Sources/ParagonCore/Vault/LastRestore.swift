import Foundation

/// The mark a restore leaves for the Reminders sync (`.ams-para/restored.json`).
///
/// After a restore the notes are older than what the devices remember of their last sync, or
/// their memory is older than Reminders. Read the ordinary way, a task that came back would be
/// cancelled again because its reminder is gone. So until each device has finished one full
/// sync after the restore, the notes win there: see `SyncEngine.sync`. A file and not a setting
/// of the app, so it holds after the app was closed and reaches the other devices.
public struct LastRestore: Codable, Equatable, Sendable {
    /// Another one for each restore. `SyncState.settledRestore` holds the one a device is done with.
    public var id: String
    public var at: Date
    /// The device that restored.
    public var deviceID: String?

    public init(id: String = UUID().uuidString, at: Date, deviceID: String?) {
        self.id = id
        self.at = at
        self.deviceID = deviceID
    }

    /// Whether this device still has to take the restored notes over. A device that has never
    /// synced has nothing old to forget, unless it is the one that restored. The others need the
    /// mark for a day only: after that they find the new reminders by their own marks, and a
    /// device that was away for weeks must not undo what was ticked since.
    func isOpen(for state: SyncState, deviceID: String, now: Date) -> Bool {
        guard state.settledRestore != id else { return false }
        if self.deviceID == deviceID { return true }
        guard now.timeIntervalSince(at) <= 86_400 else { return false }
        return !state.links.isEmpty || state.lastRun != nil
    }

    /// One full sync is behind this device. With notes still coming from iCloud it was not a
    /// full one, but a note that never comes does not keep this open for more than a day.
    func isSettled(notesWaiting: Int, now: Date) -> Bool {
        notesWaiting == 0 || now.timeIntervalSince(at) > 86_400
    }
}

public extension Vault {
    static let lastRestoreFileName = "restored.json"
    internal var lastRestoreURL: URL { stateFolderURL.appendingPathComponent(Self.lastRestoreFileName) }

    /// The last restore of this folder, if there was one. Never waits for iCloud.
    func lastRestore() -> StateFileRead<LastRestore> {
        readStateFile(lastRestoreURL, as: LastRestore.self)
    }

    internal func noteRestore(_ restore: LastRestore) throws {
        try FileManager.default.createDirectory(at: stateFolderURL, withIntermediateDirectories: true)
        try JSONEncoder().encode(restore).write(to: lastRestoreURL, options: .atomic)
    }

    /// This device's sync memory could not be put back with the notes: the one that is here is
    /// newer than they are, so it is set aside and the next sync starts without one.
    internal func setSyncMemoryAside(deviceID: String, now: Date) {
        let url = syncStateURL(deviceID: deviceID)
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        let aside = stateFolderURL.appendingPathComponent("\(url.lastPathComponent).before-restore-\(Int(now.timeIntervalSince1970))")
        try? FileManager.default.moveItem(at: url, to: aside)
    }
}
