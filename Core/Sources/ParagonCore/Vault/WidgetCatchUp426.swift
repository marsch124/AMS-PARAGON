import Foundation

/// Build 426 (OUT-3): ticks made on a widget are written while PARAGON is closed. iOS starts
/// PARAGON for some seconds, at a moment it picks itself. What is done in those seconds, and
/// when iOS is asked again, is decided here; the app only carries it out.
public enum WidgetCatchUp {
    /// The name iOS knows the job by. Also in the app's Info.plist (`project.yml`).
    public static let taskID = "com.schabbauer.AMSPara.widget-ticks"
    /// iOS gives about thirty seconds. Later than this no sync is begun.
    public static let longestWait: TimeInterval = 15

    public enum Step: Equatable, Sendable { case wait, sync, end }

    /// - `made`: at least one tick is in its note now. `ready`: the folder is open and the few
    ///   seconds after a start are over. `waiting`: ticks still in the queue.
    /// - `mayWait`: false when nothing can change by waiting (no ticks were there at all).
    public static func step(ready: Bool, waiting: Int, made: Bool, waited: TimeInterval, syncRunning: Bool,
                            syncAllowed: Bool, wantsAnother: Bool, runsDone: Int, inFront: Bool) -> Step {
        // Opened by him meanwhile: everything goes its usual way.
        if inFront { return .end }
        if syncRunning { return .wait }
        if waited < longestWait, !ready || (waiting > 0 && !made) { return .wait }
        guard ready, made, syncAllowed else { return .end }
        if runsDone == 0 { return .sync }
        // A repeating task's next copy gets its reminder in the second run.
        return runsDone == 1 && wantsAnother ? .sync : .end
    }

    /// How long iOS is asked to wait at least. Sooner when a tick waits to be written.
    public static func earliest(waiting: Int, justRan: Bool) -> TimeInterval {
        guard waiting > 0 else { return 15 * 60 }
        return justRan ? 5 * 60 : 60
    }
}
