import Foundation

/// Build 423: **a project made with Make project takes the parts of his Project template**
/// (his yes of 29 Dec 2026), the same file + New › Project starts from.
///
/// - A heading of the template (level 2 or deeper) that is named like a part PARAGON writes
///   (Idea, Done when, Why, First step, What could stop it, Tasks, Material) gets that part's
///   lines under it, below whatever the template has there. The first of two same headings.
/// - A part with no heading of its own in the template is added the way build 422 adds it and
///   in 422's order: after the part that comes before it, or above the template's first part.
///   Material goes to the foot of the note, where the app adds it to any project.
/// - **Done when** goes under the template's **Outcome** when it has no "Done when" (`otherNames`).
/// - **The template's sample tasks stay out** (build 425, his yes of 29 Dec): every open task
///   line that stands in the template itself. A ticked or called-off line stays, and so does
///   everything that is not a task. + New › Project still starts with them.
/// - **A question that got its answer is not repeated** (build 425): under a heading that gets
///   an answer to Done when, Why, First step or What could stop it, the template's own plain
///   lines that end in a question mark go. Everything else under it stays.
/// - A heading of the template that gets no answer stays as the template has it.
/// - The template's facts (the lines between the `---` rules) are taken; the project's own
///   always win: a new id, the title, the deadline, who it is shared with, the idea it was
///   made from, today as its first day, kind project and status active.
/// - His words go in after the template's own `{{title}}` and `{{date}}` were filled, and all
///   of them have been through `MakeProject.plain`: an answer never becomes a heading, a task
///   or a fact of the note, and nothing in an answer is filled in.
///
/// **The project is made whatever the template is.** No template, an empty one, one that is
/// still with iCloud, one that would hide the first task (a code block that is never closed):
/// then the project is written as build 422 writes it, and when the template could not be
/// used he is told in one line (`TemplateRead.remark`).
public extension MakeProject {
    /// What became of reading his Project template.
    enum TemplateRead: Equatable, Sendable {
        /// The template's words (they may be empty).
        case text(String)
        /// There is no Project template in the folder: PARAGON's own form, nothing to say.
        case none
        /// Its contents are still with iCloud. It was asked for.
        case notHere
        /// The file is there and cannot be read.
        case unreadable

        /// The one line he is told after the project was made without the template.
        public var remark: String? {
            switch self {
            case .text, .none: return nil
            case .notHere: return "Made without your Project template: it has not arrived from iCloud yet."
            case .unreadable: return "Made without your Project template: it could not be read."
            }
        }
    }

    /// Said when the template was read and the first task could not be seen in the result.
    static let templateDidNotFit = "Made without your Project template: the first task could not be put into it."

    /// A project that was worked out, **not written yet**, and what to say about its template.
    struct Made: Equatable, Sendable {
        public var note: Note
        /// Nil when the template was used, or when there is none.
        public var remark: String?
    }

    /// The project with the parts of his template. Nil when the template is empty, or when
    /// the tasks could not be read back out of the result: the caller then writes 422's form.
    static func note(at relativePath: String, id: String, key: String, answers: Answers, words: String,
                     voiceTitle: String? = nil, taskLines: [String] = [], mapLine: String? = nil,
                     template: String, today: DateOnly) -> Note? {
        var text = template.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
        if text.hasPrefix("\u{FEFF}") { text.removeFirst() }
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let title = Frontmatter.oneLine(answers.name.trimmingCharacters(in: .whitespacesAndNewlines))
        // The day is filled by the app's own rule. The name is put in afterwards, by hand: a
        // name that holds "{{date}}" stays as he typed it, and a name never breaks a fact.
        let mark = "{{title}}"
        text = Templates.fill(text, title: mark, date: today)
        if !text.hasSuffix("\n") { text += "\n" }
        var note = Note(relativePath: relativePath, kind: .project, text: text, modifiedAt: nil)
        if note.frontmatter.isEmpty {
            note.frontmatter = Frontmatter.parse(facts(today: today).joined(separator: "\n") + "\n").frontmatter
        }
        for name in note.frontmatter.keys {
            switch note.frontmatter[name] {
            case .string(let value)? where value.contains(mark):
                note.frontmatter.set(name, value.replacingOccurrences(of: mark, with: title))
            case .list(let values)? where values.contains(where: { $0.contains(mark) }):
                note.frontmatter.set(name, list: values.map { $0.replacingOccurrences(of: mark, with: title) })
            default: break
            }
        }
        // At the front of a line a name like "# Roof" or "- [ ] list" would be a heading or a
        // task: there it goes in as plain words.
        let plainTitle = plain(title).joined(separator: " ")
        let own = withoutSampleTasks(note).map { line -> String in
            guard line.contains(mark) else { return line }
            let atFront = line.trimmingCharacters(in: .whitespaces).hasPrefix(mark)
            return line.replacingOccurrences(of: mark, with: atFront ? plainTitle : title)
        }
        let parts = chapters(answers: answers, words: words, voiceTitle: voiceTitle, taskLines: taskLines, mapLine: mapLine)
        // The tasks that stay in from the template: the ticked and called-off ones.
        let templateTasks = note.tasks.count - sampleTaskLines(note).count
        note.lines = fitting(parts, into: withoutAnsweredQuestions(own, parts: parts))

        // The project's own facts always win.
        note.frontmatter.set("type", ParaKind.project.frontmatterType)
        note.frontmatter.set("status", "active")
        note.frontmatter.set("created", today.description)
        // No deadline answered is no deadline: a day that stands in the template is not his.
        if answers.deadline == nil, note.frontmatter.string("due") != nil { note.frontmatter.set("due", "") }
        if answers.sharedWith.compactMap(SharedTasks.cleanName).isEmpty { note.frontmatter.remove("shared-with") }
        for stray in ["deleted", "deleted-from", "former-paths", "archived", PutBackStamp.key] { note.frontmatter.remove(stray) }
        setFacts(on: &note, title: title, id: id, key: key, answers: answers)

        // Read back: every task the plain form would have is a task here too. A template can
        // hide them (a code block that is never closed), and a hidden first task is a lost one.
        let wanted = Note(relativePath: relativePath, kind: .project,
                          text: (parts.first { $0.heading == tasksHeading }?.lines ?? []).joined(separator: "\n"),
                          modifiedAt: nil).tasks.map(\.title)
        let found = note.tasks.map(\.title)
        guard found.count >= templateTasks + wanted.count, wanted.allSatisfy(found.contains) else { return nil }
        return note
    }

