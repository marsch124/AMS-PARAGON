import Foundation
import ParagonCore
import AVFoundation
import FoundationModels
import Speech
import EventKit
#if os(iOS)
import ActivityKit
import UIKit
#else
import AppKit
#endif

/// Build 348: **Record a thought** — the iPhone as a voice note-taker.
///
/// One recorder for the whole app. The Action Button (through **Record a Thought**, an
/// `AudioRecordingIntent`) starts it, a second press or **Stop** on the Lock Screen ends it.
/// While it listens, Apple's own speech-to-text (`SpeechAnalyzer`, on the phone) writes the
/// words and the Lock Screen shows the last of them. When it stops, Apple's on-device model
/// (`FoundationModels`) adds a title, a short summary and the tasks it heard, and Core files it
/// all (`Vault.fileVoiceThought`): a note in Resources, the tasks and one line in the Inbox.
///
/// **Nothing said is ever lost for a missing model or vault:** without Apple Intelligence the
/// words are filed with the first words as title; without an open vault they go to the capture
/// outbox as one Inbox note line, filed the next time the vault is open.
@available(iOS 26.0, macOS 26.0, *)
///
/// **Build 365: the same recorder on the Mac.** There is no Lock Screen there, so the card is a
/// small floating window (`VoiceCardCenter`, MacVoiceCard.swift) that shows the same state.
/// Everything that is iOS's own (the sound session, the Live Activity, the background minute,
/// the taps) is inside `#if os(iOS)`; the rest is one code path for both.
@MainActor
final class VoiceRecorder {
    static let shared = VoiceRecorder()

    /// "iPhone" or "Mac", for the words that name the device.
    static let device: String = {
        #if os(iOS)
        return "iPhone"
        #else
        return "Mac"
        #endif
    }()

    /// PARAGON is in front. On the Mac the app is never put to sleep and can always ask its
    /// questions, so there this is always true.
    static var onScreen: Bool {
        #if os(iOS)
        return UIApplication.shared.applicationState == .active
        #else
        return true
        #endif
    }

    #if os(macOS)
    /// Build 365: what keeps the Mac from slowing PARAGON down (App Nap) while it records and
    /// writes up behind another app. The Mac's answer to iOS's background minute.
    private var awake: NSObjectProtocol?
    #endif

    /// On the Mac: asks macOS not to slow PARAGON down from the start of a recording until it
    /// is filed. On the iPhone this does nothing (the Lock Screen card and the background
    /// minute do that job there).
    private func keepAwake(_ on: Bool) {
        #if os(macOS)
        if on, awake == nil {
            awake = ProcessInfo.processInfo.beginActivity(options: [.userInitiatedAllowingIdleSystemSleep],
                                                          reason: "Recording a thought")
        } else if !on, let token = awake {
            ProcessInfo.processInfo.endActivity(token)
            awake = nil
        }
        #endif
    }

    private enum Tap { case light, medium }

    /// The small tap in the hand. The Mac has none.
    private static func tap(_ kind: Tap) {
        #if os(iOS)
        UIImpactFeedbackGenerator(style: kind == .medium ? .medium : .light).impactOccurred()
        #endif
    }

    /// The language chosen in Settings › Voice; "" is the phone's own.
    static let languageKey = "voiceLanguage"

    enum Problem: LocalizedError {
        case microphoneRefused
        case noSpeechModel
        case busy
        // Build 353: a press from the Action Button cannot show iOS's questions or wait minutes
        // for a download (the action is stopped after a short time: "timeout"). Say so at once.
        case microphoneNotAskedYet
        case modelDownloading
        case noMicrophone
        // Build 354: iOS records in the background only while the Lock Screen card shows.
        case noLiveActivity(String)

        var errorDescription: String? {
            switch self {
            case .microphoneRefused:
                #if os(iOS)
                return "PARAGON may not use the microphone. Turn it on in the Settings app › PARAGON › Microphone."
                #else
                return "PARAGON may not use the microphone. Turn it on in System Settings › Privacy & Security › Microphone."
                #endif
            case .noSpeechModel:
                #if os(iOS)
                return "This phone cannot turn speech into text in the chosen language."
                #else
                return "This Mac cannot turn speech into text in the chosen language."
                #endif
            case .busy:
                return "PARAGON is still writing up the last thought."
            case .microphoneNotAskedYet:
                return "PARAGON has not been allowed to use the microphone yet. Open PARAGON › Settings › Voice and press Get ready."
            case .noMicrophone:
                return "No microphone is free right now. Is a call or another recording on?"
            case .modelDownloading:
                return "The \(VoiceRecorder.device) is getting Apple's speech model. Open PARAGON › Settings › Voice and press Get ready, or try again in a few minutes."
            case .noLiveActivity(let why):
                return "\(why) PARAGON records only while the recording shows on the Lock Screen, so it did not start. If Live Activities are off, turn them on in the Settings app › Apps › PARAGON. Then press again."
            }
        }
    }

    /// What a stop led to, in words for Siri and the Lock Screen.
    enum Outcome {
        case saved(title: String, tasks: Int)
        case kept
        case nothingHeard
        case notRecording
    }

    private(set) var isRecording = false
    /// Build 349: where this recording is meant to go — the Inbox, or today's daily note
    /// (**Record into Today's Note**). The Lock Screen's second button files it in the other.
    private(set) var place: CaptureTarget = .inbox
    private var intoToday: Bool { place == .today }
    fileprivate(set) var isWriting = false
    /// Build 353: late summaries being written in; never stops a new recording.
    fileprivate var catchingUp = false
    private var startedAt = Date()
    private var engine: AVAudioEngine?
    private var input: AsyncStream<AnalyzerInput>.Continuation?
    /// Build 353: what the microphone hears, kept until the speech-to-text is ready for it.
    private var raw: AsyncStream<AVAudioPCMBuffer>.Continuation?
    /// Build 353: the second half of a start (`attachSpeechToText`), and the audio pump.
    private var preparing: Task<Void, Never>?
    private var pump: Task<Void, Never>?
    private var analyzer: SpeechAnalyzer?
    private var results: Task<Void, Never>?
    private var finished = ""
    private var volatile = ""
    #if os(iOS)
    private var activity: Activity<VoiceActivityAttributes>?
    #endif
    /// Build 354: why the last Lock Screen card could not be shown, in words.
    private var activityProblem = ""
    /// Build 354: the first words of a recording are written to `VoiceLog` once.
    private var loggedFirstWords = false
    private var lastShown = Date.distantPast
    private var limit: Task<Void, Never>?
    /// Build 357: the two watchers set up by `watchTheSound`.
    private var soundWatch: [NSObjectProtocol] = []
    private var locale = Locale(identifier: "en-US")
    /// Build 374, **never lose what was said**: the sound of this recording, kept beside the
    /// speech-to-text, and whether the speech-to-text failed to start.
    var sound: SoundKeeper?
    var speechFailed = false
    /// Build 375: a press is starting a recording (no check card may open meanwhile).
    static var pressStarting = false
    /// Build 375: the better speech model to fetch once this recording is over (never while
    /// it runs: a full list of reserved languages could let go of the one in use).
    var fetchAfterStop: Locale?
    // Round 350 (voice-words): "stop recording" said out loud stops once.
    private var stopHeardAlready = false
    // Round 350 (voice-controls): Pause / Go on and Mark on the Lock Screen.
    private(set) var isPaused = false
    private var pausedAt: Date?
    /// Seconds spent paused in earlier pauses of this recording.
    private var pausedTotal: TimeInterval = 0
    /// Where each **Mark** came: the length of the cleaned transcript at that moment.
    private var markOffsets: [Int] = []
    // Build 363: key points while he speaks (`VoiceLiveSummary`), shown on the Lock Screen card.
    /// The points on the card now. They stay until newer ones come, and through the write-up.
    private var livePoints: [String] = []
    /// The one ask that is out, if any.
    private var keyPointsTask: Task<Void, Never>?
    /// Counts the asks, so an answer that comes after its ask was dropped is not used.
    private var keyPointsRound = 0
    private var keyPointsAskedAt: Date?
    private var keyPointsAskedAtWords: Int?
    /// Asks in a row without an answer.
    private var keyPointsFailures = 0
    /// This recording asks no more: the switch is off, or the phone has no Apple Intelligence.
    private var keyPointsOff = false
    private var keyPointsFailureLogged = false

    // Build 415 (audit of 25 Dec 2026).
    /// Finding 45: a press is between "start" and "recording"; a second press does nothing.
    private(set) var isStarting = false
    /// Finding 9: the speech-to-text ended with an error while it was recording.
    private var speechDied = false
    /// Finding 9: at Stop, one of the waits for the last words ran out.
    private var wordsCutShort = false
    /// Finding 2: iOS has the microphone now (a call, Siri, an alarm).
    private var microphoneAway = false
    /// Finding 2: the recording stands still because the microphone is away or changing — not
    /// because he pressed Pause.
    private var pausedBySystem = false
    private var restartFailures = 0
    private var restarting: Task<Void, Never>?
    private var restartedAt: [Date] = []
    /// The number of this recording. A set-up or a read that ends late belongs to an older one.
    private(set) var round = 0
    /// Build 425: why this recording ended by itself (`VoiceKeeping`), for the card and the note.
    private var endedWhy: String?
    /// Another language than the chosen one listens (`SpeechPick.insteadOf`).
    private var fellBack = false
    /// Once a minute while recording: the card is kept fresh, the waiting entry gets the words so far.
    private var heartbeat: Task<Void, Never>?
    #if os(iOS)
    /// Holds PARAGON awake while the microphone is being started again in the background.
    private var restartAwake: UIBackgroundTaskIdentifier = .invalid
    #endif
    /// Finding 28: the language being written, by name ("Swedish"); nil until it is known.
    private var spokenLanguage: String?
    /// Finding 45: the tasks heard so far are counted once per new sentence, not per word.
    private var heardTasks = 0
    private var heardTasksAt = -1
    private var lastConsidered = Date.distantPast

