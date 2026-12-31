import SwiftUI
import AMSIcons
import ParagonCore

// 1.0 (build 280): every icon in the app is a hand-drawn mark from the AMS-Icons package —
// one 1.9 stroke on a 24-point grid, round ends, no fill — never an SF Symbol and never an
// emoji (his rule). The old symbol names stay in the code as the *names* of marks, so a row
// that said `tray` still says `tray`; this file is the one place a name becomes a drawing.

/// A mark by name.
struct MarkRef {
    /// `drawn` is a mark PARAGON draws itself, in the library's style: an SVG path on the
    /// 24-point grid, stroked with the one 1.9 line and round ends, no fill (round 9).
    enum Kind { case app(AppMark), control(ControlMark), drawn(String) }

    /// The mark's path on the 24-point grid.
    var path: String {
        switch kind {
        case .app(let mark): return mark.path
        case .control(let mark): return mark.path
        case .drawn(let path): return path
        }
    }
    let kind: Kind
    /// Degrees clockwise. A chevron that points down is the right-pointing chevron turned.
    var rotation: Double = 0
}

enum Marks {
    /// Build 399 (his ask, 10 Dec 2026: "Larger icons!!! But not larger button"): the marks in
    /// the top bar. 22 points on the iPhone and iPad (was 16, small in the round glass
    /// buttons); the Mac keeps 16. Only the mark grows, the button stays the size it was.
    /// Build 401: true on the iPhone and iPad, where his "bigger icons" rounds apply.
    #if os(macOS)
    static let isPhoneSized = false
    #else
    static let isPhoneSized = true
    #endif
    /// Build 401 (his "icons four times bigger" in the iPhone menus): a mark in a menu line —
    /// the note's … menu and a task's long-press menu — is drawn this big on the iPhone and
    /// iPad (was 17 to 22). The Mac's menus keep Apple's size.
    #if os(macOS)
    static let menu: CGFloat? = nil
    #else
    static let menu: CGFloat? = 32
    #endif
    #if os(macOS)
    static let bar: CGFloat = 16
    #else
    static let bar: CGFloat = 22
    #endif
    /// Build 399 (his words: "absolutely horrifying" — the 11-point x in Settings' search
    /// field): a button that is ONLY a mark draws it at least this big on the iPhone and iPad.
    #if os(macOS)
    static let tap: CGFloat = 16
    #else
    static let tap: CGFloat = 22
    #endif

