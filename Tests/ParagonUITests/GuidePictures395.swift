import XCTest

/// Build 395: the How it works pictures of the indigo Weekly review and Done (was teal), on the
/// iPhone. Runs only when a folder is named (`TEST_RUNNER_LOOK_DIR`), as `GuidePictures394`.
#if os(iOS)
final class GuidePictures395: XCTestCase {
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
        if id == "tab.browse" {
            return app.tabBars.buttons.matching(NSPredicate(format: "label == %@ OR label == %@", "Browse", "Search")).firstMatch
        }
        return app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private func browseRow(_ id: String) {
        let tab = element("tab.browse")
        XCTAssertTrue(tab.waitForExistence(timeout: 60))
        tab.tap()
        let row = element(id)
        var drags = 0
        while drags < 5, !row.waitForExistence(timeout: 2) {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)))
            drags += 1
        }
        row.tap()
    }

    func testReviewIndigo() {
        browseRow("browse.Weekly review")
        let step = element("review.step.3")
        if step.waitForExistence(timeout: 20) { step.tap() }
        // No + New at the top of the Weekly review any more (build 395).
        XCTAssertFalse(element("list.newNote").exists, "The + is still on the Weekly review")
        look("08-review-indigo")
    }

    func testDoneIndigo() {
        browseRow("browse.Done")
        sleep(2)
        look("09-done-indigo")
    }

    func testWhereDidItGoHasNoPlus() {
        browseRow("browse.Where did it go?")
        sleep(2)
        XCTAssertFalse(element("list.newNote").exists, "The + is still on Where did it go?")
        look("10-where-no-plus")
    }

    /// Recent is not a Browse row on the phone (it sits under All); the same toolbar guard
    /// (`SidebarSection.withoutNewButton`) covers it, and it was seen without + on the Mac.
    func testDoneAndDeletedHaveNoPlus() {
        for id in ["browse.Done", "browse.Deleted"] {
            browseRow(id)
            sleep(2)
            XCTAssertFalse(element("list.newNote").exists, "The + is still on \(id)")
            app.navigationBars.buttons.firstMatch.tap()
        }
    }
}
#endif