    var transcript: String {
        [finished, volatile].joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: Start

    /// Build 405: `meeting` = started with **Record notes** on a calendar event.
    func start(into target: CaptureTarget = .inbox, meeting: MeetingContext? = nil) async throws {
        VoiceLog.note("Press to start. PARAGON was \(VoiceLog.appState()).")
        guard !isRecording else { VoiceLog.note("Already recording."); return }
        // Build 415 (finding 45): a second press while the first is still starting. The
        // microphone question below lets other presses in before `isRecording` is set.
        guard !isStarting else { VoiceLog.note("Already starting."); return }
        guard !isWriting else { VoiceLog.note("Refused: still writing up the last thought."); throw Problem.busy }
        isStarting = true
        defer { isStarting = false }
        // Build 425: neither a summary read aloud nor Dictate goes on under a recording.
        VoiceReader.shared.stop()
        NotificationCenter.default.post(name: CaptureDictation.thoughtStarts, object: nil)
        do {
            try await askForMicrophoneIfItCanBeAsked()
        } catch {
            VoiceLog.note("Microphone: \(error.localizedDescription)")
            throw error
        }
        loggedFirstWords = false
        // Build 405: the meeting of this recording, or none (a plain thought).
        MeetingNow.shared.context = meeting
        MeetingNow.shared.filedInProject = false

        place = target == .today ? .today : .inbox
        stopHeardAlready = false
        startedAt = Date()
        isPaused = false
        pausedAt = nil
        pausedTotal = 0
        markOffsets = []
        finished = ""
        volatile = ""
        resetKeyPoints()
        round += 1
        fellBack = false
        speechDied = false
        wordsCutShort = false
        microphoneAway = false
        pausedBySystem = false
        restartFailures = 0
        restartedAt = []
        restarting?.cancel()
        restarting = nil
        spokenLanguage = nil
        heardTasks = 0
        heardTasksAt = -1
        lastConsidered = .distantPast
        endedWhy = nil
        // Build 415 (finding 28): the language asked for, until the speech-to-text names the
        // one it writes. A kept sound is read in this language — never in the last recording's.
        let chosenLanguage = UserDefaults.standard.string(forKey: Self.languageKey) ?? ""
        locale = chosenLanguage.isEmpty ? Locale.current : Locale(identifier: chosenLanguage)
        // A read of an older kept sound gives way to the new recording.
        Self.reading?.cancel()
        isRecording = true
        keepAwake(true)

        // Build 360: the Lock Screen card first, the microphone only once the card is there, the
        // speech-to-text last.
        // - iOS 27 stops the app when a recording action ends with the microphone on and no card
        //   ("AudioRecordingIntent was performed with an active audio session but without a Live
        //   Activity" — his crash of build 358, 22 November). So no card, no microphone.
        // - The card from the background: the actions are also `LiveActivityIntent`s
        //   (RecordThoughtIntent.swift), the way the focus timer's start has been since build
        //   317. Without that iOS refused it: "Target is not foreground" (builds 354 and 358).
        // - The speech-to-text after the press returns: set up inside the press it ran past
        //   iOS's time limit on a cold start (build 353). What the microphone hears meanwhile is
        //   kept in `raw` and handed over once it is ready, so nothing said is lost.
        // - "OSStatus error -50" (builds 353 to 355) was the `.spokenAudio` mode (build 356).
        await showActivity(.init(stage: .preparing, words: "Getting ready…", title: "", tasksFound: 0, length: "", intoToday: intoToday))
        // Build 415 (finding 45): Stop was pressed while the card was being shown. The stop has
        // already answered; nothing more is started.
        guard isRecording else {
            VoiceLog.note("Stopped while starting.")
            return
        }
        #if os(iOS)
        guard activity != nil else {
            VoiceLog.note("Lock Screen card: not shown. \(activityProblem) The microphone was not started.")
            isRecording = false
            VoiceLiveCenter.shared.clear()
            throw Problem.noLiveActivity(activityProblem)
        }
        VoiceLog.note("Lock Screen card: shown.")
        #endif
        let (raw, rawBuilder) = AsyncStream<AVAudioPCMBuffer>.makeStream(bufferingPolicy: .unbounded)
        self.raw = rawBuilder
        do {
            #if os(iOS)
            try switchSoundOn()
            #endif

            // Build 374: the sound is also kept in a file, so a speech-to-text that fails costs
            // nothing: the words are written from the sound afterwards.
            let keeper = SoundKeeper()
            self.sound = keeper
            if let why = keeper.failed {
                // Build 415 (finding 45): said, not silent. The recording goes on without its safety copy.
                VoiceLog.note("The sound could not be kept beside the words: \(why).")
            }
            speechFailed = false
            try startEngine(into: rawBuilder, keeper: keeper)
            // Build 360: `startedAt` is not set again here. The card is keyed by it, and a new
            // value made `showActivity` end the card and ask for a new one — a second ask iOS
            // could refuse while the microphone already runs (build 352 counted on that ask).
            VoiceLog.note("Microphone: listening.")
            // In the list of waiting recordings from the first second: closed in the middle, the
            // recording keeps its place, its meeting and the words so far.
            Self.keptSounds.append(entry(words: nil))
            startHeartbeat()

            await showActivity(listeningState("Listening…"))
            guard isRecording else { return }
            Self.tap(.medium)

            limit = Task { @MainActor [weak self] in
                // Build 425: the time spent paused does not count, and the card says why it ended.
                while !Task.isCancelled {
                    guard let self, self.isRecording else { return }
                    let pause = self.pausedAt.map { Date().timeIntervalSince($0) }
                    if let why = VoiceKeeping.endsByItself(recorded: self.elapsed, pausedFor: pause) {
                        self.endedWhy = why
                        // Not cancelled by the stop it starts: the write-up must not be cut short.
                        self.limit = nil
                        Task { @MainActor in _ = await self.stopAndFile() }
                        return
                    }
                    let left = VoiceThought.longest - self.elapsed
                    try? await Task.sleep(for: .seconds(min(30, max(0.5, left))))
                }
            }

            let mine = round
            preparing = Task { @MainActor [weak self] in
                guard let self else { return }
                do {
                    try await self.prepareSpeech(raw: raw)
                } catch {
                    guard self.round == mine else { return }
                    VoiceLog.note("Speech-to-text could not start: \(error.localizedDescription)")
                    self.preparing = nil
                    guard self.isRecording else { return }
                    // Build 374: the microphone goes on and the sound is kept; the words are
                    // written from it after Stop, or later when PARAGON can.
                    if self.sound != nil, self.sound?.failed == nil {
                        self.speechFailed = true
                        VoiceLog.note("Recording goes on: the sound is kept and written up after Stop.")
                        await self.showActivity(self.listeningState("Recording. Your words are written after Stop."))
                        return
                    }
                    self.limit?.cancel()
                    self.limit = nil
                    self.heartbeat?.cancel()
                    self.heartbeat = nil
                    let gone = self.entry(words: nil, duration: self.elapsed)
                    let part = self.sound?.finish()
                    self.sound = nil
                    // Build 425: a sound that was kept in part before it failed stays.
                    let keeps = part.map(Self.holdsSound) ?? false
                    if keeps { Self.update(gone) { $0 = gone } } else { Self.forget(gone) }
                    self.isRecording = false
                    self.keepAwake(false)
                    await self.tearDown()
                    let why = error.localizedDescription + (keeps ? " " + Self.whereKept : "")
                    await self.showActivity(.init(stage: .nothing, words: why, title: "", tasksFound: 0, length: "", intoToday: self.intoToday, kept: keeps),
                                            endAfter: 60)
                }
            }
        } catch {
            VoiceLog.note("Could not start: \(error.localizedDescription)")
            if let file = sound?.finish() { try? FileManager.default.removeItem(at: file) }
            sound = nil
            await tearDown()
            isRecording = false
            keepAwake(false)
            await showActivity(.init(stage: .nothing, words: error.localizedDescription, title: "", tasksFound: 0, length: "", intoToday: intoToday),
                               endAfter: 60)
            throw error
        }
    }

    #if os(iOS)
    private func switchSoundOn() throws {
        let session = AVAudioSession.sharedInstance()
        // Build 356: `.spokenAudio` is a mode for playing speech, and iOS refused it with
        // `.record` on his iPhone ("OSStatus error -50", seen in Last presses on 22 November).
        // `.measurement` is the mode Dictate uses (CaptureDictation), which records on his
        // phone, and the mode Apple names for speech recognition. The plain mode is the
        // fall-back, so a refused mode never again stops the recording.
        do {
            try session.setCategory(.record, mode: .measurement, options: [.duckOthers])
        } catch {
            VoiceLog.note("Sound: measurement mode refused (\(error.localizedDescription)). Trying the plain mode.")
            try Self.step("Sound: set to recording") { try session.setCategory(.record, mode: .default, options: []) }
        }
        do {
            try Self.step("Sound: switched on") { try session.setActive(true) }
        } catch {
            // Build 425: turning other sound down makes the session one that mixes, and iOS may
            // refuse to start such a one again after a call. Once more without it.
            try session.setCategory(.record, mode: .measurement, options: [])
            try Self.step("Sound: switched on, alone") { try session.setActive(true) }
        }
    }
    #endif

    /// Starts the microphone into the running speech-to-text and the kept sound. A new engine
    /// each time: after a call, or with another microphone, the old one's format no longer fits.
    private func startEngine(into raw: AsyncStream<AVAudioPCMBuffer>.Continuation, keeper: SoundKeeper) throws {
        let engine = AVAudioEngine()
        let node = engine.inputNode
        let heard = node.outputFormat(forBus: 0)
        guard heard.sampleRate > 0, heard.channelCount > 0 else {
            VoiceLog.note("Microphone: no sound format (\(heard.sampleRate) Hz, \(heard.channelCount) channels).")
            throw Problem.noMicrophone
        }
        node.installTap(onBus: 0, bufferSize: 4096, format: heard) { buffer, _ in
            raw.yield(buffer)
            keeper.write(buffer)
        }
        engine.prepare()
        do {
            try Self.step("Microphone: start") { try engine.start() }
        } catch {
            node.removeTap(onBus: 0)
            throw error
        }
        self.engine = engine
        watchTheSound(engine)
    }

    /// Build 355: one step of the start that can fail, named in `VoiceLog` when it does, so the
    /// last presses say which step it was and not only Apple's number.
    private static func step(_ name: String, _ work: () throws -> Void) throws {
        do {
            try work()
        } catch {
            VoiceLog.note("\(name) failed: \(error.localizedDescription)")
            throw error
        }
    }

    /// Sets up Apple's speech-to-text and the pump that feeds it everything the microphone
    /// hears. The converter is made from the first sound that arrives, so this needs nothing
    /// from the microphone and can run before it starts.
    private func prepareSpeech(raw: AsyncStream<AVAudioPCMBuffer>) async throws {
        #if DEBUG
        // Build 374 test hook: a speech-to-text that fails, to prove the kept sound.
        if ProcessInfo.processInfo.arguments.contains("-paragon-voice-fail-speech") { throw Problem.noSpeechModel }
        #endif
        let mine = round
        guard let chosen = await chosenTranscriberAndLocale() else {
            VoiceLog.note("Speech model: none for the chosen language.")
            throw Problem.noSpeechModel
        }
        let transcriber = chosen.transcriber
        guard round == mine else { throw CancellationError() }
        fellBack = chosen.insteadOf != nil
        // Build 415 (finding 28): when the language he chose cannot be written here, the sound
        // keeps its own language (so it can be written later) and the card says what listens.
        if chosen.insteadOf == nil { locale = chosen.locale }
        spokenLanguage = VoiceWords.languageName(of: chosen.locale.identifier)
        await Self.reserve(chosen.locale)
        if let install = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
            // In the background a download takes too long: it is started, and this recording ends.
            guard Self.onScreen else {
                VoiceLog.note("Speech model: not on the iPhone. The download was started.")
                Task { @MainActor in try? await install.downloadAndInstall() }
                throw Problem.modelDownloading
            }
            // Build 425: Stop was pressed meanwhile. A "getting ready" card now would be left over.
            guard round == mine, isRecording else { throw CancellationError() }
            VoiceLog.note("Speech model: downloading.")
            await showActivity(.init(stage: .preparing, words: "Getting the speech model ready…", title: "", tasksFound: 0, length: "", intoToday: intoToday))
            try await install.downloadAndInstall()
        }
        let analyzer = SpeechAnalyzer(modules: [transcriber])
        // Round 350 (voice-words): the odd words from Settings › Voice, for it to listen for.
        let hints = VoiceWords.contextualWords(Self.savedWords())
        if !hints.isEmpty {
            let context = AnalysisContext()
            context.contextualStrings[.general] = hints
            try? await analyzer.setContext(context)
        }
        guard let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [transcriber]) else {
            VoiceLog.note("Speech model: no sound format it can take.")
            throw Problem.noSpeechModel
        }
        let (stream, builder) = AsyncStream<AnalyzerInput>.makeStream()
        do {
            try await analyzer.start(inputSequence: stream)
        } catch {
            VoiceLog.note("Speech model: start failed: \(error.localizedDescription)")
            throw error
        }
        // Too late for this recording (Stop waited its 8 seconds): let go of it all.
        guard round == mine else {
            builder.finish()
            await analyzer.cancelAndFinishNow()
            throw CancellationError()
        }
        self.analyzer = analyzer
        input = builder
        VoiceLog.note("Speech model: ready (\(chosen.locale.identifier)).")
        if let wanted = chosen.insteadOf, isRecording {
            let words = VoiceWords.fallbackWords(wanted: wanted, used: chosen.locale.identifier, device: Self.device)
            VoiceLog.note(words)
            await showActivity(listeningState(words))
            // The words stay a few seconds before the first words heard take their place.
            lastShown = Date().addingTimeInterval(4)
        }

        results = Task { @MainActor [weak self] in
            do {
                for try await result in chosen.texts() {
                    guard let self, self.round == mine else { return }
                    let text = result.text
                    if !self.loggedFirstWords, !text.isEmpty {
                        self.loggedFirstWords = true
                        VoiceLog.note("First words heard.")
                    }
                    if result.isFinal {
                        self.finished = [self.finished, text].joined(separator: " ")
                            .trimmingCharacters(in: .whitespaces)
                        self.volatile = ""
                        // Round 350 (voice-words): "stop recording" said out loud.
                        if VoiceWords.removingStopPhrase(from: String(self.finished.suffix(300))) != nil, self.isRecording, !self.stopHeardAlready {
                            self.stopHeardAlready = true
                            Task { @MainActor in _ = await self.stopAndFile() }
                        }
                    } else {
                        self.volatile = text
                    }
                    self.showWords()
                    // Build 415 (finding 45): at most once a second, like the card's words
                    // (each ask read the whole text again, with every word heard).
                    if Date().timeIntervalSince(self.lastConsidered) >= 1 {
                        self.lastConsidered = Date()
                        self.considerKeyPoints()
                    }
                }
            } catch {
                // Build 415 (finding 9): the speech-to-text stopped by itself. The microphone and
                // the kept sound go on; at Stop the words are written again from the sound.
                guard let self, !(error is CancellationError), self.round == mine else { return }
                self.speechDied = true
                VoiceLog.note("Speech-to-text stopped early: \(error.localizedDescription) The sound is kept and its words are written after Stop.")
            }
        }

