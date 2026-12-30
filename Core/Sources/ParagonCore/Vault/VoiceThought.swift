import Foundation

/// Build 348: **Record a thought** — a spoken thought, written up and filed.
///
/// The iPhone records (Action Button, Siri or Shortcuts), Apple's speech-to-text writes the
/// words, and Apple's on-device model may add a title, a short summary and the tasks it heard.
/// Everything the app then does with that is decided here, so it can be tested without a
/// microphone: the words on the lock screen while recording, the note in Resources, and the
/// lines in the Inbox.
public struct VoiceThought: Equatable, Sendable {
    /// Everything that was said, as the speech-to-text wrote it.
    public var transcript: String
    /// From the on-device model; nil when it could not be asked (`fallbackTitle` is used).
    public var title: String?
    /// Two or three sentences from the on-device model; nil when there is none.
    public var summary: String?
    /// The tasks the on-device model heard, as it worded them.
    public var tasks: [String]
    public var recordedAt: Date
    /// Seconds from start to stop.
    public var duration: TimeInterval
    /// The on-device model did not finish in time: the note says the summary follows, and
    /// `VoiceThought.enriched` puts it in later.
    public var summaryPending = false
    /// Build 364: the key points the Lock Screen card showed last (`VoiceLiveSummary`). They
    /// stand under Summary for as long as the note has no real summary.
    public var keyPoints: [String] = []
    /// Round 350: said out loud — "tag garden" gives the tag `garden`.
    public var extraTags: [String] = []
    /// Round 350: said out loud — sentences that start with "idea".
    public var ideas: [String] = []
    /// Round 350: said out loud — "title …" at the very start; wins over the model's title.
    public var spokenTitle: String?
    /// Round 350: a long thought in parts, each under a small heading; empty = plain text.
    public var chapters: [VoiceChapter] = []
    /// Round 350: titles of notes that exist; a first mention in the words becomes a `[[link]]`.
    public var linkTitles: [String] = []
    /// Round 350: **Mark** on the Lock Screen. Each is how many characters of the cleaned
    /// transcript were there when it was pressed; `VoiceMarks` turns them into sentences.
    public var marks: [Int] = []
    /// Round 352: the language it was spoken in ("de-DE", "sv_SE", …); empty when not known.
    /// Only German changes anything so far: "am 25." is then the 25th (`SpokenWhen`).
    public var language: String = ""
    /// Build 402: a meeting note's decisions (what was agreed), from Apple's model.
    public var decisions: [String] = []
    /// Build 405: recorded from a calendar event (**Record notes**). It is then a meeting note
    /// whatever its length, says who was invited, and names its project.
    public var meeting: MeetingContext?
    /// Build 425: why the recording ended early, or that only a part of it is here
    /// (`VoiceKeeping`). One line of its own above Summary.
    public var remark: String?

    /// True when it was spoken in German.
    public var speaksGerman: Bool { SpokenWhen.isGerman(language) }

    public init(transcript: String, title: String? = nil, summary: String? = nil, tasks: [String] = [],
                recordedAt: Date, duration: TimeInterval) {
        self.transcript = transcript
        self.title = title
        self.summary = summary
        self.tasks = tasks
        self.recordedAt = recordedAt
        self.duration = duration
    }

    /// The longest recording: it stops and saves by itself after this. Build 402: two hours
    /// (was 30 minutes), so a meeting fits.
    public static let longest: TimeInterval = 2 * 60 * 60
    /// Build 402: from this length on, a recording is a meeting: the note has Decisions and
    /// Actions, and Apple's model reads all of it, in pieces.
    public static let meetingFrom: TimeInterval = 30 * 60
    /// The tag a meeting note carries beside `tag`.
    public static let meetingTag = "meeting"
    /// Build 402: whether a recording of this length is a meeting.
    public static func isMeeting(duration: TimeInterval) -> Bool { duration >= meetingFrom }
    public var isMeeting: Bool { meeting != nil || Self.isMeeting(duration: duration) }
    /// At most this many tasks from one thought go to the Inbox.
    public static let mostTasks = 10
    /// The tag every voice note carries.
    public static let tag = "voice"

    /// Nothing worth saving was heard: no letters or digits at all.
    public var isEmpty: Bool { Self.clean(transcript).isEmpty }

