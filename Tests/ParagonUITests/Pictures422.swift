import XCTest

/// Build 422, pictures for the look round only (never part of a normal run): Make project on
/// the iPhone and the Mac, and build 421's Material panel, chooser and Show page on the Mac.
/// Runs only when a folder is named (`TEST_RUNNER_LOOK_DIR`).
final class Pictures422: XCTestCase {
    private var app: XCUIApplication!
    private var folder: String?

    private var isNight: Bool {
        let env = ProcessInfo.processInfo.environment
        return (env["TEST_RUNNER_NIGHT"] ?? env["NIGHT"]) == "1"
    }

    override func setUpWithError() throws {
        let env = ProcessInfo.processInfo.environment
        folder = env["TEST_RUNNER_LOOK_DIR"] ?? env["LOOK_DIR"]
        // GitHub's Mac job names a look folder for every test, so the folder alone is no
        // sign of a picture round (build 423: these ran there and failed).
        try XCTSkipIf(folder == nil || (env["TEST_RUNNER_PICTURES"] ?? env["PICTURES"]) != "1",
                      "Pictures only with TEST_RUNNER_PICTURES=1 and TEST_RUNNER_LOOK_DIR.")
        continueAfterFailure = true
    }

    private func launch(_ more: [String] = [], link: String? = nil) {
        app = XCUIApplication()
        app.launchArguments += ["-paragon-test-vault", "-inbox.notesFolded", "NO"] + more
        app.launchArguments += [isNight ? "-paragon-night" : "-paragon-day"]
        if let link { app.launchEnvironment["PARAGON_OPEN_LINK"] = link }
        app.launch()
    }

    private func look(_ name: String) {
        guard let folder else { return }
        sleep(1)
        #if os(macOS)
        let prefix = "mac"
        #else
        let prefix = "iphone"
        #endif
        let file = "\(prefix)-\(name)-\(isNight ? "night" : "day")"
        #if os(macOS)
        // The Mac's test runner cannot write outside its own box: the pictures go into the result.
        let sheet = app.sheets.firstMatch
        if sheet.exists {
            let shot = XCTAttachment(screenshot: sheet.screenshot())
            shot.name = "\(file)-sheet"
            shot.lifetime = .keepAlways
            add(shot)
        }
        for (index, window) in app.windows.allElementsBoundByIndex.enumerated() {
            let shot = XCTAttachment(screenshot: window.screenshot())
            shot.name = "\(file)-w\(index)"
            shot.lifetime = .keepAlways
            add(shot)
        }
        #else
        try? XCUIScreen.main.screenshot().pngRepresentation
            .write(to: URL(fileURLWithPath: folder).appendingPathComponent("\(file).png"))
        #endif
    }

    private func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private func press(_ target: XCUIElement) {
        #if os(macOS)
        target.click()
        #else
        target.tap()
        #endif
    }

    private func goToInbox() {
        #if os(macOS)
        let row = element("sidebar.Inbox")
        #else
        let row = app.tabBars.buttons["Inbox"].firstMatch
        #endif
        XCTAssertTrue(row.waitForExistence(timeout: 90), "No way to the Inbox.")
        press(row)
    }

    /// The Inbox with a plain idea and a recorded one, the page, and the recorded thought's page.
    func test1InboxPageAndVoiceNote() {
        launch(["-paragon-idea-sample", "-paragon-voice-idea-sample"])
        goToInbox()
        let doors = app.descendants(matching: .any).matching(identifier: "inbox.note.makeProject")
        XCTAssertTrue(doors.firstMatch.waitForExistence(timeout: 30), "No Make project… in the Inbox.")
        look("1-inbox")
        // The recorded thought's line.
        let open = element("inbox.note.open")
        XCTAssertTrue(open.exists, "No Open on the voice line.")
        // Make project… on the recorded thought: the row with Open beside it.
        let all = doors.allElementsBoundByIndex
        let voiceDoor = all.min { abs($0.frame.midY - open.frame.midY) < abs($1.frame.midY - open.frame.midY) } ?? doors.firstMatch
        press(voiceDoor)
        XCTAssertTrue(element("makeProject.name").waitForExistence(timeout: 20), "The page did not open.")
        look("2-page-voice")
        press(element("makeProject.deadline.day"))
        look("3-page-calendar")
        press(element("sheet.cancel"))
        XCTAssertTrue(element("makeProject.name").waitForNonExistence(timeout: 10), "Cancel left the page open.")
        press(open)
        XCTAssertTrue(element("page.makeProject").waitForExistence(timeout: 20), "The voice note's page has no Make project….")
        look("4-voice-note")
    }