        // Everything the microphone hears, converted for the model, from the first moment it
        // listened. The converter is made from the first sound's own format.
        pump = Task.detached {
            var converter: AVAudioConverter?
            var convertsFrom: AVAudioFormat?
            var dropped = false
            for await buffer in raw {
                let heard = buffer.format
                // Build 415 (finding 2): made again when the microphone changes while recording.
                if convertsFrom != heard {
                    convertsFrom = heard
                    converter = heard == format ? nil : AVAudioConverter(from: heard, to: format)
                }
                guard let converter else {
                    builder.yield(AnalyzerInput(buffer: buffer))
                    continue
                }
                let ratio = format.sampleRate / heard.sampleRate
                let room = AVAudioFrameCount(Double(buffer.frameLength) * ratio) + 16
                guard let out = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: room) else { continue }
                var given = false
                var problem: NSError?
                converter.convert(to: out, error: &problem) { _, status in
                    if given {
                        status.pointee = .noDataNow
                        return nil
                    }
                    given = true
                    status.pointee = .haveData
                    return buffer
                }
                if problem == nil, out.frameLength > 0 { builder.yield(AnalyzerInput(buffer: out)) }
                if problem != nil, !dropped {
                    // A piece the model never got: the words are written again from the sound.
                    dropped = true
                    await MainActor.run {
                        if VoiceRecorder.shared.round == mine { VoiceRecorder.shared.speechDied = true }
                    }
                }
            }
        }
    }

    // MARK: Stop

    /// Stops, writes it up and files it. Comes back when it is in the Inbox (or kept).
    /// Build 349: `into` (the Lock Screen's second button) files it there instead of where the
    /// recording was meant to go.
    func stopAndFile(into chosen: CaptureTarget? = nil) async -> Outcome {
        VoiceLog.note("Stop asked for. PARAGON was \(VoiceLog.appState()).")
        guard isRecording else {
            // A Stop left on the Lock Screen by an app that was closed meanwhile.
            // Build 415 (finding 45): only a card that still says "Listening"; a second Stop
            // used to take the "Saved" card away too.
            // Build 425: it says that the recording is kept, instead of going without a word.
            await clearLeftOverCards(saying: Self.waitingRecordings.contains { VoiceWaiting.isAutomatic($0) }
                                     ? "PARAGON was closed while it recorded. What you said is kept. Open PARAGON to file it." : nil)
            return .notRecording
        }
        isRecording = false
        isWriting = true
        if let chosen { place = chosen == .today ? .today : .inbox }
        let intoToday = self.intoToday
        let day = DateOnly.today()
        // Once the microphone is off iOS may put PARAGON to sleep: this asks for the minute
        // the write-up and the filing need (the 30-minute stop has no action keeping it awake).
        #if os(iOS)
        var awake = UIBackgroundTaskIdentifier.invalid
        awake = UIApplication.shared.beginBackgroundTask(withName: "Record a thought") {
            // iOS's time is up. The recording stands in the waiting list, so nothing is lost:
            // it goes on when PARAGON runs again, or is filed at the next opening.
            VoiceLog.note("iOS gave no more time in the background. The recording is kept.")
            UIApplication.shared.endBackgroundTask(awake)
            awake = .invalid
        }
        #endif
        defer {
            isWriting = false
            keepAwake(false)
            #if os(iOS)
            if awake != .invalid { UIApplication.shared.endBackgroundTask(awake) }
            #endif
        }
        limit?.cancel()
        limit = nil
        restarting?.cancel()
        restarting = nil
        heartbeat?.cancel()
        heartbeat = nil
        letGoOfRestart()
        // Build 363: an ask for key points that is still out is dropped, so the write-up below
        // is not kept waiting behind it. The points already on the card stay.
        keyPointsTask?.cancel()
        keyPointsTask = nil
        let points = livePoints
        // Round 350: the time spent paused is not part of the length.
        let duration = elapsed
        isPaused = false
        pausedAt = nil
        pausedBySystem = false
        let length = VoiceThought.clock(duration)
        Self.tap(.light)

        // Build 415 (audit findings 1 and 9): **from here until the note is saved, this recording
        // stands in the list of waiting recordings** with its sound and the words heard so far.
        // Until build 414 the sound was deleted first and the note written up to half a minute
        // later: closed by iOS in between, both were gone. Now the next opening files it.
        let why = endedWhy
        let waiting = entry(words: transcript, duration: duration)
        if Self.current(waiting) == nil { Self.keptSounds.append(waiting) } else { Self.update(waiting) { $0 = waiting } }
        await tearDown()

        var said = transcript
        let soundProblem = sound?.failed
        if let why = soundProblem { VoiceLog.note("The sound was not kept whole: \(why).") }
        let keptSound = sound?.finish()
        sound = nil
        // Whole = the speech-to-text ran to its end and gave words. Otherwise the words are
        // written again from the sound, and until that is done the recording waits.
        let whole = !speechFailed && !speechDied && !wordsCutShort && !VoiceThought.clean(said).isEmpty
        Self.update(waiting) {
            $0.words = said
            $0.wordsComplete = whole
            if keptSound == nil { $0.file = "" }
        }
        // Build 425: also a very short one is read before it counts as "nothing heard".
        if !whole, let file = keptSound, duration >= 2 || (Self.holdsSound(file) && VoiceThought.clean(said).isEmpty) {
            await showActivity(.init(stage: .writing, words: "Writing your words from the sound…", title: "", tasksFound: 0, length: length, intoToday: intoToday))
            let read = await Self.read(sound: file, wanted: locale, within: Self.time(40), recordedAt: startedAt)
            if let words = VoiceWaiting.wordsAtStop(heard: said, complete: false, read: read) {
                VoiceLog.note("Words written from the kept sound.")
                said = words
                // Read in his own language now, whatever listened while he spoke.
                fellBack = false
                Self.update(waiting) { $0.words = words; $0.wordsComplete = true }
            } else if read == .silent, duration < 2 {
                // A press by mistake: read to its end, no words, under two seconds.
                Self.forget(waiting)
                await showActivity(.init(stage: .nothing, words: "Nothing heard — nothing saved", title: "", tasksFound: 0, length: length, intoToday: intoToday),
                                   endAfter: 60)
                return .nothingHeard
            } else if read == .silent {
                // Said at once, and not tried for ever (finding 10). The sound stays a week.
                Self.update(waiting) { $0.state = .nothingHeard; $0.stateSince = Date() }
                VoiceLog.note("Nothing was heard in the sound. It stays in Recordings waiting for \(VoiceWaiting.silentDays) days.")
                await showActivity(.init(stage: .nothing, words: "Nothing heard. No note was made.", title: "", tasksFound: 0, length: length, intoToday: intoToday),
                                   endAfter: 60)
                return .nothingHeard
            } else {
                VoiceLog.note("The recording is kept; its words are written the next time PARAGON can.")
                await showActivity(.init(stage: .nothing, words: Self.joined(why, "Your recording is kept. It is written and filed the next time PARAGON opens."), title: "", tasksFound: 0, length: length, intoToday: intoToday, kept: true),
                                   endAfter: 60)
                catchUpSoon()
                return .kept
            }
        }
        var thought = VoiceThought(transcript: said, recordedAt: startedAt, duration: duration)
        // Build 364: the key points stand in the note until the summary is there.
        thought.keyPoints = points
        // Round 352: the language it was spoken in, so a German "am 25." is read as the 25th.
        thought.language = locale.identifier
        // Round 350 (voice-words): the odd words put right, then the title, tags and ideas he said.
        thought.readWords(replacements: Self.savedWords(), linkTitles: AppModel.shared.voiceLinkTitles())
        let english = Self.wantsEnglish()
        thought.marks = markOffsets
        // Build 405: recorded from a calendar event: a meeting note whatever its length.
        thought.meeting = MeetingNow.shared.context
        // Build 425: why it ended by itself, in the note too.
        thought.remark = why
        guard !thought.isEmpty else {
            // Build 425: only a sound without any words goes; in doubt it stays, and is listed.
            if VoiceKeeping.saysNothing(said) || keptSound == nil { Self.forget(waiting) } else {
                await showActivity(.init(stage: .nothing, words: "No note was made. \(Self.whereKept)", title: "", tasksFound: 0, length: length, intoToday: intoToday, kept: true),
                                   endAfter: 60)
                return .kept
            }
            await showActivity(.init(stage: .nothing, words: soundProblem == nil ? "Nothing heard — nothing saved"
                                        : "The sound could not be kept and no words were heard. Is the \(Self.device) full?", title: "", tasksFound: 0, length: length, intoToday: intoToday),
                               endAfter: 60)
            return .nothingHeard
        }
        await showActivity(.init(stage: .writing, words: VoiceThought.liveTail(thought.transcript), title: "", tasksFound: 0, length: length, intoToday: intoToday,
                                 points: points))

        // The words are never kept waiting for the model: after 20 seconds (the phone may be
        // locked, and iOS slows the model down then) they are filed with the first words as
        // title, and the summary is added the next time PARAGON opens.
        var within: Double = Self.time(20)
        #if DEBUG
        // Test runs only: `-paragon-voice-late` makes the summary always come late.
        if ProcessInfo.processInfo.arguments.contains("-paragon-voice-late") { within = 0.01 }
        #endif
        Self.lastHeard = ([], [], [])
        #if os(iOS)
        VoiceLiveCenter.shared.spokenExtras = ([], [], [])
        #endif
        if thought.isMeeting {
            // Build 402: a meeting is read whole, in pieces; that rarely fits in 20 seconds, so
            // it is usually filed with its key points and written up the next time PARAGON opens.
            switch await Self.writeUpMeeting(thought.transcript, locale: locale, within: within, english: english) {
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
            // Build 405: a meeting from the calendar keeps the name it has there.
            if let name = thought.meeting?.name, !name.isEmpty { thought.title = name }
        } else {
        switch await Self.writeUp(thought.transcript, locale: locale, within: within, english: english) {
        case .done(let title, let summary, let tasks):
            #if os(iOS)
            VoiceLiveCenter.shared.spokenExtras = Self.lastHeard
            #endif
            thought.title = title
            thought.summary = summary
            // Build 357: only the tasks that come from what was said (the model once gave back a
            // line of its own instructions as a task).
            // Build 381: two things in one task become two tasks (VoiceItems.splitTasks).
            thought.tasks = VoiceItems.splitTasks(VoiceThought.heardTasks(tasks, transcript: thought.transcript,
                                                    sameLanguage: !english || locale.language.languageCode == .english))
            if VoiceChapters.isLong(duration: duration, transcript: thought.transcript) {
                thought.chapters = await Self.writeChapters(thought.transcript, locale: locale, english: english, within: Self.time(12))
            }
        case .late:
            thought.summaryPending = true
        case .none:
            break
        }
        }
        #if DEBUG && os(iOS)
        // Build 371, test runs only: the simulator has no model, so the demo brings a meeting
        // and a note of its own for the sorted list.
        if ProcessInfo.processInfo.arguments.contains("-paragon-voice-demo"),
           VoiceLiveCenter.shared.spokenExtras.meetings.isEmpty, VoiceLiveCenter.shared.spokenExtras.notes.isEmpty {
            VoiceLiveCenter.shared.spokenExtras = ([(what: "Dentist, Dr Lind", when: "Thursday at 10")],
                                                   ["Idea: a green roof on the shed"], ["Slept 2 hours extra this morning"])
        }
        #endif

        let model = AppModel.shared
        await model.vaultOnceOpen()
        // Build 405: a meeting whose name matches a project is filed there (not when he chose
        // today's note, and not when the project is gone meanwhile: then as before).
        let project: String? = intoToday ? nil : thought.meeting?.projectPath.flatMap { model.note(at: $0)?.relativePath }
        // Written in another language than he spoke: the sound stays, to be written later.
        let keepsSound = fellBack && keptSound != nil
        if let filed = model.fileVoiceThought(thought, into: place, today: day, project: project, saved: { path in
            // Build 425: noted before anything else, so a close right here files nothing twice.
            Self.update(waiting) {
                $0.words = thought.transcript
                $0.note = path
                if keepsSound { $0.state = .wordsFiled; $0.stateSince = Date() } else { $0.filedWhole = true }
            }
        }) {
            let title = filed.title
            // The note is saved: only now are the sound and the waiting entry let go (finding 1),
            // and since build 425 only when the note, read back, holds every word.
            if !keepsSound { Self.letGo(waiting, words: thought.transcript, note: filed.path) }
            MeetingNow.shared.filedInProject = project != nil
            if thought.summaryPending {
                Self.remember(LateSummary(path: filed.path, transcript: thought.transcript, locale: locale.identifier,
                                          day: intoToday ? day.description : nil, english: english,
                                          meeting: thought.isMeeting ? true : nil, project: project, recordedAt: thought.recordedAt))
            }
            let tasks = thought.finalTasks.count
            afterFiling(path: filed.path, title: title, thought: thought, day: day, locale: locale.identifier, project: project)
            // Build 375: the better speech model, now that nothing records.
            if let later = fetchAfterStop {
                fetchAfterStop = nil
                Task { @MainActor in
                    guard !VoiceRecorder.shared.isRecording else { return }
                    await Self.reserve(later)
                    let wanted = SpeechTranscriber(locale: later, transcriptionOptions: [], reportingOptions: [], attributeOptions: [])
                    if let install = try? await AssetInventory.assetInstallationRequest(supporting: [wanted]) {
                        try? await install.downloadAndInstall()
                        VoiceLog.note("Speech model: \(later.identifier) is now on this device for next time.")
                    }
                }
            }
            // Build 363: the saved card shows the summary (the last key points when it came
            // late) and stays for as long as iOS lets it, not three minutes ("make sure that the
            // live summary doesn't close").
            await showActivity(.init(stage: .saved, words: why ?? "", title: title, tasksFound: tasks, length: length, intoToday: intoToday,
                                     points: points, summary: Self.joined(why, VoiceLiveSummary.cardSummary(thought.summary))),
                               endAfter: VoiceLiveSummary.cardStays)
            return .saved(title: title, tasks: tasks)
        }
        // No notes folder open, or the note could not be written: the recording stays in the
        // list of waiting recordings with all its words, and is filed as a whole note the next
        // time PARAGON opens (until build 414 it became one line in the Inbox).
        Self.update(waiting) { $0.words = said; $0.wordsComplete = true }
        VoiceLog.note("The note could not be saved now. The recording waits and is filed the next time PARAGON opens.")
        await showActivity(.init(stage: .nothing, words: Self.joined(why, "Your recording is kept. It is filed the next time PARAGON opens your notes."), title: "", tasksFound: 0, length: length, intoToday: intoToday, kept: true),
                           endAfter: VoiceLiveSummary.cardStays)
        catchUpSoon()
        return .kept
    }

    /// This recording as an entry of the waiting list.
    private func entry(words: String?, duration: TimeInterval = 0) -> KeptSound {
        var made = KeptSound(file: sound?.url.lastPathComponent ?? "", recordedAt: startedAt, duration: duration,
                  locale: locale.identifier, day: intoToday ? DateOnly.today().description : nil,
                  words: words, wordsComplete: false, marks: markOffsets, keyPoints: livePoints,
                  english: Self.wantsEnglish(), meeting: MeetingNow.shared.context, state: .waiting)
        // Standing still for the microphone: if PARAGON is closed now, it ended here.
        made.remark = endedWhy ?? (pausedBySystem ? VoiceInterruption.endedWords : nil)
        return made
    }

    /// The recording goes on: its waiting entry no longer says that it ended early.
    private func saveEntry() {
        let now = entry(words: transcript, duration: elapsed)
        Self.update(now) { $0 = now }
    }

    /// Why it ended, before what happens now.
    private static func joined(_ why: String?, _ words: String) -> String {
        [why ?? "", words].filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// The seconds a step after Stop may take: in the background never more than iOS leaves
    /// (about half a minute in all), so the note is saved before the time is up.
    private static func time(_ wanted: Double) -> Double {
        #if os(iOS)
        guard UIApplication.shared.applicationState == .background else { return wanted }
        return min(wanted, max(1, UIApplication.shared.backgroundTimeRemaining - 8))
        #else
        return wanted
        #endif
    }

    /// Recordings for Settings › Voice: not the one running now.
    static var waitingRecordings: [KeptSound] {
        let me = VoiceRecorder.shared
        return keptSounds.filter { !((me.isRecording || me.isWriting) && $0.recordedAt == me.startedAt) }
    }

    private func startHeartbeat() {
        heartbeat?.cancel()
        heartbeat = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(60))
                guard let self, !Task.isCancelled, self.isRecording else { return }
                let now = self.entry(words: self.transcript, duration: self.elapsed)
                Self.update(now) { $0 = now }
                // Neither words nor sound any more: say so now, not after he has talked on.
                if self.speechFailed || self.speechDied, let why = self.sound?.failed {
                    VoiceLog.note("Neither the words nor the sound can be kept: \(why). Stopped.")
                    self.endedWhy = VoiceKeeping.noRoomWords
                    Task { @MainActor in
                        _ = await self.stopAndFile()
                        AppModel.shared.flash("The recording was stopped: its sound could not be kept. Is the \(Self.device) full?", seconds: 8)
                    }
                    return
                }
                guard !self.isPaused else { continue }
                let words = VoiceThought.liveTail(self.transcript)
                let none = self.speechFailed || self.speechDied ? "Recording. Your words are written after Stop." : "Listening…"
                await self.showActivity(self.listeningState(words.isEmpty ? none : words))
            }
        }
    }

    /// Build 415: with PARAGON in front nothing else asks for a waiting recording again (that
    /// happens when it comes to the front), so it is asked for here, once this stop is over.
    private func catchUpSoon() {
        guard Self.onScreen else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            await VoiceRecorder.shared.finishLateSummaries()
        }
    }

    #if os(iOS)
    /// Build 415 (finding 45): Lock Screen cards that still run although nothing is recording —
    /// left by a PARAGON that was closed. A "Saved" card has ended already and stays.
    func clearLeftOverCards(saying words: String? = nil) async {
        guard !isRecording, !isWriting, !isStarting else { return }
        for old in Activity<VoiceActivityAttributes>.activities where old.activityState == .active || old.activityState == .stale {
            if let words {
                let state = VoiceCardState(stage: .nothing, words: words, title: "", tasksFound: 0, length: "", kept: true)
                await old.end(ActivityContent(state: state, staleDate: nil), dismissalPolicy: .after(Date().addingTimeInterval(600)))
            } else {
                await old.end(nil, dismissalPolicy: .immediate)
            }
        }
    }
    #else
    func clearLeftOverCards(saying words: String? = nil) async {}
    #endif

    /// Build 357: iOS can take the microphone away (a call, Siri, another app that records), and
    /// a changed microphone (AirPods in or out) stops the engine. Build 415 (audit finding 2):
    /// the recorder acts on it (`VoiceInterruption`) instead of only noting it while the card
    /// went on saying "Listening".
    private func watchTheSound(_ engine: AVAudioEngine) {
        let centre = NotificationCenter.default
        for watcher in soundWatch { centre.removeObserver(watcher) }
        soundWatch = [
            centre.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { _ in
                Task { @MainActor in VoiceRecorder.shared.microphone(.soundChanged) }
            }
        ]
        #if os(iOS)
        soundWatch.append(
            centre.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { note in
                let kind = (note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt)
                    .flatMap { AVAudioSession.InterruptionType(rawValue: $0) }
                Task { @MainActor in VoiceRecorder.shared.microphone(kind == .began ? .taken : .givenBack) }
            })
        soundWatch.append(
            centre.addObserver(forName: AVAudioSession.mediaServicesWereResetNotification, object: nil, queue: .main) { _ in
                Task { @MainActor in VoiceRecorder.shared.microphone(.givenBack) }
            })
        #endif
    }

    /// One thing that happened to the microphone while recording, and what follows from it.
    private func microphone(_ event: VoiceInterruption.Event) {
        guard isRecording, !isWriting, engine != nil else { return }
        switch event {
        case .taken:
            microphoneAway = true
            VoiceLog.note("Microphone: iOS took it away (a call, Siri or another app).")
        case .givenBack:
            microphoneAway = false
            VoiceLog.note("Microphone: iOS gave it back.")
        case .soundChanged:
            // A change the engine survived needs nothing.
            if engine?.isRunning == true, !isPaused { return }
            VoiceLog.note("Microphone: the sound set-up changed.")
            // A microphone that keeps changing (a loose plug) must not restart for ever.
            let now = Date()
            restartedAt = restartedAt.filter { now.timeIntervalSince($0) < 30 } + [now]
        case .restartFailed:
            restartFailures += 1
        case .restartWorked:
            restartFailures = 0
            microphoneAway = false
        }
        let byHim = isPaused && !pausedBySystem
        let givesUp = event == .soundChanged && restartedAt.count > 10 && !byHim
        switch givesUp ? .stopAndFile : VoiceInterruption.step(for: event, away: microphoneAway, failures: restartFailures,
                                                               pausedByHim: byHim, outOfSight: Self.outOfSight) {
        case .wait:
            letGoOfRestart()
            standStill(VoiceInterruption.awayWords)
        case .restart:
            standStill(VoiceInterruption.comingBackWords)
            holdForRestart()
            // A moment for the new microphone to settle (AirPods send several changes in a row).
            restartMicrophone(after: 0.4)
        case .retry(let seconds):
            restartMicrophone(after: seconds)
        case .listen:
            letGoOfRestart()
            goOnAfterStandingStill()
        case .waitUntilOpen:
            // Build 425: everything so far is on the device; opening PARAGON tries again
            // (`lookAtMicrophone`), and the card says that nothing is recorded now.
            VoiceLog.note("Microphone: iOS does not start it with PARAGON out of sight. Waiting until PARAGON is opened.")
            // The time asked of iOS is given back only once the card is sent.
            let shown = standStill(VoiceInterruption.openWords)
            let now = entry(words: transcript, duration: elapsed)
            Self.update(now) { $0 = now }
            let mine = round
            Task { @MainActor in
                await shown.value
                // Opened meanwhile: a new try may need the time.
                guard self.round == mine, self.pausedBySystem, Self.outOfSight else { return }
                self.letGoOfRestart()
            }
        case .stopAndFile:
            endedWhy = VoiceInterruption.endedWords
            VoiceLog.note("Microphone: it did not come back. The recording is stopped and filed.")
            restarting = nil
            Task { @MainActor in
                let outcome = await self.stopAndFile()
                switch outcome {
                case .saved, .kept: AppModel.shared.flash(VoiceInterruption.stoppedWords, seconds: 8)
                case .nothingHeard, .notRecording: break
                }
            }
        case .nothing:
            break
        }
    }

    /// The microphone is away: the clock stands still and the card says why.
    @discardableResult
    private func standStill(_ words: String) -> Task<Void, Never> {
        if !isPaused {
            pausedAt = Date()
            isPaused = true
            pausedBySystem = true
        }
        return Task { await showActivity(listeningState(words)) }
    }

    /// iOS may put PARAGON to sleep between two tries: this asks for the seconds they need.
    private func holdForRestart() {
        #if os(iOS)
        guard restartAwake == .invalid else { return }
        restartAwake = UIApplication.shared.beginBackgroundTask(withName: "Microphone") {
            MainActor.assumeIsolated { VoiceRecorder.shared.letGoOfRestart() }
        }
        #endif
    }

    private func letGoOfRestart() {
        #if os(iOS)
        guard restartAwake != .invalid else { return }
        UIApplication.shared.endBackgroundTask(restartAwake)
        restartAwake = .invalid
        #endif
    }

    private func restartMicrophone(after seconds: Double) {
        restarting?.cancel()
        restarting = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard let self, !Task.isCancelled, self.isRecording, self.pausedBySystem else { return }
            do {
                try self.startAgain()
                self.microphone(.restartWorked)
            } catch {
                VoiceLog.note("Microphone: could not start again: \(error.localizedDescription)")
                self.microphone(.restartFailed)
            }
        }
    }

    /// The microphone once more, into the same words and the same kept sound.
    private func startAgain() throws {
        guard let raw, let sound else { throw Problem.noMicrophone }
        if let old = engine {
            old.inputNode.removeTap(onBus: 0)
            old.stop()
        }
        #if os(iOS)
        // The set-up too: iOS forgets it when its sound service starts anew.
        try switchSoundOn()
        #endif
        try startEngine(into: raw, keeper: sound)
    }

    private func goOnAfterStandingStill() {
        guard isPaused, pausedBySystem else { return }
        if let pausedAt { pausedTotal += Date().timeIntervalSince(pausedAt) }
        pausedAt = nil
        isPaused = false
        pausedBySystem = false
        saveEntry()
        VoiceLog.note("Microphone: listening again.")
        Self.tap(.medium)
        let words = VoiceThought.liveTail(transcript)
        Task { await showActivity(listeningState(words.isEmpty ? "Listening…" : words)) }
    }

    /// PARAGON is in the background, where iOS may refuse to start the microphone.
    private static var outOfSight: Bool {
        #if os(iOS)
        return UIApplication.shared.applicationState == .background
        #else
        return false
        #endif
    }

    /// PARAGON came to the front: iOS does not always say that a call is over, so a recording
    /// that stands still for the microphone tries again now. When a call still has it, the try
    /// fails and the recording goes on waiting.
    func lookAtMicrophone() {
        guard isRecording, pausedBySystem else { return }
        // Build 425: after an hour it is ended and filed; a microphone must not start then.
        if let since = pausedAt, Date().timeIntervalSince(since) > VoiceKeeping.longestStandstill {
            endedWhy = VoiceInterruption.endedWords
            Task { @MainActor in _ = await self.stopAndFile() }
            return
        }
        restartFailures = 0
        restartMicrophone(after: 0.4)
    }

    private func tearDown() async {
        for watcher in soundWatch { NotificationCenter.default.removeObserver(watcher) }
        soundWatch = []
        if let engine {
            engine.inputNode.removeTap(onBus: 0)
            engine.stop()
        }
        engine = nil
        // Build 360: the sound is handed back. Other sound (music, a podcast) was turned down
        // while recording (`.duckOthers`) and stayed down until something else took over; and
        // iOS 27 stops an app whose recording action ends with the microphone still switched on
        // and no Lock Screen card.
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        #endif
        // Build 353: no more sound; let the set-up and the pump hand over what they have.
        raw?.finish()
        raw = nil
        if let waiting = preparing {
            // Build 415 (finding 9): each wait that runs out means the words may be cut short.
            let done = await VoiceRace.first(within: 8, otherwise: false) { @MainActor () async -> Bool in
                await waiting.value
                return true
            }
            if !done {
                wordsCutShort = true
                // The set-up ends later: it must not reach into the next recording.
                round += 1
                waiting.cancel()
            }
        }
        preparing = nil
        if let feeding = pump {
            let done = await VoiceRace.first(within: 4, otherwise: false) { @MainActor () async -> Bool in
                await feeding.value
                return true
            }
            if !done { wordsCutShort = true }
            feeding.cancel()
        }
        pump = nil
        input?.finish()
        input = nil
        // Build 353: each wait here has a limit, so a stop can never hang the recorder.
        if let analyzer {
            let done = await VoiceRace.first(within: 6, otherwise: false) { @MainActor () async -> Bool in
                do {
                    try await analyzer.finalizeAndFinishThroughEndOfInput()
                    return true
                } catch {
                    return false
                }
            }
            if !done { wordsCutShort = true }
        }
        analyzer = nil
        if let pending = results {
            let done = await VoiceRace.first(within: 3, otherwise: false) { @MainActor () async -> Bool in
                await pending.value
                return true
            }
            if !done { wordsCutShort = true }
            pending.cancel()
        }
        results = nil
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        #endif
    }

    // MARK: Lock Screen

    private func showWords() {
        guard isRecording, !isPaused, Date().timeIntervalSince(lastShown) >= 1 else { return }
        lastShown = Date()
        let words = VoiceThought.liveTail(transcript)
        #if os(iOS)
        // Build 366: the live page shows a longer run of what was said than the card can.
        VoiceLiveCenter.shared.hear(VoiceThought.liveTail(transcript, limit: VoiceLivePage.lettersShown))
        #endif
        Task { await showActivity(listeningState(words.isEmpty ? "Listening…" : words)) }
    }

    /// Round 350: the Lock Screen card while recording, with the pause and the marks it holds.
    private func listeningState(_ words: String) -> VoiceCardState {
        // Build 415 (finding 45): counted again only when a sentence was added, not each second.
        if heardTasksAt != finished.count {
            heardTasksAt = finished.count
            heardTasks = VoiceThought.spokenTasks(in: finished).count
        }
        var state = VoiceCardState.listening(words, intoToday: intoToday, heard: heardTasks,
                                             length: isPaused ? VoiceThought.clock(elapsed) : "", paused: isPaused,
                                             pausedSeconds: pausedTotal, marks: markOffsets.count, points: livePoints)
        state.language = spokenLanguage
        return state
    }

    // MARK: Key points while he speaks (build 363)

    private func resetKeyPoints() {
        keyPointsTask?.cancel()
        keyPointsTask = nil
        livePoints = []
        keyPointsAskedAt = nil
        keyPointsAskedAtWords = nil
        keyPointsFailures = 0
        keyPointsOff = false
        keyPointsFailureLogged = false
    }

    /// Settings › Voice › Key points while you speak. On until he turns it off.
    static func wantsKeyPoints() -> Bool {
        UserDefaults.standard.object(forKey: VoiceSettings.keyPointsKey) as? Bool ?? true
    }

    /// Called with every new word: asks Apple's on-device model for the key points when
    /// `VoiceLiveSummary.isDue` says so. One ask at a time. The card never waits for it and
    /// never depends on it: iOS slows the model down, or refuses it, while PARAGON is in the
    /// background or the phone is locked, and then the card shows the words as before.
    private func considerKeyPoints() {
        guard isRecording, !isPaused, !keyPointsOff else { return }
        if keyPointsTask != nil, let asked = keyPointsAskedAt,
           Date().timeIntervalSince(asked) > VoiceLiveSummary.tooLong {
            keyPointsTask?.cancel()
            keyPointsTask = nil
            noteKeyPointsFailure("no answer after \(Int(VoiceLiveSummary.tooLong)) seconds")
        }
        let said = transcript
        let words = VoiceLiveSummary.wordCount(said)
        guard VoiceLiveSummary.isDue(words: words, askedAtWords: keyPointsAskedAtWords,
                                     sinceAsk: keyPointsAskedAt.map { Date().timeIntervalSince($0) },
                                     busy: keyPointsTask != nil, failures: keyPointsFailures) else { return }
        guard Self.wantsKeyPoints() else {
            keyPointsOff = true
            return
        }
        let english = Self.wantsEnglish()
        let model = SystemLanguageModel.default
        guard model.availability == .available, model.supportsLocale(locale),
              !english || model.supportsLocale(Locale(identifier: "en-US")) else {
            keyPointsOff = true
            VoiceLog.note("Key points: Apple Intelligence is not available, so the card shows your words only.")
            return
        }
        keyPointsAskedAt = Date()
        keyPointsAskedAtWords = words
        keyPointsRound += 1
        let round = keyPointsRound
        let text = VoiceLiveSummary.textToSumUp(said)
        let spokenIn = locale.identifier
        keyPointsTask = Task { @MainActor [weak self] in
            let answer = await Self.askKeyPoints(text, english: english, spokenIn: spokenIn)
            // An ask that was dropped (too long, or Stop) or overtaken changes nothing.
            guard let self, self.keyPointsRound == round, !Task.isCancelled else { return }
            self.keyPointsTask = nil
            guard self.isRecording else { return }
            switch answer {
            case .points(let raw):
                let points = VoiceLiveSummary.points(raw)
                guard !points.isEmpty else {
                    self.noteKeyPointsFailure("it gave no points")
                    return
                }
                self.keyPointsFailures = 0
                if self.livePoints.isEmpty { VoiceLog.note("Key points: shown after \(words) words.") }
                self.livePoints = points
                let tail = VoiceThought.liveTail(self.transcript)
                await self.showActivity(self.listeningState(tail.isEmpty ? (self.isPaused ? "Paused" : "Listening…") : tail))
            case .failed(let why):
                self.noteKeyPointsFailure(why)
            }
        }
    }

    /// The last presses say once per recording why no key points came, and when it gave up.
    private func noteKeyPointsFailure(_ why: String) {
        keyPointsFailures += 1
        if !keyPointsFailureLogged {
            keyPointsFailureLogged = true
            VoiceLog.note("Key points: the iPhone did not answer (\(why)).")
        }
        if keyPointsFailures == VoiceLiveSummary.mostFailures {
            VoiceLog.note("Key points: stopped asking after \(VoiceLiveSummary.mostFailures) tries without an answer.")
        }
    }

    @Generable
    struct KeyPoints {
        @Guide(description: "The main points said so far, the most important first. Each is a headline of three to seven words, not a whole sentence, in the language the note is spoken in.",
               .maximumCount(3))
        var points: [String]
    }

    enum KeyPointsAnswer {
        case points([String])
        case failed(String)
    }

    private static func askKeyPoints(_ text: String, english: Bool, spokenIn: String) async -> KeyPointsAnswer {
        let language = VoiceWords.answerLanguageLine(spokenIn: spokenIn, english: english)
        let session = LanguageModelSession(instructions: """
            You list the main points of a spoken note that is still being recorded. \
            Write each point as a short headline in your own few words; do not copy whole sentences. \
            Use only what was said. Never add anything that was not said. \(language)
            """)
        do {
            let answer = try await session.respond(to: "The spoken note so far:\n\(text)", generating: KeyPoints.self)
            return .points(answer.content.points)
        } catch {
            return .failed(error.localizedDescription)
        }
    }

    /// How long it has been recording, without the pauses.
    private var elapsed: TimeInterval {
        (pausedAt ?? Date()).timeIntervalSince(startedAt) - pausedTotal
    }

    /// **Pause** and **Go on** are one button on the Lock Screen.
    func togglePause() async {
        if isPaused { await resume() } else { await pause() }
    }

    /// Round 350: **Pause**. The microphone rests and the clock stops; the speech session stays
    /// open, so **Go on** continues into the same note.
    func pause() async {
        guard isRecording, !isPaused, let engine else { return }
        engine.pause()
        pausedAt = Date()
        isPaused = true
        Self.tap(.light)
        let words = VoiceThought.liveTail(transcript)
        await showActivity(listeningState(words.isEmpty ? "Paused" : words))
    }

    /// Round 350: **Go on**. The time spent paused is not counted.
    func resume() async {
        guard isRecording, isPaused, engine != nil else { return }
        restarting?.cancel()
        restarting = nil
        do {
            // Build 415: a new start, not only `engine.start()`: after a call, or with another
            // microphone, the old engine cannot go on.
            try startAgain()
            microphoneAway = false
            restartFailures = 0
            pausedBySystem = false
        } catch {
            VoiceLog.note("Go on: the microphone could not start: \(error.localizedDescription)")
            // The microphone would not start again: stay paused, and say so.
            await showActivity(listeningState("Could not go on. Stop keeps what you said."))
            return
        }
        if let pausedAt { pausedTotal += Date().timeIntervalSince(pausedAt) }
        pausedAt = nil
        isPaused = false
        saveEntry()
        Self.tap(.medium)
        let words = VoiceThought.liveTail(transcript)
        await showActivity(listeningState(words.isEmpty ? "Listening…" : words))
    }

    /// Round 350: **Mark**. The sentence being said now is kept in bold in the note.
    func mark() async {
        guard isRecording else { return }
        markOffsets.append(VoiceThought.clean(transcript).count)
        Self.tap(.medium)
        let words = VoiceThought.liveTail(transcript)
        await showActivity(listeningState(words.isEmpty ? "Listening…" : words))
    }

    // MARK: Getting ready (build 353)

    /// The microphone question can only be shown while PARAGON is on screen. From the Action
    /// Button (PARAGON in the background) the question never appears and the press waited until
    /// iOS stopped it ("timeout"), so there it fails at once with words that say what to do.
    private func askForMicrophoneIfItCanBeAsked() async throws {
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            return
        case .denied:
            throw Problem.microphoneRefused
        default:
            guard Self.onScreen else { throw Problem.microphoneNotAskedYet }
            guard await AVAudioApplication.requestRecordPermission() else { throw Problem.microphoneRefused }
        }
    }

    /// The speech model for the chosen language, or nil when the phone has none for it.
    private func chosenTranscriber() async -> (any SpeechModule)? {
        await chosenTranscriberAndLocale()?.transcriber
    }

    /// **Build 371, found on the simulator before he tried it:** Apple's speech model must be
    /// reserved for a language before PARAGON may ask about it or download it ("… is not
    /// subscribed to transcription.en"). Build 370 moved English from en-SG to en-US, a language
    /// his phone had never reserved. Reserved here before every use; when the phone's limit of
    /// reserved languages is reached, one PARAGON no longer uses is let go first.
    static func reserve(_ locale: Locale, keeping inUse: Locale? = nil) async {
        let reserved = await AssetInventory.reservedLocales
        let id = locale.identifier(.bcp47).lowercased()
        if reserved.contains(where: { $0.identifier(.bcp47).lowercased() == id }) { return }
        let keep = inUse?.identifier(.bcp47).lowercased()
        // Build 375 (review): never the language of a recording that runs, and never English or
        // Swedish when the other one is wanted (he speaks both).
        if reserved.count >= AssetInventory.maximumReservedLocales,
           let spare = reserved.first(where: {
               let other = $0.identifier(.bcp47).lowercased()
               let code = $0.language.languageCode?.identifier ?? ""
               return other != id && other != keep && code != "en" && code != "sv"
           }) ?? reserved.first(where: {
               let other = $0.identifier(.bcp47).lowercased()
               return other != id && other != keep
           }) {
            _ = await AssetInventory.release(reservedLocale: spare)
            VoiceLog.note("Speech model: let go of \(spare.identifier) to make room.")
        }
        do {
            let ok = try await AssetInventory.reserve(locale: locale)
            let now = await AssetInventory.reservedLocales.map(\.identifier).joined(separator: ", ")
            VoiceLog.note("Speech model: reserved \(locale.identifier): \(ok ? "yes" : "no") (now: \(now)).")
        } catch {
            VoiceLog.note("Speech model: could not reserve \(locale.identifier): \(error.localizedDescription)")
        }
    }

    /// Build 386: what listens — Apple's speech model, or (for a language the speech model does
    /// not offer on this phone, as Swedish on his) Apple's older dictation model. Both give
    /// words and "final or not" through `texts()`.
    struct SpeechPick {
        let transcriber: any SpeechModule
        let locale: Locale
        let isDictation: Bool
        /// Build 415 (finding 28): the language he chose, when this device cannot write it and
        /// another one listens instead. Whoever records with it says so on the card.
        var insteadOf: String? = nil
        let texts: () -> AsyncThrowingStream<(text: String, isFinal: Bool), Error>
    }

    private func chosenTranscriberAndLocale() async -> SpeechPick? {
        let chosen = UserDefaults.standard.string(forKey: Self.languageKey) ?? ""
        // Build 370: the exact language, then its main model, then en-US — never Apple's
        // "nearest" (English, Sweden came back as English, Singapore). `VoiceWords`, tested.
        let supported = await SpeechTranscriber.supportedLocales
        let installed = await SpeechTranscriber.installedLocales
        let candidates = VoiceWords.speechLocaleCandidates(chosen: chosen, phone: Locale.current.identifier)
        func find(_ id: String, in list: [Locale]) -> Locale? {
            list.first { $0.identifier(.bcp47).lowercased() == id.lowercased() }
        }
        var match: Locale?
        for id in candidates {
            if let hit = find(id, in: supported) { match = hit; break }
        }
        // Build 371 (checked on the simulator before he tried): a press must never wait for a
        // download. When the best model is not on the device yet, a model of the same language
        // that is already there records this time, and the best one is fetched for next time.
        if let best = match, find(best.identifier(.bcp47), in: installed) == nil {
            let language = best.language.languageCode
            if let here = installed.first(where: { $0.language.languageCode == language }) {
                VoiceLog.note("Speech model: \(best.identifier) is not here yet; recording with \(here.identifier), fetching \(best.identifier) after Stop.")
                fetchAfterStop = best
                match = here
            }
        }
        let phone = Locale.current.identifier
        let wantedID = VoiceWords.wantedSpeechLocale(chosen: chosen, phone: phone)
        let wanted = Locale(identifier: wantedID)
        // Build 415 (finding 28): Apple's "nearest" is taken only when it is the same language.
        if match == nil, let near = await SpeechTranscriber.supportedLocale(equivalentTo: wanted),
           VoiceWords.sameLanguage(near.identifier, wantedID) {
            match = near
        }
        if let found = match { return Self.speechPick(found) }
        // Build 386: no speech model for this language — its dictation model (Swedish on his iPhone).
        if let pick = await Self.dictationPick(for: wanted) { return pick }
        // Neither: English listens, and the card says so.
        guard let last = VoiceWords.speechLastResort(chosen: chosen, phone: phone),
              let english = find(last, in: supported) else { return nil }
        VoiceLog.note("Speech model: none for \(wantedID); \(last) is used instead.")
        var pick = Self.speechPick(english)
        pick.insteadOf = wantedID
        return pick
    }

    private static func speechPick(_ found: Locale) -> SpeechPick {
        let transcriber = SpeechTranscriber(locale: found, transcriptionOptions: [],
                                            reportingOptions: [.volatileResults], attributeOptions: [])
        return SpeechPick(transcriber: transcriber, locale: found, isDictation: false) {
            AsyncThrowingStream { continuation in
                let task = Task {
                    do {
                        for try await result in transcriber.results {
                            continuation.yield((String(result.text.characters), result.isFinal))
                        }
                        continuation.finish()
                    } catch { continuation.finish(throwing: error) }
                }
                continuation.onTermination = { _ in task.cancel() }
            }
        }
    }

    /// Build 386: the dictation model for a language (Swedish on his iPhone: Apple's speech
    /// model does not offer sv-SE there, but its dictation model does).
    static func dictationPick(for wanted: Locale) async -> SpeechPick? {
        guard let found = await DictationTranscriber.supportedLocale(equivalentTo: wanted),
              VoiceWords.sameLanguage(found.identifier, wanted.identifier) else {
            VoiceLog.note("Dictation model: none for \(wanted.identifier).")
            return nil
        }
        VoiceLog.note("Dictation model: using \(found.identifier) (the speech model does not offer it).")
        let transcriber = DictationTranscriber(locale: found, contentHints: [], transcriptionOptions: [],
                                               reportingOptions: [.volatileResults], attributeOptions: [])
        return SpeechPick(transcriber: transcriber, locale: found, isDictation: true) {
            AsyncThrowingStream { continuation in
                let task = Task {
                    do {
                        for try await result in transcriber.results {
                            continuation.yield((String(result.text.characters), result.isFinal))
                        }
                        continuation.finish()
                    } catch { continuation.finish(throwing: error) }
                }
                continuation.onTermination = { _ in task.cancel() }
            }
        }
    }

    /// What Settings › Voice shows: is the microphone allowed, and is the speech model here.
    /// Changes nothing.
    func readiness() async -> VoiceReadiness {
        var found = VoiceReadiness()
        switch AVAudioApplication.shared.recordPermission {
        case .granted: found.microphone = "Allowed"; found.microphoneOK = true
        case .denied:
            #if os(iOS)
            found.microphone = "Not allowed. Turn it on in the Settings app › Apps › PARAGON › Microphone."
            #else
            found.microphone = "Not allowed. Turn it on in System Settings › Privacy & Security › Microphone."
            #endif
        default: found.microphone = "Not asked yet"
        }
        // Build 354: without Live Activities iOS stops a recording that PARAGON is not on screen for.
        #if os(iOS)
        if ActivityAuthorizationInfo().areActivitiesEnabled {
            found.liveActivities = "On"
            found.liveActivitiesOK = true
        } else {
            found.liveActivities = "Off. Turn them on in the Settings app › Apps › PARAGON › Live Activities."
        }
        #else
        // The Mac has no Lock Screen card; its own small card needs no permission.
        found.liveActivities = "Not needed on the Mac"
        found.liveActivitiesOK = true
        #endif
        guard let chosen = await chosenTranscriberAndLocale() else {
            found.model = "This \(Self.device) cannot turn speech into text in the chosen language."
            return found
        }
        let transcriber = chosen.transcriber
        await Self.reserve(chosen.locale)
        do {
            if try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) == nil {
                found.model = "Ready"
                found.modelOK = true
            } else {
                found.model = "Not on this \(Self.device) yet"
            }
        } catch {
            found.model = "Could not be checked: \(error.localizedDescription)"
        }
        // Build 415 (finding 28): never "Ready" for a language that is not the one he chose.
        if let wanted = chosen.insteadOf {
            found.model = VoiceWords.fallbackWords(wanted: wanted, used: chosen.locale.identifier, device: Self.device)
            found.modelOK = false
        }
        // Build 373: both languages he speaks, and the calendar for meetings.
        let installed = (await SpeechTranscriber.installedLocales + DictationTranscriber.installedLocales)
            .map { $0.language.languageCode?.identifier ?? "" }
        let english = installed.contains("en"), swedish = installed.contains("sv")
        found.languages = "English \(english ? "ready" : "missing") · Swedish \(swedish ? "ready" : "missing")"
        found.languagesOK = english && swedish
        #if os(iOS)
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess: found.calendar = "Allowed"; found.calendarOK = true
        case .denied, .restricted, .writeOnly:
            found.calendar = "Not allowed. Turn it on in the Settings app › Apps › PARAGON › Calendars."
        default: found.calendar = "Not asked yet"
        }
        #else
        found.calendar = "Not needed on the Mac"
        found.calendarOK = true
        #endif
        return found
    }

    /// **Get ready** in Settings › Voice, pressed while PARAGON is on screen: asks for the
    /// microphone (the question can show here) and downloads the speech model. Returns words
    /// for the line under the button.
    func prepare() async -> String {
        do {
            try await askForMicrophoneIfItCanBeAsked()
        } catch {
            return error.localizedDescription
        }
        guard let chosen = await chosenTranscriberAndLocale() else { return Problem.noSpeechModel.localizedDescription }
        let transcriber = chosen.transcriber
        await Self.reserve(chosen.locale)
        #if os(iOS)
        // Build 373: meetings heard go to the calendar; the question can show here.
        _ = await AppModel.shared.calendarStore.requestAccess()
        #endif
        do {
            if let install = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
                try await install.downloadAndInstall()
            }
            // Build 373: he speaks English or Swedish — both main models are fetched, so a
            // change of language in Settings › Voice never waits for a download.
            // Build 381 (his video: "Swedish missing" stayed after Get ready, beside "Ready"):
            // each language on its own, every step written to the press log, and the answer
            // names what is still missing instead of saying "Ready".
            var missing: [String] = []
            for (id, name) in [("en-US", "English"), ("sv-SE", "Swedish")] {
                // Build 386: a language the speech model does not offer is fetched as the
                // dictation model (Swedish on his iPhone).
                let near = await SpeechTranscriber.supportedLocale(equivalentTo: Locale(identifier: id))
                let speech = near.flatMap { VoiceWords.sameLanguage($0.identifier, id) ? $0 : nil }
                let dictation = speech == nil ? await DictationTranscriber.supportedLocale(equivalentTo: Locale(identifier: id)) : nil
                guard let supported = speech ?? dictation else {
                    VoiceLog.note("Get ready: \(name) is not offered by Apple on this device.")
                    missing.append("\(name) (not offered)")
                    continue
                }
                await Self.reserve(supported, keeping: chosen.locale)
                let other: any SpeechModule = speech != nil
                    ? SpeechTranscriber(locale: supported, transcriptionOptions: [], reportingOptions: [], attributeOptions: [])
                    : DictationTranscriber(locale: supported, contentHints: [], transcriptionOptions: [], reportingOptions: [], attributeOptions: [])
                do {
                    if let install = try await AssetInventory.assetInstallationRequest(supporting: [other]) {
                        VoiceLog.note("Get ready: fetching \(supported.identifier).")
                        try await install.downloadAndInstall()
                    }
                } catch {
                    VoiceLog.note("Get ready: \(supported.identifier) failed: \(error.localizedDescription)")
                    missing.append("\(name) (\(error.localizedDescription))")
                    continue
                }
                let here = (await SpeechTranscriber.installedLocales + DictationTranscriber.installedLocales)
                    .contains { $0.language.languageCode == supported.language.languageCode }
                VoiceLog.note("Get ready: \(name) \(here ? "is on this device" : "is still not on this device").")
                if !here { missing.append(name) }
            }
            if !missing.isEmpty {
                return "Not ready yet: \(missing.joined(separator: ", ")) is missing. Try Get ready again on Wi-Fi; the press log says why."
            }
            if let wanted = chosen.insteadOf {
                return VoiceWords.fallbackWords(wanted: wanted, used: chosen.locale.identifier, device: Self.device)
            }
            #if os(iOS)
            return "Ready. Press the Action Button to record a thought."
            #else
            return "Ready. Choose Record a Thought in the File menu or in PARAGON's menu bar window."
            #endif
        } catch {
            return "The speech model could not be downloaded: \(error.localizedDescription) Try again with Wi-Fi."
        }
    }

    private func showActivity(_ state: VoiceCardState, endAfter: TimeInterval? = nil) async {
        #if os(macOS)
        // Build 365: the Mac's small floating card shows the same state.
        VoiceCardCenter.shared.show(state, startedAt: startedAt, closes: endAfter != nil)
        #else
        // Build 366: the live page inside PARAGON shows the same state, large.
        VoiceLiveCenter.shared.show(state, startedAt: startedAt)
        // Build 405: the Lock Screen card names the meeting's project, like the page does.
        var state = state
        state.project = MeetingNow.shared.projectTitle(saved: state.stage == .saved)
        // Build 415 (finding 45): a card nobody updates any more (PARAGON was closed) says so
        // instead of counting on for ever.
        let runs = state.stage == .listening || state.stage == .preparing || state.stage == .writing
        // The heartbeat renews it each minute; paused, iOS may put PARAGON to sleep, so no date then.
        let stale: Date? = runs && !state.paused ? Date().addingTimeInterval(240) : nil
        let content = ActivityContent(state: state, staleDate: stale)
        if activity == nil || activity?.attributes.startedAt != startedAt {
            for old in Activity<VoiceActivityAttributes>.activities { await old.end(nil, dismissalPolicy: .immediate) }
            activity = nil
            if ActivityAuthorizationInfo().areActivitiesEnabled {
                do {
                    activity = try Activity.request(attributes: VoiceActivityAttributes(startedAt: startedAt), content: content, pushType: nil)
                    activityProblem = ""
                } catch {
                    activityProblem = "iOS refused it: \(error.localizedDescription)."
                }
            } else {
                activityProblem = "Live Activities are turned off for PARAGON."
            }
        } else {
            await activity?.update(content)
        }
        if let endAfter {
            await activity?.end(content, dismissalPolicy: .after(Date().addingTimeInterval(endAfter)))
            activity = nil
        }
        #endif
    }

    #if DEBUG
    /// Test runs only (`-paragon-voice-demo`): the Lock Screen card listening to sample words for
    /// 20 seconds, then the real write-up and filing into the test vault.
    func demo() async {
        let words = "The drawer in the hall needs new screws, so I should order them tonight. And I must call Anna about Saturday, whether we go to the lake or stay home. Task: water the plants."
        #if os(iOS)
        let awake = UIApplication.shared.beginBackgroundTask(withName: "Voice demo")
        defer { UIApplication.shared.endBackgroundTask(awake) }
        #endif
        startedAt = Date()
        isRecording = true
        keepAwake(true)
        // `-paragon-voice-today`: the recording meant for today's note (Inbox as second button).
        place = ProcessInfo.processInfo.arguments.contains("-paragon-voice-today") ? .today : .inbox
        resetKeyPoints()
        finished = words
        // Build 405: `-paragon-meeting-demo` — the same demo as a meeting from the calendar (pictures).
        if ProcessInfo.processInfo.arguments.contains("-paragon-meeting-demo") {
            MeetingNow.shared.context = MeetingContext(
                name: "Garden shed planning", people: ["Anna Berg", "Lars Ek"],
                brief: ["Garden shed: a green roof needs a lighter frame", "Week 49: ask Lars about the wood"],
                projectTitle: "Garden shed", projectPath: nil)
        }
        await showActivity(listeningState(VoiceThought.liveTail(words)))
        // Build 363: the key points, from the model as in a real recording. For pictures the
        // card must not depend on the simulator's model: sample points after 8 seconds.
        considerKeyPoints()
        try? await Task.sleep(for: .seconds(8))
        if livePoints.isEmpty {
            livePoints = ["Hall drawer needs new screws", "Call Anna about Saturday", "Water the plants"]
            await showActivity(listeningState(VoiceThought.liveTail(words)))
        }
        // `-paragonVoiceDemoSeconds 45`: a longer look at the listening card, for pictures.
        let longer = UserDefaults.standard.double(forKey: "paragonVoiceDemoSeconds")
        try? await Task.sleep(for: .seconds(max(12, longer - 8)))
        _ = await stopAndFile()
    }
    #endif

    // MARK: Title, summary and tasks

    @Generable
    struct WrittenUp {
        @Guide(description: "A short title for the spoken note, 2 to 6 words, in the language the note was spoken in.")
        var title: String
        @Guide(description: "Two or three short, plain sentences that sum up the note, in the language it was spoken in.")
        var summary: String
        @Guide(description: "The things the speaker said they need to do, each a short task that starts with a verb, in the language of the note. ONE thing per task: when a sentence names two things to do, write two tasks. Empty when nothing needs doing.",
               .maximumCount(10))
        var tasks: [String]
        // Build 371: the page after Stop sorts what was said into actions, meetings and notes.
        @Guide(description: "Only real appointments the speaker mentioned: a meeting, a visit or a call with other people or at a place, usually with a day or time (a dentist, a meeting with Anna on Friday). Never a chore or a task, and never something already in tasks. Empty when none.",
               .maximumCount(5))
        var meetings: [HeardMeeting]
        @Guide(description: "Ideas or facts worth keeping as a note of their own, for later (an idea for a project, something learned). Not tasks, not meetings, and not small remarks about the day. Each one short line. Empty when none.",
               .maximumCount(5))
        var notes: [String]
        // Build 381: small remarks about the day go into today's daily note.
        @Guide(description: "Small personal remarks about today: how the day went, sleep, mood, weather, what just happened. Each one short line. Not tasks, meetings or ideas. Empty when none.",
               .maximumCount(5))
        var diary: [String]
    }

    @Generable
    struct HeardMeeting {
        @Guide(description: "What the meeting is, in a few words, for example 'Dentist, Dr Lind'.")
        var what: String
        @Guide(description: "When it is, in the exact words said, for example 'Thursday at 10' or 'tomorrow 14:00'. Empty when no day or time was said.")
        var when: String
    }

    /// Build 371: the meetings and notes of the last write-up, for the page after Stop. Set on
    /// the main actor by `ask`; read once by `stopAndFile`.
    @MainActor static var lastHeard: (meetings: [(what: String, when: String)], notes: [String], diary: [String]) = ([], [], [])

    enum WriteUp {
        case done(title: String, summary: String, tasks: [String])
        /// Not done within the time given, or (build 425) a passing problem of the model (busy,
        /// still being fetched): asked again later.
        case late(passing: Bool = false)
        /// No model here (no Apple Intelligence, an older phone, a language it does not know),
        /// or it did not answer.
        case none
    }

    /// Build 425: a problem of the model that passes (it is busy or still being fetched). Such a
    /// note waits for its summary; it said "No summary" for good.
    private static func passes(_ error: Error) -> Bool {
        guard !(error is CancellationError) else { return false }
        return !VoiceKeeping.isFinalModelError(String(describing: error))
    }

    /// Whether Apple's model can be asked now; nil = yes. Still being fetched = later.
    private static func modelMissing(_ model: SystemLanguageModel) -> Bool? {
        switch model.availability {
        case .available: return nil
        case .unavailable(.modelNotReady): return false
        default: return true
        }
    }

    /// Asks Apple's on-device model, giving it `seconds`.
    static func writeUp(_ transcript: String, locale: Locale, within seconds: Double, english: Bool = false) async -> WriteUp {
        let model = SystemLanguageModel.default
        if let never = modelMissing(model) { return never ? .none : .late() }
        guard model.supportsLocale(locale) else { return .none }
        if english, !model.supportsLocale(Locale(identifier: "en-US")) { return .none }
        // Build 353: a task group waits for every child before it returns, so the old limit was
        // no limit: with the phone locked the model could take minutes and the recorder stayed
        // "still writing up the last thought". The race now returns at the limit and lets the
        // model's answer fall away.
        let deadline = Date().addingTimeInterval(seconds)
        return await VoiceRace.first(within: seconds, otherwise: WriteUp.late()) { @MainActor () async -> WriteUp in
            // Build 415 (finding 29): longer than one read = read whole, in pieces.
            if VoiceThought.readsInPieces(transcript) {
                return await askInPieces(transcript, english: english, spokenIn: locale.identifier, until: deadline)
            }
            let (answer, passing) = await ask(transcript, english: english, spokenIn: locale.identifier)
            guard let r = answer else { return passing ? WriteUp.late(passing: true) : WriteUp.none }
            return WriteUp.done(title: r.title, summary: r.summary, tasks: r.tasks)
        }
    }

    private static func ask(_ transcript: String, english: Bool = false, spokenIn: String) async
        -> (answer: (title: String, summary: String, tasks: [String])?, passing: Bool) {
        // Round 350 (voice-words): Summary in English writes the three in English.
        // Build 370: otherwise the spoken language by name, never "the language of the note".
        let language = VoiceWords.answerLanguageLine(spokenIn: spokenIn, english: english)
        let session = LanguageModelSession(instructions: """
            You turn a spoken note into a title, a short summary, a list of tasks, the meetings \
            mentioned and ideas worth keeping as notes. Each thing said goes in one list only. \
            Use only what was said. Never add anything that was not said. \(language)
            """)
        // The model reads about 4,000 tokens; a longer thought comes here in pieces.
        let text = String(transcript.prefix(VoiceThought.oneRead))
        do {
            let answer = try await session.respond(to: "The spoken note:\n\(text)", generating: WrittenUp.self)
            let heard = (meetings: answer.content.meetings.map { (what: $0.what, when: $0.when) },
                         notes: answer.content.notes, diary: answer.content.diary)
            await MainActor.run { lastHeard = heard }
            return ((answer.content.title, answer.content.summary, answer.content.tasks), false)
        } catch {
            return (nil, passes(error))
        }
    }

    /// Build 415 (finding 29): a long thought, piece by piece, then one title and summary from
    /// the pieces' own. Stops by itself at the deadline, like a meeting.
    private static func askInPieces(_ transcript: String, english: Bool, spokenIn: String,
                                    until deadline: Date) async -> WriteUp {
        let pieces = VoiceThought.pieces(of: transcript)
        var titles: [String] = [], summaries: [String] = [], tasks: [[String]] = []
        var heard: (meetings: [(what: String, when: String)], notes: [String], diary: [String]) = ([], [], [])
        var passingProblem = false
        for piece in pieces {
            guard Date() < deadline else { return .late() }
            let (answer, passing) = await ask(piece, english: english, spokenIn: spokenIn)
            if passing { passingProblem = true }
            guard let r = answer else { continue }
            titles.append(r.title)
            summaries.append(r.summary)
            tasks.append(r.tasks)
            heard.meetings += lastHeard.meetings
            heard.notes += lastHeard.notes
            heard.diary += lastHeard.diary
        }
        guard !summaries.isEmpty else { return passingProblem ? .late(passing: true) : .none }
        guard Date() < deadline else { return .late() }
        let session = LanguageModelSession(instructions: """
            You get short summaries of the parts of one spoken note, in order. Give the note a \
            title and sum it up. Use only what is in the summaries. \
            \(VoiceWords.answerLanguageLine(spokenIn: spokenIn, english: english))
            """)
        let joined = String(summaries.joined(separator: "\n").prefix(6000))
        let whole = try? await session.respond(to: "The parts of the note:\n\(joined)", generating: MeetingWhole.self)
        guard Date() < deadline else { return .late() }
        lastHeard = heard
        let summary = [whole?.content.summary ?? summaries.prefix(4).joined(separator: " "),
                       VoiceThought.skippedLine(skipped: pieces.count - summaries.count, of: pieces.count) ?? ""]
            .filter { !$0.isEmpty }.joined(separator: "\n\n")
        return .done(title: whole?.content.title ?? titles.first ?? "", summary: summary,
                     tasks: VoiceThought.cleanList(VoiceThought.takingTurns(tasks)))
    }
}

