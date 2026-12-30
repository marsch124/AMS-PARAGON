import Foundation

/// Build 415 (audit of 25 Dec 2026, findings 1, 9 and 10): **a recording that waits.**
///
/// From the moment **Stop** is pressed until its note is saved, a recording has one of these on
/// the device: the name of its sound file and the words heard so far. So nothing said depends on
/// PARAGON staying open through the write-up — when iOS closes the app in that half minute, the
/// next opening finds this and files the note.
///
/// The same list holds the recordings whose words could not be written at Stop. Settings › Voice
/// shows them as **Recordings waiting**, each with Try again, Share and Remove.
///
/// The app keeps the list (`VoiceRecorder.keptSounds`); what happens to an entry is decided here
/// (`VoiceWaiting`), so it can be tested without a microphone.
public struct KeptRecording: Codable, Equatable, Sendable {
    public enum State: String, Codable, Sendable {
        /// Read by itself the next time PARAGON opens. An entry without a state waits too.
        case waiting
        /// The sound was read through and holds no words. It goes by itself after
        /// `VoiceWaiting.silentDays` days.
        case nothingHeard
        /// The sound file cannot be opened. It stays until he removes it: what cannot be read is
        /// never deleted by the app.
        case unreadable
        /// The words heard while recording are in a note, but the sound could not be read and
        /// may hold more. It stays until Try again works or he removes it.
        case wordsFiled
        /// Tried `VoiceWaiting.mostTries` times without words. Not tried by itself again.
        case stuck
    }

    /// The sound's file name in the app's own folder; empty when only the words were kept.
    public var file: String
    public var recordedAt: Date
    public var duration: TimeInterval
    public var locale: String
    /// The day whose daily note takes it ("2026-12-25"); nil = the Inbox.
    public var day: String?

    // Everything below is new in build 415. Entries saved by older builds do not have it.

    /// The words heard while it was recorded.
    public var words: String?
    /// The words are all of it: the speech-to-text ran to the end. Nil or false = they may be
    /// cut short, and the sound is read again.
    public var wordsComplete: Bool?
    public var marks: [Int]?
    public var keyPoints: [String]?
    /// Settings › Voice › Summary in English.
    public var english: Bool?
    /// The meeting it was recorded from (**Record notes** on a calendar event).
    public var meeting: MeetingContext?
    public var state: State?
    public var stateSince: Date?
    /// Reads of the sound that gave no words.
    public var tries: Int?
    /// The note that took the words heard (`wordsFiled`).
    public var note: String?

    // New in build 425.

    /// `note` holds all the words and is listed: only the clean-up was left when PARAGON was
    /// closed. (Until build 424 the next opening filed the same thought a second time.)
    public var filedWhole: Bool?
    /// Why the recording ended early (`VoiceKeeping`), for its note.
    public var remark: String?

    public init(file: String, recordedAt: Date, duration: TimeInterval, locale: String, day: String? = nil,
                words: String? = nil, wordsComplete: Bool? = nil, marks: [Int]? = nil, keyPoints: [String]? = nil,
                english: Bool? = nil, meeting: MeetingContext? = nil, state: State? = nil,
                stateSince: Date? = nil, tries: Int? = nil, note: String? = nil) {
        self.file = file
        self.recordedAt = recordedAt
        self.duration = duration
        self.locale = locale
        self.day = day
        self.words = words
        self.wordsComplete = wordsComplete
        self.marks = marks
        self.keyPoints = keyPoints
        self.english = english
        self.meeting = meeting
        self.state = state
        self.stateSince = stateSince
        self.tries = tries
        self.note = note
    }

    /// One recording is told from another by its moment and its sound file. An entry whose sound
    /// could not be kept loses its file name, and is still the same recording.
    public func isSame(as other: KeptRecording) -> Bool {
        recordedAt == other.recordedAt && (file == other.file || file.isEmpty || other.file.isEmpty)
    }

    /// The words in hand, cleaned; empty when there are none.
    public var wordsInHand: String { VoiceThought.clean(words ?? "") }
}

public enum VoiceWaiting {
    /// A sound is read this many times by itself; then it waits for **Try again**.
    public static let mostTries = 3
    /// A sound in which nothing was heard is removed after this many days.
    public static let silentDays = 7

    /// The seconds a sound gets to be turned into words: its own length, and never under 90.
    /// (Until build 414 every sound got 90 seconds, so a long recording could never become a note.)
    public static func readLimit(duration: TimeInterval) -> Double {
        max(90, duration.isFinite ? duration : 90)
    }

    /// What reading a sound gave.
    public enum Read: Equatable, Sendable {
        case words(String)
        /// Words, but the file could not be read to its end: there may be more in it.
        case part(String)
        /// Read to the end, no words in it.
        case silent
        /// The file cannot be opened.
        case unreadable
        /// The speech model is not here, or it gave an error.
        case failed
        /// Not done within `readLimit`.
        case late
        /// It could not run now: the speech model is not on the device yet, or PARAGON was put
        /// away while it read. Not counted as a try (build 425).
        case notNow
    }

