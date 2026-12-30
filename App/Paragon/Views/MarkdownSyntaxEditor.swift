import SwiftUI
import ParagonCore

#if os(macOS)
import AppKit
typealias PlatformFont = NSFont
typealias PlatformColor = NSColor
typealias PlatformImage = NSImage
#else
import UIKit
typealias PlatformFont = UIFont
typealias PlatformColor = UIColor
typealias PlatformImage = UIImage
#endif

/// The note editor: an ordinary text view that draws markdown as you type. Headings grow,
/// tasks get a coloured box, finished ones are struck through, and the syntax characters
/// fade into the background. The text itself is never changed, only how it looks.
struct MarkdownSyntaxEditor: View {
    @Binding var text: String
    var tint: Color = .accentColor
    /// Where a half-typed `[[link]]` is, and where on screen it is being typed, so the note
    /// screen can put the list of titles under the cursor. Nil when nothing is being typed.
    @Binding var linkDraft: LinkDraftOnScreen?
    /// Set by the note screen to put a chosen title in and move the cursor past it.
    @Binding var completion: LinkCompletion?
    /// A ⌘-click (a tap on the phone) on a finished `[[link]]`.
    var openLink: (String) -> Void = { _ in }
    /// The keys the list of titles wants while it is up. True means it was used.
    var onLinkKey: (LinkKey) -> Bool = { _ in false }
    /// Whether the text scrolls inside itself. False makes it ask for its full height and
    /// leaves the scrolling to whatever it is placed in — what the phone wants, so a tap is
    /// a tap rather than an argument between two scroll views. macOS ignores it: there the
    /// text view lives in its own NSScrollView, which builds 30/34 require.
    var scrolls: Bool = true
    /// Build 288/289: pictures in the text, and the pencil and photo buttons above the
    /// keyboard. Nil leaves them out (the template editor).
    var pictures: PictureHooks? = nil

    init(text: Binding<String>,
         tint: Color = .accentColor,
         linkDraft: Binding<LinkDraftOnScreen?> = .constant(nil),
         completion: Binding<LinkCompletion?> = .constant(nil),
         openLink: @escaping (String) -> Void = { _ in },
         onLinkKey: @escaping (LinkKey) -> Bool = { _ in false },
         scrolls: Bool = true,
         pictures: PictureHooks? = nil) {
        self.pictures = pictures
        _text = text
        self.tint = tint
        _linkDraft = linkDraft
        _completion = completion
        self.openLink = openLink
        self.onLinkKey = onLinkKey
        self.scrolls = scrolls
    }

    var body: some View {
        MarkdownTextViewRepresentable(text: $text, tint: tint, linkDraft: $linkDraft,
                                      completion: $completion, openLink: openLink,
                                      onLinkKey: onLinkKey, scrolls: scrolls, pictures: pictures)
    }
}

/// The keys the list of titles answers to.
enum LinkKey { case up, down, enter, escape }

/// A `[[` being typed, and the caret's place in the editor's own coordinates.
struct LinkDraftOnScreen: Equatable {
    let draft: WikiLinks.Draft
    /// The caret, from the top left of the editor.
    let caret: CGPoint
    /// How tall the line is, so the list can sit just below it.
    let lineHeight: CGFloat
}

/// A title the note screen wants written into the text.
struct LinkCompletion: Equatable {
    let draft: WikiLinks.Draft
    let title: String
}

/// The long-press (right-click) menu on a task's box (build 287).
enum BoxAction { case cancel, tomorrow }

/// Bold, italic and heading: the buttons above the keyboard and the Mac's Format menu.
enum FormatAction { case bold, italic, strike, heading }

/// Build 289: what the editor needs to show pictures in the text and to make new ones.
struct PictureHooks {
    /// The note, from the vault's root, so `../Sketches/…` can be found.
    var notePath: String
    /// Build 420: where the note was before, so a link written there still finds its file.
    var places: LinkPlaces? = nil
    var root: URL
    /// Raised when a picture file changed (a sketch drawn on again), so it is loaded afresh.
    var version: Int
    /// The pencil: a new sketch where the cursor is (an offset in the note's markdown).
    var sketch: (Int) -> Void
    /// The photo button: a photo where the cursor is; true for the camera, false for the library.
    var photo: (Int, Bool) -> Void
    /// A press on a picture in the text: its file, from the vault's root.
    var open: (String) -> Void
    /// Build 290: Caption… on a picture — where its link starts in the markdown, and the link.
    var caption: (Int, String) -> Void = { _, _ in }
    /// Build 290 (Mac): picture files dragged in from Finder, and where in the markdown.
    var drop: (Int, [URL]) -> Void = { _, _ in }
    /// Build 293/294: a pasted picture — where in the markdown, its data, and its file
    /// extension ("png" from the Mac, "jpg" from the iPhone and iPad).
    var paste: (Int, Data, String) -> Void = { _, _, _ in }
    /// Build 295: Copy words on a picture in the text — its file, from the vault's root.
    var copyWords: (String) -> Void = { _ in }
    /// Build 296: Show words — where the picture's link starts in the markdown, and its file.
    var showWords: (Int, String) -> Void = { _, _ in }
    /// Build 298: Make tasks — where the picture's link starts in the markdown, and its file.
    var makeTasks: (Int, String) -> Void = { _, _ in }
    /// Round 352: a box in the text ticked the task above it too (its last small step was
    /// ticked). The message to show, "All steps done, so “X” is done too." Not a picture
    /// hook, but this is the one bundle of closures the note screen hands the editor.
    var stepsDone: (String) -> Void = { _ in }
}

/// A picture shown in the text in place of its `![…](…)` line. The line itself rides along,
/// so the text handed back is the same markdown that was read.
final class PictureAttachment: NSTextAttachment {
    var link = ""
    var path = ""
    /// Build 318: a PDF, drawn as a row. It opens in Quick Look and has no picture menu.
    var isFile = false
}

/// Build 289: the markdown ⇄ what the editor shows. The editor holds one U+FFFC per picture
/// with a `PictureAttachment`; everything else is the markdown, character for character.
@MainActor
enum PictureText {
    nonisolated static let mark = "\u{FFFC}"
    nonisolated static let markChar: unichar = 0xFFFC
    static let maxHeight: CGFloat = 320

    /// The text to show, and where each picture goes in it.
    static func display(_ markdown: String, hooks: PictureHooks?, width: CGFloat,
                        cache: inout [String: PlatformImage]) -> (text: String, pictures: [(Int, PictureAttachment)]) {
        guard let hooks else { return (markdown, []) }
        // Build 318: PDFs ride the same way as pictures, each drawn as a row.
        let files = SharedFiles.pdfMatches(in: markdown, notePath: hooks.notePath, places: hooks.places)
        let fileLabels = Dictionary(files.map { ($0.range.location, $0.label) }, uniquingKeysWith: { a, _ in a })
        let matches = (Pictures.matches(in: markdown, notePath: hooks.notePath, places: hooks.places)
            + files.map { Pictures.Match(range: $0.range, path: $0.path) })
            .sorted { $0.range.location < $1.range.location }
        guard !matches.isEmpty else { return (markdown, []) }
        let ns = markdown as NSString
        var out = ""
        var placed: [(Int, PictureAttachment)] = []
        var last = 0
        for match in matches {
            out += ns.substring(with: NSRange(location: last, length: match.range.location - last))
            let attachment = PictureAttachment()
            attachment.link = ns.substring(with: match.range)
            attachment.path = match.path
            let fileLabel = fileLabels[match.range.location]
            attachment.isFile = fileLabel != nil
            let cacheKey = fileLabel.map { "pdf:" + match.path + "\n" + $0 } ?? match.path
            var image = cache[cacheKey]
            if image == nil {
                let loaded = fileLabel.map { AttachmentFiles.rowImage(path: match.path, label: $0, root: hooks.root, width: width) }
                    ?? picture(at: match.path, root: hooks.root, width: width)
                image = loaded.image
                if loaded.real { cache[cacheKey] = loaded.image }
            }
            if var image {
                // Build 290: the caption, small and grey under the picture.
                if !attachment.isFile, let caption = Pictures.caption(ofLink: attachment.link) {
                    image = captioned(image, caption)
                }
                attachment.image = image
                // A PDF's row is always its own size in points, whatever scale the image says.
                attachment.bounds = CGRect(origin: .zero, size: attachment.isFile ? AttachmentFiles.rowSize(width: width) : image.size)
            }
            placed.append(((out as NSString).length, attachment))
            out += mark
            last = NSMaxRange(match.range)
        }
        out += ns.substring(from: last)
        return (out, placed)
    }

    /// The markdown for what the editor holds: each picture back to its line. A U+FFFC
    /// without its picture (pasted from elsewhere) is dropped.
    nonisolated static func markdown(from storage: NSAttributedString) -> String {
        markdown(from: storage, upTo: storage.length)
    }

    nonisolated static func markdown(from storage: NSAttributedString, upTo end: Int) -> String {
        let ns = storage.string as NSString
        let stop = min(max(end, 0), ns.length)
        guard ns.range(of: mark).location != NSNotFound else { return ns.substring(to: stop) }
        var out = ""
        var last = 0
        var index = ns.range(of: mark, options: [], range: NSRange(location: 0, length: stop)).location
        while index != NSNotFound {
            out += ns.substring(with: NSRange(location: last, length: index - last))
            if let a = storage.attribute(.attachment, at: index, effectiveRange: nil) as? PictureAttachment { out += a.link }
            last = index + 1
            let next = ns.range(of: mark, options: [], range: NSRange(location: last, length: stop - last))
            index = next.location
        }
        return out + ns.substring(with: NSRange(location: last, length: stop - last))
    }

    /// The pictures in a text storage, to put back after restyling.
    nonisolated static func pictures(in storage: NSAttributedString, range: NSRange? = nil) -> [(Int, PictureAttachment)] {
        var found: [(Int, PictureAttachment)] = []
        storage.enumerateAttribute(.attachment, in: range ?? NSRange(location: 0, length: storage.length)) { value, range, _ in
            if let a = value as? PictureAttachment { found.append((range.location, a)) }
        }
        return found
    }

    /// After the whole string was set (a chosen [[title]] written in), the pictures go back on
    /// the U+FFFC marks in the order they were in: the completion never adds or removes one.
    nonisolated static func reattachInOrder(_ old: [(Int, PictureAttachment)], to storage: NSTextStorage) {
        let ns = storage.string as NSString
        var index = 0
        for i in 0..<ns.length where ns.character(at: i) == markChar {
            guard index < old.count else { break }
            storage.addAttribute(.attachment, value: old[index].1, range: NSRange(location: i, length: 1))
            index += 1
        }
    }

    nonisolated static func attach(_ pictures: [(Int, PictureAttachment)], to storage: NSTextStorage) {
        for (at, a) in pictures where at < storage.length && (storage.string as NSString).character(at: at) == markChar {
            storage.addAttribute(.attachment, value: a, range: NSRange(location: at, length: 1))
        }
    }

