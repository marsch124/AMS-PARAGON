import XCTest
@testable import ParagonCore

/// Build 395: Weekly review is indigo (not teal), and the "+" New button stays off
/// "Where did it go?" and the Weekly review. Reads files of the repository as text/JSON.
final class Build395Tests: XCTestCase {
    private var repositoryRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    private func url(_ relativePath: String) throws -> URL {
        let u = repositoryRoot.appendingPathComponent(relativePath)
        guard FileManager.default.fileExists(atPath: u.path) else {
            throw XCTSkip("Not next to the package: \(u.path)")
        }
        return u
    }

    /// (red, green, blue) 0...255 of each colour entry: light first, dark second (nil if none).
    private func colours(_ contents: URL) throws -> (light: [Double]?, dark: [Double]?, all: [[Double]]) {
        let root = try JSONSerialization.jsonObject(with: Data(contentsOf: contents)) as? [String: Any]
        var light: [Double]?, dark: [Double]?, all: [[Double]] = []
        for entry in (root?["colors"] as? [[String: Any]]) ?? [] {
            guard let colour = entry["color"] as? [String: Any],
                  let comps = colour["components"] as? [String: Any] else { continue }
            func value(_ key: String) -> Double? {
                if let s = comps[key] as? String {
                    if s.lowercased().hasPrefix("0x") { return Double(Int(s.dropFirst(2), radix: 16) ?? 0) }
                    guard let d = Double(s) else { return nil }
                    return d <= 1 && s.contains(".") ? d * 255 : d
                }
                if let d = comps[key] as? Double { return d <= 1 ? d * 255 : d }
                return nil
            }
            guard let r = value("red"), let g = value("green"), let b = value("blue") else { continue }
            let rgb = [r, g, b]
            all.append(rgb)
            if entry["appearances"] == nil { light = rgb } else { dark = rgb }
        }
        return (light, dark, all)
    }

    private func hueAndSaturation(_ rgb: [Double]) -> (hue: Double, saturation: Double) {
        let r = rgb[0] / 255, g = rgb[1] / 255, b = rgb[2] / 255
        let mx = max(r, g, b), mn = min(r, g, b), d = mx - mn
        guard d > 0 else { return (0, 0) }
        var h: Double
        if mx == r { h = (g - b) / d; if h < 0 { h += 6 } }
        else if mx == g { h = (b - r) / d + 2 }
        else { h = (r - g) / d + 4 }
        let l = (mx + mn) / 2
        let s = d / (1 - abs(2 * l - 1))
        return (h * 60, s)
    }

    func testReviewTintIsIndigo() throws {
        let c = try colours(url("App/Paragon/Assets.xcassets/ReviewTint.colorset/Contents.json"))
        XCTAssertEqual(c.light, [0x44, 0x51, 0xB8].map(Double.init))
        XCTAssertEqual(c.dark, [0x9A, 0xA6, 0xF2].map(Double.init))
    }

    func testNoColourSetIsTeal() throws {
        let catalogue = try url("App/Paragon/Assets.xcassets")
        let sets = try FileManager.default.contentsOfDirectory(atPath: catalogue.path)
            .filter { $0.hasSuffix(".colorset") }
        XCTAssertFalse(sets.isEmpty)
        for set in sets {
            let file = catalogue.appendingPathComponent(set).appendingPathComponent("Contents.json")
            for rgb in try colours(file).all {
                let (h, s) = hueAndSaturation(rgb)
                XCTAssertFalse(h >= 170 && h <= 195 && s > 0.35,
                               "\(set) is teal-ish (hue \(Int(h)), saturation \(s))")
            }
        }
        // The check can tell: NowTint (#4B7F9E, hue ~203) is not teal, a real teal is.
        let now = hueAndSaturation([0x4B, 0x7F, 0x9E].map(Double.init))
        XCTAssertFalse(now.hue >= 170 && now.hue <= 195)
        let teal = hueAndSaturation([0x1F, 0xA3, 0xA3].map(Double.init))
        XCTAssertTrue(teal.hue >= 170 && teal.hue <= 195 && teal.saturation > 0.35)
    }

    func testNewButtonIsNotOnPutAwayOrReview() throws {
        let source = try String(contentsOf: url("App/Paragon/Views/ContentView.swift"), encoding: .utf8)
        let lines = source.components(separatedBy: "\n")
        guard let at = lines.firstIndex(where: { $0.contains("list.newNote") && $0.contains("capture.open") }) else {
            return XCTFail("The list.newNote toolbar item is gone")
        }
        let guardLine = lines[max(0, at - 25)...at].last { $0.contains("if ") && $0.contains("shown != .putAway") }
        XCTAssertNotNil(guardLine, "The + New toolbar item is no longer guarded by shown != .putAway")
        XCTAssertTrue(guardLine?.contains("shown != .putAway, shown != .review") ?? false)
    }
}
