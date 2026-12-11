import XCTest
@testable import ParagonCore

/// Build 403: Send Mail to PARAGON — the Inbox line made from one mail.
final class MailCaptureTests: XCTestCase {
    func testTheLineHasSubjectSenderAndLinkBack() {
        let mail = MailMessage(subject: "Invoice [March]", sender: "\"Anna Svensson\" <anna@example.se>", messageID: "<abc.123@mail.example.se>")
        XCTAssertEqual(mail.inboxLine,
                       "Invoice (March) — from Anna Svensson [Open the mail](message://%3Cabc.123@mail.example.se%3E)")
    }

    func testParsingSkipsBrokenRecordsAndEmptyFieldsStillFile() {
        let f = MailMessage.fieldSeparator, m = MailMessage.mailSeparator
        let mails = MailMessage.parse("A\(f)bo@example.se\(f)id1\(m)broken\(m)\(f)\(f)\(m)")
        XCTAssertEqual(mails.count, 2)
        XCTAssertEqual(mails[0].inboxLine, "A — from bo@example.se [Open the mail](message://%3Cid1%3E)")
        XCTAssertEqual(mails[1].inboxLine, "Mail with no subject")
        XCTAssertEqual(MailMessage.message(filed: 20, leftOut: 3), "20 mails sent to the Inbox (3 left out: 20 at a time)")
    }
}