// MARK: Meetings (build 402)

@available(iOS 26.0, macOS 26.0, *)
extension VoiceRecorder {
    @Generable
    struct MeetingPiece {
        @Guide(description: "One or two short, plain sentences on what this part of the meeting was about, in the language it was spoken in.")
        var summary: String
        @Guide(description: "What was decided or agreed in this part, each one short line. Only what was clearly agreed, never a guess. Empty when nothing was decided.",
               .maximumCount(5))
        var decisions: [String]
        @Guide(description: "Things someone said will be done, each a short task that starts with a verb. ONE thing per task. Empty when none.",
               .maximumCount(6))
        var actions: [String]
    }

    @Generable
    struct MeetingWhole {
        @Guide(description: "A short title for the meeting, 2 to 6 words, in the language it was spoken in.")
        var title: String
        @Guide(description: "Three or four short, plain sentences that sum up the whole meeting, in the language it was spoken in.")
        var summary: String
    }

    enum MeetingAnswer {
        case done(title: String, summary: String, decisions: [String], actions: [String])
        /// As in `WriteUp`.
        case late(passing: Bool = false)
        case none
    }

    /// Build 402: a meeting (30 minutes or more) is read WHOLE, in pieces of about 5,000
    /// letters (the model reads about 4,000 tokens), then summed up from the pieces' summaries.
    /// The work stops by itself at the time limit, so a late answer never runs on in the
    /// background and a later try starts afresh.
    static func writeUpMeeting(_ transcript: String, locale: Locale, within seconds: Double,
                               english: Bool = false) async -> MeetingAnswer {
        let model = SystemLanguageModel.default
        if let never = modelMissing(model) { return never ? .none : .late() }
        guard model.supportsLocale(locale) else { return .none }
        if english, !model.supportsLocale(Locale(identifier: "en-US")) { return .none }
        let deadline = Date().addingTimeInterval(seconds)
        return await VoiceRace.first(within: seconds, otherwise: MeetingAnswer.late()) { @MainActor () async -> MeetingAnswer in
            await askMeeting(transcript, english: english, spokenIn: locale.identifier, until: deadline)
        }
    }