    /// The old SF Symbol names the app has used since build 1, each with the mark it means.
    static let byName: [String: MarkRef] = [
        // Sidebar and parts
        "tray": .init(kind: .app(.inbox)),
        "tray.full": .init(kind: .app(.trayFull)),
        "sun.max": .init(kind: .app(.today)),
        "calendar": .init(kind: .app(.calendar)),
        "calendar.badge.clock": .init(kind: .app(.timeBlocks)),
        // 311: "checklist" is a list of tasks (the ticked list); the weekly review has its own mark.
        "checklist": .init(kind: .control(.list)),
        "checklist.checked": .init(kind: .app(.review)),
        "point.3.filled.connected.trianglepath.dotted": .init(kind: .app(.map)),
        "clock.arrow.circlepath": .init(kind: .app(.recent)),
        "trash": .init(kind: .app(.bin)),
        "doc.badge.gearshape": .init(kind: .app(.templates)),
        "text.append": .init(kind: .app(.snippets)),
        "number": .init(kind: .app(.tags)),
        "magnifyingglass": .init(kind: .app(.search)),
        "star.fill": .init(kind: .app(.aspiration)),
        "star": .init(kind: .app(.aspiration)),
        "target": .init(kind: .app(.goal)),
        "scope": .init(kind: .app(.goal)),
        "flag": .init(kind: .app(.project)),
        "flag.checkered": .init(kind: .app(.finished)),
        // Round 9 (build 316): a task's deadline has a mark of its own — a pennant on its pole,
        // standing on the finish line. The project keeps the waving flag.
        "deadline": .init(kind: .drawn(Marks.deadlinePath)),
        // Build 428: a milestone, a day something must be ready (the AMS-Icons diamond).
        "milestone": .init(kind: .drawn(Marks.milestonePath)),
        // Build 429: a Pomodoro (in AMS PomoTimer) — the tomato the method is named after.
        "pomodoro": .init(kind: .drawn(Marks.pomodoroPath)),
        "browse": .init(kind: .drawn(Marks.browsePath)),
        // Build 405: Ask your notes — a speech bubble with a question mark in it.
        "ask.notes": .init(kind: .drawn(Marks.askNotesPath)),
        // Build 401: Pin in the note's … menu (a push pin; it had no mark).
        "pin": .init(kind: .drawn(Marks.pinPath)),
        // Build 401 (his "the three dots are too small, take away the padding"): three big
        // dots and no ring, for the note's … button on the iPhone.
        "more.dots": .init(kind: .drawn(Marks.moreDotsPath)),
        // Build 332: One thing — the figure 1 (build 393: without the ring it first had).
        "one.thing": .init(kind: .drawn(Marks.oneThingPath)),
        // Round 350: a place a reminder rings at (a pin), and a person a task or note is about
        // (a head and shoulders, not the circled person of Waiting for).
        "mappin": .init(kind: .drawn(Marks.mappinPath)),
        "person.linked": .init(kind: .drawn(Marks.personLinkedPath)),
        // Build 361: two people — a project shared with someone (AMS-Icons app mark "people").
        "people": .init(kind: .drawn(Marks.peoplePath)),
        // Build 423: a bell — Apple Reminders rings for this (AMS-Icons app mark "bell").
        "bell": .init(kind: .drawn(Marks.bellPath)),
        // Round 350 (voice-controls): a microphone, for the Voice notes page.
        "voice": .init(kind: .drawn(Marks.voicePath)),
        // Build 343: a Google notebook linked to a Resource — the ringed notebook from the
        // AMS-Icons catalog ("notebook"), so it is not mistaken for Linked notes' chain link.
        "notebook": .init(kind: .drawn(Marks.notebookPath)),
        // Build 421: the kinds of a project's Material, one mark each: a mind map (a middle with
        // four branches), a file (a paper clip), a page or video (a window that plays), a mail
        // (the AMS-Icons envelope), and anything else (the arrow that means "opens another app",
        // the same mark as everywhere else; not a diamond, the milestone's sign, and not the
        // chain link, which is Linked notes on the same page).
        "material.map": .init(kind: .drawn(Marks.materialMapPath)),
        "material.file": .init(kind: .drawn(Marks.materialFilePath)),
        "material.page": .init(kind: .drawn(Marks.materialPagePath)),
        "material.mail": .init(kind: .drawn(Marks.materialMailPath)),
        "material.other": .init(kind: .app(.openLink)),
        // Build 344: the views of the Projects page. Three rows (List), three columns of
        // different heights (Board), two cards with a line of words each (Cards) — not four
        // squares, which is an area.
        "projects.rows": .init(kind: .drawn(Marks.rowsPath)),
        "projects.columns": .init(kind: .drawn(Marks.columnsPath)),
        "projects.cards": .init(kind: .drawn(Marks.cardsPath)),
        "circle.grid.2x2": .init(kind: .app(.area)),
        "books.vertical": .init(kind: .app(.resource)),
        "archivebox": .init(kind: .app(.archive)),
        "archivebox.and.arrow.down": .init(kind: .app(.archiveDown)),
        "folder": .init(kind: .app(.folder)),
        "briefcase": .init(kind: .app(.work)),
        "doc.text": .init(kind: .app(.page)),
        // Actions
        "tray.and.arrow.down": .init(kind: .app(.capture)),
        "tray.and.arrow.down.fill": .init(kind: .app(.capture)),
        "arrow.triangle.2.circlepath": .init(kind: .app(.sync)),
        "eye": .init(kind: .app(.read)),
        "eye.slash": .init(kind: .app(.readOff)),
        "chevron.left": .init(kind: .app(.back)),
        "chevron.backward": .init(kind: .app(.back)),
        "chevron.right": .init(kind: .app(.forward)),
        "chevron.forward": .init(kind: .app(.forward)),
        "chevron.down": .init(kind: .app(.forward), rotation: 90),
        "chevron.up": .init(kind: .app(.forward), rotation: -90),
        "moon.fill": .init(kind: .app(.moon)),
        "sunrise": .init(kind: .app(.sunrise)),
        "cup.and.saucer.fill": .init(kind: .app(.cup)),
        "hourglass": .init(kind: .app(.hourglass)),
        "person.crop.circle": .init(kind: .app(.person)),
        "person.crop.circle.badge.questionmark": .init(kind: .app(.question)),
        "link": .init(kind: .app(.link)),
        "icloud": .init(kind: .app(.cloud)),
        "icloud.and.arrow.down": .init(kind: .app(.cloudDown)),
        "exclamationmark.triangle": .init(kind: .app(.warning)),
        "exclamationmark.triangle.fill": .init(kind: .app(.warning)),
        "exclamationmark.circle": .init(kind: .app(.warningCircle)),
        "exclamationmark": .init(kind: .app(.exclamation)),
        "timer": .init(kind: .app(.timer)),
        "clock": .init(kind: .app(.clock)),
        "clock.badge.exclamationmark": .init(kind: .app(.clockAlert)),
        "circle.dashed": .init(kind: .app(.ringDashed)),
        "square.and.pencil": .init(kind: .app(.compose)),
        "bookmark": .init(kind: .app(.bookmark)),
        "list.bullet.indent": .init(kind: .app(.listIndent)),
        "info.circle": .init(kind: .app(.info)),
        "hand.draw": .init(kind: .app(.hand)),
        "paintpalette": .init(kind: .app(.palette)),
        "ruler": .init(kind: .app(.ruler)),
        // Build 318: a goal's number has a mark of its own — a rising line on two axes — so
        // **Set a number…** does not wear the measure's ruler beside it.
        "chart.line": .init(kind: .drawn(Marks.chartPath)),
        "repeat": .init(kind: .app(.`repeat`)),
        "questionmark.circle": .init(kind: .app(.question)),
        "arrow.up.right": .init(kind: .app(.openLink)),
        "arrow.up.forward.app": .init(kind: .app(.openApp)),
        "arrow.up.circle.fill": .init(kind: .app(.send)),
        "arrow.down.left": .init(kind: .app(.arrowDownLeft)),
        "arrow.down": .init(kind: .app(.arrowDown)),
        "square.and.arrow.up": .init(kind: .app(.share)),
        "shippingbox": .init(kind: .app(.parcel)),
        "minus": .init(kind: .app(.minus)),
        "plus.magnifyingglass": .init(kind: .app(.zoomIn)),
        "minus.magnifyingglass": .init(kind: .app(.zoomOut)),
        "line.3.horizontal.decrease.circle": .init(kind: .app(.filter)),
        "arrow.turn.left.up": .init(kind: .app(.undo)),
        "circle.fill": .init(kind: .app(.dot)),
        "lock": .init(kind: .app(.lock)),
        "checkmark.square.fill": .init(kind: .control(.ticked)),
        "minus.circle": .init(kind: .control(.minusCircle)),
        "square.grid.2x2": .init(kind: .app(.area)),
        "pause.circle": .init(kind: .control(.pause)),
        // Build 317: the focus bar's Pause, Go on and Stop. Play and pause are the library's
        // drawings; it has no stop mark, so the square is drawn here in the same line.
        "play.fill": .init(kind: .control(.play)),
        "pause.fill": .init(kind: .control(.pause)),
        "stop.fill": .init(kind: .drawn(Marks.stopPath)),
        // Control marks the package already had
        "plus": .init(kind: .control(.add)),
        "plus.circle": .init(kind: .control(.addCircle)),
        "plus.circle.fill": .init(kind: .control(.addCircle)),
        "pencil": .init(kind: .control(.edit)),
        "photo": .init(kind: .control(.photo)),
        // Round 350 (capture-inbox): dictate, scan a paper list, snooze (paths in CaptureMarks.swift).
        "mic": .init(kind: .drawn(Marks.micPath)),
        "scan.list": .init(kind: .drawn(Marks.scanListPath)),
        "checkmark":.init(kind: .control(.check)),
        "checkmark.circle": .init(kind: .control(.ticked)),
        "checkmark.circle.fill": .init(kind: .control(.ticked)),
        "checkmark.seal": .init(kind: .control(.ticked)),
        "circle": .init(kind: .control(.circle)),
        "xmark": .init(kind: .control(.close)),
        "xmark.circle": .init(kind: .control(.closeCircle)),
        "ellipsis.circle": .init(kind: .control(.more)),
        "ellipsis": .init(kind: .control(.more)),
        "gear": .init(kind: .control(.settings)),
        "gearshape": .init(kind: .control(.settings)),
        "list.bullet": .init(kind: .control(.list)),
    ]

