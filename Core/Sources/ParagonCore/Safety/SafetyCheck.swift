import Foundation

/// **Is everything safe?** (build 326). One page in Settings that only looks and changes
/// nothing: which devices use these notes and on which build, when the copies were last made,
/// whether a conflict copy is lying about, and how the last sync went. Each line is either
/// fine or "needs a look"; the summary counts the second kind.
///
/// Why the builds matter: a device on an older PARAGON can rewrite a task line and drop what
/// only the newer build knows (build 316's new repeats were lost that way by a 315 device).
public enum SafetyCheck {
    /// A copy older than this many days needs a look. The app makes both copies once a day.
    public static let copyDays = 2

    /// What the app read of one note file, so Safety can say whether a copy is really different.
    public struct NoteLook: Equatable, Sendable {
        public var size: Int
        public var modified: Date?
        public var text: String?
        public init(size: Int, modified: Date?, text: String?) {
            self.size = size
            self.modified = modified
            self.text = text
        }
    }

    public enum Kind: String, Sendable, CaseIterable {
        case devices, insideCopy, outsideCopy, conflictCopies, sync

        public var title: String {
            switch self {
            case .devices: return "Devices"
            case .insideCopy: return "Copies in the notes folder"
            case .outsideCopy: return "Second copy, outside"
            case .conflictCopies: return "Conflict copies"
            case .sync: return "Reminders sync"
            }
        }
    }

    public struct Line: Equatable, Sendable, Identifiable {
        public var kind: Kind
        public var needsALook: Bool
        /// One sentence: "All 3 devices run PARAGON 326."
        public var words: String
        /// Smaller lines under it: one per device, or the conflict copies' names.
        public var details: [String]
        /// Build 376: what to do about it, one short step per line. Empty when the line is fine.
        public var fix: [String]
        public var id: String { kind.rawValue }

        public init(kind: Kind, needsALook: Bool, words: String, details: [String] = [], fix: [String] = []) {
            self.kind = kind
            self.needsALook = needsALook
            self.words = words
            self.details = details
            self.fix = needsALook ? fix : []
        }
    }

    /// What the page is told. Nothing in here is read from disk by the rule itself.
    public struct Facts: Sendable {
        /// Every device that has noted itself in the vault, this one included or not.
        public var devices: [VaultDevice]
        public var thisDeviceID: String
        public var thisDeviceName: String
        public var thisBuild: Int
        public var newestInsideCopy: Date?
        public var newestOutsideCopy: Date?
        /// Paths of every note in the vault, relative to its root.
        public var notePaths: [String]
        public var lastSync: Date?
        public var syncConflicts: Int
        public var now: Date
        /// Build 379: size, time and words of each suspected copy and of its original, read by
        /// the app. Keyed by path. Missing = not read; the line then says "compare them".
        public var looks: [String: NoteLook]

        public init(devices: [VaultDevice], thisDeviceID: String, thisDeviceName: String, thisBuild: Int,
                    newestInsideCopy: Date?, newestOutsideCopy: Date?, notePaths: [String],
                    lastSync: Date?, syncConflicts: Int, now: Date = Date(), looks: [String: NoteLook] = [:]) {
            self.looks = looks
            self.devices = devices
            self.thisDeviceID = thisDeviceID
            self.thisDeviceName = thisDeviceName
            self.thisBuild = thisBuild
            self.newestInsideCopy = newestInsideCopy
            self.newestOutsideCopy = newestOutsideCopy
            self.notePaths = notePaths
            self.lastSync = lastSync
            self.syncConflicts = syncConflicts
            self.now = now
        }
    }

    public static func lines(_ facts: Facts, calendar: Calendar = DayWords.here) -> [Line] {
        [devices(facts, calendar: calendar),
         copy(.insideCopy, made: facts.newestInsideCopy, now: facts.now, calendar: calendar),
         copy(.outsideCopy, made: facts.newestOutsideCopy, now: facts.now, calendar: calendar),
         conflictCopies(facts.notePaths, looks: facts.looks, calendar: calendar),
         sync(facts, calendar: calendar)]
    }

    public static func thingsToLookAt(_ lines: [Line]) -> Int { lines.filter(\.needsALook).count }

    /// "Everything is safe" / "1 thing to look at" / "3 things to look at".
    public static func summary(_ lines: [Line]) -> String {
        let count = thingsToLookAt(lines)
        switch count {
        case 0: return "Everything is safe"
        case 1: return "1 thing to look at"
        default: return "\(count) things to look at"
        }
    }

    // MARK: Devices

