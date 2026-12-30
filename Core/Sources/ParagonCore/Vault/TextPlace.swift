import Foundation

/// Build 425: a place in a text that changed while he was in it (a tick, the other device, the
/// words of a picture). All places are UTF-16 offsets, as the text views count.
public enum TextPlace {
    /// Where `place` in `old` is in `new`, also when the text changed in several places (two
    /// devices put together; a repeating task ticked). Before the first change and after the
    /// last one it is plain counting. Between them the cursor's own line is found again and the
    /// column kept; when that line itself changed, the words before the cursor are followed.
    public static func moved(_ place: Int, from old: String, to new: String) -> Int {
        let a = Array(old.utf16), b = Array(new.utf16)
        let at = Swift.min(Swift.max(place, 0), a.count)
        let shorter = Swift.min(a.count, b.count)
        var head = 0
        while head < shorter, a[head] == b[head] { head += 1 }
        if at <= head { return whole(at, in: new) }
        var tail = 0
        while tail < shorter - head, a[a.count - 1 - tail] == b[b.count - 1 - tail] { tail += 1 }
        if a.count - at <= tail { return whole(b.count - (a.count - at), in: new) }

        let was = lines(a), now = lines(b)
        let row = (was.lastIndex { $0.lowerBound <= at }) ?? 0
        let column = at - was[row].lowerBound
        let words = Array(a[was[row]])
        let olds = was.map { Array(a[$0]) }, news = now.map { Array(b[$0]) }
        guard let kept = kept(from: olds, to: news) else {
            // Too much changed to compare: the nearest line with the same words, else the number.
            let same = now.indices.filter { news[$0] == words }.min { abs($0 - row) < abs($1 - row) }
            return whole(same.map { now[$0].lowerBound + column } ?? Swift.min(at, b.count), in: new)
        }
        if let same = kept[row] { return whole(now[same].lowerBound + column, in: new) }
        // The line itself changed. The lines that took its place stand between its neighbours.
        let above = kept[..<row].last { $0 != nil } ?? nil
        let first = above.map { $0 + 1 } ?? 0
        let end = (kept[(row + 1)...].first { $0 != nil } ?? nil) ?? now.count
        guard first < end else {
            return whole(first < now.count ? now[first].lowerBound : b.count, in: new)
        }
        let firstOld = (kept[..<row].lastIndex { $0 != nil }).map { $0 + 1 } ?? 0
        let line = Swift.min(first + row - firstOld, end - 1)
        let within = Self.kept(from: words, to: news[line])
            .map { map in (map[..<column].last { $0 != nil } ?? nil).map { $0 + 1 } ?? 0 }
            ?? Swift.min(column, news[line].count)
        return whole(now[line].lowerBound + within, in: new)
    }

    /// The lines of a text, without their line breaks.
    private static func lines(_ text: [UInt16]) -> [Range<Int>] {
        var result: [Range<Int>] = []
        var start = 0
        for (index, unit) in text.enumerated() where unit == 10 {
            result.append(start..<index)
            start = index + 1
        }
        result.append(start..<text.count)
        return result
    }

    /// For each old element, where it is in the new list, or nil when it is gone. Nil altogether
    /// when the lists are too long to compare while he waits.
    private static func kept<Element: Hashable>(from old: [Element], to new: [Element]) -> [Int?]? {
        var head = 0
        while head < Swift.min(old.count, new.count), old[head] == new[head] { head += 1 }
        var tail = 0
        while tail < Swift.min(old.count, new.count) - head,
              old[old.count - 1 - tail] == new[new.count - 1 - tail] { tail += 1 }
        let a = Array(old[head..<(old.count - tail)]), b = Array(new[head..<(new.count - tail)])
        guard a.count + b.count <= 1500 else { return nil }
        var gone = Set<Int>(), come = Set<Int>()
        for change in b.difference(from: a) {
            switch change {
            case .remove(let offset, _, _): gone.insert(offset)
            case .insert(let offset, _, _): come.insert(offset)
            }
        }
        var result: [Int?] = Array(0..<head)
        var at = 0
        for index in a.indices {
            guard !gone.contains(index) else { result.append(nil); continue }
            while come.contains(at) { at += 1 }
            result.append(head + at)
            at += 1
        }
        for index in 0..<tail { result.append(new.count - tail + index) }
        return result
    }

    /// Never between the two halves of one character.
    private static func whole(_ place: Int, in text: String) -> Int {
        let ns = text as NSString
        guard place > 0, place < ns.length else { return Swift.min(Swift.max(place, 0), ns.length) }
        let range = ns.rangeOfComposedCharacterSequence(at: place)
        return range.location == place ? place : NSMaxRange(range)
    }
}

public extension Pictures {
    /// Where the link of `picture` that stood at `offset` in `old` starts in `new`: the words of
    /// a picture take a moment to read, and he may type meanwhile. Nil when it is gone.
    static func linkPlace(of picture: String, at offset: Int, from old: String, to new: String,
                          notePath: String, places: LinkPlaces? = nil) -> Int? {
        let near = TextPlace.moved(offset, from: old, to: new)
        return matches(in: new, notePath: notePath, places: places)
            .filter { $0.path == picture }
            .map(\.range.location)
            .min { abs($0 - near) < abs($1 - near) }
    }
}