    public enum Step: Equatable, Sendable {
        /// The sound must be read first; ask again with what the read gave.
        case readSound
        /// File a note from these words. `keepSound`: the sound stays in the list as
        /// `wordsFiled`, because it could not be read and may hold more.
        case file(words: String, keepSound: Bool)
        /// Leave it in the list in this state.
        case mark(KeptRecording.State)
        /// Still waiting; tried this many times.
        case wait(tries: Int)
        /// Nothing left to do with it: take it off the list (and its sound, if any).
        case remove
    }

    /// Words that wait for a read that cannot run are filed as they are after this many days
    /// (the sound stays).
    public static let wordsWaitDays = 2

    /// Entries the app works on by itself at opening. The others wait for **Try again**.
    public static func isAutomatic(_ kept: KeptRecording) -> Bool {
        kept.state == nil || kept.state == .waiting
    }

    /// A sound in which nothing was heard, older than `silentDays`.
    public static func goesByItself(_ kept: KeptRecording, now: Date = Date()) -> Bool {
        guard kept.state == .nothingHeard, let since = kept.stateSince else { return false }
        return now.timeIntervalSince(since) >= Double(silentDays) * 86_400
    }

    /// What to do with one waiting recording. `read` is nil before the sound was read.
    ///
    /// - Whole words in hand: the note is filed from them, the sound is not needed (finding 1).
    /// - Words that may be cut short: the sound is read; the longer of the two wins. When the
    ///   sound cannot be read, the words in hand are filed and the sound stays (finding 9).
    /// - No words: the sound is read; "nothing heard" is said and not tried for ever; a sound
    ///   that cannot be opened is kept, never deleted (finding 10).
    ///
    /// Build 425: a read that failed or came late is tried again before the words in hand are
    /// filed as a part (it was given up at the first try, and the note looked whole).
    public static func next(_ kept: KeptRecording, soundThere: Bool, read: Read? = nil, now: Date = Date()) -> Step {
        let inHand = kept.wordsInHand
        let filedAlready = kept.note != nil
        if filedAlready, kept.filedWhole == true { return .remove }
        if kept.wordsComplete == true, !inHand.isEmpty, !filedAlready {
            return .file(words: inHand, keepSound: false)
        }
        guard soundThere else {
            return inHand.isEmpty || filedAlready ? .remove : .file(words: inHand, keepSound: false)
        }
        guard let read else { return .readSound }
        switch read {
        case .words(let heard):
            let fromSound = VoiceThought.clean(heard)
            if fromSound.isEmpty { return next(kept, soundThere: true, read: .silent) }
            // The note already says the same: nothing more to add. Otherwise the app adds these
            // words to that note (never a second note).
            if filedAlready {
                return VoiceThought.looseKey(fromSound) == VoiceThought.looseKey(inHand)
                    ? .remove : .file(words: fromSound, keepSound: false)
            }
            let best = wordCount(fromSound) >= wordCount(inHand) ? fromSound : inHand
            return .file(words: best, keepSound: false)
        case .part(let heard):
            // As with a sound that cannot be read, the sound stays; the longer words are filed.
            if filedAlready { return .mark(.wordsFiled) }
            let some = VoiceThought.clean(heard)
            let best = wordCount(some) >= wordCount(inHand) ? some : inHand
            return best.isEmpty ? .mark(.unreadable) : .file(words: best, keepSound: true)
        case .silent:
            if filedAlready { return .remove }
            return inHand.isEmpty ? .mark(.nothingHeard) : .file(words: inHand, keepSound: false)
        case .unreadable:
            if !inHand.isEmpty, !filedAlready { return .file(words: inHand, keepSound: true) }
            return .mark(.unreadable)
        case .failed, .late:
            if filedAlready { return .mark(.wordsFiled) }
            let tries = (kept.tries ?? 0) + 1
            guard tries >= mostTries else { return .wait(tries: tries) }
            return inHand.isEmpty ? .mark(.stuck) : .file(words: inHand, keepSound: true)
        case .notNow:
            if filedAlready { return .mark(.wordsFiled) }
            if !inHand.isEmpty, now.timeIntervalSince(kept.recordedAt) >= Double(wordsWaitDays) * 86_400 {
                return .file(words: inHand, keepSound: true)
            }
            return .wait(tries: kept.tries ?? 0)
        }
    }

    /// At **Stop**: the words heard live and what a quick read of the sound gave. Returns the
    /// words to file now, or nil when the recording must wait (its words are not whole yet).
    public static func wordsAtStop(heard: String, complete: Bool, read: Read?) -> String? {
        let inHand = VoiceThought.clean(heard)
        if complete, !inHand.isEmpty { return inHand }
        switch read {
        case .words(let fromSound)?:
            let other = VoiceThought.clean(fromSound)
            if other.isEmpty { return inHand.isEmpty ? nil : inHand }
            return wordCount(other) >= wordCount(inHand) ? other : inHand
        case .silent?:
            return inHand.isEmpty ? nil : inHand
        case .part?, .unreadable?, .failed?, .late?, .notNow?, nil:
            return nil
        }
    }

