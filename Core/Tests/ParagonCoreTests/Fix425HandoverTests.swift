import XCTest
@testable import ParagonCore

/// Build 425, the reliability round of 30 December 2026, lane handover: one test per finding
/// (HAND-n), and the two things he asked for on 29 December. Invented values only.
final class Fix425HandoverTests: XCTestCase {
    private var vault: Vault!
    override func setUpWithError() throws { vault = try makeTemporaryVault() }
    override func tearDown() { removeVault(vault) }

    private func write(_ text: String, _ path: String) throws {
        let url = vault.url(for: path)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(text.utf8).write(to: url, options: .atomic)
    }
    private func index() throws -> NoteIndex { NoteIndex(notes: try vault.allNotes()) }

    // 1
    func testRenamedOriginalKeepsItsIDWhenACopyExists() throws {
        let text = "---\ntitle: Cabin\ntype: project\nstatus: active\nid: p-0123456789ab\ncreated: 2026-03-01\n---\n# Cabin\n\n## Tasks\n"
        try write(text, "Projects/Cabin.md")
        try write(text, "Projects/Cabin 1.md")
        XCTAssertEqual(try index().project(withID: "p-0123456789ab")?.relativePath, "Projects/Cabin.md")
        let i = try index()
        let note = try XCTUnwrap(i.note(path: "Projects/Cabin.md"))
        let renamed = try vault.rename(note.withProjectIDWritten(taking: i.idToWrite(for: note)), to: "Summer cabin by the lake", updating: []).renamed
        XCTAssertEqual(try index().project(withID: "p-0123456789ab")?.relativePath, renamed.relativePath)
    }