    // MARK: Words

    /// The title the note gets: the model's, cleaned, or else the first words said.
    public var finalTitle: String {
        let said = Self.cleanTitle(spokenTitle ?? "")
        if !said.isEmpty { return said }
        let given = Self.cleanTitle(title ?? "")
        if !given.isEmpty { return given }
        return Self.fallbackTitle(from: transcript)
    }

    /// The tasks that go to the Inbox: first the ones he marked by saying "task"
    /// (`spokenTasks`), then the model's, trimmed, without a leading "- [ ]" or bullet, no empty
    /// ones, no two the same (letter case aside, and a model task that says the same as a
    /// spoken one, or less, is left out), at most `mostTasks`.
    public var finalTasks: [String] {
        Self.merged(Self.spokenTasks(in: transcript, german: speaksGerman), tasks)
    }

    /// Build 349: the model's tasks that a late summary adds — the ones not already filed
    /// because he said "task" for them.
    public static func lateTasks(transcript: String, modelTasks: [String]) -> [String] {
        let spoken = merged(spokenTasks(in: transcript), [])
        return Array(merged(spoken, modelTasks).dropFirst(spoken.count))
    }

    /// Build 357: the model's tasks that come from what was said. Apple's model once gave back a
    /// line of its own instructions as a task ("Respond using the following JSON schema…", seen
    /// on his iPhone on 22 November, from a thought of two short sentences).
    ///
    /// Build 359: a task is kept when at least one of its real words (three letters or more, not
    /// a small word like "the" or "und") was said, or begins like a word that was said. Build 357
    /// asked for half of its longer words, which dropped a task the model put in its own words
    /// ("Call the plumber about the leak" from "ring the plumber"). A task with no real words is
    /// kept. A task that names the model's own format ("JSON", "schema") is always left out
    /// unless that word was said. When the write-up is in another language than the one spoken
    /// (Settings › Voice › **Summary in English**), words cannot be matched, so only that last
    /// check is made.
    public static func heardTasks(_ modelTasks: [String], transcript: String, sameLanguage: Bool) -> [String] {
        let said = Set(looseKey(transcript).split(separator: " ").map(String.init))
        func wasSaid(_ word: String) -> Bool {
            let stem = String(word.prefix(5))
            return said.contains { $0.hasPrefix(stem) || ($0.count >= 4 && word.hasPrefix(String($0.prefix(5)))) }
        }
        return modelTasks.filter { task in
            let words = looseKey(task).split(separator: " ").map(String.init)
            if words.contains(where: { ($0 == "json" || $0 == "schema") && !said.contains($0) }) { return false }
            guard sameLanguage else { return true }
            let real = words.filter { $0.count >= 3 && !littleWords.contains($0) }
            guard !real.isEmpty else { return true }
            return real.contains(where: wasSaid)
        }
    }

    /// Build 359: words that say nothing about a task, in the three voice languages.
    static let littleWords: Set<String> = [
        "the", "and", "for", "you", "are", "was", "were", "with", "this", "that", "from", "have", "has",
        "had", "what", "will", "can", "not", "but", "all", "any", "our", "your", "its", "his", "her",
        "they", "them", "then", "than", "there", "here", "into", "out", "about", "just", "also", "some",
        "more", "very", "been", "which", "who", "how", "why", "when", "where", "need", "needs", "must",
        "should", "would", "could",
        "der", "die", "das", "und", "ein", "eine", "einen", "einem", "mit", "für", "von", "den", "dem",
        "des", "ist", "sind", "war", "auch", "nicht", "noch", "aber", "oder", "wie", "wir", "ich",
        "sie", "ihr", "sich", "auf", "aus", "bei", "nach", "zum", "zur", "muss", "soll",
        "och", "att", "det", "som", "med", "för", "till", "inte", "har", "var", "kan", "ska", "jag",
        "han", "hon", "sig", "måste", "behöver"
    ]

