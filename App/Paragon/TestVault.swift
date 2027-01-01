#if DEBUG
import Foundation
import ParagonCore

/// A vault made from nothing at launch, so the screen tests have something to look at.
///
/// **Build 190, and this is the point of the whole build.** CI has compiled this app since the
/// first push and has never once opened a screen in it. Every fault that cost the most slipped
/// straight through it: the Inbox where no line could be selected (builds 71 to 74), the map
/// boxes that swallowed every click on the canvas (85), the phone editor that needed a long
/// press before it would take a letter (114 to 128), and the three builds spent hunting a
/// fault that turned out to be an **editorMode** setting (123 to 127). A compiler cannot see
/// any of those. A simulator pressing the buttons can.
///
/// **The obstacle was always the vault.** PARAGON opens a folder the user chose, kept as a
/// security-scoped bookmark, so a fresh install shows the welcome screen and a test can go no
/// further. With `-paragon-test-vault` on the command line the app makes its own folder in the
/// temporary directory and opens it through the ordinary `openVault(at:)` — the same path a
/// real folder takes, so the tests exercise the real code and not a special one.
///
/// **DEBUG only.** The Release build that goes to TestFlight does not contain this file, so
/// there is no argument anyone could pass to the app he runs.
enum TestVault {
    /// Passed by `ScreenTests` as a launch argument.
    static let argument = "-paragon-test-vault"

    static var isWanted: Bool { ProcessInfo.processInfo.arguments.contains(argument) }

    /// Build 312: passed by the screen tests beside `argument`, so a note opens with its
    /// settings block shown (the tests read `type:` and friends in the editor). Without it the
    /// test vault starts folded, like a fresh install.
    static let settingsBlockOpenArgument = "-paragon-settings-block-open"
    static var wantsSettingsBlockOpen: Bool {
        ProcessInfo.processInfo.arguments.contains(settingsBlockOpenArgument)
    }

    /// Build 329: passed beside `argument` by the one screen test that looks at the start
    /// screen. Without it the test vault starts straight on the app, as every other test needs.
    static let startScreenArgument = "-paragon-start-screen"

    /// Build 347: passed by the screen test of the "What is next?" card, which then shows for
    /// the sample goal as if its last project had just been marked Done.
    static let whatNextArgument = "-paragon-what-next"
    static let whatNextGoalPath = "Goals/Walk the Kungsleden in one go.md"

    /// Wipes what an earlier test run left behind. The simulator keeps the app's container
    /// between runs, so without this a stored section, a remembered note or an `editorMode`
    /// would decide what the next test sees — which is the very thing that made builds 123 to
    /// 127 so expensive.
    static func resetSettings() {
        guard let id = Bundle.main.bundleIdentifier, refusal == nil else { return }
        UserDefaults.standard.removePersistentDomain(forName: id)
    }

    /// Why test mode must not run here, or nil when it may (build 307, hardening-01 — the seat
    /// belt under the separate Mac bundle id). Until build 307 the Mac Debug build shared the
    /// installed app's container, and the launch check before every upload erased his real
    /// settings (folder, automatic sync, calendars, device id) and pointed PARAGON at the test
    /// notes. Test mode now refuses whenever:
    /// - on a Mac, the app is not the Debug identity `….dev`, or
    /// - outside the simulator, a remembered notes folder is anything but the test folder.
    static var refusal: String? {
        #if os(macOS)
        guard Bundle.main.bundleIdentifier?.hasSuffix(".dev") == true else {
            return "Test mode runs only in the Mac Debug build (bundle id ending in .dev)."
        }
        #endif
        #if !targetEnvironment(simulator)
        let defaults = UserDefaults.standard
        for key in ["vaultBookmark", "lastVaultBookmark"] {
            guard let data = defaults.data(forKey: key) else { continue }
            var stale = false
            #if os(macOS)
            let options: URL.BookmarkResolutionOptions = [.withSecurityScope, .withoutUI]
            #else
            let options: URL.BookmarkResolutionOptions = [.withoutUI]
            #endif
            let url = try? URL(resolvingBookmarkData: data, options: options,
                               relativeTo: nil, bookmarkDataIsStale: &stale)
            if url?.lastPathComponent != folderName {
                return "A real notes folder is remembered here; test mode would erase its settings."
            }
        }
        #endif
        return nil
    }