    // Review 3: link, then unlink, while the project is not here yet.
    func testALaterStewardMessageNeverOvertakesAnEarlierOne() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let link = EventBridge.Message(.link, event: "e1", path: "Projects/Shed.md", id: "a", sent: now - 60)
        let unlink = EventBridge.Message(.unlink, event: "e1", id: "b", sent: now - 30)
        let other = EventBridge.Message(.unlink, event: "e2", id: "c", sent: now - 20)
        XCTAssertEqual(StewardLink.turn(of: link, notes: [], now: now), .wait)
        let task = EventBridge.Message(.addTask, event: "e1", title: "Order timber", id: "d", sent: now - 40)
        var order = StewardLink.Order()
        order.stays(link, now: now)
        XCTAssertFalse(order.mayTake(task))
        XCTAssertTrue(order.mayTake(other))
        XCTAssertEqual(order.replaced(by: other), [])
        // The unlink is done at once, and the link that waited is void.
        XCTAssertTrue(order.mayTake(unlink))
        XCTAssertEqual(order.replaced(by: unlink), [link])
        XCTAssertTrue(order.mayTake(task))
        // An unlink that could not be written lets nothing pass.
        order.stays(unlink, now: now)
        XCTAssertFalse(order.mayTake(link))
        // After a day nothing is held up any more.
        var later = StewardLink.Order()
        later.stays(link, now: now + 25 * 3600)
        XCTAssertTrue(later.mayTake(task))
    }

    // HAND-2
    func testAStewardMessageWaitsADayForItsProjectAndThenGoesToTheInbox() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        func add(_ hours: Double) -> EventBridge.Message {
            EventBridge.Message(.addTask, event: "e1", title: "Talk about the tent", id: "m1", sent: now.addingTimeInterval(-hours * 3600))
        }
        XCTAssertEqual(StewardLink.turn(of: add(1), notes: [], now: now), .wait)
        XCTAssertEqual(StewardLink.turn(of: EventBridge.Message(.setDue, event: "e1", day: "2027-01-01", sent: now), notes: [], now: now), .wait)
        XCTAssertEqual(StewardLink.turn(of: EventBridge.Message(.link, event: "e1", path: "Projects/A.md", sent: now), notes: [], now: now), .wait)
        XCTAssertEqual(StewardLink.turn(of: EventBridge.Message(.unlink, event: "e1", sent: now), notes: [], now: now), .now)
        guard case .inbox(let item) = StewardLink.turn(of: add(25), notes: [], now: now) else { return XCTFail("not lost after a day") }
        try vault.capture(item); try vault.capture(item)
        XCTAssertEqual(try vault.inboxNote().tasks.filter { $0.title == "Talk about the tent" }.count, 1)
        try write("---\ntitle: A\ntype: project\nsteward-event: e1\n---\n# A\n", "Projects/A.md")
        XCTAssertEqual(StewardLink.turn(of: add(1), notes: try vault.allNotes(), now: now), .now)
    }

    // 3
    func testStewardLinkFindsAProjectByItsFormerPath() throws {
        try write("---\ntitle: New\ntype: project\nstatus: active\nformer-paths: [Projects/Old.md]\n---\n# New\n", "Projects/New.md")
        let m = EventBridge.Message(.link, event: "e1", path: "Projects/Old.md")
        XCTAssertNotEqual(StewardLink.apply(m, to: try vault.allNotes()), .discard)
    }

    // 4
    func testStewardTaskWhoseWordsStartAnotherTaskIsAdded() throws {
        try write("---\ntitle: New\ntype: project\nstatus: active\nsteward-event: e1\n---\n# New\n\n## Tasks\n- [ ] Book hotel in Rome\n", "Projects/New.md")
        let m = EventBridge.Message(.addTask, event: "e1", title: "Book hotel")
        XCTAssertNotEqual(StewardLink.apply(m, to: try vault.allNotes()), .discard)
    }

    // 5
    func testTargetInboxAsAWordIsRead() throws {
        let line = #"{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","text":"Buy screws","target":"inbox","asTask":true,"createdAt":"2026-12-30T10:00:00Z"}"#
        XCTAssertEqual(CaptureOutbox.lines(in: Data((line + "\n").utf8)).read.count, 1)
    }

    // 6
    func testWordsOfAShareSurviveWhenItsWaitingFilesAreGone() throws {
        let root = vault.rootURL.appendingPathComponent(".staged", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let id = UUID()
        let item = CaptureItem(id: id, text: "Offer from the roofer", files: ["\(id.uuidString)/1/offer.pdf"])
        let note = try vault.capture(item, filesRoot: root)
        XCTAssertTrue(note.text.contains("Offer from the roofer"))
    }

    // 7
    func testSeedboardTickReachesARenamedProject() throws {
        try write("---\ntitle: New\ntype: project\nstatus: active\nformer-paths: [Projects/Old.md]\n---\n# New\n\n## Tasks\n- [ ] Order timber\n", "Projects/New.md")
        XCTAssertTrue(try vault.tickSeedboardDone(SeedboardDone(words: "Order timber", board: "B", place: "note", path: "Projects/Old.md"), among: try vault.allNotes()))
    }

    // 8: Undo after a sync already took the reminder away, seen from a second device.
    func testUndoneTaskIsNotCancelledByTheOtherDevice() async throws {
        let store = InMemoryRemindersStore(lists: ["Reminders"])
        func device(_ id: String) -> SyncEngine {
            let e = SyncEngine(vault: vault, store: store, deviceID: id)
            e.goneGrace = 0; e.listsWait = 0
            return e
        }
        var note = try vault.createNote(kind: .project, title: "Trip")
        note.body = "# Trip\n\n## Tasks\n- [ ] Book hotel\n- [ ] Pack\n"
        try vault.save(note)
        let mac = device("mac"), phone = device("phone")
        try await mac.run(); try await phone.run(); try await mac.run(); try await phone.run()
        let before = try vault.loadNote(relativePath: note.relativePath)
        let task = try XCTUnwrap(before.tasks.first { $0.title == "Book hotel" })
        var without = before
        without.removeTaskBlock(for: task)
        try vault.save(without)
        mac.removedHere = [try XCTUnwrap(task.id)]
        try await mac.run()
        XCTAssertFalse(store.records.values.contains { $0.title == "Book hotel" }, "the reminder is gone")
        mac.removedHere = []
        // Undo
        var back = try vault.loadNote(relativePath: note.relativePath)
        back.body = before.body
        let id = try XCTUnwrap(task.id)
        let found = try await store.findReminders([ReminderLookup(taskID: id, identifier: "")])
        XCTAssertTrue(found.isEmpty)
        try vault.save(back.withFreshMarks(for: [id]), force: true)
        // The phone syncs twice before the Mac does.
        try await phone.run(); try await phone.run()
        let after = try vault.loadNote(relativePath: note.relativePath)
        XCTAssertEqual(after.tasks.first { $0.title == "Book hotel" }?.status, .open)
        // Control: with the Mac first.
        try await mac.run(); try await mac.run()
        XCTAssertTrue(store.records.values.contains { $0.title == "Book hotel" && !$0.isCompleted })
    }

    // 8b: the usual order: the undoing device syncs first.
    func testUndoneTaskGetsItsReminderAgainWhenThisDeviceSyncsFirst() async throws {
        let store = InMemoryRemindersStore(lists: ["Reminders"])
        func device(_ id: String) -> SyncEngine {
            let e = SyncEngine(vault: vault, store: store, deviceID: id)
            e.goneGrace = 0; e.listsWait = 0
            return e
        }
        var note = try vault.createNote(kind: .project, title: "Trip")
        note.body = "# Trip\n\n## Tasks\n- [ ] Book hotel\n- [ ] Pack\n"
        try vault.save(note)
        let mac = device("mac"), phone = device("phone")
        try await mac.run(); try await phone.run()
        let before = try vault.loadNote(relativePath: note.relativePath)
        let task = try XCTUnwrap(before.tasks.first { $0.title == "Book hotel" })
        var without = before
        without.removeTaskBlock(for: task)
        try vault.save(without)
        mac.removedHere = [try XCTUnwrap(task.id)]
        try await mac.run()
        mac.removedHere = []
        var back = try vault.loadNote(relativePath: note.relativePath)
        back.body = before.body
        try vault.save(back, force: true)
        try await mac.run(); try await mac.run(); try await phone.run(); try await phone.run()
        XCTAssertEqual(try vault.loadNote(relativePath: note.relativePath).tasks.first { $0.title == "Book hotel" }?.status, .open)
        XCTAssertEqual(store.records.values.filter { $0.title == "Book hotel" && !$0.isCompleted }.count, 1)
    }

    // 9: a half line, then a writer that does not look at the end of the file (Seedboard, Beast Mode, Packing, SimCard).
    func testALineAfterAHalfLineIsNotLost() throws {
        let url = vault.rootURL.appendingPathComponent("outbox.jsonl")
        let good = try CaptureItem.probeLine("Second")
        try Data((#"{"id":"6F9619FF-8B86-D011-B42D-00C04"# + good + "\n").utf8).write(to: url)
        let box = CaptureOutbox(fileURL: url)
        var got: [String] = []
        _ = box.drain { got.append($0.text) }
        XCTAssertEqual(got, ["Second"])
    }

    /// What the app does after Put back (`remindAgain`), without its two quiet syncs.
    private func putBack(_ deleted: DeletedNote, _ store: InMemoryRemindersStore) async throws -> Note {
        let note = try vault.restore(deleted)
        let ids = PutBack.toLookUp(in: note)
        let found = try await store.findReminders(ids.map { ReminderLookup(taskID: $0, identifier: "") })
        return try vault.save(note.withFreshMarks(for: PutBack.gone(ids, found: found.mapValues { [$0] })))
    }

    // 10: a project removed with its reminders on the Mac and put back later; the phone slept meanwhile.
    func testAPutBackProjectIsNotCancelledByTheOtherDevice() async throws {
        let store = InMemoryRemindersStore(lists: ["Reminders"])
        func device(_ id: String) -> SyncEngine {
            let e = SyncEngine(vault: vault, store: store, deviceID: id)
            e.goneGrace = 0; e.listsWait = 0
            return e
        }
        var note = try vault.createNote(kind: .project, title: "Trip")
        note.body = "# Trip\n\n## Tasks\n- [ ] Book hotel\n- [ ] Pack\n"
        try vault.save(note)
        let mac = device("mac"), phone = device("phone")
        try await mac.run(); try await phone.run(); try await mac.run(); try await phone.run()
        let whole = try vault.loadNote(relativePath: note.relativePath)
        try vault.trash(whole)
        _ = try await mac.releaseReminders(of: whole, .delete)
        try await mac.run()
        let deleted = try XCTUnwrap(vault.deletedNotes().first)
        let back = try await self.putBack(deleted, store)
        // The Mac's first sync only notes the tasks; the phone's two come before its second.
        try await mac.run()
        try await phone.run(); try await phone.run()
        let after = try vault.loadNote(relativePath: back.relativePath)
        XCTAssertEqual(after.tasks.map(\.status), [.open, .open])
    }

    // 10b: the same with the app's real two-minute wait and an invented clock.
    func testAPutBackProjectIsNotCancelledWithTheRealWait() async throws {
        let store = InMemoryRemindersStore(lists: ["Reminders"])
        var clock = Date()
        func device(_ id: String) -> SyncEngine {
            let e = SyncEngine(vault: vault, store: store, deviceID: id)
            e.now = { clock }
            return e
        }
        var note = try vault.createNote(kind: .project, title: "Trip")
        note.body = "# Trip\n\n## Tasks\n- [ ] Book hotel\n- [ ] Pack\n"
        try vault.save(note)
        let mac = device("mac"), phone = device("phone")
        for _ in 0..<4 { try await mac.run(); clock += 4000; try await phone.run(); clock += 4000 }
        XCTAssertEqual(store.records.values.filter { !$0.isCompleted }.count, 2)
        let whole = try vault.loadNote(relativePath: note.relativePath)
        try vault.trash(whole)
        _ = try await mac.releaseReminders(of: whole, .delete)
        clock += 3600
        let deleted = try XCTUnwrap(vault.deletedNotes().first)
        let back = try await self.putBack(deleted, store)
        clock += 60
        try await mac.run()          // the Mac's timed sync: notes the tasks, makes nothing yet
        clock += 30
        try await phone.run()        // the phone is opened
        clock += 125
        try await phone.run()        // its own follow-up sync
        XCTAssertEqual(try vault.loadNote(relativePath: back.relativePath).tasks.map(\.status), [.open, .open])
    }

    // 11: Make project stopped after the project was written; meanwhile the other device's sync gave the idea's line its hidden id.
    func testTheIdeaLeavesTheInboxAlsoWhenItsLineGotAnIDMeanwhile() throws {
        try write("---\ntitle: Inbox\ntype: inbox\n---\n# Inbox\n\n## Tasks\n\n- [ ] Build a shed ^t1a2b3c\n", "Inbox.md")
        let inbox = try vault.loadNote(relativePath: "Inbox.md")
        let slip = MakeProject.Slip(key: "k", projectPath: "Projects/Shed.md", projectID: "p-0123456789ab", title: "Shed",
                                    inboxPath: "Inbox.md", taskBlock: ["- [ ] Build a shed"], sameBefore: 1)
        XCTAssertNotNil(MakeProject.takingOut(slip, from: inbox))
    }

    // 12: two writers add lines while the list is being filed: nothing lost, nothing twice.
    func testLinesAddedWhileFilingAreAllFiledOnce() throws {
        let url = vault.rootURL.appendingPathComponent("race.jsonl")
        let total = 400
        let lock = NSLock()
        var got: [String] = []
        let group = DispatchGroup()
        for w in 0..<2 {
            DispatchQueue.global().async(group: group) {
                let box = CaptureOutbox(fileURL: url)
                for i in 0..<(total / 2) { try? box.append(CaptureItem(text: "w\(w)-\(i)")) }
            }
        }
        let reader = CaptureOutbox(fileURL: url)
        while group.wait(timeout: .now()) == .timedOut { _ = reader.drain { i in lock.lock(); got.append(i.text); lock.unlock() } }
        _ = reader.drain { got.append($0.text) }
        _ = reader.drain { got.append($0.text) }
        XCTAssertEqual(Set(got).count, total)
        XCTAssertEqual(got.count, total)
    }

    // HAND-1: only open tasks without a reminder, never a mark made from a key, nothing else touched.
    func testFreshMarksTouchOnlyWhatTheyMust() throws {
        let body = "# A\n\n- [ ] One ^t1a2b3c\n- [ ] Two >2027-01-02 ^t1a2b3\n- [x] Three ^t1a2b3d\n- [ ] Four ^t0123456789ab\ntext ^t1a2b3c\n"
        try write("---\ntitle: A\ntype: project\n---\n" + body, "Projects/A.md")
        let note = try vault.loadNote(relativePath: "Projects/A.md")
        XCTAssertEqual(PutBack.toLookUp(in: note), ["t1a2b3c", "t1a2b3", "t0123456789ab"])
        let fresh = note.withFreshMarks(for: ["t1a2b3", "t1a2b3d", "t0123456789ab"])
        XCTAssertEqual(fresh.tasks.map(\.title), note.tasks.map(\.title))
        for i in note.lines.indices where i != 3 { XCTAssertEqual(fresh.lines[i], note.lines[i]) }
        XCTAssertNotEqual(fresh.tasks[1].id, "t1a2b3")
        XCTAssertEqual(fresh.tasks[1].dueDate, note.tasks[1].dueDate)
    }

    // HAND-4: a project that is only not downloaded is waited for, but not for ever.
    func testALineWaitsWhileNotesAreNotDownloaded() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        func item(_ days: Double) -> CaptureItem {
            CaptureItem(text: "Order timber", createdAt: now.addingTimeInterval(-days * 86_400), targetID: "p-0123456789ab")
        }
        func may(_ days: Double, _ waiting: Int) -> Bool {
            NoteIndex.projectMayArrive(for: item(days), arriving: false, notesWaiting: waiting, now: now)
        }
        XCTAssertTrue(may(2, 1)); XCTAssertFalse(may(2, 0)); XCTAssertFalse(may(8, 1))
        XCTAssertEqual(try index().place(for: item(2), now: now, arriving: may(2, 1), firstMiss: now.addingTimeInterval(-600)), .wait)
        XCTAssertEqual(try index().place(for: item(8), now: now, arriving: may(8, 1), firstMiss: now.addingTimeInterval(-600)), .inbox(.notFound))
    }

    // HAND-7: a newer app's whole line is not taken apart, and the cut-off half is kept.
    func testTheHalfLineIsKeptAndANewerLineIsNotTakenApart() throws {
        let good = try CaptureItem.probeLine("Second")
        let glued = CaptureOutbox.lines(in: Data((#"{"id":"6F96"# + good + "\n").utf8))
        XCTAssertEqual(glued.read.map(\.item.text), ["Second"])
        XCTAssertEqual(glued.unread, [Data(#"{"id":"6F96"#.utf8)])
        let newer = Data((#"{"kind":"later","inside":"# + good + "}").utf8)
        XCTAssertEqual(CaptureOutbox.lines(in: newer).unread, [newer])
        XCTAssertTrue(CaptureOutbox.lines(in: newer).read.isEmpty)
        // A cut-off line whose words hold a bracket stays whole in the unread file.
        let half = Data(#"{"text":"see {\"a"#.utf8)
        XCTAssertEqual(CaptureOutbox.lines(in: half).unread, [half])
    }

    // HAND-6: a slip of build 424 never takes a second line that only looks alike.
    func testAnOlderSlipTakesOnlyTheVeryLine() throws {
        try write("---\ntitle: Inbox\ntype: inbox\n---\n# Inbox\n\n## Tasks\n\n- [ ] Build a shed ^t1a2b3c\n", "Inbox.md")
        var slip = MakeProject.Slip(key: "k", projectPath: "Projects/Shed.md", projectID: "p-0123456789ab", title: "Shed",
                                    inboxPath: "Inbox.md", taskBlock: ["- [ ] Build a shed"], sameBefore: 1)
        slip.marksPassedOver = nil
        XCTAssertNil(MakeProject.takingOut(slip, from: try vault.loadNote(relativePath: "Inbox.md")))
        // Two alike before, one with a mark: after one left, the other stays.
        slip.marksPassedOver = true
        slip.sameBefore = 2
        XCTAssertNil(MakeProject.takingOut(slip, from: try vault.loadNote(relativePath: "Inbox.md")))
    }

    // HAND-12
    func testTheListsKeepWhatIsNotDownloaded() throws {
        let shed = EventBridge.Project(path: "Projects/Shed.md", title: "Shed", status: "active", due: nil, event: "e1", formerPaths: nil)
        let trip = EventBridge.Project(path: "Projects/Trip.md", title: "Trip", status: "active", due: nil, event: nil, formerPaths: nil)
        XCTAssertEqual(StewardLink.keeping([shed, trip], in: [trip], waiting: ["Projects/Shed.md"]), [shed, trip])
        XCTAssertEqual(StewardLink.keeping([shed, trip], in: [trip], waiting: []), [trip])
        XCTAssertEqual(StewardLink.keeping([shed, trip], in: [], waiting: ["Projects/Shed.md"]), [shed])
        let old = [ShareProjects.Project(id: "p-0123456789ab", title: "Shed")]
        XCTAssertEqual(ShareProjects.projects(in: try index(), before: old, waiting: 1), old)
        XCTAssertEqual(ShareProjects.projects(in: try index(), before: old, waiting: 0), [])
        // Review 9: one that is in Removed is not on its way.
        try write("---\ntitle: Shed\ntype: project\nid: p-0123456789ab\n---\n# Shed\n", "Projects/Shed.md")
        try vault.trash(try vault.loadNote(relativePath: "Projects/Shed.md"))
        XCTAssertEqual(vault.deletedProjectIDs(), ["p-0123456789ab"])
        XCTAssertEqual(ShareProjects.projects(in: try index(), before: old, waiting: 1, removed: vault.deletedProjectIDs), [])
    }

    // Found by the storage lane: a share is filed exactly once, wherever PARAGON was stopped.
    func testAShareIsFiledOnceAfterAStopAtEachStep() throws {
        let fm = FileManager.default
        // What is left on disk when it stops: 0 the plan of one name, 1 one file copied,
        // 2 both copied, 3 the lines planned, 4 the note saved, 5 the folder moved aside.
        for stop in 0...5 {
            let vault = try makeTemporaryVault()
            defer { removeVault(vault) }
            let root = vault.rootURL.appendingPathComponent(".staged", isDirectory: true)
            let item = CaptureItem(text: "Roof", asTask: false, files: [])
            var share = item
            share.files = ["\(item.id.uuidString)/0/roof.png", "\(item.id.uuidString)/1/roof.png"]
            let folder = root.appendingPathComponent(item.id.uuidString, isDirectory: true)
            for i in 0...1 {
                let one = folder.appendingPathComponent("\(i)", isDirectory: true)
                try fm.createDirectory(at: one, withIntermediateDirectories: true)
                try Data("picture \(i)".utf8).write(to: one.appendingPathComponent("roof.png"))
            }
            let pictures = vault.rootURL.appendingPathComponent(SharedFiles.folder(for: "a.png"), isDirectory: true)
            try fm.createDirectory(at: pictures, withIntermediateDirectories: true)
            var slip = FiledSlip()
            slip.names = stop >= 2 ? ["0/roof.png": "roof.png", "1/roof.png": "roof 2.png"] : ["0/roof.png": "roof.png"]
            if stop >= 1 { try Data("picture 0".utf8).write(to: pictures.appendingPathComponent("roof.png")) }
            if stop >= 2 { try Data("picture 1".utf8).write(to: pictures.appendingPathComponent("roof 2.png")) }
            var inbox = try vault.inboxNote()
            if stop >= 3 {
                slip.note = inbox.relativePath
                slip.lines = share.fileLines(placed: ["roof.png", "roof 2.png"], notePath: inbox.relativePath)
            }
            if stop >= 4 {
                for line in slip.lines { inbox.appendLine(line, under: "Notes") }
                try vault.save(inbox)
            }
            try slip.write(folder.appendingPathComponent(FiledSlip.fileName))
            if stop == 5 { try fm.moveItem(at: folder, to: root.appendingPathComponent("filed-" + item.id.uuidString)) }

            // The next look, and one more.
            let note = try vault.capture(share, filesRoot: root)
            let again = try vault.capture(share, filesRoot: root)
            XCTAssertEqual(again.text, note.text, "stop \(stop)")
            XCTAssertEqual(note.lines.filter { $0.contains("roof") }.count, 2, "stop \(stop): \(note.body)")
            XCTAssertEqual(try fm.contentsOfDirectory(atPath: pictures.path).filter { $0.hasPrefix("roof") }.sorted(), ["roof 2.png", "roof.png"], "stop \(stop)")
            XCTAssertFalse(fm.fileExists(atPath: folder.path))
        }
    }

    /// The note handed back is the saved one: the next save of it is not refused.
    // Review 4: the web link of the share stands in the note already; its picture does not.
    func testALineFromAnotherTimeDoesNotCountAsFiled() throws {
        let fm = FileManager.default
        let root = vault.rootURL.appendingPathComponent(".staged", isDirectory: true)
        var share = CaptureItem(text: "Roof", url: URL(string: "https://example.com/roof"), asTask: false)
        share.files = ["\(share.id.uuidString)/0/roof.png"]
        let folder = root.appendingPathComponent(share.id.uuidString, isDirectory: true)
        try fm.createDirectory(at: folder.appendingPathComponent("0"), withIntermediateDirectories: true)
        try Data("picture".utf8).write(to: folder.appendingPathComponent("0/roof.png"))
        var inbox = try vault.inboxNote()
        var slip = FiledSlip()
        slip.note = inbox.relativePath
        slip.names = ["0/roof.png": "roof.png"]
        slip.lines = share.fileLines(placed: ["roof.png"], notePath: inbox.relativePath)
        XCTAssertEqual(slip.lines.count, 2)
        inbox.appendLine(slip.lines[0], under: "Notes")
        try vault.save(inbox)
        try slip.write(folder.appendingPathComponent(FiledSlip.fileName))
        let note = try vault.capture(share, filesRoot: root)
        XCTAssertEqual(note.lines.filter { $0.contains("roof.png") }.count, 1, note.body)
    }

    func testTheNoteOfAShareCanBeSavedAgain() throws {
        let root = vault.rootURL.appendingPathComponent(".staged", isDirectory: true)
        let id = UUID()
        let one = root.appendingPathComponent("\(id.uuidString)/0", isDirectory: true)
        try FileManager.default.createDirectory(at: one, withIntermediateDirectories: true)
        try Data("x".utf8).write(to: one.appendingPathComponent("roof.png"))
        // A file of his with that name stays as it is.
        let pictures = vault.rootURL.appendingPathComponent(SharedFiles.folder(for: "a.png"), isDirectory: true)
        try FileManager.default.createDirectory(at: pictures, withIntermediateDirectories: true)
        try Data("his".utf8).write(to: pictures.appendingPathComponent("roof.png"))
        // The Inbox was last written a while ago, so its date really changes.
        let url = vault.url(for: try vault.inboxNote().relativePath)
        try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSinceNow: -3600)], ofItemAtPath: url.path)
        var note = try vault.capture(CaptureItem(id: id, text: "Roof", files: ["\(id.uuidString)/0/roof.png"]), filesRoot: root)
        XCTAssertEqual(try String(contentsOf: pictures.appendingPathComponent("roof.png"), encoding: .utf8), "his")
        note.appendLine("- more", under: "Notes")
        XCTAssertNoThrow(try vault.save(note))
    }

    // MARK: A tick on a project's map

    private let tickLine = #"{"kind":"seedboardDone","words":"Order timber","board":"Shed","place":"project","targetID":"p-0123456789ab","key":"taaaaaaaaaaaa","when":"2027-01-15T08:00:00Z"}"#

    func testATickByKeyTicksTheOneTaskWhateverItsWords() throws {
        let read = CaptureOutbox.lines(in: Data((tickLine + "\n").utf8)).read
        let item = try XCTUnwrap(read.first?.item)
        let done = try XCTUnwrap(item.seedboardDone)
        XCTAssertTrue(done.namesItsTask)
        XCTAssertEqual(done.taskMark, "taaaaaaaaaaaa")
        // Written again, it says the same.
        let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601
        XCTAssertEqual(CaptureOutbox.lines(in: try e.encode(item)).read.first?.item.seedboardDone, done)

        try write("---\ntitle: Shed\ntype: project\nid: p-0123456789ab\n---\n# Shed\n\n## Tasks\n- [ ] Order timber\n- [ ] Order oak ^taaaaaaaaaaaa\n", "Projects/Shed.md")
        XCTAssertEqual(try vault.tickByKey(done, in: try index(), at: item.createdAt, now: item.createdAt), .ticked)
        XCTAssertEqual(try vault.loadNote(relativePath: "Projects/Shed.md").tasks.map(\.isDone), [false, true])
        XCTAssertEqual(try vault.tickByKey(done, in: try index(), at: item.createdAt, now: item.createdAt), .doneAlready)
        // The old door does nothing with it.
        XCTAssertFalse(try vault.tickSeedboardDone(done, among: try vault.allNotes()))
    }

    // The line has no id: what is remembered about it must be found again at the next look.
    func testATickLineIsTheSameLineAtEveryLook() throws {
        func id(_ line: String) throws -> UUID { try XCTUnwrap(CaptureOutbox.lines(in: Data(line.utf8)).read.first?.item.id) }
        XCTAssertEqual(try id(tickLine), try id(tickLine))
        XCTAssertNotEqual(try id(tickLine), try id(tickLine.replacingOccurrences(of: "taaaaaaaaaaaa", with: "taaaaaaaaaaab")))
        XCTAssertNotEqual(try id(tickLine), try id(tickLine.replacingOccurrences(of: "T08:", with: "T09:")))
        // Also one that names no moment; it is given up a day after the first look.
        let bare = tickLine.replacingOccurrences(of: #","when":"2027-01-15T08:00:00Z""#, with: "")
        XCTAssertEqual(try id(bare), try id(bare))
        let done = try XCTUnwrap(CaptureOutbox.lines(in: Data(bare.utf8)).read.first?.item.seedboardDone)
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(try vault.tickByKey(done, in: try index(), at: now, now: now, firstMiss: now - 3600), .wait)
        XCTAssertEqual(try vault.tickByKey(done, in: try index(), at: now, now: now, firstMiss: now - 25 * 3600), .notThere)
    }

    func testATickWaitsADayForItsTaskAndFindsAMovedOne() throws {
        let item = try XCTUnwrap(CaptureOutbox.lines(in: Data(tickLine.utf8)).read.first?.item)
        let done = try XCTUnwrap(item.seedboardDone)
        let hour: TimeInterval = 3600
        XCTAssertEqual(try vault.tickByKey(done, in: try index(), at: item.createdAt, now: item.createdAt + hour), .wait)
        // A day old: only after a second look, five minutes after the first (as a hand-over).
        XCTAssertEqual(try vault.tickByKey(done, in: try index(), at: item.createdAt, now: item.createdAt + 25 * hour), .wait)
        XCTAssertEqual(try vault.tickByKey(done, in: try index(), at: item.createdAt, now: item.createdAt + 25 * hour, firstMiss: item.createdAt + 25 * hour - 60), .wait)
        XCTAssertEqual(try vault.tickByKey(done, in: try index(), at: item.createdAt, now: item.createdAt + 25 * hour, firstMiss: item.createdAt), .notThere)
        // Its project is a file that is not downloaded: up to a week, whatever was missed.
        let away = NoteIndex.projectMayArrive(for: item, arriving: false, notesWaiting: 1, now: item.createdAt + 25 * hour)
        XCTAssertEqual(try vault.tickByKey(done, in: try index(), at: item.createdAt, now: item.createdAt + 25 * hour, arriving: away, firstMiss: item.createdAt), .wait)
        XCTAssertEqual(SeedboardTick.givenUp(["Order timber"]), "A tick from Seedboard was not used: \u{201C}Order timber\u{201D} is not in your notes.")
        XCTAssertEqual(try vault.tickByKey(done, in: try index(), at: item.createdAt, now: item.createdAt + 25 * hour, arriving: true), .wait)
        try write("---\ntitle: Other\ntype: project\n---\n# Other\n\n- [ ] Order timber ^taaaaaaaaaaaa\n", "Projects/Other.md")
        XCTAssertEqual(try vault.tickByKey(done, in: try index(), at: item.createdAt, now: item.createdAt + hour), .ticked)
    }

    // MARK: The review of the fix round

    // Review 2: the question about the reminders of a removed note that is back.
    func testTheReminderQuestionGoesWhenTheNoteIsBack() throws {
        try write("---\ntitle: Trip\ntype: project\n---\n# Trip\n\n- [ ] Pack ^t1a2b3c\n", "Projects/Trip.md")
        try write("---\ntitle: Boat\ntype: project\n---\n# Boat\n\n- [ ] Paint ^t1a2b3d\n", "Projects/Boat.md")
        let trip = try vault.loadNote(relativePath: "Projects/Trip.md"), boat = try vault.loadNote(relativePath: "Projects/Boat.md")
        try vault.trash(trip)
        XCTAssertNil(PutBack.place(of: trip, among: try vault.allNotes()))
        // Another note took the name: it is still not the removed one, and Put back says where.
        try write("---\ntitle: Trip\ntype: project\n---\n# Trip\n\n- [ ] Other ^t1a2b3e\n", "Projects/Trip.md")
        XCTAssertNil(PutBack.place(of: trip, among: try vault.allNotes()))
        let back = try vault.restore(try XCTUnwrap(vault.deletedNotes().first))
        XCTAssertEqual(PutBack.place(of: trip, among: try vault.allNotes())?.relativePath, back.relativePath)
        var line = SyncWait.Questions<Note>()
        line.ask(trip); line.ask(boat)
        line.drop { PutBack.place(of: $0, among: [back]) != nil }
        XCTAssertEqual(line.current?.relativePath, boat.relativePath)
    }

    // Review 7: what a repeating reminder leaves behind is no tick for the open task.
    func testACompletedReminderThatRepeatsIsNotStillThere() {
        func r(_ done: Bool, repeats: Bool = false) -> ReminderRecord {
            var one = ReminderRecord(identifier: "r", listName: "Trip", title: "Water the plants", isCompleted: done)
            one.repeats = repeats
            return one
        }
        func gone(_ all: [ReminderRecord]) -> Bool { !PutBack.gone(["t1a2b3c"], found: ["t1a2b3c": all]).isEmpty }
        XCTAssertTrue(gone([]))
        XCTAssertFalse(gone([r(false)]))
        XCTAssertFalse(gone([r(true)]), "a tick he made in Reminders")
        XCTAssertTrue(gone([r(true, repeats: true)]))
        XCTAssertTrue(gone([r(true), r(true)]))
        XCTAssertFalse(gone([r(true, repeats: true), r(false, repeats: true)]))
    }

    // Review 5: a put-back is remembered until its reminders were looked at.
    func testAPutBackIsRememberedOnceAndNotForEver() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        func w(_ path: String, _ marks: [String], _ at: Date) -> PutBack.Waiting { .init(root: "/notes", path: path, marks: marks, since: at) }
        var list = PutBack.adding(w("Projects/Trip.md", ["t1a2b3c"], now), to: [])
        list = PutBack.adding(w("Projects/Boat.md", ["t1a2b3e"], now), to: list)
        list = PutBack.adding(w("Projects/Trip.md", ["t1a2b3d"], now + 60), to: list)
        XCTAssertEqual(list, [w("Projects/Boat.md", ["t1a2b3e"], now), w("Projects/Trip.md", ["t1a2b3c", "t1a2b3d"], now + 60)])
        XCTAssertEqual(try JSONDecoder().decode([PutBack.Waiting].self, from: JSONEncoder().encode(list)), list)
        XCTAssertEqual(PutBack.current(list, now: now + 6 * 86_400), list)
        XCTAssertEqual(PutBack.current(list, now: now + 8 * 86_400), [])
    }

    // Review 6: a task made from another app's key keeps its mark, so only the line in the
    // note (`put-back:`) protects it. A device before build 425 does not read that line.
    func testAKeyedTaskPutBackIsNotCancelledByTheOtherDevice() async throws {
        let store = InMemoryRemindersStore(lists: ["Reminders"])
        var clock = Date()
        func device(_ id: String) -> SyncEngine {
            let e = SyncEngine(vault: vault, store: store, deviceID: id)
            e.now = { clock }
            return e
        }
        try write("---\ntitle: Shed\ntype: project\n---\n# Shed\n\n## Tasks\n- [ ] Order timber ^taaaaaaaaaaaa\n", "Projects/Shed.md")
        let mac = device("mac"), phone = device("phone")
        for _ in 0..<4 { try await mac.run(); clock += 4000; try await phone.run(); clock += 4000 }
        XCTAssertEqual(store.records.count, 1)
        // Removed and put back, twice: the second time counts as well.
        var stamps: [Date] = []
        for _ in 1...2 {
            let whole = try vault.loadNote(relativePath: "Projects/Shed.md")
            try vault.trash(whole)
            _ = try await mac.releaseReminders(of: whole, .delete)
            clock += 3600
            let back = try vault.restore(try XCTUnwrap(vault.deletedNotes().first), at: clock)
            stamps.append(try XCTUnwrap(PutBackStamp.moment(in: back)))
            XCTAssertEqual(back.withFreshMarks(for: ["taaaaaaaaaaaa"]).text, back.text)
            for _ in 1...3 { clock += 130; try await phone.run() }
            for _ in 1...3 { clock += 130; try await mac.run() }
            let task = try XCTUnwrap(try vault.loadNote(relativePath: "Projects/Shed.md").tasks.first)
            XCTAssertEqual(task.status, .open)
            XCTAssertEqual(task.id, "taaaaaaaaaaaa")
            XCTAssertEqual(store.records.values.filter { !$0.isCompleted }.count, 1)
            clock += 4000
            try await phone.run()
        }
        XCTAssertGreaterThan(stamps[1], stamps[0])
    }

    // The line names its tasks: the others of the note are not protected by it.
    func testPutBackNamesItsTasks() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let note = Note(relativePath: "Inbox.md", kind: .inbox, text: "# Inbox\n\n- [ ] One ^t1a2b3c\n- [ ] Two ^t1a2b3d\n- [ ] Three ^t1a2b3e\n")
        let one = note.saysPutBack(["t1a2b3c"], at: now)
        XCTAssertTrue(PutBackStamp.isNewer(in: one, than: now - 60, for: "t1a2b3c"))
        XCTAssertFalse(PutBackStamp.isNewer(in: one, than: now - 60, for: "t1a2b3d"))
        XCTAssertFalse(PutBackStamp.isNewer(in: one, than: now + 60, for: "t1a2b3c"))
        // A second one keeps the first for a week.
        XCTAssertEqual(PutBackStamp.marks(in: one.saysPutBack(["t1a2b3d"], at: now + 60)), ["t1a2b3c", "t1a2b3d"])
        XCTAssertEqual(PutBackStamp.marks(in: one.saysPutBack(["t1a2b3d"], at: now + 8 * 86_400)), ["t1a2b3d"])
        // Its own task is gone: no line, never one for the whole note.
        XCTAssertNil(note.saysPutBack(["t999999"], at: now).frontmatter.string(PutBackStamp.key))
        // The marks in the line are not tasks, and a line without marks speaks for all.
        XCTAssertEqual(NoteIndex(notes: [one]).taskMarks(), ["t1a2b3c", "t1a2b3d", "t1a2b3e"])
        XCTAssertFalse(Note(relativePath: "A.md", kind: .inbox, text: "---\nput-back: 2027-01-15T08:00:00Z ^t1a2b3c\n---\n# A\n").holdsTask(marked: "t1a2b3c"))
        var plain = note
        plain.frontmatter.set(PutBackStamp.key, PutBackStamp.words(for: now))
        XCTAssertTrue(PutBackStamp.isNewer(in: plain, than: now - 60, for: "t1a2b3d"))
    }

    func testUndoOfMakeProjectSaysPutBackOnlyForAnIdeaWithAMark() throws {
        for mark in ["", " ^taaaaaaaaaaaa"] {
            let line = "- [ ] Build a shed" + mark
            try write("---\ntitle: Inbox\ntype: inbox\n---\n# Inbox\n\n## Tasks\n\n", "Inbox.md")
            let undo = MakeProject.UndoSlip(key: "k", projectPath: "Projects/Shed.md", projectID: "p-0123456789ab", title: "Shed", words: "Build a shed",
                                            inboxPath: "Inbox.md", taken: [.init(index: 8, line: line)], isTask: true, taskID: mark.isEmpty ? nil : "taaaaaaaaaaaa")
            guard case .back = vault.putIdeaBack(undo) else { return XCTFail("not back") }
            let inbox = try vault.loadNote(relativePath: "Inbox.md")
            XCTAssertTrue(inbox.text.contains(line))
            XCTAssertEqual(PutBackStamp.moment(in: inbox) != nil, !mark.isEmpty)
        }
    }

    // MARK: Make project and the template

    func testSampleTasksAndAnsweredQuestionsStayOut() throws {
        let template = "# {{title}}\n\n## Outcome\n\nWhat does \"done\" look like?\nWrite it as a picture.\n\n- Who sees it?\n\n## Why\n\nWhat changes?\n\n## Tasks\n\n- [ ] Define the outcome #next >2027-01-01\n    - [ ] A step\n    a line under it\n- [x] Folder made\n- [-] Called off\n\n## Checklist\n\n- [ ] Sample\n\n## Notes\n"
        func make(_ a: MakeProject.Answers) throws -> Note {
            let made = try vault.projectToMake(answers: a, key: "k", words: "Shed", template: .text(template), today: DateOnly(year: 2026, month: 12, day: 30))
            XCTAssertNil(made.remark)
            return made.note
        }
        let note = try make(.init(name: "Shed", doneWhen: "Is it dry?", firstStep: "Measure"))
        XCTAssertEqual(note.tasks.map(\.title), ["Folder made", "Called off", "Measure"])
        XCTAssertTrue(note.body.contains("## Outcome\n\nWrite it as a picture.\n\n- Who sees it?\n\nIs it dry?\n\n## First step\n\nMeasure\n\n## Why\n\nWhat changes?\n"), note.body)
        XCTAssertTrue(note.body.contains("    a line under it"), note.body)
        XCTAssertTrue(note.body.contains("## Checklist\n\n## Notes"), note.body)
        // Nothing answered: no task at all, and every question stays.
        let bare = try make(.init(name: "Barn"))
        XCTAssertTrue(bare.openTasks.isEmpty)
        XCTAssertTrue(bare.body.contains("What does \"done\" look like?"))
        // New > Project is as it was.
        try write(template, "Templates/Project.md")
        XCTAssertEqual(try vault.createNote(kind: .project, title: "Plain").openTasks.count, 3)
    }
}

private extension CaptureItem {
    static func probeLine(_ text: String) throws -> String {
        let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601
        return String(decoding: try e.encode(CaptureItem(text: text)), as: UTF8.self)
    }
}
