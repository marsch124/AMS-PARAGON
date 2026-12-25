import Foundation

/// One block of the day's plan: a stretch of time with a name on it.
///
/// A block is deliberately **not** a calendar event and **not** a task. It says where you mean
/// to be, or what you mean to be working on, and nothing outside PARAGON ever sees it. That is
/// the whole difference from the Time Blocks of build 35, which are real events in Apple
/// Calendar.
///
/// They live in the daily note under `## Plan`, as plain markdown you can read and correct by
/// hand in any editor:
///
///     ## Plan
///
///     TB: 09:30-11:00 Deep work on the IM plan
///     TB: 13:00-14:00 Pack for Granden
public struct PlanBlock: Identifiable, Equatable, Sendable {
    /// Minutes since midnight.
    public var start: Int
    public var end: Int
    public var title: String
    /// Where it sits in the day's plan, so a list can address one while it is being edited.
    /// Blocks are always held in order, so this is stable for as long as the plan is.
    public var index: Int

    public init(start: Int, end: Int, title: String, index: Int = 0) {
        self.start = start
        self.end = end
        self.title = title
        self.index = index
    }

    public var id: Int { index }
    /// How long it runs. Never negative: a block that ends before it starts is one minute.
    public var minutes: Int { max(1, end - start) }

    public var startText: String { PlanBlock.clock(start) }
    public var endText: String { PlanBlock.clock(end) }
    /// "09:30 – 11:00"
    public var timeText: String { "\(startText) \u{2013} \(endText)" }

    /// Minutes since midnight as "09:30". Anything past midnight is clamped to the day.
    public static func clock(_ minutes: Int) -> String {
        let m = min(max(minutes, 0), 24 * 60)
        return String(format: "%02d:%02d", m / 60, m % 60)
    }

    /// "9:30" or "09:30" as minutes since midnight, or nil.
    public static func minutes(from text: String) -> Int? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        let parts = trimmed.split(separator: ":", maxSplits: 1).map(String.init)
        guard parts.count == 2, let hour = Int(parts[0]), let minute = Int(parts[1]),
              (0...24).contains(hour), (0..<60).contains(minute) else { return nil }
        return hour * 60 + minute
    }

    /// The line as it is written into the note.
    ///
    /// **`TB:`, not a bullet.** He asked for it in build 152: a `- ` made the plan render as a
    /// bulleted list, which says nothing about what the line is. `TB:` says "time block" and
    /// reads as itself in any editor. Bulleted lines written before that still read — the
    /// parser stayed liberal.
    public var line: String { "\(PlanBlock.prefix) \(startText)-\(endText) \(title)" }

    /// What a written plan line starts with.
    public static let prefix = "TB:"

}

/// Reading and writing the `## Plan` section of a daily note.
///
/// Everything that decides the shape of the stored text is here, in Core, so it can be tested
/// — the lesson of build 146, where `cleanTag` sat in the app and nothing could catch it.
public enum DayPlan {
    public static let heading = "## Plan"