    /// The deadline's mark: a pole, a three-cornered pennant and the finish line under it.
    static let rowsPath = "M4 6h16 M4 12h16 M4 18h16"
    static let columnsPath = "M4.5 4.5h3.5v15h-3.5Z M10.25 4.5h3.5v9.5h-3.5Z M16 4.5h3.5v12.5h-3.5Z"
    static let cardsPath = "M3.5 6h7.5v12h-7.5Z M13 6h7.5v12h-7.5Z M5.5 14.5h3.5 M15 14.5h3.5"
    static let moreDotsPath = "M6.6 12a1.6 1.6 0 1 1-3.2 0a1.6 1.6 0 1 1 3.2 0 M13.6 12a1.6 1.6 0 1 1-3.2 0a1.6 1.6 0 1 1 3.2 0 M20.6 12a1.6 1.6 0 1 1-3.2 0a1.6 1.6 0 1 1 3.2 0"
    static let pinPath = "M9 3h6 M10 3v5.5L7 12.5h10L14 8.5V3 M12 12.5V21"
    static let mappinPath = "M12 20.5C8 15.5 6 12.5 6 9.5a6 6 0 0 1 12 0c0 3-2 6-6 11Z M12 7.6a1.9 1.9 0 1 0 0 3.8a1.9 1.9 0 1 0 0-3.8Z"
    static let personLinkedPath = "M12 4.5a3.5 3.5 0 1 0 0 7a3.5 3.5 0 1 0 0-7Z M5 20c0-3.9 3.1-6.5 7-6.5s7 2.6 7 6.5"
    /// Build 423: the AMS-Icons app mark "bell" — a clapper on top, the bell, its tongue.
    static let bellPath = "M12 3.2v1.8 M6 16.5V11a6 6 0 0 1 12 0v5.5l1.5 2h-15Z M10 20.5a2 2 0 0 0 4 0"
    static let peoplePath = "M10 6a3 3 0 1 0 0 6a3 3 0 1 0 0-6Z M4 20c0-3.6 2.7-6 6-6s6 2.4 6 6 M15.2 5.3a2.6 2.6 0 1 1 1.3 4.9 M17.8 14.2c2.2.6 3.7 2.7 3.7 5.8"
    /// Build 421: the kinds of a project's Material.
    static let materialMapPath = "M9 9.5h6a2.5 2.5 0 0 1 0 5H9a2.5 2.5 0 0 1 0-5Z M7.6 9.6C6.6 7.2 6 5.5 3 5.5 M7.6 14.4C6.6 16.8 6 18.5 3 18.5 M16.4 9.6C17.4 7.2 18 5.5 21 5.5 M16.4 14.4C17.4 16.8 18 18.5 21 18.5"
    static let materialFilePath = "M19.5 11.5L12.3 18.7a4.6 4.6 0 0 1-6.5-6.5L13.4 4.6a3.1 3.1 0 0 1 4.4 4.4L10.4 16.4a1.6 1.6 0 0 1-2.3-2.3L14.8 7.4"
    static let materialPagePath = "M5 4.5h14a2 2 0 0 1 2 2v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-11a2 2 0 0 1 2-2Z M3 8.5h18 M10.3 11.3v5.2l4.3-2.6Z"
    static let materialMailPath = "M5 5.5h14c.8 0 1.5.7 1.5 1.5v10c0 .8-.7 1.5-1.5 1.5H5c-.8 0-1.5-.7-1.5-1.5V7c0-.8.7-1.5 1.5-1.5Z M4.2 6.6L12 13l7.8-6.4"
    /// Build 400 (his words: "it is not only search"): Browse = your places + search, so a
    /// folder with a magnifier at its lower right, on the 24-point grid in the library's style.
    static let browsePath = "M10 20H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h4.2l2 2H19a2 2 0 0 1 2 2v2 M3 9.5h8 M19.5 16a3.5 3.5 0 1 1-7 0a3.5 3.5 0 1 1 7 0 M18.6 18.6L21.5 21.5"
    /// Build 405: Ask your notes. A speech bubble with its tail at the lower left and a
    /// question mark inside, on the 24-point grid in the library's style.
    static let askNotesPath = "M5 4h14a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2h-7.5L7 20.5V17H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2Z M9.9 8.6a2.2 2.2 0 1 1 3.3 1.9c-.8.5-1.2 1-1.2 1.7 M12 14.2v.1"
    static let pomodoroPath = "M12 8.4C9.2 6.6 4 7.4 4 13.2C4 17.6 7.6 20.5 12 20.5C16.4 20.5 20 17.6 20 13.2C20 7.4 14.8 6.6 12 8.4Z M12 8.4V3.5 M7.8 4.9C8.6 7 10.2 8.2 12 8.4C13.8 8.2 15.4 7 16.2 4.9"
    static let milestonePath = "M12 4L20 12L12 20L4 12Z"
    static let deadlinePath = "M7 20.5V3.5 M7 4.5L18.5 8.75L7 13 M3.5 20.5h13"

