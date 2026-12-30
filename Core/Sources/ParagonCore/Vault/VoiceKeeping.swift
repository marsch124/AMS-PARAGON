import Foundation

/// Build 425 (reliability round of 30 Dec 2026): when a recording's sound may go, and what is
/// said when only a part of it could be written.
///
/// **The rule:** a sound is let go only after its note was read back from the disk and holds all
/// the words. In doubt the sound stays, in Settings › Voice › Recordings waiting.
public enum VoiceKeeping {
    /// The note, as read back, holds all of `words` in order. What the app adds round them
    /// (links, bold marks, small headings, line breaks) does not count; a missing word does.
    public static func holds(_ words: String, in noteText: String) -> Bool {
        let wanted = VoiceThought.looseKey(plain(words))
        guard !wanted.isEmpty else { return false }
        return (" " + VoiceThought.looseKey(plain(noteText)) + " ").contains(" " + wanted + " ")
    }

    /// No words at all, or only "stop recording": there is nothing to keep.
    public static func saysNothing(_ said: String) -> Bool {
        VoiceThought.clean(VoiceWords.removingStopPhrase(from: said) ?? said).isEmpty
    }

    /// The words without `[[links]]` ("[[Title|as said]]" reads "as said"), without bold marks
    /// and without the small headings of a long thought.
    static func plain(_ text: String) -> String {
        var t = text.components(separatedBy: "\n").filter { !$0.hasPrefix("### ") }.joined(separator: "\n")
        t = VoiceWords.replacing(t, "\\[\\[[^\\]|]*\\|([^\\]]*)\\]\\]", "$1")
        t = VoiceWords.replacing(t, "\\[\\[([^\\]]*)\\]\\]", "$1")
        return t.replacingOccurrences(of: "**", with: "")
    }

    /// The note that still waits for its summary and holds these words: found by what it says
    /// when it was renamed or moved, here or on another device. Without a time (an entry of an
    /// older build) only a single match counts.
    public static func waitingNote(for transcript: String, recordedAt: Date?, in notes: [Note],
                                   timeZone: TimeZone = .current) -> Note? {
        guard let recordedAt else {
            let found = notes.filter { $0.text.contains(VoiceThought.pendingLine) && holds(transcript, in: $0.text) }
            return found.count == 1 ? found[0] : nil
        }
        // Chosen among all notes with these words, also those that have their summary: otherwise
        // the summary could go to the next best note.
        let note = noteOf(recordedAt: recordedAt, words: transcript, in: notes, timeZone: timeZone)
        return note.flatMap { $0.text.contains(VoiceThought.pendingLine) ? $0 : nil }
    }

    /// The note made from the recording of this moment: it holds the words, and its time line
    /// ("Voice note \u{00B7} 2026-11-20 14:03 \u{00B7} 0:42") fits. The line was written in the time zone
    /// of that day. The one that is exact here wins; a time of another zone counts only when no
    /// other note fits. In doubt nil.
    public static func noteOf(recordedAt: Date, words: String, in notes: [Note], timeZone: TimeZone = .current) -> Note? {
        let fits = notes.compactMap { note in zoneOffset(of: note.text, recordedAt: recordedAt).map { (note: note, offset: $0) } }
            .filter { holds(words, in: $0.note.text) }
        let here = timeZone.secondsFromGMT(for: recordedAt)
        let exact = fits.filter { $0.offset == here }
        if !exact.isEmpty { return exact.count == 1 ? exact[0].note : nil }
        return fits.count == 1 ? fits[0].note : nil
    }

    /// The time zone (seconds from GMT) in which the note's time line names this moment. Nil when
    /// there is none: zones lie whole quarter hours apart, from 12 hours behind to 14 ahead.
    static func zoneOffset(of text: String, recordedAt: Date) -> Int? {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "yyyy-MM-dd HH:mm"
        guard let written = f.date(from: VoiceNoteList.stamp(in: text).when) else { return nil }
        let minute = (recordedAt.timeIntervalSince1970 / 60).rounded(.down) * 60
        let offset = Int(written.timeIntervalSince1970 - minute)
        return offset % 900 == 0 && (-12 * 3600 ... 14 * 3600).contains(offset) ? offset : nil
    }

    /// A summary whose note is not found waits this long (the note may still be on its way from
    /// iCloud), then it is let go.
    public static let lostNoteDays = 14
    /// A summary that met a passing problem of Apple's model is tried this many times.
    public static let mostSummaryTries = 10
    /// Whatever the reason (Apple's model never arrives), a summary is given up this many days
    /// after the first catch-up that failed.
    public static let mostSummaryDays = 14

    /// Whether a late summary is given up: too many passing problems, or waiting too long.
    public static func summaryGivesUp(tries: Int, since: Date, now: Date = Date()) -> Bool {
        tries >= mostSummaryTries || now.timeIntervalSince(since) > Double(mostSummaryDays) * 86_400
    }

    /// Apple's speech model could not be fetched: for this many days after the recording that is
    /// no try (no internet). Later it counts as one, so it does not wait for ever.
    public static let modelDays = 7
    public static func modelMayStillCome(recordedAt: Date, now: Date = Date()) -> Bool {
        now.timeIntervalSince(recordedAt) < Double(modelDays) * 86_400
    }

    /// Whether an error of Apple's model is final for these words. Everything else (busy, still
    /// being fetched, no answer in time) passes, and the summary is asked for again later.
    /// `name` is the error's own name, as Swift prints it.
    public static func isFinalModelError(_ name: String) -> Bool {
        let last = name.prefix(while: { $0 != "(" }).split(separator: ".").last.map(String.init) ?? name
        return ["guardrailViolation", "refusal", "unsupportedLanguageOrLocale", "unsupportedGuide",
                "unsupportedGenerationGuide", "unsupportedCapability", "unsupportedTranscriptContent",
                "exceededContextWindowSize", "contextSizeExceeded"].contains(last)
    }

    // MARK: Words in the note and on the card

    /// In a note made from only a part of its recording.
    public static let partLine = "Only a part of this recording could be written down. Its sound is kept on the device that recorded it: PARAGON \u{203A} Settings \u{203A} Voice \u{203A} Recordings waiting."
    /// The two-hour limit was reached.
    public static let limitWords = "The recording ended by itself after 2 hours, the longest PARAGON records."
    /// Paused for as long as a recording may be, and never gone on.
    public static let pausedTooLongWords = "The recording ended by itself because it was paused for more than 2 hours."
    /// The sound can no longer be kept and the speech-to-text has ended.
    public static let noRoomWords = "The recording ended early because its sound could not be kept."

    /// The note's text without `partLine` (the rest was written in after all).
    public static func withoutPartLine(_ text: String) -> String {
        text.replacingOccurrences(of: partLine + "\n\n", with: "").replacingOccurrences(of: partLine, with: "")
    }

    // MARK: When a recording ends by itself

    /// Whether a running recording has reached its end: the time recorded (pauses do not count),
    /// or one pause as long as the longest recording. Nil = goes on.
    public static func endsByItself(recorded: TimeInterval, pausedFor: TimeInterval?) -> String? {
        if recorded >= VoiceThought.longest { return limitWords }
        if let pausedFor, pausedFor >= VoiceThought.longest { return pausedTooLongWords }
        return nil
    }

    /// A recording that stood still for the microphone goes on when PARAGON is opened within
    /// this time. Later it is ended and filed: a microphone must not start hours after.
    public static let longestStandstill: TimeInterval = 60 * 60
}
