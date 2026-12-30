import XCTest
@testable import ParagonCore

/// Build 426 (VAULT-1): two versions of one note, put together or left alone. Invented words only.
/// A small steady random source, so a failing round can be run again.
struct Lcg426: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

final class JoinVersions426Tests: XCTestCase {
    private let base = """
    # Inbox

    - [ ] Call the joiner ^t111111
    - [ ] Order oil for the worktop ^t222222
    - [ ] Book the ferry ^t333333

    ## Notes
    - An idea about the shed

    """
    private var roots: [URL] = []

    override func tearDown() {
        for root in roots {
            NoteWriteLog.forget(root: root)
            try? FileManager.default.removeItem(at: root)
        }
        roots = []
    }

    private func with(_ text: String, _ old: String, _ new: String) -> String {
        XCTAssertTrue(text.contains(old), old)
        return text.replacingOccurrences(of: old, with: new)
    }

    private func merged(_ kept: String, _ parked: String, base: String? = nil, line: UInt = #line) -> String {
        guard case .merged(let text) = ParkedRule.settle(base: base ?? self.base, kept: kept, parked: parked) else {
            XCTFail("not put together: \(ParkedRule.settle(base: base ?? self.base, kept: kept, parked: parked))", line: line)
            return ""
        }
        return text
    }

    private func staysACopy(_ kept: String, _ parked: String, base: String?, line: UInt = #line) {
        if case .keepCopy = ParkedRule.settle(base: base, kept: kept, parked: parked) { return }
        XCTFail("no copy", line: line)
    }

    // MARK: The rule

    func testTwoTicksAndTwoNewLinesAreAllKept() {
        let two = merged(with(base, "- [ ] Call the joiner", "- [x] Call the joiner @done(2026-12-12 09:00)"),
                         with(base, "- [ ] Book the ferry", "- [x] Book the ferry @done(2026-12-12 09:01)"))
        XCTAssertTrue(two.contains("- [x] Call the joiner @done(2026-12-12 09:00)") && two.contains("- [x] Book the ferry @done(2026-12-12 09:01)"), two)
        let lines = merged(with(base, "the shed\n", "the shed\n- From the Mac\n"), with(base, "the shed\n", "the shed\n- From the phone\n"))
        XCTAssertTrue(lines.contains("the shed\n- From the Mac\n- From the phone\n"), lines)
    }

    func testMarksOfBothDevicesSurvive() {
        // The same new line on both, one device has given it its mark already: it stands once.
        let marked = merged(with(base, "^t333333\n", "^t333333\n- [ ] Buy screws ^t444444\n"),
                            with(base, "^t333333\n", "^t333333\n- [ ] Buy screws\n- [ ] Buy paint ^t555555\n"))
        XCTAssertEqual(marked.components(separatedBy: "Buy screws").count - 1, 1, marked)
        XCTAssertTrue(marked.contains("- [ ] Buy screws ^t444444\n") && marked.contains("- [ ] Buy paint ^t555555"), marked)
        // Only the mark is new on one side, the words changed on the other.
        let bare = with(base, " ^t333333", "")
        let text = ParkedRule.settle(base: bare, kept: base, parked: with(bare, "- [ ] Book the ferry", "- [x] Book the ferry"))
        if case .merged(let all) = text { XCTAssertTrue(all.contains("- [x] Book the ferry ^t333333"), all) }
    }

    func testInDoubtTheCopyStays() {
        staysACopy(with(base, "Call the joiner", "Call the joiner on Monday"), with(base, "Call the joiner", "Mail the joiner"), base: base)
        staysACopy(with(base, "Call the joiner", "Call him"), with(base, "Book the ferry", "Book it"), base: nil)
        let step = with(base, "^t333333\n", "^t333333\n  - [ ] Ask for the times\n")
        staysACopy(with(base, "^t333333\n", "^t333333\n- [ ] Buy screws\n"), step, base: base)
        staysACopy(with(base, "- [ ] Order oil for the worktop ^t222222\n", ""), with(base, "- [ ] Order oil", "- [x] Order oil"), base: base)
        // New lines above a small step: the step must not hang under the wrong one.
        let withStep = "- [ ] Trip\n  - [ ] Pack\n"
        staysACopy("- [ ] Trip\n- [ ] A\n  - [ ] Pack\n", "- [ ] Trip\n- [ ] B\n  - [ ] Pack\n", base: withStep)
    }

