import SwiftUI
import ParagonCore

/// Build 393 (his pick 6): **Show on the Map** in a note's own menu and in the right-click menu
/// of its rows. Only a note that has a box on the Map offers it. The Map opens (the Mac: its own
/// window) scrolled so that note's box is in the middle, lit for about two seconds.
struct ShowOnMapButton: View {
    @EnvironmentObject private var model: AppModel
    let note: Note
    /// A menu whose other rows carry a mark gets one here too.
    var withMark = false

    var body: some View {
        if model.hasMapBox(note) {
            Button {
                model.showOnMap(note)
            } label: {
                if withMark {
                    MarkLabel("Show on the Map", SidebarSection.map.markName, size: 16)
                } else {
                    Text("Show on the Map")
                }
            }
            .accessibilityIdentifier("note.showOnMap")
        }
    }
}