    private static func askMeeting(_ transcript: String, english: Bool, spokenIn: String,
                                   until deadline: Date) async -> MeetingAnswer {
        let language = VoiceWords.answerLanguageLine(spokenIn: spokenIn, english: english)
        let sameLanguage = !english || Locale(identifier: spokenIn).language.languageCode == .english
        var summaries: [String] = []
        var decisions: [[String]] = []
        var actions: [[String]] = []
        let pieces = VoiceThought.pieces(of: transcript)
        var passingProblem = false
        for piece in pieces {
            guard Date() < deadline else { return .late() }
            // A fresh session per piece: one session would keep every piece and overflow.
            let session = LanguageModelSession(instructions: """
                You read one part of a spoken meeting. Say in short what it was about, what was \
                decided and what someone will do. Use only what was said. Never add anything \
                that was not said. \(language)
                """)
            let answer: LanguageModelSession.Response<MeetingPiece>
            do {
                answer = try await session.respond(to: "A part of the meeting:\n\(piece)", generating: MeetingPiece.self)
            } catch {
                if passes(error) { passingProblem = true }
                continue
            }
            summaries.append(answer.content.summary)
            decisions.append(answer.content.decisions)
            actions.append(VoiceThought.heardTasks(answer.content.actions, transcript: piece, sameLanguage: sameLanguage))
        }
        guard !summaries.isEmpty else { return passingProblem ? .late(passing: true) : .none }
        guard Date() < deadline else { return .late() }
        let session = LanguageModelSession(instructions: """
            You get short summaries of the parts of one meeting, in order. Give the meeting a \
            title and sum it up. Use only what is in the summaries. \(language)
            """)
        let joined = String(summaries.joined(separator: "\n").prefix(6000))
        // When the last step fails, the parts' own summaries stand in: nothing read is lost.
        let whole = try? await session.respond(to: "The parts of the meeting:\n\(joined)",
                                               generating: MeetingWhole.self)
        // Build 415 (finding 45): a part the model refused is named, not left out silently.
        let summary = [whole?.content.summary ?? summaries.prefix(4).joined(separator: " "),
                       VoiceThought.skippedLine(skipped: pieces.count - summaries.count, of: pieces.count) ?? ""]
            .filter { !$0.isEmpty }.joined(separator: "\n\n")
        return .done(title: whole?.content.title ?? "",
                     summary: summary,
                     decisions: VoiceThought.cleanList(VoiceThought.takingTurns(decisions)),
                     actions: VoiceItems.splitTasks(VoiceThought.cleanList(VoiceThought.takingTurns(actions))))
    }
}

