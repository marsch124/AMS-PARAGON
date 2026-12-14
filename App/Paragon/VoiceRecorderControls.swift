import Foundation
import ParagonCore
import AVFoundation
import Speech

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
final class SoundKeeper: @unchecked Sendable {
    private let lock = NSLock()
    private var file: AVAudioFile?
    let url: URL

    init(format: AVAudioFormat) {
        let folder = SoundKeeper.folder
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        url = folder.appendingPathComponent("sound-\(Int(Date().timeIntervalSince1970)).caf")
        file = try? AVAudioFile(forWriting: url, settings: format.settings,
                                commonFormat: format.commonFormat, interleaved: format.isInterleaved)
    }

    static var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Kept sounds", isDirectory: true)
    }

    func write(_ buffer: AVAudioPCMBuffer) {
        lock.lock(); defer { lock.unlock() }
        try? file?.write(from: buffer)
    }

    /// Closes the file and returns it (nil when nothing could be written).
    func finish() -> URL? {
        lock.lock(); defer { lock.unlock() }
        let had = file != nil
        file = nil
        return had && FileManager.default.fileExists(atPath: url.path) ? url : nil
    }
}

@available(iOS 26.0, macOS 26.0, *)
extension VoiceRecorder {
    struct KeptSound: Codable, Equatable {
        var file: String
        var recordedAt: Date
        var duration: TimeInterval
        var locale: String
        var day: String?
    }

    static let keptKey = "voiceKeptSounds"

