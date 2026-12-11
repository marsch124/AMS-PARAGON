import Foundation

/// **Build 403: Send Mail to PARAGON.** The mails chosen in Apple Mail on the Mac become one
/// Inbox task each: the subject, who sent it, and a link straight back to the mail.
///
/// The Mac app asks Mail for the chosen mails (`MailBridge`, App) and hands the answer here as
/// text; everything that decides what the line looks like lives here, so it is tested on its own.
public struct MailMessage: Equatable, Sendable {
    public var subject: String
    /// "Anna Svensson <anna@example.se>", or only the address.
    public var sender: String
    /// The mail's own Message-ID, with or without the angle brackets.
    public var messageID: String

    public init(subject: String, sender: String, messageID: String) {
        self.subject = subject
        self.sender = sender
        self.messageID = messageID
    }

    /// The person's name, or the address when the mail carries no name.
    public var senderName: String {
        let s = sender.trimmingCharacters(in: .whitespacesAndNewlines)
        if let lt = s.firstIndex(of: "<") {
            let name = s[..<lt].trimmingCharacters(in: CharacterSet.whitespaces.union(CharacterSet(charactersIn: "\"")))
            if !name.isEmpty { return name }
            return s[s.index(after: lt)...].trimmingCharacters(in: CharacterSet(charactersIn: "> "))
        }
        return s
    }

    /// `message://%3C…%3E` — Mail on the Mac, iPhone and iPad opens the mail itself from this.
    /// Nil when the mail has no Message-ID (then the line has no link, but is still filed).
    public var link: URL? {
        let id = messageID.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "<>")))
        guard !id.isEmpty else { return nil }
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~!$&'*+=@")
        guard let encoded = id.addingPercentEncoding(withAllowedCharacters: allowed) else { return nil }
        return URL(string: "message://%3C\(encoded)%3E")
    }

    /// The one Inbox line: `Subject — from Name [Open the mail](message://…)`.
    /// Square brackets in the subject become round ones, so the line stays one task and one link.
    public var inboxLine: String {
        var subject = self.subject
            .replacingOccurrences(of: "[", with: "(")
            .replacingOccurrences(of: "]", with: ")")
            .components(separatedBy: .newlines).joined(separator: " ")
            .trimmingCharacters(in: .whitespaces)
        if subject.isEmpty { subject = "Mail with no subject" }
        if subject.count > 140 { subject = String(subject.prefix(140)) + "…" }
        var line = subject
        let name = senderName.replacingOccurrences(of: "[", with: "(").replacingOccurrences(of: "]", with: ")")
        if !name.isEmpty { line += " — from \(name)" }
        if let link { line += " [Open the mail](\(link.absoluteString))" }
        return line
    }

    /// Mail's answer: one mail per line, its three fields split by the unit separator (U+001F).
    /// Lines that do not have all three fields are skipped.
    public static let fieldSeparator = "\u{1F}"
    public static let mailSeparator = "\u{1E}"

    public static func parse(_ answer: String) -> [MailMessage] {
        answer.components(separatedBy: mailSeparator).compactMap { record in
            let fields = record.components(separatedBy: fieldSeparator)
            guard fields.count == 3 else { return nil }
            return MailMessage(subject: fields[0], sender: fields[1], messageID: fields[2])
        }
    }

    /// At most this many mails are filed in one go; the rest are named in the message.
    public static let limit = 20

    /// What PARAGON says afterwards, in a few words.
    public static func message(filed: Int, leftOut: Int) -> String {
        var text = filed == 1 ? "1 mail sent to the Inbox" : "\(filed) mails sent to the Inbox"
        if leftOut > 0 { text += " (\(leftOut) left out: \(limit) at a time)" }
        return text
    }
}
