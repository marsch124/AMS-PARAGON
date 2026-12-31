import SwiftUI
import ParagonCore
#if os(iOS)
import UIKit
#else
import AppKit
#endif

/// Build 429: a Pomodoro from a task, in AMS PomoTimer (`Pomodoro`, in the Core), and its time
/// back under **Worked**.
extension AppModel {
    private var groupFolder: URL { Self.outboxURL.deletingLastPathComponent() }

    /// Looked at each time PARAGON comes to the front, not in every row of a list: PomoTimer is
    /// on this device, and new enough to take a task and give its time back.
    func lookForPomoTimer() {
        let there = pomoTimerIsThere()
        if there != pomoTimerThere { pomoTimerThere = there }
    }

    private func pomoTimerIsThere() -> Bool {
        guard Pomodoro.canStart(Abilities.read(named: Abilities.pomoTimerFile, inGroup: groupFolder)) else { return false }
        #if DEBUG
        if TestVault.wantsPomodoroSample { return true }
        #endif
        // The file stays when an app is removed, so the system is asked as well.
        guard let link = URL(string: Pomodoro.scheme + "://") else { return false }
        #if os(macOS)
        return NSWorkspace.shared.urlForApplication(toOpen: link) != nil
        #else
        return UIApplication.shared.canOpenURL(link)
        #endif
    }

    /// The same tasks the clock is offered for: open, and never in a Work note.
    func canStartPomodoro(on ref: TaskRef) -> Bool { pomoTimerThere && canFocus(on: ref) }

    /// **Start a Pomodoro.** While PARAGON's own clock is on, a question comes first
    /// (`ContentView`): two clocks on one stretch of work are never started without his yes.
    func startPomodoro(on ref: TaskRef) {
        guard canStartPomodoro(on: ref) else { return }
        if focus != nil { pomodoroWaiting = ref } else { openPomoTimer(with: ref) }
    }

    /// "Stop it, start the Pomodoro": the clock's time is written first. When that fails the
    /// clock is kept, the reason is shown, and nothing is started.
    func startWaitingPomodoro() {
        guard let ref = pomodoroWaiting else { return }
        pomodoroWaiting = nil
        // Ticked, moved or renamed while the question was open.
        guard let note = note(at: ref.notePath) ?? index.note(nowAt: ref.notePath),
              let task = note.tasks.first(where: { $0.id == ref.task.id && $0.title == ref.task.title && !$0.isDone }) else {
            flash("\u{201C}\(Pomodoro.words(of: ref.task))\u{201D} is no longer open, so nothing was changed.")
            return
        }
        guard stopClockForPomodoro() else { return }
        openPomoTimer(with: TaskRef(notePath: note.relativePath, noteTitle: note.displayTitle, task: task))
    }

    private func openPomoTimer(with ref: TaskRef) {
        let home = note(at: ref.notePath) ?? index.note(nowAt: ref.notePath)
        guard let link = Pomodoro.link(for: ref.task, home: home, projectID: home.flatMap { index.projectID(of: $0) }) else { return }
        #if DEBUG
        if TestVault.wantsPomodoroSample { flash("Opens PomoTimer: \(Pomodoro.words(of: ref.task))", seconds: 8); return }
        #endif
        let failed = "PomoTimer could not be opened, so no Pomodoro was started."
        #if os(macOS)
        if !NSWorkspace.shared.open(link) { errorMessage = failed }
        #else
        UIApplication.shared.open(link) { [weak self] opened in
            if !opened { Task { @MainActor in self?.errorMessage = failed } }
        }
        #endif
    }

