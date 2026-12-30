import Foundation

/// Build 425: a place in a text that changed while he was in it (a tick, the other device, the
/// words of a picture). All places are UTF-16 offsets, as the text views count.
public enum TextPlace {
    /// Where `place` in `old` is in `new`. Words before it that grew or shrank move it along;
    /// a change after it leaves it alone. Inside the changed part it goes to that part's end.
    public static func moved(_ place: Int, from old: String, to new: String) -> Int {
        let a = Array(old.utf16), b = Array(new.utf16)
        let at = Swift.min(Swift.max(place, 0), a.count)
        let shorter = Swift.min(a.count, b.count)
        var head = 0
        while head < shorter, a[head] == b[head] { head += 1 }
        if at <= head { return whole(at, in: new) }
        var tail = 0
        while tail < shorter - head, a[a.count - 1 - tail] == b[b.count - 1 - tail] { tail += 1 }
        let fromEnd = Swift.min(a.count - at, tail)
        return whole(b.count - fromEnd, in: new)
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