    func testARemovedLineStaysRemoved() {
        let text = merged(with(base, "- [ ] Order oil for the worktop ^t222222\n", ""), with(base, "the shed\n", "the shed\n- From the phone\n"))
        XCTAssertFalse(text.contains("Order oil"))
        XCTAssertTrue(text.contains("- From the phone"))
    }

    func testRule_RandomRoundsNeverLoseALineNorBringOneBack() {
        var rng = Lcg426(state: 20261230)
        var mergedRounds = 0, copyRounds = 0
        for round in 0..<4000 {
            var base: [String] = ["# Inbox", ""]
            let n = Int.random(in: 0...10, using: &rng)
            for i in 0..<n {
                switch Int.random(in: 0...5, using: &rng) {
                case 0: base.append("")
                case 1: base.append("## Notes")
                case 2: base.append("  - [ ] step \(round)-\(i)")
                default: base.append("- [ ] base \(round)-\(i)")
                }
            }
            base.append("")
            func edit(_ who: String) -> (lines: [String], added: [String], removed: [String], ticked: [String]) {
                var lines = base, added: [String] = [], removed: [String] = [], ticked: [String] = []
                for e in 0..<Int.random(in: 0...3, using: &rng) {
                    switch Int.random(in: 0...3, using: &rng) {
                    case 0, 1:
                        let line = "- [ ] \(who) new \(round)-\(e)"
                        lines.insert(line, at: Int.random(in: 1...lines.count, using: &rng))
                        added.append(line)
                    case 2:
                        let own = lines.indices.filter { lines[$0].contains("base \(round)-") && lines[$0].contains("[ ]") }
                        guard let i = own.randomElement(using: &rng) else { continue }
                        ticked.append(lines[i])
                        lines[i] = lines[i].replacingOccurrences(of: "[ ]", with: "[x]")
                    default:
                        let own = lines.indices.filter { lines[$0].contains("base \(round)-") }
                        guard let i = own.randomElement(using: &rng) else { continue }
                        removed.append(lines[i].replacingOccurrences(of: "[x]", with: "[ ]"))
                        ticked.removeAll { $0 == lines[i].replacingOccurrences(of: "[x]", with: "[ ]") }
                        lines.remove(at: i)
                    }
                }
                return (lines, added, removed, ticked)
            }
            let k = edit("mac"), p = edit("phone")
            let baseText = base.joined(separator: "\n"), kept = k.lines.joined(separator: "\n"), parked = p.lines.joined(separator: "\n")
            let result: String
            switch ParkedRule.settle(base: baseText, kept: kept, parked: parked) {
            case .keepCopy: copyRounds += 1; continue
            case .nothingNew: result = kept
            case .merged(let text): result = text
            }
            mergedRounds += 1
            let out = result.components(separatedBy: "\n")
            for line in k.added + p.added {
                XCTAssertEqual(out.filter { $0 == line }.count, 1, "round \(round): an added line is missing or doubled: \(line)")
            }
            for line in k.removed + p.removed {
                XCTAssertFalse(out.contains(line) || out.contains(line.replacingOccurrences(of: "[ ]", with: "[x]")),
                               "round \(round): a removed line is back: \(line)")
            }
            for line in k.ticked + p.ticked where !(k.removed + p.removed).contains(line) {
                XCTAssertTrue(out.contains(line.replacingOccurrences(of: "[ ]", with: "[x]")), "round \(round): a tick is lost: \(line)")
                XCTAssertFalse(out.contains(line), "round \(round): a ticked task is open again: \(line)")
            }
            // every untouched base line is there exactly as often as before
            for line in Set(base) where line.contains("base \(round)-") || line.contains("step \(round)-") {
                if (k.removed + p.removed + k.ticked + p.ticked).contains(line) { continue }
                XCTAssertEqual(out.filter { $0 == line }.count, base.filter { $0 == line }.count, "round \(round): \(line)")
            }
        }
        XCTAssertGreaterThan(mergedRounds, 1000, "the rule hardly ever merges: \(mergedRounds) of 4000")
    }

