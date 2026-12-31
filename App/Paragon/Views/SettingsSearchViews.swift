import SwiftUI
import ParagonCore

/// Build 393 (pick 20): Search settings, and under it a tile for each main part of Settings.
/// A press on a tile scrolls the list to that part.
struct SettingsSearchSection: View {
    @Binding var query: String
    let jump: (String) -> Void

    /// One tile: the mark, one or two words, the colour, and where it scrolls to.
    private struct Tile: Identifiable {
        let name: String
        let words: String
        let mark: String
        let tint: Color
        let target: String
        var id: String { name }
    }

    private var tiles: [Tile] {
        var list: [Tile] = [
            Tile(name: "safety", words: "Safety", mark: "lock", tint: Color("ProjectTint"), target: "settings.block.safety"),
            Tile(name: "folder", words: "Notes folder", mark: "folder", tint: Color("ResourceTint"), target: "settings.block.folder"),
            Tile(name: "tasks", words: "Tasks", mark: "checklist", tint: Color("GoalTint"), target: "settings.block.tasks"),
            Tile(name: "sync", words: "Reminders sync", mark: "arrow.triangle.2.circlepath", tint: Color("AreaTint"), target: "settings.sync"),
            Tile(name: "backups", words: "Backups", mark: "archivebox", tint: Color("ArchiveTint"), target: "settings.block.backups"),
            Tile(name: "calendar", words: "Calendar", mark: "calendar", tint: Color("CalendarTint"), target: "settings.block.calendar"),
            Tile(name: "reminders", words: "Reminders each day", mark: "clock", tint: Color("MorningTint"), target: "settings.block.morning"),
            Tile(name: "capture", words: "Quick capture", mark: "tray.and.arrow.down", tint: Color("InboxTint"), target: "settings.block.capture"),
            Tile(name: "voice", words: "Voice", mark: "mic", tint: Color("AspirationTint"), target: "settings.block.voice"),
            Tile(name: "siri", words: "Siri and search", mark: "magnifyingglass", tint: Color("NowTint"), target: "settings.block.siri"),
            Tile(name: "places", words: "Home and Work", mark: "mappin", tint: Color("PlanTint"), target: "settings.block.places"),
        ]
        #if os(iOS)
        list.append(Tile(name: "health", words: "Health", mark: "chart.line", tint: Color("AreaTint"), target: "settings.block.health"))
        #endif
        list += [
            Tile(name: "review", words: "Review rhythm", mark: "checklist.checked", tint: Color("CalendarTint"), target: "settings.block.rhythm"),
            Tile(name: "help", words: "Help", mark: "questionmark.circle", tint: Theme.fallbackTint, target: "settings.block.help"),
            Tile(name: "about", words: "About", mark: "info.circle", tint: Color("GoalTint"), target: "settings.block.about"),
        ]
        return list
    }

    private var typing: Bool { !SettingsFinder.queryWords(query).isEmpty }

    var body: some View {
        Section {
            HStack(spacing: 6) {
                // Build 401, his 400 try-out 1.4: 26 points (were 22), and the row no taller.
                MarkImage("magnifyingglass", size: 26).foregroundStyle(.soft)
                TextField("Search settings", text: $query, prompt: Text("Search settings"))
                    .labelsHidden()
                    .textFieldStyle(.seen)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("settings.search")
                if !query.isEmpty {
                    Button { query = "" } label: {
                        // Build 401: the 36-point frame made the field taller; the x is now
                        // 26 points in a frame no taller than itself.
                        MarkImage("xmark.circle", size: 26)
                            .frame(width: 32, height: 26)
                            .contentShape(Rectangle())
                    }
                        .buttonStyle(.plain)
                        .foregroundStyle(.soft)
                        .accessibilityLabel("Clear the search")
                        .accessibilityIdentifier("settings.search.clear")
                }
            }
            if typing {
                if SettingsFinder.found(query).isEmpty {
                    Text("No setting with these words.")
                        .font(Txt.label)
                        .foregroundStyle(.soft)
                        .accessibilityIdentifier("settings.search.none")
                }
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 6)], spacing: 6) {
                    ForEach(tiles) { tile in
                        Button { jump(tile.target) } label: {
                            VStack(spacing: 3) {
                                MarkImage(tile.mark, size: 18)
                                Text(tile.words)
                                    .font(Txt.label)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.85)
                                    // Walk 393: two-line names no longer push the mark up; every tile has the same height.
                                    .frame(height: 34, alignment: .top)
                            }
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity, minHeight: 68, maxHeight: 68)
                            .padding(.horizontal, 3)
                            .background(tile.tint.deep, in: RoundedRectangle(cornerRadius: 8))
                            .contentShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(tile.words)
                        .accessibilityIdentifier("settings.tile.\(tile.name)")
                    }
                }
                .listRowInsets(EdgeInsets(top: 6, leading: 8, bottom: 6, trailing: 8))
                .listRowBackground(Color.clear)
            }
        }
    }
}
