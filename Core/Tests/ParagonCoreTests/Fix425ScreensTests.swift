import XCTest
@testable import ParagonCore

/// Build 425: what the check of the screens found, one small test per rule.
final class Fix425ScreensTests: XCTestCase {
    private func note(_ body: String) -> Note {
        Note(relativePath: "Projects/Fence.md", kind: .project, frontmatter: Frontmatter(), body: body)
    }

    /// What `AppModel.renameTask` does with a title that holds a line break (pasted words).
    func testRenamingWithALineBreakKeepsDateAndID() {
        var n = note("## Tasks\n- [ ] Buy paint !! >2027-01-05 ^tabc123\n")
        var task = n.tasks[0]
        task.title = "Buy paint\nand brushes"
        XCTAssertTrue(n.replace(task: task, previousTitle: "Buy paint"))
        XCTAssertEqual(n.tasks.count, 1)
        XCTAssertEqual(n.tasks.first?.id, "tabc123", "The task lost its id:\n\(n.body)")
        XCTAssertNotNil(n.tasks.first?.dueDate, "The task lost its date:\n\(n.body)")
    }

    /// What `AppModel.addTask` does with such a line.
    func testAddingWithALineBreakKeepsEveryWordInTheTask() {
        var n = note("## Tasks\n")
        n.append(task: TaskParser.normalized(TaskItem(title: "Buy paint\nand brushes >2027-01-05")))
        XCTAssertNotNil(n.tasks.first?.dueDate, "The date is not on the task:\n\(n.body)")
    }

    /// What the plan sheet's Save does (`replacePlanBlock`): by index, after an earlier block
    /// arrived from the other device while the sheet was open.
    func testSavingAnEditedBlockAfterAnotherArrivedKeepsBoth() {
        let opened = note("## Plan\n\nTB: 10:00-11:00 Write\n")
        let editing = opened.planBlocks[0]
        let now = note("## Plan\n\nTB: 08:00-09:00 Swim\n\nTB: 10:00-11:00 Write\n")
        let wanted = PlanBlock(start: 600, end: 690, title: "Write", index: editing.index)
        let saved = now.settingPlanBlocks(now.planBlocks.changing(editing, to: wanted) ?? [])
        XCTAssertEqual(saved.planBlocks.map(\.title), ["Swim", "Write"], saved.body)
        XCTAssertEqual(saved.planBlocks.map(\.end), [540, 690], saved.body)
        XCTAssertEqual(now.planBlocks.removing(editing)?.map(\.title), ["Swim"])
    }

    func testABlockChangedMeanwhileIsNotFoundAndTwinsKeepTheirOwnPlace() {
        let old = PlanBlock(start: 600, end: 660, title: "Write", index: 0)
        let moved = [PlanBlock(start: 630, end: 690, title: "Write", index: 0)]
        XCTAssertNil(moved.changing(old, to: old))
        XCTAssertNil(moved.removing(old))
        XCTAssertNil([PlanBlock]().place(of: old))
        let twins = [old, PlanBlock(start: 600, end: 660, title: "Write", index: 1)]
        XCTAssertEqual(twins.place(of: twins[1]), 1)
        XCTAssertEqual(twins.place(of: twins[0]), 0)
    }

    /// The cursor when the text changes under it.
    func testTheCursorStaysAtItsWords() {
        let old = "- [ ] Swim\nMy words here"
        let at = (old as NSString).range(of: "here").location
        let ticked = "- [x] Swim @done(2027-01-05)\nMy words here"
        XCTAssertEqual(TextPlace.moved(at, from: old, to: ticked), (ticked as NSString).range(of: "here").location)
        XCTAssertEqual(TextPlace.moved(3, from: "one two", to: "one two three"), 3, "A change after it moves nothing.")
        XCTAssertEqual(TextPlace.moved(7, from: "one two", to: "one two three"), 7)
        XCTAssertEqual(TextPlace.moved(6, from: "one two six", to: "one six"), 4, "Its words are gone: where they were.")
        XCTAssertEqual(TextPlace.moved(99, from: "abc", to: ""), 0)
        XCTAssertEqual(TextPlace.moved(0, from: "", to: "abc"), 0)
        // Never inside one character: the two flags share their first half.
        let flag = TextPlace.moved(4, from: "\u{1F1F8}\u{1F1EA}", to: "\u{1F1F8}\u{1F1EE}")
        XCTAssertEqual(flag, 4)
    }

    /// Show words / Make tasks: the offset of the picture is taken before the words are read,
    /// used after (`NoteEditorView.makeTasks`). He typed a line above meanwhile.
    func testMakeTasksAfterTypingAboveLandsUnderThePicture() {
        let before = "Intro\n![Photo](Photos/a.jpg)\nMiddle\nEnd\n"
        let at = (before as NSString).range(of: "![Photo]").location
        let now = "Intro and a long new sentence typed meanwhile, over more than one line\nsecond\n![Photo](Photos/a.jpg)\nMiddle\nEnd\n"
        guard let place = Pictures.linkPlace(of: "Projects/Photos/a.jpg", at: at, from: before, to: now,
                                             notePath: "Projects/Fence.md") else {
            return XCTFail("The picture was not found again.")
        }
        XCTAssertNil(Pictures.linkPlace(of: "Projects/Photos/a.jpg", at: at, from: before, to: "Intro\n",
                                        notePath: "Projects/Fence.md"))
        let out = Pictures.makingTasks("Call Bo", in: now, linkAt: place).components(separatedBy: "\n")
        let picture = out.firstIndex(of: "![Photo](Photos/a.jpg)")!
        XCTAssertEqual(out[picture + 1], "- [ ] Call Bo", out.joined(separator: "\n"))
    }
}