    // MARK: The records

    func testTheSharedTextIsFoundOnlyThroughTheRecords() {
        func w(_ a: String, _ b: String) -> NoteWrite { NoteWrite(note: "n", written: a, base: b) }
        XCTAssertEqual(ParkedRule.base(kept: "k", parked: "p", records: [w("k", "a"), w("p", "a")]), .proven("a"))
        XCTAssertEqual(ParkedRule.base(kept: "k", parked: "p", records: [w("k", "a")]), .unknown, "the other device is on an older build")
        XCTAssertEqual(ParkedRule.base(kept: "k2", parked: "p", records: [w("k2", "k"), w("k", "a"), w("p", "a")]), .proven("a"))
        XCTAssertEqual(ParkedRule.base(kept: "k", parked: "p", records: [w("p", "k")]), .unknown, "iCloud does not park a newer text: something was written back")
        XCTAssertEqual(ParkedRule.base(kept: "k", parked: "p", records: [w("k", "a"), w("k", "b"), w("p", "a")]), .unknown, "two stories")
        XCTAssertEqual(ParkedRule.base(kept: "a", parked: "p", records: [w("b", "a"), w("a", "b"), w("p", "a")]), .unknown, "there and back: which a?")
    }

    // MARK: Two devices

    private struct Device {
        let vault: Vault
        let root: URL
        func text() throws -> String { try String(contentsOf: vault.url(for: "Inbox.md"), encoding: .utf8) }
        func write(_ change: (String) -> String) throws {
            var note = try vault.loadNote(relativePath: "Inbox.md")
            note.text = change(note.text)
            try vault.save(note)
        }
    }

    private func device(_ name: String, writesRecords: Bool = true) throws -> Device {
        let vault = try makeTemporaryVault()
        roots.append(vault.rootURL)
        if writesRecords {
            NoteWriteLog.use(deviceID: name, root: vault.rootURL, localFolder: vault.rootURL.appendingPathComponent("local-\(name)"))
        }
        try base.write(to: vault.url(for: "Inbox.md"), atomically: true, encoding: .utf8)
        return Device(vault: vault, root: vault.rootURL)
    }

    /// iCloud: the small files of `from` arrive at `to`.
    private func carryRecords(_ from: Device, _ to: Device) throws {
        let fm = FileManager.default
        let source = from.vault.stateFolderURL.appendingPathComponent(NoteWriteLog.folderName)
        let target = to.vault.stateFolderURL.appendingPathComponent(NoteWriteLog.folderName)
        try fm.createDirectory(at: target, withIntermediateDirectories: true)
        for name in (try? fm.contentsOfDirectory(atPath: source.path)) ?? [] {
            try? fm.removeItem(at: target.appendingPathComponent(name))
            try fm.copyItem(at: source.appendingPathComponent(name), to: target.appendingPathComponent(name))
        }
    }

    /// Ten seconds later: nobody is writing in the note any more.
    private var later: Date { Date().addingTimeInterval(10) }