    /// The picture's file, made to fit the text and rounded; a grey box with words while iCloud
    /// has not sent it.
    static func picture(at path: String, root: URL, width: CGFloat) -> (image: PlatformImage, real: Bool) {
        let url = root.appendingPathComponent(path)
        if CloudFiles.isMissing(url) { CloudFiles.startDownload(url) }
        let maxWidth = max(min(width, 600), 120)
        guard let data = try? Data(contentsOf: url), let source = PlatformImage(data: data),
              source.size.width > 0, source.size.height > 0 else {
            return (placeholder(width: min(maxWidth, 260)), false)
        }
        let scale = min(maxWidth / source.size.width, maxHeight / source.size.height, 1)
        let size = CGSize(width: (source.size.width * scale).rounded(), height: (source.size.height * scale).rounded())
        return (rounded(source, size: size), true)
    }

    private static let placeholderSize = CGSize(width: 260, height: 44)
    private static let captionFont: CGFloat = 12

    /// The picture with its caption on one or two lines under it.
    static func captioned(_ image: PlatformImage, _ caption: String) -> PlatformImage {
        let width = max(image.size.width, 160)
        #if os(iOS)
        let attrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: captionFont),
                                                    .foregroundColor: UIColor.secondaryLabel]
        #else
        let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: captionFont),
                                                    .foregroundColor: NSColor.secondaryLabelColor]
        #endif
        let text = NSAttributedString(string: caption, attributes: attrs)
        let box = text.boundingRect(with: CGSize(width: width, height: 40),
                                    options: [.usesLineFragmentOrigin], context: nil)
        let textHeight = min(ceil(box.height), 32)
        let size = CGSize(width: width, height: image.size.height + 4 + textHeight)
        #if os(iOS)
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
            text.draw(with: CGRect(x: 0, y: image.size.height + 4, width: width, height: textHeight),
                      options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
        }
        #else
        return NSImage(size: size, flipped: true) { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size), from: .zero, operation: .sourceOver,
                       fraction: 1, respectFlipped: true, hints: nil)
            text.draw(with: CGRect(x: 0, y: image.size.height + 4, width: width, height: textHeight),
                      options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
            return true
        }
        #endif
    }

    #if os(iOS)
    static func rounded(_ source: UIImage, size: CGSize) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { _ in
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 8).addClip()
            source.draw(in: CGRect(origin: .zero, size: size))
        }
    }
    static func placeholder(width: CGFloat) -> UIImage {
        let size = CGSize(width: width, height: placeholderSize.height)
        let image = UIGraphicsImageRenderer(size: size).image { _ in
            UIColor.systemGray5.setFill()
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 8).fill()
            ("On its way from iCloud" as NSString).draw(at: CGPoint(x: 12, y: 13), withAttributes: [
                .font: UIFont.systemFont(ofSize: 13), .foregroundColor: UIColor.secondaryLabel])
        }
        return image
    }
    #else
    static func rounded(_ source: NSImage, size: CGSize) -> NSImage {
        NSImage(size: size, flipped: false) { rect in
            NSBezierPath(roundedRect: rect, xRadius: 8, yRadius: 8).addClip()
            source.draw(in: rect)
            return true
        }
    }
    static func placeholder(width: CGFloat) -> NSImage {
        let size = CGSize(width: width, height: placeholderSize.height)
        let image = NSImage(size: size, flipped: true) { rect in
            NSColor.quaternaryLabelColor.setFill()
            NSBezierPath(roundedRect: rect, xRadius: 8, yRadius: 8).fill()
            ("On its way from iCloud" as NSString).draw(at: CGPoint(x: 12, y: 13), withAttributes: [
                .font: NSFont.systemFont(ofSize: 13), .foregroundColor: NSColor.secondaryLabelColor])
            return true
        }
        return image
    }
    #endif
}

/// Turns the spans from the Core highlighter into text attributes.
enum MarkdownAttributes {
    // 1.0: the editor reads like a good book — the one scale in `Txt.Editor`: text 15, the
    // headings stepped 22 / 18 / 15 semibold, code 14 in Apple's monospaced font, and
    // comfortable line spacing. Edit and Read draw with the same numbers.
    static var baseSize: CGFloat { Txt.Editor.text }
    static var lineSpacing: CGFloat { Txt.Editor.lineSpacing }

    static var baseFont: PlatformFont { .systemFont(ofSize: baseSize) }
    static var monospaceFont: PlatformFont { .monospacedSystemFont(ofSize: Txt.Editor.code, weight: .regular) }

    static func headingFont(level: Int) -> PlatformFont {
        let sizes: [CGFloat] = [Txt.Editor.h1, Txt.Editor.h2, Txt.Editor.h3, baseSize, baseSize, baseSize]
        let size = sizes[min(max(level, 1), 6) - 1]
        return .systemFont(ofSize: size, weight: .semibold)
    }

    static var paragraphStyle: NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.lineSpacing = lineSpacing
        style.paragraphSpacing = Txt.Editor.paragraphSpacing
        return style
    }

    /// The attributes every character starts with.
    static func base(color: PlatformColor) -> [NSAttributedString.Key: Any] {
        [.font: baseFont, .foregroundColor: color, .paragraphStyle: paragraphStyle]
    }

    /// Applies the highlighting for `text` to a text storage that already holds it.
    static func apply(to storage: NSTextStorage, text: String, tint: PlatformColor,
                      primary: PlatformColor, secondary: PlatformColor, faint: PlatformColor,
                      hideMarkers: Bool = false, cursor: Int? = nil) {
        let whole = NSRange(location: 0, length: (text as NSString).length)
        let pictures = PictureText.pictures(in: storage)
        storage.beginEditing()
        storage.setAttributes(base(color: primary), range: whole)
        PictureText.attach(pictures, to: storage)
        // Very long notes are left plain: highlighting every keystroke would drag.
        if whole.length <= plainOver {
            let spans = MarkdownHighlight.spans(in: text)
            for span in spans {
                guard span.range.location >= 0, NSMaxRange(span.range) <= whole.length, span.range.length > 0 else { continue }
                storage.addAttributes(attributes(for: span.style, tint: tint, secondary: secondary, faint: faint), range: span.range)
            }
            // Build 286: the box is something to press, so it is drawn in the note's colour.
            for box in TaskBox.boxRanges(in: text) where NSMaxRange(box) <= whole.length {
                storage.addAttributes([.foregroundColor: tint,
                                       .font: PlatformFont.systemFont(ofSize: baseSize, weight: .bold)],
                                      range: box)
            }
            // Build 287, rich text: the `**`, `*` and `# ` step out of sight on every line but
            // the cursor's, so the note reads as formatted text. The file is never changed.
            if hideMarkers {
                let hidden: [NSAttributedString.Key: Any] = [.foregroundColor: PlatformColor.clear,
                                                             .font: PlatformFont.systemFont(ofSize: 0.1)]
                for range in MarkdownHighlight.hiddenMarkers(in: text, spans: spans, cursor: cursor) where NSMaxRange(range) <= whole.length {
                    storage.addAttributes(hidden, range: range)
                }
            }
        }
        hideDashBeforePicture(in: storage, range: whole)
        storage.endEditing()
    }

    /// Build 325: a line that holds only a shared picture or PDF (after "- ") shows no dash.
    /// The dash stays in the file; only its drawing steps out of sight.
    static func hideDashBeforePicture(in storage: NSTextStorage, range: NSRange) {
        let ns = storage.string as NSString
        guard range.length > 0, NSMaxRange(range) <= ns.length else { return }
        for (location, _) in PictureText.pictures(in: storage, range: range) {
            let line = ns.lineRange(for: NSRange(location: location, length: 0))
            guard location > line.location else { continue }
            let before = ns.substring(with: NSRange(location: line.location, length: location - line.location))
            let after = ns.substring(with: NSRange(location: location + 1, length: NSMaxRange(line) - location - 1))
            guard after.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  before.range(of: #"^\s*[-*+]\s+$"#, options: .regularExpression) != nil else { continue }
            storage.addAttributes([.foregroundColor: PlatformColor.clear,
                                   .font: PlatformFont.systemFont(ofSize: 0.1)],
                                  range: NSRange(location: line.location, length: location - line.location))
        }
    }

    /// A note longer than this is left plain.
    static let plainOver = 200_000

    /// The same for a few whole lines only (premium review, hardening-20): what typing on a
    /// line restyles, so a long note is not gone through from top to bottom on every key.
    /// `block` and `inCode` come from `MarkdownHighlight.restyle(of:around:)`, which hands out
    /// lines only when their look depends on nothing but themselves. The pictures in those
    /// lines are put back exactly as the whole pass does.
    static func apply(to storage: NSTextStorage, lines block: NSRange, inCode: Bool, tint: PlatformColor,
                      primary: PlatformColor, secondary: PlatformColor, faint: PlatformColor,
                      hideMarkers: Bool = false, cursor: Int? = nil) {
        let ns = storage.mutableString
        guard block.location >= 0, block.length > 0, NSMaxRange(block) <= ns.length else { return }
        let pictures = PictureText.pictures(in: storage, range: block)
        storage.beginEditing()
        storage.setAttributes(base(color: primary), range: block)
        PictureText.attach(pictures, to: storage)
        if ns.length <= plainOver {
            let end = NSMaxRange(block)
            let spans = MarkdownHighlight.spans(in: ns, lines: block, inCode: inCode)
            for span in spans {
                guard span.range.location >= block.location, NSMaxRange(span.range) <= end, span.range.length > 0 else { continue }
                storage.addAttributes(attributes(for: span.style, tint: tint, secondary: secondary, faint: faint), range: span.range)
            }
            // From here on in the lines' own numbering, and moved back into place.
            let part = ns.substring(with: block)
            for box in TaskBox.boxRanges(in: part) where NSMaxRange(box) <= block.length {
                storage.addAttributes([.foregroundColor: tint,
                                       .font: PlatformFont.systemFont(ofSize: baseSize, weight: .bold)],
                                      range: NSRange(location: box.location + block.location, length: box.length))
            }
            if hideMarkers {
                let hidden: [NSAttributedString.Key: Any] = [.foregroundColor: PlatformColor.clear,
                                                             .font: PlatformFont.systemFont(ofSize: 0.1)]
                let local = spans.map { MarkdownSpan(range: NSRange(location: $0.range.location - block.location, length: $0.range.length), style: $0.style) }
                // No cursor at all hides every marker (the phone while only reading); a cursor
                // on another line hides every marker in these lines, which is the same here.
                let near = cursor.flatMap { $0 >= block.location && $0 <= end ? $0 - block.location : nil }
                for range in MarkdownHighlight.hiddenMarkers(in: part, spans: local, cursor: near) where NSMaxRange(range) <= block.length {
                    storage.addAttributes(hidden, range: NSRange(location: range.location + block.location, length: range.length))
                }
            }
        }
        hideDashBeforePicture(in: storage, range: block)
        storage.endEditing()
    }
    private static func attributes(for style: MarkdownStyle, tint: PlatformColor,
                                   secondary: PlatformColor, faint: PlatformColor) -> [NSAttributedString.Key: Any] {
        switch style {
        case .heading(let level):
            return [.font: headingFont(level: level)]
        case .marker:
            return [.foregroundColor: faint]
        case .bold:
            return [.font: PlatformFont.systemFont(ofSize: baseSize, weight: .semibold)]
        case .italic:
            return [.obliqueness: 0.18]
        case .strike:
            return [.strikethroughStyle: NSUnderlineStyle.single.rawValue]
        case .code, .frontmatter:
            return [.font: monospaceFont, .foregroundColor: secondary]
        case .link:
            return [.foregroundColor: tint]
        case .finished:
            return [.foregroundColor: secondary,
                    .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                    .strikethroughColor: secondary]
        case .dueDate:
            return [.foregroundColor: tint, .font: PlatformFont.monospacedDigitSystemFont(ofSize: baseSize - 1, weight: .regular)]
        case .priority:
            // Build 393: bold in the part's colour; orange only ever means "needs a look".
            return [.foregroundColor: tint,
                    .font: PlatformFont.systemFont(ofSize: baseSize, weight: .bold)]
        case .tag:
            return [.foregroundColor: tint]
        case .quote:
            return [.foregroundColor: secondary, .obliqueness: 0.12]
        case .rule:
            return [.foregroundColor: faint]
        }
    }
}

