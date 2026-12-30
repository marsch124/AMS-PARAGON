import Foundation
import ParagonCore
import AVFoundation
import Speech
#if os(iOS)
import UIKit
#else
import AppKit
#endif

// Round 350 (voice-controls): what the recorder does once a thought is filed — it is kept in
// the list of the newest thoughts (so it can be checked, or thrown away), and read aloud when
// Settings › Voice says so.
@available(iOS 26.0, macOS 26.0, *)
extension VoiceRecorder {
    func afterFiling(path: String, title: String, thought: VoiceThought, day: DateOnly, locale: String,
                     project: String? = nil) {
        let model = AppModel.shared
        let waitsForCheck = VoiceSettings.checksFirst
        var filed = VoiceFiled(path: path, title: title, toToday: place == .today, day: day.description,
                               tasks: thought.finalTasks, duration: thought.duration, locale: locale,
                               madeAt: Date(), checked: !waitsForCheck)
        // Build 405: a meeting from the calendar, and the project that took its actions.
        filed.project = project
        if thought.meeting != nil { filed.meeting = true }
        VoiceHistoryStore.remember(filed)
        model.voiceHistoryStamp += 1
        // The thought is already filed, so nothing is lost if he never opens the card. It shows
        // when PARAGON is in front (now, or the next time it opens).
        // Build 366: while the live page is up it shows the thought itself (title, summary,
        // tasks with their switches), so the check card stays away.
        #if os(iOS)
        let onPage = VoiceLiveCenter.shared.took(filed, summaryLate: thought.summaryPending)
        if onPage, thought.summaryPending, Self.onScreen {
            // The summary did not come in time. With PARAGON in front nothing else asks for
            // it again (that happens when the app comes to the front), so the page does.
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(30))
                await VoiceRecorder.shared.finishLateSummaries()
            }
        }
        #else
        let onPage = false
        #endif
        if waitsForCheck, !onPage { model.presentVoiceCheckIfWaiting() }
        if VoiceSettings.readsAloud,
           let words = VoiceNoteText.spoken(from: thought.noteText(today: day), language: locale) {
            VoiceReader.shared.speak(words, language: locale)
        }
    }
}


// MARK: Build 374 — never lose what was said

/// The sound of one recording, written to a file in the app's own folder while the microphone
/// runs. Written from the microphone's thread, so it guards itself.
///
/// Build 415 (audit findings 2 and 45): the sound is kept as speech models read it — 16,000
/// samples a second, one channel, 16-bit, about 115 MB an hour (it was kept as the microphone
/// gave it, about 700 MB an hour). Each piece is converted on its way in, so a microphone that
/// changes while recording (AirPods in or out) goes on into the same file. A write that fails
/// is no longer silent: `failed` says so and the press log names it.
final class SoundKeeper: @unchecked Sendable {
    private let lock = NSLock()
    private var file: AVAudioFile?
    private var converter: AVAudioConverter?
    private var converterFrom: AVAudioFormat?
    private var problem: String?
    let url: URL

    static let kept = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 16_000, channels: 1, interleaved: true)!

    init(folder: URL = SoundKeeper.folder) {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        // The time to the thousandth: two recordings can never share a file.
        url = folder.appendingPathComponent("sound-\(Int(Date().timeIntervalSince1970 * 1000)).caf")
        do {
            file = try AVAudioFile(forWriting: url, settings: Self.kept.settings,
                                   commonFormat: .pcmFormatInt16, interleaved: true)
        } catch {
            problem = error.localizedDescription
        }
    }

    static var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Kept sounds", isDirectory: true)
    }

    /// Why the sound could not be kept (no room, a microphone it cannot convert); nil = all well.
    var failed: String? {
        lock.lock(); defer { lock.unlock() }
        return problem
    }

    func write(_ buffer: AVAudioPCMBuffer) {
        lock.lock(); defer { lock.unlock() }
        guard let file, buffer.frameLength > 0 else { return }
        do {
            if buffer.format == Self.kept {
                try file.write(from: buffer)
                return
            }
            if converter == nil || converterFrom != buffer.format {
                let made = AVAudioConverter(from: buffer.format, to: Self.kept)
                // More than one channel (a stereo or studio microphone): the first one is kept.
                if buffer.format.channelCount > 1 { made?.channelMap = [0] }
                converter = made
                converterFrom = buffer.format
            }
            guard let converter else {
                if problem == nil { problem = "this microphone's sound cannot be converted" }
                return
            }
            let ratio = Self.kept.sampleRate / buffer.format.sampleRate
            let room = AVAudioFrameCount(Double(buffer.frameLength) * ratio) + 32
            guard let out = AVAudioPCMBuffer(pcmFormat: Self.kept, frameCapacity: room) else { return }
            var given = false
            var failure: NSError?
            converter.convert(to: out, error: &failure) { _, status in
                if given {
                    status.pointee = .noDataNow
                    return nil
                }
                given = true
                status.pointee = .haveData
                return buffer
            }
            if let failure { throw failure }
            if out.frameLength > 0 { try file.write(from: out) }
        } catch {
            if problem == nil { problem = error.localizedDescription }
        }
    }

    /// Closes the file and returns it (nil when nothing could be written).
    func finish() -> URL? {
        lock.lock(); defer { lock.unlock() }
        let had = file != nil
        file = nil
        converter = nil
        return had && FileManager.default.fileExists(atPath: url.path) ? url : nil
    }
}

