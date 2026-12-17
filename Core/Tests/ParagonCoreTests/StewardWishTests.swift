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
        XCTAssertEqual(StewardLink.wishWords(found[1]), "Planned in Steward \u{00B7} Sleeping bag")
        XCTAssertEqual(StewardLink.wishURL(id: "a b/c")?.absoluteString, "amsfinancialsteward://thinking/a%20b%2Fc")
    }

    /// A renamed project, and then an archived one, still finds the wish Steward linked to its first path.
    func testARenamedProjectStillFindsItsWish() throws {
        let root = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("paragon-wish-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let vault = try Vault(rootURL: root)
        let first = try vault.createNote(kind: .project, title: "Tent")
        let list = EventBridge.EventList(written: Date(), events: [], wishes: [
            EventBridge.Wish(id: "w1", name: "New tent", amount: 450_000, project: first.relativePath, projectTitle: "Tent")])

        let renamed = try vault.rename(first, to: "Mountain tent")
        XCTAssertNotEqual(renamed.relativePath, first.relativePath)
        XCTAssertEqual(StewardLink.wishes(for: renamed, in: list).map(\.id), ["w1"])
        XCTAssertEqual(StewardLink.projectList(from: [renamed]).first?.formerPaths, [first.relativePath])
        XCTAssertTrue(StewardLink.projectList(from: [renamed]).first?.isAt(first.relativePath) == true)

        let reread = try vault.loadNote(relativePath: renamed.relativePath)
        XCTAssertEqual(reread.formerPaths, [first.relativePath])
        let archived = try vault.archive(reread)
        XCTAssertEqual(archived.formerPaths, [first.relativePath, renamed.relativePath])
    }

    func testPlannedWordsAndALongName() {
        let planned = EventBridge.Wish(id: "w", name: "Bike", amount: 0, state: "planned", project: "p", projectTitle: "P")
        XCTAssertEqual(StewardLink.wishWords(planned), "Planned in Steward \u{00B7} Bike")
        let long = EventBridge.Wish(id: "w", name: String(repeating: "a", count: 40), project: "p", projectTitle: "P")
        XCTAssertEqual(StewardLink.wishWords(long), "Thinking about it in Steward \u{00B7} " + String(repeating: "a", count: 27) + "\u{2026}")
    }
}
