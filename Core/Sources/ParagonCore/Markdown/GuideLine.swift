import Foundation

/// Build 406: How it works as a picture guide. Each part of `Docs/Guide.md` is one picture of
/// the real screen and a few one-sentence lines. A line written "1. …" goes with the circle
/// "1" drawn on the picture; a line written "- …" is a plain line.
public enum GuideLine {
    /// The number in front of a numbered line ("3. Press Start." → 3), or nil.
    public static func number(of line: String) -> Int? {
        guard let dot = line.firstIndex(of: "."), dot != line.startIndex,
              line.distance(from: line.startIndex, to: dot) <= 2 else { return nil }
        let digits = line[line.startIndex..<dot]
        guard digits.allSatisfy(\.isNumber), let n = Int(digits), n > 0 else { return nil }
        let rest = line[line.index(after: dot)...]
        guard rest.hasPrefix(" "), rest.count > 1 else { return nil }
        return n
    }

    /// The words of a numbered line without its number ("3. Press Start." → "Press Start.").
    public static func words(of line: String) -> String {
        guard let n = number(of: line) else { return line }
        return String(line.dropFirst("\(n). ".count))
    }
}

/// Build 406: where the numbered circles sit on each guide picture, read from
/// `Docs/Pictures/guide-marks.json`. Places are parts of the picture (0…1 from the top left),
/// so they fit at any size the picture is drawn.
public struct GuideMark: Codable, Equatable, Sendable {
    public let n: Int
    public let x: Double
    public let y: Double

    public init(n: Int, x: Double, y: Double) {
        self.n = n
        self.x = x
        self.y = y
    }
}

public enum GuideMarks {
    /// Picture name → its circles. A file that cannot be read gives no circles, never a crash.
    public static func parse(_ data: Data) -> [String: [GuideMark]] {
        (try? JSONDecoder().decode([String: [GuideMark]].self, from: data)) ?? [:]
    }

    /// The circles that are really on the picture: inside it, and each number once.
    public static func usable(_ marks: [GuideMark]) -> [GuideMark] {
        var seen = Set<Int>()
        return marks.filter { mark in
            guard (0...1).contains(mark.x), (0...1).contains(mark.y), !seen.contains(mark.n) else { return false }
            seen.insert(mark.n)
            return true
        }
    }
}

/// Build 406: a picture drawn once per name and size, then handed out again. The iPhone's tab
/// bar asked for its marks on every redraw and each ask drew a new picture (`Marks.uiImage`);
/// the same fault made menu labels loop in Subscriptions 1.42.5 and FermentLog 7.7.1.
public final class DrawnOnce<Value>: @unchecked Sendable {
    private var store: [String: Value] = [:]
    private let lock = NSLock()
    /// How many times something was really drawn (for the rule test).
    public private(set) var drawings = 0

    public init() {}

    public func value(for key: String, draw: () -> Value) -> Value {
        lock.lock()
        defer { lock.unlock() }
        if let kept = store[key] { return kept }
        let made = draw()
        drawings += 1
        store[key] = made
        return made
    }
}
