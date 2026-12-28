import Foundation

/// Build 421, Settings › Quick capture › Hand-overs not read › **Show**: one line of
/// `capture-unread.jsonl`, told in plain words as far as it can be read.
public struct UnreadLine: Identifiable, Equatable, Sendable {
    /// The line's own bytes, and which copy it is should the same bytes stand there twice.
    /// Not its place in the file: that moves when a line above it is removed.
    public struct ID: Hashable, Sendable {
        var raw: Data
        var copy: Int
    }
    public var id: ID
    /// The app that wrote it, when the line tells.
    public var app: String?
    /// What was handed over; empty when no words can be made out.
    public var words: String
    /// When it was handed over, when the line tells.
    public var day: Date?
    /// Not a whole JSON object (cut off half-way): no update will read it either.
    public var isDamaged: Bool

    init(raw: Data, copy: Int) {
        id = ID(raw: raw, copy: copy)
        let object = (try? JSONSerialization.jsonObject(with: raw)) as? [String: Any]
        isDamaged = object == nil
        let text = String(decoding: raw, as: UTF8.self)
        func field(_ name: String) -> String? {
            let value = object.map { $0[name] as? String } ?? Self.salvaged(name, from: text)
            // Shown only: one line, and no more letters than a row can show (a kept line can
            // hold a megabyte of text; review of the fix round).
            let clean = (value.map { String($0.prefix(600)) } ?? "")
                .components(separatedBy: .newlines).joined(separator: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return clean.isEmpty ? nil : String(clean.prefix(300))
        }
        words = ["text", "words", "title", "name", "url"].lazy.compactMap(field).first ?? ""
        day = ["createdAt", "when"].lazy.compactMap(field).compactMap(Self.date).first
        let kind = field("kind")?.lowercased() ?? ""
        if kind.hasPrefix("seedboard") {
            app = "Seedboard"
        } else if kind.hasPrefix("filemate") {
            app = "File Mate"
        } else {
            app = (field("app") ?? field("source")).map { String($0.prefix(40)) }
        }
    }

    /// `28 Dec 2026`.
    public func dayWords(timeZone: TimeZone = .current) -> String? {
        guard let day else { return nil }
        let f = Self.dayFormatter
        f.timeZone = timeZone
        return f.string(from: day)
    }

    /// One of each for all lines (5,000 kept lines took a second with one per line). Only
    /// used on the main thread, by the page.
    nonisolated(unsafe) private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_GB")
        f.dateFormat = "d MMM yyyy"
        return f
    }()
    nonisolated(unsafe) private static let plainDate = ISO8601DateFormatter()
    nonisolated(unsafe) private static let fractionDate: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions.insert(.withFractionalSeconds)
        return f
    }()

    private static func date(_ text: String) -> Date? {
        plainDate.date(from: text) ?? fractionDate.date(from: text)
    }

    /// A field's words out of a line that is not whole: up to the closing quote, or to where
    /// the line stops.
    private static func salvaged(_ name: String, from text: String) -> String? {
        let ns = text as NSString
        guard let pattern = try? NSRegularExpression(pattern: "\"\(name)\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)"),
              let m = pattern.firstMatch(in: text, range: NSRange(location: 0, length: ns.length)) else { return nil }
        // Cut inside a letter: neither half an escape (`\u00`) nor half a character is shown.
        var found = ns.substring(with: m.range(at: 1))
            .replacingOccurrences(of: #"\\u[0-9A-Fa-f]{0,3}$"#, with: "", options: .regularExpression)
        while found.last == "\u{FFFD}" { found.removeLast() }
        let whole = try? JSONSerialization.jsonObject(with: Data("[\"\(found)\"]".utf8)) as? [String]
        return whole?.first ?? found
    }
}

/// The words of the question before a kept line is removed.
public enum UnreadRemoval {
    /// `files`: the names of the waiting files that go with it. A share may hold PDFs as well.
    public static func message(files: [String]) -> String {
        guard !files.isEmpty else { return "It cannot be brought back." }
        let word = files.allSatisfy { Pictures.isPicture($0) } ? "picture" : "file"
        let what = files.count == 1 ? "its \(word) is" : "its \(files.count) \(word)s are"
        return "It cannot be brought back, and \(what) removed too."
    }
}

