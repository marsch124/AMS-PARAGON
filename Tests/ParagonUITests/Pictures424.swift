import XCTest

/// Build 424, pictures for the look round only (never part of a normal run): Today with its
/// **Projects** section, by day and by night, and the same screen once per choice of the late
/// colour (`-paragon-late orange|red|lilac`). Runs only with `TEST_RUNNER_PICTURES=1` and a
/// folder (`TEST_RUNNER_LOOK_DIR`). The test notes get six invented projects for it
/// (`-paragon-projects-sample`): a late one, a stalled one, one with days left, one with no
/// next task, and seven running in all, so **Show all 7** shows. The three pictures of the late
/// colour use the short sample (`-paragon-late-sample`: the late project and one late task of no
/// project), so ONE screen at ONE scroll position holds the late project's row ("Deadline 4 days
/// over", its late task's date) and the Overdue heading with its late tasks.
final class Pictures424: XCTestCase {
    private var app: XCUIApplication!
    private var folder: String?

    override func setUpWithError() throws {
        let env = ProcessInfo.processInfo.environment
        folder = env["TEST_RUNNER_LOOK_DIR"] ?? env["LOOK_DIR"]
        // GitHub's Mac job names a look folder for every test, so the folder alone is no
        // sign of a picture round (build 423: these ran there and failed).
        try XCTSkipIf(folder == nil || (env["TEST_RUNNER_PICTURES"] ?? env["PICTURES"]) != "1",
                      "Pictures only with TEST_RUNNER_PICTURES=1 and TEST_RUNNER_LOOK_DIR.")
        continueAfterFailure = true
    }

    private func launch(night: Bool, late: String? = nil) {
        app = XCUIApplication()
        app.launchArguments += ["-paragon-test-vault", late == nil ? "-paragon-projects-sample" : "-paragon-late-sample",
                                night ? "-paragon-night" : "-paragon-day"]
        if let late { app.launchArguments += ["-paragon-late", late] }
        app.launch()
    }

    private func save(_ file: String) {
        sleep(1)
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

    /// Today, with the Projects heading brought near the top of the screen.
    private func showProjects() {
        #if os(iOS)
        let today = app.tabBars.buttons["Today"].firstMatch
        XCTAssertTrue(today.waitForExistence(timeout: 90), "No Today tab. State \(app.state.rawValue).")
        today.tap()
        #endif
        let heading = element("today.projects")
        XCTAssertTrue(heading.waitForExistence(timeout: 30), "Today has no Projects section.")
        sleep(1)
        #if os(iOS)
        // Drag the list up until the heading stands in the top third.
        var tries = 0
        while heading.exists, heading.frame.minY > app.frame.height * 0.3, tries < 6 {
            let by = min(heading.frame.minY - app.frame.height * 0.2, app.frame.height * 0.45)
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            from.press(forDuration: 0.05, thenDragTo: from.withOffset(CGVector(dx: 0, dy: -by)))
            tries += 1
        }
        #endif
    }

    /// Today with the late project's row right under the band: the same scroll position for
    /// every late colour, with the row and the Overdue heading and its tasks on one screen.
    private func showTheLateThings() {
        showProjects()
        #if os(iOS)
        let first = element("today.project.name.Projects/Renew the boat insurance.md")
        let band = element("today.band")
        guard first.waitForExistence(timeout: 10), band.exists else { return }
        var tries = 0
        while tries < 3 {
            let by = first.frame.minY - band.frame.maxY - 70
            guard by > 12 else { break }
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            from.press(forDuration: 0.05, thenDragTo: from.withOffset(CGVector(dx: 0, dy: -by)),
                       withVelocity: .slow, thenHoldForDuration: 0.3)
            tries += 1
        }
        // Both on one screen: the row's name, the Overdue heading (its move button) and the
        // late task under it, all inside the window.
        let heading = element("today.overdue.today")
        let lateTask = element("task.Call the insurer")
        let bottom = app.frame.height - 90
        XCTAssertTrue(heading.exists && heading.frame.maxY < bottom,
                      "The Overdue heading is not on the same screen as the late project's row.")
        XCTAssertTrue(lateTask.exists && lateTask.frame.maxY < bottom,
                      "The late task under Overdue is not on the same screen as the late project's row.")
        XCTAssertTrue(first.exists && first.frame.minY > band.frame.maxY, "The late project's row has scrolled away.")
        #endif
    }

    private func drag(by points: CGFloat) {
        #if os(iOS)
        let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
        from.press(forDuration: 0.05, thenDragTo: from.withOffset(CGVector(dx: 0, dy: -points)))
        #endif
    }

    private func todayPictures(night: Bool) {
        launch(night: night)
        let time = night ? "night" : "day"
        save("424-1-today-top-\(time)")
        showProjects()
        save("424-2-today-projects-\(time)")
        drag(by: 330)
        save("424-3-today-projects-lower-\(time)")
        let all = app.buttons.matching(identifier: "today.projects.showAll").firstMatch
        if all.waitForExistence(timeout: 5), all.isHittable {
            all.tap()
            drag(by: 200)
            save("424-4-today-show-all-\(time)")
        }
    }

    func test1TodayByDay() { todayPictures(night: false) }
    func test2TodayByNight() { todayPictures(night: true) }

    /// The same screen at the same scroll position by day, once per choice of the late colour:
    /// `late-orange.png`, `late-red.png`, `late-lilac.png`. Each shows the late project's row
    /// and the Overdue heading with its late tasks.
    func test3TheThreeLateColours() {
        for late in ["orange", "red", "lilac"] {
            launch(night: false, late: late)
            showTheLateThings()
            save("late-\(late)")
            app.terminate()
            _ = app.wait(for: .notRunning, timeout: 10)
        }
    }
}
