import XCTest
@testable import ParagonCore

/// Build 406: How it works is a picture guide — each part one picture and a few short lines,
/// numbered lines matching the circles on the picture.
final class Build406Tests: XCTestCase {
    private var root: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    }

    func testNumberedLinesKeepTheirNumber() {
        let blocks = HelpBlock.parse("""
        ![Today](guide-today)

        1. The first line.
        2. The second line
           goes on here.
        - A plain line.
        """)
        XCTAssertEqual(blocks, [.picture(name: "guide-today", caption: "Today"),
                                .bullets(["1. The first line.", "2. The second line goes on here.", "A plain line."])])
        XCTAssertEqual(GuideLine.number(of: "12. Twelve"), 12)
        XCTAssertNil(GuideLine.number(of: "1.5 kg of flour"))
        XCTAssertNil(GuideLine.number(of: "Plain words."))
        XCTAssertEqual(GuideLine.words(of: "3. Press Start."), "Press Start.")
    }

    func testMarksOutsideThePictureOrTwiceAreLeftOut() {
        let data = Data(#"{"guide-x":[{"n":1,"x":0.5,"y":0.5},{"n":1,"x":0.2,"y":0.2},{"n":2,"x":1.4,"y":0.1}]}"#.utf8)
        let marks = GuideMarks.parse(data)
        XCTAssertEqual(GuideMarks.usable(marks["guide-x"] ?? []), [GuideMark(n: 1, x: 0.5, y: 0.5)])
        XCTAssertTrue(GuideMarks.parse(Data("not json".utf8)).isEmpty)
    }

    /// The real guide: every picture exists by day and by night, every numbered line of a part
    /// has its circle on the picture, and no part has more than 7 lines.
    func testTheRealGuideIsAPictureGuide() throws {
        let text = try String(contentsOf: root.appendingPathComponent("Docs/Guide.md"), encoding: .utf8)
        let pictures = root.appendingPathComponent("Docs/Pictures")
        let marks = GuideMarks.parse(try Data(contentsOf: pictures.appendingPathComponent("guide-marks.json")))
        let parts = text.components(separatedBy: "\n## ").dropFirst()
        XCTAssertGreaterThanOrEqual(parts.count, 30)
        for part in parts {
            let title = part.components(separatedBy: "\n")[0]
            let blocks = HelpBlock.parse("## " + part)
            let lines = blocks.flatMap { block -> [String] in
                if case .bullets(let items) = block { return items }
                return []
            }
            XCTAssertFalse(blocks.contains { if case .paragraph = $0 { return true } else { return false } },
                           "\(title) still has a paragraph")
            if title != "Signs in this app" {
                XCTAssertLessThanOrEqual(lines.count, 7, "\(title) has more than 7 lines")
                XCTAssertGreaterThanOrEqual(lines.count, 3, "\(title) has fewer than 3 lines")
            }
            let names = blocks.compactMap { block -> String? in
                if case .picture(let name, _) = block { return name }
                return nil
            }
            XCTAssertLessThanOrEqual(names.count, 1, "\(title) has more than one picture")
            let numbers = Set(lines.compactMap(GuideLine.number(of:)))
            guard let name = names.first else {
                XCTAssertTrue(numbers.isEmpty, "\(title) has numbered lines but no picture")
                continue
            }
            for look in ["day", "night"] {
                let found = ["jpg", "png"].contains {
                    FileManager.default.fileExists(atPath: pictures.appendingPathComponent("\(name)-\(look).\($0)").path)
                }
                XCTAssertTrue(found, "\(name)-\(look) is missing")
            }
            let circles = Set(GuideMarks.usable(marks[name] ?? []).map(\.n))
            XCTAssertTrue(numbers.isSubset(of: circles), "\(title): lines \(numbers.subtracting(circles).sorted()) have no circle")
        }
    }

    func testAPictureIsDrawnOncePerNameAndSize() {
        let cache = DrawnOnce<String>()
        _ = cache.value(for: "tab.today|28.0") { "drawn" }
        _ = cache.value(for: "tab.today|28.0") { "drawn again" }
        XCTAssertEqual(cache.value(for: "tab.today|28.0") { "x" }, "drawn")
        XCTAssertEqual(cache.drawings, 1)
        _ = cache.value(for: "tab.today|22.0") { "smaller" }
        XCTAssertEqual(cache.drawings, 2)
    }
}
