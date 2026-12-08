import SwiftUI
import ParagonCore

/// What a sync did, or what one would do. The same sheet serves both.
struct SyncReportView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let report = model.reportToShow
        let preview = model.reportIsPreview
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                MarkLabel(preview ? "If you sync now" : "Last sync", preview ? "eye" : "arrow.triangle.2.circlepath", text: .body)
                    .font(Txt.listTitle)
                Spacer()
                if let finished = report?.finishedAt {
                    Text(DayWords.time(finished))
                        .foregroundStyle(.soft)
                }
            }
            .padding(14)
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if let report {
                        if report.changeCount == 0 {
                            MarkLabel("Nothing to change. Notes and Reminders already match.", "checkmark.circle")
                                .foregroundStyle(.soft)
                        } else {
                            rows(report)
                        }
                        if !report.conflicts.isEmpty {
                            section("Changed in both places", report.conflicts, icon: "exclamationmark.triangle", tint: Theme.attention.ink)
                        }
                        if !report.warnings.isEmpty {
                            section("Worth knowing", report.warnings, icon: "info.circle", tint: .secondary)
                        }
                        Text("\(report.notesSynced) note\(report.notesSynced == 1 ? "" : "s") take part in the sync. Goals and archived notes never do.")
                            .font(Txt.label)
                            .foregroundStyle(.faint)
                    } else {
                        Text("No sync has run yet")
                            .font(Txt.label)
                            .foregroundStyle(.soft)
                    }
                }
                .padding(14)
            }
            Divider()
            HStack {
                if preview {
                    Text("Nothing was changed. This was a rehearsal on a copy.")
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                }
                Spacer()
                if preview {
                    Button("Sync now") {
                        dismiss()
                        Task { await model.syncNow() }
                    }
                    .keyboardShortcut(.defaultAction)
                }
                Button(preview ? "Not yet" : "Done") { dismiss() }
                    .keyboardShortcut(preview ? .cancelAction : .defaultAction)
            }
            .padding(14)
        }
        .frame(minWidth: 420, minHeight: 320)
    }

    @ViewBuilder
    private func rows(_ report: SyncReport) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            row("Reminders created", report.remindersCreated, "plus.circle", .green)
            row("Reminders updated", report.remindersUpdated, "pencil.circle", .blue)
            row("Reminders deleted", report.remindersDeleted, "minus.circle", .red)
            row("Tasks added to notes", report.tasksCreated, "text.badge.plus", .green)
            row("Tasks updated in notes", report.tasksUpdated, "text.badge.checkmark", .blue)
            row("Tasks cancelled in notes", report.tasksCancelled, "xmark.circle", .secondary)
            row("Task markers assigned", report.idsAssigned, "tag", .secondary)
        }
    }

    @ViewBuilder
    private func row(_ title: String, _ count: Int, _ icon: String, _ tint: Color) -> some View {
        if count > 0 {
            HStack(spacing: 8) {
                MarkImage(icon).foregroundStyle(tint)
                Text(title)
                Spacer()
                Text("\(count)").monospacedDigit().fontWeight(.medium)
            }
        }
    }

    private func section(_ title: String, _ lines: [String], icon: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            MarkLabel(title, icon, text: .footnote)
                .font(Txt.label.weight(.medium))
                .foregroundStyle(tint)
            ForEach(lines, id: \.self) { line in
                Text(line)
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
