#if DEBUG && targetEnvironment(simulator)
import Foundation
import EventKit
import ParagonCore

/// Build 423, the simulator only (`-paragon-test-vault -paragon-alarm-sample -paragon-alarm-probe`):
/// the REAL sync with the REAL Apple Reminders of the simulator, on the test notes. It answers
/// what no data test can: does EventKit keep a 09:00 alarm on a day without a time, what does
/// it hand back, and does a second and third sync leave everything alone. The answers go into
/// `Documents/alarm-probe.txt`. It never exists in a release build and never runs on a device.
extension AppModel {
    func runAlarmProbe() async {
        guard TestVault.isWanted, let vault else { return }
        var lines: [String] = []
        func say(_ line: String) { lines.append(line) }
        let out = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("alarm-probe.txt")
        defer { try? lines.joined(separator: "\n").write(to: out, atomically: true, encoding: .utf8) }
        do {
            guard try await remindersStore.requestAccess() else { say("NO ACCESS to Reminders"); return }
            let device = "probe-\(UUID().uuidString.prefix(6))"
            func engine() throws -> SyncEngine {
                let own = try Vault(rootURL: vault.rootURL, config: vault.config)
                let engine = SyncEngine(vault: own, store: remindersStore, deviceID: device, config: vault.config)
                engine.goneGrace = 0
                engine.listsWait = 0
                return engine
            }
            func dump(_ title: String) async throws {
                say("--- \(title)")
                let state = try vault.loadSyncState(deviceID: device)
                for name in try await remindersStore.listNames().sorted() {
                    for one in try await remindersStore.reminders(inList: name).sorted(by: { $0.title < $1.title }) {
                        guard one.notes?.contains("ams-para") == true else { continue }
                        let known = SyncEngine.markerTaskID(in: one.notes).flatMap { state.links[$0]?.alarms }
                        say("[\(name)] \(one.title) | due \(one.dueDate?.description ?? "-") \(one.dueTime?.description ?? "no time") | done \(one.isCompleted) | alarms \(one.alarms.map(Self.probeStamp)) | memory \(known?.map(Self.probeStamp).description ?? "-")")
                    }
                }
                say("deadline memory: \(state.deadlineAlarms.keys.sorted().map { "\($0) \(state.deadlineAlarms[$0]!.alarms.map(Self.probeStamp))" })")
                let note = try vault.loadNote(relativePath: "Projects/\(TestVault.project).md")
                say("note lines: \(note.body.split(separator: "\n").filter { $0.contains("- [") }.joined(separator: " ¦ "))")
            }
            for round in 1...3 {
                let report = try await engine().run(allowMassChanges: true)
                say("sync \(round): \(report.summary) | alarms set \(report.alarmsSet) | warnings \(report.warnings)")
            }
            try await dump("after three syncs")
            // He moves a date in Reminders and adds an alarm of his own.
            let list = try await remindersStore.reminders(inList: TestVault.project)
            if var ferry = list.first(where: { $0.title == TestVault.alarmTask }), let due = ferry.dueDate,
               let own = TimeOfDay("07:30").flatMap({ Alarms.moment(on: due.adding(days: 1), at: $0) }) {
                ferry.dueDate = due.adding(days: 1)
                ferry.alarms.append(own)
                try await remindersStore.update(ferry)
                say("he moved \(ferry.title) to \(ferry.dueDate!) and added 07:30 of his own")
            } else {
                say("PROBLEM: no reminder \(TestVault.alarmTask) in the list \(TestVault.project)")
            }
            for round in 4...5 {
                let report = try await engine().run(allowMassChanges: true)
                say("sync \(round): \(report.summary) | alarms set \(report.alarmsSet) | warnings \(report.warnings)")
            }
            try await dump("after his change and two more syncs")
            // Tidy up: the simulator's Reminders keeps the lists, not the reminders.
            for name in try await remindersStore.listNames() {
                for one in try await remindersStore.reminders(inList: name) where one.notes?.contains("ams-para") == true {
                    try await remindersStore.delete(identifier: one.identifier)
                }
            }
            say("tidied")
        } catch {
            say("ERROR: \(error)")
        }
    }

    private static func probeStamp(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.string(from: date)
    }
}
#endif
