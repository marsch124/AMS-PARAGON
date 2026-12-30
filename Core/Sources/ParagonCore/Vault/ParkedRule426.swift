import Foundation
import CryptoKit

/// Build 426 (VAULT-1): "this device wrote the text `written`, starting from the text `base`."
/// Texts are named by their fingerprints. `note` is the note's path, shortened the same way.
public struct NoteWrite: Codable, Equatable, Sendable {
    public var note: String
    public var written: String
    public var base: String
    /// The parked version that was put into `base` to make `written` (`Vault.join`).
    public var joined: String?
    /// When `written` was written, and the date of the file that held `base`. The same text can
    /// be there twice in a note's life (a tick set and taken off); the dates tell them apart.
    public var at: Date?
    public var baseAt: Date?
    public var joinedAt: Date?

    public init(note: String, written: String, base: String, joined: String? = nil, at: Date? = nil,
                baseAt: Date? = nil, joinedAt: Date? = nil) {
        self.note = note
        self.written = written
        self.base = base
        self.joined = joined
        self.at = at
        self.baseAt = baseAt
        self.joinedAt = joinedAt
    }

    enum CodingKeys: String, CodingKey { case note = "n", written = "w", base = "b", joined = "j", at = "t", baseAt = "s", joinedAt = "k" }

    var parents: Set<String> { joined.map { [base, $0] } ?? [base] }

    /// 96 bits: enough that two texts of one note never share a name.
    public static func print(_ data: Data) -> String {
        SHA256.hash(data: data).prefix(12).map { String(format: "%02x", $0) }.joined()
    }

    public static func print(_ text: String) -> String { print(Data(text.utf8)) }
}

/// Build 426: **two versions of one note put together, or left alone.**
///
/// iCloud keeps one version of a note changed on two devices and parks the other. It does not say
/// what both were made from, and a guess (this device's last look, the morning's backup) brings
/// removed lines back. So the text both came from must be *proven* by the devices' own records
/// (`NoteWrite`). Then only changes that do not meet are put together, and the result is counted
/// line by line. In doubt the answer is a copy, as before.
public enum ParkedRule {
    public enum Outcome: Equatable, Sendable {
        case merged(String)
        /// The other version says nothing the note does not say, or says it no longer.
        case nothingNew
        case keepCopy(String)
    }

    public enum Base: Equatable, Sendable {
        /// The fingerprint of the text both were made from.
        case proven(String)
        /// A record is missing. It may still be on its way.
        case unknown
    }

    /// Dates of one file on two devices differ by less than this.
    static let sameMoment: TimeInterval = 5

