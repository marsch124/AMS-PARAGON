import Foundation

// Audit findings 37, 38 and 39 (25 December 2026): what the screens asked again at every
// redraw, every letter and every ten seconds. Nothing here changes an answer; it only keeps
// one, or says when one may be kept.

/// The answers one `NoteIndex` has worked out, by what was asked.
///
/// A box of its own, like `ParsedTasks`: the index is a value that is copied around, and every
/// copy has the same notes, so they share the answers. Worked out outside the lock — an answer
/// may ask for another — so two threads asking at once may both work it out; both get the same.
final class KeptAnswers: @unchecked Sendable {
    enum Question: Hashable {
        case openTasks(limit: DateOnly?, archived: Bool, byDeadline: Bool)
        case goalNames
        case goal(String)
        case tagUses
        case servedGoals
        case links
        case linkedFrom(path: String, title: String)
    }

    private final class Held<T> {
        let value: T
        init(_ value: T) { self.value = value }
    }

    private let lock = NSLock()
    private var answers: [Question: AnyObject] = [:]

    func answer<T>(_ question: Question, _ work: () -> T) -> T {
        lock.lock()
        let held = answers[question] as? Held<T>
        lock.unlock()
        if let held { return held.value }
        let value = work()
        lock.lock()
        answers[question] = Held(value)
        lock.unlock()
        return value
    }
}

/// A goal with its title, shown title and file name, folded for comparing (`goal(matching:)`).
struct GoalNames: Sendable {
    var goal: Note
    var names: [String]
}

/// What every note points at, read once: the two readings "linked from" needs.
struct LinkTable: Sendable {
    /// A note's path → where in `notes` the notes stand that point at it through `goal`,
    /// `area`, `parent`, `related` or a `[[link]]` (`NoteIndex.backlinks`), in list order.
    var pointingAt: [String: [Int]] = [:]
    /// For every note, in list order: the titles of the `[[links]]` in its whole text.
    var linkTitles: [[String]] = []
}

public extension NoteIndex {
    /// The notes pointing at this one: through `goal`/`area`/`parent`/`related`, and through
    /// `[[links]]` in their text that carry its shown title. **The list under "Linked from".**
    ///
    /// Audit finding 37: the note page asked for this at every redraw — every letter typed —
    /// and each asking read every note's links twice with a pattern search. The links are now
    /// read once per index, and the list for a note is kept under its path and shown title.
    /// The same notes in the same order as before: first those `backlinks(to:)` gives, then
    /// the notes whose text links to the title, as they stand in the list.
    func linkedFrom(_ target: Note) -> [Note] {
        guard let kept else { return linkedFrom(target, in: linkTable()) }
        return kept.answer(.linkedFrom(path: target.relativePath, title: target.displayTitle)) {
            linkedFrom(target, in: kept.answer(.links) { linkTable() })
        }
    }

    private func linkTable() -> LinkTable {
        var table = LinkTable()
        table.linkTitles.reserveCapacity(notes.count)
        for (place, candidate) in notes.enumerated() {
            var seen = Set<String>()
            for reference in candidate.outgoingReferences {
                guard let path = note(matching: reference)?.relativePath, path != candidate.relativePath,
                      seen.insert(path).inserted else { continue }
                table.pointingAt[path, default: []].append(place)
            }
            table.linkTitles.append(WikiLinks.titles(in: candidate.text))
        }
        return table
    }

    private func linkedFrom(_ target: Note, in table: LinkTable) -> [Note] {
        let title = target.displayTitle
        var result = (table.pointingAt[target.relativePath] ?? []).map { notes[$0] }
        var listed = Set(result.map(\.relativePath))
        for (place, titles) in table.linkTitles.enumerated() where !titles.isEmpty {
            let candidate = notes[place]
            guard candidate.relativePath != target.relativePath, !listed.contains(candidate.relativePath),
                  titles.contains(where: { $0.localizedCaseInsensitiveCompare(title) == .orderedSame })
            else { continue }
            listed.insert(candidate.relativePath)
            result.append(candidate)
        }
        return result
    }
}