    /// The devices that count: this one, and every other seen in the last
    /// `VaultDevices.recentDays` days. Newest file wins when a device shows up twice.
    static func counted(_ facts: Facts) -> [VaultDevice] {
        let limit = facts.now.addingTimeInterval(-Double(VaultDevices.recentDays) * 86_400)
        var byID: [String: VaultDevice] = [:]
        for device in facts.devices where device.deviceID != facts.thisDeviceID && device.seenAt >= limit {
            if let known = byID[device.deviceID], known.seenAt >= device.seenAt { continue }
            byID[device.deviceID] = device
        }
        let this = VaultDevice(deviceID: facts.thisDeviceID, name: facts.thisDeviceName, build: facts.thisBuild,
                               kind: "", seenAt: facts.now)
        return [this] + byID.values.sorted { ($0.name, $0.deviceID) < ($1.name, $1.deviceID) }
    }

    static func devices(_ facts: Facts, calendar: Calendar) -> Line {
        let all = counted(facts)
        let newest = all.map(\.build).max() ?? facts.thisBuild
        let behind = all.filter { $0.build < newest }
        let details = all.map { device -> String in
            let seen = device.deviceID == facts.thisDeviceID ? "this device" : "seen \(DayWords.plain(device.seenAt, calendar: calendar))"
            return "\(device.name): PARAGON \(device.build), \(seen)"
        }
        if all.count == 1 {
            return Line(kind: .devices, needsALook: false,
                        words: "Only this device uses these notes (PARAGON \(facts.thisBuild)).", details: [])
        }
        if behind.isEmpty {
            return Line(kind: .devices, needsALook: false,
                        words: "All \(all.count) devices run PARAGON \(newest).", details: details)
        }
        let words: String
        if behind.count == 1, let old = behind.first {
            if old.deviceID == facts.thisDeviceID {
                let ahead = all.first { $0.build == newest }?.name ?? "another device"
                words = "This device runs PARAGON \(old.build), \(ahead) runs \(newest). Update this device in TestFlight."
            } else {
                words = "\(old.name) runs PARAGON \(old.build), the newest here is \(newest). Update \(old.name) in TestFlight."
            }
        } else {
            words = "\(behind.count) devices run an older PARAGON than \(newest). Update them in TestFlight."
        }
        return Line(kind: .devices, needsALook: true, words: words, details: details, fix: [
            "On the device that is behind, open TestFlight and tap Update next to PARAGON.",
            "Open PARAGON there once, so it notes its new build.",
            "Come back here: the line turns green when all devices run the same build."])
    }

    // MARK: Copies