    /// One thing (build 332): a ring with the figure 1 in it.
    /// Notebook (build 343): the AMS-Icons catalog's "notebook" drawing, a book with rings.
    static let notebookPath = "M6 3.5h11.5c.6 0 1 .4 1 1v15c0 .6-.4 1-1 1H6Z M4.5 7h3 M4.5 12h3 M4.5 17h3 M10 8h5.5 M10 12h5.5"

    /// Round 350: a microphone — a rounded body, the cradle round it, a stem and a foot.
    static let voicePath = "M12 3.5a3 3 0 0 1 3 3V12a3 3 0 0 1-6 0V6.5a3 3 0 0 1 3-3Z M6.5 11a5.5 5.5 0 0 0 11 0 M12 16.5V20.5 M9 20.5h6"

    // Build 393: the figure 1 on its own (a stem, its flag and its foot). The ring that was round it is
    // the sync mark's now, and nothing else's.
    static let oneThingPath = "M8.8 8.4L13 5.5V18.5 M8.8 18.5H17.2"

    /// A goal's number: two axes and a line that climbs.
    static let chartPath = "M4.5 4.5V19.5H20 M8 15.5L11.5 11.5L14.5 13.5L19.5 7.5"

    /// Stop: a square with round corners, the same drawing as on the Lock Screen banner.
    static let stopPath = "M7 7h10v10h-10Z"

