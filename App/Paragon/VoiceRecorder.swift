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
        /// Build 414: the words could be put nowhere. The sound is still in Kept sounds.
        case lost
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

    var transcript: String {
        [finished, volatile].joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: Start

    /// Build 405: `meeting` = started with **Record notes** on a calendar event.
    func start(into target: CaptureTarget = .inbox, meeting: MeetingContext? = nil) async throws {
        VoiceLog.note("Press to start. PARAGON was \(VoiceLog.appState()).")
        guard !isRecording else { VoiceLog.note("Already recording."); return }
        guard !isWriting else { VoiceLog.note("Refused: still writing up the last thought."); throw Problem.busy }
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
            try Self.step("Sound: switched on") { try session.setActive(true) }
            #endif

            let engine = AVAudioEngine()
            let node = engine.inputNode
            let heard = node.outputFormat(forBus: 0)
            guard heard.sampleRate > 0, heard.channelCount > 0 else {
                VoiceLog.note("Microphone: no sound format (\(heard.sampleRate) Hz, \(heard.channelCount) channels).")
                throw Problem.noMicrophone
            }
            // Build 374: the sound is also kept in a file, so a speech-to-text that fails costs
            // nothing: the words are written from the sound afterwards.
            let keeper = SoundKeeper(format: heard)
            self.sound = keeper
            speechFailed = false
            node.installTap(onBus: 0, bufferSize: 4096, format: heard) { buffer, _ in
                rawBuilder.yield(buffer)
                keeper.write(buffer)
            }
            engine.prepare()
            try Self.step("Microphone: start") { try engine.start() }
            self.engine = engine
            watchTheSound(engine)
            // Build 360: `startedAt` is not set again here. The card is keyed by it, and a new
            // value made `showActivity` end the card and ask for a new one — a second ask iOS
            // could refuse while the microphone already runs (build 352 counted on that ask).
            VoiceLog.note("Microphone: listening.")

            await showActivity(listeningState("Listening…"))
            Self.tap(.medium)

            limit = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(VoiceThought.longest))
                guard let self, !Task.isCancelled, self.isRecording else { return }
                // Not cancelled by the stop it starts: the write-up must not be cut short.
                self.limit = nil
                Task { @MainActor in _ = await self.stopAndFile() }
            }

            preparing = Task { @MainActor [weak self] in
                guard let self else { return }
                do {
                    try await self.prepareSpeech(raw: raw)
                } catch {
                    VoiceLog.note("Speech-to-text could not start: \(error.localizedDescription)")
                    self.preparing = nil
                    guard self.isRecording else { return }
                    // Build 374: the microphone goes on and the sound is kept; the words are
                    // written from it after Stop, or later when PARAGON can.
                    if self.sound != nil {
                        self.speechFailed = true
                        VoiceLog.note("Recording goes on: the sound is kept and written up after Stop.")
                        await self.showActivity(self.listeningState("Recording. Your words are written after Stop."))
                        return
                    }
                    self.isRecording = false
                    self.keepAwake(false)
                    await self.tearDown()
                    await self.showActivity(.init(stage: .nothing, words: error.localizedDescription, title: "", tasksFound: 0, length: "", intoToday: self.intoToday),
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
        guard let chosen = await chosenTranscriberAndLocale() else {
            VoiceLog.note("Speech model: none for the chosen language.")
            throw Problem.noSpeechModel
        }
        let transcriber = chosen.transcriber
        locale = chosen.locale
        await Self.reserve(chosen.locale)
        if let install = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
            // In the background a download takes too long: it is started, and this recording ends.
            guard Self.onScreen else {
                VoiceLog.note("Speech model: not on the iPhone. The download was started.")
                Task { @MainActor in try? await install.downloadAndInstall() }
                throw Problem.modelDownloading
            }
            VoiceLog.note("Speech model: downloading.")
            await showActivity(.init(stage: .preparing, words: "Getting the speech model ready…", title: "", tasksFound: 0, length: "", intoToday: intoToday))
            try await install.downloadAndInstall()
        }
        let analyzer = SpeechAnalyzer(modules: [transcriber])
        self.analyzer = analyzer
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
        input = builder
        do {
            try await analyzer.start(inputSequence: stream)
        } catch {
            VoiceLog.note("Speech model: start failed: \(error.localizedDescription)")
            throw error
        }
        VoiceLog.note("Speech model: ready (\(chosen.locale.identifier)).")

        results = Task { @MainActor [weak self] in
            do {
                for try await result in chosen.texts() {
                    guard let self else { return }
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
                        if VoiceWords.removingStopPhrase(from: self.finished) != nil, self.isRecording, !self.stopHeardAlready {
                            self.stopHeardAlready = true
                            Task { @MainActor in _ = await self.stopAndFile() }
                        }
                    } else {
                        self.volatile = text
                    }
                    self.showWords()
                    self.considerKeyPoints()
                }
            } catch {}
        }

        // Everything the microphone hears, converted for the model, from the first moment it
        // listened. The converter is made from the first sound's own format.
        pump = Task.detached {
            var converter: AVAudioConverter?
            var madeConverter = false
            for await buffer in raw {
                let heard = buffer.format
                if !madeConverter {
                    madeConverter = true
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
            #if os(iOS)
            for old in Activity<VoiceActivityAttributes>.activities { await old.end(nil, dismissalPolicy: .immediate) }
            #endif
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
        let awake = UIApplication.shared.beginBackgroundTask(withName: "Record a thought")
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
        // Build 363: an ask for key points that is still out is dropped, so the write-up below
        // is not kept waiting behind it. The points already on the card stay.
        keyPointsTask?.cancel()
        keyPointsTask = nil
        let points = livePoints
        // Round 350: the time spent paused is not part of the length.
        let duration = elapsed
        isPaused = false
        pausedAt = nil
        let length = VoiceThought.clock(duration)
        Self.tap(.light)
        await tearDown()

        // Build 374: no words, but the sound was kept: the words are written from the sound now;
        // when that cannot be done here, the sound waits and is filed the next time it can.
        var said = transcript
        let keptSound = sound?.finish()
        sound = nil
        if said.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let file = keptSound, duration >= 2 {
            await showActivity(.init(stage: .writing, words: "Writing your words from the sound…", title: "", tasksFound: 0, length: length, intoToday: intoToday))
            if let words = await Self.words(fromSound: file, wanted: locale, within: 40), !words.isEmpty {
                VoiceLog.note("Words written from the kept sound.")
                said = words
                // Build 386 (review): the words are in hand; the file must not wait around to be
                // found later as an unfinished recording and filed a second time.
                try? FileManager.default.removeItem(at: file)
            } else {
                Self.keepSound(file, recordedAt: startedAt, duration: duration, locale: locale.identifier,
                               day: intoToday ? day.description : nil)
                VoiceLog.note("The sound is kept; its words are written the next time PARAGON can.")
                await showActivity(.init(stage: .nothing, words: "The sound is kept. Your words are written and filed the next time PARAGON opens.", title: "", tasksFound: 0, length: length, intoToday: intoToday),
                                   endAfter: 60)
                return .kept
            }
        } else if let file = keptSound {
            try? FileManager.default.removeItem(at: file)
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
        guard !thought.isEmpty else {
            await showActivity(.init(stage: .nothing, words: "Nothing heard — nothing saved", title: "", tasksFound: 0, length: length, intoToday: intoToday),
                               endAfter: 60)
            return .nothingHeard
        }
        await showActivity(.init(stage: .writing, words: VoiceThought.liveTail(thought.transcript), title: "", tasksFound: 0, length: length, intoToday: intoToday,
                                 points: points))

        // The words are never kept waiting for the model: after 20 seconds (the phone may be
        // locked, and iOS slows the model down then) they are filed with the first words as
        // title, and the summary is added the next time PARAGON opens.
        var within: Double = 20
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
                thought.chapters = await Self.writeChapters(thought.transcript, locale: locale, english: english, within: 12)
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
        if let filed = model.fileVoiceThought(thought, into: place, today: day, project: project) {
            let title = filed.title
            MeetingNow.shared.filedInProject = project != nil
            if thought.summaryPending {
                Self.remember(LateSummary(path: filed.path, transcript: thought.transcript, locale: locale.identifier,
                                          day: intoToday ? day.description : nil, english: english,
                                          meeting: thought.isMeeting ? true : nil, project: project))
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
            await showActivity(.init(stage: .saved, words: "", title: title, tasksFound: tasks, length: length, intoToday: intoToday,
                                     points: points, summary: VoiceLiveSummary.cardSummary(thought.summary)),
                               endAfter: VoiceLiveSummary.cardStays)
            return .saved(title: title, tasks: tasks)
        }
        // No vault now: the words wait in the outbox, as one note line in the Inbox (or today's note).
        // Build 414: "saved" is only shown when the words are somewhere. When they could not be
        // kept, the app's own message carries them; the sound itself is still in Kept sounds.
        if model.capture(text: "Voice note (\(length)): " + VoiceThought.clean(thought.transcript), target: place, asTask: false) == .lost {
            await showActivity(.init(stage: .saved, words: "", title: "NOT saved. Open PARAGON.", tasksFound: 0, length: length, intoToday: intoToday,
                                     points: points, summary: VoiceLiveSummary.cardSummary(thought.summary)),
                               endAfter: VoiceLiveSummary.cardStays)
            return .lost
        }
        await showActivity(.init(stage: .saved, words: "", title: thought.finalTitle, tasksFound: 0, length: length, intoToday: intoToday,
                                 points: points, summary: VoiceLiveSummary.cardSummary(thought.summary)),
                           endAfter: VoiceLiveSummary.cardStays)
        return .kept
    }

    /// Build 357: iOS can take the microphone away (a call, Siri, another app that records),
    /// and the recording then stops without a word. The last presses say when that happened.
    private func watchTheSound(_ engine: AVAudioEngine) {
        let centre = NotificationCenter.default
        soundWatch = [
            centre.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { _ in
                VoiceLog.note("Microphone: the sound set-up changed. The recording may have stopped.")
            }
        ]
        #if os(iOS)
        soundWatch.append(
            centre.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { note in
                let kind = (note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt)
                    .flatMap { AVAudioSession.InterruptionType(rawValue: $0) }
                VoiceLog.note(kind == .began
                    ? "Microphone: iOS took it away (a call, Siri or another app)."
                    : "Microphone: iOS gave it back.")
            })
        #endif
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
            _ = await VoiceRace.first(within: 8, otherwise: false) { @MainActor () async -> Bool in
                await waiting.value
                return true
            }
        }
        preparing = nil
        if let feeding = pump {
            _ = await VoiceRace.first(within: 4, otherwise: false) { @MainActor () async -> Bool in
                await feeding.value
                return true
            }
            feeding.cancel()
        }
        pump = nil
        input?.finish()
        input = nil
        // Build 353: each wait here has a limit, so a stop can never hang the recorder.
        if let analyzer {
            _ = await VoiceRace.first(within: 6, otherwise: false) { @MainActor () async -> Bool in
                try? await analyzer.finalizeAndFinishThroughEndOfInput()
                return true
            }
        }
        analyzer = nil
        if let pending = results {
            _ = await VoiceRace.first(within: 3, otherwise: false) { @MainActor () async -> Bool in
                await pending.value
                return true
            }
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
        .listening(words, intoToday: intoToday, heard: VoiceThought.spokenTasks(in: transcript).count,
                   length: isPaused ? VoiceThought.clock(elapsed) : "", paused: isPaused,
                   pausedSeconds: pausedTotal, marks: markOffsets.count, points: livePoints)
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
        guard isRecording, isPaused, let engine else { return }
        do {
            try engine.start()
        } catch {
            // The microphone would not start again: stay paused, and say so.
            await showActivity(listeningState("Could not go on. Stop keeps what you said."))
            return
        }
        if let pausedAt { pausedTotal += Date().timeIntervalSince(pausedAt) }
        pausedAt = nil
        isPaused = false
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
        if match == nil {
            let wanted = chosen.isEmpty ? Locale.current : Locale(identifier: chosen)
            match = await SpeechTranscriber.supportedLocale(equivalentTo: wanted)
        }
        guard let found = match else {
            // Build 386: no speech model for this language — try the dictation model.
            return await Self.dictationPick(for: chosen.isEmpty ? Locale.current : Locale(identifier: chosen))
        }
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
        guard let found = await DictationTranscriber.supportedLocale(equivalentTo: wanted) else {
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
                let speech = await SpeechTranscriber.supportedLocale(equivalentTo: Locale(identifier: id))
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
        let content = ActivityContent(state: state, staleDate: nil)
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
        /// Not done within the time given.
        case late
        /// No model here (no Apple Intelligence, an older phone, a language it does not know),
        /// or it did not answer.
        case none
    }

    /// Asks Apple's on-device model, giving it `seconds`.
    static func writeUp(_ transcript: String, locale: Locale, within seconds: Double, english: Bool = false) async -> WriteUp {
        let model = SystemLanguageModel.default
        guard model.availability == .available, model.supportsLocale(locale) else { return .none }
        if english, !model.supportsLocale(Locale(identifier: "en-US")) { return .none }
        // Build 353: a task group waits for every child before it returns, so the old limit was
        // no limit: with the phone locked the model could take minutes and the recorder stayed
        // "still writing up the last thought". The race now returns at the limit and lets the
        // model's answer fall away.
        return await VoiceRace.first(within: seconds, otherwise: WriteUp.late) { @MainActor () async -> WriteUp in
            guard let r = await ask(transcript, english: english, spokenIn: locale.identifier) else { return WriteUp.none }
            return WriteUp.done(title: r.title, summary: r.summary, tasks: r.tasks)
        }
    }

    private static func ask(_ transcript: String, english: Bool = false, spokenIn: String) async -> (title: String, summary: String, tasks: [String])? {
        // Round 350 (voice-words): Summary in English writes the three in English.
        // Build 370: otherwise the spoken language by name, never "the language of the note".
        let language = VoiceWords.answerLanguageLine(spokenIn: spokenIn, english: english)
        let session = LanguageModelSession(instructions: """
            You turn a spoken note into a title, a short summary, a list of tasks, the meetings \
            mentioned and ideas worth keeping as notes. Each thing said goes in one list only. \
            Use only what was said. Never add anything that was not said. \(language)
            """)
        // The model reads about 4,000 tokens: a very long recording is written up from its start.
        let text = String(transcript.prefix(6000))
        do {
            let answer = try await session.respond(to: "The spoken note:\n\(text)", generating: WrittenUp.self)
            let heard = (meetings: answer.content.meetings.map { (what: $0.what, when: $0.when) },
                         notes: answer.content.notes, diary: answer.content.diary)
            await MainActor.run { lastHeard = heard }
            return (answer.content.title, answer.content.summary, answer.content.tasks)
        } catch {
            return nil
        }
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
        case late
        case none
    }

    /// Build 402: a meeting (30 minutes or more) is read WHOLE, in pieces of about 5,000
    /// letters (the model reads about 4,000 tokens), then summed up from the pieces' summaries.
    /// The work stops by itself at the time limit, so a late answer never runs on in the
    /// background and a later try starts afresh.
    static func writeUpMeeting(_ transcript: String, locale: Locale, within seconds: Double,
                               english: Bool = false) async -> MeetingAnswer {
        let model = SystemLanguageModel.default
        guard model.availability == .available, model.supportsLocale(locale) else { return .none }
        if english, !model.supportsLocale(Locale(identifier: "en-US")) { return .none }
        let deadline = Date().addingTimeInterval(seconds)
        return await VoiceRace.first(within: seconds, otherwise: MeetingAnswer.late) { @MainActor () async -> MeetingAnswer in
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
        for piece in VoiceThought.pieces(of: transcript) {
            guard Date() < deadline else { return .late }
            // A fresh session per piece: one session would keep every piece and overflow.
            let session = LanguageModelSession(instructions: """
                You read one part of a spoken meeting. Say in short what it was about, what was \
                decided and what someone will do. Use only what was said. Never add anything \
                that was not said. \(language)
                """)
            guard let answer = try? await session.respond(to: "A part of the meeting:\n\(piece)",
                                                          generating: MeetingPiece.self) else { continue }
            summaries.append(answer.content.summary)
            decisions.append(answer.content.decisions)
            actions.append(VoiceThought.heardTasks(answer.content.actions, transcript: piece, sameLanguage: sameLanguage))
        }
        guard !summaries.isEmpty else { return .none }
        guard Date() < deadline else { return .late }
        let session = LanguageModelSession(instructions: """
            You get short summaries of the parts of one meeting, in order. Give the meeting a \
            title and sum it up. Use only what is in the summaries. \(language)
            """)
        let joined = String(summaries.joined(separator: "\n").prefix(6000))
        // When the last step fails, the parts' own summaries stand in: nothing read is lost.
        let whole = try? await session.respond(to: "The parts of the meeting:\n\(joined)",
                                               generating: MeetingWhole.self)
        return .done(title: whole?.content.title ?? "",
                     summary: whole?.content.summary ?? summaries.prefix(4).joined(separator: " "),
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
        var list = waiting
        var changed = false
        for index in list.indices where list[index].path == old {
            list[index].path = new
            changed = true
        }
        if changed { waiting = list }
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
        for late in Self.waiting.filter({ $0.meeting != true }) + Self.waiting.filter({ $0.meeting == true }) {
            if late.meeting == true {
                // Build 402: a meeting gets up to 15 minutes; when it runs out it stays waiting.
                var summary = "No summary: Apple Intelligence was not available on this phone."
                var decisions: [String] = []
                var tasks: [String] = []
                switch await Self.writeUpMeeting(late.transcript, locale: Locale(identifier: late.locale), within: 900,
                                                 english: late.english ?? false) {
                case .late: continue
                case .none: break
                case .done(_, let s, let d, let t):
                    summary = s
                    decisions = d
                    tasks = VoiceThought.lateTasks(transcript: late.transcript, modelTasks: t)
                }
                model.flushPendingEdits()
                _ = try? vault.addLateVoiceSummary(path: late.path, summary: summary, tasks: tasks,
                                                   intoDay: late.day.flatMap { DateOnly($0) }, decisions: decisions,
                                                   intoProject: late.project)
                Self.waiting.removeAll { $0 == late }
                model.reload()
                continue
            }
            let answer = await Self.writeUp(late.transcript, locale: Locale(identifier: late.locale), within: 60,
                                            english: late.english ?? false)
            var summary = "No summary: Apple Intelligence was not available on this phone."
            var tasks: [String] = []
            switch answer {
            case .late: continue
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
            _ = try? vault.addLateVoiceSummary(path: late.path, summary: summary, tasks: tasks,
                                               intoDay: late.day.flatMap { DateOnly($0) })
            Self.waiting.removeAll { $0 == late }
            model.reload()
        }
    }
}

extension AppModel {
    /// Build 348: files a recorded thought into the open vault and refreshes the lists.
    /// Nil when no vault is open or it could not be written.
    func fileVoiceThought(_ thought: VoiceThought, into place: CaptureTarget = .inbox,
                          today: DateOnly = .today(), project: String? = nil) -> (title: String, path: String)? {
        guard let vault else { return nil }
        flushPendingEdits()
        do {
            let filed = try vault.fileVoiceThoughtNote(thought, today: today, into: place, project: project)
            reload()
            return filed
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
        case .saved(let title, let tasks): return "saved \"\(title)\", \(tasks) tasks"
        case .kept: return "kept, to be filed when PARAGON next opens the notes"
        case .lost: return "NOT saved, the words could not be kept"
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
