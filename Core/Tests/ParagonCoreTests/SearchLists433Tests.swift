import XCTest
@testable import ParagonCore

/// Build 433: what the lists with a search field hold. `AppFiles` links to the app's own two files,
/// so the very code the app runs is asked here.
final class SearchLists433Tests: XCTestCase {
    func testTheListsKeepTheMenusChoices() throws {
        let vault = try makeTemporaryVault()
        defer { removeVault(vault) }
        _ = try vault.createNote(kind: .area, title: "Health")
        var yoga = try vault.createNote(kind: .area, title: "Yoga")
        yoga.frontmatter.set("parent", "Health")
        try vault.save(yoga)
        let index = NoteIndex(notes: try vault.allNotes())

        let areas = SearchLists.areas(index.areasInFamilyOrder(), index: index)
        XCTAssertEqual(areas.first?.id, SearchLists.none)
        XCTAssertEqual(areas.first?.name, "In no area")
        XCTAssertTrue(areas.contains { $0.name == "Health \u{203A} Yoga" }, "\(areas.map(\.name))")
        XCTAssertEqual(Set(areas.map(\.id)).count, areas.count, "every id once")
        // A search for the area finds its sub-area too.
        XCTAssertEqual(PickSearch.hits("health", in: areas).count, 2)

        // A capture target that is no longer offered stays in the list, once.
        let gone = CaptureTarget.note(path: "Projects/Old.md")
        let kept = SearchLists.captureTargets([.inbox, .today], chosen: gone) { $0.label }
        XCTAssertEqual(kept.map(\.name), ["Inbox", "Today's note", "Old"])
        XCTAssertEqual(kept.map(\.pinned), [true, true, false])
        XCTAssertEqual(SearchLists.captureTargets([.inbox, .today], chosen: .today) { $0.label }.count, 2)
    }

    func testSearchPickFindsAndOrders() {
        let names = ["Zürich note", "Alpha", "Beta", "Alpine tent", "Crème", "Øre", "New Alpha"] + (1...60).map { "Thing \($0)" }
        let sample = [PickItem(id: -1, name: "None", pinned: true)] + names.enumerated().map { i, n in
            PickItem(id: i, name: n, detail: i == 2 ? "garden" : "", section: i < 7 ? "First" : "Many", symbol: "tag")
        }
        let n = { (t: String) in PickSearch.hits(t, in: sample).map(\.name) }
        XCTAssertEqual(n("alp"), ["Alpha", "Alpine tent", "New Alpha"])
        XCTAssertEqual(n("creme"), ["Crème"]); XCTAssertEqual(n("ore"), ["Øre"]); XCTAssertEqual(n("GARDEN"), ["Beta"])
        XCTAssertEqual(n("tent alp"), ["Alpine tent"]); XCTAssertEqual(n("  ").first, "None"); XCTAssertEqual(n("qqq"), [])
        let two = [PickItem(id: 1, name: "Insurance car"), PickItem(id: 2, name: "Insurance"), PickItem(id: 3, name: "Mal")]
        XCTAssertEqual(PickSearch.hits("insurance", in: two).map(\.id), [2, 1]); XCTAssertEqual(PickSearch.newName("M\u{E5}l", in: two), "M\u{E5}l")
        XCTAssertEqual(PickSearch.hits("co2", in: [PickItem(id: 1, name: "CO\u{2082} table")]).count, 1)
        XCTAssertNil(PickSearch.newName("alpha ", in: sample)); XCTAssertEqual(PickSearch.newName(" Gamma ", in: sample), "Gamma")
    }

    func testATickWritesTheTagInItsOwnSpelling() {
        let offered = ["Travel", "\u{C5}re-Sk\u{ED}", "garden"]
        let rows = SearchLists.tags(offered) { _ in "1" }
        XCTAssertEqual(rows.map(\.name), offered)
        // Every row, by the id the list hands over: the spelling stays, and a second tap takes it away.
        for (row, tag) in zip(rows, offered) {
            let ticked = SearchLists.toggledTag(row.id, chosen: ["home"], offered: offered)
            XCTAssertEqual(ticked, ["home", tag])
            XCTAssertEqual(SearchLists.toggledTag(row.id, chosen: ticked, offered: offered), ["home"])
        }
        // Typed in small letters it is the same tag; a new one stays as typed.
        XCTAssertEqual(SearchLists.toggledTag("\u{E5}re-sk\u{ED}", chosen: [], offered: offered), ["\u{C5}re-Sk\u{ED}"])
        XCTAssertEqual(SearchLists.toggledTag("Boat", chosen: [], offered: offered), ["Boat"])
    }

    func testReturnTakesOnlyTheVeryNameWhereANewOneCanBeMade() {
        let names = ["Health insurance", "Health"].enumerated().map { PickItem(id: $0.offset, name: $0.element) }
        func taken(_ typed: String, canMake: Bool) -> Int? {
            SearchLists.forReturn(typed, hits: PickSearch.hits(typed, in: names), canMake: canMake)
        }
        XCTAssertEqual(taken("health", canMake: true), 1)
        XCTAssertNil(taken("heal", canMake: true), "a new one is made, never the one that only begins so")
        XCTAssertNil(taken("insurance", canMake: true))
        XCTAssertEqual(taken("insur", canMake: false), 0)

        let twins = SearchLists.snippets([Snippet(name: "Pack", lines: ["- [ ] a"]), Snippet(name: "Pack", lines: ["- [ ] b"])])
        XCTAssertEqual(Set(twins.map(\.id)).count, 2)
        XCTAssertEqual(twins[1].id.snippet.lines, ["- [ ] b"])
    }
}