    /// The time of the sessions kept in PomoTimer on this device, written under **Worked**. Runs
    /// at the end of each look at the waiting list. A line that cannot be written now waits in
    /// PomoTimer's file and is tried again at the next look.
    func takePomodoroTime() {
        guard let vault, !frontPausePending else { return }
        #if os(iOS)
        // Not in the background job for widget ticks: its message would be shown to nobody.
        guard UIApplication.shared.applicationState != .background else { return }
        #endif
        let box = PomodoroBox(group: groupFolder)
        let waiting: [PomodoroLine]
        do { waiting = try box.waiting() } catch {
            log("pomodoro: the file could not be read: \(error.localizedDescription)")
            return
        }
        guard !waiting.isEmpty else { return }
        flushPendingEdits()
        let now = Date()
        let arriving = vault.isArriving || !notesWaitingForCloud.isEmpty
        // Our own clock was on in the same minutes: its lines come first, then only what is missing.
        let clock = focus?.allRuns(endingAt: now) ?? []
        var taken: [(title: String, minutes: Int)] = []
        var failed = 0
        var behindClock = 0
        var covered = 0
        for line in waiting where line.end <= now.addingTimeInterval(120) {
            if line.overlaps(clock) {
                if Self.pomodorosSaidToWait.insert(line.key).inserted { behindClock += 1 }
                continue
            }
            guard let home = index.home(of: line, now: now, arriving: arriving) else { continue }
            do {
                let minutes = try vault.writePomodoro(line, title: home.title, place: home.place)
                if minutes > 0 { taken.append((home.title, minutes)) } else { covered += 1 }
            } catch VaultError.notDownloadedYet {
                log("pomodoro: waits for a newer copy of the day's note")
                continue
            } catch VaultError.restoreUnderWay {
                log("pomodoro: waits for the restore to end")
                continue
            } catch {
                failed += 1
                log("pomodoro: not written: \(error.localizedDescription)")
                continue
            }
            // The time is in the note. Without its key the line is looked at again, and what
            // stands there is not written a second time.
            do { try box.take(line, now: now) } catch { log("pomodoro: the key was not kept: \(error.localizedDescription)") }
        }
        var words = ""
        if let one = taken.first, taken.count == 1 {
            words = "\(TimeSpent.words(minutes: one.minutes)) on \u{201C}\(WidgetSnapshot.widgetTitle(one.title))\u{201D} from PomoTimer, written under Worked."
        } else if taken.count > 1 {
            words = "\(TimeSpent.words(minutes: taken.reduce(0) { $0 + $1.minutes })) from \(taken.count) PomoTimer sessions, written under Worked."
        }
        if covered > 0 {
            words += (words.isEmpty ? "" : " ") + "The time of \(covered) PomoTimer session\(covered == 1 ? "" : "s") was under Worked already, so nothing was added for \(covered == 1 ? "it" : "them")."
        }
        if failed > 0 {
            words += (words.isEmpty ? "" : " ") + "The time of \(failed) PomoTimer session\(failed == 1 ? "" : "s") could not be written. PARAGON tries again when you come back to it."
        }
        if behindClock > 0, let title = focus?.title {
            words += (words.isEmpty ? "" : " ") + "Time from PomoTimer waits until the clock on \u{201C}\(title)\u{201D} is stopped."
        }
        // After a failure too: of a session over midnight, the first day may be written.
        if !taken.isEmpty || failed > 0 { reload() }
        guard !words.isEmpty else { return }
        flashAdding(words)
    }

    /// Added to the message on screen, whose Undo stays: neither hides the other.
    func flashAdding(_ words: String) {
        flashKeepingUndo([lastCaptureMessage.map { $0.hasSuffix(".") ? $0 : $0 + "." }, words].compactMap { $0 }.joined(separator: " "))
        flashLinger = 6
    }

    /// The keys of lines he was told about, so it is said once.
    private static var pomodorosSaidToWait: Set<String> = []

    /// The question's message: "Stop it and start a Pomodoro on “Paint”? Its 25 min so far are written under Worked first."
    static func pomodoroQuestion(running: FocusSession?, next: TaskRef?) -> String {
        let name = next.map { "\u{201C}\(Pomodoro.words(of: $0.task))\u{201D}" } ?? "this task"
        return "Stop it and start a Pomodoro on \(name)? \(clockFate(running))"
    }

    /// What happens to the running clock's time when something else starts, as `endRunningClock` does it.
    static func clockFate(_ running: FocusSession?) -> String {
        guard let running else { return "Its time so far is written under Worked first." }
        let now = Date()
        if running.workedSeconds(at: now) > FocusSession.forgottenAfter {
            return "The clock has run for over 12 hours, so its time is not written. To keep it, stop the clock yourself."
        }
        let minutes = WorkLog.spans(from: running.allRuns(endingAt: now), title: running.title).reduce(0) { $0 + $1.span.minutes }
        return minutes == 0 ? "The clock ran for less than half a minute, so nothing is written for it."
            : "Its \(TimeSpent.words(minutes: minutes)) so far \(minutes == 1 ? "is" : "are") written under Worked first."
    }
}