    static func wordCount(_ text: String) -> Int {
        text.split(whereSeparator: { $0.isWhitespace }).count
    }

    // MARK: Words for Settings › Voice › Recordings waiting

    /// The first line of a row: when it was recorded and how long it is ("25 Dec 20:41 · 12:05").
    public static func title(_ kept: KeptRecording, timeZone: TimeZone = .current) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_GB")
        f.timeZone = timeZone
        f.dateFormat = "d MMM HH:mm"
        return f.string(from: kept.recordedAt) + (kept.duration < 1 ? "" : " \u{00B7} " + VoiceThought.clock(kept.duration))
    }

    /// The second line of a row: where it stands, in plain words.
    public static func line(_ kept: KeptRecording) -> String {
        switch kept.state ?? .waiting {
        case .waiting:
            let tries = kept.tries ?? 0
            let tried = tries == 0 ? "" : tries == 1 ? " Tried once." : " Tried \(tries) times."
            return "Waiting to be written." + tried
        case .nothingHeard:
            return "Nothing was heard in it. It is removed after \(silentDays) days."
        case .unreadable:
            return "The sound could not be read. Share it to keep it."
        case .wordsFiled:
            return "The words heard are in a note. The sound may hold more."
        case .stuck:
            return "Could not be written after \(mostTries) tries."
        }
    }
}

/// Build 415 (finding 2): what the recorder does when the microphone is taken away (a call,
/// Siri, an alarm) or changes (AirPods in or out). Until build 414 it only wrote a line to the
/// press log, and the card went on saying "Listening" while nothing was recorded.
public enum VoiceInterruption {
    public enum Event: Equatable, Sendable {
        /// iOS took the microphone away.
        case taken
        /// iOS gave it back.
        case givenBack
        /// The sound set-up changed (another microphone); the engine has stopped itself.
        case soundChanged
        case restartFailed
        case restartWorked
    }

    public enum Step: Equatable, Sendable {
        /// Say on the card that the microphone is away; the clock stands still.
        case wait
        /// Start the microphone again.
        case restart
        /// Start it again after this many seconds.
        case retry(after: Double)
        /// It does not come back: stop, file what is there, and say so.
        case stopAndFile
        /// Build 425: iOS does not let it start with PARAGON out of sight: keep all of it and
        /// try again when he opens PARAGON.
        case waitUntilOpen
        /// It runs again: the card says "Listening".
        case listen
        case nothing
    }

    /// The waits between the tries to start the microphone again, in seconds.
    public static let retryWaits: [Double] = [1, 2, 4]

    /// - `away`: iOS has the microphone now (between "taken" and "given back").
    /// - `failures`: restarts in a row that did not work, this one included.
    /// - `pausedByHim`: he pressed Pause; then **Go on** starts the microphone, not this.
    public static func step(for event: Event, away: Bool, failures: Int = 0, pausedByHim: Bool = false,
                            outOfSight: Bool = false) -> Step {
        switch event {
        case .taken:
            // Paused by him: the card goes on saying "Paused", nothing is promised.
            return pausedByHim ? .nothing : .wait
        case .givenBack:
            return pausedByHim ? .nothing : .restart
        case .soundChanged:
            if pausedByHim { return .nothing }
            return away ? .wait : .restart
        case .restartFailed:
            if away { return .wait }
            if failures <= retryWaits.count { return .retry(after: retryWaits[max(0, failures - 1)]) }
            return outOfSight ? .waitUntilOpen : .stopAndFile
        case .restartWorked:
            return .listen
        }
    }

    /// On the card while the microphone is away.
    public static let awayWords = "A call or another app has the microphone. The recording goes on by itself when it is free."
    /// On the card while the microphone is being started again.
    public static let comingBackWords = "The microphone changed. Starting it again\u{2026}"
    /// On the card when only opening PARAGON can start the microphone again.
    public static let openWords = "Not recording. The microphone starts again when you open PARAGON. What you said is kept."
    /// On the last card and in the note when the microphone did not come back.
    public static let endedWords = "The recording ended early: a call or another app took the microphone, and it did not come back."
    /// PARAGON's message when the microphone did not come back.
    public static let stoppedWords = "The microphone did not come back, so the recording was stopped. What you said until then is saved."
}

/// Build 415 (finding 3): whether Dictate in Quick capture may switch the iPhone's sound off
/// when it stops. Only when it switched it on itself, and never while a thought is recorded —
/// until build 414 closing Quick capture switched off the sound of a running recording.
public enum VoiceSoundSession {
    public static func mayHandBack(switchedOnHere: Bool, thoughtRecording: Bool) -> Bool {
        switchedOnHere && !thoughtRecording
    }
}
