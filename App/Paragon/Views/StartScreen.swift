import SwiftUI
import ParagonCore

/// **The start screen** (build 329, his pick on 2026-11-16: look 3, "Only when I tap"). One calm
/// page in the app icon's look at every fresh start: the slate ground, the white drawing, the
/// name, the day and what is waiting. It stays until he taps it, and it never shows when he was
/// sent somewhere by name (`StartScreenRule`, Core, tested).
///
/// The same by day and by night, like the icon itself: the colours here are the icon's own
/// (`Tools/make_icon.py`), not a part's tint.
struct StartScreen: View {
    @EnvironmentObject private var model: AppModel
    #if os(macOS)
    @FocusState private var hasKeys: Bool
    @Environment(\.openWindow) private var openWindow
    #endif

    /// The icon's flat ground, #262D32.
    static let slate = Color(red: 38 / 255, green: 45 / 255, blue: 50 / 255)
    /// PARAGON coral, the night shade (#FF7684; #FF7A6E in 387–388), on the always-dark ground.
    private static let coral = Color(red: 1.0, green: 0x76 / 255, blue: 0x84 / 255)
    private static let quiet = Color(red: 190 / 255, green: 198 / 255, blue: 204 / 255)

    /// Only once the notes are open: before that the numbers would be two wrong zeros.
    private var opened: Bool { model.vault != nil }

    var body: some View {
        ZStack {
            Self.slate.ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                IconDrawing(size: 132)
                    .padding(.bottom, 22)
                Text("PARAGON")
                    .font(Txt.bandNumber)
                    .foregroundStyle(Color.white)
                    .padding(.bottom, 12)
                // Build 387: PARAGON coral, a short rule under the name and the weekday in it.
                // The start screen is always dark, so the night coral is the one used.
                Capsule()
                    .fill(Self.coral)
                    .frame(width: 44, height: 4)
                    .padding(.bottom, 14)
                    .accessibilityHidden(true)
                // Build 346, his picture: the weekday and the date each on their own line.
                Text(StartScreenRule.weekdayLine(.today()))
                    .font(Txt.sectionTitle)
                    .foregroundStyle(Self.coral)
                Text(StartScreenRule.dateLine(.today()))
                    .font(Txt.value.monospacedDigit())
                    .foregroundStyle(Self.quiet)
                    .padding(.bottom, 18)
                // What is waiting, one thing per line with its mark: the calendar for what is
                // due, the Inbox's tray for the Inbox. The two marks stand one above the other
                // and the words start at one place. The lines keep their place while the notes
                // open, so nothing jumps when they fill.
                VStack(alignment: .leading, spacing: 8) {
                    // Build 393: each line is a door — it leaves the start screen and goes there.
                    Button { model.leaveStartScreen(thenOpen: .today) } label: {
                        waitingRow("calendar", opened ? StartScreenRule.dueLine(model.sidebarCounts.dueByToday) : " ")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("start.due")
                    Button { model.leaveStartScreen(thenOpen: .inbox) } label: {
                        waitingRow("tray", opened ? StartScreenRule.inboxLine(model.count(for: .inbox)) : " ")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("start.inbox")
                    // Build 393: after an update, one line in PARAGON's coral opens What's new.
                    if let build = model.newInBuild, opened {
                        Button { readWhatsNew() } label: {
                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text(NewVersionRule.line(build: build))
                                    .font(Txt.value)
                                    .foregroundStyle(Self.coral)
                                MarkImage("chevron.right", size: 12)
                                    .foregroundStyle(Self.coral)
                                    .centredOnFirstLine()
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)
                        .accessibilityIdentifier("start.new")
                    }
                }
                .opacity(opened ? 1 : 0)
                // Unseen lines take no tap: before the notes are open a tap just goes in.
                .allowsHitTesting(opened)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("start.waiting")
                Spacer(minLength: 0)
                Spacer(minLength: 0)
                // Build 346, his picture: no "Tap to start" and no version line. A tap or a
                // key anywhere still starts, as before; the version stays in Settings › About.
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture { model.leaveStartScreen() }
        .onAppear { model.registerStartForNewVersion() }
        #if os(macOS)
        // Any key, as the hint says. The page takes the keys while it is up.
        .focusable()
        .focusEffectDisabled()
        .focused($hasKeys)
        .onKeyPress { _ in
            model.leaveStartScreen()
            return .handled
        }
        .onAppear { hasKeys = true }
        #endif
        .accessibilityElement(children: .contain)
        // The lines are buttons of their own since build 393, so the page no longer reads its
        // children as one label; it says its name itself.
        .accessibilityLabel("PARAGON")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("start.screen")
    }

    /// Leaves the start screen and opens What's new: the Help window on the Mac, a page over the
    /// window on the iPhone and iPad. The line is gone from then on.
    private func readWhatsNew() {
        model.newVersionPressed()
        model.leaveStartScreen()
        #if os(macOS)
        openWindow(id: "help", value: HelpView.Page.versionHistory)
        #else
        model.afterUpdate { model.activeSheet = .whatsNew }
        #endif
    }

    private func waitingRow(_ mark: String, _ words: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            MarkImage(mark, size: 18)
                .foregroundStyle(Color.white)
                .centredOnFirstLine()
            Text(words)
                .font(Txt.value)
                .foregroundStyle(Self.quiet)
            // Build 393: the small chevron says the line is a door.
            MarkImage("chevron.right", size: 12)
                .foregroundStyle(Self.quiet)
                .centredOnFirstLine()
        }
        .contentShape(Rectangle())
    }
}

/// The app icon's drawing — a tick and three squares, the four PARA boxes with the first one
/// done — as a line, on the icon library's 24-point grid with its one 1.9 stroke and round
/// ends. The numbers are `Tools/make_icon.py`'s, so this is the icon and not a look-alike.
struct IconDrawing: View {
    var size: CGFloat
    var colour: Color = .white

    var body: some View {
        IconDrawingShape()
            .stroke(colour, style: StrokeStyle(lineWidth: 1.9 * size / 24, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

private struct IconDrawingShape: Shape {
    func path(in rect: CGRect) -> Path {
        let k = min(rect.width, rect.height) / 24
        // Lifted 0.4 of a grid point, as in the icon: the ink's middle is 12.4, not 12.
        let ox = rect.midX - 12 * k, oy = rect.midY - 12.4 * k
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: ox + x * k, y: oy + y * k) }
        var path = Path()
        path.move(to: point(4.8, 8.6))
        path.addLine(to: point(7.0, 10.9))
        path.addLine(to: point(11.0, 6.1))
        for (x, y) in [(13.6, 4.6), (4.2, 14.0), (13.6, 14.0)] as [(CGFloat, CGFloat)] {
            let corner = point(x, y)
            path.addRoundedRect(in: CGRect(x: corner.x, y: corner.y, width: 6.2 * k, height: 6.2 * k),
                                cornerSize: CGSize(width: 1.5 * k, height: 1.5 * k))
        }
        return path
    }
}

/// The icon as a small tile, for the welcome page: the slate ground with the white drawing.
struct AppIconTile: View {
    var side: CGFloat = 64

    var body: some View {
        RoundedRectangle(cornerRadius: side * 0.225, style: .continuous)
            .fill(StartScreen.slate)
            .frame(width: side, height: side)
            .overlay { IconDrawing(size: side * 0.62) }
            .accessibilityHidden(true)
    }
}
