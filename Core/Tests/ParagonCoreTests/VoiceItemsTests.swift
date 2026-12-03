import XCTest
@testable import ParagonCore

/// Build 371: what was said, sorted into actions, meetings and notes.
final class VoiceItemsTests: XCTestCase {
    func testTheListSortsReadsTheMeetingDayAndCountsWhatIsLeft() {
        let items = VoiceItems.make(tasks: ["Buy seeds for the vegetable bed"],
                                    meetings: [(what: "Dentist, Dr Lind", when: "Friday at 10"),
                                               (what: "buy seeds for the vegetable bed", when: "")],
                                    notes: ["Idea: a green roof on the shed"])
        XCTAssertEqual(items.map(\.kind), [.action, .meeting, .note], "a repeat of a task is shown once")
        XCTAssertTrue(items[0].filedAsTask)
        // Wednesday 2 Dec 2026: "Friday at 10" is Friday 4 Dec, 10:00.
        let today = DateOnly(year: 2026, month: 12, day: 2)
        XCTAssertEqual(VoiceItems.whereLine(items[1], today: today, intoToday: false), "Fri 4 Dec · 10:00")
        XCTAssertEqual(VoiceItems.whereLine(items[0], today: today, intoToday: false), "Inbox")
        XCTAssertEqual(VoiceItems.whereLine(items[2], today: today, intoToday: false), "Resources")
        XCTAssertEqual(VoiceItems.whereLine(VoiceItem(id: 9, text: "Call with Sara", kind: .meeting), today: today, intoToday: false),
                       "No day heard · today, all day")
        XCTAssertEqual(VoiceItems.createAllTitle(items), "Create all 3")
        var done = items
        done[0].created = true
        XCTAssertEqual(VoiceItems.createAllTitle(done), "Create all 2")
        // A near repeat of a task is not shown again as a meeting (first look, 2 Dec 2026).
        XCTAssertEqual(VoiceItems.make(tasks: ["Water the plants"], meetings: [(what: "water plants", when: "")], notes: []).count, 1)
        // Two different tasks both get a card (review, build 375).
        XCTAssertEqual(VoiceItems.make(tasks: ["Call Anna", "Call Anna about the budget"], meetings: [], notes: []).count, 2)
        XCTAssertEqual(VoiceItems.noteTitle("Idea: a green roof / on the shed"), "Idea  a green roof on the shed".replacingOccurrences(of: "  ", with: " "))
    }

    /// Build 381: two things in one sentence are two actions; a small remark goes to today's note;
    /// Skip leaves an item out of Create all.
    func testTwoThingsAreTwoActionsAndSmallRemarksGoToToday() {
        XCTAssertEqual(VoiceItems.splitTasks(["Pick out the garbage and remind me to make the laundry"]),
                       ["Pick out the garbage", "Make the laundry"])
        XCTAssertEqual(VoiceItems.splitTasks(["Call Anna and Peter"]), ["Call Anna and Peter"])
        XCTAssertEqual(VoiceItems.splitTasks(["Email Anna and also Peter about the trip"]), ["Email Anna and also Peter about the trip"])
        var items = VoiceItems.make(tasks: ["Buy seeds"], meetings: [], notes: ["Idea: a green roof"],
                                    diary: ["Slept 2 hours extra"])
        let today = DateOnly(year: 2026, month: 12, day: 3)
        XCTAssertEqual(VoiceItems.whereLine(items[2], today: today, intoToday: false), "Today's note")
        XCTAssertEqual(VoiceItems.whereLine(items[1], today: today, intoToday: false), "Resources")
        items[0].skipped = true
        XCTAssertEqual(VoiceItems.createAllTitle(items), "Create all 2")
        XCTAssertEqual(VoiceItems.whereLine(items[0], today: today, intoToday: false), "Skipped")
    }
}