    /// The mark for a name. A name nobody mapped draws the dot, and says so in a debug build,
    /// so a missing drawing is noticed on the first screen and never ships as a blank.
    static func ref(_ name: String) -> MarkRef {
        if let found = byName[name] { return found }
        #if DEBUG
        print("PARAGON: no mark is drawn for the icon name \(name)")
        #endif
        return MarkRef(kind: .app(.dot))
    }

    /// The SVG path of the mark, for the few places that need to draw it themselves.
    static func path(_ name: String) -> String {
        ref(name).path
    }
}

/// A hand-drawn mark in place of `Image(systemName:)`. It takes the colour of the text around
/// it, like the symbol did.
///
/// Round 5 of the premium review: a mark has its size one of two ways. `size:` is a fixed
/// number of points (17 in the toolbar, 14 on a small button) and never changes. `text:` is
/// the text style the mark sits beside: it is sized by `MarkRule.size(for:)` and grows with
/// the text size chosen in the iPhone's settings. With neither it sits beside body text (16).
/// `.font(…)` and `.imageScale(…)` on a mark do nothing — it is a drawing, not a symbol.
struct MarkImage: View {
    let name: String
    /// A fixed size in points, or nil when the mark follows a text style.
    private let fixed: CGFloat?
    /// The text the mark stands beside, whose first line it centres on (build 346).
    private let textStyle: MarkRule.TextStyle
    @ScaledMetric private var scaled: CGFloat

    init(_ name: String, size: CGFloat) {
        self.name = name
        self.fixed = size
        self.textStyle = .body
        self._scaled = ScaledMetric(wrappedValue: size)
    }

