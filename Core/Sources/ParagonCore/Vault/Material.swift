import Foundation

/// Build 421: **a project's Material** — everything that belongs to it and lives somewhere
/// else: mind maps, files and scans, pages and videos, mails.
///
/// In the note it is one section, one line per thing:
///
///     ## Material
///     - [Kitchen ideas](seedboard://project?board=…)
///     - [Offer from the joiner](../Attachments/offer.pdf)
///     - [How to oil a worktop](https://example.com/worktop)
///
/// The panel on the project page reads these lines; nothing is kept anywhere else, so an older
/// PARAGON, Obsidian or a text editor shows the same list. The heading and the line shape are
/// shared with the other apps (the plan "from idea to project", section 7).
public enum Material {
    public static let heading = "Material"

    /// The four groups of the panel, in the order they are shown, and what fits none of them.
    public enum Kind: String, CaseIterable, Sendable {
        case mindMap, file, page, mail, other

        /// The group's name on the panel.
        public var title: String {
            switch self {
            case .mindMap: return "Mind maps"
            case .file: return "Files and scans"
            case .page: return "Pages and videos"
            case .mail: return "Mails"
            case .other: return "Other"
            }
        }
    }

    /// One line of the section.
    public struct Line: Equatable, Identifiable, Sendable {
        /// The line's number in the note's body.
        public var lineIndex: Int
        public var title: String
        /// What it opens: a link with a scheme, or a file's place seen from the note. Empty for
        /// a line that is only words.
        public var address: String
        /// `![words](file)`: a picture shown in the note.
        public var isPicture: Bool
        public var kind: Kind

        public var id: String { "\(lineIndex)#\(address)#\(title)" }

        /// The address as a link another app or the browser opens; nil for a file in the folder.
        public var url: URL? {
            guard let url = URL(string: address), let scheme = url.scheme, !scheme.isEmpty,
                  MarkdownLinks.mayOpen(url) else { return nil }
            return url
        }
    }

    /// `[words](address)` or `![words](address)` anywhere in a line: the first one counts.
    private static let linkRegex = try! NSRegularExpression(pattern: #"(!?)\[([^\[\]\n]*)\]\(([^()\s]+)\)"#)

    /// The group an address belongs to.
    public static func kind(ofAddress address: String, isPicture: Bool = false) -> Kind {
        guard !isPicture, !address.isEmpty else { return address.isEmpty ? .other : .file }
        guard let scheme = URL(string: address)?.scheme?.lowercased(), !scheme.isEmpty else { return .file }
        switch scheme {
        case "seedboard": return .mindMap
        case "http", "https": return .page
        case "message", "mailto", "amsmail", "amsmailcompanion": return .mail
        case "amsfilemate", "file": return .file
        default: return .other
        }
    }

    /// The lines of the note's Material section, in the order they stand. A line without a
    /// link is listed with its words (`other`); an empty line and a sub-heading are not lines.
    public static func lines(in note: Note) -> [Line] {
        let all = note.lines
        guard let range = sectionRange(in: all) else { return [] }
        var out: [Line] = []
        for index in range {
            let trimmed = all[index].trimmingCharacters(in: .whitespaces)
            guard trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") || trimmed.hasPrefix("+ ") else { continue }
            let words = String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces)
            guard !words.isEmpty else { continue }
            let ns = words as NSString
            if let m = linkRegex.firstMatch(in: words, range: NSRange(location: 0, length: ns.length)) {
                let picture = m.range(at: 1).length > 0
                let address = ns.substring(with: m.range(at: 3))
                var title = ns.substring(with: m.range(at: 2)).trimmingCharacters(in: .whitespaces)
                // Words beside the link ("Offer [open](…)") belong to the title.
                let beside = (ns.substring(to: m.range.location) + ns.substring(from: NSMaxRange(m.range)))
                    .trimmingCharacters(in: .whitespaces)
                if !beside.isEmpty { title = title.isEmpty ? beside : beside + " · " + title }
                if title.isEmpty { title = shortName(ofAddress: address) }
                out.append(Line(lineIndex: index, title: title, address: address, isPicture: picture,
                                kind: kind(ofAddress: address, isPicture: picture)))
            } else {
                out.append(Line(lineIndex: index, title: words, address: "", isPicture: false, kind: .other))
            }
        }
        return out
    }

    /// The lines of each group that has any, groups in the panel's order.
    public static func groups(in note: Note) -> [(kind: Kind, lines: [Line])] {
        let all = lines(in: note)
        return Kind.allCases.compactMap { kind in
            let here = all.filter { $0.kind == kind }
            return here.isEmpty ? nil : (kind, here)
        }
    }

    /// The section's heading: "Material" at level 2 or deeper. Never the note's title line, so
    /// a project that is itself called "Material" keeps its tasks and notes out of the panel.
    static func isSectionHeading(_ line: String) -> Bool {
        Note.headingLevel(line) >= 2 && Note.isHeading(line, titled: heading)
    }