/// Remembers the change being typed, so that only its lines are restyled afterwards (premium
/// review, hardening-20). The text view says what is about to change (`willChange`); once it
/// has changed, `plan` says which lines to restyle. Whenever anything is unclear — two
/// changes before one restyle, a change nobody announced, a length that does not add up, a
/// line that opens or closes a code block — the answer is the whole note, as before.
@MainActor
struct TypingRestyle {
    private var pending: (location: Int, inserted: Int, lengthAfter: Int)?
    private var whole = false

    /// A change was announced and has not been restyled yet.
    var isWaiting: Bool { pending != nil || whole }

    mutating func willChange(_ storage: NSTextStorage, in range: NSRange, to replacement: String) {
        guard pending == nil, !whole else { whole = true; return }
        let ns = storage.mutableString
        let added = (replacement as NSString).length
        guard range.location >= 0, NSMaxRange(range) <= ns.length,
              range.length <= MarkdownHighlight.longestPart, added <= MarkdownHighlight.longestPart else { whole = true; return }
        // The lines as they are before the change: taking the ``` off a code block changes
        // every line after it, and afterwards nothing in the line says so any more.
        let lines = ns.lineRange(for: range)
        guard lines.length <= MarkdownHighlight.longestPart,
              !MarkdownHighlight.reachesOtherLines(ns.substring(with: lines)) else { whole = true; return }
        pending = (range.location, added, ns.length - range.length + added)
    }

    mutating func plan(for storage: NSTextStorage) -> MarkdownHighlight.Restyle {
        defer { reset() }
        guard !whole, let pending, storage.length == pending.lengthAfter else { return .whole }
        let ns = storage.mutableString
        if ns.length > MarkdownAttributes.plainOver {
            // A very long note is plain all over, so there is nothing to work out: the typed
            // lines get the plain look, and no line depends on another.
            let reach = min(pending.inserted + 1, ns.length - pending.location)
            let block = ns.lineRange(for: NSRange(location: pending.location, length: reach))
            return block.length <= MarkdownHighlight.longestPart ? .lines(block, inCode: false) : .whole
        }
        return MarkdownHighlight.restyle(of: ns, around: NSRange(location: pending.location, length: pending.inserted))
    }

    mutating func reset() {
        pending = nil
        whole = false
    }
}

// MARK: - The platform text view

#if os(macOS)
/// An NSTextView that reports a ⌘-click. Plain clicks are left alone: they place the cursor,
/// which is what a text view is for — a link opens on ⌘-click and never by accident.
final class LinkingTextView: NSTextView {
    var onCommandClick: ((Int) -> Void)?
    /// Review round 3: the text view took or gave up the keyboard. While it does not hold it the
    /// note is only being read, and every `#` and `**` is hidden — the first line's too, as on
    /// the iPhone. Told a moment later, when the window has finished changing who holds it.
    var onFocusChange: (() -> Void)?

    override func becomeFirstResponder() -> Bool {
        let took = super.becomeFirstResponder()
        if took { DispatchQueue.main.async { [weak self] in self?.onFocusChange?() } }
        return took
    }

    override func resignFirstResponder() -> Bool {
        let gave = super.resignFirstResponder()
        if gave { DispatchQueue.main.async { [weak self] in self?.onFocusChange?() } }
        return gave
    }

    /// A plain click on a task's box (build 286): ticks it instead of placing the cursor.
    var onBoxClick: ((Int) -> Void)?
    /// Build 287: a right-click on a box adds Cancel task / Move to tomorrow.
    var onBoxMenu: ((Int, BoxAction) -> Void)?
    /// Build 287: Format › Bold, Italic, Heading (sent down the responder chain).
    var onFormat: ((FormatAction) -> Void)?
    /// Build 289: a click on a picture in the text, with its file.
    var onPictureClick: ((String) -> Void)?
    /// Build 290: right-click › Caption… on a picture (its place in the text, the picture).
    var onPictureCaption: ((Int, PictureAttachment) -> Void)?
    /// Build 290: picture files dropped from Finder, and the place in the text.
    var onPictureDrop: ((Int, [URL]) -> Void)?
    /// Build 293: a picture pasted with ⌘V (PNG data), and the place in the text.
    var onPicturePaste: ((Int, Data) -> Void)?

    /// Picture files copied in Finder.
    private func pastedPictureFiles(_ pb: NSPasteboard) -> [URL] {
        let urls = pb.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
        return urls.filter { SharedFiles.accepts($0.path) }
    }