    init(_ name: String, text: MarkRule.TextStyle = .body) {
        self.name = name
        self.fixed = nil
        self.textStyle = text
        self._scaled = ScaledMetric(wrappedValue: CGFloat(MarkRule.size(for: text)), relativeTo: text.fontStyle)
    }

    /// Half points are fine on screen and keep the drawn images few.
    private var size: CGFloat { fixed ?? (scaled * 2).rounded() / 2 }

    var body: some View {
        // A template image rather than a stroked shape: a macOS toolbar, a menu, a context
        // menu and the iPhone's tab bar draw only images, and a shape there came out blank
        // (the first pictures of build 280). The image is drawn by a handler, so it is crisp
        // at any scale, and it takes the colour of the text around it as the symbol did.
        Marks.templateImage(name, size: size)
            .renderingMode(.template)
            .resizable()
            .frame(width: size, height: size)
            // Build 346, his "I hate out-of-alignment stuff": in a row lined up on the words'
            // baseline, a mark stood its bottom on that line and hung above the words. Its
            // centre now meets the middle of the first line of the text beside it. A row that
            // places its mark itself (`alignmentGuide` outside) still wins.
            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + textStyle.capMiddle }
    }
}

extension MarkRule.TextStyle {
    /// Half a capital letter's height in Apple's font of this style (build 346).
    var capMiddle: CGFloat {
        let style: PlatformFont.TextStyle
        switch self {
        case .largeTitle: style = .largeTitle
        case .title: style = .title1
        case .title2: style = .title2
        case .title3: style = .title3
        case .headline: style = .headline
        case .body: style = .body
        case .callout: style = .callout
        case .subheadline: style = .subheadline
        case .footnote: style = .footnote
        case .caption: style = .caption1
        case .caption2: style = .caption2
        }
        return PlatformFont.preferredFont(forTextStyle: style).capHeight / 2
    }
}

extension MarkRule.TextStyle {
    /// Apple's text style of the same name, for growing with the text size.
    var fontStyle: Font.TextStyle {
        switch self {
        case .largeTitle: return .largeTitle
        case .title: return .title
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .body: return .body
        case .callout: return .callout
        case .subheadline: return .subheadline
        case .footnote: return .footnote
        case .caption: return .caption
        case .caption2: return .caption2
        }
    }
}

extension Marks {
    /// One image per name and size, drawn once.
    private static var cache: [String: Image] = [:]

    static func templateImage(_ name: String, size: CGFloat) -> Image {
        // The key counts in hundredths of a point, so 9.92 and 9.920000001 are one image.
        let key = "\(name)@\(Int((size * 100).rounded()))"
        if let done = cache[key] { return done }
        #if canImport(UIKit)
        let made = image(name, size: size)
        #else
        let made = Image(nsImage: nsImage(name, size: size))
        #endif
        cache[key] = made
        return made
    }

    /// The line to draw a mark of that size with, on the 24-point grid: 1.9, and heavier for
    /// a mark under 16 points so that it is never thinner than 1.3 points on screen.
    static func gridLine(forSize size: CGFloat) -> CGFloat {
        CGFloat(MarkRule.lineWidth(forSize: Double(size)))
    }
}

/// A `Label` whose icon is a hand-drawn mark, in place of `Label(_:systemImage:)`. The mark
/// has a fixed `size:` or follows a `text:` style, as `MarkImage` does; `.font(…)` on the
/// label sets the words only.
struct MarkLabel: View {
    let title: String
    let name: String
    private let fixed: CGFloat?
    private let style: MarkRule.TextStyle

    init(_ title: String, _ name: String, size: CGFloat) {
        self.title = title
        self.name = name
        self.fixed = size
        self.style = .body
    }

    init(_ title: String, _ name: String, text: MarkRule.TextStyle = .body) {
        self.title = title
        self.name = name
        self.fixed = nil
        self.style = text
    }

    /// Build 401: set by `.menuMarks()` on a menu's lines; wins over the label's own size.
    @Environment(\.menuMarkSize) private var menuSize

