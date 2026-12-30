import SwiftUI
import ParagonCore

/// Build 422: what the **Make project** page is opened with. The rules are in the Core
/// (`MakeProject`); here is what the model does with them.
struct MakeProjectDraft: Equatable {
    var source: MakeProject.Source
    /// The idea in his own words, shown at the top of the page and kept in the project.
    var words: String
    /// The name the page starts with.
    var name: String
    /// The recorded thought it came from (linked from the project).
    var voiceTitle: String?
    /// What stood under a line to sort; it goes into the project's Tasks.
    var taskLines: [String] = []
    /// A sentence for the top of the page when something about the idea needs saying.
    var remark: String?
}

extension AppModel {
    /// The slips of Make project (`MakeProjectSlips`), on this device only and one file per
    /// notes folder: a slip names places inside one folder.
    var makeProjectSlips: MakeProjectSlips? {
        guard let vault,
              let base = try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                      appropriateFor: nil, create: true) else { return nil }
        let folder = vault.rootURL.standardizedFileURL.path
        let mark = String(folder.utf8.reduce(UInt64(14_695_981_039_346_656_037)) { ($0 ^ UInt64($1)) &* 1_099_511_628_211 }, radix: 16)
        return MakeProjectSlips(fileURL: base.appendingPathComponent("AMS PARA", isDirectory: true)
            .appendingPathComponent("make-project-\(mark).json"))
    }

    /// Who "Shared with …" names on the page: the person he shares most projects with, and
    /// Anna when he shares none yet.
    var makeProjectSharesWith: String {
        var counts: [String: Int] = [:]
        for note in notes { for name in note.sharedWith { counts[name, default: 0] += 1 } }
        return counts.max { $0.value == $1.value ? $0.key > $1.key : $0.value < $1.value }?.key ?? "Anna"
    }

    // MARK: Opening the page

    /// **Make project…** on a captured note in the Inbox (a plain line, or the line of a
    /// recorded thought).
    func startMakeProject(fromInboxNote line: InboxNotes.Line) {
        // Only the line of a recorded thought is one: "[[Title]] — voice note, 0:37". Any other
        // line that starts with a link is his own words, and they all go into the project
        // (second review, point 3).
        if let link = VoiceThought.link(inInboxLine: line.text),
           link.rest.range(of: #"^(voice note|meeting), \d+:\d\d(:\d\d)?$"#, options: .regularExpression) != nil,
           index.note(matching: link.title).map(isVoiceThought) ?? true {
            startMakeProject(fromVoiceTitle: link.title)
            return
        }
        openMakeProject(MakeProjectDraft(source: .inboxNote(words: line.text), words: line.text,
                                         name: MakeProject.suggestedName(from: line.text)))
    }

    /// **Make project…** on a line to sort in the Inbox.
    func startMakeProject(from ref: TaskRef) {
        flushPendingEdits()
        guard let source = note(at: ref.notePath), let live = source.liveTask(for: ref.task),
              let block = source.taskBlock(for: live), let under = source.linesForNoteOfItsOwn(from: live) else {
            errorMessage = VaultError.taskNotFound(ref.task.title).localizedDescription
            return
        }
        let title = Note.removingTag(Note.nextActionTag, from: live.title)
        openMakeProject(MakeProjectDraft(source: .inboxTask(mark: live.id, title: title, block: block), words: title,
                                         name: MakeProject.suggestedName(from: title), taskLines: under))
    }

    /// **Make project…** on a recorded thought: from its line in the Inbox, from its own page,
    /// and from the recording page after Stop.
    func startMakeProject(fromVoiceTitle title: String) {
        flushPendingEdits()
        let voice = index.note(matching: title)
        let text = voice?.text ?? ""
        let words = VoiceNoteText.fullText(of: text) ?? VoiceNoteText.summary(of: text) ?? ""
        var draft = MakeProjectDraft(source: .voiceNote(title: title), words: words,
                                     name: MakeProject.suggestedName(fromVoiceTitle: voice?.displayTitle ?? title),
                                     voiceTitle: title)
        if voice == nil {
            draft.remark = "The voice note is not on this device yet, so its words are not shown. The project will link to it."
        } else if words.isEmpty {
            draft.remark = "The voice note has no words yet. The project will link to it."
        }
        openMakeProject(draft)
    }

    /// From the recording page after Stop. A new title typed there is given to the note a
    /// moment later (build 414: the rename waits for its safety copy), so this waits for it:
    /// the project is then named after, keyed by and linked to the note as it is called now
    /// (second review, point 2).
    func startMakeProject(fromVoicePath path: String, renamedTo title: String? = nil, tries: Int = 0) {
        if isRenaming(path) {
            // A rename can wait a minute for a sync to end; then this gives up, in words.
            guard tries < 450 else {
                flash("The note is still getting its new title. Make project is on its line in the Inbox.", seconds: 8, showing: .section(.inbox))
                return
            }
            if tries == 5 { flash("Giving the note its new title\u{2026}", seconds: 4) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                self?.startMakeProject(fromVoicePath: path, renamedTo: title, tries: tries + 1)
            }
            return
        }
        // Build 425: only the rename's own failure ends this (a title that is taken: its
        // message is up, no page over it). Any other message: the page opens once it is closed.
        switch MakeProjectAfterRename.step(wanted: title, titleAtOldPlace: note(at: path)?.displayTitle,
                                           messageUp: errorMessage != nil, waitedOut: tries >= 450) {
        case .open:
            break
        case .stopRenameFailed:
            return
        case .hint:
            // He closed the message after a long while: one line, never under the message.
            flash("Make project is on the note's line in the Inbox.", seconds: 8, showing: .section(.inbox))
            return
        case .waitForMessage:
            DispatchQueue.main.asyncAfter(deadline: .now() + (tries >= 450 ? 1 : 0.2)) { [weak self] in
                self?.startMakeProject(fromVoicePath: path, renamedTo: title, tries: tries + 1)
            }
            return
        }
        // At its old place, or (after the rename) under the title it was given. Never "the
        // newest thought": that can be another one.
        let voice = note(at: path) ?? title.flatMap { index.note(matching: $0) }
        if let voice, isVoiceThought(voice) {
            startMakeProject(fromVoiceTitle: voice.displayTitle)
        } else {
            flash("The note is not here yet. Make project is on its line in the Inbox.", seconds: 6, showing: .section(.inbox))
        }
    }

    /// True when a note is a recorded thought, so its page offers Make project.
    func isVoiceThought(_ note: Note) -> Bool {
        note.declaredKind == .resource && note.frontmatter.string("source") == "voice" && !note.isArchived
            && !note.isConflictCopy && !isWorkNote(note)
    }

    private func openMakeProject(_ draft: MakeProjectDraft) {
        // One page at a time: a second press while it is up must not swap the idea under it.
        guard vault != nil, activeSheet != .makeProject else { return }
        // A second press on an idea that is a project already: no second project, no questions
        // again. Its line goes out of the Inbox and the project opens.
        let draft = current(draft)
        if let made = madeAlready(from: draft) {
            // A line to sort that was reworded since its project was made: its new words are
            // nowhere else, so it stays and he is told (second review, third pass).
            if case .inboxTask(_, let title, _) = draft.source, !title.isEmpty,
               made.text.range(of: title, options: .caseInsensitive) == nil {
                flash("The project \u{201C}\(made.displayTitle)\u{201D} was made from this line, and the line was changed since. It stays in the Inbox.", seconds: 8)
                show(note(at: made.relativePath) ?? made)
                return
            }
            // The slip carries the key the project was made under, whatever the line's is now.
            var slip = makeSlip(for: draft, project: made)
            slip.key = made.frontmatter.string(MakeProject.fromKey) ?? slip.key
            var left: (before: Note, after: Note)?
            if let vault, case .finished(let took) = vault.settle(slip, project: made, took: { left = ($0, $1) }), took {
                reload()
                if let left { taskLinesLeft(before: left.before, after: left.after) }
            }
            flash("This idea is the project \u{201C}\(made.displayTitle)\u{201D} already.")
            show(note(at: made.relativePath) ?? made)
            return
        }
        makeProjectDraft = draft
        if activeSheet == nil {
            afterUpdate { self.activeSheet = .makeProject }
        } else {
            openWhenFree(.makeProject)
        }
    }

    /// The project this idea was made into already, under any key it may have had.
    private func madeAlready(from draft: MakeProjectDraft) -> Note? {
        MakeProject.project(madeFrom: MakeProject.keys(for: draft.source), voiceTitle: draft.voiceTitle, in: notes)
    }

    /// The draft against the Inbox as it is now. A line to sort can change while the page is
    /// open: the sync writes its hidden id into it, another device edits it or adds a line
    /// under it. The line is found again (as it was, else by its id, else by its words when
    /// only one line says them), so the line that leaves is the one that is there now
    /// (second review, point 1).
    private func current(_ draft: MakeProjectDraft) -> MakeProjectDraft {
        guard case .inboxTask(let mark, let title, let block) = draft.source,
              let path = vault?.config.inboxFile, let inbox = note(at: path) else { return draft }
        let tasks = inbox.tasks
        func says(_ task: TaskItem) -> Bool { Note.removingTag(Note.nextActionTag, from: task.title) == title }
        var live = tasks.first { inbox.taskBlock(for: $0) == block }
        // By its id only while it still says the same: a reworded line is another thought by
        // now, and taking it out would lose the new words (second review, second pass).
        if live == nil, let mark, !mark.isEmpty { live = tasks.first { $0.id == mark && says($0) } }
        if live == nil {
            let same = tasks.filter { !$0.isDone && !$0.isSubtask && says($0) }
            if same.count == 1 { live = same[0] }
        }
        guard let live, let now = inbox.taskBlock(for: live), let under = inbox.linesForNoteOfItsOwn(from: live) else {
            return draft
        }
        var fresh = draft
        fresh.source = .inboxTask(mark: live.id, title: title, block: now)
        fresh.taskLines = under
        return fresh
    }

    /// Cancel: nothing was made, the idea stays where it is.
    func cancelMakeProject() {
        makeProjectDraft = nil
        if activeSheet == .makeProject { activeSheet = nil }
    }

    // MARK: Making it

    /// Where the idea's line is now, and how many lines just like it stand there.
    private func makeSlip(for draft: MakeProjectDraft, project: Note) -> MakeProject.Slip {
        let inboxPath = vault?.config.inboxFile
        var slip = MakeProject.Slip(key: MakeProject.key(for: draft.source), projectPath: project.relativePath,
                                    projectID: project.writtenProjectID ?? "", title: project.displayTitle, inboxPath: nil)
        guard let inboxPath, let inbox = note(at: inboxPath) ?? (try? vault?.loadNote(relativePath: inboxPath)) else {
            return slip
        }
        switch draft.source {
        case .inboxNote(let words):
            slip.noteWords = words
        case .inboxTask(_, _, let block):
            slip.taskBlock = block
        case .voiceNote(let title):
            // The thought's own line under Notes, as it stands there.
            slip.noteWords = InboxNotes.lines(in: inbox.text)
                .first { VoiceThought.link(inInboxLine: $0.text)?.title.caseInsensitiveCompare(title) == .orderedSame }?.text
        }
        let twins = MakeProject.twins(of: slip, in: inbox)
        // No such line (it was sorted or removed meanwhile): there is nothing to take out.
        if twins > 0 {
            slip.inboxPath = inboxPath
            slip.sameBefore = twins
        }
        return slip
    }

    /// **Make project.** Returns nil when the project is made (the page closes), else one
    /// sentence for the page: nothing was made, his answers are still in the fields.
    ///
    /// The order is the whole point: the slip, then the project in ONE write, then the idea's
    /// line. Closed anywhere in between, the next open finishes or forgets it
    /// (`finishMakeProjects`).
    func makeProject(from draft: MakeProjectDraft, answers: MakeProject.Answers) -> String? {
        flushPendingEdits()
        guard let vault, let slips = makeProjectSlips else { return "No notes folder is open, so nothing was made." }
        guard !vault.isArriving else {
            return "Your notes are still arriving from iCloud, so nothing was made. Try again in a moment."
        }
        let draft = current(draft)
        let key = MakeProject.key(for: draft.source)
        if madeAlready(from: draft) != nil {
            // Made a moment ago, by another press or another device.
            cancelMakeProject()
            openMakeProject(draft)
            return nil
        }
        let offersMap = seedboardOpensProjectMaps
        // Build 423: with the parts of his Project template. Whatever the template is, there
        // is a project; `made.remark` says when it was made without (never silently).
        let made: MakeProject.Made
        do {
            made = try vault.projectToMake(answers: answers, key: key, words: draft.words, voiceTitle: draft.voiceTitle,
                                           taskLines: draft.taskLines, mapLine: { id in
                guard offersMap, let link = self.mindMapLink(projectID: id, title: answers.name,
                                                             outline: MakeProject.outline(answers)) else { return nil }
                return Material.line(title: MakeProject.mapTitle, address: link.absoluteString)
            }, template: vault.projectTemplateForMake())
        } catch VaultError.noteAlreadyExists {
            return "There is a note with this name already. Give the project another name."
        } catch VaultError.invalidTitle {
            return "Give the project a name."
        } catch {
            return "Nothing was made: \(error.localizedDescription)"
        }
        let project = made.note
        let slip = makeSlip(for: draft, project: project)
        do {
            try slips.add(slip)
        } catch {
            return "PARAGON could not write on this device, so nothing was made: \(error.localizedDescription)"
        }
        do {
            try vault.save(project)
        } catch {
            slips.remove(key: key)
            return "The project could not be written, so nothing was made: \(error.localizedDescription)"
        }
        log("make project: \u{201C}\(project.displayTitle)\u{201D} written (\(key))")
        datesMayHaveChanged(written: project)   // build 425: its deadline and dated tasks
        var left: (before: Note, after: Note)?
        let settled = vault.settle(slip, project: project, took: { left = ($0, $1) })
        if settled != .later { slips.remove(key: key) }
        makeProjectDraft = nil
        if activeSheet == .makeProject { activeSheet = nil }
        reload()
        // A line that left the Inbox here is told to the sync the way every other removal in
        // the app is (after the reload: what moved into the project is not "removed").
        if let left { taskLinesLeft(before: left.before, after: left.after) }
        let written = note(at: project.relativePath) ?? project
        let fromInbox: Bool = { if case .voiceNote = draft.source { return false } else { return true } }()
        let remark = made.remark.map { " " + $0 } ?? ""
        if remark != "" { log("make project: \(remark.trimmingCharacters(in: .whitespaces))") }
        if settled == .later {
            flash("\u{201C}\(written.displayTitle)\u{201D} is made. Its line leaves the Inbox the next time PARAGON opens." + remark, seconds: remark.isEmpty ? 8 : 10)
        } else if fromInbox, settled == .finished(tookLine: false) {
            // Never silently: the project is there, and a line he may take for a second idea
            // may be too.
            flash("\u{201C}\(written.displayTitle)\u{201D} is a project now. Its line in the Inbox changed meanwhile and was not taken out. If it is still there, remove it by hand." + remark, seconds: remark.isEmpty ? 10 : 12)
        } else {
            let said = "\u{201C}\(written.displayTitle)\u{201D} is a project now." + remark
            // Build 423: Undo for about ten seconds, only here, where the idea is settled:
            // its line is out of the Inbox (or it never had one). `undoSlip` is nil when it
            // cannot be proven which lines left; then there is no Undo, and nothing is lost.
            if let undo = MakeProject.undoSlip(for: slip, words: draft.voiceTitle ?? slip.noteWords ?? draft.words, left: left) {
                offerUndo(ofMaking: undo, saying: said)
            } else if remark.isEmpty {
                flash(said)
            } else {
                flash(said, seconds: 8)
            }
        }
        show(written)
        return nil
    }

    /// The next open after the app was closed in the middle of Make project: each slip is
    /// finished (the project is there: its idea's line goes) or forgotten (no project: the
    /// idea is still in the Inbox). Called with every look at the waiting list.
    func finishMakeProjects() {
        guard let vault, !vault.isArriving, let slips = makeProjectSlips else { return }
        let waiting = slips.all()
        guard !waiting.isEmpty else { return }
        var took: [String] = []
        var left: [(before: Note, after: Note)] = []
        for slip in waiting {
            let place = vault.url(for: slip.projectPath)
            var project = try? vault.loadNote(relativePath: slip.projectPath)
            if project == nil, !slip.projectID.isEmpty { project = index.project(withID: slip.projectID) }
            // Its file is still coming from iCloud: not "never made". Ask again next time.
            if project == nil, CloudFiles.presence(of: place) == .away { continue }
            // Its file is there and cannot be read just now (half arrived, damaged): that is
            // not "never made" either. Kept for a week like a line that cannot be taken out.
            if project == nil, FileManager.default.fileExists(atPath: place.path) {
                if Date().timeIntervalSince(slip.at) > 7 * 86_400 { slips.remove(key: slip.key) }
                continue
            }
            switch vault.settle(slip, project: project, took: { left.append(($0, $1)) }) {
            case .notMade:
                log("make project: \u{201C}\(slip.title)\u{201D} was never written; its idea is still in the Inbox")
                slips.remove(key: slip.key)
            case .finished(let tookLine):
                if tookLine { took.append(slip.title) }
                else if slip.inboxPath != nil { log("make project: the line of \u{201C}\(slip.title)\u{201D} was out already or changed; left as it is") }
                slips.remove(key: slip.key)
            case .later:
                // Kept for a week, then let go: the project is there and so is its line, which
                // he can see and remove.
                if Date().timeIntervalSince(slip.at) > 7 * 86_400 { slips.remove(key: slip.key) }
            }
        }
        guard !took.isEmpty else { return }
        log("make project: finished \(took.count) after a restart")
        reload()
        for pair in left { taskLinesLeft(before: pair.before, after: pair.after) }
        flash(took.count == 1
              ? "\u{201C}\(took[0])\u{201D} was made into a project before PARAGON closed. Its line is out of the Inbox now."
              : "\(took.count) ideas were made into projects before PARAGON closed. Their lines are out of the Inbox now.",
              seconds: 8)
    }

    // MARK: The mind map's link

    /// The link that opens (or makes) a project's mind map in Seedboard, with his answers as
    /// its outline: `seedboard://project?board=<uuid>&project=<id>&title=<title>&outline=<lines>`.
    func mindMapLink(projectID: String, title: String, outline: String, board: UUID = UUID()) -> URL? {
        var parts = URLComponents()
        parts.scheme = "seedboard"
        parts.host = "project"
        var items = [URLQueryItem(name: "board", value: board.uuidString),
                     URLQueryItem(name: "project", value: projectID),
                     URLQueryItem(name: "title", value: Frontmatter.oneLine(title))]
        if !outline.isEmpty { items.append(URLQueryItem(name: "outline", value: outline)) }
        parts.queryItems = items
        // `URLComponents` leaves round brackets as they are, and a Material address may not
        // hold them (`Material.cleanAddress` takes them out, which would change the words).
        parts.percentEncodedQuery = parts.percentEncodedQuery?
            .replacingOccurrences(of: "(", with: "%28").replacingOccurrences(of: ")", with: "%29")
            .replacingOccurrences(of: "+", with: "%2B")
        return parts.url
    }
}