    /// The body lines under `## Material`, up to the next heading of the same or a higher level.
    static func sectionRange(in lines: [String]) -> Range<Int>? {
        guard let heading = lines.firstIndex(where: { isSectionHeading($0) }) else { return nil }
        let level = Note.headingLevel(lines[heading])
        var end = heading + 1
        while end < lines.count {
            let l = Note.headingLevel(lines[end])
            if l > 0 && l <= level { break }
            end += 1
        }
        return (heading + 1)..<end
    }

    /// A name for an address that came without words: a web page's host, a file's name.
    public static func shortName(ofAddress address: String) -> String {
        if let url = URL(string: address), let scheme = url.scheme, !scheme.isEmpty {
            if let host = url.host, !host.isEmpty, ["http", "https"].contains(scheme.lowercased()) {
                return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
            }
            switch kind(ofAddress: address) {
            case .mindMap: return "Mind map"
            case .mail: return "Mail"
            default: return "Link"
            }
        }
        let name = (address as NSString).lastPathComponent
        return name.removingPercentEncoding ?? name
    }

    /// Words that are safe as a link's title: one line, no square brackets (they would end the
    /// title early). A `#`, `>` or `@` in it does nothing: a Material line is not a task, and
    /// only task lines and the `tags:` line are read for tags, dates and people.
    ///
    /// `whole`: nothing is cut. What another app or the share page hands over is kept to the
    /// last letter (found by the second reviewer: three shared paragraphs lost all but 300
    /// letters); only a name he types himself in **Add link** is held to 300.
    public static func cleanTitle(_ words: String, whole: Bool = false) -> String {
        let title = TaskParser.collapseWhitespace(
            words.replacingOccurrences(of: "\r", with: " ").replacingOccurrences(of: "\n", with: " "))
            .replacingOccurrences(of: "[", with: "(").replacingOccurrences(of: "]", with: ")")
        return (whole ? title : String(title.prefix(300))).trimmingCharacters(in: .whitespaces)
    }

