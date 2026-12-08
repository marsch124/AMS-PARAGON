import XCTest
@testable import ParagonCore

/// Build 393: the three small rules behind "New in this version", the path line and the swipe line.
final class NavigationRulesTests: XCTestCase {
    func testNewVersionShowsAfterAnUpdateUntilPressed() {
        let first = NewVersionRule.start(stored: nil, running: 393)
        // Nothing stored on a device that has run PARAGON before = an update from an older build.
        let updated = NewVersionRule.start(stored: nil, running: 393, knownDevice: true)
        XCTAssertTrue(updated.shows)
        XCTAssertEqual(updated.stored, NewVersionRule.Stored(build: 393, starts: 1, pressed: false))
        XCTAssertFalse(first.shows)
        var kept = first.stored
        XCTAssertFalse(NewVersionRule.start(stored: kept, running: 393).shows)
        kept = NewVersionRule.start(stored: Optional(NewVersionRule.Stored(build: 392, starts: 5, pressed: true)), running: 393).stored
        XCTAssertEqual(kept, NewVersionRule.Stored(build: 393, starts: 1, pressed: false))
        var shown = 1
        for _ in 0..<5 {
            let step = NewVersionRule.start(stored: kept, running: 393)
            kept = step.stored
            if step.shows { shown += 1 }
        }
        XCTAssertEqual(shown, 6) // build 394: every start until pressed
        let again = NewVersionRule.Stored(build: 393, starts: 1, pressed: false)
        XCTAssertFalse(NewVersionRule.start(stored: NewVersionRule.pressed(again), running: 393).shows)
    }

    func testSwipeHintGoesAfterThreeUsesOfEach() {
        XCTAssertTrue(SwipeHintRule.shows(doneUses: 3, tomorrowUses: 2, picking: false))
        XCTAssertFalse(SwipeHintRule.shows(doneUses: 3, tomorrowUses: 3, picking: false))
        XCTAssertFalse(SwipeHintRule.shows(doneUses: 0, tomorrowUses: 0, picking: true))
    }

    func testPathGoesUpAndSurvivesALoopAndAMissingNote() throws {
        let vault = try makeTemporaryVault()
        defer { removeVault(vault) }
        _ = try vault.createNote(kind: .goal, title: "Healthy body", extraFrontmatter: [("horizon", "life")])
        _ = try vault.createNote(kind: .goal, title: "Kungsleden 2027",
                                 extraFrontmatter: [("horizon", "year"), ("goal", "Healthy body")])
        let project = try vault.createNote(kind: .project, title: "Buy boots",
                                           extraFrontmatter: [("goal", "Kungsleden 2027")])
        let lost = try vault.createNote(kind: .project, title: "Lost one",
                                        extraFrontmatter: [("goal", "No such goal")])
        let index = NoteIndex(notes: try vault.allNotes())
        XCTAssertEqual(PathRule.steps(for: project, in: index).map(\.name),
                       ["Healthy body", "Kungsleden 2027", "Buy boots"])
        let missing = PathRule.steps(for: lost, in: index)
        XCTAssertEqual(missing.map(\.name), ["No such goal", "Lost one"])
        XCTAssertNil(missing[0].notePath)
        // A circle: two goals serving each other.
        _ = try vault.createNote(kind: .goal, title: "Ring A", extraFrontmatter: [("horizon", "year"), ("goal", "Ring B")])
        _ = try vault.createNote(kind: .goal, title: "Ring B", extraFrontmatter: [("horizon", "year"), ("goal", "Ring A")])
        let circle = NoteIndex(notes: try vault.allNotes())
        let ringA = try XCTUnwrap(circle.notes.first { $0.title == "Ring A" })
        XCTAssertEqual(PathRule.steps(for: ringA, in: circle).map(\.name), ["Ring B", "Ring A"])
    }

    /// Build 394: a picture line in How it works is its own block; a link inside words is not.
    func testAPictureLineIsAPicture() {
        let blocks = HelpBlock.parse("Words before.\n![The Jump page](guide-jump)\nSee ![x](y) here.")
        XCTAssertEqual(blocks, [.paragraph("Words before."), .picture(name: "guide-jump", caption: "The Jump page"),
                                .paragraph("See ![x](y) here.")])
    }
}