    /// A copied picture (a screenshot, an image from Safari or Preview) as PNG — only when
    /// there is no text on the clipboard: text always pastes as text.
    private func pastedPictureData(_ pb: NSPasteboard) -> Data? {
        guard pb.string(forType: .string) == nil else { return nil }
        if let png = pb.data(forType: .png) { return png }
        guard NSImage.canInit(with: pb), let image = NSImage(pasteboard: pb),
              let tiff = image.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff) else { return nil }
        return rep.representation(using: .png, properties: [:])
    }

    override func paste(_ sender: Any?) {
        let pb = NSPasteboard.general
        let at = selectedRange().location
        if let onPictureDrop {
            let files = pastedPictureFiles(pb)
            if !files.isEmpty { onPictureDrop(at, files); return }
        }
        if let onPicturePaste, let png = pastedPictureData(pb) {
            onPicturePaste(at, png)
            return
        }
        super.paste(sender)
    }

    override func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        if menuItem.action == #selector(paste(_:)), isEditable, onPicturePaste != nil,
           !pastedPictureFiles(.general).isEmpty || NSImage.canInit(with: .general) {
            return true
        }
        return super.validateMenuItem(menuItem)
    }

    /// The picture's place in the text under `point`, when the click is really on it.
    func pictureIndex(at point: NSPoint) -> Int? {
        guard let layout = layoutManager, let container = textContainer, let storage = textStorage else { return nil }
        let p = NSPoint(x: point.x - textContainerOrigin.x, y: point.y - textContainerOrigin.y)
        let glyph = layout.glyphIndex(for: p, in: container)
        let index = layout.characterIndexForGlyph(at: glyph)
        guard index < storage.length, storage.attribute(.attachment, at: index, effectiveRange: nil) is PictureAttachment else { return nil }
        let rect = layout.boundingRect(forGlyphRange: NSRange(location: glyph, length: 1), in: container)
        return rect.contains(p) ? index : nil
    }

    private func droppedPictures(_ sender: NSDraggingInfo) -> [URL] {
        let urls = sender.draggingPasteboard.readObjects(forClasses: [NSURL.self],
                                                         options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
        return urls.filter { SharedFiles.accepts($0.path) }
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        droppedPictures(sender).isEmpty || onPictureDrop == nil ? super.draggingEntered(sender) : .copy
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        let op = super.draggingUpdated(sender)
        return droppedPictures(sender).isEmpty || onPictureDrop == nil ? op : .copy
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let urls = droppedPictures(sender)
        guard !urls.isEmpty, let onPictureDrop else { return super.performDragOperation(sender) }
        let at = characterIndexForInsertion(at: convert(sender.draggingLocation, from: nil))
        onPictureDrop(at, urls)
        return true
    }

    /// Build 295: right-click › Copy words on a picture.
    var onPictureCopyWords: ((PictureAttachment) -> Void)?

    /// Build 296: right-click › Show words on a picture (its place in the text, the picture).
    var onPictureShowWords: ((Int, PictureAttachment) -> Void)?

    /// Build 298: right-click › Make tasks on a picture (its place in the text, the picture).
    var onPictureMakeTasks: ((Int, PictureAttachment) -> Void)?

    @objc private func makeTasksChosen(_ item: NSMenuItem) {
        guard let index = item.representedObject as? Int, let storage = textStorage, index < storage.length,
              let a = storage.attribute(.attachment, at: index, effectiveRange: nil) as? PictureAttachment else { return }
        onPictureMakeTasks?(index, a)
    }

    @objc private func showWordsChosen(_ item: NSMenuItem) {
        guard let index = item.representedObject as? Int, let storage = textStorage, index < storage.length,
              let a = storage.attribute(.attachment, at: index, effectiveRange: nil) as? PictureAttachment else { return }
        onPictureShowWords?(index, a)
    }

    @objc private func copyWordsChosen(_ item: NSMenuItem) {
        guard let index = item.representedObject as? Int, let storage = textStorage, index < storage.length,
              let a = storage.attribute(.attachment, at: index, effectiveRange: nil) as? PictureAttachment else { return }
        onPictureCopyWords?(a)
    }

    @objc private func captionChosen(_ item: NSMenuItem) {
        guard let index = item.representedObject as? Int, let storage = textStorage, index < storage.length,
              let a = storage.attribute(.attachment, at: index, effectiveRange: nil) as? PictureAttachment else { return }
        onPictureCaption?(index, a)
    }

    /// The picture under `point`, when the click is really on it.
    func picture(at point: NSPoint) -> PictureAttachment? {
        guard let layout = layoutManager, let container = textContainer, let storage = textStorage else { return nil }
        let p = NSPoint(x: point.x - textContainerOrigin.x, y: point.y - textContainerOrigin.y)
        let glyph = layout.glyphIndex(for: p, in: container)
        let index = layout.characterIndexForGlyph(at: glyph)
        guard index < storage.length,
              let a = storage.attribute(.attachment, at: index, effectiveRange: nil) as? PictureAttachment else { return nil }
        let rect = layout.boundingRect(forGlyphRange: NSRange(location: glyph, length: 1), in: container)
        return rect.contains(p) ? a : nil
    }

    @objc func paragonBold(_ sender: Any?) { onFormat?(.bold) }
    @objc func paragonItalic(_ sender: Any?) { onFormat?(.italic) }
    @objc func paragonHeading(_ sender: Any?) { onFormat?(.heading) }
    @objc func paragonStrike(_ sender: Any?) { onFormat?(.strike) }

    override func menu(for event: NSEvent) -> NSMenu? {
        let menu = super.menu(for: event) ?? NSMenu()
        let point = convert(event.locationInWindow, from: nil)
        if let index = pictureIndex(at: point), onPictureCaption != nil,
           (textStorage?.attribute(.attachment, at: index, effectiveRange: nil) as? PictureAttachment)?.isFile != true {
            let caption = NSMenuItem(title: "Caption\u{2026}", action: #selector(captionChosen(_:)), keyEquivalent: "")
            caption.representedObject = index
            caption.target = self
            menu.insertItem(.separator(), at: 0)
            if onPictureMakeTasks != nil {
                let tasks = NSMenuItem(title: "Make tasks", action: #selector(makeTasksChosen(_:)), keyEquivalent: "")
                tasks.representedObject = index
                tasks.target = self
                menu.insertItem(tasks, at: 0)
            }
            if onPictureShowWords != nil {
                let show = NSMenuItem(title: "Show words", action: #selector(showWordsChosen(_:)), keyEquivalent: "")
                show.representedObject = index
                show.target = self
                menu.insertItem(show, at: 0)
            }
            if onPictureCopyWords != nil {
                let copy = NSMenuItem(title: "Copy words", action: #selector(copyWordsChosen(_:)), keyEquivalent: "")
                copy.representedObject = index
                copy.target = self
                menu.insertItem(copy, at: 0)
            }
            menu.insertItem(caption, at: 0)
            return menu
        }
        guard let box = boxOffset(at: point) else { return menu }
        let cancel = NSMenuItem(title: "Cancel task", action: #selector(boxMenuChosen(_:)), keyEquivalent: "")
        cancel.representedObject = [box, 0]
        cancel.target = self
        let tomorrow = NSMenuItem(title: "Move to tomorrow", action: #selector(boxMenuChosen(_:)), keyEquivalent: "")
        tomorrow.representedObject = [box, 1]
        tomorrow.target = self
        menu.insertItem(.separator(), at: 0)
        menu.insertItem(tomorrow, at: 0)
        menu.insertItem(cancel, at: 0)
        return menu
    }

    @objc private func boxMenuChosen(_ item: NSMenuItem) {
        guard let pair = item.representedObject as? [Int], pair.count == 2 else { return }
        onBoxMenu?(pair[0], pair[1] == 0 ? .cancel : .tomorrow)
    }

    /// The box under `point` (in this view's coordinates), by the start of its `[`.
    func boxOffset(at point: NSPoint) -> Int? {
        guard let layout = layoutManager, let container = textContainer else { return nil }
        let p = NSPoint(x: point.x - textContainerOrigin.x, y: point.y - textContainerOrigin.y)
        var fraction: CGFloat = 0
        let index = layout.characterIndex(for: p, in: container, fractionOfDistanceBetweenInsertionPoints: &fraction)
        guard let box = TaskBox.boxRange(in: string, near: index) else { return nil }
        let glyphs = layout.glyphRange(forCharacterRange: box, actualCharacterRange: nil)
        let rect = layout.boundingRect(forGlyphRange: glyphs, in: container).insetBy(dx: -3, dy: -2)
        return rect.contains(p) ? box.location : nil
    }

    static func scrollable() -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        guard let old = scrollView.documentView as? NSTextView,
              let container = old.textContainer, let layout = container.layoutManager,
              let storage = layout.textStorage else { return scrollView }
        let textView = LinkingTextView(frame: old.frame, textContainer: container)
        textView.autoresizingMask = old.autoresizingMask
        textView.minSize = old.minSize
        textView.maxSize = old.maxSize
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        // Round 8 (build 315): Apple's own find bar, above the text (⌘F, `NoteFind`).
        textView.usesFindBar = true
        textView.isIncrementalSearchingEnabled = true
        _ = storage
        scrollView.documentView = textView
        return scrollView
    }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        guard event.modifierFlags.contains(.command) else {
            if event.clickCount == 1, let box = boxOffset(at: point) {
                onBoxClick?(box)
                return
            }
            if event.clickCount == 1, let picture = picture(at: point) {
                onPictureClick?(picture.path)
                return
            }
            super.mouseDown(with: event)
            return
        }
        let offset = characterIndexForInsertion(at: point)
        onCommandClick?(offset)
    }

    override func resetCursorRects() {
        super.resetCursorRects()
        // A pointing hand over every link, so it is plain they can be opened.
        guard let layout = layoutManager, let container = textContainer else { return }
        for match in WikiLinks.matches(in: string) {
            let glyphs = layout.glyphRange(forCharacterRange: match.range, actualCharacterRange: nil)
            var rect = layout.boundingRect(forGlyphRange: glyphs, in: container)
            rect.origin.x += textContainerInset.width
            rect.origin.y += textContainerInset.height
            addCursorRect(rect, cursor: .pointingHand)
        }
        // Build 339: and over the words of an ordinary link, which ⌘-click opens.
        for match in MarkdownLinks.matches(in: string) {
            let glyphs = layout.glyphRange(forCharacterRange: match.label, actualCharacterRange: nil)
            var rect = layout.boundingRect(forGlyphRange: glyphs, in: container)
            rect.origin.x += textContainerInset.width
            rect.origin.y += textContainerInset.height
            addCursorRect(rect, cursor: .pointingHand)
        }
        // And over every task's box, which a click ticks (build 286).
        for box in TaskBox.boxRanges(in: string) {
            let glyphs = layout.glyphRange(forCharacterRange: box, actualCharacterRange: nil)
            var rect = layout.boundingRect(forGlyphRange: glyphs, in: container)
            rect.origin.x += textContainerOrigin.x
            rect.origin.y += textContainerOrigin.y
            addCursorRect(rect, cursor: .pointingHand)
        }
    }
}

struct MarkdownTextViewRepresentable: NSViewRepresentable {
    @Binding var text: String
    var tint: Color
    @Binding var linkDraft: LinkDraftOnScreen?
    @Binding var completion: LinkCompletion?
    var openLink: (String) -> Void
    var onLinkKey: (LinkKey) -> Bool
    /// Taken so both platforms have the same shape; the Mac's editor always scrolls.
    var scrolls: Bool = true
    /// Build 289: pictures shown in the text (the Mac cannot draw: no pencil or photo button).
    var pictures: PictureHooks? = nil

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, linkDraft: $linkDraft, openLink: openLink, onLinkKey: onLinkKey)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = LinkingTextView.scrollable()
        guard let textView = scrollView.documentView as? LinkingTextView else { return scrollView }
        textView.onFocusChange = { [weak coordinator = context.coordinator] in
            coordinator?.highlight(tint: nil)
        }
        textView.onCommandClick = { [weak coordinator = context.coordinator] offset in
            coordinator?.commandClicked(at: offset)
        }
        textView.onBoxClick = { [weak coordinator = context.coordinator] offset in
            coordinator?.boxClicked(at: offset)
        }
        textView.onBoxMenu = { [weak coordinator = context.coordinator] offset, action in
            coordinator?.boxMenu(action, at: offset)
        }
        textView.onFormat = { [weak coordinator = context.coordinator] action in
            coordinator?.format(action)
        }
        textView.onPictureClick = { [weak coordinator = context.coordinator] path in
            coordinator?.pictures?.open(path)
        }
        textView.onPictureCopyWords = { [weak coordinator = context.coordinator] picture in
            coordinator?.pictures?.copyWords(picture.path)
        }
        textView.onPictureShowWords = { [weak coordinator = context.coordinator, weak textView] index, picture in
            guard let coordinator, let storage = textView?.textStorage else { return }
            let at = (PictureText.markdown(from: storage, upTo: index) as NSString).length
            coordinator.pictures?.showWords(at, picture.path)
        }
        textView.onPictureMakeTasks = { [weak coordinator = context.coordinator, weak textView] index, picture in
            guard let coordinator, let storage = textView?.textStorage else { return }
            let at = (PictureText.markdown(from: storage, upTo: index) as NSString).length
            coordinator.pictures?.makeTasks(at, picture.path)
        }
        textView.onPictureCaption = { [weak coordinator = context.coordinator, weak textView] index, picture in
            guard let coordinator, let storage = textView?.textStorage else { return }
            let at = (PictureText.markdown(from: storage, upTo: index) as NSString).length
            coordinator.pictures?.caption(at, picture.link)
        }
        textView.onPictureDrop = { [weak coordinator = context.coordinator, weak textView] index, urls in
            guard let coordinator, let storage = textView?.textStorage else { return }
            let at = (PictureText.markdown(from: storage, upTo: index) as NSString).length
            coordinator.pictures?.drop(at, urls)
        }
        textView.onPicturePaste = { [weak coordinator = context.coordinator, weak textView] index, png in
            guard let coordinator, let storage = textView?.textStorage else { return }
            let at = (PictureText.markdown(from: storage, upTo: min(index, storage.length)) as NSString).length
            coordinator.pictures?.paste(at, png, "png")
        }
        textView.registerForDraggedTypes([.fileURL])
        textView.delegate = context.coordinator
        textView.allowsUndo = true
        textView.isRichText = false
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isContinuousSpellCheckingEnabled = true
        // No grey word suggestions while typing (build 252). macOS shows one by putting the
        // suggested words into the text itself and holding the keyboard in a loop of its own
        // until you accept or refuse it. When SwiftUI resized the editor during that loop, the
        // text and its layout disagreed and PARAGON crashed (16 October, build 251). Spelling
        // is still checked and underlined.
        textView.inlinePredictionType = .no
        // A sum's answer in grey ("120+35=" then 155) goes down the same path and has a switch
        // of its own.
        if #available(macOS 15.0, *) {
            textView.mathExpressionCompletionType = .no
        }
        textView.textContainerInset = NSSize(width: 12, height: 12)
        textView.drawsBackground = false
        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true
        context.coordinator.textView = textView
        context.coordinator.pictures = pictures
        context.coordinator.shownVersion = pictures?.version
        context.coordinator.show(text)
        context.coordinator.styledTint = tint
        context.coordinator.styledScheme = context.environment.colorScheme
        context.coordinator.highlight(tint: NSColor(tint))
        // The same name the phone's text view carries, so one test finds both (build 195).
        textView.setAccessibilityIdentifier("note.editor")
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }
        context.coordinator.text = $text
        context.coordinator.linkDraft = $linkDraft
        context.coordinator.openLink = openLink
        context.coordinator.onLinkKey = onLinkKey
        context.coordinator.pictures = pictures
        // A title picked from the list: written in here, where the text view is, so the cursor
        // lands after it. Undo starts again from here (build 252), as after any outside change.
        if let completion, !context.coordinator.applying {
            // Writing the text sends the delegate off through its callbacks, and anything that
            // published state from there would be publishing inside a SwiftUI update — which
            // is a spin, not a crash, and looks like a beachball (build 116). The flag keeps
            // the coordinator quiet until this pass is over.
            context.coordinator.applying = true
            let done = WikiLinks.completing(textView.string, draft: completion.draft, with: completion.title)
            let pictures = textView.textStorage.map { PictureText.pictures(in: $0) } ?? []
            textView.string = done.text
            if let storage = textView.textStorage { PictureText.reattachInOrder(pictures, to: storage) }
            // Setting the string records nothing, so earlier typing would be undone at places
            // that have moved. An undo may only ever touch the text it was recorded on.
            context.coordinator.history.removeAllActions()
            textView.setSelectedRange(NSRange(location: min(done.cursor, (done.text as NSString).length), length: 0))
            context.coordinator.highlight(tint: NSColor(tint))
            let finished = context.coordinator.markdown()
            DispatchQueue.main.async {
                self.text = finished
                self.completion = nil
                self.linkDraft = nil
                context.coordinator.applying = false
            }
            return
        }
        // Only when the text really came from somewhere else, so typing is never interrupted.
        // Not held back under a half-typed accent either: `textDidChange` copies the screen
        // into the binding first, so a difference here is always a real outside change (a
        // tick, the fold, a sync), and skipping it let the next key write the old screen back
        // over it — the settings block could be lost (build 252's review).
        var replaced = false
        let versionChanged = context.coordinator.shownVersion != pictures?.version
        if versionChanged { context.coordinator.cache = [:]; context.coordinator.shownVersion = pictures?.version }
        if versionChanged || context.coordinator.markdown() != text {
            let selected = textView.selectedRange()
            let before = textView.string
            context.coordinator.show(text)
            context.coordinator.history.removeAllActions()
            // Build 425: at the same words, not at the same number.
            let place = TextPlace.moved(selected.location, from: before, to: textView.string)
            textView.setSelectedRange(NSRange(location: place, length: 0))
            replaced = true
        }
        // Restyled only when something it depends on changed. This runs on every SwiftUI
        // update, often in the middle of the window's layout, and restyling the whole text
        // there for nothing is a change to the text storage at the worst possible moment
        // (build 252). Typing restyles itself, in `textDidChange`.
        let scheme = context.environment.colorScheme
        if replaced || context.coordinator.styledTint != tint || context.coordinator.styledScheme != scheme {
            context.coordinator.styledTint = tint
            context.coordinator.styledScheme = scheme
            context.coordinator.highlight(tint: NSColor(tint))
        }
    }

    /// The note is closing. Its undo history goes with it, and the text view may not call
    /// back into a coordinator that is about to be gone.
    static func dismantleNSView(_ scrollView: NSScrollView, coordinator: Coordinator) {
        if let textView = scrollView.documentView as? LinkingTextView {
            textView.breakUndoCoalescing()
            // Without the delegate it would fall back to the window's history, the very one it
            // must never point into once it is freed. Nothing it does on its way out is recorded.
            textView.allowsUndo = false
            textView.onCommandClick = nil
            textView.onFocusChange = nil
            textView.onBoxClick = nil
            textView.onBoxMenu = nil
            textView.onFormat = nil
            textView.onPictureClick = nil
            textView.onPicturePaste = nil
            textView.delegate = nil
        }
        coordinator.history.removeAllActions()
        coordinator.textView = nil
    }

    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate {
        var text: Binding<String>
        var linkDraft: Binding<LinkDraftOnScreen?>
        var openLink: (String) -> Void
        var onLinkKey: (LinkKey) -> Bool
        /// True while a chosen title is being written in: nothing is reported meanwhile.
        var applying = false
        weak var textView: NSTextView?
        /// This editor's own undo history. Without it the text view kept its typing in the
        /// window's history, which outlives the editor: every note opens a fresh one
        /// (`.id(path)`), so ⌘Z after leaving a note asked a text view that was already gone
        /// to undo its typing, and PARAGON crashed (16 October, build 251).
        let history = UndoManager()

        func undoManager(for view: NSTextView) -> UndoManager? { history }
        /// The tint and the light or dark look the text was last styled with, so an update
        /// that changes nothing restyles nothing — and a switch to dark mode still does.
        var styledTint: Color?
        var styledScheme: ColorScheme?
        /// Build 289: pictures in the text.
        var pictures: PictureHooks?
        var shownVersion: Int?
        var cache: [String: NSImage] = [:]

        /// Puts the markdown on screen, each picture line as its picture.
        func show(_ markdown: String) {
            guard let textView, let storage = textView.textStorage else { return }
            let width = textView.textContainer?.size.width ?? 0
            let shown = PictureText.display(markdown, hooks: pictures, width: width > 200 ? width - 12 : 480, cache: &cache)
            textView.string = shown.text
            PictureText.attach(shown.pictures, to: storage)
        }

        /// What the editor holds, as markdown.
        func markdown() -> String {
            guard let storage = textView?.textStorage else { return text.wrappedValue }
            return PictureText.markdown(from: storage)
        }

        init(text: Binding<String>, linkDraft: Binding<LinkDraftOnScreen?>,
             openLink: @escaping (String) -> Void, onLinkKey: @escaping (LinkKey) -> Bool) {
            self.text = text
            self.linkDraft = linkDraft
            self.openLink = openLink
            self.onLinkKey = onLinkKey
        }

        /// While the list of titles is up it gets the arrow keys, Return and Escape. Anything
        /// else, and anything it does not use, goes on to do its ordinary job.
        func textView(_ textView: NSTextView, doCommandBy selector: Selector) -> Bool {
            guard linkDraft.wrappedValue != nil else {
                // Build 287: Return on a task or bullet line carries the list on.
                if selector == #selector(NSResponder.insertNewline(_:)), !textView.hasMarkedText() {
                    let selected = textView.selectedRange()
                    if selected.length == 0, let next = RichText.continuingList(textView.string, at: selected.location) {
                        replace(with: next.text, selection: NSRange(location: next.cursor, length: 0))
                        return true
                    }
                }
                return false
            }
            switch selector {
            case #selector(NSResponder.moveDown(_:)): return onLinkKey(.down)
            case #selector(NSResponder.moveUp(_:)): return onLinkKey(.up)
            case #selector(NSResponder.insertNewline(_:)): return onLinkKey(.enter)
            case #selector(NSResponder.cancelOperation(_:)): return onLinkKey(.escape)
            default: return false
            }
        }

        func textDidChange(_ notification: Notification) {
            guard let textView else { return }
            // Copied first, always: if AppKit finishes a half-typed accent without telling us,
            // the note already holds what the screen shows, and nothing is lost.
            let now = markdown()
            if text.wrappedValue != now { text.wrappedValue = now }
            // A half-typed accent (´ then e) is marked text, and AppKit keeps its own marking
            // on it. It is not restyled or measured until the letter is finished, which calls
            // this again.
            guard !textView.hasMarkedText() else { return }
            restyleAfterTyping()
            reportDraft()
        }

        // MARK: Restyling only what changed (premium review, hardening-20)

        /// The change being typed, so only its lines are restyled.
        private var typing = TypingRestyle()
        /// The whole note is restyled once typing pauses.
        private var wholeRestyle: Task<Void, Never>?
        /// The last whole restyle found the note too long to style and left it plain.
        private var plainAllOver = false

        func textView(_ textView: NSTextView, shouldChangeTextIn range: NSRange, replacementString: String?) -> Bool {
            if let replacementString, let storage = textView.textStorage {
                typing.willChange(storage, in: range, to: replacementString)
            }
            return true
        }

        /// After a key: the lines it changed, and the whole note a moment after the last key.
        /// Whenever the change is not a plain one, the whole note straight away, as before.
        private func restyleAfterTyping() {
            guard let textView, let storage = textView.textStorage else { return }
            guard case .lines(let block, let inCode) = typing.plan(for: storage) else {
                highlight(tint: nil)
                return
            }
            let cursor = cursorPlace(in: textView)
            styledLine = cursor.map { storage.mutableString.lineRange(for: NSRange(location: $0, length: 0)) }
            restyle(block, inCode: inCode, cursor: cursor, in: storage)
            textView.typingAttributes = MarkdownAttributes.base(color: .labelColor)
            restyleWholeSoon()
        }

        /// Where the cursor is, or nil while the note is only being read (the text view does not
        /// hold the keyboard): then every marker is hidden, the first line's `#` too — the
        /// iPhone's rule (`cursorLine(of:)` there), now the Mac's as well (review round 3).
        private func cursorPlace(in textView: NSTextView) -> Int? {
            guard textView.window?.firstResponder === textView else { return nil }
            return min(textView.selectedRange().location, (textView.string as NSString).length)
        }

        private func restyle(_ block: NSRange, inCode: Bool, cursor: Int?, in storage: NSTextStorage) {
            MarkdownAttributes.apply(to: storage, lines: block, inCode: inCode, tint: lastTint,
                                     primary: .labelColor, secondary: .secondaryLabelColor, faint: .tertiaryLabelColor,
                                     hideMarkers: true, cursor: cursor)
        }

        private func restyleWholeSoon() {
            wholeRestyle?.cancel()
            wholeRestyle = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .milliseconds(400))
                guard !Task.isCancelled, let self else { return }
                self.wholeRestyle = nil
                // A very long note that is already plain all over: nothing to put right.
                if self.plainAllOver, let length = self.textView?.textStorage?.length, length > MarkdownAttributes.plainOver {
                    self.typing.reset()
                } else {
                    self.highlight(tint: nil)
                }
            }
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            restyleIfTheCursorChangedLine()
            reportDraft()
        }

        /// Build 287: the hidden `**` / `#` show on the cursor's line only, so moving to
        /// another line restyles. Only then, and never under a half-typed accent.
        private var styledLine: NSRange?
        private func restyleIfTheCursorChangedLine() {
            guard let textView, !textView.hasMarkedText(), let storage = textView.textStorage else { return }
            // In the middle of a key press the text has changed and `textDidChange` has not
            // run yet: it restyles in a moment. (The timer is the net for a change that was
            // announced and never came.)
            if typing.isWaiting { restyleWholeSoon(); return }
            let ns = storage.mutableString
            let at = cursorPlace(in: textView)
            let line = at.map { ns.lineRange(for: NSRange(location: $0, length: 0)) }
            guard line != styledLine else { return }
            // A very long note is plain all over: no line looks different under the cursor.
            if plainAllOver, ns.length > MarkdownAttributes.plainOver { styledLine = line; return }
            // Only the line the cursor left and the one it came to change their look.
            guard let old = styledLine, let line, NSMaxRange(old) <= ns.length,
                  ns.lineRange(for: NSRange(location: old.location, length: 0)) == old,
                  case .lines(let left, let leftCode) = MarkdownHighlight.restyle(of: ns, around: NSRange(location: old.location, length: 0)),
                  case .lines(let come, let comeCode) = MarkdownHighlight.restyle(of: ns, around: NSRange(location: line.location, length: 0)) else {
                highlight(tint: nil)
                return
            }
            styledLine = line
            restyle(left, inCode: leftCode, cursor: at, in: storage)
            restyle(come, inCode: comeCode, cursor: at, in: storage)
        }

        func commandClicked(at offset: Int) {
            guard let textView else { return }
            if let title = WikiLinks.link(at: offset, in: textView.string) {
                openLink(title)
                return
            }
            // Build 339: an ordinary `[words](address)` link opens too — the browser, Mail, or
            // another app (the board link AMS Seedboard leaves in the notes it makes).
            if let url = MarkdownLinks.link(at: offset, in: textView.string) {
                NSWorkspace.shared.open(url)
            }
        }

        /// Ticks the task whose box was clicked, as an ordinary edit, so ⌘Z undoes it.
        func boxClicked(at offset: Int) {
            guard let textView, let ticked = TaskBox.tick(textView.string, at: offset) else { return }
            replace(with: ticked.text, selection: nil)
            // Round 352: the last small step ticked the task above it too; say so.
            if let message = SmallSteps.parentsDoneMessage(ticked.parentsDone) {
                pictures?.stepsDone(message)
            }
        }

        /// Build 287: the right-click menu on a box.
        func boxMenu(_ action: BoxAction, at offset: Int) {
            guard let textView else { return }
            let changed: String?
            switch action {
            case .cancel: changed = TaskBox.cancelled(textView.string, at: offset)
            case .tomorrow: changed = TaskBox.movedToTomorrow(textView.string, at: offset)
            }
            if let changed { replace(with: changed, selection: nil) }
        }

        /// Build 287: Format › Bold (⌘B), Italic (⌘I), Heading (⌥⌘H).
        func format(_ action: FormatAction) {
            guard let textView, !textView.hasMarkedText() else { return }
            let selected = textView.selectedRange()
            switch action {
            case .bold, .italic, .strike:
                let marker = action == .bold ? "**" : action == .strike ? "~~" : "*"
                let done = RichText.toggling(textView.string, selection: selected, marker: marker)
                replace(with: done.text, selection: done.selection)
            case .heading:
                let done = RichText.cyclingHeading(textView.string, at: selected.location)
                replace(with: done.text, selection: NSRange(location: done.cursor, length: 0))
            }
        }

        /// Writes only the part that changed, as an ordinary edit, so ⌘Z undoes it. Nil keeps
        /// the cursor where it was.
        func replace(with new: String, selection: NSRange?) {
            guard let textView else { return }
            let edit = TaskBox.edit(from: textView.string, to: new)
            let selected = textView.selectedRange()
            guard textView.shouldChangeText(in: edit.range, replacementString: edit.replacement) else { return }
            textView.textStorage?.replaceCharacters(in: edit.range, with: edit.replacement)
            textView.didChangeText()
            let length = (textView.string as NSString).length
            var target = selection ?? NSRange(location: selected.location, length: 0)
            target.location = min(target.location, length)
            target.length = min(target.length, length - target.location)
            textView.setSelectedRange(target)
        }

        /// Tells the note screen what is being typed and where the caret is. Reading only:
        /// nothing here changes the text, so typing is never interrupted.
        private func reportDraft() {
            guard !applying, let textView, let layout = textView.layoutManager,
                  let container = textView.textContainer else { return }
            let selected = textView.selectedRange()
            guard selected.length == 0,
                  let draft = WikiLinks.draft(in: textView.string, cursor: selected.location) else {
                publish(nil)
                return
            }
            let glyph = layout.glyphRange(forCharacterRange: NSRange(location: selected.location, length: 0),
                                          actualCharacterRange: nil)
            var rect = layout.boundingRect(forGlyphRange: glyph, in: container)
            rect.origin.x += textView.textContainerInset.width
            rect.origin.y += textView.textContainerInset.height
            // Minus how far the view is scrolled: the list is placed over the editor, not over
            // the document.
            let scrolled = textView.enclosingScrollView?.contentView.bounds.origin.y ?? 0
            let onScreen = LinkDraftOnScreen(draft: draft,
                                             caret: CGPoint(x: rect.minX, y: rect.minY - scrolled),
                                             lineHeight: max(rect.height, 16))
            publish(onScreen)
        }

        /// Never straight away: a delegate callback can happen inside a SwiftUI update, and
        /// state written there sends the two of them round in circles.
        private func publish(_ value: LinkDraftOnScreen?) {
            guard linkDraft.wrappedValue != value else { return }
            DispatchQueue.main.async { [self] in
                if linkDraft.wrappedValue != value { linkDraft.wrappedValue = value }
            }
        }

        private var lastTint: NSColor = .controlAccentColor

        func highlight(tint: NSColor?) {
            guard let textView, let storage = textView.textStorage else { return }
            if let tint { lastTint = tint }
            // Restyling would wipe the marking AppKit keeps on a half-typed accent. The next
            // `textDidChange`, when the letter is finished, styles everything.
            guard !textView.hasMarkedText() else { return }
            wholeRestyle?.cancel()
            wholeRestyle = nil
            typing.reset()
            let ns = textView.string as NSString
            plainAllOver = ns.length > MarkdownAttributes.plainOver
            let cursor = cursorPlace(in: textView)
            styledLine = cursor.map { ns.lineRange(for: NSRange(location: $0, length: 0)) }
            MarkdownAttributes.apply(to: storage, text: textView.string, tint: lastTint,
                                     primary: .labelColor, secondary: .secondaryLabelColor, faint: .tertiaryLabelColor,
                                     hideMarkers: true, cursor: cursor)
            textView.typingAttributes = MarkdownAttributes.base(color: .labelColor)
        }
    }
}
#else
struct MarkdownTextViewRepresentable: UIViewRepresentable {
    @Binding var text: String
    var tint: Color
    @Binding var linkDraft: LinkDraftOnScreen?
    @Binding var completion: LinkCompletion?
    var openLink: (String) -> Void
    var onLinkKey: (LinkKey) -> Bool
    var scrolls: Bool = true
    var pictures: PictureHooks? = nil