/// A sound file as pieces in the format a speech model wants. One piece at a time, so a long
/// recording never stands whole in memory. Used by one reader at a time.
final class SoundFileReader: @unchecked Sendable {
    private let file: AVAudioFile
    private let format: AVAudioFormat
    private let converter: AVAudioConverter?
    private var ended = false
    private(set) var problem: String?

    init(_ file: AVAudioFile, as format: AVAudioFormat) {
        self.file = file
        self.format = format
        converter = AVAudioConverter(from: file.processingFormat, to: format)
        if file.processingFormat.channelCount > 1, format.channelCount == 1 { converter?.channelMap = [0] }
        if converter == nil { problem = "its sound cannot be converted" }
    }

    func next() -> AVAudioPCMBuffer? {
        guard let converter, !ended, let out = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 16_384) else { return nil }
        var failure: NSError?
        let status = converter.convert(to: out, error: &failure) { [self] _, state in
            guard file.framePosition < file.length,
                  let part = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 16_384) else {
                state.pointee = .endOfStream
                return nil
            }
            do {
                try file.read(into: part)
            } catch {
                problem = error.localizedDescription
                state.pointee = .endOfStream
                return nil
            }
            state.pointee = part.frameLength > 0 ? .haveData : .endOfStream
            return part.frameLength > 0 ? part : nil
        }
        if let failure { problem = failure.localizedDescription }
        if status == .endOfStream || status == .error { ended = true }
        return out.frameLength > 0 ? out : nil
    }
}

/// Build 425: whether PARAGON was out of sight (or the Mac asleep) at any moment since it was
/// made. iOS stands still then, and the clock runs on.
@MainActor
final class AwayWatch {
    private(set) var wasAway = false
    private var token: NSObjectProtocol?

    init() {
        #if os(iOS)
        wasAway = UIApplication.shared.applicationState == .background
        let centre = NotificationCenter.default, name = UIApplication.didEnterBackgroundNotification
        #else
        let centre = NSWorkspace.shared.notificationCenter, name = NSWorkspace.willSleepNotification
        #endif
        token = centre.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.wasAway = true }
        }
    }

    func end() {
        guard let token else { return }
        #if os(iOS)
        NotificationCenter.default.removeObserver(token)
        #else
        NSWorkspace.shared.notificationCenter.removeObserver(token)
        #endif
        self.token = nil
    }
}

@available(iOS 26.0, macOS 26.0, *)
extension VoiceRecorder {
    /// Build 415: the entry is Core's `KeptRecording` (same saved shape as before, with the
    /// words heard and where it stands added), so its rules are tested there (`VoiceWaiting`).
    typealias KeptSound = KeptRecording

    static let keptKey = "voiceKeptSounds"

