import Foundation

/// Build 405 (his pick): **Ask your notes**. He types a question ("What did I decide about the
/// garden shed?"); this rule picks the notes that fit and cuts them to a size Apple's on-device
/// model can take. The model then answers from ONLY those notes, and the page lists them.
///
/// The finding is the app's own full-text search (`NoteIndex.search`), asked once for each word
/// of the question that carries meaning. A note that holds more of the words stands first; a word
/// in the title counts as the search already counts it. At most eight notes, and from each only
/// the lines round the words that were found, so eight notes fit the model's small page.
public enum AskNotes {
    /// One note handed to the model, and listed on the page under "From these notes".
    public struct Source: Equatable, Identifiable, Sendable {
        public let path: String
        public let title: String
        /// The part of the note the model reads.
        public let passage: String
        public var id: String { path }

        public init(path: String, title: String, passage: String) {
            self.path = path
            self.title = title
            self.passage = passage
        }
    }

    /// The most notes one question takes.
    public static let mostNotes = 8
    /// The most letters all the passages hold together. The on-device model reads about 4 000
    /// small word pieces in all (instructions, notes, question and answer); 4 800 letters of
    /// notes leave room for the rest, in English and in Swedish.
    public static let mostLettersInAll = 4800
    /// The most letters taken from one note, however few notes fit.
    public static let mostLettersPerNote = 1500
    /// The longest question that is read.
    public static let mostQuestionLetters = 300

    // MARK: The words on the page

    public static let title = "Ask your notes"
    public static let fieldHint = "Ask a question about your notes"
    public static let privacyLine = "The answer is written on this device. Nothing leaves it."
    public static let noNotesLine = "No notes mention this."
    public static let noModelLine = "Apple\u{2019}s on-device model is not available on this device \u{2014} here are the notes that fit"
    public static let failedLine = "The on-device model could not write an answer this time \u{2014} here are the notes that fit"
    public static let notSaid = "The notes do not say."
    public static let sourcesHeading = "From these notes"

    /// The line in the Jump field: `Ask your notes: garden shed`.
    public static func jumpLine(_ typed: String) -> String {
        let words = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        return words.isEmpty ? title : "\(title): \(words)"
    }

    // MARK: The words of a question

    /// Words that are in nearly every question and in nearly every note: looking for them finds
    /// everything. English and Swedish, since his notes are in both.
    static let emptyWords: Set<String> = [
        "a", "an", "the", "and", "or", "but", "of", "in", "on", "at", "to", "for", "from", "with", "by", "as",
        "about", "into", "over", "is", "are", "was", "were", "be", "been", "am", "do", "does", "did", "done",
        "have", "has", "had", "i", "me", "my", "mine", "we", "our", "you", "your", "it", "its", "this", "that",
        "these", "those", "there", "what", "which", "who", "whom", "when", "where", "why", "how", "can", "could",
        "should", "would", "will", "shall", "not", "no", "yes", "any", "some", "say", "says", "said", "tell",
        "notes", "note",
        "och", "eller", "men", "att", "det", "den", "de", "en", "ett", "jag", "mig", "min", "mitt", "mina", "vi",
        "du", "om", "av", "med", "till", "från", "på", "för", "är", "var", "vad", "vem", "när", "hur",
        "varför", "vilken", "vilket", "vilka", "har", "hade", "inte", "som", "kan", "ska", "skulle",
    ]

    /// The words of the question that are looked for: small letters, no marks round them, none
    /// of the empty words, each one once, in the order he typed them. At most eight.
    public static func words(in question: String) -> [String] {
        let cut = String(question.prefix(mostQuestionLetters)).lowercased()
        var seen = Set<String>()
        var out: [String] = []
        for piece in cut.components(separatedBy: CharacterSet.alphanumerics.inverted) {
            guard piece.count >= 2, !emptyWords.contains(piece), !seen.contains(piece) else { continue }
            seen.insert(piece)
            out.append(piece)
            if out.count == 8 { break }
        }
        return out
    }

    // MARK: The notes that fit

