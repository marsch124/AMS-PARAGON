import XCTest
@testable import ParagonCore

/// Build 381: the All keys window's list is sound.
final class AllKeysTests: XCTestCase {
    func testEveryCardHasThreeToSixRowsAndNoKeyIsListedTwice() {
        for card in AllKeys.cards {
            XCTAssertTrue((3...6).contains(card.lines.count), "\(card.title) has \(card.lines.count) rows")
        }
        let keys = AllKeys.cards.flatMap(\.lines).map(\.key)
        XCTAssertEqual(keys.count, Set(keys).count, "a key is listed twice")
        let ids = AllKeys.cards.flatMap(\.lines).map(\.id)
        XCTAssertEqual(ids.count, Set(ids).count, "a row id is used twice")
    }
}