    var body: some View {
        Label {
            Text(title)
        } icon: {
            if let menuSize {
                MarkImage(name, size: menuSize)
            } else if let fixed {
                MarkImage(name, size: fixed)
            } else {
                MarkImage(name, text: style)
            }
        }
    }
}

/// A mark and its words as one row, 4 points apart (build 325). A `Label` in a list takes the
/// list's own spacing, about 16 points, which parted the mark from its words in the weekly
/// review. The words stay on one line.
struct MarkWords: View {
    let title: String
    let name: String
    var text: MarkRule.TextStyle = .footnote

    init(_ title: String, _ name: String, text: MarkRule.TextStyle = .footnote) {
        self.title = title
        self.name = name
        self.text = text
    }

    var body: some View {
        HStack(spacing: 4) {
            MarkImage(name, text: text)
            Text(title).lineLimit(1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(title))
    }
}

#if canImport(UIKit)
import UIKit

extension Marks {
    /// The mark as a template image, for the places UIKit draws itself: the tab bar.
    static func image(_ name: String, size: CGFloat = 24) -> Image {
        Image(uiImage: uiImage(name, size: size))
    }

    /// Build 406: each name and size is drawn once and then handed out again. The tab bar asks
    /// for its marks on every redraw; before, every ask drew a new picture (prevention: the same
    /// fault made menu labels loop in two other apps).
    private static let drawnOnce = DrawnOnce<UIImage>()

    /// The same drawing as a UIKit image, for the bar above the keyboard (build 286).
    static func uiImage(_ name: String, size: CGFloat = 24) -> UIImage {
        drawnOnce.value(for: "\(name)|\(size)") { drawUIImage(name, size: size) }
    }

    private static func drawUIImage(_ name: String, size: CGFloat) -> UIImage {
        let ref = ref(name)
        let path = ref.path
        let scale: CGFloat = size / 24
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        let drawn = renderer.image { context in
            let cg = context.cgContext
            cg.translateBy(x: size / 2, y: size / 2)
            cg.rotate(by: ref.rotation * .pi / 180)
            cg.translateBy(x: -size / 2, y: -size / 2)
            cg.scaleBy(x: scale, y: scale)
            cg.addPath(GridShape(d: path).path(in: CGRect(x: 0, y: 0, width: 24, height: 24)).cgPath)
            cg.setLineWidth(gridLine(forSize: size))
            cg.setLineCap(.round)
            cg.setLineJoin(.round)
            cg.setStrokeColor(UIColor.black.cgColor)
            cg.strokePath()
        }
        return drawn.withRenderingMode(.alwaysTemplate)
    }
}
#endif

#if os(macOS)
import AppKit

extension Marks {
    /// The mark as a template image, for the places AppKit draws itself: the menu bar items.
    static func nsImage(_ name: String, size: CGFloat = 18) -> NSImage {
        let ref = ref(name)
        let path = ref.path
        let image = NSImage(size: NSSize(width: size, height: size), flipped: true) { _ in
            guard let cg = NSGraphicsContext.current?.cgContext else { return false }
            let scale = size / 24
            cg.translateBy(x: size / 2, y: size / 2)
            cg.rotate(by: ref.rotation * .pi / 180)
            cg.translateBy(x: -size / 2, y: -size / 2)
            cg.scaleBy(x: scale, y: scale)
            cg.addPath(GridShape(d: path).path(in: CGRect(x: 0, y: 0, width: 24, height: 24)).cgPath)
            cg.setLineWidth(gridLine(forSize: size))
            cg.setLineCap(.round)
            cg.setLineJoin(.round)
            cg.setStrokeColor(NSColor.black.cgColor)
            cg.strokePath()
            return true
        }
        image.isTemplate = true
        return image
    }
}
#endif

/// Build 401: the size of the marks in a menu's lines, where `.menuMarks()` sets it.
private struct MenuMarkSizeKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

extension EnvironmentValues {
    var menuMarkSize: CGFloat? {
        get { self[MenuMarkSizeKey.self] }
        set { self[MenuMarkSizeKey.self] = newValue }
    }
}

extension View {
    /// Build 401: the iPhone and iPad draw every mark in these menu lines `Marks.menu` big.
    func menuMarks() -> some View { environment(\.menuMarkSize, Marks.menu) }
}
