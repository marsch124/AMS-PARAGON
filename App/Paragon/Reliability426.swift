import Foundation
import EventKit
import ParagonCore
#if os(iOS)
import BackgroundTasks
import UIKit
#endif

// Build 426: two versions of a note put together, and widget ticks written while PARAGON is closed.

extension AppModel {
    /// Called with every folder that opens, before a note is read: from here on this device
    /// writes down which text each save was made from (`NoteWriteLog`). The texts themselves
    /// stay on this device, one place per folder.
    static func keepNoteWrites(for vault: Vault, deviceID: String) {
        guard var base = try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                      appropriateFor: nil, create: true) else { return }
        #if DEBUG
        if TestVault.isWanted { base = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true) }
        #endif
        let folder = vault.rootURL.standardizedFileURL.path
        let mark = String(folder.utf8.reduce(UInt64(14_695_981_039_346_656_037)) { ($0 ^ UInt64($1)) &* 1_099_511_628_211 }, radix: 16)
        let home = base.appendingPathComponent("AMS PARA", isDirectory: true)
        NoteWriteLog.use(deviceID: deviceID, root: vault.rootURL,
                         localFolder: home.appendingPathComponent("note-bases-\(mark)", isDirectory: true))
        // Old texts go, also those kept for a folder that is no longer used.
        DispatchQueue.global(qos: .utility).async {
            for place in (try? FileManager.default.contentsOfDirectory(at: home, includingPropertiesForKeys: nil)) ?? []
            where place.lastPathComponent.hasPrefix("note-bases-") { NoteWriteLog.clearOldTexts(in: place) }
        }
    }

    // MARK: What could not be said with nobody looking

    private static let sayLaterKey = "widgetTicksToSay"

    /// A tick that could not be made is said once. Written in the background nobody would see
    /// it, so it is kept until PARAGON is in front.
    func sayOrKeep(_ message: String, seconds: Double) {
        #if os(iOS)
        if UIApplication.shared.applicationState == .background {
            UserDefaults.standard.set(message, forKey: Self.sayLaterKey)
            return
        }
        #endif
        flash(message, seconds: seconds)
    }

    func sayWhatWasKept() {
        guard let message = UserDefaults.standard.string(forKey: Self.sayLaterKey) else { return }
        UserDefaults.standard.removeObject(forKey: Self.sayLaterKey)
        flash(message, seconds: 10)
    }
}

#if os(iOS)
/// The job iOS starts by itself (`WidgetCatchUp`).
enum WidgetCatchUpJob {
    private static let lastRunKey = "widgetCatchUpLastRun"
    static var lastRun: Date? { UserDefaults.standard.object(forKey: lastRunKey) as? Date }

    /// Once, before launch is over: iOS ends an app that registers later or twice.
    static func register() {
        // `@Sendable`: iOS may call these on a thread of its own, so they must belong to none.
        BGTaskScheduler.shared.register(forTaskWithIdentifier: WidgetCatchUp.taskID, using: .main) { @Sendable task in
            let end = JobEnd(task)
            task.expirationHandler = { @Sendable in
                end.stop.stop()
                DispatchQueue.main.async {
                    MainActor.assumeIsolated { AppModel.shared.backgroundTimeIsOver() }
                    end.finish(false)
                }
            }
            DispatchQueue.main.async {
                MainActor.assumeIsolated { run(end) }
            }
        }
    }

    @MainActor private static func run(_ end: JobEnd) {
        Task { @MainActor in
            UserDefaults.standard.set(Date(), forKey: lastRunKey)
            let waiting = pending()
            // Asked again first, so a job that is cut off does not end the row.
            WidgetCatchUpAsk.ask(waiting: waiting, justRan: true)
            guard waiting > 0 else { return end.finish(true) }
            let all = await catchUp { end.stop.mayGoOn }
            WidgetCatchUpAsk.ask(waiting: pending(), justRan: true)
            end.finish(all)
        }
    }

    @MainActor static func pending() -> Int {
        AppModel.widgetContainerURL.map { WidgetTickQueue(container: $0).pending().count } ?? 0
    }

    /// Writes the waiting ticks into their notes, the way PARAGON does when it is opened, then
    /// one quiet Reminders sync, so a task that is done does not ring. True when nothing waits.
    @MainActor static func catchUp(mayGoOn: () -> Bool) async -> Bool {
        let began = Date(), before = pending()
        let model = AppModel.shared
        // Notes that are open already: iCloud is asked first and the notes are looked at again,
        // as on every return. A folder that opens just now does this by itself.
        if model.vault != nil, !model.frontPausePending { model.drainOutboxAtFront(awayFor: .infinity, lookFirst: true) }
        defer { model.noteWentAway() }
        var runs = 0
        while mayGoOn() {
            let left = pending()
            switch WidgetCatchUp.step(ready: model.vault != nil && !model.frontPausePending, waiting: left,
                                      made: left < before, waited: Date().timeIntervalSince(began),
                                      syncRunning: model.isSyncing, syncAllowed: model.quietSyncIsAllowed,
                                      wantsAnother: model.aChangeWaitsForSync, runsDone: runs,
                                      inFront: UIApplication.shared.applicationState == .active) {
            case .wait: try? await Task.sleep(for: .milliseconds(300))
            case .sync:
                runs += 1
                await model.syncNow(quietly: true, afterChange: true)
            case .end: return pending() == 0
            }
        }
        return false
    }

    /// Said in Settings: whether iOS lets PARAGON do this at all.
    @MainActor static var isAllowed: Bool { UIApplication.shared.backgroundRefreshStatus == .available }

    /// iOS is told "done" exactly once, whichever comes first.
    private final class JobEnd: @unchecked Sendable {
        let stop = SyncStopFlag()
        private let lock = NSLock()
        private var task: BGTask?
        init(_ task: BGTask) { self.task = task }
        func finish(_ good: Bool) {
            lock.lock()
            let one = task
            task = nil
            lock.unlock()
            one?.setTaskCompleted(success: good)
        }
    }
}
#endif

#if DEBUG && os(iOS)
extension WidgetCatchUpJob {
    /// A simulator has no background jobs. With `PARAGON_CATCH_UP=1` the same work runs five
    /// seconds after PARAGON was left, so it can be tried with the test notes.
    @MainActor static func tryOnLeaving() {
        guard TestVault.isWanted, ProcessInfo.processInfo.environment["PARAGON_CATCH_UP"] == "1" else { return }
        let time = UIApplication.shared.beginBackgroundTask(withName: "Try the widget job", expirationHandler: nil)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(5))
            let all = await catchUp { true }
            NSLog("%@", "CATCH-UP: all written \(all), waiting \(pending())")
            UIApplication.shared.endBackgroundTask(time)
        }
    }
}
#endif
