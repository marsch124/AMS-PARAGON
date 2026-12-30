import Foundation

/// Build 425 (reliability check, VAULT-2, 5, 8): **a copy is checked against its own list.**
///
/// Every copy ends with `signature.txt`: one line per file, `path@date@size`, written last.
/// A copy made on another device reaches this one file by file, and files iCloud has not even
/// listed yet are simply not there. Until now such a half copy was listed as whole and a
/// restore from it said that everything was put back. The list says what belongs in the copy:
/// what it names and the copy does not hold is missing.
enum CopyCheck {
    static let listName = "signature.txt"
    static let awayMark = "@away"
    /// A file that was in the notes folder and could not be copied (VAULT-5).
    static let skippedMark = "@skipped"

    /// The files a list says are in the copy. A line that ends in `@away` or `@skipped` names
    /// a file that was left out when the copy was made.
    static func pathsNamed(in list: String) -> [String] {
        list.split(separator: "\n", omittingEmptySubsequences: true).compactMap { line -> String? in
            guard !line.hasSuffix(awayMark), !line.hasSuffix(skippedMark) else { return nil }
            // The path may hold an "@" itself: the date and the size are the last two parts.
            guard let size = line.lastIndex(of: "@"), let date = line[..<size].lastIndex(of: "@") else { return nil }
            let path = String(line[..<date])
            return path.isEmpty ? nil : path
        }
    }

    /// The files a list says were left out when the copy was made (`@away`, `@skipped`).
    static func pathsLeftOut(in list: String) -> [String] {
        list.split(separator: "\n", omittingEmptySubsequences: true).compactMap { line -> String? in
            var rest = Substring(line)
            if rest.hasSuffix(skippedMark) { rest = rest.dropLast(skippedMark.count) }
            else if rest.hasSuffix(awayMark) { rest = rest.dropLast(awayMark.count) }
            else { return nil }
            guard let size = rest.lastIndex(of: "@"), let date = rest[..<size].lastIndex(of: "@") else { return nil }
            let path = String(rest[..<date])
            return path.isEmpty ? nil : path
        }
    }

    /// The vault's list with the files that could not be copied marked.
    static func marking(skipped: [String], in list: String) -> String {
        guard !skipped.isEmpty else { return list }
        let left = Set(skipped)
        return list.split(separator: "\n", omittingEmptySubsequences: false).map { line -> String in
            guard !line.hasSuffix(awayMark), let size = line.lastIndex(of: "@"),
                  let date = line[..<size].lastIndex(of: "@"), left.contains(String(line[..<date])) else { return String(line) }
            return line + skippedMark
        }.joined(separator: "\n")
    }

    /// A copy with files left out is tried again, but not at every look: a file that can never
    /// be read would otherwise make a new copy each time.
    static let triesAgainAfter: TimeInterval = 6 * 3600

    /// Whether the last copy says the notes are as they are now, so no new copy is needed.
    /// **Only for the copies PARAGON makes by itself** (`reason` daily or sync). A copy he asks
    /// for, and the one before a restore or a rename, is always made when the last one left
    /// something out: a restore must never write over a note that is in no copy.
    static func saysUnchanged(last: String, now current: String, lastMade: Date, at now: Date, reason: String) -> Bool {
        if last == current { return true }
        guard reason == "daily" || reason == "sync" else { return false }
        guard last.contains(skippedMark) else { return false }
        let plain = last.split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.hasSuffix(skippedMark) ? String($0.dropLast(skippedMark.count)) : String($0) }
            .joined(separator: "\n")
        let age = now.timeIntervalSince(lastMade)
        return plain == current && age >= 0 && age < triesAgainAfter
    }

    /// The list of a copy, when it is on this device. Never waits for iCloud.
    static func list(of copy: URL) -> String? {
        let url = copy.appendingPathComponent(listName)
        guard FileManager.default.fileExists(atPath: url.path), !Vault.contentsNotHere(url) else {
            if CloudFiles.exists(url) { CloudFiles.startDownload(url) }
            return nil
        }
        return try? String(contentsOf: url, encoding: .utf8)
    }

    /// The files the list names that are not in the copy, not even as a file still coming.
    /// A copy whose list is not here: the list itself.
    /// With them the files the list says were left out when the copy was made: a restore puts
    /// none of these back, and says so.
    static func namedAndNotThere(in copy: URL) -> [String] {
        guard let list = list(of: copy) else { return [listName] }
        return pathsNamed(in: list).filter { !CloudFiles.exists(copy.appendingPathComponent($0)) }
            + pathsLeftOut(in: list).filter { !CloudFiles.exists(copy.appendingPathComponent($0)) }
    }

    struct Facts: Equatable {
        /// The markdown files the copy holds, of those its list names.
        var notes: Int
        /// Notes the list names that are not there.
        var notesNotThere: Int
        /// Notes the list says were left out when the copy was made.
        var notesLeftOut = 0
    }

    private static let lock = NSLock()
    /// Copies found whole, by folder and the date of their list. A copy's files are never
    /// taken out one by one, so a whole copy stays whole and is not walked again (VAULT-8).
    nonisolated(unsafe) private static var whole: [String: (listed: Date?, facts: Facts)] = [:]

    /// What the copy holds, going by its list. Nil when the list is not on this device (the
    /// copy is still arriving): whether notes are missing is then not known.
    static func facts(of copy: URL) -> Facts? {
        let listURL = copy.appendingPathComponent(listName)
        let listed = (try? listURL.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
        let key = copy.standardizedFileURL.path
        if let known = lock.withLock({ whole[key] }), known.listed == listed { return known.facts }
        guard let list = list(of: copy) else { return nil }
        var notes = 0, notThere = 0
        for path in pathsNamed(in: list) where path.lowercased().hasSuffix(".md") {
            if CloudFiles.exists(copy.appendingPathComponent(path)) {
                notes += 1
            } else if !path.hasPrefix(Vault.stateFolderName + "/") {
                notThere += 1
            }
        }
        let leftOut = pathsLeftOut(in: list).filter {
            $0.lowercased().hasSuffix(".md") && !$0.hasPrefix(Vault.stateFolderName + "/")
                && !CloudFiles.exists(copy.appendingPathComponent($0))
        }.count
        let facts = Facts(notes: notes, notesNotThere: notThere, notesLeftOut: leftOut)
        if notThere == 0 { lock.withLock { whole[key] = (listed, facts) } }
        return facts
    }
}