    /// The floor under everything below. Build 123 let the text view ask for its own height
    /// and it asked for none, so a note could not be edited at all: SwiftUI does not lay a
    /// `UIViewRepresentable` out from `intrinsicContentSize`, and nothing else claimed a
    /// height either. Whatever the measuring does now, it can never come out shorter than
    /// the box the editor has always had.
    static let leastHeight: CGFloat = 320

    /// Asked by SwiftUI how tall this wants to be. Only answered when the text does not
    /// scroll itself; a scrolling text view takes whatever it is given, as it always has.
    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        guard !scrolls else { return nil }
        let width = proposal.width ?? uiView.bounds.width
        guard width > 0 else { return nil }
        let fitted = uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: width, height: max(fitted.height, Self.leastHeight))
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, linkDraft: $linkDraft, openLink: openLink)
    }

    func makeUIView(context: Context) -> UITextView {
        let textView = PictureTextView()
        // Build 294: Paste with a picture on the clipboard puts it into the note.
        textView.onPicturePaste = { [weak coordinator = context.coordinator, weak textView] image in
            guard let coordinator, let textView, let jpeg = PhotoFile.jpeg(from: image) else { return }
            coordinator.pictures?.paste(coordinator.markdownOffset(textView.selectedRange.location), jpeg, "jpg")
        }
        textView.delegate = context.coordinator
        // Round 8 (build 315): Apple's own find bar (**Find in note**, `NoteFind`).
        textView.isFindInteractionEnabled = true
        // NO gesture recogniser here. Build 114 added a tap recogniser so a tap could open a
        // [[link]], with cancelsTouchesInView = false in the belief that it would give way.
        // It did not: a UITextView's own single tap is what places the cursor, and a second
        // tap recogniser on the same view makes that tap ambiguous — you have to press and
        // hold to get a caret. That is the long press he lived with from 114 to 128, and it
        // is why three attempts at the *layout* never touched it. On the phone, links are
        // followed in Read, which is one tap away in the bar below.
        textView.backgroundColor = .clear
        textView.textContainerInset = UIEdgeInsets(top: 12, left: 8, bottom: 12, right: 8)
        textView.autocorrectionType = .yes
        textView.autocapitalizationType = .sentences
        textView.smartQuotesType = .no
        textView.smartDashesType = .no
        textView.isScrollEnabled = scrolls
        textView.alwaysBounceVertical = scrolls
        context.coordinator.textView = textView
        context.coordinator.pictures = pictures
        context.coordinator.shownVersion = pictures?.version
        context.coordinator.show(text)
        context.coordinator.styledTint = tint
        context.coordinator.styledScheme = context.environment.colorScheme
        context.coordinator.highlight(tint: UIColor(tint))
        // What the screen tests type into (build 191). A name of its own, so a change to the
        // screen around it cannot quietly stop the test from finding it.
        textView.accessibilityIdentifier = "note.editor"
        // Build 286: a tap on a task's box ticks it. This recogniser only *begins* on a box
        // (`gestureRecognizerShouldBegin`), so everywhere else the text view's own tap places
        // the caret untouched — the trap of build 114 above was a recogniser that always began.
        let boxTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.boxTapped(_:)))
        boxTap.delegate = context.coordinator
        textView.addGestureRecognizer(boxTap)
        context.coordinator.boxTap = boxTap
        // Build 339: a tap on the words of a link that opens ANOTHER APP (the board link AMS
        // Seedboard leaves in a note) opens it. Same rule as the box: it only begins there, so
        // everywhere else — also on a link to the web — the tap places the caret as before.
        let linkTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.linkTapped(_:)))
        linkTap.delegate = context.coordinator
        textView.addGestureRecognizer(linkTap)
        context.coordinator.linkTap = linkTap
        // Build 287: a long press on a box offers Cancel task / Move to tomorrow. Same rule:
        // it only begins on a box, so the text view's own long press (the loupe) is untouched.
        let boxPress = UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.boxPressed(_:)))
        boxPress.delegate = context.coordinator
        textView.addGestureRecognizer(boxPress)
        context.coordinator.boxPress = boxPress
        let menu = UIEditMenuInteraction(delegate: context.coordinator)
        textView.addInteraction(menu)
        context.coordinator.boxMenu = menu
        // The bar above the keyboard (his pick A, 11 Nov): one button for now, the checkbox.
        textView.inputAccessoryView = context.coordinator.formatBar(tint: UIColor(tint))
        return textView
    }

    func updateUIView(_ textView: UITextView, context: Context) {
        if textView.isScrollEnabled != scrolls { textView.isScrollEnabled = scrolls }
        context.coordinator.text = $text
        context.coordinator.linkDraft = $linkDraft
        context.coordinator.openLink = openLink
        context.coordinator.pictures = pictures
        if let completion, !context.coordinator.applying {
            context.coordinator.applying = true
            let done = WikiLinks.completing(textView.text, draft: completion.draft, with: completion.title)
            let pictures = PictureText.pictures(in: textView.textStorage)
            textView.text = done.text
            PictureText.reattachInOrder(pictures, to: textView.textStorage)
            textView.selectedRange = NSRange(location: min(done.cursor, (done.text as NSString).length), length: 0)
            context.coordinator.highlight(tint: UIColor(tint))
            let finished = context.coordinator.markdown()
            DispatchQueue.main.async {
                self.text = finished
                self.completion = nil
                self.linkDraft = nil
                context.coordinator.applying = false
            }
            return
        }
        var replaced = false
        let versionChanged = context.coordinator.shownVersion != pictures?.version
        if versionChanged { context.coordinator.cache = [:]; context.coordinator.shownVersion = pictures?.version }
        // Build 318: captions and PDF rows are drawn as pictures in the day's or the night's
        // ink. When the phone goes from day to night with the note open they are drawn again
        // (they stayed white on light, or dark on dark, until the note was opened again).
        let scheme = context.environment.colorScheme
        let schemeChanged = context.coordinator.styledScheme != nil && context.coordinator.styledScheme != scheme
        if schemeChanged { context.coordinator.cache = [:] }
        if versionChanged || schemeChanged || context.coordinator.markdown() != text {
            let selected = textView.selectedRange
            let before: String = textView.text
            UITraitCollection(userInterfaceStyle: scheme == .dark ? .dark : .light).performAsCurrent {
                context.coordinator.show(text)
            }
            // Build 425: at the same words, not at the same number.
            let place = TextPlace.moved(selected.location, from: before, to: textView.text)
            textView.selectedRange = NSRange(location: place, length: 0)
            replaced = true
        }
        // Restyled only when something it depends on changed, as on the Mac (build 252). This
        // runs after every key — the text is a binding — and restyling the whole note here
        // each time undid the point of restyling only the typed line (hardening-20).
        if replaced || context.coordinator.styledTint != tint || context.coordinator.styledScheme != scheme {
            context.coordinator.styledTint = tint
            context.coordinator.styledScheme = scheme
            context.coordinator.highlight(tint: UIColor(tint))
        }
    }

    @MainActor
    final class Coordinator: NSObject, UITextViewDelegate, UIGestureRecognizerDelegate, UIEditMenuInteractionDelegate {
        weak var boxTap: UIGestureRecognizer?
        weak var boxPress: UIGestureRecognizer?
        weak var linkTap: UIGestureRecognizer?
        var boxMenu: UIEditMenuInteraction?
        /// The box the open long-press menu is about.
        private var menuBox: Int?
        /// True while restyling, which sets the selection back and must not restyle again.
        private var styling = false
        private var styledLine: NSRange?
        /// The tint and the light or dark look the text was last styled with (as on the Mac).
        var styledTint: Color?
        var styledScheme: ColorScheme?
        /// Premium review, hardening-20: the change being typed, so only its lines are
        /// restyled, and the whole note once typing pauses.
        private var typing = TypingRestyle()
        private var wholeRestyle: Task<Void, Never>?
        /// The last whole restyle found the note too long to style and left it plain.
        private var plainAllOver = false
        var text: Binding<String>
        var linkDraft: Binding<LinkDraftOnScreen?>
        var openLink: (String) -> Void
        var pictures: PictureHooks?
        var shownVersion: Int?
        var cache: [String: UIImage] = [:]

        /// Puts the markdown on screen, each picture line as its picture (build 289).
        func show(_ markdown: String) {
            guard let textView else { return }
            let width = textView.bounds.width - textView.textContainerInset.left - textView.textContainerInset.right - 12
            let fallback = (textView.window?.windowScene?.screen.bounds.width ?? 390) - 40
            let shown = PictureText.display(markdown, hooks: pictures, width: width > 200 ? width : fallback, cache: &cache)
            textView.text = shown.text
            PictureText.attach(shown.pictures, to: textView.textStorage)
        }

        /// What the editor holds, as markdown.
        func markdown() -> String {
            guard let textView else { return text.wrappedValue }
            return PictureText.markdown(from: textView.textStorage)
        }

        /// The place in the markdown for a place on screen.
        func markdownOffset(_ offset: Int) -> Int {
            guard let textView else { return offset }
            return (PictureText.markdown(from: textView.textStorage, upTo: offset) as NSString).length
        }

        /// The picture under `point`, when the tap is really on it.
        func picture(at point: CGPoint) -> PictureAttachment? { pictureHit(at: point)?.1 }

        /// Build 290: the picture under `point` and its place in the text.
        func pictureHit(at point: CGPoint) -> (Int, PictureAttachment)? {
            guard let textView, let position = textView.closestPosition(to: point) else { return nil }
            let storage = textView.textStorage
            let index = textView.offset(from: textView.beginningOfDocument, to: position)
            for at in [index, index - 1] where at >= 0 && at < storage.length {
                guard let a = storage.attribute(.attachment, at: at, effectiveRange: nil) as? PictureAttachment,
                      let start = textView.position(from: textView.beginningOfDocument, offset: at),
                      let end = textView.position(from: start, offset: 1),
                      let range = textView.textRange(from: start, to: end) else { continue }
                if textView.firstRect(for: range).contains(point) { return (at, a) }
            }
            return nil
        }
        /// The picture a long press opened the menu on (build 290).
        var menuPicture: (Int, PictureAttachment)?
        /// True while a chosen title is being written in: nothing is reported meanwhile.
        var applying = false
        weak var textView: UITextView?
        private var lastTint: UIColor = .tintColor

        init(text: Binding<String>, linkDraft: Binding<LinkDraftOnScreen?>, openLink: @escaping (String) -> Void) {
            self.text = text
            self.linkDraft = linkDraft
            self.openLink = openLink
        }

        func textViewDidChange(_ textView: UITextView) {
            let now = markdown()
            if text.wrappedValue != now { text.wrappedValue = now }
            restyleAfterTyping(in: textView)
            reportDraft()
        }

        /// After a key: the lines it changed, and the whole note a moment after the last key.
        /// Whenever the change is not a plain one, the whole note straight away, as before.
        private func restyleAfterTyping(in textView: UITextView) {
            // Not under a half-typed letter; the change stays noted, so the finished letter
            // restyles the whole note.
            guard textView.markedTextRange == nil else { return }
            let storage = textView.textStorage
            guard case .lines(let block, let inCode) = typing.plan(for: storage) else {
                highlight(tint: nil)
                return
            }
            let selected = textView.selectedRange
            styling = true
            defer { styling = false }
            styledLine = cursorLine(of: textView)
            restyle(block, inCode: inCode, cursor: styledLine.map { _ in selected.location }, in: storage)
            textView.typingAttributes = MarkdownAttributes.base(color: .label)
            textView.selectedRange = selected
            restyleWholeSoon()
        }

        private func restyle(_ block: NSRange, inCode: Bool, cursor: Int?, in storage: NSTextStorage) {
            MarkdownAttributes.apply(to: storage, lines: block, inCode: inCode, tint: lastTint,
                                     primary: .label, secondary: .secondaryLabel, faint: .tertiaryLabel,
                                     hideMarkers: true, cursor: cursor)
        }

        private func restyleWholeSoon() {
            wholeRestyle?.cancel()
            wholeRestyle = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .milliseconds(400))
                guard !Task.isCancelled, let self else { return }
                self.wholeRestyle = nil
                // A very long note that is already plain all over: nothing to put right.
                if self.plainAllOver, let length = self.textView?.textStorage.length, length > MarkdownAttributes.plainOver {
                    self.typing.reset()
                } else {
                    self.highlight(tint: nil)
                }
            }
        }

        func textViewDidChangeSelection(_ textView: UITextView) {
            // Build 287: the hidden `**` / `#` show on the cursor's line only.
            if !styling, textView.markedTextRange == nil {
                if typing.isWaiting {
                    // In the middle of a key press: `textViewDidChange` restyles in a moment.
                    restyleWholeSoon()
                } else {
                    restyleIfTheCursorChangedLine(in: textView)
                }
            }
            reportDraft()
        }

        /// Only the line the cursor left and the one it came to change their look.
        private func restyleIfTheCursorChangedLine(in textView: UITextView) {
            let line = cursorLine(of: textView)
            guard line != styledLine else { return }
            let storage = textView.textStorage
            let ns = storage.mutableString
            if plainAllOver, ns.length > MarkdownAttributes.plainOver { styledLine = line; return }
            guard let old = styledLine, let line, NSMaxRange(old) <= ns.length,
                  ns.lineRange(for: NSRange(location: old.location, length: 0)) == old,
                  case .lines(let left, let leftCode) = MarkdownHighlight.restyle(of: ns, around: NSRange(location: old.location, length: 0)),
                  case .lines(let come, let comeCode) = MarkdownHighlight.restyle(of: ns, around: NSRange(location: line.location, length: 0)) else {
                highlight(tint: nil)
                return
            }
            let selected = textView.selectedRange
            styling = true
            defer { styling = false }
            styledLine = line
            restyle(left, inCode: leftCode, cursor: selected.location, in: storage)
            restyle(come, inCode: comeCode, cursor: selected.location, in: storage)
            textView.selectedRange = selected
        }

        func textViewDidBeginEditing(_ textView: UITextView) { highlight(tint: nil) }
        func textViewDidEndEditing(_ textView: UITextView) { highlight(tint: nil) }

        /// Return on a task or bullet line carries the list on (build 287).
        func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
            guard text == "\n", range.length == 0, textView.markedTextRange == nil,
                  let next = RichText.continuingList(textView.text, at: range.location) else {
                typing.willChange(textView.textStorage, in: range, to: text)
                return true
            }
            write(next.text, selection: NSRange(location: next.cursor, length: 0))
            return false
        }

        /// The line the cursor is on, or nil while the note is only being read: then every
        /// marker is hidden.
        private func cursorLine(of textView: UITextView) -> NSRange? {
            guard textView.isFirstResponder else { return nil }
            let ns = textView.text as NSString
            return ns.lineRange(for: NSRange(location: min(textView.selectedRange.location, ns.length), length: 0))
        }

        // MARK: Ticking a box, and the bar above the keyboard (build 286)

        /// The box under `point`, by the start of its `[`, when the point is really on it.
        private func boxOffset(at point: CGPoint) -> Int? {
            guard let textView, let position = textView.closestPosition(to: point) else { return nil }
            let index = textView.offset(from: textView.beginningOfDocument, to: position)
            guard let box = TaskBox.boxRange(in: textView.text, near: index),
                  let start = textView.position(from: textView.beginningOfDocument, offset: box.location),
                  let end = textView.position(from: start, offset: box.length),
                  let range = textView.textRange(from: start, to: end) else { return nil }
            let rect = textView.firstRect(for: range).insetBy(dx: -8, dy: -6)
            return rect.contains(point) ? box.location : nil
        }

        /// Build 339: the link to another app whose words lie under `point`, or nil.
        func appLink(at point: CGPoint) -> URL? {
            guard let textView, let position = textView.closestPosition(to: point) else { return nil }
            let index = textView.offset(from: textView.beginningOfDocument, to: position)
            guard let match = MarkdownLinks.appLink(at: index, in: textView.text),
                  let start = textView.position(from: textView.beginningOfDocument, offset: match.label.location),
                  let end = textView.position(from: start, offset: match.label.length),
                  let range = textView.textRange(from: start, to: end) else { return nil }
            // Really on the words (they may run over two lines), not in the empty room beside them.
            let onWords = textView.selectionRects(for: range).contains { $0.rect.insetBy(dx: -6, dy: -4).contains(point) }
            return onWords ? match.url : nil
        }

        @objc func linkTapped(_ recognizer: UITapGestureRecognizer) {
            guard let textView, let url = appLink(at: recognizer.location(in: textView)) else { return }
            UIApplication.shared.open(url)
        }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            if recognizer === linkTap, let textView {
                return appLink(at: recognizer.location(in: textView)) != nil
            }
            guard recognizer === boxTap || recognizer === boxPress, let textView else { return true }
            let point = recognizer.location(in: textView)
            if picture(at: point) != nil { return true }
            return boxOffset(at: point) != nil
        }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            recognizer === boxTap || recognizer === boxPress || recognizer === linkTap
        }

        @objc func boxTapped(_ recognizer: UITapGestureRecognizer) {
            if let textView, let picture = picture(at: recognizer.location(in: textView)) {
                textView.resignFirstResponder()
                pictures?.open(picture.path)
                return
            }
            guard let textView, let offset = boxOffset(at: recognizer.location(in: textView)),
                  let ticked = TaskBox.tick(textView.text, at: offset) else { return }
            // Build 303: the soft tap when a box is ticked done (not when one is unticked).
            if ticked.text.components(separatedBy: "[x]").count > textView.text.components(separatedBy: "[x]").count {
                Haptics.done()
            }
            write(ticked.text, cursor: nil)
            // Round 352: the last small step ticked the task above it too; say so.
            if let message = SmallSteps.parentsDoneMessage(ticked.parentsDone) {
                pictures?.stepsDone(message)
            }
        }

        @objc func boxPressed(_ recognizer: UILongPressGestureRecognizer) {
            guard recognizer.state == .began, let textView, let boxMenu else { return }
            let point = recognizer.location(in: textView)
            if let hit = pictureHit(at: point) {
                // Build 318: a PDF row has no picture menu (Caption, Copy words …).
                if hit.1.isFile { return }
                menuPicture = hit
                boxMenu.presentEditMenu(with: UIEditMenuConfiguration(identifier: "picture", sourcePoint: point))
                return
            }
            guard let offset = boxOffset(at: point) else { return }
            menuBox = offset
            boxMenu.presentEditMenu(with: UIEditMenuConfiguration(identifier: "box", sourcePoint: point))
        }

        func editMenuInteraction(_ interaction: UIEditMenuInteraction, menuFor configuration: UIEditMenuConfiguration,
                                 suggestedActions: [UIMenuElement]) -> UIMenu? {
            if configuration.identifier as? String == "picture", let (index, picture) = menuPicture {
                let caption = UIAction(title: "Caption\u{2026}") { [weak self] _ in
                    guard let self else { return }
                    self.pictures?.caption(self.markdownOffset(index), picture.link)
                }
                let copy = UIAction(title: "Copy words") { [weak self] _ in
                    self?.pictures?.copyWords(picture.path)
                }
                let show = UIAction(title: "Show words") { [weak self] _ in
                    guard let self else { return }
                    self.pictures?.showWords(self.markdownOffset(index), picture.path)
                }
                let tasks = UIAction(title: "Make tasks") { [weak self] _ in
                    guard let self else { return }
                    self.pictures?.makeTasks(self.markdownOffset(index), picture.path)
                }
                return UIMenu(children: [caption, copy, show, tasks])
            }
            guard configuration.identifier as? String == "box", let box = menuBox else { return nil }
            let cancel = UIAction(title: "Cancel task") { [weak self] _ in
                guard let self, let textView = self.textView,
                      let changed = TaskBox.cancelled(textView.text, at: box) else { return }
                self.write(changed, cursor: nil)
            }
            let tomorrow = UIAction(title: "Move to tomorrow") { [weak self] _ in
                guard let self, let textView = self.textView,
                      let changed = TaskBox.movedToTomorrow(textView.text, at: box) else { return }
                self.write(changed, cursor: nil)
            }
            return UIMenu(children: [cancel, tomorrow])
        }

        private func write(_ new: String, cursor: Int?) {
            write(new, selection: cursor.map { NSRange(location: $0, length: 0) })
        }

        /// Writes only the part that changed, through the text view, so Undo works.
        private func write(_ new: String, selection: NSRange?) {
            guard let textView else { return }
            let edit = TaskBox.edit(from: textView.text, to: new)
            guard let start = textView.position(from: textView.beginningOfDocument, offset: edit.range.location),
                  let end = textView.position(from: start, offset: edit.range.length),
                  let range = textView.textRange(from: start, to: end) else { return }
            let selected = textView.selectedRange
            textView.replace(range, withText: edit.replacement)
            let length = (textView.text as NSString).length
            var target = selection ?? NSRange(location: selected.location, length: 0)
            target.location = min(target.location, length)
            target.length = min(target.length, length - target.location)
            textView.selectedRange = target
            textViewDidChange(textView)
        }

        func formatBar(tint: UIColor) -> UIView {
            let bar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 320, height: 44))
            let task = UIBarButtonItem(image: Marks.uiImage("checkmark.square.fill", size: 22),
                                       style: .plain, target: self, action: #selector(switchTask))
            task.accessibilityLabel = "Task"
            task.accessibilityIdentifier = "format.task"
            task.tintColor = tint
            // Build 287: bold, italic and heading, drawn as letters (no stock icons).
            func letter(_ title: String, _ font: UIFont, _ id: String, _ label: String, _ action: Selector) -> UIBarButtonItem {
                let button = UIButton(type: .system)
                button.setAttributedTitle(NSAttributedString(string: title, attributes: [.font: font, .foregroundColor: tint]), for: .normal)
                button.addTarget(self, action: action, for: .touchUpInside)
                button.frame = CGRect(x: 0, y: 0, width: 40, height: 36)
                button.accessibilityLabel = label
                button.accessibilityIdentifier = id
                return UIBarButtonItem(customView: button)
            }
            let size: CGFloat = 19
            let bold = letter("B", .systemFont(ofSize: size, weight: .bold), "format.bold", "Bold", #selector(makeBold))
            let italicFont = UIFont.systemFont(ofSize: size, weight: .regular).fontDescriptor.withSymbolicTraits(.traitItalic)
                .map { UIFont(descriptor: $0, size: size) } ?? .italicSystemFont(ofSize: size)
            let italic = letter("I", italicFont, "format.italic", "Italic", #selector(makeItalic))
            let heading = letter("H", .systemFont(ofSize: size, weight: .semibold), "format.heading", "Heading", #selector(makeHeading))
            // Build 288: S struck through, and the pencil for a sketch at the end.
            let strike = letter("S", .systemFont(ofSize: size, weight: .regular), "format.strike", "Strikethrough", #selector(makeStrike))
            if let button = strike.customView as? UIButton {
                button.setAttributedTitle(NSAttributedString(string: "S", attributes: [
                    .font: UIFont.systemFont(ofSize: size, weight: .regular), .foregroundColor: tint,
                    .strikethroughStyle: NSUnderlineStyle.single.rawValue, .strikethroughColor: tint]), for: .normal)
            }
            var items: [UIBarButtonItem] = [task, bold, italic, strike, heading, .flexibleSpace()]
            if pictures != nil {
                // Build 289: the photo button beside the pencil, a choice of camera or library.
                var choices: [UIAction] = []
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    choices.append(UIAction(title: "Take photo") { [weak self] _ in self?.makePhoto(camera: true) })
                }
                choices.append(UIAction(title: "Choose photo") { [weak self] _ in self?.makePhoto(camera: false) })
                let photo = UIBarButtonItem(image: Marks.uiImage("photo", size: 22), menu: UIMenu(children: choices))
                photo.accessibilityLabel = "Photo"
                photo.accessibilityIdentifier = "format.photo"
                photo.tintColor = tint
                let sketch = UIBarButtonItem(image: Marks.uiImage("pencil", size: 22),
                                             style: .plain, target: self, action: #selector(makeSketch))
                sketch.accessibilityLabel = "Sketch"
                sketch.accessibilityIdentifier = "format.sketch"
                sketch.tintColor = tint
                items.append(photo)
                items.append(sketch)
            }
            bar.items = items
            bar.sizeToFit()
            return bar
        }

        @objc func switchTask() {
            guard let textView else { return }
            let switched = TaskBox.switchingTask(textView.text, at: textView.selectedRange.location)
            write(switched.text, cursor: switched.cursor)
        }

        @objc func makeBold() { toggle("**") }
        @objc func makeItalic() { toggle("*") }
        @objc func makeStrike() { toggle("~~") }
        @objc func makeSketch() {
            guard let textView else { return }
            let at = markdownOffset(textView.selectedRange.location)
            textView.resignFirstResponder()
            pictures?.sketch(at)
        }
        func makePhoto(camera: Bool) {
            guard let textView else { return }
            let at = markdownOffset(textView.selectedRange.location)
            textView.resignFirstResponder()
            pictures?.photo(at, camera)
        }
        @objc func makeHeading() {
            guard let textView else { return }
            let done = RichText.cyclingHeading(textView.text, at: textView.selectedRange.location)
            write(done.text, cursor: done.cursor)
        }
        private func toggle(_ marker: String) {
            guard let textView else { return }
            let done = RichText.toggling(textView.text, selection: textView.selectedRange, marker: marker)
            write(done.text, selection: done.selection)
        }

        /// Reading only: what is being typed and where the caret is.
        private func reportDraft() {
            guard !applying, let textView else { return }
            let selected = textView.selectedRange
            guard selected.length == 0,
                  let draft = WikiLinks.draft(in: textView.text, cursor: selected.location),
                  let position = textView.position(from: textView.beginningOfDocument, offset: selected.location) else {
                publish(nil)
                return
            }
            let caret = textView.caretRect(for: position)
            let onScreen = LinkDraftOnScreen(draft: draft,
                                             caret: CGPoint(x: caret.minX, y: caret.minY - textView.contentOffset.y),
                                             lineHeight: max(caret.height, 16))
            publish(onScreen)
        }

        /// Never straight away: see the macOS side. A delegate callback can land inside a
        /// SwiftUI update, and state written there sends the two round in circles.
        private func publish(_ value: LinkDraftOnScreen?) {
            guard linkDraft.wrappedValue != value else { return }
            DispatchQueue.main.async { [self] in
                if linkDraft.wrappedValue != value { linkDraft.wrappedValue = value }
            }
        }

        func highlight(tint: UIColor?) {
            guard let textView else { return }
            if let tint { lastTint = tint }
            // Not under a half-typed letter: restyling would wipe its marking.
            guard textView.markedTextRange == nil else { return }
            wholeRestyle?.cancel()
            wholeRestyle = nil
            typing.reset()
            plainAllOver = textView.textStorage.length > MarkdownAttributes.plainOver
            let selected = textView.selectedRange
            styling = true
            defer { styling = false }
            styledLine = cursorLine(of: textView)
            MarkdownAttributes.apply(to: textView.textStorage, text: textView.text, tint: lastTint,
                                     primary: .label, secondary: .secondaryLabel, faint: .tertiaryLabel,
                                     hideMarkers: true, cursor: styledLine.map { _ in selected.location })
            textView.typingAttributes = MarkdownAttributes.base(color: .label)
            textView.selectedRange = selected
        }
    }
}
/// Build 294: the iPhone and iPad text view, which pastes a copied picture into the note.
/// Text on the clipboard always pastes as text.
final class PictureTextView: UITextView {
    var onPicturePaste: ((UIImage) -> Void)?

    private var pastesPicture: Bool {
        let board = UIPasteboard.general
        return onPicturePaste != nil && board.hasImages && !board.hasStrings
    }

    override func paste(_ sender: Any?) {
        if pastesPicture, let image = UIPasteboard.general.image {
            onPicturePaste?(image)
        } else {
            super.paste(sender)
        }
    }

    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if action == #selector(paste(_:)), isEditable, pastesPicture { return true }
        return super.canPerformAction(action, withSender: sender)
    }

    /// Round 8 (build 315): on the iPhone the note's page does the scrolling, not this text
    /// view, so the find bar's "next" has nothing to scroll. **Only while the find bar is up**,
    /// a request to bring a place into view is passed on to the page. Typing is untouched.
    private var pageForFind: UIScrollView? {
        guard !isScrollEnabled, findInteraction?.isFindNavigatorVisible == true else { return nil }
        var outer = superview
        while let view = outer, !(view is UIScrollView) { outer = view.superview }
        return outer as? UIScrollView
    }

    override func scrollRectToVisible(_ rect: CGRect, animated: Bool) {
        super.scrollRectToVisible(rect, animated: animated)
        guard let page = pageForFind, !rect.isNull, !rect.isInfinite else { return }
        page.scrollRectToVisible(convert(rect, to: page).insetBy(dx: 0, dy: -60), animated: animated)
    }

    override func scrollRangeToVisible(_ range: NSRange) {
        super.scrollRangeToVisible(range)
        guard let page = pageForFind, let start = position(from: beginningOfDocument, offset: range.location),
              let end = position(from: start, offset: range.length), let found = textRange(from: start, to: end)
        else { return }
        let rect = firstRect(for: found)
        guard !rect.isNull, !rect.isInfinite else { return }
        page.scrollRectToVisible(convert(rect, to: page).insetBy(dx: 0, dy: -60), animated: true)
    }
}
#endif