    /// An address that is safe inside `(…)`: no space, no round bracket.
    public static func cleanAddress(_ address: String) -> String {
        address.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "%20")
            .replacingOccurrences(of: "(", with: "%28")
            .replacingOccurrences(of: ")", with: "%29")
            .replacingOccurrences(of: "\n", with: "")
            .replacingOccurrences(of: "\r", with: "")
    }

    /// The line for one thing: `- [Title](address)`.
    public static func line(title: String, address: String, whole: Bool = false) -> String {
        let address = cleanAddress(address)
        let title = cleanTitle(title, whole: whole)
        return "- [\(title.isEmpty ? shortName(ofAddress: address) : title)](\(address))"
    }

    /// What a hand-over's words and link become: the line to write, and the address it is
    /// known by (empty: only words).
    ///
    /// - `[Title](link)` as the whole text (another app wrote the line itself): kept as it is.
    /// - A link beside the words (the share sheet's `url`): the words are the title.
    /// - A link inside the words: taken out as the address, the rest is the title.
    /// - No link at all: the words, as a plain line.
    public static func line(text: String, url: URL?) -> (line: String, address: String) {
        let words = TaskParser.collapseWhitespace(
            text.replacingOccurrences(of: "\r", with: " ").replacingOccurrences(of: "\n", with: " "))
        let ns = words as NSString
        if let m = linkRegex.firstMatch(in: words, range: NSRange(location: 0, length: ns.length)),
           m.range.location == 0, m.range.length == ns.length, m.range(at: 1).length == 0 {
            let address = ns.substring(with: m.range(at: 3))
            return (line(title: ns.substring(with: m.range(at: 2)), address: address, whole: true), cleanAddress(address))
        }
        if let url {
            let address = url.absoluteString
            var title = words.replacingOccurrences(of: address, with: "").trimmingCharacters(in: .whitespaces)
            if title.isEmpty { title = shortName(ofAddress: address) }
            return (line(title: title, address: address, whole: true), cleanAddress(address))
        }
        if let found = firstBareLink(in: words) {
            var title = (ns.substring(to: found.range.location) + ns.substring(from: NSMaxRange(found.range)))
                .trimmingCharacters(in: .whitespaces)
            if title.isEmpty { title = shortName(ofAddress: found.address) }
            return (line(title: title, address: found.address, whole: true), cleanAddress(found.address))
        }
        return ("- " + cleanTitle(words, whole: true), "")
    }

    private static let bareLinkRegex = try! NSRegularExpression(pattern: #"(?<![\w(\[])[A-Za-z][A-Za-z0-9+.\-]*://[^\s<>\[\]]+"#)

    private static func firstBareLink(in words: String) -> (range: NSRange, address: String)? {
        let ns = words as NSString
        guard let m = bareLinkRegex.firstMatch(in: words, range: NSRange(location: 0, length: ns.length)) else { return nil }
        var address = ns.substring(with: m.range)
        var range = m.range
        // A full stop or comma that ends the sentence is not part of the address.
        while let last = address.last, ".,;:!?".contains(last) {
            address.removeLast()
            range.length -= 1
        }
        guard let url = URL(string: cleanAddress(address)), MarkdownLinks.mayOpen(url) else { return nil }
        return (range, address)
    }

    /// Adds one line at the end of the section (made at the end of the note when missing).
    /// **Never twice:** a line with the same address is already there — or, for a line that is
    /// only words, the same words — and nothing is added. Returns whether it was added.
    @discardableResult
    public static func add(line: String, address: String, to note: inout Note) -> Bool {
        let there = lines(in: note)
        if !address.isEmpty {
            if there.contains(where: { cleanAddress($0.address) == address }) { return false }
        } else {
            let words = String(line.dropFirst(2))
            if there.contains(where: { $0.address.isEmpty && $0.title == words }) { return false }
        }
        note.appendLine(line, under: heading, fromLevel: 2)
        return true
    }

    /// Takes one line out of the section, by its place and its words (so a list that changed
    /// under the panel never loses a neighbour). Nil when the line is not there any more.
    /// Build 421, second review: it gives back the text of the line it took out, so Undo puts
    /// back that very line, not the one that stood at the panel's old line number.
    @discardableResult
    public static func remove(_ line: Line, from note: inout Note) -> String? {
        guard let now = lines(in: note).first(where: { $0.lineIndex == line.lineIndex && $0.address == line.address && $0.title == line.title })
                ?? lines(in: note).first(where: { $0.address == line.address && $0.title == line.title }) else { return nil }
        var all = note.lines
        guard all.indices.contains(now.lineIndex) else { return nil }
        let taken = all.remove(at: now.lineIndex)
        note.lines = all
        return taken
    }

    // MARK: Two changed copies of one project

    private static let placeholder = "\u{1}paragon-material-section\u{1}"

    /// Puts two changed copies of a note together like `TextMerge.threeWayKeepingTaskMarks`,
    /// and one case more: **both copies added lines to Material**. To the plain merge that is
    /// "new lines in the same place" and a conflict, though each line is a thing of its own.
    /// So when the plain merge gives up, the Material section is set aside, the rest is put
    /// together as before, and the section gets the lines of both — **only when both copies
    /// only added lines**. A line that one copy took out or changed is never brought back by
    /// the other: that stays a conflict, and both copies are kept.
    public static func threeWay(base: String, mine: String, theirs: String) -> TextMerge.Result {
        let plain = TextMerge.threeWayKeepingTaskMarks(base: base, mine: mine, theirs: theirs)
        guard plain == .conflict else { return plain }
        let b = setAside(base), m = setAside(mine), t = setAside(theirs)
        // Without a section in both changed copies there is nothing this can add.
        guard let mineLines = m.section, let theirLines = t.section else { return .conflict }
        let baseLines = b.section ?? []
        guard let addedHere = onlyAdded(to: baseLines, in: mineLines), onlyAdded(to: baseLines, in: theirLines) != nil else {
            return .conflict
        }
        guard case .merged(let rest) = TextMerge.threeWayKeepingTaskMarks(base: b.rest, mine: m.rest, theirs: t.rest) else {
            return .conflict
        }
        var section = theirLines
        for line in addedHere where !section.contains(line) { section.append(line) }
        var out: [String] = []
        var placed = false
        for line in rest.components(separatedBy: "\n") {
            guard line == placeholder else { out.append(line); continue }
            // Two placeholders: both copies made the section, in different places.
            guard !placed else { return .conflict }
            placed = true
            out.append(t.headingLine ?? m.headingLine ?? "## \(heading)")
            out += section
        }
        guard placed else { return .conflict }
        return .merged(out.joined(separator: "\n"))
    }

    /// The text with its Material section (heading and lines, not the empty lines after them)
    /// replaced by one stand-in line, and the section's lines that are not empty.
    private static func setAside(_ text: String) -> (rest: String, section: [String]?, headingLine: String?) {
        let all = text.components(separatedBy: "\n")
        guard let heading = all.firstIndex(where: { isSectionHeading($0) }) else {
            return (text, nil, nil)
        }
        let level = Note.headingLevel(all[heading])
        var end = heading + 1
        while end < all.count {
            let l = Note.headingLevel(all[end])
            if l > 0 && l <= level { break }
            end += 1
        }
        var lastWords = end
        while lastWords > heading + 1, all[lastWords - 1].trimmingCharacters(in: .whitespaces).isEmpty { lastWords -= 1 }
        let section = all[(heading + 1)..<lastWords].filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        var rest = Array(all[..<heading])
        rest.append(placeholder)
        rest += all[lastWords...]
        return (rest.joined(separator: "\n"), section, all[heading])
    }

    /// The lines `changed` has beyond `base`, when every line of `base` is still in `changed`,
    /// unchanged and in its order. Nil when a line was taken out, changed or moved.
    private static func onlyAdded(to base: [String], in changed: [String]) -> [String]? {
        var added: [String] = []
        var next = 0
        for line in changed {
            if next < base.count, line == base[next] { next += 1 } else { added.append(line) }
        }
        return next == base.count ? added : nil
    }
}
