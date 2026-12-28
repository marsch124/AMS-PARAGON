import Foundation

public enum FrontmatterValue: Equatable, Sendable {
    case string(String)
    case list([String])
}

/// A small, order-preserving YAML subset: `key: value`, `key: [a, b]` and block lists.
/// Lines it does not understand (comments, nested blocks, keys with spaces) are kept
/// verbatim and written back in place, so saving never loses what another editor wrote.
///
/// A value nobody changed is written back with the very lines it was read from (audit finding
/// 46): quotes, block lists, comments inside a list and a text over several lines
/// (`key: |`) stay as they were typed. Only a changed value gets this app's own form.
public struct Frontmatter: Equatable, Sendable {
    enum Entry: Equatable, Sendable {
        case key(String)
        case raw(String)
        /// An earlier line of a key that is written again further down. The last one counts;
        /// this one is only kept, and goes when the key is removed.
        case shadowed(String, [String])
    }

    /// The lines a value was read from.
    private struct Source: Sendable {
        var lines: [String]
        /// The lines among them that are not the value (comments, blank lines, nested blocks):
        /// they stay in the note when the value is changed.
        var notValue: [String] = []
    }

    private var order: [Entry] = []
    private var storage: [String: FrontmatterValue] = [:]
    private var sources: [String: Source] = [:]
    /// The two `---` lines as they were written.
    private var opening = "---"
    private var closing = "---"
    /// `---` straight after `---`: nothing in it, but it is the note's own text.
    private var isEmptyBlock = false
    /// The file ended with the closing `---` itself, without a line end after it.
    private var endsAtTheFence = false

    /// Two are equal when they say the same, however it is written.
    public static func == (a: Frontmatter, b: Frontmatter) -> Bool {
        a.order == b.order && a.storage == b.storage && a.isEmptyBlock == b.isEmptyBlock
    }

    public init() {}

    public var keys: [String] {
        order.compactMap { if case .key(let k) = $0 { return k } else { return nil } }
    }

    public var isEmpty: Bool { order.isEmpty }

    public subscript(key: String) -> FrontmatterValue? {
        get { storage[key] }
        set {
            // Build 420: a value is one line. See `oneLine`.
            let newValue = newValue.map(Self.oneLine)
            guard newValue != storage[key] else { return }
            keepWhatIsNotTheValue(of: key)
            if let newValue {
                if storage[key] == nil { order.append(.key(key)) }
                storage[key] = newValue
                isEmptyBlock = false
            } else {
                storage[key] = nil
                order.removeAll { entry in
                    if case .shadowed(key, _) = entry { return true }
                    return entry == .key(key)
                }
            }
        }
    }

    /// Build 420: **a value never holds a line break.** This form writes `key: value` on one
    /// line; a title pasted or dictated with a break in it was written over two, the second
    /// line read as prose, and with that the whole block stopped being the note's facts —
    /// title, due day, status and all. Every kind of break (and the spaces around it) becomes
    /// one space, at the moment the value is set, so what is held is what will be read back.
    static func oneLine(_ value: FrontmatterValue) -> FrontmatterValue {
        switch value {
        case .string(let s): return .string(oneLine(s))
        case .list(let items): return .list(items.map(oneLine))
        }
    }