// MARK: Summaries that came late

@available(iOS 26.0, macOS 26.0, *)
extension VoiceRecorder {
    struct LateSummary: Codable, Equatable {
        var path: String
        var transcript: String
        var locale: String
        /// Build 349: the day whose daily note took the thought ("2026-11-20"); nil = the Inbox.
        var day: String? = nil
        /// Round 350: the summary is to be written in English (Settings › Voice).
        var english: Bool? = nil
        /// Build 402: a meeting note (Decisions and Actions, read whole). Nil in entries saved
        /// before 402: those are plain voice notes.
        var meeting: Bool? = nil
        /// Build 405: the project note that took a meeting recorded from the calendar.
        var project: String? = nil
        /// Build 425: passing problems of the model so far, and since when its note is not found.
        var tries: Int? = nil
        var lostSince: Date? = nil
        /// Build 425: when it was recorded (finds its note again), and since when catch-ups fail.
        var recordedAt: Date? = nil
        var failsSince: Date? = nil
    }

    private static let lateKey = "voiceLateSummaries"

    static var waiting: [LateSummary] {
        get {
            guard let data = UserDefaults.standard.data(forKey: lateKey) else { return [] }
            return (try? JSONDecoder().decode([LateSummary].self, from: data)) ?? []
        }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: lateKey) }
    }

    static func remember(_ late: LateSummary) { waiting.append(late) }

    /// Build 366: a voice note was renamed while its summary is still to come. The waiting
    /// entry follows the note, or the summary would be written to a path that is gone and the
    /// note would say "The summary is still being written" for good. The live page offers the
    /// title field at once, so this is now easy to reach.
    static func lateSummaryMoved(from old: String, to new: String) {
        // Build 415: a kept sound whose words are in this note follows it too.
        for kept in keptSounds where kept.note == old { update(kept) { $0.note = new } }
        var list = waiting
        var changed = false
        for index in list.indices where list[index].path == old {
            list[index].path = new
            changed = true
        }
        if changed { waiting = list }
    }

    /// Build 415 (finding 45): a late summary that could not be written stays waiting and is
    /// tried again (true = done with it). It was dropped without a word.
    private static func writeLate(_ work: () throws -> Bool) -> Bool {
        do {
            _ = try work()
            return true
        } catch let notListed as VoiceTasksNotListed {
            // Build 425: tasks that only wait for a newer copy from iCloud go by the waiting list.
            if AppModel.shared.keepLateVoiceTasks(notListed) { return true }
            AppModel.shared.flash("The tasks of a voice note could not be put into the Inbox. They are in the note, under Tasks or Actions.", seconds: 8)
            return true
        } catch {
            VoiceLog.note("A late summary could not be written: \(error.localizedDescription) It is tried again.")
            return false
        }
    }

    /// Build 425: the waiting summary with its note's place as it is now. A note renamed or moved
    /// (also on another device) is found by its words. Nil = not found now: it goes on waiting,
    /// for `VoiceKeeping.lostNoteDays` days. The summary was dropped without a word before, and
    /// the note said "still being written" for ever.
    private static func withItsNote(_ late: LateSummary, model: AppModel, vault: Vault) -> LateSummary? {
        guard waiting.contains(late) else { return nil }
        guard let at = waiting.firstIndex(of: late) else { return nil }
        if CloudFiles.exists(vault.url(for: late.path)) {
            if late.lostSince != nil { waiting[at].lostSince = nil }
            return late
        }
        if let found = VoiceKeeping.waitingNote(for: late.transcript, recordedAt: late.recordedAt, in: model.notes) {
            waiting[at].path = found.relativePath
            waiting[at].lostSince = nil
            return waiting[at]
        }
        let since = late.lostSince ?? Date()
        if Date().timeIntervalSince(since) > Double(VoiceKeeping.lostNoteDays) * 86_400 {
            VoiceLog.note("A late summary was let go: its note is no longer there.")
            waiting.remove(at: at)
        } else {
            waiting[at].lostSince = since
        }
        return nil
    }

    /// Build 425: a passing problem of the model is counted; after `VoiceKeeping.mostSummaryTries`
    /// of them, or `mostSummaryDays` of failing for any reason, the note gets its "No summary" line.
    private static func goesOnWaiting(_ late: LateSummary, passing: Bool) -> Bool {
        guard let at = waiting.firstIndex(where: { $0.path == late.path && $0.transcript == late.transcript }) else { return true }
        let tries = (waiting[at].tries ?? 0) + (passing ? 1 : 0)
        let since = waiting[at].failsSince ?? Date()
        waiting[at].tries = tries
        waiting[at].failsSince = since
        return !VoiceKeeping.summaryGivesUp(tries: tries, since: since)
    }

    /// When PARAGON comes to the front: writes the summaries that did not finish while the
    /// phone was locked into their notes, and their tasks into the Inbox.
    func finishLateSummaries() async {
        // Build 374: recordings whose words could not be written at Stop come first.
        await fileKeptSounds()
        // Build 353: this has its own flag. It used `isWriting`, so a catch-up of several late
        // summaries kept a new recording out with "still writing up the last thought".
        guard !Self.waiting.isEmpty, !isRecording, !isWriting, !catchingUp else { return }
        catchingUp = true
        defer { catchingUp = false }
        let model = AppModel.shared
        await model.vaultOnceOpen()
        guard let vault = model.vault else { return }
        // Build 402: plain notes first; a meeting can take minutes and goes last.
        for listed in Self.waiting.filter({ $0.meeting != true }) + Self.waiting.filter({ $0.meeting == true }) {
            guard let late = Self.withItsNote(listed, model: model, vault: vault) else { continue }
            if late.meeting == true {
                // Build 402: a meeting gets up to 15 minutes; when it runs out it stays waiting.
                var summary = "No summary: Apple Intelligence was not available on this phone."
                var decisions: [String] = []
                var tasks: [String] = []
                switch await Self.writeUpMeeting(late.transcript, locale: Locale(identifier: late.locale), within: 900,
                                                 english: late.english ?? false) {
                case .late(let passing):
                    if Self.goesOnWaiting(late, passing: passing) { continue }
                case .none: break
                case .done(_, let s, let d, let t):
                    summary = s
                    decisions = d
                    tasks = VoiceThought.lateTasks(transcript: late.transcript, modelTasks: t)
                }
                model.flushPendingEdits()
                guard Self.writeLate({
                    try vault.addLateVoiceSummary(path: late.path, summary: summary, tasks: tasks,
                                                  intoDay: late.day.flatMap { DateOnly($0) }, decisions: decisions,
                                                  intoProject: late.project)
                }) else { continue }
                Self.waiting.removeAll { $0.path == late.path && $0.transcript == late.transcript }
                if !tasks.isEmpty { model.datesChangedHere() }   // build 425
                model.reload()
                continue
            }
            let answer = await Self.writeUp(late.transcript, locale: Locale(identifier: late.locale),
                                            within: VoiceThought.catchUpLimit(for: late.transcript),
                                            english: late.english ?? false)
            var summary = "No summary: Apple Intelligence was not available on this phone."
            var tasks: [String] = []
            switch answer {
            case .late(let passing):
                if Self.goesOnWaiting(late, passing: passing) { continue }
            case .none: break
            case .done(_, let s, let t):
                summary = s
                // Build 349: the tasks he said were filed at once; only the model's others now.
                let heard = VoiceThought.heardTasks(t, transcript: late.transcript,
                                                    sameLanguage: !(late.english ?? false)
                                                        || Locale(identifier: late.locale).language.languageCode == .english)
                tasks = VoiceThought.lateTasks(transcript: late.transcript, modelTasks: heard)
            }
            model.flushPendingEdits()
            guard Self.writeLate({
                try vault.addLateVoiceSummary(path: late.path, summary: summary, tasks: tasks,
                                              intoDay: late.day.flatMap { DateOnly($0) })
            }) else { continue }
            Self.waiting.removeAll { $0.path == late.path && $0.transcript == late.transcript }
            if !tasks.isEmpty { model.datesChangedHere() }   // build 425
            model.reload()
        }
    }
}

