import Foundation
import ParagonCore
#if os(iOS)
import BackgroundTasks

/// Build 426: asks iOS to start PARAGON for a moment, so ticks made on a widget are written
/// although PARAGON is closed. In the app and in the widgets: the app asks when it is left, the
/// widget at each tick. Asking again replaces the asking before.
enum WidgetCatchUpAsk {
    @discardableResult
    static func ask(waiting: Int, justRan: Bool = false) -> Bool {
        let request = BGAppRefreshTaskRequest(identifier: WidgetCatchUp.taskID)
        request.earliestBeginDate = Date().addingTimeInterval(WidgetCatchUp.earliest(waiting: waiting, justRan: justRan))
        // Refused when he has switched Background App Refresh off, and on a simulator.
        do { try BGTaskScheduler.shared.submit(request); return true } catch { return false }
    }
}
#endif
