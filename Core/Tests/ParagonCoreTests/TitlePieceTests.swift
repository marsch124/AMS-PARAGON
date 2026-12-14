import XCTest
@testable import ParagonCore

final class TitlePieceTests: XCTestCase {
    func testAMailLineShowsItsWordsAndOneLink() {
        let line = "Invoice 12 — from Anna Berg [Open the mail](message://%3Cabc@mail.example%3E)"
        XCTAssertEqual(MarkdownLinks.titlePieces(line), [
            .words("Invoice 12 — from Anna Berg "),
            .link("Open the mail", URL(string: "message://%3Cabc@mail.example%3E")!)
        ])
        // Words without a link, and a note link [[…]], stay plain words.
        XCTAssertEqual(MarkdownLinks.titlePieces("Buy rope [[Kungsleden]]"), [.words("Buy rope [[Kungsleden]]")])
    }
}