extension AppModel {
    /// Build 348: files a recorded thought into the open vault and refreshes the lists.
    /// Nil when no vault is open or it could not be written.
    func fileVoiceThought(_ thought: VoiceThought, into place: CaptureTarget = .inbox,
                          today: DateOnly = .today(), project: String? = nil,
                          saved: (String) -> Void = { _ in }) -> (title: String, path: String)? {
        guard let vault else { return nil }
        flushPendingEdits()
        do {
            let filed = try vault.fileVoiceThoughtNote(thought, today: today, into: place, project: project)
            // Build 425: before the lists are read again (that takes a moment).
            if filed.listed { saved(filed.path) }
            // "Remind me at three": Reminders learns of it shortly, not at the next timed sync.
            if !thought.finalTaskItems().isEmpty { datesChangedHere() }
            reload()
            if !filed.listed {
                // The Inbox could not take it now (still coming from iCloud): the line and the
                // tasks go into the list of captures, which waits and files them later.
                VoiceLog.note("The note is saved. Its line and tasks wait for the Inbox.")
                let kind = thought.isMeeting ? "meeting" : "voice note"
                let target: CaptureTarget = place != .today ? project.map { .note(path: $0) } ?? .inbox
                    : today == .today() ? .today : .note(path: vault.dailyNotePath(for: today))
                var lost = capture(text: "[[\(filed.title)]] — \(kind), \(VoiceThought.clock(thought.duration))", target: target, asTask: false) == .lost
                // With the day and time he said, written the way a task line carries them.
                for task in thought.finalTaskItems() where capture(text: String(task.serialized.dropFirst("- [ ] ".count)), target: target, asTask: true) == .lost { lost = true }
                saved(filed.path)
                if lost {
                    flash("The voice note “\(filed.title)” is saved, but its line and tasks could not be put into the Inbox. They are in the note.", seconds: 8)
                }
            }
            return (filed.title, filed.path)
        } catch {
            return nil
        }
    }
}

