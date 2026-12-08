import SwiftUI
import ParagonCore

/// Build 393 (his pick 24): **Where did it go?** First form only — the lane that builds it
/// replaces this whole file.
struct PutAwayView: View {
    var body: some View {
        EmptyStateView(title: "Where did it go?", markName: SidebarSection.putAway.markName,
                       message: "", tint: SidebarSection.putAway.tint)
    }
}