public extension CaptureOutbox {
    /// The kept lines in the order they stand: the same lines `unread` counts.
    func unreadLines() -> [UnreadLine] {
        guard let data = try? Data(contentsOf: unreadURL) else { return [] }
        var copies: [Data: Int] = [:]
        return Self.lines(in: data).unread.map { raw in
            defer { copies[raw, default: 0] += 1 }
            return UnreadLine(raw: raw, copy: copies[raw, default: 0])
        }
    }

    /// The names of the files that wait for this line and for no other: what `removeUnread`
    /// takes away with it.
    func waitingFiles(of line: UnreadLine) -> [String] {
        guard let data = try? Data(contentsOf: unreadURL), let rest = Self.without(line.id.raw, in: data) else { return [] }
        return ownFolders(of: line, rest: rest).flatMap { folder -> [String] in
            let all = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: [.isRegularFileKey])
            return (all?.compactMap { $0 as? URL } ?? [])
                .filter { (try? $0.resourceValues(forKeys: [.isRegularFileKey]))?.isRegularFile == true }
                .map(\.lastPathComponent)
        }
    }

    /// Removes one kept line, and the files that wait only for it. The file is read again here,
    /// so a line that was added since the page was drawn stays; every other line keeps its
    /// bytes and its place. A line that is no longer there: nothing happens. Throws when the
    /// file cannot be read or written; the line and its files are then still there.
    func removeUnread(_ line: UnreadLine) throws {
        let fm = FileManager.default
        guard fm.fileExists(atPath: unreadURL.path) else { return }
        guard let rest = Self.without(line.id.raw, in: try Data(contentsOf: unreadURL)) else { return }
        let left = Self.lines(in: rest)
        if left.read.isEmpty, left.unread.isEmpty {
            try fm.removeItem(at: unreadURL)
        } else {
            try rest.write(to: unreadURL, options: .atomic)
        }
        // The line first, its files after: stopped in between, `SharedFiles.sweep` clears them.
        for folder in ownFolders(of: line, rest: rest) { try? fm.removeItem(at: folder) }
    }

    /// The file's bytes without the first line that is `raw`; nil when no line is.
    private static func without(_ raw: Data, in data: Data) -> Data? {
        for piece in data.split(separator: 0x0A) where lines(in: piece).unread.first == raw {
            var rest = data
            rest.removeSubrange(piece.startIndex..<min(piece.endIndex + 1, data.endIndex))
            return rest
        }
        return nil
    }

    /// The waiting folders of the ids this line names (read from its bytes, so a line cut off
    /// half-way counts too), without those another waiting line names. `rest`: the unread file
    /// without this line.
    private func ownFolders(of line: UnreadLine, rest: Data) -> [URL] {
        let mine = Self.ids(in: line.id.raw)
        guard !mine.isEmpty else { return [] }
        let fm = FileManager.default
        let home = fileURL.deletingLastPathComponent()
        var others = Self.ids(in: rest)
        for name in (try? fm.contentsOfDirectory(atPath: home.path)) ?? []
        where Self.isTakenFile(name) || name == fileURL.lastPathComponent {
            // A waiting file that cannot be read now may name them: they stay.
            guard let data = try? Data(contentsOf: home.appendingPathComponent(name)) else { return [] }
            others.formUnion(Self.ids(in: data))
        }
        return mine.subtracting(others)
            .map { filesURL.appendingPathComponent($0.uuidString, isDirectory: true) }
            .filter { fm.fileExists(atPath: $0.path) }
    }

    private static func ids(in data: Data) -> Set<UUID> {
        let text = String(decoding: data, as: UTF8.self)
        let pattern = "[0-9A-Fa-f]{8}(-[0-9A-Fa-f]{4}){3}-[0-9A-Fa-f]{12}"
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let ns = text as NSString
        return Set(regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
            .compactMap { UUID(uuidString: ns.substring(with: $0.range)) })
    }
}