    /// The best notes for a question, at most eight, each cut to its share of the model's page.
    /// - Parameters:
    ///   - leavingOut: notes that are never read (the Work folder is kept apart).
    ///   - pictureText: the words read in the vault's pictures, as the Search page hands them in.
    public static func sources(for question: String, in index: NoteIndex,
                               pictureText: [String: String] = [:], archiveFolder: String? = nil,
                               leavingOut: (Note) -> Bool = { _ in false }) -> [Source] {
        let wanted = words(in: question)
        guard !wanted.isEmpty else { return [] }
        // One search for each word: a question never has all its words in one note, so asking
        // for all of them together would find nothing.
        var found: [String: (note: Note, words: Int, score: Int)] = [:]
        for word in wanted {
            var query = SearchQuery()
            query.terms = [word]
            for hit in index.search(query, pictureText: pictureText, archiveFolder: archiveFolder) where !leavingOut(hit.note) {
                let before = found[hit.note.relativePath]
                found[hit.note.relativePath] = (hit.note, (before?.words ?? 0) + 1, (before?.score ?? 0) + hit.score)
            }
        }
        let best = found.values.sorted { a, b in
            if a.words != b.words { return a.words > b.words }
            if a.score != b.score { return a.score > b.score }
            let newerA = a.note.modifiedAt ?? .distantPast, newerB = b.note.modifiedAt ?? .distantPast
            if newerA != newerB { return newerA > newerB }
            return a.note.relativePath < b.note.relativePath
        }.prefix(mostNotes)
        guard !best.isEmpty else { return [] }
        let share = min(mostLettersPerNote, mostLettersInAll / best.count)
        return best.map {
            Source(path: $0.note.relativePath, title: $0.note.displayTitle,
                   passage: passage(of: $0.note.body, words: wanted, most: share))
        }
    }

    /// The part of a note the model reads: the whole note when it is short; otherwise the lines
    /// that hold a word of the question, each with the line before and the two after it, in
    /// the note's own order, until the share is full. Cut places are marked with "…".
    public static func passage(of body: String, words: [String], most: Int) -> String {
        let lines = body.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
        let whole = lines.filter { !$0.isEmpty }.joined(separator: "\n")
        guard whole.count > most else { return whole }
        var keep = Set<Int>()
        for (place, line) in lines.enumerated() {
            let lower = line.lowercased()
            guard words.contains(where: { lower.contains($0) }) else { continue }
            for near in max(0, place - 1)...min(lines.count - 1, place + 2) { keep.insert(near) }
        }
        // Nothing in the words of the note itself (the title or a picture matched): its start.
        guard !keep.isEmpty else { return String(whole.prefix(most - 1)) + "\u{2026}" }
        var out = ""
        var last = -1
        for place in keep.sorted() where !lines[place].isEmpty {
            let gap = last >= 0 && place > last + 1
            let piece = (out.isEmpty ? "" : "\n") + (gap || (last < 0 && place > 0) ? "\u{2026} " : "") + lines[place]
            if out.count + piece.count > most {
                let room = most - out.count - 1
                if room > 40 { out += String(piece.prefix(room)) + "\u{2026}" }
                break
            }
            out += piece
            last = place
        }
        return out
    }

    // MARK: What the model is told

    /// The model's standing orders: only the notes, and the plain line when they do not say.
    public static let instructions = """
        You answer a question about a person\u{2019}s own notes. Use ONLY the notes given in the message. \
        Never use anything you know from elsewhere, and never guess or add to what the notes say. \
        If the notes do not answer the question, reply with exactly: \(notSaid) \
        Answer in at most four short, plain sentences, in the language of the question. \
        Name the note a fact comes from when that helps.
        """

    /// The one message to the model: the notes, each under its name, then the question.
    public static func prompt(question: String, sources: [Source]) -> String {
        var out = "The notes:\n"
        for (place, source) in sources.enumerated() {
            out += "\n[Note \(place + 1): \(source.title)]\n\(source.passage)\n"
        }
        let asked = String(question.trimmingCharacters(in: .whitespacesAndNewlines).prefix(mostQuestionLetters))
        out += "\nThe question: \(asked)\n\nAnswer only from the notes above. If they do not say, reply: \(notSaid)"
        return out
    }
}