    public static func oneLine(_ s: String) -> String {
        guard s.contains(where: \.isNewline) else { return s }
        return s.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    private mutating func appendRaw(_ line: String) {
        order.append(.raw(line))
    }

    /// The value is about to change: comments that stood between its lines stay, below it.
    private mutating func keepWhatIsNotTheValue(of key: String) {
        guard let source = sources.removeValue(forKey: key), !source.notValue.isEmpty,
              let at = order.firstIndex(of: .key(key)) else { return }
        order.insert(contentsOf: source.notValue.map(Entry.raw), at: at + 1)
    }

    /// A key read from the text. Written a second time, the earlier line is kept as it was.
    private mutating func read(_ key: String, _ value: FrontmatterValue, from lines: [String]) {
        if storage[key] != nil, let at = order.firstIndex(of: .key(key)) {
            order[at] = .shadowed(key, sources[key]?.lines ?? [])
        }
        order.append(.key(key))
        // Build 420: one line also when read (a lone CR or U+2028 inside a value survives the
        // split into lines), so a value and a link written to it say the same.
        storage[key] = Self.oneLine(value)
        sources[key] = Source(lines: lines)
    }

    /// `|`, `>`, `|-`, `>2` …: the text stands on the indented lines that follow.
    private static func startsTextBlock(_ rest: String) -> Bool {
        rest.range(of: #"^[|>][-+0-9]{0,2}(\s+#.*)?$"#, options: .regularExpression) != nil
    }

    public func string(_ key: String) -> String? {
        switch storage[key] {
        case .string(let s): return s.isEmpty ? nil : s
        case .list(let l): return l.first
        case nil: return nil
        }
    }

    public func list(_ key: String) -> [String] {
        switch storage[key] {
        case .string(let s):
            return s.isEmpty ? [] : [s]
        case .list(let l):
            return l
        case nil:
            return []
        }
    }

    public func bool(_ key: String) -> Bool? {
        guard let s = string(key)?.lowercased() else { return nil }
        if ["true", "yes", "on", "1"].contains(s) { return true }
        if ["false", "no", "off", "0"].contains(s) { return false }
        return nil
    }

    public mutating func set(_ key: String, _ value: String) {
        self[key] = .string(value)
    }

    public mutating func set(_ key: String, list: [String]) {
        self[key] = .list(list)
    }

    public mutating func remove(_ key: String) {
        self[key] = nil
    }

    // MARK: Parsing

    /// Splits a document into frontmatter (if it starts with a `---` fence) and body.
    /// A leading `---` that turns out to enclose prose (a horizontal rule) is left as body.
    public static func parse(_ text: String) -> (frontmatter: Frontmatter, body: String) {
        // Swift treats "\r\n" as one character, so Windows line endings would never split on
        // "\n"; they are normalised here, which also gives the whole note plain line feeds.
        var cleaned = text.replacingOccurrences(of: "\r\n", with: "\n")
        if cleaned.hasPrefix("\u{FEFF}") { cleaned = String(cleaned.dropFirst()) }
        let lines = cleaned.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        guard lines.first?.trimmingCharacters(in: .whitespacesAndNewlines) == "---" else {
            return (Frontmatter(), cleaned)
        }
        guard let closing = lines.dropFirst().firstIndex(where: { $0.trimmingCharacters(in: .whitespacesAndNewlines) == "---" }) else {
            return (Frontmatter(), cleaned)
        }
        var fm = Frontmatter()
        fm.opening = lines[0]
        fm.closing = lines[closing]
        fm.isEmptyBlock = closing == 1
        fm.endsAtTheFence = closing == lines.count - 1
        var pendingListKey: String?
        // Lines since the last item of that list. They are part of it only when another item
        // follows.
        var held: [String] = []
        func letGo() {
            held.forEach { fm.appendRaw($0) }
            held = []
        }
        // Build 420: the `title:` line just read, as it stands after the colon, while the very
        // next line may still be the rest of it (see below).
        var titleRest: String?
        var at = 1
        while at < closing {
            let line = lines[at].trimmingCharacters(in: .init(charactersIn: "\r"))
            at += 1
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            let openTitle = titleRest
            titleRest = nil
            if trimmed.isEmpty || trimmed.hasPrefix("#") {
                if pendingListKey != nil { held.append(line) } else { fm.appendRaw(line) }
                continue
            }
            if let key = pendingListKey, let item = listItem(line) {
                fm.storage[key] = .list(fm.list(key) + [oneLine(item)])
                fm.sources[key]?.lines += held + [line]
                fm.sources[key]?.notValue += held
                held = []
                continue
            }
            let indented = line.first?.isWhitespace == true
            if indented, pendingListKey != nil {
                held.append(line)
                continue
            }
            guard let colon = line.firstIndex(of: ":"), !indented else {
                // An indented line belongs to a nested block we keep as written; an
                // unindented line without a colon is prose, so this is not frontmatter.
                if indented { fm.appendRaw(line); continue }
                // Build 420: **a title broken over two lines is healed when it is read.** A
                // build before 420 (still on another device, or long ago) wrote a title with a
                // line break as `title: Trip` + `to Rome`, and that second line made the whole
                // block "not frontmatter": title, due day and status were gone. A line without
                // a colon straight after the `title:` line is the rest of the title. Only for
                // `title`: for any key, prose between two rules would pass for a note's facts.
                // The lines stay as they are in the file until the title is next changed.
                // A line that starts a list, a task or a quote is never part of a title. The
                // healed title has no lines of its own any more, so the next save of the note
                // writes it on one line and a device on an older build reads it again too.
                if let rest = openTitle, !Self.startsAListOrQuote(trimmed) {
                    let whole = rest + " " + trimmed
                    fm.storage["title"] = .string(oneLine(whole))
                    fm.sources["title"] = nil
                    titleRest = whole
                    continue
                }
                return (Frontmatter(), cleaned)
            }
            pendingListKey = nil
            letGo()
            let key = String(line[..<colon]).trimmingCharacters(in: .whitespaces)
            guard !key.isEmpty, !key.contains(" "), !key.contains("\t") else {
                fm.appendRaw(line)
                continue
            }
            let rest = String(line[line.index(after: colon)...]).trimmingCharacters(in: .whitespaces)
            if rest.isEmpty {
                fm.read(key, .list([]), from: [line])
                pendingListKey = key
            } else if rest.hasPrefix("[") && rest.hasSuffix("]") {
                let items = splitInlineList(String(rest.dropFirst().dropLast()))
                fm.read(key, .list(items), from: [line])
            } else if startsTextBlock(rest) {
                var block: [String] = []
                while at < closing, lines[at].first?.isWhitespace == true
                        || lines[at].trimmingCharacters(in: .whitespaces).isEmpty {
                    block.append(lines[at].trimmingCharacters(in: .init(charactersIn: "\r")))
                    at += 1
                }
                let words = block.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                fm.read(key, .string(words.joined(separator: " ")), from: [line] + block)
            } else if key == "title", rest.hasPrefix("\""), !closesItsQuote(rest),
                      let end = (at..<closing).first(where: { closesItsQuote(lines[$0].trimmingCharacters(in: .whitespacesAndNewlines)) }) {
                // Build 420: a title with a line break that the older build put in quotes
                // (`title: "Trip` + `Rome: day 1"`). Everything up to the line that closes the
                // quote is the title, whatever those lines look like.
                let more = lines[at...end].map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
                at = end + 1
                fm.read(key, .string(oneLine(unquote(([rest] + more).joined(separator: " ")))), from: [])
                fm.sources[key] = nil
            } else {
                fm.read(key, .string(unquote(rest)), from: [line])
                // Not after a value in quotes: that one is whole.
                if key == "title", !rest.hasPrefix("\""), !rest.hasPrefix("'") { titleRest = rest }
            }
        }
        letGo()
        let body = lines[(closing + 1)...].joined(separator: "\n")
        return (fm, body)
    }

    /// Splits `a, "b, c", 'd'` into items, honouring quotes.
    static func splitInlineList(_ inner: String) -> [String] {
        var items: [String] = []
        var current = ""
        var quote: Character?
        for ch in inner {
            if let q = quote {
                if ch == q { quote = nil } else { current.append(ch) }
            } else if ch == "\"" || ch == "'" {
                quote = ch
            } else if ch == "," {
                items.append(current)
                current = ""
            } else {
                current.append(ch)
            }
        }
        items.append(current)
        return items.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// `"…"` whose last quote mark is the closing one (not `\"`).
    private static func closesItsQuote(_ s: String) -> Bool {
        guard s.count >= 2, s.hasSuffix("\"") else { return false }
        let slashes = s.dropLast().reversed().prefix(while: { $0 == "\\" }).count
        return slashes % 2 == 0
    }

    private static func startsAListOrQuote(_ trimmed: String) -> Bool {
        trimmed == "-" || ["- ", "* ", "+ ", ">"].contains(where: { trimmed.hasPrefix($0) })
    }

    private static func listItem(_ line: String) -> String? {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasPrefix("- ") else { return nil }
        return unquote(String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces))
    }

    private static func unquote(_ s: String) -> String {
        guard s.count >= 2 else { return s }
        if s.hasPrefix("\"") && s.hasSuffix("\"") {
            return String(s.dropFirst().dropLast())
                .replacingOccurrences(of: "\\\"", with: "\"")
                .replacingOccurrences(of: "\\\\", with: "\\")
        }
        if s.hasPrefix("'") && s.hasSuffix("'") {
            return String(s.dropFirst().dropLast()).replacingOccurrences(of: "''", with: "'")
        }
        return s
    }

    // MARK: Serialization

    /// Returns the `---` fenced block including the trailing newline, or an empty string.
    public func serialized() -> String {
        guard !isEmpty || isEmptyBlock else { return "" }
        var out = opening + "\n"
        for entry in order {
            switch entry {
            case .raw(let line):
                out += line + "\n"
            case .shadowed(_, let lines):
                lines.forEach { out += $0 + "\n" }
            case .key(let key):
                if let source = sources[key] {
                    source.lines.forEach { out += $0 + "\n" }
                    continue
                }
                switch storage[key] {
                case .string(let s):
                    out += "\(key): \(Self.quoteIfNeeded(s))\n"
                case .list(let items):
                    // An empty value is written as `key:` so templates invite plain text, not typing inside `[]`.
                    out += items.isEmpty ? "\(key):\n" : "\(key): [\(items.map(Self.quoteIfNeeded).joined(separator: ", "))]\n"
                case nil:
                    break
                }
            }
        }
        out += closing + "\n"
        return out
    }

    /// The block and the text below it, as one file. A file that ended with the closing `---`
    /// gets no line end it did not have.
    func joined(with body: String) -> String {
        let head = serialized()
        return body.isEmpty && endsAtTheFence && head.hasSuffix("\n") ? String(head.dropLast()) : head + body
    }

    private static func quoteIfNeeded(_ s: String) -> String {
        let needsQuotes = s.isEmpty
            || s.contains(": ")
            || s.contains(", ")
            || s.hasSuffix(":")
            || ["[", "]", "{", "}", "#", "\"", "'", "&", "*", "!", "|", ">", "%", "@", "`"].contains(where: { s.hasPrefix($0) })
        guard needsQuotes else { return s }
        return "\"" + s.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"") + "\""
    }
}