    static let folderName = "PARAGON screen tests"

    /// A fresh vault with one of each kind of note, so no list is empty and the chain has
    /// something in it. Deleted and rebuilt on every launch: a test may never depend on what
    /// the test before it left.
    /// Build 421 (`-paragon-unread-sample`): one hand-over this build cannot read, for the
    /// Show page. Without the argument a sample left by a stopped test is cleared (only when
    /// the file holds exactly the sample). `group`: the folder of the waiting list.
    static var wantsPomodoroSample: Bool { isWanted && ProcessInfo.processInfo.arguments.contains(pomodoroSampleArgument) }
    /// Build 429: a PomoTimer that takes tasks, and one session kept there an hour ago (25 min).
    /// Written into the group folder, and taken away again by a test run without the argument.
    static func setPomodoroSample(inGroup group: URL) {
        let box = group.appendingPathComponent(PomodoroBox.folderName)
        let file = box.appendingPathComponent(PomodoroBox.fileName)
        let mine = "\"device\":\"PARAGON sample\""
        let isMine = (try? String(contentsOf: file, encoding: .utf8))?.contains(mine) == true
        // Never over a file that is there: on a real iPhone the group folder is the real one.
        if isMine {
            try? FileManager.default.removeItem(at: box)
            try? FileManager.default.removeItem(at: group.appendingPathComponent(Abilities.folderName).appendingPathComponent(Abilities.pomoTimerFile))
        }
        guard wantsPomodoroSample, !FileManager.default.fileExists(atPath: file.path) else { return }
        let end = Date().addingTimeInterval(-3600).formatted(.iso8601)
        let line = "{\(mine),\"end\":\"\(end)\",\"focusMinutes\":25,\"key\":\"sample-429\",\"projectTitle\":\"\(project)\",\"task\":\"\(action)\"}\n"
        try? FileManager.default.createDirectory(at: box, withIntermediateDirectories: true)
        try? Data(line.utf8).write(to: file)
        try? Abilities(build: 4, can: ["taskStart", "report"]).write(named: Abilities.pomoTimerFile, inGroup: group)
    }

    static func setUnreadSample(inGroup group: URL) {
        let unread = group.appendingPathComponent(CaptureOutbox.unreadFileName)
        let sample = Data((unreadSampleLine + "\n").utf8)
        if ProcessInfo.processInfo.arguments.contains(unreadSampleArgument) {
            // Never over a file that is there: on a real iPhone the group folder is the real one.
            guard !FileManager.default.fileExists(atPath: unread.path) else { return }
            try? FileManager.default.createDirectory(at: group, withIntermediateDirectories: true)
            try? sample.write(to: unread, options: .withoutOverwriting)
        } else if (try? Data(contentsOf: unread)) == sample {
            try? FileManager.default.removeItem(at: unread)
        }
    }

    /// Build 423: what a sync would have left behind, written by hand — nothing reaches Reminders.
    private static func addAlarmSample(to vault: Vault) throws {
        let path = "Projects/\(project).md"
        let soon = DateOnly.today().adding(days: 3)
        let deadline = DateOnly.today().adding(days: 20)
        var live = try vault.loadNote(relativePath: path)
        live.body += "- [ ] \(alarmTask) >\(soon) ^t9a01\n- [ ] Call the harbour >\(soon)T14:30 ^t9a02\n- [ ] \(noAlarmTask) >\(soon.adding(days: 2)) ^t9a03\n"
        live.frontmatter.set("due", deadline.description)
        live = try vault.save(live)
        var state = SyncState()
        func link(_ id: String, _ time: String) {
            var one = TaskLink(taskID: id, reminderID: "sample-\(id)", notePath: path, listName: live.remindersListName,
                               lastTaskFingerprint: "", lastReminderFingerprint: "", lastSyncedAt: Date())
            one.alarms = TimeOfDay(time).flatMap { Alarms.moment(on: soon, at: $0) }.map { [$0] } ?? []
            state.links[id] = one
        }
        link("t9a01", "09:00")
        link("t9a02", "14:30")
        if let id = ProjectIDs(notes: try vault.allNotes()).id(forPath: path) {
            for days in Alarms.daysBefore {
                let day = deadline.adding(days: -days)
                guard let at = Alarms.moment(on: day, at: Alarms.nine) else { continue }
                state.deadlineAlarms[Alarms.deadlineKey(id, days)] = DeadlineLink(reminderID: "sample-d\(days)", day: day, alarms: [at])
            }
        }
        try vault.save(syncState: state, deviceID: "test-vault-device")
    }

