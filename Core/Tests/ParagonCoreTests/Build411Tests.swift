import XCTest
@testable import ParagonCore

/// Build 411: a device's build line is renewed after an update, and `deviceIsNoted` says so.
final class Build411Tests: XCTestCase {
    func testADeviceLineIsRenewedAfterAnUpdateAndAnUnreadableOneIsNotCalledNoted() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("paragon-411-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let vault = try Vault(rootURL: root, config: VaultConfig())
        let then = Date(timeIntervalSince1970: 1_797_000_000)
        let old = VaultDevice(deviceID: "PAD", name: "iPad mini", build: 405, kind: "iPad", seenAt: then)
        XCTAssertTrue(vault.noteDevice(old))
        let new = VaultDevice(deviceID: "PAD", name: "iPad mini", build: 411, kind: "iPad", seenAt: then.addingTimeInterval(60))
        XCTAssertFalse(vault.deviceIsNoted(new), "the file still says 405")
        XCTAssertTrue(vault.noteDevice(new, waitingUpTo: 1))
        XCTAssertTrue(vault.deviceIsNoted(new))
        XCTAssertEqual(vault.devices().first { $0.deviceID == "PAD" }?.build, 411)
        // Words that are not a device line: not noted, and the next write puts a good line there.
        try Data("not json".utf8).write(to: vault.devicesURL.appendingPathComponent("PAD.json"))
        XCTAssertFalse(vault.deviceIsNoted(new))
        XCTAssertTrue(vault.noteDevice(new))
        XCTAssertTrue(vault.deviceIsNoted(new))
    }

    func testAnEventWithNoPlanSaysOnlyWhatIsSpent() {
        let none = EventBridge.Event(id: "e", name: "Race", type: "race", from: "2027-03-01", to: "2027-03-02", planned: 0, spent: 640_000)
        XCTAssertEqual(StewardLink.moneyLine(none), "Spent " + EventBridge.kronor(640_000))
        let some = EventBridge.Event(id: "e", name: "Race", type: "race", from: "2027-03-01", to: "2027-03-02", planned: 980_000, spent: 640_000)
        XCTAssertTrue(StewardLink.moneyLine(some).hasPrefix("Planned "))
    }

    /// Build 412: the devices folder's signature changes when a device's line comes or changes.
    func testTheDevicesSignatureChangesWhenADeviceLineComesOrChanges() throws {
        let vault = try makeTemporaryVault()
        defer { removeVault(vault) }
        let empty = vault.devicesSignature()
        let then = Date(timeIntervalSince1970: 1_797_000_000)
        vault.noteDevice(VaultDevice(deviceID: "PHONE", name: "iPhone", build: 411, kind: "iPhone", seenAt: then))
        let one = vault.devicesSignature()
        XCTAssertNotEqual(one, empty)
        XCTAssertEqual(vault.devicesSignature(), one, "nothing changed, same words")
        vault.noteDevice(VaultDevice(deviceID: "PHONE", name: "iPhone", build: 1412, kind: "iPhone", seenAt: then))
        XCTAssertNotEqual(vault.devicesSignature(), one)
    }
}
