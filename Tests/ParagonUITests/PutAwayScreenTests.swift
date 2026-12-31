import XCTest

/// Build 393 (his pick 24): the page **Where did it go?** opens and, on a fresh test vault where
/// nothing was put away on this device, says so. Found by identifier only (`putaway.empty`).
/// Written in build 393 and not run by the lane that wrote it; CI is the first to run it.
final class PutAwayScreenTests: XCTestCase {
    private var app: XCUIApplication!
    private let appears: TimeInterval = 60

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-paragon-test-vault", "-paragon-settings-block-open"]
        #if os(macOS)
        app.launchArguments += ["-ApplePersistenceIgnoreState", "YES"]
        #endif
        app.launch()
    }

    override func tearDownWithError() throws {
        app.terminate()
    }

    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    func testWhereDidItGoSaysNothingWasPutAwayYet() {
        #if os(macOS)
        let row = element("sidebar.Where did it go?")
        XCTAssertTrue(row.waitForExistence(timeout: appears), "The sidebar has no Where did it go? row.")
        row.click()
        #else
        let browse = app.tabBars.buttons
            .matching(NSPredicate(format: "label == %@ OR label == %@", "Browse", "Search")).firstMatch
        XCTAssertTrue(browse.waitForExistence(timeout: appears), "The Browse tab is not there.")
        // 31 Dec 2026 (GitHub run 52849394462): as the first test on a slow machine the question
        // about the calendar came up with the press on Browse, and the drags moved another page.
        for _ in 0..<3 {
            browse.tap()
            if element("browse.Projects").waitForExistence(timeout: 10) { break }
        }
        let row = element("browse.Where did it go?")
        var drags = 0
        // 10 Dec 2026: 8 drags from the middle (was 4 from 0.75, which a slow GitHub machine
        // could spend on the tab bar), so the row near the foot of Browse is always reached.
        while drags < 8, !(row.waitForExistence(timeout: 3) && row.isHittable) {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.2)))
            drags += 1
        }
        XCTAssertTrue(row.exists, "Browse has no Where did it go? row.")
        row.tap()
        #endif
        XCTAssertTrue(element("putaway.empty").waitForExistence(timeout: 20),
                      "The page did not say that nothing was put away on this device yet.")
    }
}