    /// Build 424 (`-paragon-projects-sample`): six more running projects, so Today's **Projects**
    /// has a late one, a stalled one, one with days left, one with no next task, and more than
    /// five rows (so **Show all 7** shows). Every name is invented.
    private static func addProjectsSample(to vault: Vault) throws {
        let today = DateOnly.today()
        func done(_ daysAgo: Int) -> String { "@done(\(today.adding(days: -daysAgo)) 10:00)" }
        func make(_ title: String, created: Int, due: Int?, _ lines: [String]) throws {
            var note = try vault.createNote(kind: .project, title: title)
            note.body = "# \(title)\n\n## Tasks\n" + lines.joined(separator: "\n") + (lines.isEmpty ? "" : "\n")
            note.frontmatter.set("created", today.adding(days: -created).description)
            if let due { note.frontmatter.set("due", today.adding(days: due).description) }
            _ = try vault.save(note)
        }
        // Late: its deadline passed four days ago, and its next task is two days over.
        try make(lateProject, created: 40, due: -4,
                 ["- [x] Find the old policy \(done(6))", "- [x] Compare three offers \(done(3))",
                  "- [ ] \(lateTask) >\(today.adding(days: -2))", "- [ ] Sign the new policy", "- [ ] File the papers"])
        // One late task outside every project, so Today's Overdue has a row of its own.
        var home = try vault.createNote(kind: .area, title: "Home")
        home.body += "\n- [ ] \(overdueTask) >\(today.adding(days: -3))\n"
        _ = try vault.save(home)
        // The short sample stops here: the late project's row and the Overdue heading with its
        // late tasks then stand on one screen (the pictures of the late colour).
        if ProcessInfo.processInfo.arguments.contains(lateSampleArgument) { return }
        // Stalled: nothing finished for 16 days.
        try make(stalledProject, created: 30, due: nil,
                 ["- [x] Buy the paint \(done(16))", "- [ ] \(stalledTask)", "- [ ] First coat", "- [ ] Second coat"])
        // Days left: nine.
        try make(soonProject, created: 20, due: 9,
                 ["- [x] Ask who comes \(done(5))", "- [x] Pick a day \(done(4))", "- [x] Write the invitation \(done(1))",
                  "- [ ] Book the hall", "- [ ] Order the food", "- [ ] Borrow the long tables", "- [ ] Make a playlist"])
        // No next task: all three are finished, and the project is still running. A deadline
        // in 25 days puts it among the first five.
        try make(finishedTasksProject, created: 12, due: 25,
                 ["- [x] Scan the old albums \(done(8))", "- [x] Name the folders \(done(5))", "- [x] Make a backup \(done(2))"])
        try make("Learn the new camera", created: 3, due: 40,
                 ["- [ ] Read the first three chapters", "- [ ] Try the night setting"])
        try make(emptyProject, created: 1, due: nil, [])
    }

