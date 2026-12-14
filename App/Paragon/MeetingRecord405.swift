import SwiftUI
import ParagonCore
#if os(iOS)
import UIKit
#endif

// Build 405: **Record notes** on a calendar event (his pick, 14 December 2026).
//
// A press on an event's menu opens the recording PARAGON already has (Record a Thought: the
// live page on the iPhone and iPad, the floating card on the Mac) in meeting mode. The page
// already knows the meeting: its name and the people invited, a short brief from earlier
// notes, and where the finished note goes. The rules are in Core (`MeetingContext`,
// `MeetingProject`, `MeetingBrief`), with tests; here is only what shows and what starts.
//
// - `MeetingNow` holds the meeting of the recording that runs (nil for a plain thought).
// - `AppModel.recordNotes(for:)` is the action.
// - `MeetingBox` is the box at the top of the page and the card.

/// The meeting the running recording belongs to. The one recorder sets it at every start
/// (nil for a plain thought), and reads it at Stop.
@MainActor
final class MeetingNow: ObservableObject {
    static let shared = MeetingNow()
    @Published var context: MeetingContext?
    /// Set at filing: the note's line and actions really went into the project.
    @Published var filedInProject = false

    /// The project's name for the page's words; once saved, only when it really went there.
    func projectTitle(saved: Bool) -> String? {
        guard let title = context?.projectTitle, !title.isEmpty else { return nil }
        return saved && !filedInProject ? nil : title
    }
}

extension AppModel {
    /// The projects a meeting can belong to: the open ones.
    private var meetingProjects: [Note] {
        notes.filter { $0.kind == .project && !$0.isArchived && !$0.isEnded }
    }

    /// What the recording page knows about an event before it starts.
    func meetingContext(for event: CalendarEvent) async -> MeetingContext {
        let projects = meetingProjects
        let project = MeetingProject.match(name: event.title, projects: projects.map(\.title)).map { projects[$0] }
        let earlier = notes.filter { $0.kind != .inbox }
        let name = event.title
        let projectTitle = project?.title
        // Plain text search over every note: off the main thread, so the press never waits.
        let brief = await Task.detached(priority: .userInitiated) {
            MeetingBrief.lines(for: name, project: projectTitle, in: earlier)
        }.value
        return MeetingContext(name: name, people: event.people, brief: brief,
                              projectTitle: projectTitle, projectPath: project?.relativePath)
    }

    /// **Record notes** on a calendar event.
    func recordNotes(for event: CalendarEvent) {
        guard #available(iOS 26.0, macOS 26.0, *) else {
            flash("\(MeetingContext.action) needs \(DeviceWords.holds ? "iOS" : "macOS") 26 or newer.")
            return
        }
        let recorder = VoiceRecorder.shared
        guard !recorder.isRecording else {
            flash("A recording is running. Stop it first, then press \(MeetingContext.action) again.", seconds: 4)
            return
        }
        Task { @MainActor in
            let meeting = await meetingContext(for: event)
            #if os(iOS)
            // As a press on Record a Thought: the page must not open under a sheet.
            VoiceRecorder.pressStarting = true
            defer { VoiceRecorder.pressStarting = false }
            if activeSheet == .voiceCheck { activeSheet = nil }
            dropWaitingVoiceCheck()
            do {
                try await recorder.start(into: .inbox, meeting: meeting)
            } catch {
                VoiceLog.note("Record notes ended with: \(error.localizedDescription)")
                flash("Recording could not start: \(error.localizedDescription)", seconds: 6)
            }
            #else
            do {
                try await recorder.start(into: .inbox, meeting: meeting)
            } catch {
                VoiceCardCenter.shared.show(VoiceCardState(stage: .nothing, words: error.localizedDescription, title: "",
                                                           tasksFound: 0, length: "", intoToday: false),
                                            startedAt: Date(), closes: true)
            }
            #endif
        }
    }
}

/// The meeting at the top of the recording page (and, small, of the Mac's card): its name, the
/// people invited, up to three lines from earlier notes, and where the note goes.
struct MeetingBox: View {
    let meeting: MeetingContext
    /// The recording goes to today's note (he started or stops it that way).
    var intoToday = false
    /// The Mac's small card: smaller words, two brief lines at most stay readable there.
    var small = false

    /// The calendar blue a meeting has everywhere on the recording page.
    static let blue = Color(red: 0.522, green: 0.718, blue: 0.922) // the Meeting blue of the voice cards
    static let quiet = Color.white.opacity(0.65)

    var body: some View {
        VStack(alignment: .leading, spacing: small ? 3 : 5) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                MarkImage("calendar", size: small ? 13 : 17)
                    .foregroundStyle(Self.blue)
                    .accessibilityHidden(true)
                Text(meeting.name)
                    .font(small ? Txt.listTitle : Txt.sectionTitle)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("meeting.name")
            }
            Text(meeting.peopleLine)
                .font(small ? Txt.label : Txt.value)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("meeting.people")
            Text(MeetingContext.briefHeading)
                .font(Txt.label.weight(.semibold))
                .foregroundStyle(Self.blue)
                .padding(.top, 2)
            ForEach(Array(meeting.briefLines.enumerated()), id: \.offset) { index, line in
                Text(line)
                    .font(small ? Txt.label : Txt.list)
                    .foregroundStyle(meeting.brief.isEmpty ? Self.quiet : Color.white)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("meeting.brief.\(index)")
            }
            Text(MeetingContext.goesToLine(project: meeting.projectTitle, intoToday: intoToday))
                .font((small ? Txt.label : Txt.list).weight(.semibold))
                .lineLimit(1)
                .padding(.top, 2)
                .accessibilityIdentifier("meeting.goesTo")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(small ? 8 : 10)
        .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(Self.blue.opacity(0.16)))
        .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(Self.blue.opacity(0.45), lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("meeting.box")
    }
}