    static func merged(_ first: [String], _ second: [String]) -> [String] {
        var seen = Set<String>()
        var keys: [String] = []
        var out: [String] = []
        for raw in first + second {
            var t = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            for prefix in ["- [ ] ", "- [ ]", "[ ] ", "- ", "* ", "• "] where t.hasPrefix(prefix) {
                t = String(t.dropFirst(prefix.count)).trimmingCharacters(in: .whitespaces)
            }
            t = t.replacingOccurrences(of: "\n", with: " ")
            while t.hasSuffix(".") { t.removeLast() }
            guard !t.isEmpty, Self.hasWords(t) else { continue }
            let key = t.lowercased()
            guard !seen.contains(key) else { continue }
            let loose = " " + looseKey(t) + " "
            // "Call Anna" said as a task, and the model's "Call Anna about Saturday": one task
            // (whole words only: "Shop" and "Shopping list" are two).
            guard !keys.contains(where: { $0.contains(loose) || loose.contains($0) }) else { continue }
            seen.insert(key)
            keys.append(loose)
            out.append(t)
            if out.count == Self.mostTasks { break }
        }
        return out
    }

    // MARK: Saying "task"

    /// The words that mark a task when a sentence starts with them, longest first, in the
    /// three voice languages.
    public static let taskWords = ["new task", "task", "neue aufgabe", "aufgabe", "ny uppgift", "uppgift"]
    /// A spoken task is cut after this many words (a sentence without a full stop could
    /// otherwise run to the end of the recording).
    public static let longestSpokenTask = 25

    /// Build 349: the tasks he marked himself. A sentence that starts with "task" (or "new
    /// task", "Aufgabe", "uppgift") is a task without that word: "Task: call Anna." → "Call
    /// Anna". When the word stands alone ("Task. Call Anna."), the next sentence is the task.
    public static func spokenTasks(in transcript: String, german: Bool = false) -> [String] {
        // Round 350: with the day and time words taken out of each title (`spokenTaskItems`).
        spokenTaskItems(in: transcript, german: german).map { $0.title }
    }

    /// The sentences, each ending with its . ! or ? (a dot inside "3.5" does not end one).
    static func sentencesOf(_ text: String) -> [String] {
        var out: [String] = []
        var current = ""
        let chars = Array(text)
        for (i, c) in chars.enumerated() {
            current.append(c)
            let ends = c == "." || c == "!" || c == "?"
            if ends, i + 1 == chars.count || chars[i + 1].isWhitespace {
                out.append(current.trimmingCharacters(in: .whitespaces))
                current = ""
            }
        }
        let last = current.trimmingCharacters(in: .whitespaces)
        if !last.isEmpty { out.append(last) }
        return out
    }

    /// What follows the task word when the sentence starts with one; nil otherwise.
    static func afterTaskWord(_ sentence: String) -> String? {
        afterWord(sentence, taskWords)
    }

    /// What follows one of `words` when the sentence starts with it (as a whole word); nil otherwise.
    static func afterWord(_ sentence: String, _ words: [String]) -> String? {
        let lower = sentence.lowercased()
        for word in words where lower.hasPrefix(word) {
            let rest = sentence.dropFirst(word.count)
            if let next = rest.first, next.isLetter || next.isNumber { continue }
            return String(rest)
        }
        return nil
    }

    /// A sentence as a task: no leading ": , -", no closing . ! ?, at most
    /// `longestSpokenTask` words, the first letter large. Nil when no words are left.
    static func taskText(_ raw: String, limit: Int = longestSpokenTask) -> String? {
        var t = raw.trimmingCharacters(in: .whitespaces)
        while let f = t.first, ":,;-–—.".contains(f) || f.isWhitespace { t.removeFirst() }
        while let l = t.last, ".!?,;:".contains(l) || l.isWhitespace { t.removeLast() }
        let words = t.split(whereSeparator: { $0.isWhitespace })
        guard !words.isEmpty, hasWords(t) else { return nil }
        t = words.prefix(limit).joined(separator: " ")
        while let l = t.last, ".!?,;:".contains(l) { t.removeLast() }
        guard let first = t.first else { return nil }
        return first.uppercased() + t.dropFirst()
    }

