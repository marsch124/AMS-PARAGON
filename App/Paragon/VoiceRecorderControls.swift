import Foundation
import ParagonCore
import AVFoundation
import Speech

// Round 350 (voice-controls): what the recorder does once a thought is filed — it is kept in
// the list of the newest thoughts (so it can be checked, or thrown away), and read aloud when
// Settings › Voice says so.
@available(iOS 26.0, macOS 26.0, *)
extension VoiceRecorder {
    func afterFiling(path: String, title: String, thought: VoiceThought, day: DateOnly, locale: String) {
        let model = AppModel.shared
        let waitsForCheck = VoiceSettings.checksFirst
        let filed = VoiceFiled(path: path, title: title, toToday: place == .today, day: day.description,
                               tasks: thought.finalTasks, duration: thought.duration, locale: locale,
                               madeAt: Date(), checked: !waitsForCheck)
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
            guard let locale = await SpeechTranscriber.supportedLocale(equivalentTo: wanted) else { return nil }
            await VoiceRecorder.reserve(locale)
            let transcriber = SpeechTranscriber(locale: locale, transcriptionOptions: [], reportingOptions: [], attributeOptions: [])
            do {
                if let install = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
                    try await install.downloadAndInstall()
                }
                let file = try AVAudioFile(forReading: url)
                let analyzer = SpeechAnalyzer(modules: [transcriber])
                let collect = Task { () -> String in
                    var text = ""
                    for try await result in transcriber.results {
                        text += String(result.text.characters)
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

    func fileKeptSounds() async {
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
            if case .done(let title, let summary, let tasks) = await Self.writeUp(words, locale: Locale(identifier: kept.locale), within: 60) {
                thought.title = title
                thought.summary = summary
                thought.tasks = VoiceThought.heardTasks(tasks, transcript: words, sameLanguage: true)
            }
            let day = kept.day.flatMap { DateOnly($0) } ?? DateOnly.today()
            if model.fileVoiceThought(thought, into: kept.day == nil ? .inbox : .today, today: day) != nil {
                Self.keptSounds.removeAll { $0 == kept }
                try? FileManager.default.removeItem(at: url)
                VoiceLog.note("A kept sound was written up and filed.")
                model.flash("A recording from earlier is now in the \(kept.day == nil ? "Inbox" : "daily note").", seconds: 5)
            }
        }
    }
}