    /// The plain idea becomes a project: the page filled in, an early press without a name,
    /// and the project it makes.
    func test2MakeTheProject() {
        launch(["-paragon-idea-sample"])
        goToInbox()
        let door = element("inbox.note.makeProject")
        XCTAssertTrue(door.waitForExistence(timeout: 30), "No Make project… in the Inbox.")
        press(door)
        let name = element("makeProject.name")
        XCTAssertTrue(name.waitForExistence(timeout: 20), "The page did not open.")
        for (id, words) in [("makeProject.doneWhen", "Four bikes stand dry and the hall is free."),
                            ("makeProject.why", "We trip over the bikes every morning."),
                            ("makeProject.firstStep", "Measure the yard"),
                            ("makeProject.obstacles", "Frost in January, and the neighbour's fence")] {
            let box = element(id)
            press(box)
            box.typeText(words)
        }
        press(element("makeProject.deadline.threeMonths"))
        #if os(macOS)
        element("makeProject.shared").switches.firstMatch.exists
            ? element("makeProject.shared").switches.firstMatch.click() : element("makeProject.shared").click()
        app.sheets.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).scroll(byDeltaX: 0, deltaY: -400)
        #else
        press(element("makeProject.shared"))
        #endif
        look("5-page-filled")
        press(element("makeProject.make"))
        XCTAssertTrue(name.waitForNonExistence(timeout: 20), "The page stayed open.")
        sleep(2)
        look("6-project")
        #if os(iOS)
        app.swipeUp()
        look("7-project-lower")
        #endif
    }

    #if os(iOS)
    /// After Stop on the recording page: Make project…, then the page with what was said.
    func test3AfterStop() {
        launch(["-paragon-voice-demo"])
        let door = element("voiceLive.makeProject")
        XCTAssertTrue(door.waitForExistence(timeout: 240), "The page after Stop has no Make project….")
        look("8-after-stop")
        door.tap()
        XCTAssertTrue(element("makeProject.name").waitForExistence(timeout: 20), "The page did not open from the recording.")
        look("9-page-from-recording")
        // An early press with the name emptied: nothing is made, the page says what is missing.
        let name = element("makeProject.name")
        name.tap()
        name.press(forDuration: 1.2)
        if app.menuItems["Select All"].waitForExistence(timeout: 3) { app.menuItems["Select All"].tap() }
        name.typeText(XCUIKeyboardKey.delete.rawValue)
        element("makeProject.make").tap()
        XCTAssertTrue(element("makeProject.problem").waitForExistence(timeout: 5), "An early press said nothing.")
        look("10-page-no-name")
    }
    #endif

    #if os(macOS)
    /// On the Mac, Tab in an answer box goes to the next question and types no tab.
    func test6TabMovesOn() {
        launch(["-paragon-idea-sample"])
        goToInbox()
        let door = element("inbox.note.makeProject")
        XCTAssertTrue(door.waitForExistence(timeout: 30), "No Make project… in the Inbox.")
        door.click()
        let first = element("makeProject.doneWhen")
        XCTAssertTrue(first.waitForExistence(timeout: 20), "The page did not open.")
        first.click()
        first.typeText("dry bikes\tfree hall")
        XCTAssertEqual(first.value as? String, "dry bikes", "Tab typed into the first answer.")
        XCTAssertEqual(element("makeProject.why").value as? String, "free hall", "Tab did not go to the next question.")
        app.typeKey(.tab, modifierFlags: .shift)
        app.typeText("!")
        XCTAssertEqual(first.value as? String, "dry bikes!", "Shift-Tab did not go back.")
        app.typeKey(.escape, modifierFlags: [])
        XCTAssertTrue(first.waitForNonExistence(timeout: 10), "Escape did not cancel.")
    }

    /// Build 421 on the Mac: the chooser, then the Material panel with what was picked.
    func test4ChooserAndMaterial() {
        launch(["-paragon-material-sample"],
               link: "amspara-pick://capture?text=Ferry%20timetable&url=https%3A%2F%2Fexample.com%2Fferry&pick=project&note=1")
        XCTAssertTrue(element("pick.words").waitForExistence(timeout: 60), "The chooser did not open.")
        look("11-chooser")
        let pick = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "pick.project.")).firstMatch
        XCTAssertTrue(pick.waitForExistence(timeout: 10), "No project on the chooser.")
        pick.click()
        XCTAssertTrue(element("pick.words").waitForNonExistence(timeout: 10), "The chooser stayed open.")
        element("sidebar.Projects").click()
        let row = element("note.Projects/Plan the Kungsleden trip.md")
        XCTAssertTrue(row.waitForExistence(timeout: 20), "No trip in Projects.")
        row.click()
        sleep(2)
        let window = app.windows.firstMatch
        window.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.45)).scroll(byDeltaX: 0, deltaY: -160)
        look("12-material")
        window.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.45)).scroll(byDeltaX: 0, deltaY: -160)
        look("12b-material")
    }

    /// Build 421 on the Mac: Settings › Quick capture › Hand-overs not read › Show.
    func test5ShowPage() {
        launch(["-paragon-unread-sample"])
        XCTAssertTrue(element("sidebar.Inbox").waitForExistence(timeout: 60), "The app did not open.")
        app.typeKey(",", modifierFlags: .command)
        let show = element("settings.capture.unread.show")
        if !show.waitForExistence(timeout: 15) {
            look("13-settings-without-show")
            XCTFail("No Show in Settings.")
            return
        }
        look("13-settings")
        show.click()
        sleep(2)
        look("14-show-page")
    }
    #endif
}
