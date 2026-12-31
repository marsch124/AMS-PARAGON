import Foundation

/// Build 420: **what an app can do for the others, written where they can read it.**
///
/// PARAGON, Seedboard and PomoTimer meet in PARAGON's app group. Each writes one small file
/// there, `abilities/<app>.json`, saying which build it is and which hand-overs it understands:
///
///     {"build": 420, "can": []}
///
/// An app looks at the other's file before it offers a button that needs the other side, so a
/// button never hands something to a build that would lose or misfile it. The names are agreed
/// between the apps (the plan "from idea to project", section 7) — change them there first.
///
/// The file is written whole, in one step, and only when what it says changed. A file that is
/// missing, half there or not understood reads as "can do nothing": the safe answer.
public struct Abilities: Codable, Equatable, Sendable {
    /// The app's build number.
    public var build: Int
    /// The hand-overs this build understands, by their agreed words.
    public var can: [String]

    public init(build: Int, can: [String]) {
        self.build = build
        self.can = can
    }

    public func can(_ word: String) -> Bool { can.contains(word) }

    /// The folder in the app group, and each app's file in it.
    public static let folderName = "abilities"
    public static let paragonFile = "paragon.json"
    public static let seedboardFile = "seedboard.json"
    public static let pomoTimerFile = "pomotimer.json"

    /// What this PARAGON understands. A word goes in here in the same commit as the code that
    /// keeps its promise. **Build 421:** `targetID` (a line goes straight into the project with
    /// that id), `key` (the same key is never added twice), `pickProject` (the project chooser:
    /// `amspara://capture?…&pick=project`).
    /// **Build 425:** `doneByKey` (a tick on a project's map finds its task by `targetID` and `key`,
    /// `SeedboardTick425.swift`).
    /// **Build 429:** `worked` (the time of a kept Pomodoro is read, `Pomodoro429.swift`).
    /// Still to come: `filemateGroup`.
    ///
    /// **For a reader:** this file is never taken back when PARAGON is removed from a device,
    /// so the file alone does not prove PARAGON is there. An app in the group asks the system
    /// as well whether a link name of PARAGON's opens (`amspara-pick`) before it offers a
    /// button; an app outside the group can only ask that.
    public static let paragon: [String] = ["targetID", "key", "pickProject", "doneByKey", "worked"]

    private enum Keys: String, CodingKey { case build, can }

    /// Lenient: another app's file may come from a newer or an older build. Unknown fields are
    /// passed over, a missing `can` is "nothing", a build written as text is still a number.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Keys.self)
        if let number = try? c.decode(Int.self, forKey: .build) {
            build = number
        } else if let text = try? c.decode(String.self, forKey: .build), let number = Int(text) {
            build = number
        } else {
            build = 0
        }
        can = (try? c.decode([String].self, forKey: .can)) ?? []
    }

    /// Writes `abilities/<name>` in the group folder. False when it already said this (nothing
    /// was written); throws when it could not be written.
    @discardableResult
    public func write(named name: String, inGroup group: URL) throws -> Bool {
        let folder = group.appendingPathComponent(Self.folderName, isDirectory: true)
        let file = folder.appendingPathComponent(name)
        if Self.read(named: name, inGroup: group) == self { return false }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(self)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try data.write(to: file, options: .atomic)
        return true
    }

    /// What an app's file says; nil when there is none or it cannot be read.
    public static func read(named name: String, inGroup group: URL) -> Abilities? {
        let file = group.appendingPathComponent(folderName, isDirectory: true).appendingPathComponent(name)
        guard let data = try? Data(contentsOf: file) else { return nil }
        return try? JSONDecoder().decode(Abilities.self, from: data)
    }
}

/// Build 420: the words of Settings › Quick capture › **Hand-overs not read**.
public enum UnreadHandOvers {
    public static func value(_ count: Int) -> String {
        count <= 0 ? "None" : "\(count) kept"
    }

    /// `damaged`: how many of the kept lines are not whole (cut off half-way). No update will
    /// read those, and the line must not promise it.
    public static func hint(_ count: Int, damaged: Int = 0) -> String {
        guard count > 0 else {
            return "What another app hands to PARAGON and PARAGON cannot read is kept and counted here."
        }
        let again = "PARAGON tries again each time it opens; an update may be able to read"
        if damaged <= 0 { return "Kept, not lost. \(again) \(count == 1 ? "it" : "them")." }
        if damaged >= count {
            return "Kept, not lost. \(count == 1 ? "It is" : "They are") damaged (cut off half-way) and cannot be read."
        }
        return "Kept, not lost. \(damaged) \(damaged == 1 ? "is" : "are") damaged (cut off half-way) and cannot be read. \(again) the rest."
    }
}
