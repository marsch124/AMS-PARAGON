import Foundation

/// **"New in this version" on the start screen** (build 393). After an update the start screen
/// carries one line that opens What's new. It shows until it is pressed, or until the app has
/// been started three times with the new build. A first install never shows it: nothing was
/// stored, so there is no "new" to tell.
public enum NewVersionRule {
    /// How many starts of one build the line shows for.
    public static let startsShown = 3

    /// What is kept on the device between starts.
    public struct Stored: Equatable, Sendable {
        /// The build that last started here.
        public var build: Int
        /// How many starts of that build there have been.
        public var starts: Int
        /// The line was pressed.
        public var pressed: Bool

        public init(build: Int, starts: Int, pressed: Bool) {
            self.build = build
            self.starts = starts
            self.pressed = pressed
        }
    }

    /// One start. Gives what to keep and whether the line shows.
    /// `knownDevice`: PARAGON has run on this device before (it has a notes folder kept), so
    /// nothing stored means "updated from a build older than 393", not a first install.
    public static func start(stored: Stored?, running: Int, knownDevice: Bool = false) -> (stored: Stored, shows: Bool) {
        guard let stored else {
            if knownDevice { return (Stored(build: running, starts: 1, pressed: false), true) }
            // First install: remember the build, show nothing.
            return (Stored(build: running, starts: 0, pressed: true), false)
        }
        if running > stored.build {
            return (Stored(build: running, starts: 1, pressed: false), true)
        }
        if running < stored.build {
            return (Stored(build: running, starts: 0, pressed: true), false)
        }
        if stored.pressed { return (stored, false) }
        var next = stored
        next.starts += 1
        return (next, next.starts <= startsShown)
    }

    /// The line was pressed: it is gone from then on.
    public static func pressed(_ stored: Stored) -> Stored {
        var next = stored
        next.pressed = true
        return next
    }

    /// The words on the start screen.
    public static func line(build: Int) -> String { "New in build \(build) \u{2014} tap to read" }
}