    static func copy(_ kind: Kind, made: Date?, now: Date, calendar: Calendar) -> Line {
        guard let made else {
            return Line(kind: kind, needsALook: true, words: "No copy has been made yet.", fix: copyFix(kind))
        }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: made), to: calendar.startOfDay(for: now)).day ?? 0
        let when = DayWords.plainWithTime(made, calendar: calendar)
        if days > copyDays {
            return Line(kind: kind, needsALook: true, words: "The newest copy is \(days) days old (\(when)).", fix: copyFix(kind))
        }
        return Line(kind: kind, needsALook: false, words: "Newest copy: \(when).")
    }

    static func copyFix(_ kind: Kind) -> [String] {
        let where_ = kind == .insideCopy ? "inside the notes folder" : "outside the notes folder"
        return ["PARAGON makes this copy by itself once a day, while it is open.",
                "Open PARAGON on this device and leave it open for a minute, then come back here.",
                "Still red? Settings \u{203A} Notes folder: check the folder is chosen and not full (copy \(where_))."]
    }

    // MARK: Conflict copies

    /// The path of the note a suspected copy was made from, or nil when the path is not a copy.
    /// "Name (conflict 2026-11-16 0752).md" and "Name 2.md" both point at "Name.md".
    public static func originalPath(of path: String, among paths: Set<String>) -> String? {
        let ns = path as NSString
        let ext = ns.pathExtension
        let base = ns.deletingPathExtension
        let dotExt = ext.isEmpty ? "" : "." + ext
        if let range = base.range(of: #" \(conflict \d{4}-\d{2}-\d{2} \d{4}( \d+)?\)$"#, options: .regularExpression) {
            return String(base[base.startIndex..<range.lowerBound]) + dotExt
        }
        guard let space = base.lastIndex(of: " ") else { return nil }
        let tail = base[base.index(after: space)...]
        guard tail.count == 1, let number = Int(tail), number >= 2 else { return nil }
        let twin = String(base[base.startIndex..<space]) + dotExt
        // The twin must be spelled exactly the same. "Recording Number One" beside
        // "Recording number one 2" are two different notes whose names differ only in capitals:
        // the Mac cannot hold both under one name, so PARAGON numbered the second (build 379).
        return paths.contains(twin) ? twin : nil
    }

    /// Notes that are a second version of another note: the app's own
    /// "Name (conflict 2026-11-16 0752).md", and iCloud's doubled files, "Name 2.md" beside
    /// "Name.md". A note that only ends in a number ("Chapter 2", no "Chapter" beside it) is
    /// an ordinary note. Sorted by path.
    public static func strayCopies(among paths: [String]) -> [String] {
        let exact = Set(paths)
        return paths.filter { path in
            if Note(relativePath: path, kind: .resource).isConflictCopy { return true }
            return originalPath(of: path, among: exact) != nil
        }.sorted()
    }

    private static func squeezed(_ text: String?) -> String? {
        text?.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// One short sentence about one suspected copy: is it really different from its original?
    static func verdict(copy: String, paths: Set<String>, looks: [String: NoteLook]) -> (words: String, same: Bool?) {
        guard let original = originalPath(of: copy, among: paths), paths.contains(original) else {
            return ("The original is not there any more, so this one is the only version. Nothing to do.", nil)
        }
        guard let mine = looks[copy], let theirs = looks[original] else {
            return ("Not compared. Open it beside the original.", nil)
        }
        if let a = squeezed(mine.text), let b = squeezed(theirs.text) {
            if a == b { return ("Exactly the same words as the original. Safe to remove.", true) }
            var newer = ""
            if let m = mine.modified, let t = theirs.modified {
                newer = m > t ? " The copy is the newer one." : " The original is the newer one."
            }
            return ("Different words from the original (\(mine.size) against \(theirs.size) bytes).\(newer) Compare them before you remove anything.", false)
        }
        return ("Not compared. Open it beside the original.", nil)
    }

    static func conflictCopies(_ paths: [String], looks: [String: NoteLook] = [:], calendar: Calendar = DayWords.here) -> Line {
        let strays = strayCopies(among: paths)
        guard !strays.isEmpty else {
            return Line(kind: .conflictCopies, needsALook: false, words: "No conflict copies.")
        }
        let all = Set(paths)
        var details: [String] = []
        var allSame = true
        for path in strays {
            let name = ((path as NSString).lastPathComponent as NSString).deletingPathExtension
            let v = verdict(copy: path, paths: all, looks: looks)
            details.append(name + ": " + v.words)
            if v.same != true { allSame = false }
        }
        let words = strays.count == 1 ? "1 note may be a copy of another." : "\(strays.count) notes may be copies of others."
        let fix: [String]
        if allSame {
            fix = ["Each copy has exactly the same words as its original, so nothing is lost by removing it.",
                   "Press the button below to open the notes folder, find the copy by the name shown here and move it to the Bin.",
                   "Wait for iCloud to finish on all devices, then come back: the line turns green."]
        } else {
            fix = ["A copy appears when two devices changed the same note at the same time. Both versions are kept.",
                   "Press the button below to open the notes folder and find the note by the name shown here.",
                   "Open the note and its copy side by side. Copy anything you want to keep from the copy into the original.",
                   "Then move the copy (the one with \u{201C}conflict\u{201D} or a number 2 in its name) to the Bin.",
                   "Wait for iCloud to finish on all devices, then come back: the line turns green."]
        }
        return Line(kind: .conflictCopies, needsALook: true, words: words, details: details, fix: fix)
    }

    // MARK: Sync

    static func sync(_ facts: Facts, calendar: Calendar) -> Line {
        if facts.syncConflicts > 0 {
            let words = facts.syncConflicts == 1 ? "The last sync had 1 conflict." : "The last sync had \(facts.syncConflicts) conflicts."
            return Line(kind: .sync, needsALook: true, words: words, fix: [
                "A sync conflict means a reminder was changed in PARAGON and in Reminders at the same time.",
                "Open the task in both places and check which wording or date is right.",
                "Fix it in PARAGON, then pull down to sync again. The line turns green when a sync has no conflicts."])
        }
        guard let last = facts.lastSync else {
            return Line(kind: .sync, needsALook: false, words: "Not synced yet since PARAGON was opened.")
        }
        return Line(kind: .sync, needsALook: false, words: "Last sync: \(DayWords.plainWithTime(last, calendar: calendar)), no conflicts.")
    }
}