    static func make() throws -> URL {
        let root = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent(folderName, isDirectory: true)
        let files = FileManager.default
        if files.fileExists(atPath: root.path) { try files.removeItem(at: root) }
        try files.createDirectory(at: root, withIntermediateDirectories: true)

        let vault = try Vault(rootURL: root)
        try vault.bootstrap()
        _ = try vault.createNote(kind: .goal, title: aspiration,
                                 extraFrontmatter: [("horizon", "life")])
        _ = try vault.createNote(kind: .goal, title: datedGoal,
                                 extraFrontmatter: [("horizon", "year"),
                                                    ("target", "2027-08-15"),
                                                    ("goal", aspiration)])
        var trip = try vault.createNote(kind: .project, title: project,
                                        extraFrontmatter: [("goal", datedGoal)])
        // One wikilink, so the project's **Linked notes** box exists at all: it is drawn only
        // when a note has links, and expanding it is the exact trigger of build 30's window
        // scramble, which the Mac screen test presses (build 198).
        trip.body += "\n\nWhat to bring: [[\(resource)]]\n"
        // One task with a name of its own and **no date**, so the All actions filter test can
        // name what it expects to see and what it expects a tick to hide (build 211). The
        // project template's own task would do, but a test must not depend on the wording of a
        // template someone may reword.
        trip.body += "\n- [ ] \(action)\n"
        // Build 402, pictures only (`-paragon-share-sample`): his name and two actions for Anna,
        // so the Who row shows Mine and Anna's. No `shared-with`, so nothing reaches Reminders.
        if ProcessInfo.processInfo.arguments.contains(shareSampleArgument) {
            trip.body += "- [ ] Buy the map @who(Anna)\n- [ ] Pack the stove @who(Anna)\n- [ ] Book the cabins @who(Martin)\n"
            var named = vault.config
            named.myName = "Martin"
            try vault.save(config: named)
        }
        _ = try vault.save(trip)
        if ProcessInfo.processInfo.arguments.contains(alarmSampleArgument) { try addAlarmSample(to: vault) }
        if ProcessInfo.processInfo.arguments.contains(projectsSampleArgument)
            || ProcessInfo.processInfo.arguments.contains(lateSampleArgument) { try addProjectsSample(to: vault) }
        // A project that is already over (build 262), so the line "Done on … · after 41 days ·
        // 2 tasks finished" has something to say. Its body is **set**, never added to, so the
        // project template's own open task is not in it (build 162). Its two ticked tasks carry
        // **no `@done` stamp**: a stamp would draw the Projects band and break the weekly-bars
        // test, which first checks there is none. No `goal:` and no open task, so the chain,
        // the Map's aspiration box, All actions and Start the day stay as they were.
        var bike = try vault.createNote(kind: .project, title: finishedProject)
        bike.body = "# \(finishedProject)\n\n- [x] Pump the tyres\n- [x] Oil the chain\n"
        bike.frontmatter.set("status", NoteStatus.done.rawValue)
        bike.frontmatter.set("created", DateOnly.today().adding(days: -41).description)
        bike.frontmatter.set(Note.endedKey, DateOnly.today().description)
        _ = try vault.save(bike)
        // Build 368: with `-paragon-bridge-sample` the project that Steward's sample event
        // "Lisbon Marathon" is linked to, and the live project the finished sample event is linked to.
        if ProcessInfo.processInfo.arguments.contains(StewardBridgeState.sampleArgument) {
            _ = try vault.createNote(kind: .project, title: sampleProject,
                                     extraFrontmatter: [(Note.stewardEventKey, StewardBridgeState.lisbonID),
                                                        ("due", DateOnly.today().adding(days: 25).description)])
            // Only with the finished event: without it the live project stays unlinked ("Make a Steward event").
            if !ProcessInfo.processInfo.arguments.contains(StewardBridgeState.noFinishedArgument) {
                var live = try vault.loadNote(relativePath: "Projects/\(project).md")
                live.frontmatter.set(Note.stewardEventKey, StewardBridgeState.finishedID)
                _ = try vault.save(live)
            }
        }
        _ = try vault.createNote(kind: .area, title: area, extraFrontmatter: [("goal", aspiration)])
        // Build 433: tags with capitals and accents, and three more areas, for the lists with a search field.
        if ProcessInfo.processInfo.arguments.contains(listsSampleArgument) {
            for name in ["Garden", "Family", "Home"] { _ = try vault.createNote(kind: .area, title: name) }
            var tagged = try vault.createNote(kind: .resource, title: "Ideas for the summer")
            tagged.frontmatter.set("tags", list: ["Travel", "Trains", "\u{C5}re-Ski", "garden", "Books"])
            _ = try vault.save(tagged)
        }
        _ = try vault.createNote(kind: .resource, title: resource)
        // Through `capture`, the same path the capture screens use, so the line is exactly
        // what a real capture would have written.
        _ = try vault.capture(CaptureItem(text: inboxLine))
        // Yesterday's daily note with one line under **Looking back** (build 265), so **Start the
        // day** has something to show under *Last evening you wrote*. **The first dated daily
        // note in this vault.** It holds prose and no task — the Daily template has none — so
        // build 221's fixture still holds: no dated open task, no plan, no `#next`.
        let yesterday = try vault.dailyNote(for: DateOnly.today().adding(days: -1))
        _ = try vault.save(yesterday.settingLookingBack(lastEvening))
        // Build 408 (`-paragon-time-sample`): 2 h 10 min of the clock on the project, written
        // today, so its page — and its goal's — has a "Time spent" line to show. Only with the
        // flag: a worked line in today's note would change what other tests count.
        if ProcessInfo.processInfo.arguments.contains(timeSampleArgument) {
            let today = try vault.dailyNote(for: .today())
            _ = try vault.save(today.addingWorkedSpans([
                WorkedSpan(start: 8 * 60, end: 10 * 60 + 10, title: action, place: project)]))
        }
        // Build 409 (`-paragon-time-goal-sample`, with the time sample): 5 h a week on the project.
        if ProcessInfo.processInfo.arguments.contains(timeGoalSampleArgument) {
            let live = try vault.loadNote(relativePath: "Projects/\(project).md")
            _ = try vault.save(WeeklyTimeGoal.setting(300, on: live))
        }
        // Build 421 (`-paragon-material-sample`): three things in the project's Material.
        if ProcessInfo.processInfo.arguments.contains(materialSampleArgument) {
            var live = try vault.loadNote(relativePath: "Projects/\(project).md")
            for (title, address) in [("Route ideas", "seedboard://project?board=6F1C2A7E-0000-4000-8000-000000000421"),
                                     ("Hut booking", "https://example.com/huts"),
                                     ("Booking confirmed", "amsmailcompanion://m?id=421")] {
                ParagonCore.Material.add(line: ParagonCore.Material.line(title: title, address: address), address: address, to: &live)
            }
            _ = try vault.save(live)
        }
        // Build 427 (`-paragon-files-sample`): the project's folder with a PDF, a list, a film
        // that is still in iCloud and a folder.
        if ProcessInfo.processInfo.arguments.contains(filesSampleArgument) {
            var live = try vault.loadNote(relativePath: "Projects/\(project).md")
            live = live.withProjectFilesPlace(vault.projectFilesPlace(for: live, among: []))
            if let place = live.projectFilesPlace {
                let folder = vault.url(for: place)
                try FileManager.default.createDirectory(at: folder.appendingPathComponent("Maps"), withIntermediateDirectories: true)
                try Data("Tent\nStove\nRain jacket\n".utf8).write(to: folder.appendingPathComponent("Packing list.txt"))
                try Data("%PDF-1.4".utf8).write(to: folder.appendingPathComponent("Train tickets.pdf"))
                try Data("x".utf8).write(to: folder.appendingPathComponent(".Hut film.mov.icloud"))
            }
            _ = try vault.save(live)
        }
        // Build 428 (`-paragon-milestones-sample`): a deadline and four milestones: reached,
        // ahead, ahead and after the deadline.
        if ProcessInfo.processInfo.arguments.contains(milestonesSampleArgument) {
            var live = try vault.loadNote(relativePath: "Projects/\(project).md")
            let today = DateOnly.today()
            live.frontmatter.set("created", today.adding(days: -30).description)
            live.frontmatter.set("due", today.adding(days: 40).description)
            let reached = live.addMilestone(named: "Route chosen", on: today.adding(days: -12))
            live.complete(task: reached)
            live.addMilestone(named: "Huts booked", on: today.adding(days: 9))
            live.addMilestone(named: "Tent and stove tested on a weekend walk", on: today.adding(days: 25))
            live.addMilestone(named: "Food packed", on: today.adding(days: 43))
            _ = try vault.save(live)
        }
        // Build 422 (`-paragon-idea-sample`): one idea under the Inbox's Notes, for Make project.
        if ProcessInfo.processInfo.arguments.contains(ideaSampleArgument) {
            _ = try vault.capture(CaptureItem(text: ideaSample, asTask: false))
        }
        // Build 422, pictures only (`-paragon-voice-idea-sample`): a recorded thought with its
        // line in the Inbox, so its row and its own page show Make project… too.
        if ProcessInfo.processInfo.arguments.contains(voiceIdeaSampleArgument) {
            let text = ["---", "title: \(voiceIdeaSample)", "type: resource", "created: \(DateOnly.today().description)",
                        "source: voice", "tags: [voice]", "---", "# \(voiceIdeaSample)", "",
                        "Voice note \u{00B7} \(DateOnly.today().description) 07:40 \u{00B7} 0:37", "", "## Summary", "",
                        "A shed behind the garage for the four bikes.", "", "## Full text", "",
                        "I think we should build a shed behind the garage, so the four bikes stand dry and the hall is free again. Larch for the floor, and a roof that holds snow.", ""]
                .joined(separator: "\n")
            let folder = vault.config.folder(for: .resource) ?? "Resources"
            _ = try vault.save(Note(relativePath: "\(folder)/\(voiceIdeaSample).md", kind: .resource, text: text, modifiedAt: nil))
            var inbox = try vault.loadNote(relativePath: vault.config.inboxFile)
            let line = VoiceThought.inboxNoteLine(title: voiceIdeaSample, duration: 37)
            inbox.appendLine(line, under: "Notes")
            _ = try vault.save(inbox)
        }
        return root
    }