    /// **A sample task**: a line of the template that the app reads as an open task, step or
    /// not, dated or not. By line number. (Not a line inside a code block: that is no task.)
    internal static func sampleTaskLines(_ template: Note) -> Set<Int> {
        Set(template.tasks.filter { $0.status == .open }.map(\.lineIndex))
    }

    /// The template's lines without its sample tasks. Of two empty lines that then meet, one goes.
    internal static func withoutSampleTasks(_ template: Note) -> [String] {
        dropping(sampleTaskLines(template), from: template.lines)
    }

    private static func dropping(_ gone: Set<Int>, from lines: [String]) -> [String] {
        guard !gone.isEmpty else { return lines }
        func blank(_ line: String) -> Bool { line.trimmingCharacters(in: .whitespaces).isEmpty }
        var kept: [String] = []
        var justDropped = false
        for (index, line) in lines.enumerated() {
            if gone.contains(index) {
                justDropped = true
                continue
            }
            if justDropped, blank(line), let last = kept.last, blank(last) { continue }
            justDropped = false
            kept.append(line)
        }
        return kept
    }

    /// The lines without the questions he answered (see the top of this file). Only between
    /// the heading and the next heading of any level.
    internal static func withoutAnsweredQuestions(_ lines: [String], parts: [Chapter]) -> [String] {
        let all = headings(in: lines)
        var gone = Set<Int>()
        for part in parts where [doneWhenHeading, whyHeading, firstStepHeading, obstaclesHeading].contains(part.heading) && !part.lines.isEmpty {
            let names = [part.heading] + (otherNames[part.heading] ?? [])
            guard let own = names.lazy.compactMap({ name in
                all.first { $0.level >= 2 && Note.isHeading(lines[$0.index], titled: name) }
            }).first else { continue }
            let stop = all.first { $0.index > own.index }?.index ?? lines.count
            // A code block under the heading is left whole.
            var fenced = false
            for index in (own.index + 1)..<max(stop, own.index + 1) {
                let words = lines[index].trimmingCharacters(in: .whitespaces)
                if words.hasPrefix("```") || words.hasPrefix("~~~") { fenced.toggle(); continue }
                let isPlain = !["- ", "* ", "+ ", ">", "|"].contains { words.hasPrefix($0) }
                if !fenced, isPlain, words.hasSuffix("?") { gone.insert(index) }
            }
        }
        return dropping(gone, from: lines)
    }

    /// A part of the template that is the same thing under another name: the standard Project
    /// template (and his own) asks "What does done look like?" under **Outcome**, which is the
    /// question **Done when**. The answer goes there when the template has no "Done when".
    static let otherNames: [String: [String]] = [doneWhenHeading: ["Outcome"]]