    /// Letters and digits only, small, one space between words: to see that two tasks say
    /// the same.
    static func looseKey(_ text: String) -> String {
        let kept = text.lowercased().unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? Character($0) : " " }
        return String(kept).split(separator: " ").joined(separator: " ")
    }

    /// "0:42", "12:05", "1:02:03".
    public static func clock(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds.rounded(.down)))
        if s >= 3600 { return String(format: "%d:%02d:%02d", s / 3600, (s / 60) % 60, s % 60) }
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    /// The first words said, as a title: up to six words, at most 60 letters, no closing dot.
    public static func fallbackTitle(from transcript: String) -> String {
        let words = clean(transcript).split(whereSeparator: { $0.isWhitespace })
        guard !words.isEmpty else { return "Voice note" }
        var title = words.prefix(6).joined(separator: " ")
        if title.count > 60 { title = String(title.prefix(60)).trimmingCharacters(in: .whitespaces) }
        title = cleanTitle(title)
        guard let first = title.first else { return "Voice note" }
        return first.uppercased() + title.dropFirst()
    }

    /// The end of what is being said, for the lock screen: the last `limit` letters, starting
    /// at a whole word, with "…" in front when something was left out.
    public static func liveTail(_ transcript: String, limit: Int = 110) -> String {
        let text = clean(transcript)
        guard text.count > limit else { return text }
        let tail = String(text.suffix(limit))
        if let space = tail.firstIndex(where: { $0.isWhitespace }) {
            return "…" + tail[tail.index(after: space)...]
        }
        return "…" + tail
    }

    // MARK: What is written

    /// The new note in Resources, whole: frontmatter, summary, tasks, full text.
    public func noteText(today: DateOnly, timeZone: TimeZone = .current) -> String {
        let title = finalTitle
        var f = DateFormatter()
        f.locale = Locale(identifier: "en_GB")
        f.timeZone = timeZone
        f.dateFormat = "HH:mm"
        let time = f.string(from: recordedAt)
        f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = timeZone
        f.dateFormat = "yyyy-MM-dd"
        let day = f.string(from: recordedAt)
        let tagList: String = ([Self.tag] + (isMeeting ? [Self.meetingTag] : [])
            + extraTags.filter { !(isMeeting && $0.lowercased() == Self.meetingTag) }).joined(separator: ", ")
        var lines: [String] = [
            "---",
            "title: \(title)",
            "type: resource",
            "created: \(today.description)",
            "source: voice",
            "tags: [\(tagList)]",
        ]
        // Build 405: a meeting recorded from the calendar names its project, so the two are linked.
        if let project = meeting?.projectTitle, !project.isEmpty,
           !project.contains(where: { ",[]:#\"".contains($0) }) {
            lines.append("related: [\(project)]")
        }
        lines += [
            "---",
            "# \(title)",
            "",
            "\(isMeeting ? "Meeting note" : "Voice note") · \(day) \(time) · \(Self.clock(duration))",
        ]
        if let with = meeting?.noteLine { lines += ["", with] }
        if let remark, !remark.isEmpty { lines += ["", remark] }
        lines += [
            "",
            "## Summary",
            "",
        ]
        if let summary = summary?.trimmingCharacters(in: .whitespacesAndNewlines), !summary.isEmpty {
            lines.append(VoiceWords.linking(summary, titles: linkTitles))
        } else {
            // Build 364: the key points he saw on the card stand in until the summary comes.
            let points = VoiceLiveSummary.points(keyPoints)
            if !points.isEmpty {
                lines.append(Self.keyPointsLine)
                lines += points.map { "- " + $0 }
                if summaryPending { lines.append("") }
            }
            if summaryPending {
                lines.append(Self.pendingLine)
            } else if points.isEmpty {
                lines.append("No summary: Apple Intelligence was not available on this phone.")
            }
        }
        let agreed = Self.cleanList(decisions)
        if isMeeting, !agreed.isEmpty {
            lines += ["", "## Decisions", ""]
            lines += agreed.map { "- " + $0 }
        }
        let tasks = finalTaskItems()
        if !tasks.isEmpty {
            lines += ["", isMeeting ? "## Actions" : "## Tasks", ""]
            lines += tasks.map { "- " + $0.title + Self.dueWords($0) }
        }
        if !ideas.isEmpty {
            lines += ["", "## Ideas", ""]
            lines += ideas.map { "- " + $0 }
        }
        // Round 350: a marked sentence is bold, and listed again below. The list comes after
        // Full text on purpose: `enriched` adds tasks just above Full text.
        let marked = VoiceMarks.marked(Self.clean(transcript), offsets: marks)
        let full: String = chapters.isEmpty ? VoiceWords.linking(marked.text, titles: linkTitles)
            : VoiceChapters.markdown(chapters, linking: linkTitles)
        lines += ["", "## Full text", "", full, ""]
        if !marked.sentences.isEmpty {
            lines += ["## Marked", ""]
            lines += marked.sentences.map { "- " + $0 }
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }

    /// Stands in the note while the summary is still to come.
    public static let pendingLine = "The summary is still being written. PARAGON adds it the next time it opens."

    /// Build 364: stands above the key points in a note that has no summary (yet).
    public static let keyPointsLine = "Key points while you spoke:"

    /// The key points a note carries under `keyPointsLine`, without their dashes.
    public static func keyPoints(in noteText: String) -> [String] {
        let lines = noteText.components(separatedBy: "\n")
        guard let at = lines.firstIndex(of: keyPointsLine) else { return [] }
        return lines[(at + 1)...].prefix(while: { $0.hasPrefix("- ") }).map { String($0.dropFirst(2)) }
    }

    /// The note without the key points part: its line, its points and the empty line after.
    static func withoutKeyPoints(_ noteText: String) -> String {
        var lines = noteText.components(separatedBy: "\n")
        guard let at = lines.firstIndex(of: keyPointsLine) else { return noteText }
        var end = at + 1
        while end < lines.count, lines[end].hasPrefix("- ") { end += 1 }
        if end < lines.count, lines[end].isEmpty { end += 1 }
        lines.removeSubrange(at..<end)
        return lines.joined(separator: "\n")
    }

    /// A voice note whose summary came late: the waiting line becomes the summary, and the
    /// tasks go in their own part above the full text. Nil when the note no longer has the
    /// waiting line (he changed it meanwhile): then nothing is touched.
    ///
    /// Build 364: key points that stood in (`keyPointsLine`) give way to a real summary. When
    /// no summary could be made they stay, and only the waiting line goes.
    public static func enriched(_ noteText: String, summary: String, tasks: [String],
                                decisions: [String] = []) -> String? {
        guard noteText.contains(pendingLine) else { return nil }
        let clean = summary.trimmingCharacters(in: .whitespacesAndNewlines)
        let real = !clean.isEmpty && !clean.hasPrefix("No summary")
        var text = noteText
        if real {
            text = withoutKeyPoints(text).replacingOccurrences(of: pendingLine, with: clean)
        } else if !keyPoints(in: text).isEmpty {
            text = text.replacingOccurrences(of: "\n\n" + pendingLine, with: "")
                .replacingOccurrences(of: pendingLine, with: "")
        } else {
            text = text.replacingOccurrences(of: pendingLine, with: clean.isEmpty ? "No summary was made." : clean)
        }
        // Build 402: a meeting note's tasks part is called Actions, and its decisions stand above it.
        let meeting = text.contains("\nMeeting note · ")
        let tasksHeading = meeting ? "\n## Actions\n" : "\n## Tasks\n"
        let agreed = cleanList(decisions)
        if meeting, !agreed.isEmpty, !text.contains("\n## Decisions\n"),
           let full = text.range(of: "\n## Full text\n") {
            let at = [text.range(of: tasksHeading)?.lowerBound, text.range(of: "\n## Ideas\n")?.lowerBound,
                      full.lowerBound].compactMap { $0 }.min() ?? full.lowerBound
            text.insert(contentsOf: "\n## Decisions\n\n" + agreed.map { "- " + $0 }.joined(separator: "\n") + "\n",
                        at: at)
        }
        let list = VoiceThought(transcript: "x", tasks: tasks, recordedAt: Date(), duration: 0).finalTasks
        guard !list.isEmpty, let full = text.range(of: "\n## Full text\n") else { return text }
        // Round 350: an Ideas part may stand between Tasks and Full text.
        let ideasAt = text.range(of: "\n## Ideas\n")
        let before: String.Index = ideasAt?.lowerBound ?? full.lowerBound
        if let tasksAt = text.range(of: tasksHeading) {
            // Build 349: the tasks he said already stand there: the model's go below them.
            var end = before
            if tasksAt.lowerBound >= before { return text }
            while end > text.startIndex, text[text.index(before: end)] == "\n" { end = text.index(before: end) }
            text.insert(contentsOf: list.map { "\n- " + $0 }.joined(), at: end)
        } else {
            text.insert(contentsOf: tasksHeading + "\n" + list.map { "- " + $0 }.joined(separator: "\n") + "\n",
                        at: before)
        }
        return text
    }

    /// The Inbox's line under Notes that leads to the new note.
    /// Build 405: `meeting` true = recorded from a calendar event, a meeting whatever its length.
    public static func inboxNoteLine(title: String, duration: TimeInterval, meeting: Bool = false) -> String {
        "- [[\(title)]] — \(meeting || isMeeting(duration: duration) ? "meeting" : "voice note"), \(clock(duration))"
    }

    /// The note an Inbox line leads to when it starts with `[[Title]]` (a voice note's line),
    /// and the words after it. Nil for every other line.
    public static func link(inInboxLine line: String) -> (title: String, rest: String)? {
        guard line.hasPrefix("[["), let end = line.range(of: "]]") else { return nil }
        let title = String(line[line.index(line.startIndex, offsetBy: 2)..<end.lowerBound])
        guard !title.isEmpty, !title.contains("[") else { return nil }
        let rest = line[end.upperBound...].trimmingCharacters(in: .whitespaces)
        return (title, rest.hasPrefix("— ") ? String(rest.dropFirst(2)) : rest)
    }

    // MARK: Helpers

    /// Build 402: a list from the model, each line trimmed, no dashes, no empty lines, no line
    /// twice (any case), at most 15.
    public static func cleanList(_ items: [String]) -> [String] {
        var out: [String] = []
        for item in items {
            var line = item.trimmingCharacters(in: .whitespacesAndNewlines)
            while line.hasPrefix("-") || line.hasPrefix("•") { line = String(line.dropFirst()).trimmingCharacters(in: .whitespaces) }
            guard hasWords(line), !out.contains(where: { $0.lowercased() == line.lowercased() }) else { continue }
            out.append(line)
            if out.count == 15 { break }
        }
        return out
    }

    /// Build 402: the lists of a meeting's pieces taken in turns (the first of each piece, then
    /// the second, …), so the 15 lines `cleanList` keeps come from the whole meeting.
    public static func takingTurns(_ lists: [[String]]) -> [String] {
        var out: [String] = []
        let longest = lists.map(\.count).max() ?? 0
        for i in 0..<longest { for list in lists where i < list.count { out.append(list[i]) } }
        return out
    }

    /// Build 402: a meeting's words cut into pieces Apple's model can read (it reads about
    /// 4,000 tokens). Each piece is at most `size` letters and ends at the end of a sentence
    /// where there is one; nothing is left out, and nothing is in two pieces.
    public static func pieces(of transcript: String, size: Int = 5000) -> [String] {
        let text = clean(transcript)
        guard size > 0, text.count > size else { return text.isEmpty ? [] : [text] }
        var out: [String] = []
        var rest = Substring(text)
        while rest.count > size {
            let window = rest.prefix(size)
            var cut = window.endIndex
            if let end = window.lastIndex(where: { ".!?".contains($0) }),
               window.distance(from: window.startIndex, to: end) > size / 2 {
                cut = window.index(after: end)
            } else if let space = window.lastIndex(where: { $0.isWhitespace }),
                      window.distance(from: window.startIndex, to: space) > size / 2 {
                cut = space
            }
            let piece = rest[..<cut].trimmingCharacters(in: .whitespaces)
            if !piece.isEmpty { out.append(piece) }
            rest = rest[cut...].drop(while: { $0.isWhitespace })
        }
        let last = rest.trimmingCharacters(in: .whitespaces)
        if !last.isEmpty { out.append(last) }
        return out
    }

    // MARK: Build 415 (audit of 25 Dec 2026)

    /// Finding 8: the title for a recording whose own title is taken: the day after it, and
    /// from the second one of a day a number ("Standup 2026-12-25", "Standup 2026-12-25 2").
    /// Never longer than a title may be (80 letters): the words give way, not the day.
    public static func datedTitle(_ title: String, day: DateOnly, number: Int = 1) -> String {
        let suffix = " " + day.description + (number > 1 ? " \(number)" : "")
        var base = cleanTitle(title)
        if base.count + suffix.count > 80 {
            base = String(base.prefix(80 - suffix.count)).trimmingCharacters(in: .whitespaces)
        }
        while base.hasSuffix(".") || base.hasSuffix(",") { base.removeLast() }
        return base + suffix
    }

    /// Finding 29: Apple's model reads about 4,000 tokens at once — this many letters.
    public static let oneRead = 6000

    /// Finding 29: a thought longer than one read is read in pieces, like a meeting. Until
    /// build 414 a thought under 30 minutes was summed up from its first 6,000 letters (about
    /// seven minutes) and the rest was left out of the summary and the tasks.
    public static func readsInPieces(_ transcript: String) -> Bool {
        clean(transcript).count > oneRead
    }

    /// Finding 29: the seconds a write-up gets when it is caught up later (PARAGON in front):
    /// a minute for one read, a minute per piece for a long one, at most 15 minutes.
    public static func catchUpLimit(for transcript: String) -> Double {
        guard readsInPieces(transcript) else { return 60 }
        return min(900, Double(pieces(of: transcript).count) * 60)
    }

    /// Finding 45: the line under a summary when Apple's model refused some pieces. Nil when
    /// every piece was read.
    public static func skippedLine(skipped: Int, of total: Int) -> String? {
        guard skipped > 0, total > 0 else { return nil }
        let parts = skipped == 1 ? "1 part" : "\(skipped) parts"
        return "\(parts) of \(total) could not be summed up by Apple's model. The words are in the full text."
    }

    public static func clean(_ text: String) -> String {
        let one = text.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        return hasWords(one) ? one : ""
    }

    static func hasWords(_ text: String) -> Bool {
        text.unicodeScalars.contains { CharacterSet.alphanumerics.contains($0) }
    }

    /// A title as a file and a `[[link]]` can carry it: one line, no `[ ] | # ^ / \ :`, no
    /// closing dot, at most 80 letters.
    static func cleanTitle(_ raw: String) -> String {
        var t = raw.replacingOccurrences(of: "\n", with: " ")
        for bad in ["[", "]", "|", "#", "^", "/", "\\", ":", "\"", "*"] { t = t.replacingOccurrences(of: bad, with: "") }
        t = t.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        while t.hasSuffix(".") || t.hasSuffix(",") { t.removeLast() }
        if t.count > 80 { t = String(t.prefix(80)).trimmingCharacters(in: .whitespaces) }
        return hasWords(t) ? t : ""
    }
}