    // The names the tests look for. Spelled here so a test and the vault cannot disagree.
    static let aspiration = "Be strong and steady at seventy"
    static let datedGoal = "Walk the Kungsleden in one go"
    static let project = "Plan the Kungsleden trip"
    static let finishedProject = "Fix the bike"
    static let sampleProject = "Lisbon Marathon"
    static let area = "Health"
    static let resource = "Packing list"
    static let inboxLine = "Call the bank about the ferry"
    static let action = "Book the night train"
    static let lastEvening = "A quiet day by the sea."
    /// Build 402: adds a name and Anna's actions, for the Who row's pictures.
    static let shareSampleArgument = "-paragon-share-sample"
    /// Build 423, pictures and the screen test: three dated tasks in the sample project, two of
    /// them with an alarm "read back" in this device's sync memory, and a deadline that rings.
    static let alarmSampleArgument = "-paragon-alarm-sample"
    static let alarmTask = "Book the ferry"
    static let noAlarmTask = "Buy the map of the trail"
    /// Build 424, pictures and the screen test: six more running projects for Today's Projects.
    static let projectsSampleArgument = "-paragon-projects-sample"
    /// The same, cut short: only the late project and the late task of no project.
    static let lateSampleArgument = "-paragon-late-sample"
    static let lateProject = "Renew the boat insurance"
    static let lateTask = "Call the insurer"
    static let stalledProject = "Paint the garden fence"
    static let stalledTask = "Sand the old paint"
    static let soonProject = "Summer party for the club"
    static let finishedTasksProject = "Sort the family photos"
    static let emptyProject = "Winter tyres"
    static let overdueTask = "Pay the chimney sweep"
    /// Build 408: adds one worked line with a place to today's note.
    static let timeSampleArgument = "-paragon-time-sample"
    /// Build 409: also a weekly time goal of 5 h on the project.
    static let timeGoalSampleArgument = "-paragon-time-goal-sample"
    /// Build 421: three lines in the project's Material (a mind map, a page, a mail).
    static let materialSampleArgument = "-paragon-material-sample"
    /// Build 427: things in the project's own folder.
    static let filesSampleArgument = "-paragon-files-sample"
    /// Build 428: a deadline and four milestones.
    static let milestonesSampleArgument = "-paragon-milestones-sample"
    /// Build 429: PomoTimer is there, and one session was kept in it.
    static let pomodoroSampleArgument = "-paragon-pomodoro-sample"
    /// Build 422: one captured idea in the Inbox (a plain line under Notes).
    static let ideaSampleArgument = "-paragon-idea-sample"
    static let ideaSample = "Build a shed for the bikes"
    /// Build 422, pictures only: a recorded thought and its line in the Inbox.
    static let voiceIdeaSampleArgument = "-paragon-voice-idea-sample"
    static let voiceIdeaSample = "Garden shed idea"
    /// Build 433: a note with five tags, and three more areas.
    static let listsSampleArgument = "-paragon-lists-sample"
    /// Build 421: one kept hand-over line of a kind this build does not know.
    static let unreadSampleArgument = "-paragon-unread-sample"
    static let unreadSampleWords = "Route ideas for the summer"
    static let unreadSampleLine = #"{"id":"00000000-0000-4000-8000-000000000421","kind":"seedboard-later","text":"Route ideas for the summer","createdAt":"2026-12-20T09:00:00Z"}"#
}
#endif