    func testTwoDevicesChangeTheInboxAndOneNoteHoldsBoth() throws {
        let mac = try device("mac"), phone = try device("phone")
        try mac.write { self.with($0, "- [ ] Call the joiner", "- [x] Call the joiner") }
        for i in 1...3 { try phone.write { self.with($0, "the shed\n", "the shed\n- Thought \(i)\n") } }
        let parked = try Data(phone.text().utf8)
        // The phone's list is not here yet: waited for, nothing written.
        let before = try mac.text()
        XCTAssertEqual(mac.vault.join(parked: parked, into: "Inbox.md", now: later), .wait)
        XCTAssertEqual(try mac.text(), before)
        try carryRecords(phone, mac)
        XCTAssertEqual(mac.vault.join(parked: parked, into: "Inbox.md", now: later), .joined)
        let text = try mac.text()
        XCTAssertTrue(text.contains("- [x] Call the joiner") && text.contains("- Thought 1") && text.contains("- Thought 3"), text)
        // Closed before iCloud's list was cleared: the same version again brings nothing twice.
        XCTAssertEqual(mac.vault.join(parked: parked, into: "Inbox.md", now: later), .nothingNew)
        XCTAssertEqual(try mac.text(), text)
    }

    func testBothDevicesPutThemTogetherToTheSameText() throws {
        let mac = try device("mac"), phone = try device("phone")
        try mac.write { self.with($0, "- [ ] Call the joiner", "- [x] Call the joiner") }
        try phone.write { self.with($0, "the shed\n", "the shed\n- Thought\n") }
        let kept = try mac.text(), parked = try Data(phone.text().utf8)
        try carryRecords(phone, mac)
        try carryRecords(mac, phone)
        try kept.write(to: phone.vault.url(for: "Inbox.md"), atomically: true, encoding: .utf8)
        XCTAssertEqual(mac.vault.join(parked: parked, into: "Inbox.md", now: later), .joined)
        XCTAssertEqual(phone.vault.join(parked: parked, into: "Inbox.md", now: later), .joined)
        XCTAssertEqual(try mac.text(), try phone.text())
    }

    func testAnOlderBuildOnTheOtherSideMakesACopyAfterTenMinutes() throws {
        let mac = try device("mac"), old = try device("old", writesRecords: false)
        try mac.write { self.with($0, "- [ ] Call the joiner", "- [x] Call the joiner") }
        try old.write { self.with($0, "- [ ] Book the ferry", "- [x] Book the ferry") }
        let parked = try Data(old.text().utf8), now = later
        XCTAssertEqual(mac.vault.join(parked: parked, into: "Inbox.md", now: now), .wait)
        XCTAssertEqual(mac.vault.join(parked: parked, into: "Inbox.md", now: now.addingTimeInterval(599)), .wait)
        XCTAssertEqual(mac.vault.join(parked: parked, into: "Inbox.md", now: now.addingTimeInterval(601)), .copy)
        XCTAssertEqual(mac.vault.join(parked: Data("other".utf8), into: "Inbox.md", mayWait: false), .copy, "a folder about to move")
    }

    func testANoteWrittenAMomentAgoIsLeftAlone() throws {
        let mac = try device("mac"), phone = try device("phone")
        try mac.write { self.with($0, "- [ ] Call the joiner", "- [x] Call the joiner") }
        try phone.write { self.with($0, "- [ ] Book the ferry", "- [x] Book the ferry") }
        try carryRecords(phone, mac)
        XCTAssertEqual(try mac.vault.join(parked: Data(phone.text().utf8), into: "Inbox.md"), .wait)
    }

