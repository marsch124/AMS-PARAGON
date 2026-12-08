import XCTest

/// Build 394: the How it works pictures of the parts changed in 394, on the iPhone. Runs only
/// when a folder is named (`TEST_RUNNER_LOOK_DIR`); `TEST_RUNNER_NIGHT=1` takes them by night.
/// Skipped everywhere else (GitHub's run included): it proves nothing, it only takes pictures.
#if os(iOS)
final class GuidePictures394: XCTestCase {
    private var app: XCUIApplication!
    private var folder: String?

    override func setUpWithError() throws {
        let env = ProcessInfo.processInfo.environment
        folder = env["TEST_RUNNER_LOOK_DIR"] ?? env["LOOK_DIR"]
        try XCTSkipIf(folder == nil, "Pictures only when TEST_RUNNER_LOOK_DIR is set.")
        continueAfterFailure = true
        app = XCUIApplication()
        app.launchArguments += ["-paragon-test-vault"]
        if (env["TEST_RUNNER_NIGHT"] ?? env["NIGHT"]) == "1" { app.launchArguments += ["-paragon-night"] }
        app.launch()
    }

    private var night: String { (ProcessInfo.processInfo.environment["TEST_RUNNER_NIGHT"] ?? ProcessInfo.processInfo.environment["NIGHT"]) == "1" ? "night" : "day" }

    private func look(_ name: String) {
        guard let folder else { return }
        sleep(1)
        try? XCUIScreen.main.screenshot().pngRepresentation
            .write(to: URL(fileURLWithPath: folder).appendingPathComponent("\(name)-\(night).png"))
    }

    private func element(_ id: String) -> XCUIElement {
        // The round Browse button and the tabs are found by their titles (as ScreenTests does).
        if id == "tab.browse" {
            return app.tabBars.buttons.matching(NSPredicate(format: "label == %@ OR label == %@", "Browse", "Search")).firstMatch
        }
        return app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private func press(_ id: String, _ wait: TimeInterval = 20) {
        let e = element(id)
        guard e.waitForExistence(timeout: wait) else { XCTFail("No \(id)"); return }
        e.tap()
    }

    private func browseRow(_ id: String) {
        press("tab.browse", 60)
        let row = element(id)
        var drags = 0
        while drags < 5, !row.waitForExistence(timeout: 2) {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)))
            drags += 1
        }
        row.tap()
    }

    func testJumpPage() {
        press("tab.browse", 60)
        press("browse.Search")
        let field = element("jump.field")
        XCTAssertTrue(field.waitForExistence(timeout: 20))
        look("01-jump-empty")
        field.typeText("sync")
        look("02-jump-sync")
    }

    func testTaskMenuSomedayAndPutBack() {
        browseRow("browse.Projects")
        press("note.Projects/Plan the Kungsleden trip.md")
        let task = element("task.Book the night train")
        XCTAssertTrue(task.waitForExistence(timeout: 20))
        task.press(forDuration: 1.2)
        XCTAssertTrue(element("task.menu.someday").waitForExistence(timeout: 10))
        look("03-task-menu")
        element("task.menu.someday").tap()
        // Back to Browse's top, then Where did it go?
        press("tab.browse")
        press("tab.browse")
        browseRow("browse.Where did it go?")
        XCTAssertTrue(element("putaway.back.Book the night train").waitForExistence(timeout: 20))
        look("04-where-did-it-go")
        element("putaway.back.Book the night train").tap()
        usleep(600_000)
        look("05-put-back-message")
    }

    func testShowOnTheMap() {
        browseRow("browse.Projects")
        press("note.Projects/Plan the Kungsleden trip.md")
        press("note.more")
        press("note.showOnMap", 10)
        sleep(1)
        look("06-show-on-map")
    }

    func testReviewStrip() {
        browseRow("browse.Weekly review")
        press("review.step.8")
        sleep(1)
        look("07-review-strip")
    }
}
#endif
