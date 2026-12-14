import XCTest
@testable import ParagonCore

/// Build 405: Ask your notes — which notes a question takes, and how much of each.
final class AskNotesTests: XCTestCase {
    private func note(_ name: String, _ body: String, kind: ParaKind = .project) -> Note {
        Note(relativePath: "Projects/\(name).md", kind: kind, body: body)
    }

    func testAskPicksTheBestNotesAndCutsThemToSize() {
        // The words that are looked for: no empty words, no marks, each once.
        XCTAssertEqual(AskNotes.words(in: "What did I decide about the garden shed? The SHED!"),
                       ["decide", "garden", "shed"])
        XCTAssertTrue(AskNotes.words(in: "What is it?").isEmpty)

        let filler = (1...80).map { "Line \($0) about the weather and nothing else at all." }.joined(separator: "\n")
        let shed = note("Garden shed", "# Garden shed\n\(filler)\nWe decided: the shed is painted red in May.\nAnna buys the paint.\n\(filler)")
        let garden = note("Tomatoes", "The garden gets six tomato plants.")
        let car = note("Car", "New tyres in October.")
        let work = Note(relativePath: "Work/Shed budget.md", kind: .project, body: "The shed costs 9 000 kr.")
        let index = NoteIndex(notes: [car, garden, work, shed])

        let sources = AskNotes.sources(for: "What did I decide about the garden shed?", in: index,
                                       leavingOut: { $0.relativePath.hasPrefix("Work/") })
        // The note with the most of the words first; the car and the Work note not at all.
        XCTAssertEqual(sources.map(\.title), ["Garden shed", "Tomatoes"])
        // A long note is cut to its share, round the lines that hold the words.
        let passage = sources[0].passage
        XCTAssertLessThanOrEqual(passage.count, AskNotes.mostLettersPerNote)
        XCTAssertTrue(passage.contains("painted red in May"))
        XCTAssertTrue(passage.contains("Anna buys the paint."))
        XCTAssertTrue(passage.contains("\u{2026}"))
        // A short note is taken whole.
        XCTAssertEqual(sources[1].passage, "The garden gets six tomato plants.")

        // Nothing fits: no notes (the page says "No notes mention this.").
        XCTAssertTrue(AskNotes.sources(for: "Where is the boat?", in: index).isEmpty)

        // At most eight notes, and all of them together within the model's page.
        let long = String(repeating: "The shed needs a new roof before the winter comes. ", count: 60)
        let many = NoteIndex(notes: (1...12).map { note("Shed \($0)", long) })
        let picked = AskNotes.sources(for: "shed roof", in: many)
        XCTAssertEqual(picked.count, AskNotes.mostNotes)
        XCTAssertLessThanOrEqual(picked.map(\.passage.count).reduce(0, +), AskNotes.mostLettersInAll)

        // The model is told to keep to the notes, and what to say when they are silent.
        XCTAssertTrue(AskNotes.instructions.contains("ONLY the notes"))
        XCTAssertTrue(AskNotes.instructions.contains("The notes do not say."))
        let prompt = AskNotes.prompt(question: " Which colour? ", sources: sources)
        XCTAssertTrue(prompt.contains("[Note 1: Garden shed]"))
        XCTAssertTrue(prompt.contains("The question: Which colour?"))
        XCTAssertEqual(AskNotes.jumpLine("  garden shed "), "Ask your notes: garden shed")
    }
}