    /// Follows both versions back through the records to the nearest text they share.
    ///
    /// Texts are known by what they say, so a text that came back later looks like the old one.
    /// `.proven` only when there is one way to read the records: between each version and the
    /// shared text no text is there twice, each is written from what the record before it wrote
    /// (`sameMoment`), and both sides started from the shared text as it stood at one moment.
    /// `keptAt`, `parkedAt`: the dates of the two versions.
    public static func base(kept: String, parked: String, keptAt: Date? = nil, parkedAt: Date? = nil, records: [NoteWrite]) -> Base {
        let records = records.filter { !$0.parents.contains($0.written) }
        let writes = Dictionary(grouping: records, by: \.written)
        /// Every text before this one. It holds the text itself only when that came back.
        var known: [String: Set<String>] = [:]
        func before(_ text: String) -> Set<String> {
            if let done = known[text] { return done }
            var seen: Set<String> = [], open = [text]
            while let next = open.popLast() {
                for parent in (writes[next] ?? []).flatMap(\.parents) where seen.insert(parent).inserted { open.append(parent) }
            }
            known[text] = seen
            return seen
        }
        func near(_ a: Date?, _ b: Date?) -> Bool { a.flatMap { a in b.map { abs(a.timeIntervalSince($0)) < sameMoment } } ?? true }

        /// Each version is what its record wrote, not the same words from another day.
        func isWritten(_ text: String, _ date: Date?) -> Bool { writes[text]?.contains { near($0.at, date) } == true }
        /// Written once only, and from one place.
        func isClear(_ text: String) -> Bool {
            writes[text].map { Set($0.map(\.parents)).count == 1 } == true && !before(text).contains(text)
        }
        /// The texts before `text` that can be followed without doubt.
        func surelyBefore(_ text: String) -> Set<String> {
            var seen: Set<String> = [], open = before(text).contains(text) ? [] : [text]
            while let next = open.popLast() {
                for record in writes[next] ?? [] where isClear(next) {
                    for parent in record.parents where parent != text {
                        let date = parent == record.base ? record.baseAt : record.joinedAt
                        guard writes[parent] == nil || isWritten(parent, date) else { continue }
                        if seen.insert(parent).inserted { open.append(parent) }
                    }
                }
            }
            return seen
        }
        /// Back from one version until `common` or something surely older. Nil when a step on
        /// the way is not clear. Hands back what lies between, and when `common` was there.
        func way(from start: String, to common: String, older: Set<String>) -> (between: Set<String>, dates: [Date], records: [NoteWrite])? {
            var seen: Set<String> = [start], open = [start], dates: [Date] = [], used: [NoteWrite] = [], arrived = false
            while let text = open.popLast() {
                guard isClear(text), let made = writes[text] else { return nil }
                used += made
                for record in made {
                    for parent in record.parents {
                        let date = parent == record.base ? record.baseAt : record.joinedAt
                        if parent == common {
                            arrived = true
                            if let date { dates.append(date) }
                            continue
                        }
                        if older.contains(parent) { continue }
                        guard isWritten(parent, date) else { return nil }
                        if seen.insert(parent).inserted { open.append(parent) }
                    }
                }
            }
            return arrived ? (seen, dates, used) : nil
        }

        guard isWritten(kept, keptAt), isWritten(parked, parkedAt) else { return .unknown }

        // Its words were put into the note already; only the clearing up was cut off.
        if before(kept).contains(parked), !before(parked).contains(parked),
           let back = way(from: kept, to: parked, older: surelyBefore(parked)),
           back.dates.allSatisfy({ near($0, parkedAt) }), back.records.contains(where: { $0.joined == parked }) { return .proven(parked) }

        let shared = before(kept).union([kept]).intersection(before(parked).union([parked]))
        // One of the two is an old text of the other. iCloud does not park such a version, so a
        // record is missing: a text was written back.
        guard !shared.contains(kept), !shared.contains(parked) else { return .unknown }

        let nearest = shared.filter { common in
            let older = surelyBefore(common)
            guard let one = way(from: kept, to: common, older: older), let two = way(from: parked, to: common, older: older),
                  one.between.isDisjoint(with: two.between) else { return false }
            let dates = one.dates + two.dates
            return near(dates.min(), dates.max())
        }
        guard nearest.count == 1, let common = nearest.first else { return .unknown }
        return .proven(common)
    }

    /// `base` nil: the text is proven but no longer on this device, or nothing is proven.
    public static func settle(base: String?, kept: String, parked: String) -> Outcome {
        if parked == kept { return .nothingNew }
        guard let base else { return .keepCopy("no text both versions are known to come from") }
        if parked == base { return .nothingNew }
        if kept == base { return .merged(parked) }
        if [base, kept, parked].contains(where: { $0.contains("\r") || $0.hasPrefix("\u{FEFF}") }) {
            return .keepCopy("written by another kind of program")
        }
        // The marks of the sync come from `theirs`, so that is the version iCloud kept.
        var merged: String?
        if case .merged(let text) = Material.threeWay(base: base, mine: parked, theirs: kept) { merged = text }
        if merged == nil { merged = withAppends(base: base, kept: kept, parked: parked) }
        if merged == nil,
           let bare = withAppends(base: TaskIDMasking.hidden(in: base), kept: TaskIDMasking.hidden(in: kept),
                                  parked: TaskIDMasking.hidden(in: parked)) {
            merged = TaskIDMasking.restored(bare, from: kept)
        }
        guard var text = merged else { return .keepCopy("both changed the same lines") }
        text = givingMarksBack(to: text, from: parked)
        guard addsUp(base: base, kept: kept, parked: parked, merged: text) else { return .keepCopy("the lines do not add up") }
        return text == kept ? .nothingNew : .merged(text)
    }

    // MARK: The merge

    private static func isPlainListRun(_ run: ArraySlice<String>) -> Bool {
        !run.isEmpty && run.allSatisfy { $0.hasPrefix("- ") && $0.count > 2 }
    }