    static var keptSounds: [KeptSound] {
        get {
            guard let data = UserDefaults.standard.data(forKey: keptKey) else { return [] }
            return (try? JSONDecoder().decode([KeptSound].self, from: data)) ?? []
        }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: keptKey) }
    }

    /// One entry is told from another by its sound file and the moment it was recorded.
    static func isSame(_ a: KeptSound, _ b: KeptSound) -> Bool {
        a.isSame(as: b)
    }

    /// The entry as it stands in the list now (it may have changed since the caller read it).
    static func current(_ kept: KeptSound) -> KeptSound? {
        keptSounds.first { isSame($0, kept) }
    }

    static func update(_ kept: KeptSound, _ change: (inout KeptSound) -> Void) {
        var list = keptSounds
        guard let at = list.firstIndex(where: { isSame($0, kept) }) else { return }
        change(&list[at])
        keptSounds = list
        AppModel.shared.voiceHistoryStamp += 1
    }

    static func url(of kept: KeptSound) -> URL? {
        kept.file.isEmpty ? nil : SoundKeeper.folder.appendingPathComponent(kept.file)
    }

    /// Takes the entry off the list and removes its sound.
    static func forget(_ kept: KeptSound) {
        keptSounds.removeAll { isSame($0, kept) }
        if let url = url(of: kept) { try? FileManager.default.removeItem(at: url) }
        AppModel.shared.voiceHistoryStamp += 1
    }

    /// Build 425: takes the entry off the list and removes its sound **only when the note, read
    /// back from the disk, holds all the words**. In doubt both stay, under Recordings waiting.
    @discardableResult
    static func letGo(_ kept: KeptSound, words: String, note path: String) -> Bool {
        if let vault = AppModel.shared.vault, let note = try? vault.loadNote(relativePath: path),
           VoiceKeeping.holds(words, in: note.text) {
            forget(kept)
            return true
        }
        update(kept) {
            $0.note = path
            $0.state = .wordsFiled
            $0.stateSince = Date()
            $0.filedWhole = nil
        }
        VoiceLog.note("The note could not be read back whole, so the sound stays in Recordings waiting.")
        return false
    }

    /// Where a recording that is not a note yet can be found, in words.
    static let whereKept = "It is kept in Settings \u{203A} Voice \u{203A} Recordings waiting."

    /// The file holds sound (more than its own head of about 4,000 bytes).
    static func holdsSound(_ url: URL) -> Bool {
        ((try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0) > 8_192
    }

    /// The read of a sound that is out now, if any: a new recording stops it.
    @MainActor static var reading: Task<VoiceWaiting.Read, Never>?

    /// Build 415 (finding 10): the words of a kept sound, from Apple's speech model reading the
    /// file. It says what happened (`VoiceWaiting.Read`) instead of "nil": words, nothing heard,
    /// a file that cannot be opened, a model that is not here, or not done within `seconds`.
    /// When the time runs out the work is stopped, so it never runs on beside the next read.
    static func read(sound url: URL, wanted: Locale, within seconds: Double, recordedAt: Date) async -> VoiceWaiting.Read {
        guard let file = try? AVAudioFile(forReading: url) else {
            VoiceLog.note("Words from the kept sound: the file cannot be opened.")
            return .unreadable
        }
        // Empty although the file is there: cut off, not silent.
        guard file.length > 0 else { return .unreadable }
        // Build 425: fetching Apple's speech model is no try, but only for the first days.
        let mayCome = VoiceKeeping.modelMayStillCome(recordedAt: recordedAt)
        let fetching = Fetching()
        let work = Task { @MainActor () -> VoiceWaiting.Read in
            let answer = await readNow(file, wanted: wanted, fetching: fetching)
            return answer == .notNow && !mayCome ? .failed : answer
        }
        reading = work
        // Build 425: time in which PARAGON was put away (or the Mac slept) is no reading time.
        let away = AwayWatch()
        defer { away.end() }
        let answer = await VoiceRace.first(within: seconds, otherwise: VoiceWaiting.Read.late) { @MainActor () async -> VoiceWaiting.Read in
            await work.value
        }
        if answer == .late {
            work.cancel()
            VoiceLog.note("Words from the kept sound: not done within \(Int(seconds)) seconds.")
        }
        if reading == work { reading = nil }
        if answer == .late, fetching.now, mayCome { return .notNow }
        if away.wasAway, answer == .late || answer == .failed { return .notNow }
        return answer
    }

    /// Whether a read is fetching the speech model at this moment.
    @MainActor private final class Fetching { var now = false }

    private static func readNow(_ file: AVAudioFile, wanted: Locale, fetching: Fetching) async -> VoiceWaiting.Read {
        // Build 386: Swedish on his iPhone has no speech model, only the dictation model.
        // Build 415 (finding 28): only a model of the SAME language reads it. Apple's "nearest"
        // language would write Swedish as English nonsense.
        let module: any SpeechModule
        let texts: () -> AsyncThrowingStream<(text: String, isFinal: Bool), Error>
        if let locale = await SpeechTranscriber.supportedLocale(equivalentTo: wanted),
           VoiceWords.sameLanguage(locale.identifier, wanted.identifier) {
            await VoiceRecorder.reserve(locale)
            let transcriber = SpeechTranscriber(locale: locale, transcriptionOptions: [], reportingOptions: [], attributeOptions: [])
            module = transcriber
            texts = {
                AsyncThrowingStream { continuation in
                    let task = Task {
                        do {
                            for try await result in transcriber.results { continuation.yield((String(result.text.characters), true)) }
                            continuation.finish()
                        } catch { continuation.finish(throwing: error) }
                    }
                    continuation.onTermination = { _ in task.cancel() }
                }
            }
        } else if let pick = await VoiceRecorder.dictationPick(for: wanted) {
            await VoiceRecorder.reserve(pick.locale)
            module = pick.transcriber
            texts = pick.texts
        } else {
            VoiceLog.note("Words from the kept sound: no model for \(wanted.identifier) on this \(VoiceRecorder.device).")
            return .failed
        }
        do {
            // Build 425: the model is not here and cannot be fetched now (no internet): no try.
            do {
                if let install = try await AssetInventory.assetInstallationRequest(supporting: [module]) {
                    fetching.now = true
                    try await install.downloadAndInstall()
                    fetching.now = false
                }
            } catch {
                VoiceLog.note("Words from the kept sound: the speech model is not here yet: \(error.localizedDescription)")
                return .notNow
            }
            // Build 415, seen on the simulator: a file is refused as it is ("Audio format is not
            // supported") unless it has exactly the model's format. So it is read piece by piece
            // and converted, whatever format an older build kept it in.
            guard let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [module]) else {
                VoiceLog.note("Words from the kept sound: the model gives no sound format.")
                return .failed
            }
            let reader = SoundFileReader(file, as: format)
            let pieces = AsyncStream<AnalyzerInput>(unfolding: { reader.next().map { AnalyzerInput(buffer: $0) } })
            let analyzer = SpeechAnalyzer(modules: [module])
            let collect = Task { () -> String in
                var text = ""
                for try await result in texts() where result.isFinal {
                    text += " " + result.text
                }
                return text
            }
            return try await withTaskCancellationHandler {
                if let end = try await analyzer.analyzeSequence(pieces) {
                    try await analyzer.finalizeAndFinish(through: end)
                } else {
                    await analyzer.cancelAndFinishNow()
                }
                let text = VoiceThought.clean(try await collect.value)
                // Stopped (time, or a new recording): what came so far is only a part.
                if Task.isCancelled { return .failed }
                if let why = reader.problem {
                    // Read only in part: the words so far are used, "silent" is never said.
                    VoiceLog.note("Words from the kept sound: the file could not be read to its end: \(why)")
                    return text.isEmpty ? .failed : .part(text)
                }
                return text.isEmpty ? VoiceWaiting.Read.silent : .words(text)
            } onCancel: {
                collect.cancel()
                Task { await analyzer.cancelAndFinishNow() }
            }
        } catch {
            VoiceLog.note("Words from the kept sound: \(error.localizedDescription)")
            return .failed
        }
    }

    /// Kept sounds whose words could not be written at Stop: written and filed now, as if just
    /// recorded (their own time stays in the note). Called with the late summaries.
    @MainActor static var filingKept = false
    /// Build 425: **Try again** pressed while a run was on. Only that: coming to the front must not use
    /// up the tries of a recording.
    @MainActor static var filingWantedAgain = false
    /// Build 425: said once per opening that a recording waits for Apple's speech model.
    @MainActor static var saidModelMissing = false

    /// Build 386, **never lose what was said, even when PARAGON is closed mid-recording:** the
    /// sound is written to its file as it is heard, but its entry in the list of kept sounds
    /// is made only at Stop. A recording that iOS ended (or a crash) left a file with no entry.
    /// Files nobody lists, untouched for 2 minutes, get an entry now, so the words are written
    /// from them like any other kept sound.
    ///
    /// Build 415 (finding 10): a file that cannot be opened is **kept and listed**, never
    /// deleted. Only a file too small to hold two seconds of sound is removed.
    static func adoptUnfinishedSounds(except current: URL?) {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(at: SoundKeeper.folder, includingPropertiesForKeys: [.contentModificationDateKey, .creationDateKey, .fileSizeKey]) else { return }
        let listed = Set(keptSounds.map(\.file))
        for url in files where url.pathExtension == "caf" && !listed.contains(url.lastPathComponent) && url.lastPathComponent != current?.lastPathComponent {
            let values = try? url.resourceValues(forKeys: [.contentModificationDateKey, .creationDateKey, .fileSizeKey])
            let touched = values?.contentModificationDate ?? Date()
            guard Date().timeIntervalSince(touched) > 120 else { continue }
            // Build 425: only an empty file goes (8,000 bytes: its own head and a quarter of a
            // second). Until build 424 everything under two seconds was removed unread.
            guard (values?.fileSize ?? 0) > 8_192 else {
                try? fm.removeItem(at: url)
                continue
            }
            let chosen = UserDefaults.standard.string(forKey: VoiceRecorder.languageKey) ?? ""
            let locale = chosen.isEmpty ? Locale.current.identifier : chosen
            guard let file = try? AVAudioFile(forReading: url) else {
                keptSounds.append(KeptSound(file: url.lastPathComponent, recordedAt: values?.creationDate ?? touched,
                                            duration: 0, locale: locale, state: .unreadable, stateSince: Date()))
                VoiceLog.note("An unfinished recording was found that cannot be read. It is kept in Settings › Voice › Recordings waiting.")
                continue
            }
            let seconds = Double(file.length) / file.processingFormat.sampleRate
            // Large enough for two seconds, yet it reads as less: cut off. Kept, never deleted.
            guard seconds >= 2 || (values?.fileSize ?? 0) < 64_000 else {
                keptSounds.append(KeptSound(file: url.lastPathComponent, recordedAt: values?.creationDate ?? touched,
                                            duration: 0, locale: locale, state: .unreadable, stateSince: Date()))
                continue
            }
            let started = values?.creationDate ?? touched.addingTimeInterval(-seconds)
            keptSounds.append(KeptSound(file: url.lastPathComponent, recordedAt: started, duration: seconds, locale: locale))
            VoiceLog.note("An unfinished recording was found (\(Int(seconds)) s) and will be written up.")
        }
    }

    /// Build 415 (findings 1, 9, 10): every recording that waits, one at a time, as
    /// `VoiceWaiting.next` decides. Runs when PARAGON comes to the front and after a Stop that
    /// had to leave its recording waiting.
    func fileKeptSounds() async {
        if !isRecording && !isWriting { Self.adoptUnfinishedSounds(except: sound?.url) }
        // Build 375 (review): one run at a time, and never during a recording.
        guard !Self.keptSounds.isEmpty, !isRecording, !isWriting else { return }
        guard !Self.filingKept else { return }
        Self.filingKept = true
        defer {
            Self.filingKept = false
            // Build 425: Try again pressed during this run was forgotten until the next opening.
            if Self.filingWantedAgain {
                Self.filingWantedAgain = false
                Task { @MainActor in await self.fileKeptSounds() }
            }
        }
        let model = AppModel.shared
        await model.vaultOnceOpen()
        var saidTry = false
        for listed in Self.keptSounds {
            if isRecording || isWriting { return }
            guard var kept = Self.current(listed) else { continue }
            if VoiceWaiting.goesByItself(kept) {
                Self.forget(kept)
                continue
            }
            guard VoiceWaiting.isAutomatic(kept) else { continue }
            let url = Self.url(of: kept)
            let there = url.map { FileManager.default.fileExists(atPath: $0.path) } ?? false
            // PARAGON was closed while it recorded: the length is the sound's own.
            if there, kept.wordsComplete != true, let url, let file = try? AVAudioFile(forReading: url) {
                let seconds = Double(file.length) / file.processingFormat.sampleRate
                if seconds > kept.duration {
                    kept.duration = seconds
                    Self.update(kept) { $0.duration = seconds }
                }
            }
            let before = round
            var step = VoiceWaiting.next(kept, soundThere: there)
            if step == .readSound, let url {
                let read = await Self.read(sound: url, wanted: Locale(identifier: kept.locale),
                                           within: VoiceWaiting.readLimit(duration: kept.duration), recordedAt: kept.recordedAt)
                // A recording that started meanwhile stopped the read: nothing is decided from it.
                if isRecording || isWriting || round != before { return }
                step = VoiceWaiting.next(kept, soundThere: true, read: read)
            }
            switch step {
            case .readSound:
                break
            case .remove:
                // Build 425: its words are in a note already. The sound goes only when that note
                // still holds them.
                if there, let path = kept.note { Self.letGo(kept, words: kept.words ?? "", note: path) } else { Self.forget(kept) }
            case .wait(let tries):
                // A failed try is said once per run; one that could not run, once until PARAGON is closed.
                let failed = tries > (kept.tries ?? 0)
                if failed ? !saidTry : !Self.saidModelMissing, Self.onScreen {
                    if failed { saidTry = true } else { Self.saidModelMissing = true }
                    model.flash("A recording could not be written yet. PARAGON tries again by itself. \(Self.whereKept)", seconds: 8)
                }
                Self.update(kept) { $0.tries = tries }
            case .mark(let state):
                Self.update(kept) {
                    $0.state = state
                    $0.stateSince = Date()
                    if state == .stuck { $0.tries = VoiceWaiting.mostTries }
                }
                if state == .stuck || state == .unreadable {
                    model.flash("A recording could not be written. \(Self.whereKept)", seconds: 8)
                }
                if state == .nothingHeard { VoiceLog.note("A kept sound was read: nothing was heard in it.") }
            case .file(let words, let keepSound):
                // Build 425: a long sound is not read a second time when the filing does not finish.
                if !keepSound, kept.note == nil {
                    Self.update(kept) { $0.words = words; $0.wordsComplete = true }
                }
                await file(kept, words: words, keepSound: keepSound)
            }
        }
    }

    /// Files one waiting recording as a note, from these words.
    private func file(_ kept: KeptSound, words: String, keepSound: Bool) async {
        let model = AppModel.shared
        if let path = kept.note, let vault = model.vault {
            // The words heard are in this note already: the sound's words go below them, and no
            // second note or second set of tasks is made. His typing is written first.
            model.flushPendingEdits()
            // Renamed or moved since: found by its file name, wherever it stands now.
            let name = (path as NSString).lastPathComponent
            let here = CloudFiles.exists(vault.url(for: path)) ? path
                : (model.notes.first { ($0.relativePath as NSString).lastPathComponent == name }
                    // Build 425: renamed since: found by the words it holds and its time.
                    ?? model.notes.first { $0.text.contains("\nsource: voice") && VoiceKeeping.isNote($0.text, recordedAt: kept.recordedAt)
                        && VoiceKeeping.holds(kept.words ?? "", in: $0.text) })?.relativePath
            guard let here else {
                Self.update(kept) { $0.state = .wordsFiled; $0.stateSince = Date() }
                model.flash("The note of this recording was not found, so nothing was changed. Its sound is still here.", seconds: 8)
                return
            }
            do {
                var note = try vault.loadNote(relativePath: here)
                note.text = VoiceKeeping.withoutPartLine(note.text).trimmingCharacters(in: .newlines) + "\n\n## Full text from the sound\n\n" + words + "\n"
                try vault.save(note)
                model.reload()
                Self.letGo(kept, words: words, note: here)
                model.flash("The words from the sound are now in “\(note.title)”.", seconds: 5)
            } catch {
                Self.update(kept) { $0.state = .wordsFiled; $0.stateSince = Date() }
                VoiceLog.note("The words from the sound could not be put into the note: \(error.localizedDescription)")
                model.flash("The words from the sound could not be put into the note. Try again in a moment.", seconds: 8)
            }
            return
        }
        var thought = VoiceThought(transcript: words, recordedAt: kept.recordedAt, duration: kept.duration)
        thought.language = kept.locale
        thought.keyPoints = kept.keyPoints ?? []
        thought.marks = kept.marks ?? []
        thought.meeting = kept.meeting
        // Build 425: a part says that it is one, and why a recording ended early stands there too.
        thought.remark = [kept.remark ?? "", keepSound ? VoiceKeeping.partLine : ""].filter { !$0.isEmpty }.joined(separator: "\n\n")
        thought.readWords(replacements: Self.savedWords(), linkTitles: model.voiceLinkTitles())
        guard !thought.isEmpty else {
            // Build 425: in doubt the sound stays.
            if VoiceKeeping.saysNothing(words) { Self.forget(kept) } else {
                Self.update(kept) { $0.state = .stuck; $0.stateSince = Date() }
            }
            return
        }
        let locale = Locale(identifier: kept.locale)
        let english = kept.english ?? false
        if thought.isMeeting {
            // Build 402: a kept meeting is read whole too; when that takes longer it is
            // filed with its words now and written up like any late meeting.
            switch await Self.writeUpMeeting(thought.transcript, locale: locale, within: 60, english: english) {
            case .done(let title, let summary, let decisions, let actions):
                thought.title = title
                thought.summary = summary
                thought.decisions = decisions
                thought.tasks = actions
            case .late:
                thought.summaryPending = true
            case .none:
                break
            }
            if let name = thought.meeting?.name, !name.isEmpty { thought.title = name }
        } else {
            switch await Self.writeUp(thought.transcript, locale: locale, within: 60, english: english) {
            case .done(let title, let summary, let tasks):
                thought.title = title
                thought.summary = summary
                thought.tasks = VoiceThought.heardTasks(tasks, transcript: thought.transcript,
                                                        sameLanguage: !english || locale.language.languageCode == .english)
            case .late:
                // Build 415 (finding 29): a long thought is read in pieces and may need longer.
                thought.summaryPending = true
            case .none:
                break
            }
        }
        if isRecording || isWriting { return }
        let day = kept.day.flatMap { DateOnly($0) } ?? DateOnly.today()
        let project: String? = kept.day != nil ? nil : thought.meeting?.projectPath.flatMap { model.note(at: $0)?.relativePath }
        guard let filed = model.fileVoiceThought(thought, into: kept.day == nil ? .inbox : .today, today: day, project: project, saved: { path in
            Self.update(kept) {
                $0.words = thought.transcript
                $0.note = path
                if keepSound { $0.state = .wordsFiled; $0.stateSince = Date() } else { $0.filedWhole = true }
            }
        }) else {
            VoiceLog.note("A kept recording could not be filed yet. It is tried again the next time PARAGON opens.")
            return
        }
        if thought.summaryPending {
            Self.remember(LateSummary(path: filed.path, transcript: thought.transcript, locale: kept.locale,
                                      day: kept.day, english: english, meeting: thought.isMeeting ? true : nil,
                                      project: project, recordedAt: thought.recordedAt))
        }
        if keepSound {
            VoiceLog.note("A kept recording was filed from the words heard; its sound could not be read and stays in Recordings waiting.")
        } else {
            Self.letGo(kept, words: thought.transcript, note: filed.path)
            VoiceLog.note("A kept recording was written up and filed.")
        }
        model.flash("\(keepSound ? "A part of a" : "A") recording from earlier is now in the \(project != nil ? "project" : kept.day == nil ? "Inbox" : "daily note").", seconds: 5,
                    showing: .section(kept.day == nil ? .inbox : .calendar))
    }

    /// **Try again** in Settings › Voice › Recordings waiting.
    func tryAgain(_ kept: KeptSound) async {
        Self.update(kept) {
            $0.state = .waiting
            $0.stateSince = nil
            $0.tries = 0
        }
        if Self.filingKept { Self.filingWantedAgain = true }
        await fileKeptSounds()
        // Words already in a note and a sound that still cannot be read: back to how it stood.
        if !Self.filingKept, let now = Self.current(kept), now.note != nil, VoiceWaiting.isAutomatic(now) {
            Self.update(now) { $0.state = .wordsFiled; $0.stateSince = Date() }
        }
    }
}