/// The short wait between a typed letter and the search for it (audit finding 37): every
/// letter used to look through every note at once, on the thread that draws the screen.
///
/// **Only typing waits.** Words that arrive from another screen (a tag, a link, a saved
/// search), a ticked box and an emptied field are searched at once, as before. A newer letter
/// takes the place of the one waiting, so the wait that ends last carries every letter typed;
/// `catchUp()` — Return, or anything that needs the list now — ends the wait there and then.
public struct SearchPause: Equatable, Sendable {
    public enum Step: Equatable, Sendable {
        /// `searched` already holds the text: look now.
        case now
        /// Wait, then call `waitEnded` with this number.
        case wait(Int)
    }

    /// How long a typed letter waits.
    public static let seconds = 0.2

    /// The text the results on screen are for.
    public private(set) var searched = ""
    private var newest = ""
    private var number = 0
    private var waiting = false

    public init() {}

    /// The query text changed. `onSearchPage`: the Search page is already showing.
    public mutating func take(_ text: String, onSearchPage: Bool) -> Step {
        let typing = onSearchPage
            && !SearchQuery.words(in: text).isEmpty
            && SearchQuery.sameBoxes(text, newest)
        newest = text
        guard typing else {
            waiting = false
            searched = text
            return .now
        }
        waiting = true
        number &+= 1
        return .wait(number)
    }

    /// A wait is over. True when the results are now for a newer text; false for a wait that a
    /// later letter, a box or `catchUp()` has overtaken.
    public mutating func waitEnded(_ number: Int) -> Bool {
        guard waiting, number == self.number else { return false }
        return catchUp()
    }

    /// Ends the wait now. True when the searched text changed.
    @discardableResult
    public mutating func catchUp() -> Bool {
        guard waiting else { return false }
        waiting = false
        guard searched != newest else { return false }
        searched = newest
        return true
    }
}

/// The ten-second look for notes changed by another device, now taken on another thread
/// (audit finding 38): it asks every note's file for its date, which held the screen every
/// ten seconds. This is what its answer means once it is back on the main thread.
public enum OutsideLook {
    public enum Answer: Equatable, Sendable {
        /// Nothing was held before: keep the fingerprint found.
        case keep
        case nothing
        /// A file differs from what the app held when the look started: read the notes again.
        case readAgain
        /// A file differs, but a note was saved or read here while the look was under way, and
        /// that alone would explain it: look once more, against the fingerprint held now.
        case lookAgain
    }

    /// How many times in a row a look may be taken again because of the app's own saves. Then
    /// the notes are read again whatever the reason, so steady typing can put off the finding
    /// of another device's change by three short looks and no more.
    public static let looksAgain = 3

    /// `found`: the fingerprint of the files as the look saw them, for the notes the app held
    /// when it started. `heldAtStart`: the app's fingerprint then. `heldNow`: the one it holds
    /// as the look comes back — another one when a note was saved or read here meanwhile.
    ///
    /// **Compared with what was held at the start, never with what is held now**: the look
    /// knows nothing of a note saved after it began, and held against the newer fingerprint it
    /// would either cry change at every save or, worse, be told to keep quiet. A save made
    /// here during the look can make it read again once too often; that reads only changed
    /// files and puts nothing on screen that is not different.
    ///
    /// `looksAgainLeft`: a save made here during the look makes the files differ from what was
    /// held at the start. Reading the notes again for that was once too often — and a second
    /// save during that re-read then read them on the main thread. So while any are left, such
    /// a look is taken once more against the newer fingerprint, which knows of the save.
    public static func answer(found: String, heldAtStart: String?, heldNow: String?,
                              looksAgainLeft: Int = 0) -> Answer {
        guard let heldAtStart else { return heldNow == nil ? .keep : .nothing }
        guard found != heldAtStart else { return .nothing }
        if heldNow != heldAtStart, heldNow != nil, looksAgainLeft > 0 { return .lookAgain }
        return .readAgain
    }
}