/// Build 415: what filing a recorded thought gave. `listed` is false when the note is saved
/// but its line and tasks could not be put into the Inbox (or the daily note, or the project).
public struct VoiceFiling: Equatable, Sendable {
    public var title: String
    public var path: String
    public var listed: Bool
}

/// Build 415: a late summary is in its note, but its tasks could not be put into the Inbox.
public struct VoiceTasksNotListed: Error {
    /// Build 425: the tasks, when they only wait for a newer copy of `target` from iCloud
    /// (`NewerCopyWait`). The caller puts them into the waiting list, which files them later.
    public var waiting: [String] = []
    public var target: String?
    public init() {}
    public init(waiting: [String], target: String) {
        self.waiting = waiting
        self.target = target
    }
}

public extension Vault {
    /// Files a recorded thought: a new note in Resources, every task as an open Inbox task, and
    /// one Inbox line under Notes leading to the note. Returns the new note's title.
    ///
    /// Nothing is written for a thought with no words (`VoiceThought.isEmpty`): it throws.
    @discardableResult
    func fileVoiceThought(_ thought: VoiceThought, today: DateOnly = .today()) throws -> String {
        try fileVoiceThoughtNote(thought, today: today).title
    }

    /// As `fileVoiceThought`, and where the note went.
    ///
    /// Build 349: `into: .today` puts the tasks and the line into today's daily note instead
    /// of the Inbox (the note itself still goes to Resources). Any other place is the Inbox.
    ///
    /// Build 405: `project` (a project note's path, from **Record notes** on a calendar event)
    /// takes the actions and the line instead of the Inbox. A project that is gone, or
    /// `into: .today`, files as before.
    ///
    /// Build 415 (audit finding 8): a title that is already taken gets the day ("Standup
    /// 2026-12-25"), then a number. Until then such a recording got NO note — every repeat of a
    /// meeting with the same name. (Finding 45:) once the note is saved, a failing Inbox step
    /// no longer reports "nothing filed": the note is named, and `listed` is false.
    func fileVoiceThoughtNote(_ thought: VoiceThought, today: DateOnly = .today(),
                              into place: CaptureTarget = .inbox,
                              project: String? = nil) throws -> VoiceFiling {
        guard !thought.isEmpty else { throw VaultError.invalidTitle }
        guard let folder = config.folder(for: .resource) else { throw VaultError.invalidTitle }
        var thought = thought
        var title = thought.finalTitle
        var fileName: String
        do {
            fileName = try freeFileName(forTitle: title, inFolder: folder)
        } catch VaultError.noteAlreadyExists {
            var free: (title: String, fileName: String)?
            for number in 1...99 {
                let candidate = VoiceThought.datedTitle(title, day: today, number: number)
                if let name = try? freeFileName(forTitle: candidate, inFolder: folder) {
                    free = (candidate, name)
                    break
                }
            }
            guard let free else { throw VaultError.noteAlreadyExists(title) }
            title = free.title
            fileName = free.fileName
            // The note's own title line, its heading and the Inbox link all follow.
            thought.spokenTitle = title
        }
        let note = Note(relativePath: "\(folder)/\(fileName).md", kind: .resource,
                        text: thought.noteText(today: today), modifiedAt: nil)
        try save(note)

        do {
            var target: Note
            if place != .today, let project, CloudFiles.exists(url(for: project)),
               let found = try? loadNote(relativePath: project) {
                target = found
            } else {
                target = try (place == .today ? dailyNote(for: today) : inboxNote())
            }
            // Build 425: not into an older copy while iCloud brings a newer one. The line and
            // the tasks then go by the waiting list (`listed: false`), which files them later.
            try stopWhileNewerCopyComes(target.relativePath)
            for item in thought.finalTaskItems() {
                target.append(task: item)
            }
            target.appendLine(VoiceThought.inboxNoteLine(title: title, duration: thought.duration, meeting: thought.isMeeting), under: "Notes")
            try save(target)
        } catch {
            return VoiceFiling(title: title, path: note.relativePath, listed: false)
        }
        return VoiceFiling(title: title, path: note.relativePath, listed: true)
    }