    /// `TB: 09:30-11:00 Title`. Liberal in what it reads: with or without the `TB:`, with or
    /// without a `-` or `*` bullet in front of it (which is how every line written before
    /// build 152 looks), any kind of dash between the times, spaces around it or not, and a
    /// one-digit hour. Strict in what it writes, which is `PlanBlock.line`.
    static let lineRegex = try! NSRegularExpression(
        // The dashes are written out as themselves: a Swift raw string passes a backslash-u
        // escape through as plain characters, so escaping here would quietly break the class.
        pattern: #"^\s*(?:[-*]\s*)?(?:[Tt][Bb]:\s*)?(\d{1,2}:\d{2})\s*[-–—]\s*(\d{1,2}:\d{2})\s+(\S.*)$"#)

    /// One written line as a block, or nil. The Preview uses it so a plan line is drawn as
    /// itself rather than swept into a paragraph with its neighbours.
    public static func block(in line: String) -> PlanBlock? {
        let ns = line as NSString
        guard let match = lineRegex.firstMatch(in: line, range: NSRange(location: 0, length: ns.length)),
              let start = PlanBlock.minutes(from: ns.substring(with: match.range(at: 1))),
              let end = PlanBlock.minutes(from: ns.substring(with: match.range(at: 2)))
        else { return nil }
        let title = ns.substring(with: match.range(at: 3)).trimmingCharacters(in: .whitespaces)
        return PlanBlock(start: start, end: max(end, start), title: title)
    }

    /// The blocks in a note, earliest first.
    public static func blocks(in note: Note) -> [PlanBlock] {
        numbered(blocksByLine(section(of: note.body).lines).compactMap { $0 })
    }

    /// The blocks by the note line they stand on (`Note.lines`), for the page in Read: only what
    /// Plan and Today count is drawn as a block. "- 14:00-15:00 Lunch" in a journal is a line.
    public static func blocksByLine(in note: Note) -> [Int: PlanBlock] {
        let (lines, range) = section(of: note.body)
        guard let first = range?.lowerBound else { return [:] }
        var found: [Int: PlanBlock] = [:]
        for (i, block) in blocksByLine(lines).enumerated() { found[first + i] = block }
        return found
    }

    /// Each line's block, or nil for a line that is none. **Reading and writing both go by
    /// this**, so a line is his text in both or a block in both.
    ///
    /// Only a line at the edge is a block; an indented one belongs to the line above it. The
    /// run of blocks may be typed by hand in any form `lineRegex` reads. It ends at his own
    /// text: a paragraph after a blank line, a heading, a checkbox or another bullet, a code
    /// block. After that "- 14:00-15:00 Lunch with Anna" is a line of his journal, and only a
    /// line that starts with `TB:` is a block (and starts a new run). A plain line right under
    /// a block, or right under the heading, does not end the run: it belongs there.
    ///
    /// The run is counted from the block before, never over several, so moving a block with
    /// the lines under it cannot turn his text into a block.
    private static func blocksByLine(_ lines: [String]) -> [PlanBlock?] {
        // A code block that is not closed inside the section hides nothing.
        var isCode = lines.map { _ in false }
        var fence: Int?
        for (i, line) in lines.enumerated() where isFence(line) {
            if let start = fence {
                for inside in start...i { isCode[inside] = true }
                fence = nil
            } else {
                fence = i
            }
        }
        var found: [PlanBlock?] = []
        var inRun = true
        var attached = true
        for (i, line) in lines.enumerated() {
            if !isCode[i], !isIndented(line), let block = block(in: line), inRun || line.hasPrefix(PlanBlock.prefix) {
                found.append(block)
                inRun = true
                attached = true
                continue
            }
            found.append(nil)
            if isCode[i] {
                inRun = false
            } else if isBlank(line) {
                attached = false
            } else if !isIndented(line), !(attached && isPlain(line)) {
                inRun = false
            }
        }
        return found
    }

    private static func isIndented(_ line: String) -> Bool {
        line.first == " " || line.first == "\t"
    }

    /// Ordinary words: no bullet, checkbox, heading, quote, table or code mark in front.
    private static func isPlain(_ line: String) -> Bool {
        guard let first = line.first else { return false }
        return !"-*+>|`~".contains(first) && !Note.isHeading(line)
    }

    private static func isFence(_ line: String) -> Bool {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        return trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~")
    }

    private static func isBlank(_ line: String) -> Bool {
        line.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// A block as it stood in the note, with his own lines that follow it.
    private struct Entry {
        var block: PlanBlock
        var under: [String]
    }

    /// The note with its plan replaced. The section is made when it is missing, above
    /// `## Tasks` so the day reads as plan-then-work; everything else in the note is untouched.
    ///
    /// **Only the block lines are rewritten** (audit finding 4). Everything else that stands
    /// under `## Plan` is his and is kept: until then it was dropped at every plan write, and
    /// in a daily note without another `## ` heading that was the whole rest of the note. A
    /// line between two blocks stays under the block it followed, also when that block moves;
    /// what comes after the last block and a blank line stays below the plan.
    public static func note(_ note: Note, settingBlocks blocks: [PlanBlock]) -> Note {
        var updated = note
        var lines = note.body.components(separatedBy: "\n")
        let found = section(of: note.body)
        guard let range = found.range else {
            var block = [heading, ""]
            block.append(contentsOf: written(numbered(blocks).map { Entry(block: $0, under: []) }))
            block.append("")
            let at = lines.firstIndex { $0.trimmingCharacters(in: .whitespaces).hasPrefix("## ") } ?? lines.count
            lines.insert(contentsOf: block, at: at)
            updated.body = lines.joined(separator: "\n")
            return updated
        }

        // The section as it is: lines above the first block, the blocks with what follows
        // each, and the lines below the plan.
        var above: [String] = []
        var old: [Entry] = []
        for (line, block) in zip(found.lines, blocksByLine(found.lines)) {
            if let block {
                old.append(Entry(block: block, under: []))
            } else if old.isEmpty {
                above.append(line)
            } else {
                old[old.count - 1].under.append(line)
            }
        }
        var below: [String] = []
        if old.isEmpty {
            swap(&above, &below)
        } else {
            let last = old.count - 1
            // Only what belongs to the block (`blocksByLine`). Whatever ends the run stays with
            // the lines after it, which are text because of it.
            let own = old[last].under.prefix {
                !isBlank($0) && !isFence($0) && (isIndented($0) || isPlain($0))
            }
            below = Array(old[last].under.dropFirst(own.count))
            old[last].under = Array(own)
        }

        // Which old block each wanted one is: the same one, or — when as many are gone as are
        // new — the one that was changed into it.
        func same(_ a: PlanBlock, _ b: PlanBlock) -> Bool {
            a.start == b.start && a.end == b.end && a.title == b.title
        }
        var wanted: [PlanBlock?] = numbered(blocks)
        var now: [PlanBlock?] = old.map { entry in
            guard let i = wanted.firstIndex(where: { $0.map { same($0, entry.block) } ?? false }) else { return nil }
            defer { wanted[i] = nil }
            return wanted[i]
        }
        var new = wanted.compactMap { $0 }
        let changed = now.indices.filter { now[$0] == nil }
        if changed.count == new.count {
            for (i, block) in zip(changed, new) { now[i] = block }
            new = []
        }
        var entries: [Entry] = []
        for (entry, block) in zip(old, now) {
            if let block {
                entries.append(Entry(block: block, under: entry.under))
            } else if entries.isEmpty {
                // The block goes; the lines under it stay where they are.
                above += entry.under
            } else {
                entries[entries.count - 1].under += entry.under
            }
        }
        entries += new.map { Entry(block: $0, under: []) }
        // Sorted like `numbered`, keeping the note's own order for two blocks at one time.
        entries = entries.enumerated().sorted {
            ($0.element.block.start, $0.element.block.end, $0.offset) < ($1.element.block.start, $1.element.block.end, $1.offset)
        }.map(\.element)

        // A blank line under the heading and one after the last block, so the section still
        // reads as markdown when nothing is in it.
        above = trimmed(above)
        var replacement = [""]
        if !above.isEmpty { replacement += above + [""] }
        let plan = written(entries)
        if !plan.isEmpty { replacement += plan + [""] }
        // The end of the last lines is left as it was: with or without a line break.
        if below.contains(where: { !isBlank($0) }) { replacement += below.drop(while: isBlank) }
        if replacement.count == 1 { replacement.append("") }
        lines.replaceSubrange(range, with: replacement)
        updated.body = lines.joined(separator: "\n")
        return updated
    }

    /// The blocks as they are written, each with the lines under it.
    ///
    /// A blank line between blocks. Without a bullet in front of them, two lines running
    /// together are one paragraph in markdown, and every reader — the app's own Preview
    /// included — drew them joined on one row. He found that in the build 152 field test:
    /// "Each TB must be on its own row in the daily note."
    private static func written(_ entries: [Entry]) -> [String] {
        var lines: [String] = []
        for entry in entries {
            if !lines.isEmpty { lines.append("") }
            lines.append(entry.block.line)
            lines += entry.under.reversed().drop(while: isBlank).reversed()
        }
        return lines
    }

    private static func trimmed(_ lines: [String]) -> [String] {
        lines.drop(while: isBlank).reversed().drop(while: isBlank).reversed()
    }

    /// The lines inside `## Plan`, and where they sit in the body.
    ///
    /// Build 223 moved the finding itself into `MarkdownSection`, so `## Plan` and
    /// `## Looking back` cannot come to disagree about where a section stops. The behaviour
    /// here is unchanged, and `DayPlanTests` is what says so.
    private static func section(of body: String) -> (lines: [String], range: Range<Int>?) {
        MarkdownSection.find(heading, in: body)
    }

    /// Where new blocks of `length` minutes can go, earliest first, without touching anything
    /// already in the day (build 233, **Start the day**).
    ///
    /// `busy` is minutes since midnight: the plan's own blocks and the calendar's timed events.
    /// The search starts at `from`, rounded up to the next quarter hour, and walks in five-minute
    /// steps, so a block can begin the moment a meeting ends at 10:40. Each block found counts as
    /// busy for the next one, and nothing is placed that would run past `until`. **Fewer starts
    /// than asked for is an answer, not a failure** — the caller says how many fitted.
    ///
    /// In Core, with tests, because it decides where lines land in the daily note (build 146).
    public static func freeStarts(count: Int, length: Int, from: Int, until: Int,
                                  busy: [Range<Int>]) -> [Int] {
        guard count > 0, length > 0 else { return [] }
        var taken = busy.filter { !$0.isEmpty }
        var cursor = ((max(0, from) + 14) / 15) * 15
        var starts: [Int] = []
        while starts.count < count, cursor + length <= until {
            let slot = cursor..<(cursor + length)
            if let clash = taken.filter({ $0.overlaps(slot) }).map(\.upperBound).max() {
                cursor = ((clash + 4) / 5) * 5
            } else {
                starts.append(cursor)
                taken.append(slot)
                cursor += length
            }
        }
        return starts
    }

    /// **Next free time** (build 312, the phone's tap on an action in **Plan**): the first gap
    /// of `length` minutes on the day, or nil when there is none before `until`. The one search
    /// `freeStarts` already is, asked for one block: from `from` rounded up to the quarter
    /// hour, clear of everything in `busy`, ending by `until`. Nil is an answer — the caller
    /// says so in words and places nothing.
    public static func nextFreeStart(length: Int, from: Int, until: Int = 24 * 60,
                                     busy: [Range<Int>]) -> Int? {
        freeStarts(count: 1, length: length, from: from, until: until, busy: busy).first
    }

    /// Where **Next free time** puts a block, and whether it runs past the working day.
    public struct FreeSlot: Equatable, Sendable {
        public var start: Int
        /// True when the block ends after Settings › **Working day ends**. Said in the message,
        /// never refused: the working day is a measure, not a wall (build 249).
        public var endsAfterWorkday: Bool

        public init(start: Int, endsAfterWorkday: Bool) {
            self.start = start
            self.endsAfterWorkday = endsAfterWorkday
        }
    }

    /// **Round 352: Next free time looks inside the working day first.** The gap is looked for
    /// until `workdayEnds`; when it is already past that, or nothing fits before it, it looks
    /// until midnight as before. Because the search only moves forward, the start is always
    /// the same one `nextFreeStart(length:from:busy:)` finds — what is new is that the answer
    /// says when the block runs past the working day, so the message can say so. Nil when the
    /// day has no room at all.
    public static func nextFreeSlot(length: Int, from: Int, workdayEnds: Int,
                                    busy: [Range<Int>]) -> FreeSlot? {
        if from < workdayEnds,
           let start = nextFreeStart(length: length, from: from, until: workdayEnds, busy: busy) {
            return FreeSlot(start: start, endsAfterWorkday: false)
        }
        guard let start = nextFreeStart(length: length, from: from, until: 24 * 60, busy: busy) else { return nil }
        return FreeSlot(start: start, endsAfterWorkday: start + length > workdayEnds)
    }

    /// The same, asked after the write: with a free slot whose block could not be written there is
    /// nothing to say here (nil), because the message with the reason is already up.
    public static func nextFreeMessage(_ slot: FreeSlot?, written: Bool, workdayEnds: Int) -> String? {
        slot != nil && !written ? nil : nextFreeMessage(slot, workdayEnds: workdayEnds)
    }

    /// The message after **Next free time** placed a block (or found no room).
    public static func nextFreeMessage(_ slot: FreeSlot?, workdayEnds: Int) -> String {
        guard let slot else { return "No free time left on this day. Pick a time instead." }
        if slot.endsAfterWorkday {
            // A block that starts before the working day ends but runs past it is not "after" it.
            if slot.start < workdayEnds {
                return "Added to your plan at \(PlanBlock.clock(slot.start)). It runs past the end of your working day at \(PlanBlock.clock(workdayEnds))."
            }
            return "Added to your plan at \(PlanBlock.clock(slot.start)). That is after your working day, which ends at \(PlanBlock.clock(workdayEnds))."
        }
        return "Added to your plan at \(PlanBlock.clock(slot.start))."
    }

    /// Like `freeStarts(count:length:…)`, but each block has **its own length** (build 249: a
    /// task's time). One answer per length, in order: a start, or nil when that block found no
    /// room before `until`. A block that does not fit does not stop the ones after it — a long
    /// task left out must not keep a short one out of a gap that still holds it.
    ///
    /// The search only moves forward, as before: the first one picked gets the earliest start,
    /// and a later pick is never put in front of an earlier one.
    public static func freeStarts(lengths: [Int], from: Int, until: Int,
                                  busy: [Range<Int>]) -> [Int?] {
        var taken = busy.filter { !$0.isEmpty }
        var cursor = ((max(0, from) + 14) / 15) * 15
        var result: [Int?] = []
        for length in lengths {
            guard length > 0 else { result.append(nil); continue }
            var probe = cursor
            var found: Int?
            while probe + length <= until {
                let slot = probe..<(probe + length)
                if let clash = taken.filter({ $0.overlaps(slot) }).map(\.upperBound).max() {
                    probe = ((clash + 4) / 5) * 5
                } else {
                    found = probe
                    break
                }
            }
            if let start = found {
                taken.append(start..<(start + length))
                cursor = start + length
            }
            result.append(found)
        }
        return result
    }

    /// The minutes between `from` and `until` that nothing in `busy` covers (build 249). Busy
    /// ranges may overlap each other and may reach outside the window; both are handled.
    public static func freeMinutes(from: Int, until: Int, busy: [Range<Int>]) -> Int {
        guard until > from else { return 0 }
        // Built from two numbers checked first: a `Range` whose start is past its end traps,
        // and a busy range wholly outside the window would make exactly that.
        let clipped: [Range<Int>] = busy.compactMap { range in
            let low = max(range.lowerBound, from)
            let high = min(range.upperBound, until)
            return high > low ? low..<high : nil
        }
        .sorted { $0.lowerBound < $1.lowerBound }
        var covered = 0
        var reach = from
        for range in clipped {
            let start = max(range.lowerBound, reach)
            if range.upperBound > start { covered += range.upperBound - start }
            reach = max(reach, range.upperBound)
        }
        return (until - from) - covered
    }

    /// Sorted by start and renumbered, which is the only order a plan is ever held in.
    private static func numbered(_ blocks: [PlanBlock]) -> [PlanBlock] {
        blocks.sorted { $0.start == $1.start ? $0.end < $1.end : $0.start < $1.start }
            .enumerated()
            .map { index, block in
                var copy = block
                copy.index = index
                return copy
            }
    }
}

public extension Note {
    /// The day's plan, earliest first. Empty for any note without a `## Plan` section.
    var planBlocks: [PlanBlock] { DayPlan.blocks(in: self) }

    /// This note with its plan replaced.
    func settingPlanBlocks(_ blocks: [PlanBlock]) -> Note { DayPlan.note(self, settingBlocks: blocks) }

    /// This note with one more block in its plan.
    func addingPlanBlock(_ block: PlanBlock) -> Note { settingPlanBlocks(planBlocks + [block]) }

    /// This note with the block at `index` taken out.
    func removingPlanBlock(at index: Int) -> Note {
        var blocks = planBlocks
        guard blocks.indices.contains(index) else { return self }
        blocks.remove(at: index)
        return settingPlanBlocks(blocks)
    }
}

/// The tie between a plan block and an event in Apple Calendar.
///
/// A plan block normally never leaves PARAGON, and that is still the default. This is the one
/// way out, taken one block at a time and only when he asks for it: the event carries a line in
/// its own notes naming the day, the start and the title it was made from, and that line is the
/// whole of what is stored. Nothing is written into the daily note.
///
/// **The key is the block's own identity, not a minted id.** There is nowhere on a plain
/// `- 09:30-11:00 Title` line to keep an id without changing what the file looks like, and the
/// file staying plain is the point of the whole feature. Every change made through the app
/// rewrites the line and the event's key in the same step, so the two keep up with each other.
/// A line edited **by hand** in the note loses the tie; the event is then left where it is in
/// Apple Calendar rather than deleted, and the planner says so instead of going quiet.
public enum PlanBlockLink {
    public static let marker = "ams-para:planblock"

    /// What is written into the event's notes to say which block it came from.
    public static func key(for block: PlanBlock, on day: DateOnly) -> String {
        "\(marker) \(day) \(block.startText) \(block.title)"
    }

    /// The key held in an event's notes, or nil when it holds none.
    public static func key(inNotes notes: String) -> String? {
        notes.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .first { $0.hasPrefix(marker + " ") }
    }

    /// The whole notes body for such an event: a sentence for anyone who opens it in Calendar,
    /// then the key.
    public static func notes(for block: PlanBlock, on day: DateOnly) -> String {
        "From the plan in your PARAGON daily note.\n\(key(for: block, on: day))"
    }

    /// True when the event's notes name this block.
    public static func belongs(_ notes: String, to block: PlanBlock, on day: DateOnly) -> Bool {
        key(inNotes: notes) == key(for: block, on: day)
    }
}
