import SwiftUI
import ParagonCore

/// A light markdown renderer: headings, lists, tasks (toggle in place), quotes, code and inline styles.
/// `[[Wikilinks]]` become tappable and open the linked note.
struct MarkdownPreview: View {
    @EnvironmentObject private var model: AppModel
    let note: Note
    let beforeToggle: () -> Void
    /// Build 318: the vault's folder, so pictures and PDFs can be shown. Nil on paper.
    var root: URL? = nil
    /// Build 420: the Archive folder's name, for a link added while the note was archived.
    var archiveFolder: String? = nil

    static let linkScheme = "amspara"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                    render(block)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .textSelection(.enabled)
        }
        .environment(\.openURL, OpenURLAction { url in
            guard url.scheme == Self.linkScheme else { return .systemAction }
            let reference = url.host.flatMap { $0.removingPercentEncoding } ?? ""
            if !reference.isEmpty { model.open(reference: reference) }
            return .handled
        })
    }

    // MARK: Blocks

    enum Block {
        case heading(level: Int, text: String)
        case task(TaskItem)
        /// A `TB: 09:30-11:00 Title` line from the day's plan.
        case planBlock(PlanBlock)
        case bullet(indent: Int, text: String)
        case numbered(indent: Int, number: String, text: String)
        case quote(String)
        case code([String])
        case rule
        /// Build 318: a line that is one picture or one PDF of the vault.
        case attachment(SharedFiles.Attachment)
        case paragraph(String)
        case blank
    }

    /// Not private since round 8: the printed note (`NotePrint`) is made of the same blocks.
    var blocks: [Block] {
        var result: [Block] = []
        var codeLines: [String]?
        var paragraph: [String] = []
        // Build 420: a picture or PDF link of an archived note is read from where the note was.
        // From `root`, not the model: the printed note has no model.
        let places = root.map { LinkPlaces(for: note, root: $0, archiveFolder: archiveFolder) }
        // Only the blocks Plan and Today count: a line with times under `## Worked` or in his
        // journal is not one, and must not be drawn in the plan's orange (build 256).
        let planBlocks = DayPlan.blocksByLine(in: note)

        func flushParagraph() {
            if !paragraph.isEmpty {
                result.append(.paragraph(paragraph.joined(separator: " ")))
                paragraph = []
            }
        }

        let twins = Dictionary(note.tasks.map { ($0.lineIndex, $0.twin) }, uniquingKeysWith: { a, _ in a })
        for (i, raw) in note.lines.enumerated() {
            let line = String(raw)
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~") {
                if let code = codeLines {
                    result.append(.code(code))
                    codeLines = nil
                } else {
                    flushParagraph()
                    codeLines = []
                }
                continue
            }
            if codeLines != nil {
                codeLines?.append(line)
                continue
            }
            if trimmed.isEmpty {
                flushParagraph()
                result.append(.blank)
                continue
            }
            if var task = TaskParser.parse(line: line, lineIndex: i) {
                task.twin = twins[i] ?? 0
                flushParagraph()
                result.append(.task(task))
                continue
            }
            // A plan line carries no bullet since build 152, so without this it would be swept
            // into a paragraph with the line above it and the two drawn on one row.
            if let plan = planBlocks[i] {
                flushParagraph()
                result.append(.planBlock(plan))
                continue
            }
            if let attachment = SharedFiles.attachment(inLine: line, notePath: note.relativePath, places: places) {
                flushParagraph()
                result.append(.attachment(attachment))
                continue
            }
            // Build 346 (his picture): a heading still being written ("##" and nothing after it)
            // showed as the two signs on their own line. It shows nothing until it has words.
            if (1...6).contains(trimmed.count), trimmed.allSatisfy({ $0 == "#" }) {
                flushParagraph()
                continue
            }
            let level = Self.headingLevel(trimmed)
            if level > 0 {
                flushParagraph()
                let text = String(trimmed.dropFirst(level)).trimmingCharacters(in: .whitespaces)
                result.append(.heading(level: level, text: text))
                continue
            }
            if trimmed == "---" || trimmed == "***" || trimmed == "___" {
                flushParagraph()
                result.append(.rule)
                continue
            }
            if trimmed.hasPrefix("> ") || trimmed == ">" {
                flushParagraph()
                result.append(.quote(String(trimmed.dropFirst(1)).trimmingCharacters(in: .whitespaces)))
                continue
            }
            let indent = line.prefix { $0 == " " || $0 == "\t" }.count
            if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") || trimmed.hasPrefix("+ ") {
                flushParagraph()
                result.append(.bullet(indent: indent, text: String(trimmed.dropFirst(2))))
                continue
            }
            if let dot = trimmed.firstIndex(of: "."), trimmed[..<dot].allSatisfy(\.isNumber), !trimmed[..<dot].isEmpty,
               trimmed.index(after: dot) < trimmed.endIndex, trimmed[trimmed.index(after: dot)] == " " {
                flushParagraph()
                result.append(.numbered(indent: indent, number: String(trimmed[..<dot]),
                                        text: String(trimmed[trimmed.index(dot, offsetBy: 2)...])))
                continue
            }
            paragraph.append(trimmed)
        }
        if let code = codeLines { result.append(.code(code)) }
        flushParagraph()
        return result
    }

    private static func headingLevel(_ line: String) -> Int {
        var count = 0
        for ch in line {
            if ch == "#" { count += 1 } else { break }
        }
        guard count > 0, count <= 6, line.dropFirst(count).first == " " else { return 0 }
        return count
    }

    // MARK: Rendering

    @ViewBuilder
    func render(_ block: Block) -> some View {
        switch block {
        case .heading(let level, let text):
            inline(text)
                .font(headingFont(level))
                .padding(.top, level <= 2 ? 8 : 4)
        case .task(let task):
            TaskRow(ref: TaskRef(notePath: note.relativePath, noteTitle: note.displayTitle, task: task), showNote: false) {
                beforeToggle()
                model.toggle(TaskRef(notePath: note.relativePath, noteTitle: note.displayTitle, task: task))
            }
            .padding(.leading, CGFloat(task.indentLevel) * 14)
            // The task's own identity, not the place in the page: an open Rename field never
            // passes to the task that moved into this row's place.
            .id(TaskRef(notePath: note.relativePath, noteTitle: "", task: task).id)
        case .planBlock(let plan):
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(plan.timeText)
                    .font(Txt.value.monospacedDigit())
                    .foregroundStyle(Theme.planBlockTint.capsuleWords)
                inline(plan.title)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 3)
            .padding(.horizontal, 8)
            .background(Theme.planBlockTint.opacity(0.10), in: RoundedRectangle(cornerRadius: 6))
        case .bullet(let indent, let text):
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("•")
                inline(text)
            }
            .padding(.leading, CGFloat(indent) * 8)
        case .numbered(let indent, let number, let text):
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(number).")
                inline(text)
            }
            .padding(.leading, CGFloat(indent) * 8)
        case .quote(let text):
            HStack(spacing: 8) {
                Rectangle().fill(Color.secondary.opacity(0.4)).frame(width: 3)
                inline(text).foregroundStyle(.soft)
            }
        case .code(let lines):
            Text(lines.joined(separator: "\n"))
                .font(Txt.mono)
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 6))
        case .rule:
            Divider()
        case .attachment(let attachment):
            AttachmentBlock(attachment: attachment, root: root)
        case .paragraph(let text):
            inline(text)
        case .blank:
            Spacer().frame(height: 2)
        }
    }

    /// 1.0: the same steps the editor draws, so switching between Edit and Read never
    /// reflows the note: 22 / 18 / 15 semibold on the Mac, Apple's title2 / title3 / headline
    /// on the iPhone (`Txt.Editor`).
    private func headingFont(_ level: Int) -> Font {
        switch level {
        case 1: return Font.system(size: Txt.Editor.h1, weight: .semibold)
        case 2: return Font.system(size: Txt.Editor.h2, weight: .semibold)
        default: return Font.system(size: Txt.Editor.h3, weight: .semibold)
        }
    }

    /// Inline markdown with wikilinks turned into `amspara://` links.
    func inline(_ text: String) -> Text {
        let converted = Self.convertWikilinks(text)
        if let attributed = try? AttributedString(markdown: converted, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)) {
            return Text(attributed)
        }
        return Text(text)
    }

    static let wikilinkRegex = try! NSRegularExpression(pattern: #"\[\[([^\]\|#]+)(?:#[^\]\|]*)?(?:\|([^\]]*))?\]\]"#)

    static func convertWikilinks(_ text: String) -> String {
        let ns = text as NSString
        var out = ns
        for m in wikilinkRegex.matches(in: text, range: NSRange(location: 0, length: ns.length)).reversed() {
            let target = ns.substring(with: m.range(at: 1)).trimmingCharacters(in: .whitespaces)
            let alias = m.range(at: 2).location == NSNotFound ? target : ns.substring(with: m.range(at: 2))
            let encoded = target.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? target
            out = out.replacingCharacters(in: m.range, with: "[\(alias)](\(linkScheme)://\(encoded))") as NSString
        }
        return out as String
    }
}
