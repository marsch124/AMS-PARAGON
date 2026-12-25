#if os(macOS)
import AppKit
import ParagonCore

/// **Build 403: Send Mail to PARAGON (Mac).** Asks Apple Mail for the mails chosen in its
/// window and files each as one Inbox task (`MailMessage.inboxLine`, Core): subject, sender and
/// a link back to the mail.
///
/// Three ways in, all ending here: **Mail › Services › Send Mail to PARAGON** (the `NSServices`
/// entry in Info.plist, shown only in Mail), **File › Send Mail to PARAGON** and the button in
/// PARAGON's menu bar window, and the link `amspara://mail` (for a Stream Deck key or Shortcuts).
///
/// It never fails silently: every way it can go wrong ends in a message that says what to do.
@MainActor
enum MailBridge {
    static let mailBundleID = "com.apple.mail"

    /// What came back from Mail.
    enum Answer: Equatable {
        case mails([MailMessage])
        case problem(String)
    }

    static let script = """
    set fs to (ASCII character 31)
    set ms to (ASCII character 30)
    tell application id "com.apple.mail"
        set chosen to selection
        set out to ""
        repeat with m in chosen
            set s to ""
            set f to ""
            set i to ""
            try
                set s to subject of m
                if s is missing value then set s to ""
            end try
            try
                set f to sender of m
                if f is missing value then set f to ""
            end try
            try
                set i to message id of m
                if i is missing value then set i to ""
            end try
            set out to out & s & fs & f & fs & i & ms
        end repeat
        return out
    end tell
    """

    static func chosenMails() -> Answer {
        guard NSRunningApplication.runningApplications(withBundleIdentifier: mailBundleID).isEmpty == false else {
            return .problem("Mail is not open. Open Mail, click the mail you want, then try again.")
        }
        var error: NSDictionary?
        guard let apple = NSAppleScript(source: script) else {
            return .problem("PARAGON could not ask Mail. Nothing was sent.")
        }
        let result = apple.executeAndReturnError(&error)
        if let error {
            let number = (error[NSAppleScript.errorNumber] as? Int) ?? 0
            if number == -1743 || number == -1744 {
                return .problem("PARAGON may not talk to Mail yet. Open System Settings › Privacy & Security › Automation, open PARAGON and switch on Mail. Then try again.")
            }
            let words = (error[NSAppleScript.errorMessage] as? String) ?? "error \(number)"
            return .problem("Mail did not answer (\(words)). Nothing was sent.")
        }
        let mails = MailMessage.parse(result.stringValue ?? "")
        if mails.isEmpty {
            return .problem("No mail is chosen in Mail. Click a mail in Mail's list, then try again.")
        }
        return .mails(mails)
    }

    /// Files the chosen mails into the Inbox, and says how it went.
    static func send(model: AppModel) {
        switch chosenMails() {
        case .problem(let words):
            // In front of Mail PARAGON's own error window would not be seen: the note says it.
            MailSentNotice.show(words, problem: true)
        case .mails(let all):
            let taken = Array(all.prefix(MailMessage.limit))
            // Build 414: only the mails that are somewhere now are counted as sent.
            let lost = taken.filter { model.capture(text: $0.inboxLine, target: .inbox, asTask: true) == .lost }.count
            guard lost == 0 else {
                MailSentNotice.show(lost == taken.count ? "Not sent: PARAGON could not save the mail. Try again."
                                                        : "\(lost) of \(taken.count) mails could not be saved. Try those again.",
                                    problem: true)
                return
            }
            MailSentNotice.show(MailMessage.message(filed: taken.count, leftOut: all.count - taken.count), problem: false)
        }
    }
}

/// The Services menu's entry point. `NSMessage` in Info.plist is `sendMail`.
final class MailService: NSObject {
    static let shared = MailService()

    @objc func sendMail(_ pboard: NSPasteboard, userData: String?, error: AutoreleasingUnsafeMutablePointer<NSString?>) {
        Task { @MainActor in MailBridge.send(model: AppModel.shared) }
    }

    @MainActor static func register() {
        NSApp.servicesProvider = shared
        NSUpdateDynamicServices()
    }
}

/// A short note at the top right of the screen, so the press in Mail is answered even though
/// PARAGON stays in the background: 3 seconds when it worked, 10 when it says what is wrong.
@MainActor
enum MailSentNotice {
    private static var panel: NSPanel?

    static func show(_ words: String, problem: Bool) {
        panel?.close()
        let label = NSTextField(wrappingLabelWithString: words)
        label.preferredMaxLayoutWidth = 380
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .white
        // A plain view: a visual-effect view draws its own grey material over the colour.
        let box = NSView()
        box.wantsLayer = true
        box.layer?.cornerRadius = 10
        // PARAGON coral when it worked; dark red when it did not.
        box.layer?.backgroundColor = (problem
            ? NSColor(calibratedRed: 0.70, green: 0.16, blue: 0.16, alpha: 0.96)
            : NSColor(calibratedRed: 0.86, green: 0.38, blue: 0.31, alpha: 0.96)).cgColor
        label.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 14),
            label.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -14),
            label.topAnchor.constraint(equalTo: box.topAnchor, constant: 9),
            label.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -9),
        ])
        let fit = label.sizeThatFits(NSSize(width: 380, height: 400))
        let size = NSSize(width: fit.width + 28, height: fit.height + 18)
        let screen = NSScreen.main?.visibleFrame ?? .zero
        let frame = NSRect(x: screen.maxX - size.width - 16, y: screen.maxY - size.height - 12, width: size.width, height: size.height)
        let p = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.isOpaque = false
        p.backgroundColor = .clear
        p.level = .statusBar
        p.hasShadow = true
        p.contentView = box
        p.setAccessibilityIdentifier("mail.sentNotice")
        p.orderFrontRegardless()
        panel = p
        DispatchQueue.main.asyncAfter(deadline: .now() + (problem ? 10 : 3)) {
            if panel === p { p.close(); panel = nil }
        }
    }
}
#endif

#if os(macOS)
import SwiftUI

/// The row under **Record a thought** in PARAGON's menu bar window.
struct MacMailRow: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        HStack(spacing: 8) {
            Button {
                MailBridge.send(model: model)
            } label: {
                Text("Send chosen mail to Inbox")
            }
            .accessibilityIdentifier("menubar.sendMail")
            .help("The mails you clicked in Mail become Inbox tasks, each with a link back to the mail")
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
    }
}
#endif
