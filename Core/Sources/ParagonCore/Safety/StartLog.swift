import Foundation

/// A step of opening PARAGON (audit finding 35). A fixed list, so that no title and no words
/// of a note can ever get into the log.
public enum StartPhase: String, CaseIterable, Sendable {
    case folderFound, folderOpened, notesRead, prepared, firstScreen, settled
    case wentAway, memoryLow, closed

    public var words: String {
        switch self {
        case .folderFound: return "Notes folder found"
        case .folderOpened: return "Notes folder opened"
        case .notesRead: return "All notes read"
        case .prepared: return "PARAGON is ready to draw"
        case .firstScreen: return "First screen shown"
        case .settled: return "Still running after 10 seconds"
        case .wentAway: return "Went to the background"
        case .memoryLow: return "The system said memory is low"
        case .closed: return "Closed"
        }
    }
}

/// **The last five starts, step by step, in a small file on this device** (audit finding 35).
///
/// The app's own log lives in memory and is gone with the app, so a start that was stopped
/// half-way left nothing behind. This one is written at each step: a line of some thirty
/// characters added to a file outside the notes folder and outside iCloud. When a line cannot
/// be written, nothing else happens. Holds times, the build and a number of notes — no names.
public final class StartLog: @unchecked Sendable {
    public struct Step: Equatable, Sendable {
        public var phase: StartPhase
        /// Seconds since this start began.
        public var seconds: Double
        public var count: Int?
    }

    public struct Start: Equatable, Sendable {
        public var date: Date
        public var build: Int
        public var steps: [Step] = []
        public var showedAScreen: Bool { steps.contains { $0.phase == .firstScreen } }
    }

    public static let keptStarts = 5
    /// More steps than this in one start are not written: going to the background and back all
    /// day must not make the file grow.
    static let keptSteps = 40

    public let fileURL: URL
    private let lock = NSLock()
    private var began: Date?
    private var written = 0

    public init(fileURL: URL) { self.fileURL = fileURL }

    /// Starts a new entry and lets go of all but the last ones.
    public func begin(build: Int, at now: Date = Date()) {
        lock.lock(); defer { lock.unlock() }
        began = now
        written = 0
        let fm = FileManager.default
        try? fm.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let old = (try? String(contentsOf: fileURL, encoding: .utf8)) ?? ""
        let kept = Self.starts(in: old).suffix(Self.keptStarts - 1)
        let text = (kept + [Start(date: now, build: build)]).map(Self.line(for:)).joined()
        try? Data(text.utf8).write(to: fileURL, options: .atomic)
    }

    public func note(_ phase: StartPhase, count: Int? = nil, at now: Date = Date()) {
        lock.lock(); defer { lock.unlock() }
        guard let began, written < Self.keptSteps else { return }
        written += 1
        let step = Step(phase: phase, seconds: now.timeIntervalSince(began), count: count)
        guard let handle = try? FileHandle(forWritingTo: fileURL) else { return }
        defer { try? handle.close() }
        _ = try? handle.seekToEnd()
        try? handle.write(contentsOf: Data(Self.line(for: step).utf8))
    }

    /// The starts on file, oldest first.
    public func starts() -> [Start] {
        lock.lock(); defer { lock.unlock() }
        return Self.starts(in: (try? String(contentsOf: fileURL, encoding: .utf8)) ?? "")
    }

    // MARK: The file

    private static func line(for start: Start) -> String {
        "start \(Int(start.date.timeIntervalSince1970)) \(start.build)\n" + start.steps.map(line(for:)).joined()
    }

    private static func line(for step: Step) -> String {
        "\(Int((step.seconds * 1000).rounded())) \(step.phase.rawValue)" + (step.count.map { " \($0)" } ?? "") + "\n"
    }

    /// A line cut off half-way (the app was stopped in that very moment) is left out.
    static func starts(in text: String) -> [Start] {
        var found: [Start] = []
        for line in text.split(separator: "\n") {
            let parts = line.split(separator: " ").map(String.init)
            if parts.count == 3, parts[0] == "start", let stamp = Double(parts[1]), let build = Int(parts[2]) {
                found.append(Start(date: Date(timeIntervalSince1970: stamp), build: build))
            } else if parts.count >= 2, let ms = Int(parts[0]), let phase = StartPhase(rawValue: parts[1]), !found.isEmpty {
                found[found.count - 1].steps.append(Step(phase: phase, seconds: Double(ms) / 1000,
                                                         count: parts.count > 2 ? Int(parts[2]) : nil))
            }
        }
        return found
    }

    /// What Settings shows and what is copied, newest first.
    public static func words(for starts: [Start]) -> [String] {
        starts.reversed().flatMap { start -> [String] in
            var lines = ["\(DayWords.plainWithTime(start.date)), build \(start.build)"]
            lines += start.steps.map { step in
                String(format: "%.1f s  ", step.seconds) + step.phase.words + (step.count.map { ": \($0)" } ?? "")
            }
            if !start.showedAScreen {
                lines.append("No screen was shown: stopped early, or started in the background.")
            }
            return lines
        }
    }
}
