import XCTest

/// Build 406: the pictures of the picture guide (How it works), on the iPhone, with the test
/// notes only (invented). Runs only when a folder is named (`TEST_RUNNER_LOOK_DIR`);
/// `TEST_RUNNER_NIGHT=1` takes them by night. Skipped everywhere else (GitHub's run included):
/// it proves nothing, it only takes pictures.
///
/// Each picture is the whole screen plus a small JSON file: where each numbered circle goes,
/// read from the frame of the element it points at, so the circles land on the right spot by
/// themselves. `Tools/guide-pictures.py` turns both into `Docs/Pictures/` and `guide-marks.json`.
#if os(iOS)
final class GuidePictures406: XCTestCase {
    private var app: XCUIApplication!
    private var folder: String?

    enum Spot { case leading, trailing, center, top, bottom }

    override func setUpWithError() throws {
        let env = ProcessInfo.processInfo.environment
        folder = env["TEST_RUNNER_LOOK_DIR"] ?? env["LOOK_DIR"]
        try XCTSkipIf(folder == nil, "Pictures only when TEST_RUNNER_LOOK_DIR is set.")
        continueAfterFailure = true
        app = XCUIApplication()
        app.launchArguments += ["-paragon-test-vault"]
        if night == "night" { app.launchArguments += ["-paragon-night"] }
    }

    private var night: String {
        let env = ProcessInfo.processInfo.environment
        return (env["TEST_RUNNER_NIGHT"] ?? env["NIGHT"]) == "1" ? "night" : "day"
    }

    private func launch(_ extra: [String] = []) {
        app.launchArguments += extra
        app.launch()
    }