    func testATextChangedByAnotherProgramHasNoRecordAndIsNeverGuessedAt() throws {
        let mac = try device("mac")
        var note = try mac.vault.loadNote(relativePath: "Inbox.md")
        note.text += "- Mine\n"
        // Within the second `save` lets pass, another program wrote.
        let date = mac.vault.modificationDate(of: "Inbox.md")!
        try (base + "- Theirs\n").write(to: mac.vault.url(for: "Inbox.md"), atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.modificationDate: date], ofItemAtPath: mac.vault.url(for: "Inbox.md").path)
        try mac.vault.save(note)
        XCTAssertEqual(NoteWriteLog.log(for: mac.root)?.records(of: "Inbox.md"), [])
    }

    func testTheRecordsStaySmallAndOutOfTheBackups() throws {
        let mac = try device("mac")
        for i in 0..<90 { try mac.write { $0 + "- line \(i)\n" } }
        let log = try XCTUnwrap(NoteWriteLog.log(for: mac.root))
        XCTAssertEqual(log.records(of: "Inbox.md").count, NoteWriteLog.writesPerNote)
        XCTAssertNotNil(log.text(NoteWrite.print(base), of: "Inbox.md"), "the text the other device last saw is still here")
        let place = log.localFolder.appendingPathComponent(NoteWriteLog.name(of: "Inbox.md"))
        XCTAssertLessThanOrEqual(try FileManager.default.contentsOfDirectory(atPath: place.path).count, NoteWriteLog.textsPerNote)
        NoteWriteLog.clearOldTexts(in: log.localFolder)
        XCTAssertNotNil(log.text(NoteWrite.print(base), of: "Inbox.md"))
        NoteWriteLog.clearOldTexts(in: log.localFolder, now: Date().addingTimeInterval(NoteWriteLog.textsLast + 60))
        XCTAssertFalse(FileManager.default.fileExists(atPath: place.path))
        let backup = try XCTUnwrap(try mac.vault.makeBackup(reason: "manual"))
        let copy = mac.vault.backupsURL.appendingPathComponent(backup.folderName)
        XCTAssertFalse(FileManager.default.fileExists(atPath: copy.appendingPathComponent("\(Vault.stateFolderName)/\(NoteWriteLog.folderName)").path))
    }

    // MARK: From the second review

    /// Ticked, then the tick taken off: the text is an old one again.
    func testATickTakenOffIsNotBroughtBackByAJoin() throws {
        let mac = try device("mac"), phone = try device("phone")
        let ticked = with(base, "- [ ] Call the joiner", "- [x] Call the joiner")
        try mac.write { _ in ticked }
        try ticked.write(to: phone.vault.url(for: "Inbox.md"), atomically: true, encoding: .utf8)
        try phone.write { self.with($0, "the shed\n", "the shed\n- Thought\n") }
        try mac.write { _ in self.base }
        try carryRecords(phone, mac)
        let parked = try Data(phone.text().utf8), now = later
        XCTAssertEqual(mac.vault.join(parked: parked, into: "Inbox.md", now: now), .wait)
        XCTAssertEqual(mac.vault.join(parked: parked, into: "Inbox.md", now: now.addingTimeInterval(601)), .copy)
        XCTAssertEqual(try mac.text(), base)
        // The other way round: the old text is the parked one. It is not thrown away.
        try carryRecords(mac, phone)
        XCTAssertNotEqual(phone.vault.join(parked: Data(base.utf8), into: "Inbox.md", now: now), .nothingNew)
        XCTAssertEqual(phone.vault.join(parked: Data(base.utf8), into: "Inbox.md", now: now.addingTimeInterval(601)), .copy)
    }

    func testTheOtherDeviceGoesOnFromItsOwnTextAfterAJoin() throws {
        let mac = try device("mac"), phone = try device("phone")
        try mac.write { self.with($0, "- [ ] Call the joiner", "- [x] Call the joiner") }
        try phone.write { self.with($0, "^t333333\n", "^t333333\n- [ ] Milk\n") }
        let first = try Data(phone.text().utf8)
        try carryRecords(phone, mac)
        XCTAssertEqual(mac.vault.join(parked: first, into: "Inbox.md", now: later), .joined)
        try phone.write { self.with($0, "- [ ] Milk", "- [x] Milk") }
        try carryRecords(phone, mac)
        XCTAssertEqual(try mac.vault.join(parked: Data(phone.text().utf8), into: "Inbox.md", now: later), .joined)
        XCTAssertEqual(try mac.text().components(separatedBy: "Milk").count - 1, 1)
        XCTAssertTrue(try mac.text().contains("- [x] Milk"))
        // Closed before iCloud's list was cleared, and he went on with the note.
        try mac.write { self.with($0, "- [x] Milk", "- [x] Milk and bread") }
        XCTAssertEqual(mac.vault.join(parked: first, into: "Inbox.md", now: later), .nothingNew)
        XCTAssertEqual(try mac.text().components(separatedBy: "Milk").count - 1, 1)
    }

    /// Half an hour of writing on the Mac is many saves; the phone changed one line meanwhile.
    func testALongStretchOfWritingStillLeadsBack() throws {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        var all = [NoteWrite(note: "n", written: "p", base: "0", at: start, baseAt: start.addingTimeInterval(-500))]
        for i in 1...1_500 {
            let at = start.addingTimeInterval(Double(i) * 2)
            all.append(NoteWrite(note: "n", written: "m\(i)", base: i == 1 ? "0" : "m\(i - 1)", at: at, baseAt: i == 1 ? start.addingTimeInterval(-500) : at.addingTimeInterval(-2)))
            if i == 1 { all.append(all.remove(at: 0)) }
            var mine = all.filter { $0.written != "p" }
            NoteWriteLog.shorten(&mine, of: "n")
            all = mine + [all.first { $0.written == "p" }!]
        }
        XCTAssertLessThanOrEqual(all.count, NoteWriteLog.writesPerNote + 1)
        XCTAssertEqual(ParkedRule.base(kept: "m1500", parked: "p", records: all), .proven("0"))
        // And through real files: 90 saves, then the phone's one line.
        let mac = try device("mac"), phone = try device("phone")
        try phone.write { self.with($0, "- [ ] Book the ferry", "- [x] Book the ferry") }
        for i in 0..<90 { try mac.write { $0 + "- line \(i)\n" } }
        try carryRecords(phone, mac)
        XCTAssertEqual(try mac.vault.join(parked: Data(phone.text().utf8), into: "Inbox.md", now: later), .joined)
        XCTAssertTrue(try mac.text().contains("- [x] Book the ferry") && mac.text().contains("- line 89"))
    }

    func testANoteWithOtherLineEndsGetsItsCopyAtOnce() throws {
        let mac = try device("mac"), phone = try device("phone")
        try mac.write { self.with($0, "Call the joiner", "Mail the joiner") }
        try phone.write { self.with($0, "Book the ferry", "Book the train") }
        try carryRecords(phone, mac)
        let other = try mac.text().replacingOccurrences(of: "\n", with: "\r\n")
        try other.write(to: mac.vault.url(for: "Inbox.md"), atomically: true, encoding: .utf8)
        let now = later
        _ = try mac.vault.join(parked: Data(phone.text().utf8), into: "Inbox.md", now: now)
        XCTAssertEqual(try mac.vault.join(parked: Data(phone.text().utf8), into: "Inbox.md", now: now.addingTimeInterval(601)), .copy)
    }

    /// Three devices write, look and clash at random, with only five texts, so texts come back all
    /// the time; one save in eight leaves no record, and records come late. The shared text the
    /// records "prove" must be the real one, every time.
    func testTheProofIsNeverWrong() {
        let hard = proofRounds(3_000, texts: 4...40, gaps: true)
        XCTAssertEqual(hard.wrong, 0, "of \(hard.proven) proven, \(hard.copies) left as copies")
        XCTAssertGreaterThan(hard.proven, 500)
        // Everyday life: texts seldom come back, every save has its record.
        let calm = proofRounds(1_500, texts: 100_000...100_000, gaps: false)
        XCTAssertEqual(calm.wrong, 0)
        XCTAssertGreaterThan(calm.proven, calm.copies * 10, "too careful to be of use: \(calm)")
    }

    private func proofRounds(_ rounds: Int, texts range: ClosedRange<Int>, gaps: Bool) -> (proven: Int, copies: Int, wrong: Int) {
        struct Version { var text: String; var parents: [Int]; var at: Date }
        var random = Lcg426(state: 20_261_230), proven = 0, unknown = 0, wrong = 0
        for _ in 0..<rounds {
            var all = [Version(text: "0", parents: [], at: Date(timeIntervalSince1970: 0))]
            var head = [0, 0, 0], records: [(device: Int, write: NoteWrite)] = []
            func before(_ v: Int) -> Set<Int> {
                var out: Set<Int> = [v], open = [v]
                while let n = open.popLast() { for p in all[n].parents where out.insert(p).inserted { open.append(p) } }
                return out
            }
            let texts = Int.random(in: range, using: &random)
            for step in 1...24 {
                let d = Int.random(in: 0..<3, using: &random), o = (d + 1 + Int.random(in: 0..<2, using: &random)) % 3
                let time = Date(timeIntervalSince1970: Double(step) * 60)
                if Int.random(in: 0..<3, using: &random) > 0 {
                    let text = String(Int.random(in: 0..<texts, using: &random)), was = all[head[d]]
                    guard text != was.text else { continue }
                    all.append(Version(text: text, parents: [head[d]], at: time))
                    head[d] = all.count - 1
                    if !gaps || Int.random(in: 0..<8, using: &random) > 0 {
                        records.append((d, NoteWrite(note: "n", written: text, base: was.text, at: time.addingTimeInterval(-0.2), baseAt: was.at.addingTimeInterval(0.4))))
                    }
                    continue
                }
                let mine = before(head[d]), theirs = before(head[o])
                if theirs.contains(head[d]) { head[d] = head[o]; continue }
                if mine.contains(head[o]) || all[head[d]].text == all[head[o]].text { continue }
                let shared = mine.intersection(theirs)
                let nearest = shared.filter { one in !shared.contains { $0 != one && before($0).contains(one) } }
                // What has arrived of each device's list.
                let late = gaps && Int.random(in: 0..<3, using: &random) == 0 ? Int.random(in: 0..<3, using: &random) : -1
                var here = records.enumerated().filter { $0.element.device != late || $0.offset < records.count - 4 }.map(\.element.write)
                // Shortened hard, as after a long stretch of writing.
                if gaps { while here.count > 9 { NoteWriteLog.shorten(&here, of: "n", most: 9, newest: 3) } }
                switch ParkedRule.base(kept: all[head[d]].text, parked: all[head[o]].text,
                                        keptAt: all[head[d]].at, parkedAt: all[head[o]].at, records: here) {
                case .proven(let text):
                    proven += 1
                    if !nearest.contains(where: { all[$0].text == text }) || Set(nearest.map { all[$0].text }).count > 1 {
                        wrong += 1
                        if wrong < 4 {
                            print("WRONG kept v\(head[d]) parked v\(head[o]) said \(text) nearest \(nearest.map { "v\($0)=\(all[$0].text)" }) late \(late)")
                            for (i, v) in all.enumerated() { print("  v\(i) \(v.text) from \(v.parents) at \(Int(v.at.timeIntervalSince1970)) recorded \(here.contains { $0.written == v.text && abs(($0.at ?? .distantPast).timeIntervalSince(v.at)) < 1 })") }
                        }
                    }
                    let joined = "j\(step)"
                    records.append((d, NoteWrite(note: "n", written: joined, base: all[head[d]].text, joined: all[head[o]].text,
                                                 at: time, baseAt: all[head[d]].at, joinedAt: all[head[o]].at)))
                    all.append(Version(text: joined, parents: [head[d], head[o]], at: time))
                    head[d] = all.count - 1
                case .unknown:
                    unknown += 1
                    head[o] = head[d]
                }
            }
        }
        print("PROOF: \(proven) proven, \(unknown) copies, \(wrong) wrong")
        return (proven, unknown, wrong)
    }

    func testWhatIsSaid() {
        var found = ParkedVersionsFound()
        XCTAssertNil(found.joinedMessage(hiding: nil))
        found.joined = [.init(note: "Work/Pay.md", title: "Pay"), .init(note: "Inbox.md", title: "Inbox")]
        XCTAssertEqual(found.joinedMessage(hiding: "Work"), "\u{201C}Inbox\u{201D} was changed on two devices. Both changes are in it.")
        XCTAssertEqual(found.joinedMessage(hiding: nil), "2 notes were changed on two devices. Both changes are in them.")
    }
}
