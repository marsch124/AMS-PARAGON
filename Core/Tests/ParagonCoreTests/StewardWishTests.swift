import XCTest
@testable import ParagonCore

/// Build 407: Steward's wishes linked to a project, read from the event list with and without the key.
final class StewardWishTests: XCTestCase {
    private func list(_ json: String) throws -> EventBridge.EventList {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(EventBridge.EventList.self, from: Data(json.utf8))
    }

    func testWishesForAProjectWithAndWithoutTheKey() throws {
        let older = try list(#"{"format":1,"written":"2026-12-17T10:00:00Z","events":[]}"#)
        XCTAssertNil(older.wishes)
        XCTAssertEqual(EventBridge.wishes(for: "Projects/Tent.md", in: older), [])
        XCTAssertEqual(EventBridge.wishes(for: "Projects/Tent.md", in: nil), [])

        let newer = try list(#"""
        {"format":1,"written":"2026-12-17T10:00:00Z","events":[],"wishes":[
          {"id":"w2","name":"Sleeping bag","amount":0,"state":"planned","project":"Projects/Tent.md","projectTitle":"Tent"},
          {"id":"w1","name":"New tent","amount":450000,"state":"parked","project":"Projects/Tent.md","projectTitle":"Tent"},
          {"id":"w3","name":"Kayak","amount":900000,"state":"parked","project":"Projects/Other.md","projectTitle":"Other"}]}
        """#)
        let found = EventBridge.wishes(for: "Projects/Tent.md", in: newer)
        XCTAssertEqual(found.map(\.id), ["w1", "w2"])
        XCTAssertEqual(StewardLink.wishWords(found[0]), "Thinking about it in Steward \u{00B7} New tent \u{00B7} 4\u{00A0}500\u{00A0}kr")
        XCTAssertEqual(StewardLink.wishWords(found[1]), "Thinking about it in Steward \u{00B7} Sleeping bag")
        XCTAssertEqual(StewardLink.wishURL(id: "a b/c")?.absoluteString, "amsfinancialsteward://thinking/a%20b%2Fc")
    }
}