/// Build 353: the first of two answers, the work or the limit, without waiting for the other.
/// The work goes on in the background when the limit wins, and its answer is dropped.
enum VoiceRace {
    static func first<T>(within seconds: Double, otherwise late: T,
                         _ work: @escaping @MainActor () async -> T) async -> T {
        await withCheckedContinuation { (continuation: CheckedContinuation<T, Never>) in
            let answer = FirstAnswer(continuation)
            Task { @MainActor in answer.give(await work()) }
            Task {
                try? await Task.sleep(for: .seconds(seconds))
                answer.give(late)
            }
        }
    }
}

/// Resumes its continuation once; later answers are dropped.
final class FirstAnswer<T>: @unchecked Sendable {
    private let lock = NSLock()
    private var continuation: CheckedContinuation<T, Never>?

    init(_ continuation: CheckedContinuation<T, Never>) {
        self.continuation = continuation
    }

    func give(_ value: T) {
        lock.lock()
        let waiting = continuation
        continuation = nil
        lock.unlock()
        waiting?.resume(returning: value)
    }
}
/// Build 354: what Settings › Voice shows about the three things a recording needs.
struct VoiceReadiness {
    var microphone = "…"
    var microphoneOK = false
    var liveActivities = "…"
    var liveActivitiesOK = false
    var model = "…"
    var modelOK = false
    /// Build 373: the English and the Swedish speech model he speaks in ("English ready · Swedish ready").
    var languages = "…"
    var languagesOK = false
    /// Build 373: meetings heard in a recording go to the calendar.
    var calendar = "…"
    var calendarOK = false
    var ready: Bool { microphoneOK && liveActivitiesOK && modelOK && languagesOK && calendarOK }
}

/// Build 354: what the last presses of **Record a Thought** did, step by step, shown in
/// Settings › Voice. A press from the Action Button happens with PARAGON out of sight, so this
/// list is the only way to see where it stopped. Kept on this iPhone only, the last 40 lines.
enum VoiceLog {
    private static let key = "voiceLog"
    private static let kept = 40

    static func note(_ line: String) {
        let clock = Date().formatted(date: .omitted, time: .standard)
        var lines = UserDefaults.standard.stringArray(forKey: key) ?? []
        lines.append("\(clock)  \(line)")
        if lines.count > kept { lines.removeFirst(lines.count - kept) }
        UserDefaults.standard.set(lines, forKey: key)
    }

    static var lines: [String] { UserDefaults.standard.stringArray(forKey: key) ?? [] }

    static func clear() { UserDefaults.standard.removeObject(forKey: key) }

    @available(iOS 26.0, macOS 26.0, *)
    static func words(for outcome: VoiceRecorder.Outcome) -> String {
        switch outcome {
        // Build 415 (finding 45): the title is his own words and stays out of this list.
        case .saved(_, let tasks): return "saved, \(tasks) tasks"
        case .kept: return "kept, to be filed when PARAGON next opens the notes"
        case .nothingHeard: return "nothing heard"
        case .notRecording: return "nothing was recording"
        }
    }

    @MainActor
    static func appState() -> String {
        #if os(iOS)
        switch UIApplication.shared.applicationState {
        case .active: return "on screen"
        case .inactive: return "half on screen"
        case .background: return "in the background"
        @unknown default: return "in an unknown state"
        }
        #else
        return NSApp.isActive ? "in front" : "behind another app"
        #endif
    }
}