    /// `TextMerge.threeWay`, and one case more: both sides only ADDED top-level list lines at the
    /// same place. Kept's lines first, then the other's; a line both added stands once. Not for
    /// indented lines: a small step could land under the wrong task.
    static func withAppends(base: String, kept: String, parked: String) -> String? {
        let b = base.components(separatedBy: "\n"), m = kept.components(separatedBy: "\n"), t = parked.components(separatedBy: "\n")
        let inMine = TextMerge.matches(b, m), inTheirs = TextMerge.matches(b, t)
        var out: [String] = []
        var bi = 0, mi = 0, ti = 0
        while true {
            var stable = bi
            while stable < b.count, inMine[stable] < 0 || inTheirs[stable] < 0 { stable += 1 }
            let mEnd = stable < b.count ? inMine[stable] : m.count
            let tEnd = stable < b.count ? inTheirs[stable] : t.count
            guard mi <= mEnd, ti <= tEnd else { return nil }
            let baseRun = b[bi..<stable], mineRun = m[mi..<mEnd], theirRun = t[ti..<tEnd]
            if mineRun == baseRun {
                out += theirRun
            } else if theirRun == baseRun || mineRun == theirRun {
                out += mineRun
            } else if mineRun.count == baseRun.count, theirRun.count == baseRun.count {
                for k in 0..<baseRun.count {
                    let was = b[bi + k], here = m[mi + k], there = t[ti + k]
                    if here == was { out.append(there) } else if there == was || here == there { out.append(here) } else { return nil }
                }
            } else if baseRun.isEmpty, isPlainListRun(mineRun), isPlainListRun(theirRun),
                      // What follows must not be indented: it would hang under the other's line.
                      stable >= b.count || !(b[stable].hasPrefix(" ") || b[stable].hasPrefix("\t")) {
                out += mineRun
                // The same words, one with the mark of the sync already: the same line.
                func bare(_ line: String) -> String { TaskIDMasking.stripped(line) ?? line }
                let here = Set(mineRun.map(bare))
                out += theirRun.filter { !here.contains(bare($0)) }
            } else {
                return nil
            }
            guard stable < b.count else { break }
            out.append(b[stable])
            bi = stable + 1
            mi = mEnd + 1
            ti = tEnd + 1
        }
        return out.joined(separator: "\n")
    }

    /// A task only the parked version had a mark for gets that mark, so it keeps its reminder.
    private static func givingMarksBack(to text: String, from parked: String) -> String {
        var lines = text.components(separatedBy: "\n")
        var used = Set(marks(in: text))
        for line in parked.components(separatedBy: "\n") {
            guard let id = TaskParser.parse(line: line)?.id, !used.contains(id), let bare = TaskIDMasking.stripped(line) else { continue }
            let places = lines.indices.filter { lines[$0] == bare }
            guard places.count == 1 else { continue }
            lines[places[0]] = line
            used.insert(id)
        }
        return lines.joined(separator: "\n")
    }

    private static func marks(in text: String) -> [String] {
        text.components(separatedBy: "\n").compactMap { TaskParser.parse(line: $0)?.id }
    }

    // MARK: The count after the merge

    private static func counts(_ text: String) -> [String: Int] {
        TaskIDMasking.hidden(in: text).components(separatedBy: "\n").reduce(into: [:]) { $0[$1, default: 0] += 1 }
    }

    /// No line either side added is missing, no line either side took out is back, and every mark
    /// is there once. Anything this cannot account for is doubt.
    static func addsUp(base: String, kept: String, parked: String, merged: String) -> Bool {
        let b = counts(base), k = counts(kept), p = counts(parked), m = counts(merged)
        for line in Set(b.keys).union(k.keys).union(p.keys).union(m.keys) {
            let b0 = b[line] ?? 0, k0 = k[line] ?? 0, p0 = p[line] ?? 0, m0 = m[line] ?? 0
            if k0 >= b0, p0 >= b0 {
                guard m0 >= max(k0, p0), m0 <= k0 + p0 - b0 else { return false }
            } else if k0 <= b0, p0 <= b0 {
                guard m0 <= min(k0, p0), m0 >= max(0, k0 + p0 - b0) else { return false }
            } else {
                return false
            }
        }
        let was = Set(marks(in: base)), here = Set(marks(in: kept)), there = Set(marks(in: parked)), all = marks(in: merged)
        let wanted = here.union(there).filter { !was.contains($0) || (here.contains($0) && there.contains($0)) }
        return all.count == Set(all).count && Set(all) == wanted
    }
}