    static var keptSounds: [KeptSound] {
        get {
            guard let data = UserDefaults.standard.data(forKey: keptKey) else { return [] }
            return (try? JSONDecoder().decode([KeptSound].self, from: data)) ?? []
        }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: keptKey) }
    }

    static func keepSound(_ url: URL, recordedAt: Date, duration: TimeInterval, locale: String, day: String?) {
        keptSounds.append(KeptSound(file: url.lastPathComponent, recordedAt: recordedAt, duration: duration,
                                    locale: locale, day: day))
    }

    /// The words of a kept sound, from Apple's speech model reading the file. Nil when the
    /// model is not here or it took longer than `within` seconds.
    static func words(fromSound url: URL, wanted: Locale, within seconds: Double) async -> String? {
        await VoiceRace.first(within: seconds, otherwise: nil as String?) { @MainActor () async -> String? in
            // Build 386: Swedish on his iPhone has no speech model, only the dictation model.
            let module: any SpeechModule
            let texts: () -> AsyncThrowingStream<(text: String, isFinal: Bool), Error>
            if let locale = await SpeechTranscriber.supportedLocale(equivalentTo: wanted) {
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
                return nil
            }
            do {
                if let install = try await AssetInventory.assetInstallationRequest(supporting: [module]) {
                    try await install.downloadAndInstall()
                }
                let file = try AVAudioFile(forReading: url)
                let analyzer = SpeechAnalyzer(modules: [module])
                let collect = Task { () -> String in
                    var text = ""
                    for try await result in texts() where result.isFinal {
                        text += result.text
                    }
                    return text
                }
                if let end = try await analyzer.analyzeSequence(from: file) {
                    try await analyzer.finalizeAndFinish(through: end)
                } else {
                    await analyzer.cancelAndFinishNow()
                }
                return try await collect.value.trimmingCharacters(in: .whitespacesAndNewlines)
            } catch {
                VoiceLog.note("Words from the kept sound: \(error.localizedDescription)")
                return nil
            }
        }
    }

    /// Kept sounds whose words could not be written at Stop: written and filed now, as if just
    /// recorded (their own time stays in the note). Called with the late summaries.
    @MainActor static var filingKept = false

    /// Build 386, **never lose what was said, even when PARAGON is closed mid-recording:** the
    /// sound is written to its file as it is heard, but its entry in the list of kept sounds
    /// is made only at Stop. A recording that iOS ended (or a crash) left a file with no entry.
    /// Files nobody lists, untouched for 2 minutes, get an entry now, so the words are written
    /// from them like any other kept sound.
    static func adoptUnfinishedSounds(except current: URL?) {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(at: SoundKeeper.folder, includingPropertiesForKeys: [.contentModificationDateKey, .creationDateKey]) else { return }
        let listed = Set(keptSounds.map(\.file))
        for url in files where url.pathExtension == "caf" && !listed.contains(url.lastPathComponent) && url.lastPathComponent != current?.lastPathComponent {
            let values = try? url.resourceValues(forKeys: [.contentModificationDateKey, .creationDateKey])
            let touched = values?.contentModificationDate ?? Date()
            guard Date().timeIntervalSince(touched) > 120 else { continue }
            guard let file = try? AVAudioFile(forReading: url), file.length > 0 else {
                try? fm.removeItem(at: url)
                continue
            }
            let seconds = Double(file.length) / file.processingFormat.sampleRate
            guard seconds >= 2 else { try? fm.removeItem(at: url); continue }
            let chosen = UserDefaults.standard.string(forKey: VoiceRecorder.languageKey) ?? ""
            let started = values?.creationDate ?? touched.addingTimeInterval(-seconds)
            keepSound(url, recordedAt: started, duration: seconds,
                      locale: chosen.isEmpty ? Locale.current.identifier : chosen, day: nil)
            VoiceLog.note("An unfinished recording was found (\(Int(seconds)) s) and will be written up.")
        }
    }

    func fileKeptSounds() async {
        if !isRecording && !isWriting { Self.adoptUnfinishedSounds(except: sound?.url) }
        // Build 375 (review): one run at a time, and never during a recording.
        guard !Self.keptSounds.isEmpty, !isRecording, !isWriting, !Self.filingKept else { return }
        Self.filingKept = true
        defer { Self.filingKept = false }
        let model = AppModel.shared
        await model.vaultOnceOpen()
        for kept in Self.keptSounds {
            if isRecording { return }
            let url = SoundKeeper.folder.appendingPathComponent(kept.file)
            guard FileManager.default.fileExists(atPath: url.path) else {
                Self.keptSounds.removeAll { $0 == kept }
                continue
            }
            guard let words = await Self.words(fromSound: url, wanted: Locale(identifier: kept.locale), within: 90),
                  !words.isEmpty else { continue }
            var thought = VoiceThought(transcript: words, recordedAt: kept.recordedAt, duration: kept.duration)
            thought.language = kept.locale
            thought.readWords(replacements: Self.savedWords(), linkTitles: model.voiceLinkTitles())
            if thought.isMeeting {
                // Build 402: a kept meeting is read whole too; when that takes longer it is
                // filed with its words now and written up like any late meeting.
                switch await Self.writeUpMeeting(words, locale: Locale(identifier: kept.locale), within: 60) {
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
            } else if case .done(let title, let summary, let tasks) = await Self.writeUp(words, locale: Locale(identifier: kept.locale), within: 60) {
                thought.title = title
                thought.summary = summary
                thought.tasks = VoiceThought.heardTasks(tasks, transcript: words, sameLanguage: true)
            }
            let day = kept.day.flatMap { DateOnly($0) } ?? DateOnly.today()
            if let filed = model.fileVoiceThought(thought, into: kept.day == nil ? .inbox : .today, today: day) {
                if thought.summaryPending {
                    Self.remember(LateSummary(path: filed.path, transcript: thought.transcript, locale: kept.locale,
                                              day: kept.day, meeting: true))
                }
                Self.keptSounds.removeAll { $0 == kept }
                try? FileManager.default.removeItem(at: url)
                VoiceLog.note("A kept sound was written up and filed.")
                model.flash("A recording from earlier is now in the \(kept.day == nil ? "Inbox" : "daily note").", seconds: 5, showing: .section(kept.day == nil ? .inbox : .calendar))
            }
        }
    }
}