    private func element(_ id: String) -> XCUIElement {
        let tabs = ["tab.today": "Today", "tab.plan": "Plan", "tab.actions": "Actions", "tab.inbox": "Inbox"]
        if id == "tab.browse" {
            return app.tabBars.buttons.matching(NSPredicate(format: "label == %@ OR label == %@", "Browse", "Search")).firstMatch
        }
        if let title = tabs[id] { return app.tabBars.buttons[title] }
        return app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    @discardableResult
    private func press(_ id: String, _ wait: TimeInterval = 20) -> Bool {
        let e = element(id)
        guard e.waitForExistence(timeout: wait) else { print("NOTE: no \(id)"); return false }
        e.tap()
        return true
    }

    private func browseRow(_ id: String) {
        press("tab.browse", 60)
        let row = element(id)
        var drags = 0
        while drags < 6, !(row.waitForExistence(timeout: 2) && row.isHittable) {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35)))
            drags += 1
        }
        row.tap()
    }

    private func openProject() {
        browseRow("browse.Projects")
        press("note.Projects/Plan the Kungsleden trip.md")
        _ = element("note.title").waitForExistence(timeout: 20)
    }

    /// The whole screen and where its circles go (points, from the top left of the screen).
    private func shot(_ name: String, _ marks: [(Int, String, Spot)] = [], settle: UInt32 = 2) {
        guard let folder else { return }
        sleep(settle)
        let screen = app.windows.firstMatch.frame
        var placed: [[String: Double]] = []
        for (n, id, spot) in marks {
            let e = element(id)
            guard e.exists, !e.frame.isEmpty else { print("NOTE: circle \(n) of \(name): no \(id)"); continue }
            let f = e.frame
            let p: CGPoint
            switch spot {
            case .leading: p = CGPoint(x: max(12, f.minX - 12), y: f.midY)
            case .trailing: p = CGPoint(x: min(screen.width - 12, f.maxX + 12), y: f.midY)
            case .center: p = CGPoint(x: f.midX, y: f.midY)
            case .top: p = CGPoint(x: f.midX, y: max(12, f.minY - 2))
            case .bottom: p = CGPoint(x: f.midX, y: min(screen.height - 12, f.maxY + 2))
            }
            guard screen.contains(p) else { print("NOTE: circle \(n) of \(name) is off screen"); continue }
            placed.append(["n": Double(n), "x": Double(p.x), "y": Double(p.y)])
        }
        let base = URL(fileURLWithPath: folder)
        try? XCUIScreen.main.screenshot().pngRepresentation
            .write(to: base.appendingPathComponent("\(name)-\(night).png"))
        let info: [String: Any] = ["width": Double(screen.width), "height": Double(screen.height), "marks": placed]
        if let data = try? JSONSerialization.data(withJSONObject: info, options: [.sortedKeys]) {
            try? data.write(to: base.appendingPathComponent("\(name)-\(night).json"))
        }
    }

    func test01StartScreen() {
        launch(["-paragon-start-screen"])
        _ = element("start.screen").waitForExistence(timeout: 60)
        shot("guide-start", [(1, "start.due", .leading), (2, "start.inbox", .leading), (3, "start.new", .leading)])
    }

    func test02Capture() {
        launch()
        press("tab.today", 60)
        press("capture.open")
        let field = element("capture.text")
        if field.waitForExistence(timeout: 20) {
            field.tap()
            field.typeText("Call the dentist tomorrow 14:00")
        }
        shot("guide-capture", [(1, "capture.text", .leading), (2, "capture.dueChip", .leading),
                               (3, "capture.dictate", .leading), (4, "capture.save", .leading)])
    }

    func test03Inbox() {
        launch()
        press("tab.inbox", 60)
        press("inbox.Call the bank about the ferry")
        _ = element("inbox.quad.file").waitForExistence(timeout: 10)
        shot("guide-inbox", [(1, "inbox.Call the bank about the ferry", .leading), (2, "inbox.quad.file", .top),
                             (3, "inbox.notes", .leading), (4, "capture.open", .leading), (5, "sync.status", .leading)])
    }

    func test04Today() {
        launch()
        press("tab.today", 60)
        _ = element("today.one").waitForExistence(timeout: 20)
        shot("guide-today", [(1, "today.band.due", .leading), (2, "today.one", .bottom), (3, "today.note", .bottom),
                             (4, "today.startDay", .bottom), (5, "today.closeDay", .bottom), (6, "capture.open", .leading)])
    }

    func test05OneThing() {
        launch()
        press("tab.today", 60)
        press("today.one")
        _ = element("one.heading").waitForExistence(timeout: 20)
        shot("guide-one", [(1, "one.title", .leading), (2, "one.why", .leading), (3, "one.done", .leading),
                           (4, "one.notNow", .leading), (5, "one.focus", .leading)])
    }

    func test06Picking() {
        launch()
        press("tab.today", 60)
        press("today.startDay")
        _ = element("startDay.screen").waitForExistence(timeout: 20)
        let pick = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'startDay.pick.'")).firstMatch
        if pick.waitForExistence(timeout: 10) { pick.tap() }
        sleep(1)
        // A task with no time asks How long? first: give it 30 minutes, so it is picked.
        let half = app.buttons["30 min"].firstMatch
        if half.waitForExistence(timeout: 5) { half.tap() }
        sleep(1)
        let firstPick = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'startDay.pick.'")).firstMatch
        shot("guide-picking", [(1, "startDay.screen", .leading), (2, "startDay.newAction", .leading),
                               (3, firstPick.exists ? firstPick.identifier : "startDay.pick", .leading),
                               (4, "picking.plan", .leading), (5, "picking.done", .leading)])
    }

    func test07Plan() {
        launch()
        press("tab.plan", 60)
        _ = element("plan.today").waitForExistence(timeout: 20)
        let tile = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'plan.task.'")).firstMatch
        shot("guide-plan", [(1, "plan.previousDay", .bottom), (2, tile.exists ? tile.identifier : "plan.task", .leading),
                            (3, "plan.week", .bottom), (4, "plan.today", .bottom)])
    }

    func test08CloseTheDay() {
        launch()
        press("tab.today", 60)
        press("today.closeDay")
        _ = element("closeDay.screen").waitForExistence(timeout: 20)
        let first = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'closeDay.first.'")).firstMatch
        shot("guide-close-day", [(1, first.exists ? first.identifier : "closeDay.first", .leading),
                                 (2, "closeDay.lookingBack", .leading), (3, "closeDay.plannedWorked", .leading),
                                 (4, "sheet.action", .leading)])
    }

    func test09TaskMenu() {
        launch()
        openProject()
        let task = element("task.Book the night train")
        if task.waitForExistence(timeout: 20) { task.press(forDuration: 1.2) }
        _ = element("task.menu.someday").waitForExistence(timeout: 10)
        shot("guide-task-menu", [(1, "task.menu.someday", .leading), (2, "task.menu.person", .leading)])
    }

    func test10Note() {
        launch()
        openProject()
        shot("guide-note", [(1, "note.path", .leading), (2, "note.frontmatter", .leading), (3, "note.more", .leading),
                            (4, "task.Book the night train", .leading)])
    }

    func test11Goal() {
        launch()
        browseRow("browse.Goals")
        if !press("goal.Goals/Walk the Kungsleden in one go.md") { press("note.Goals/Walk the Kungsleden in one go.md", 5) }
        _ = element("note.title").waitForExistence(timeout: 20)
        shot("guide-goal", [(1, "goal.target", .leading), (2, "goal.measure", .leading),
                            (3, "goal.horizon", .leading), (4, "goal.number", .leading)])
    }

    func test12Review() {
        launch()
        browseRow("browse.Weekly review")
        press("review.step.3")
        shot("guide-review", [(1, "review.strip.name", .leading), (2, "review.step.3", .bottom),
                              (3, "review.stats", .leading), (4, "review.done", .leading)])
    }

    func test13Browse() {
        launch()
        press("tab.browse", 60)
        _ = element("browse.ask").waitForExistence(timeout: 20)
        shot("guide-browse", [(1, "tab.browse", .top), (2, "browse.Search", .leading), (3, "browse.ask", .leading),
                              (4, "browse.Projects", .leading), (5, "browse.settings", .leading)])
    }

    func test14Jump() {
        launch()
        press("tab.browse", 60)
        press("browse.Search")
        let field = element("jump.field")
        if field.waitForExistence(timeout: 20) { field.typeText("sync") }
        shot("guide-jump", [(1, "jump.field", .leading), (2, "jump.hint", .leading)])
    }

    func test15Map() {
        launch()
        openProject()
        if press("note.more") { press("note.showOnMap", 10) }
        shot("guide-map", [], settle: 4)
    }

    func test16PutBack() {
        launch()
        openProject()
        let task = element("task.Book the night train")
        if task.waitForExistence(timeout: 20) { task.press(forDuration: 1.2) }
        press("task.menu.someday", 10)
        press("tab.browse")
        press("tab.browse")
        browseRow("browse.Where did it go?")
        _ = element("putaway.back.Book the night train").waitForExistence(timeout: 20)
        shot("guide-put-back", [(1, "putaway.row.Book the night train", .leading),
                                (2, "putaway.back.Book the night train", .leading)])
    }

    func test17Settings() {
        launch()
        press("tab.browse", 60)
        press("browse.settings")
        _ = element("settings.search").waitForExistence(timeout: 30)
        shot("guide-settings", [(1, "settings.search", .leading), (2, "settings.tile.Safety", .top),
                                (3, "settings.safety.summary", .leading)])
    }

    func test18Recording() {
        launch(["-paragon-voice-demo"])
        _ = element("voiceLive.page").waitForExistence(timeout: 60)
        sleep(10)
        shot("guide-record", [(1, "voiceLive.clock", .leading), (2, "voiceLive.points", .leading),
                              (3, "voiceLive.words", .leading)], settle: 0)
    }

    func test19Focus() {
        launch()
        openProject()
        let task = element("task.Book the night train")
        if task.waitForExistence(timeout: 20) { task.press(forDuration: 1.2) }
        let focus = app.buttons["Start the clock"].firstMatch
        if focus.waitForExistence(timeout: 10) { focus.tap() }
        _ = element("focus.bar").waitForExistence(timeout: 15)
        shot("guide-focus", [(1, "focus.clock", .top), (2, "focus.pause", .top), (3, "focus.stop", .top)], settle: 4)
    }
}
#endif