    /// The late summary of a voice note (`VoiceThought.enriched`), and its tasks into the Inbox.
    /// False when the note is gone or no longer waits for one: nothing is written then.
    @discardableResult
    ///
    /// Build 349: `intoDay` is the day whose daily note took the thought; its tasks go there.
    /// Build 405: `intoProject` is the project note that took a meeting recorded from the calendar.
    func addLateVoiceSummary(path: String, summary: String, tasks: [String], intoDay: DateOnly? = nil,
                             decisions: [String] = [], intoProject: String? = nil) throws -> Bool {
        guard CloudFiles.exists(url(for: path)) else { return false }
        var note = try loadNote(relativePath: path)
        guard let text = VoiceThought.enriched(note.text, summary: summary, tasks: tasks,
                                               decisions: decisions) else { return false }
        note.text = text
        try save(note)
        let list = VoiceThought(transcript: "x", tasks: tasks, recordedAt: Date(), duration: 0).finalTasks
        if !list.isEmpty {
            // Build 415 (finding 45): the summary is in the note now. When only this step fails
            // it is said (`VoiceTasksNotListed`); a second try would find nothing to do.
            do {
            var target: Note
            if intoDay == nil, let intoProject, CloudFiles.exists(url(for: intoProject)),
               let found = try? loadNote(relativePath: intoProject) {
                target = found
            } else {
                target = try intoDay.map { try dailyNote(for: $0) } ?? inboxNote()
            }
            // Build 425: not into an older copy while iCloud brings a newer one.
            do { try stopWhileNewerCopyComes(target.relativePath) } catch {
                throw VoiceTasksNotListed(waiting: list, target: target.relativePath)
            }
            for task in list { target.append(task: TaskParser.normalized(TaskItem(title: task))) }
            try save(target)
            } catch let waits as VoiceTasksNotListed {
                throw waits
            } catch {
                throw VoiceTasksNotListed()
            }
        }
        return true
    }
}
