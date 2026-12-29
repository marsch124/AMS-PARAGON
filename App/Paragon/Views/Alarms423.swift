import SwiftUI
import ParagonCore

/// Build 423, "Alarms you can trust": the bell and its words. **A bell means one thing in the
/// whole app: Apple Reminders rings for this, at the time beside it.** It is drawn only from
/// what Reminders gave back at the last sync and only while that time is still to come;
/// everything else says "No alarm yet" in words, without the bell.
@MainActor
enum AlarmWords {
    /// The question asked once on each device.
    static var question: String {
        "A date rings at 09:00, a time at its time, a project's deadline 7 days and 1 day before. "
            + "PARAGON then syncs with Apple Reminders every \(Alarms.standardMinutes) minutes on \(AppModel.thisDevice), like Sync now. "
            + "Change it in Settings \u{203A} Reminders sync."
    }

    /// "Mac", "iPad" or "iPhone": the word after "this" in the Settings lines.
    static var deviceKind: String {
        #if os(macOS)
        return "Mac"
        #else
        return UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
        #endif
    }

    /// What PARAGON cannot know, said once in Settings.
    static let limits = "PARAGON cannot see whether Reminders may show notifications on a device, or whether a Focus hides them."

    /// Under a project's deadline: the days before it that still ring.
    static func deadline(_ dates: [Date], due: DateOnly) -> String {
        // "Mon 25 Jan 09:00" → the days, and the time once when it is the same for all.
        let parts = dates.map { Alarms.words(for: $0, due: nil) }.map { words -> (day: String, time: String) in
            guard let cut = words.lastIndex(of: " ") else { return (words, "") }
            return (String(words[..<cut]), String(words[words.index(after: cut)...]))
        }
        guard let time = parts.first?.time, parts.allSatisfy({ $0.time == time }) else {
            return "Alarm " + parts.map { "\($0.day) \($0.time)" }.joined(separator: " and ")
        }
        return "Alarm \(parts.map(\.day).joined(separator: " and ")), \(time)"
    }
}

/// The question of build 423, on PARAGON's question card. **Only a press on Turn on or Not
/// now is an answer** (second review: a stray tap beside the card was stored as "no" for
/// good). A tap on the dimmed page, and Escape on the Mac, close it for this run; it comes
/// back at the next start.
struct AlarmQuestionCard: View {
    @ObservedObject var model: AppModel

    var body: some View {
        QuestionCardShell(cardID: "alarms.card", dismiss: { model.putOffAlarmQuestion() }) {
            Text("Alarms for tasks with a date?")
                .font(Txt.sectionTitle)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(AlarmWords.question)
                .font(Txt.value)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 3)
            Button { model.answerAlarmQuestion(turnOn: true) } label: {
                Text("Turn on").lineLimit(1).minimumScaleFactor(0.8)
            }
            .buttonStyle(MainButtonStyle(color: ParaKind.project.tint))
            .keyboardShortcut(.defaultAction)
            .padding(.top, 14)
            .accessibilityIdentifier("alarms.turnOn")
            Button("Not now") { model.answerAlarmQuestion(turnOn: false) }
                .buttonStyle(.plain)
                .font(Txt.value)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .fixedSize()
                .padding(.top, 12)
                .padding(.bottom, 2)
                .accessibilityIdentifier("alarms.notNow")
            // Escape on the Mac: later, not "no".
            Button("") { model.putOffAlarmQuestion() }
                .keyboardShortcut(.cancelAction)
                .frame(width: 0, height: 0)
                .opacity(0)
                .accessibilityHidden(true)
        }
    }
}

/// On a task's row, after its date: the bell and the time it rings, or "No alarm yet".
struct AlarmFact: View {
    let shown: Alarms.Shown
    let due: DateOnly?

    var body: some View {
        switch shown {
        case .rings(let at):
            RowFact(Alarms.words(for: at, due: due), "bell")
                .rowTint(Color.secondary)
                .accessibilityLabel("Alarm \(Alarms.words(for: at, due: due))")
                .accessibilityIdentifier("task.alarm")
        case .noAlarmYet:
            Text("No alarm yet")
                .lineLimit(1)
                .fixedSize()
                .foregroundStyle(.soft)
                .accessibilityIdentifier("task.noAlarm")
        case .nothing:
            EmptyView()
        }
    }
}

/// On a project's page, beside its deadline: the bell with the days that still ring, or
/// "No alarm yet" while the deadline is ahead and Reminders has no alarm for it.
struct ProjectAlarmFact: View {
    @ObservedObject var model: AppModel
    let note: Note

    var body: some View {
        if let due = note.dueDate, !note.isArchived, due >= .today() {
            let dates = model.deadlineAlarmDates(for: note)
            if !dates.isEmpty {
                MarkLabel(AlarmWords.deadline(dates, due: due), "bell", text: .footnote)
                    .font(Txt.label)
                    .foregroundStyle(.secondary)
                    // One element with its words as the label: on GitHub's simulator the line read
                    // as empty (run 52553389120), and a screen reader gets one sentence.
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(AlarmWords.deadline(dates, due: due))
                    .accessibilityIdentifier("project.alarm")
                    .help("Apple Reminders rings then, in the list \u{201C}\(Alarms.deadlineList)\u{201D}.")
            } else if let words = model.deadlineAlarmWords(for: note) {
                Text(words)
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .accessibilityIdentifier("project.noAlarm")
                    .help("A deadline rings 7 days and 1 day before, once Reminders sync has set the alarms.")
            }
        }
    }
}

/// Settings › Reminders sync: what this device does about alarms, and a device that can take
/// one off. Never "update it": it names the device and says what differs.
struct AlarmSettingsLines: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // No bell here (second review): the bell is only drawn where Reminders rings.
            Text(Alarms.settingsWords(model.alarmChoice, device: AlarmWords.deviceKind, hasAccess: model.hasRemindersAccess))
                .accessibilityIdentifier("settings.alarms")
            if let older = Alarms.olderDeviceWords(model.olderAlarmDevices) {
                Text(older).accessibilityIdentifier("settings.alarms.older")
            }
            Text(AlarmWords.limits)
        }
        .font(Txt.label)
        .foregroundStyle(.soft)
        .fixedSize(horizontal: false, vertical: true)
    }
}
