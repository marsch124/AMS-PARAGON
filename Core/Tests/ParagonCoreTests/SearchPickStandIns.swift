import SwiftUI

// The app's list (AppFiles/SearchPick.swift) is compiled into these tests for its search rules.
// Its marks and text sizes live in the app, so these empty stand-ins take their place here.
struct MarkImage: View {
    init(_ name: String) {}
    init(_ name: String, size: CGFloat) {}
    var body: some View { EmptyView() }
}

struct MarkLabel: View {
    init(_ title: String, _ name: String) {}
    var body: some View { EmptyView() }
}

enum Txt {
    static let listTitle = Font.body
    static let listSecond = Font.body
}