    /// The template's lines with PARAGON's parts put in. Internal, for the tests.
    internal static func fitting(_ parts: [Chapter], into template: [String]) -> [String] {
        var lines = template
        func blank(_ line: String) -> Bool { line.trimmingCharacters(in: .whitespaces).isEmpty }
        func isListLine(_ line: String) -> Bool {
            let words = line.trimmingCharacters(in: .whitespaces)
            return words.hasPrefix("- ") || words.hasPrefix("* ") || words.hasPrefix("+ ")
        }
        while let last = lines.last, blank(last) { lines.removeLast() }

        /// Where the part under the heading at `index` ends: the next heading of its level or
        /// a higher one, else the end of the note.
        func end(ofPartAt index: Int, in all: [(index: Int, level: Int)]) -> Int {
            guard let level = all.first(where: { $0.index == index })?.level else { return lines.count }
            return all.first { $0.index > index && $0.level <= level }?.index ?? lines.count
        }
        func heading(_ title: String, in all: [(index: Int, level: Int)]) -> (index: Int, level: Int)? {
            // Its own name first; else the name his template has for the same part.
            for name in [title] + (otherNames[title] ?? []) {
                if let found = all.first(where: { $0.level >= 2 && Note.isHeading(lines[$0.index], titled: name) }) { return found }
            }
            return nil
        }

        var atFoot: [Chapter] = []
        for (number, part) in parts.enumerated() {
            let all = headings(in: lines)
            if let own = heading(part.heading, in: all) {
                guard !part.lines.isEmpty else { continue }
                let stop = end(ofPartAt: own.index, in: all)
                var at = stop
                while at > own.index + 1, blank(lines[at - 1]) { at -= 1 }
                var block = part.lines
                // Straight under the last line of a list when it is a list line itself (the
                // first task under the template's sample tasks); else one empty line between.
                if at == own.index + 1 || !(isListLine(lines[at - 1]) && isListLine(block[0])) { block.insert("", at: 0) }
                if stop < lines.count { block.append("") }
                lines.replaceSubrange(at..<stop, with: block)
                continue
            }
            if part.heading == Material.heading {
                atFoot.append(part)
                continue
            }
            // No heading of its own: after the part that comes before it in 422's order, at
            // that part's level; with none before it, above the template's first part.
            var at = all.first { $0.level >= 2 }?.index ?? lines.count
            var level = 2
            for earlier in parts[..<number].reversed() {
                if let before = heading(earlier.heading, in: all) {
                    at = end(ofPartAt: before.index, in: all)
                    level = before.level
                    break
                }
            }
            var block = [String(repeating: "#", count: level) + " " + part.heading, ""]
            if !part.lines.isEmpty { block += part.lines + [""] }
            if at > 0, !blank(lines[at - 1]) { block.insert("", at: 0) }
            lines.insert(contentsOf: block, at: at)
        }
        for part in atFoot {
            if let last = lines.last, !blank(last) { lines.append("") }
            lines += ["## \(part.heading)", ""] + part.lines + [""]
        }
        while lines.count > 1, blank(lines[lines.count - 1]), blank(lines[lines.count - 2]) { lines.removeLast() }
        if let last = lines.last, !blank(last) { lines.append("") }
        return lines
    }

    /// The headings of a note's lines, without those inside a code block: the reader of tasks
    /// does not look into one either, so a part put under such a heading would be out of sight.
    private static func headings(in lines: [String]) -> [(index: Int, level: Int)] {
        var found: [(index: Int, level: Int)] = []
        var fenced = false
        for (index, line) in lines.enumerated() {
            let words = line.trimmingCharacters(in: .whitespaces)
            if words.hasPrefix("```") || words.hasPrefix("~~~") {
                fenced.toggle()
                continue
            }
            let level = Note.headingLevel(line)
            if !fenced, level > 0 { found.append((index, level)) }
        }
        return found
    }
}

public extension Vault {
    /// His Project template for Make project, **never waiting for iCloud**: a file whose
    /// contents are not on this device is asked for and reported as `.notHere`.
    func projectTemplateForMake() -> MakeProject.TemplateRead {
        let file = templatesURL.appendingPathComponent("\(TemplateFile.defaultName(for: .project)).md")
        if Vault.contentsNotHere(file) {
            CloudFiles.startDownload(file)
            return .notHere
        }
        guard FileManager.default.fileExists(atPath: file.path) else { return .none }
        guard let text = try? String(contentsOf: file, encoding: .utf8) else { return .unreadable }
        return .text(text)
    }

    /// Build 423: the project Make project is about to write, **not written yet**, with the
    /// parts of his Project template (see `projectToMake(answers:key:words:…)` for the rest).
    /// Whatever the template is, there is a project: `remark` says when it was made without.
    func projectToMake(answers: MakeProject.Answers, key: String, words: String, voiceTitle: String? = nil,
                       taskLines: [String] = [], mapLine: ((_ id: String) -> String?)? = nil,
                       template: MakeProject.TemplateRead, today: DateOnly = .today()) throws -> MakeProject.Made {
        // The map's line is worked out once (its link names a new board each time it is asked).
        var mapLineMade: String?
        let plainForm = try projectToMake(answers: answers, key: key, words: words, voiceTitle: voiceTitle,
                                          taskLines: taskLines, mapLine: { id in
            mapLineMade = mapLine?(id)
            return mapLineMade
        }, today: today)
        guard case .text(let text) = template else { return MakeProject.Made(note: plainForm, remark: template.remark) }
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return MakeProject.Made(note: plainForm, remark: nil)   // he emptied it: nothing to take
        }
        let id = plainForm.writtenProjectID ?? ProjectID.make()
        guard let fitted = MakeProject.note(at: plainForm.relativePath, id: id, key: key, answers: answers, words: words,
                                            voiceTitle: voiceTitle, taskLines: taskLines, mapLine: mapLineMade,
                                            template: text, today: today) else {
            return MakeProject.Made(note: plainForm, remark: MakeProject.templateDidNotFit)
        }
        return MakeProject.Made(note: fitted, remark: nil)
    }
}
