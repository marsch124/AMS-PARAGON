import XCTest

/// Build 423, pictures for the look round only (never part of a normal run): the date window's
/// alarm line and the line in Settings › Reminders sync. The question, the rows and the
/// project page are pictured by the build's own screen test. Runs only when a folder is named
/// (`TEST_RUNNER_LOOK_DIR`); `TEST_RUNNER_NIGHT=1` for night.
final class Pictures423: XCTestCase {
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
        app = XCUIApplication()
        app.launchArguments += ["-paragon-test-vault", "-paragon-alarm-sample", isNight ? "-paragon-night" : "-paragon-day"]
        app.launch()
    }

    private func look(_ name: String) {
        sleep(1)
        let file = "423-\(name)-\(isNight ? "night" : "day")"
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = file
        shot.lifetime = .keepAlways
        add(shot)
        #if os(iOS)
        guard let folder else { return }
        try? XCUIScreen.main.screenshot().pngRepresentation
            .write(to: URL(fileURLWithPath: folder).appendingPathComponent("\(file).png"))
        #endif
    }

    private func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    /// A task's date window: the line under the tabs says when Apple Reminders rings.
    func test1DateWindow() {
        #if os(macOS)
        let actions = element("sidebar.All actions")
        #else
        let actions = app.tabBars.buttons["Actions"].firstMatch
        #endif
        XCTAssertTrue(actions.waitForExistence(timeout: 30), "No way to Actions.")
        #if os(macOS)
        actions.click()
        #else
        actions.tap()
        #endif
        let row = element("task.Book the ferry")
        XCTAssertTrue(row.waitForExistence(timeout: 20), "No ferry task in Actions.")
        #if os(macOS)
        row.rightClick()
        let when = app.menuItems["Reschedule"].firstMatch
        XCTAssertTrue(when.waitForExistence(timeout: 10), "No Reschedule in the task's menu.")
        when.hover()
        when.click()
        let pick = app.menuItems["Pick a date\u{2026}"].firstMatch
        XCTAssertTrue(pick.waitForExistence(timeout: 10), "No Pick a date… in Reschedule.")
        pick.click()
        #else
        row.press(forDuration: 1.2)
        let when = app.buttons["Reschedule"].firstMatch
        XCTAssertTrue(when.waitForExistence(timeout: 10), "No Reschedule in the task's menu.")
        when.tap()
        let pick = app.buttons["Pick a date\u{2026}"].firstMatch
        XCTAssertTrue(pick.waitForExistence(timeout: 10), "No Pick a date… in Reschedule.")
        pick.tap()
        #endif
        XCTAssertTrue(element("task.window.pages").waitForExistence(timeout: 20), "The date window did not open.")
        look("4-date-window")
    }

    /// Settings › Reminders sync: where this device stands.
    func test2Settings() {
        #if os(macOS)
        XCTAssertTrue(element("sidebar.Today").waitForExistence(timeout: 90), "The app did not start.")
        app.typeKey(",", modifierFlags: .command)
        #else
        let browse = app.tabBars.buttons["Browse"].firstMatch
        XCTAssertTrue(browse.waitForExistence(timeout: 30), "No Browse tab. State \(app.state.rawValue). Buttons: \(app.buttons.allElementsBoundByIndex.prefix(12).map { $0.identifier + "/" + $0.label })")
        browse.tap()
        let gear = element("browse.settings")
        XCTAssertTrue(gear.waitForExistence(timeout: 20), "No gear in Browse.")
        gear.tap()
        #endif
        let line = element("settings.alarms")
        var tries = 0
        while !line.exists || !line.isHittable, tries < 14 {
            #if os(macOS)
            app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6)).scroll(byDeltaX: 0, deltaY: -260)
            #else
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            from.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35)))
            #endif
            tries += 1
        }
        XCTAssertTrue(line.exists, "Settings has no alarm line.")
        look("5-settings")
    }
}
