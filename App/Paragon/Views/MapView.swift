import SwiftUI
import ParagonCore

/// The link map: goals at the top, the areas and projects that serve them below, their open
/// tasks and resources under those, then unlinked notes and the archive. Clicking a box
/// lights up everything it serves and everything that serves it, and opens its note.
struct MapView: View {
    @EnvironmentObject private var model: AppModel
    /// Build 285: true in the Mac's own Map window. A click then opens the note in the main
    /// window, in the section it belongs to, while the Map stays in front.
    var ownWindow = false
    @State private var map = LinkMap(roots: [])
    @State private var selectedID: String?
    @State private var zoom: CGFloat = 1
    /// While on, dragging a box moves it instead of linking it.
    @State private var arranging = false
    @State private var confirmResetAll = false
    /// Build 393 (pick 6): **Show on the Map** scrolls here and lights a box for a moment.
    @State private var focusMarker: FocusMarker?
    @State private var glowID: String?
    @State private var focusHandled = 0
    /// Boxes marked while arranging, so several can be moved with one drag.
    @State private var marked: Set<String> = []
    #if !os(macOS)
    @State private var shared: SharedFile?
    #endif

    private static let zoomSteps: [CGFloat] = [0.3, 0.4, 0.5, 0.6, 0.75, 0.9, 1, 1.15, 1.3, 1.5]
    /// Build 324, his pick: on the iPhone the Map opens showing all of it (a box was cut at
    /// the right edge). Once per visit; after that the zoom buttons decide.
    @State private var fitted = false
    @Environment(\.phoneLook) private var phoneLook

    var body: some View {
        VStack(spacing: 0) {
            if arranging {
                arrangingBanner
                Divider()
            }
            if map.isEmpty {
                EmptyStateView(title: "Nothing to map yet", markName: SidebarSection.map.markName,
                               message: "Add a goal, then give your projects and areas a goal: line. They show up here, top down.",
                               tint: SidebarSection.map.tint,
                               actionTitle: "New goal\u{2026}",
                               action: {
                                   model.newNotePreset = NewNotePreset(thing: .goal, servesGoal: "")
                                   model.activeSheet = .newNote
                               },
                               actionIdentifier: "map.empty.new")
            } else {
                let layout = MapLayout(map: map, zoom: zoom, pinned: model.pinnedMapPositions)
                let lit = selectedID.map { map.neighbourhood(of: $0) }
                // Round 9 (build 316): a map smaller than its page starts at the top. A
                // scroll view that goes both ways centres small content, which left an empty
                // band of about 90 points above the Map on the Mac.
                GeometryReader { page in
                ScrollViewReader { reader in
                ScrollView([.horizontal, .vertical]) {
                    MapCanvas(layout: layout, lit: lit, selectedID: selectedID,
                              select: { node in select(node) },
                              glowID: glowID,
                              onDrop: { transfer, node in link(transfer, onto: node) },
                              arranging: arranging,
                              marked: $marked,
                              onMove: { moved in
                                  for (node, point) in moved { park(node, at: point) }
                              },
                              onUnpin: { nodes in
                                  for node in nodes { park(node, at: nil) }
                              })
                    .frame(width: layout.size.width, height: layout.size.height)
                    // Build 393 (pick 6): a 1-point mark at the middle of the box to show, which
                    // the scroll view can be told to bring to the middle of the page.
                    .overlay(alignment: .topLeading) {
                        if let focusMarker {
                            HStack(spacing: 0) {
                                Color.clear.frame(width: focusMarker.point.x)
                                VStack(spacing: 0) {
                                    Color.clear.frame(height: focusMarker.point.y)
                                    Color.clear.frame(width: 1, height: 1).id("map.focus")
                                }
                            }
                            .allowsHitTesting(false)
                        }
                    }
                    .padding(28)
                    // Build 328: the page's height is a minimum on the Mac only. On the iPhone it
                    // sent the main thread into a loop of its own (the Map froze, build 316).
                    #if os(macOS)
                    .frame(minWidth: page.size.width, minHeight: page.size.height, alignment: .top)
                    #else
                    .frame(minWidth: page.size.width, minHeight: 0, alignment: .top)
                    #endif
                }
                // Build 394: on iOS 18 / macOS 15 and later the page is moved by its offset, so
                // the box asked for lands in the middle at any zoom (the id-based scroll below
                // landed beside it after the Map had grown to 100 %).
                .mapCentring(on: focusMarker.map { CGPoint(x: $0.point.x + 28, y: $0.point.y + 28) },
                             count: focusMarker?.count ?? 0, page: page.size)
                .onChange(of: focusMarker) { _, marker in
                    guard marker != nil else { return }
                    // Once the mark has been drawn where it belongs. Build 394: a little later
                    // (0.35 s, was the next turn) — the Map may have just grown to 100 %, and a
                    // scroll asked before the bigger page is laid out lands beside the box.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { reader.scrollTo("map.focus", anchor: .center) }
                }
                .onAppear {
                    var shown = zoom
                    if phoneLook, !fitted, page.size.width > 0 {
                        fitted = true
                        let whole = MapLayout(map: map, zoom: 1, pinned: model.pinnedMapPositions).size.width
                        let room = page.size.width - 56
                        shown = Self.zoomSteps.last { $0 <= 1 && whole * $0 <= room } ?? Self.zoomSteps[0]
                        zoom = shown
                    }
                    showAsked(page: page.size, zoom: shown)
                }
                .onChange(of: model.mapFocus) { _, _ in showAsked(page: page.size, zoom: zoom) }
                }
                }
                Divider()
                MapFooter(map: map, selectedID: selectedID)
            }
        }
        .toolbar {
            ToolbarItemGroup {
                // Not `.navigation`: that slot sits *before* the window's title, and three
                // buttons there pushed the word "Map" out past them while every other screen
                // has its name hard left (build 155, his report). Only the New note button
                // belongs in front of the title.
                Button { step(-1) } label: { MarkLabel("Zoom out", "minus.magnifyingglass", size: Marks.bar) }
                    .disabled(zoom <= Self.zoomSteps.first!)
                Button { step(1) } label: { MarkLabel("Zoom in", "plus.magnifyingglass", size: Marks.bar) }
                    .disabled(zoom >= Self.zoomSteps.last!)
                // Build 159: the app's own two-state control rather than a
                // `Toggle(.button)`, which draws a plain macOS button that looks the same
                // whichever way it is set.
                StateToggle(markName: "hand.draw", title: "Arrange",
                            isOn: arranging, tint: Color("GoalTint"), markSize: Marks.bar) {
                    arranging.toggle()
                    if !arranging { marked = [] }
                }
                // Round 9 (build 316): the dividing line is the Mac's only. On the iPhone and
                // the iPad a divider in the bar drew as an empty slot.
                #if os(macOS)
                Divider()
                #endif
                Menu {
                    Button("PDF\u{2026}") { export(MapExport.pdfData(for: map), extension: "pdf") }
                    Button("PNG\u{2026}") { export(MapExport.pngData(for: map), extension: "png") }
                    Divider()
                    Button("Copy image") { MapExport.copyImage(for: map) }
                    Button("Copy as outline") { MapExport.copyToPasteboard(map.outline()) }
                } label: {
                    MarkLabel("Export", "square.and.arrow.up", size: Marks.bar)
                }
                .disabled(map.isEmpty)
                .help("Save the map as a PDF or a picture, or copy it")
            }
        }
        #if !os(macOS)
        .sheet(item: $shared) { file in
            ShareSheet(url: file.url)
        }
        #endif
        .questionCard(isPresented: $confirmResetAll, title: "Place every box automatically again?",
                      message: "The `map:` line is taken out of every note. Nothing else changes.",
                      mainTitle: "Reset all", destructive: true,
                      cardID: "map.resetCard", mainID: "map.resetConfirm", secondID: "map.resetCancel") {
            model.clearMapPositions()
        }
        .onAppear { rebuild() }
        .onChange(of: model.notes) { _, _ in rebuild() }
        .onChange(of: model.selectedNotePath) { _, path in
            // Follow a note chosen elsewhere; a task chip keeps its own selection.
            guard let path, map.node(path) != nil, selectedID.flatMap(map.node)?.notePath != path else { return }
            selectedID = path
        }
    }

    /// **Show on the Map** (build 393, pick 6): the note asked for is brought to the middle of
    /// the page and its box is lit by a soft fill in its colour for about two seconds — a fill,
    /// never a ring (a ring means sync in this app). A request is answered once, and only while
    /// it is fresh, so opening the Map later on its own shows nothing lit.
    private struct FocusMarker: Equatable {
        let point: CGPoint
        let count: Int
    }

    private func showAsked(page: CGSize, zoom shown: CGFloat) {
        guard let focus = model.mapFocus, focus.count != focusHandled,
              Date().timeIntervalSince(focus.at) < 8 else { return }
        focusHandled = focus.count
        // Build 394 (his 393 try-out): on the iPhone the Map starts fitted to the page, so the
        // box asked for was too small to see. It is shown at full size (100 %) at least.
        let readable = max(shown, 1)
        if readable != zoom { zoom = readable }
        let layout = MapLayout(map: map, zoom: readable, pinned: model.pinnedMapPositions)
        guard let item = layout.items.first(where: { $0.id == focus.path }) else { return }
        focusMarker = FocusMarker(point: CGPoint(x: item.frame.midX, y: item.frame.midY), count: focus.count)
        // Build 394: the box is also CHOSEN, as if tapped (its neighbours lit, the rest pale,
        // its name in the footer), so it stays plain which one it is after a zoom or a scroll.
        // The note itself is not opened again: it is the one he came from.
        if map.node(focus.path) != nil { selectedID = focus.path }
        glowID = focus.path
        let path = focus.path
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            guard glowID == path else { return }
            withAnimation(Motion.fade) { glowID = nil }
        }
    }

    private func rebuild() {
        map = model.index.linkMap()
        if let selectedID, map.node(selectedID) == nil { self.selectedID = nil }
    }

    /// Dropping one box on another is how the map is wired up. Only the pairs that mean
    /// something are taken; anything else is refused and the drag springs back.
    private func link(_ transfer: TaskTransfer, onto node: MapNode) -> Bool {
        guard let target = node.note else { return false }
        guard transfer.isNote == true else {
            guard let ref = model.task(for: transfer),
                  [.project, .area, .inbox].contains(target.kind),
                  ref.notePath != target.relativePath else { return false }
            model.moveTask(ref, to: target.relativePath)
            return true
        }
        guard let dragged = model.note(at: transfer.notePath),
              dragged.relativePath != target.relativePath else { return false }
        switch (dragged.kind, target.kind) {
        case (.project, .goal), (.area, .goal), (.goal, .goal):
            model.setGoal(dragged, to: target)
        case (.project, .area):
            model.setArea(dragged, to: target)
        case (.area, .area):
            model.setParent(dragged, to: target)
        default:
            return false
        }
        return true
    }

    /// Impossible to be in this mode without noticing: a strip across the top says so, says
    /// what a drag will do, and offers the way out.
    private var arrangingBanner: some View {
        HStack(spacing: 8) {
            MarkImage("hand.draw")
            Text(arrangingHint)
            Spacer(minLength: 8)
            Button("Reset all") { confirmResetAll = true }
                .disabled(model.pinnedMapPositions.isEmpty)
                .help("Let the app place every box again")
            Button("Done") { arranging = false }
                .keyboardShortcut(.escape, modifiers: [])
        }
        .font(Txt.value)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.accentColor.opacity(0.12))
    }

    private var arrangingHint: String {
        if marked.isEmpty {
            return "Arranging — drag a box to move it, or tap boxes to mark several."
        }
        return marked.count == 1 ? "Arranging — 1 marked. Drag it, or mark more."
                                 : "Arranging — \(marked.count) marked. Drag any one to move them all."
    }

    /// Remembers where a box was let go, or hands it back to the automatic layout with nil.
    private func park(_ node: MapNode, at point: CGPoint?) {
        guard let note = node.note else { return }
        model.setMapPosition(note, to: point)
    }

    /// The Mac asks where to put the file; the phone hands it to the share sheet.
    private func export(_ data: Data?, extension ext: String) {
        guard let data else {
            model.errorMessage = "The Map could not be saved as a picture. Try again, or choose another place to save it."
            return
        }
        #if os(macOS)
        MapExport.save(data, extension: ext)
        #else
        guard let url = MapExport.temporaryFile(data, extension: ext) else {
            model.errorMessage = "The Map could not be saved as a picture. Try again, or choose another place to save it."
            return
        }
        shared = SharedFile(url: url)
        #endif
    }

    private func step(_ direction: Int) {
        let steps = Self.zoomSteps
        let current = steps.firstIndex(of: zoom) ?? steps.firstIndex(of: 1)!
        let next = min(max(current + direction, 0), steps.count - 1)
        zoom = steps[next]
    }

    private func select(_ node: MapNode) {
        selectedID = node.id
        model.log("map: selected \(node.id)")
        guard let path = node.notePath else { return }
        if ownWindow {
            if let note = model.note(at: path) {
                model.show(section: model.sidebarSection(for: note), notePath: path)
            }
        } else if model.selectedNotePath != path {
            model.selectedNotePath = path
        }
    }
}

// MARK: - Layout

/// Positions for every node and every line, computed once per map and zoom level. Parents
/// are centred over their subtrees; tasks and resources stack under their note.
struct MapLayout {
    struct Item: Identifiable {
        let node: MapNode
        let frame: CGRect
        var id: String { node.id }
    }

    struct Edge: Identifiable {
        let from: String
        let to: String
        let start: CGPoint
        let end: CGPoint
        /// A second link (dashed) rather than the tree line.
        let dashed: Bool
        var id: String { from + " > " + to }
    }

    let zoom: CGFloat
    let items: [Item]
    let edges: [Edge]
    let size: CGSize

    init(map: LinkMap, zoom: CGFloat, pinned: [String: CGPoint] = [:]) {
        self.zoom = zoom
        let card = CGSize(width: 180 * zoom, height: 50 * zoom)
        let chip = CGSize(width: 180 * zoom, height: 26 * zoom)
        let gapX = 20 * zoom, rootGap = 48 * zoom, rowGap = 46 * zoom, chipGap = 4 * zoom

        var widths: [String: CGFloat] = [:]
        func measure(_ node: MapNode) -> CGFloat {
            let chips = node.children.filter(\.isChip)
            var columns = node.children.filter { !$0.isChip }.map(measure)
            if !chips.isEmpty { columns.insert(card.width, at: 0) }
            let total = columns.reduce(0, +) + gapX * CGFloat(max(columns.count - 1, 0))
            let width = max(card.width, total)
            widths[node.id] = width
            return width
        }
        map.roots.forEach { _ = measure($0) }

        struct Pending {
            let node: MapNode
            let row: Int
            let x: CGFloat
            let offsetY: CGFloat
        }
        var pending: [Pending] = []
        var rowHeights: [Int: CGFloat] = [:]
        func place(_ node: MapNode, x: CGFloat, row: Int) {
            let width = widths[node.id] ?? card.width
            pending.append(Pending(node: node, row: row, x: x + (width - card.width) / 2, offsetY: 0))
            rowHeights[row] = max(rowHeights[row] ?? 0, card.height)
            let chips = node.children.filter(\.isChip)
            let branches = node.children.filter { !$0.isChip }
            var columns = branches.map { widths[$0.id] ?? card.width }
            if !chips.isEmpty { columns.insert(card.width, at: 0) }
            let total = columns.reduce(0, +) + gapX * CGFloat(max(columns.count - 1, 0))
            var cursor = x + (width - total) / 2
            if !chips.isEmpty {
                var y: CGFloat = 0
                for chipNode in chips {
                    pending.append(Pending(node: chipNode, row: row + 1, x: cursor, offsetY: y))
                    y += chip.height + chipGap
                }
                rowHeights[row + 1] = max(rowHeights[row + 1] ?? 0, y - chipGap)
                cursor += card.width + gapX
            }
            for branch in branches {
                place(branch, x: cursor, row: row + 1)
                cursor += (widths[branch.id] ?? card.width) + gapX
            }
        }
        var x: CGFloat = 0
        for root in map.roots {
            place(root, x: x, row: 0)
            x += (widths[root.id] ?? card.width) + rootGap
        }

        var rowY: [Int: CGFloat] = [:]
        var y: CGFloat = 0
        for row in 0...(rowHeights.keys.max() ?? 0) {
            rowY[row] = y
            y += (rowHeights[row] ?? card.height) + rowGap
        }
        // A box that has been parked keeps its own place; everything else stays where the
        // layout put it. Positions are stored unzoomed, so they hold at every zoom level.
        var all: [(item: Item, byHand: Bool)] = pending.map { p in
            let automatic = CGRect(x: p.x, y: (rowY[p.row] ?? 0) + p.offsetY,
                                   width: card.width, height: p.node.isChip ? chip.height : card.height)
            guard let path = p.node.note?.relativePath, let point = pinned[path] else {
                return (Item(node: p.node, frame: automatic), false)
            }
            return (Item(node: p.node,
                         frame: CGRect(x: point.x * zoom, y: point.y * zoom,
                                       width: automatic.width, height: automatic.height)), true)
        }
        // Build 401: a box the owner placed by hand may land on an automatic one. His box
        // never moves; the automatic one steps down to the next free spot, so no two boxes
        // overlap (an automatic one yields to every hand-placed box and to earlier ones).
        let step = (card.height + 6 * zoom)
        for index in all.indices where !all[index].byHand {
            var frame = all[index].item.frame
            var tries = 0
            while tries < 200, all.indices.contains(where: { other in
                other != index && (all[other].byHand || other < index)
                    && all[other].item.frame.insetBy(dx: 1, dy: 1).intersects(frame)
            }) {
                frame.origin.y += (frame.height < card.height ? chip.height + chipGap : step)
                tries += 1
            }
            all[index].item = Item(node: all[index].item.node, frame: frame)
        }
        let placed = all.map(\.item)
        items = placed
        size = CGSize(width: max(placed.map(\.frame.maxX).max() ?? 0, card.width),
                      height: max(placed.map(\.frame.maxY).max() ?? 0, card.height))

        let frames = Dictionary(placed.map { ($0.id, $0.frame) }, uniquingKeysWith: { a, _ in a })
        var lines: [Edge] = []
        for item in placed {
            // Round 9 (build 316): the actions stacked under a box share one line, to the
            // first of them. Each used to have its own, and the lines of the lower ones ran
            // through the rows above.
            let firstChip = item.node.children.first(where: \.isChip)?.id
            for child in item.node.children {
                if child.isChip, child.id != firstChip { continue }
                guard let target = frames[child.id] else { continue }
                lines.append(Edge(from: child.id, to: item.id,
                                  start: CGPoint(x: target.midX, y: target.minY),
                                  end: CGPoint(x: item.frame.midX, y: item.frame.maxY), dashed: false))
            }
        }
        for link in map.links {
            guard let source = frames[link.from], let target = frames[link.to] else { continue }
            lines.append(Edge(from: link.from, to: link.to,
                              start: CGPoint(x: source.midX, y: source.minY),
                              end: CGPoint(x: target.midX, y: target.maxY), dashed: true))
        }
        edges = lines
    }
}

// MARK: - Drawing

struct MapCanvas: View {
    let layout: MapLayout
    /// Nodes to draw at full strength; nil lights everything.
    let lit: Set<String>?
    let selectedID: String?
    let select: (MapNode) -> Void
    /// Build 393: the box lit for a moment by **Show on the Map**.
    var glowID: String? = nil
    /// Dropping one box on another links them. Nil while the map is only being drawn.
    var onDrop: ((TaskTransfer, MapNode) -> Bool)? = nil
    /// While arranging, a drag moves the box instead of linking it.
    var arranging = false
    /// The boxes marked while arranging, by node id. They move together.
    var marked: Binding<Set<String>> = .constant([])
    /// Where the boxes were let go, in unzoomed points from the top left.
    var onMove: (([(MapNode, CGPoint)]) -> Void)? = nil
    var onUnpin: (([MapNode]) -> Void)? = nil
    @State private var targetedID: String?
    /// The boxes being dragged right now, and how far they have come.
    @State private var movingIDs: Set<String> = []
    @State private var liveShift: CGSize = .zero
    /// The rectangle being dragged across the background to mark everything inside it.
    @State private var band: CGRect?

    /// Sweeping the empty background marks what the rectangle touches; a click on it with no
    /// movement clears the marks. One gesture does both, so neither can swallow the other.
    private var bandGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard MapNodeBox.isDrag(value.translation) else { return }
                band = CGRect(x: min(value.startLocation.x, value.location.x),
                              y: min(value.startLocation.y, value.location.y),
                              width: abs(value.location.x - value.startLocation.x),
                              height: abs(value.location.y - value.startLocation.y))
            }
            .onEnded { value in
                guard MapNodeBox.isDrag(value.translation) else {
                    band = nil
                    marked.wrappedValue = []
                    return
                }
                if let band {
                    // Added to what is already marked, not instead of it, so tapping boxes
                    // and sweeping a rectangle can be used together.
                    marked.wrappedValue.formUnion(layout.items
                        .filter { $0.node.note != nil && $0.frame.intersects(band) }
                        .map(\.id))
                }
                band = nil
            }
    }

    /// A drag moves everything marked when it starts on a marked box, otherwise that box alone.
    private func group(around node: MapNode) -> Set<String> {
        guard marked.wrappedValue.contains(node.id) else { return [node.id] }
        return marked.wrappedValue
    }

    private func dragChanged(_ node: MapNode, _ translation: CGSize) {
        if movingIDs.isEmpty { movingIDs = group(around: node) }
        liveShift = translation
    }

    private func dragEnded(_ node: MapNode, _ translation: CGSize) {
        let moving = movingIDs.isEmpty ? group(around: node) : movingIDs
        let moved = layout.items.filter { moving.contains($0.id) && $0.node.note != nil }.map { item in
            (item.node, CGPoint(x: (item.frame.minX + translation.width) / layout.zoom,
                                y: (item.frame.minY + translation.height) / layout.zoom))
        }
        movingIDs = []
        liveShift = .zero
        guard !moved.isEmpty else { return }
        onMove?(moved)
    }

    /// Tapping a box while arranging marks it, or unmarks it if it was already marked.
    private func toggleMark(_ node: MapNode) {
        if marked.wrappedValue.contains(node.id) {
            marked.wrappedValue.remove(node.id)
        } else {
            marked.wrappedValue.insert(node.id)
        }
    }

    private func unpinGroup(_ node: MapNode) {
        let ids = group(around: node)
        onUnpin?(layout.items.filter { ids.contains($0.id) }.map(\.node))
    }

    var body: some View {
        let tints = Dictionary(layout.items.map { ($0.id, $0.node.tint) }, uniquingKeysWith: { a, _ in a })
        ZStack(alignment: .topLeading) {
            Canvas { context, _ in
                for edge in layout.edges {
                    var path = Path()
                    path.move(to: edge.start)
                    let midY = (edge.start.y + edge.end.y) / 2
                    path.addCurve(to: edge.end,
                                  control1: CGPoint(x: edge.start.x, y: midY),
                                  control2: CGPoint(x: edge.end.x, y: midY))
                    let bright = lit.map { $0.contains(edge.from) && $0.contains(edge.to) } ?? true
                    let color = (tints[edge.from] ?? .secondary).opacity(bright ? 0.85 : 0.18)
                    context.stroke(path, with: .color(color),
                                   style: StrokeStyle(lineWidth: (edge.dashed ? 1.2 : 1.8) * layout.zoom,
                                                      dash: edge.dashed ? [5 * layout.zoom, 4 * layout.zoom] : []))
                }
            }
            .contentShape(Rectangle())
            // The rectangle is a Mac thing: on the phone a drag across the background scrolls
            // the map, so there a plain tap is all the background does.
            #if os(macOS)
            .gesture(bandGesture, including: arranging ? .all : .subviews)
            #else
            .onTapGesture { if arranging { marked.wrappedValue = [] } }
            #endif
            ForEach(layout.items) { item in
                MapNodeBox(item: item, zoom: layout.zoom,
                           dimmed: lit.map { !$0.contains(item.id) } ?? false,
                           selected: arranging ? marked.wrappedValue.contains(item.id) : item.id == selectedID,
                           targeted: targetedID == item.id,
                           glowing: glowID == item.id,
                           arranging: arranging,
                           shift: movingIDs.contains(item.id) ? liveShift : .zero,
                           markedCount: marked.wrappedValue.count,
                           select: {
                               if arranging { toggleMark(item.node) } else { select(item.node) }
                           },
                           drop: { transfer in onDrop?(transfer, item.node) ?? false },
                           targeting: { over in
                               if over {
                                   targetedID = item.id
                               } else if targetedID == item.id {
                                   targetedID = nil
                               }
                           },
                           dragging: { translation in dragChanged(item.node, translation) },
                           dropped: { translation in dragEnded(item.node, translation) },
                           unpin: { unpinGroup(item.node) })
            }
            if let band {
                // Round 352: the Map's own gold, not the Mac's accent colour (his is orange,
                // which on this screen already means "look at this").
                Rectangle()
                    .fill(SidebarSection.map.tint.opacity(0.12))
                    .overlay(Rectangle().strokeBorder(SidebarSection.map.tint, lineWidth: 1))
                    .frame(width: band.width, height: band.height)
                    .offset(x: band.minX, y: band.minY)
                    .allowsHitTesting(false)
            }
        }
    }
}

/// One box: it either links things by being dragged onto another, or — while arranging —
/// moves, along with everything else that is marked. Its own view so the list stays readable.
struct MapNodeBox: View {
    let item: MapLayout.Item
    let zoom: CGFloat
    let dimmed: Bool
    let selected: Bool
    let targeted: Bool
    var glowing = false
    let arranging: Bool
    /// How far the box has been dragged so far. Held by the canvas, because a whole group
    /// of boxes moves with one drag and they all need the same number.
    let shift: CGSize
    let markedCount: Int
    let select: () -> Void
    let drop: (TaskTransfer) -> Bool
    let targeting: (Bool) -> Void
    let dragging: (CGSize) -> Void
    let dropped: (CGSize) -> Void
    let unpin: () -> Void

    private var canMove: Bool { item.node.note != nil }

    private var unpinTitle: String {
        selected && markedCount > 1 ? "Place these \(markedCount) automatically" : "Place this one automatically"
    }

    /// Placed with `.offset` inside a top-leading stack, never `.position`: a positioned view
    /// takes its parent's whole size, so every box's touch area covered the entire map and
    /// the topmost one swallowed every click (build 85).
    private func placed(_ extra: CGSize) -> some View {
        MapNodeView(node: item.node, zoom: zoom, dimmed: dimmed, selected: selected, targeted: targeted,
                    glowing: glowing)
            .frame(width: item.frame.width, height: item.frame.height)
            .offset(x: item.frame.minX + extra.width, y: item.frame.minY + extra.height)
    }

    /// A tap and a drag through one gesture rather than two: two gestures on the same box
    /// argue about which of them a click belongs to, and the tap loses.
    private var moveGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard Self.isDrag(value.translation) else { return }
                dragging(value.translation)
            }
            .onEnded { value in
                if Self.isDrag(value.translation) { dropped(value.translation) } else { select() }
            }
    }

    static func isDrag(_ translation: CGSize) -> Bool {
        abs(translation.width) > 3 || abs(translation.height) > 3
    }

    /// "map.<note path>" for a note's box, the node's own id for anything else — what the
    /// screen tests tap (build 194). Accessibility only; nothing here takes the box's click,
    /// which is the one thing a box may never be given (build 85).
    private var identifier: String { "map." + (item.node.notePath ?? item.node.id) }

    var body: some View {
        if arranging, canMove {
            placed(shift)
                .gesture(moveGesture)
                .contextMenu {
                    Button(unpinTitle, action: unpin)
                }
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier(identifier)
        } else {
            placed(.zero)
                .onTapGesture(perform: select)
                .draggable(MapCanvas.transfer(for: item.node))
                .dropDestination(for: TaskTransfer.self) { transfers, _ in
                    guard let first = transfers.first else { return false }
                    return drop(first)
                } isTargeted: { targeting($0) }
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier(identifier)
        }
    }
}

extension MapCanvas {
    /// What a box carries when it is dragged: its note, or the task on a chip.
    static func transfer(for node: MapNode) -> TaskTransfer {
        switch node.content {
        case .note(let note): return TaskTransfer(note: note)
        case .task(let ref, _): return TaskTransfer(ref)
        case .more, .group: return .nothing
        }
    }
}

extension MapNode {
    var tint: Color {
        switch content {
        case .note(let note): return note.tint
        case .task(_, let noteKind): return noteKind.tint
        case .more(_, let path): return path.hasPrefix("Areas/") ? ParaKind.area.tint : ParaKind.project.tint
        case .group(let group): return group == .archive ? ParaKind.archive.tint : Color.secondary
        }
    }

    var paraKind: ParaKind? {
        switch content {
        case .note(let note): return note.kind
        case .group(let group): return group == .archive ? .archive : nil
        case .task, .more: return nil
        }
    }

    /// The star for an aspiration, the target for a goal with a date, and nil for everything
    /// else — where the kind's own symbol is right (build 170).
    var chainSymbol: String? {
        guard case .note(let note) = content, note.kind == .goal else { return nil }
        return ChainSymbol.forGoal(note)
    }
}

struct MapNodeView: View {
    let node: MapNode
    let zoom: CGFloat
    let dimmed: Bool
    let selected: Bool
    /// Something is being dragged over this box and it would take it.
    var targeted = false
    /// Build 393: **Show on the Map** lights this box with a soft fill (never a ring).
    var glowing = false

    var body: some View {
        Group {
            switch node.content {
            case .note(let note) where note.kind == .resource && !note.isArchived:
                chip(icon: SidebarSection.kind(.resource).markName, title: note.title, detail: nil, tint: ParaKind.resource.tint)
            case .note(let note):
                card(note)
            case .task(let ref, _):
                chip(icon: ref.task.priority >= 2 ? "exclamationmark.circle" : "circle", title: ref.task.shownTitle,
                     detail: ref.task.dueDate?.description, tint: node.tint)
            case .more:
                chip(icon: "ellipsis", title: node.title, detail: nil, tint: node.tint)
            case .group(let group):
                groupCard(group)
            }
        }
        .opacity(dimmed ? 0.28 : 1)
        .contentShape(Rectangle())
        .overlay {
            RoundedRectangle(cornerRadius: 10 * zoom)
                // Round 352: the box's own colour, not the Mac's accent colour.
                .strokeBorder(node.tint, lineWidth: targeted ? 2.5 : 0)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 8 * zoom)
                .fill(node.tint.opacity(glowing ? 0.32 : 0))
                .allowsHitTesting(false)
        }
        .help(node.title)
        .animation(Motion.fade, value: glowing)
        .animation(Motion.press, value: dimmed)
        .animation(Motion.press, value: targeted)
    }

    /// The badge's colour for a goal note, nil for everything else so the kind decides. A
    /// function rather than a ternary in the call: the pair symbol/colour is written together
    /// everywhere, and there is no compiler here to settle an inferred `Color?`.
    private func chainTint(for note: Note) -> Color? {
        guard note.kind == .goal else { return nil }
        return ChainTint.forGoal(note)
    }

    private func card(_ note: Note) -> some View {
        HStack(spacing: 8 * zoom) {
            // **Build 170: the Map speaks the chain's own vocabulary.** A goal note carries
            // the star when it is an aspiration and the target when it has a date — the same
            // pair the Goals screen and the sidebar use since build 168, and since build 189
            // the deeper gold that goes with the star. An archived goal's kind is `.archive`,
            // so `chainTint` leaves it nil and the badge stays grey.
            KindBadge(kind: note.kind, size: 20 * zoom,
                      markName: note.kind == .goal ? ChainSymbol.forGoal(note) : nil,
                      tint: chainTint(for: note))
            VStack(alignment: .leading, spacing: 1) {
                // Round 9 (build 316): a long title takes two lines before it is cut.
                Text(note.displayTitle)
                    .font(Txt.mapTitle(zoom))
                    .lineLimit(2)
                    .lineSpacing(-1)
                    .multilineTextAlignment(.leading)
                Text(subtitle(for: note))
                    .font(Txt.mapLabel(zoom))
                    .foregroundStyle(.soft)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 8 * zoom)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(note.tint.opacity(0.13), in: RoundedRectangle(cornerRadius: 8 * zoom))
        .overlay(RoundedRectangle(cornerRadius: 8 * zoom).strokeBorder(note.tint, lineWidth: (selected ? 2.5 : 1) * zoom))
    }

    private func groupCard(_ group: MapNode.Group) -> some View {
        HStack(spacing: 8 * zoom) {
            MarkImage(group == .archive ? "archivebox" : "circle.dashed", size: 16 * zoom)
                .foregroundStyle(node.tint)
            VStack(alignment: .leading, spacing: 1) {
                Text(group.title)
                    .font(Txt.mapTitle(zoom))
                    .lineLimit(2)
                Text("\(node.children.count) note\(node.children.count == 1 ? "" : "s")")
                    .font(Txt.mapLabel(zoom))
                    .foregroundStyle(.soft)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 8 * zoom)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(RoundedRectangle(cornerRadius: 8 * zoom)
            .strokeBorder(node.tint.opacity(0.7), style: StrokeStyle(lineWidth: (selected ? 2.5 : 1) * zoom, dash: [4 * zoom, 3 * zoom])))
    }

    private func chip(icon: String, title: String, detail: String?, tint: Color) -> some View {
        HStack(spacing: 6 * zoom) {
            MarkImage(icon, size: max(10, 12 * zoom))
                .foregroundStyle(tint)
            Text(title)
                .font(Txt.mapLabel(zoom))
                .lineLimit(1)
            Spacer(minLength: 0)
            if let detail {
                Text(detail)
                    .font(Txt.mapLabel(zoom))
                    .foregroundStyle(.soft)
            }
        }
        .padding(.horizontal, 7 * zoom)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(tint.opacity(0.07), in: RoundedRectangle(cornerRadius: 6 * zoom))
        .overlay(RoundedRectangle(cornerRadius: 6 * zoom).strokeBorder(tint.opacity(selected ? 1 : 0.45), lineWidth: (selected ? 2 : 1) * zoom))
    }

    private func subtitle(for note: Note) -> String {
        var parts: [String] = []
        // A goal note says what kind of goal it is, in the chain's words. "Aspiration" came
        // from the horizon already; a goal with a date had no word at all and fell through to
        // the plural list name at the foot of this function (build 170).
        // **Build 175: every box says what it is, not only the goals.** Build 170 named the two
        // kinds of goal and left an area reading "2 open" and a project "5 open / due ...",
        // which say how much work is in them but never what they are. His screenshot showed it:
        // the check he marked was about goals, and the goals were right all along.
        parts.append(kindWord(for: note))
        if note.kind != .goal, let horizon = note.horizon { parts.append(horizon.label) }
        // **Through `NoteStatus`, not the raw word.** This was the one place build 165 missed,
        // so the Map alone still said "Achieved" where every other screen says "Done".
        if note.noteStatus != .active { parts.append(note.noteStatus.label) }
        if note.kind.isTaskKind {
            // Build 424: the ONE count (`TaskCount`).
            let open = note.taskCount.open
            parts.append(open == 0 ? "no open tasks" : TaskCount.openText(open))
        }
        // Build 424: the one wording of a project's date. It read "due 9 January".
        if let due = note.dueDate {
            parts.append(note.declaredKind == .project ? ProjectLine.deadlineText(due, today: .today())
                                                       : "due \(DayWords.plain(due))")
        }
        if let target = note.targetDate { parts.append("by \(DayWords.plain(target))") }
        return parts.joined(separator: " · ")
    }

    /// What this note is, in one word. **`declaredKind`**, so an archived project still reads
    /// as a project (build 141) and its `status:` says "Archived" separately rather than the
    /// one word standing in for both.
    private func kindWord(for note: Note) -> String {
        switch note.declaredKind {
        // **The short form here, and only here** (build 176): the target date is printed
        // immediately after it on a Map box, so "Goal with a date · by 2031-08-01" would say
        // the same thing twice and be cut off at this width. The date does the teaching.
        case .goal: return GoalWording.isAspiration(note) ? GoalWording.aspiration
                                                         : GoalWording.datedGoalShort
        case .project: return "Project"
        case .area: return "Area"
        case .resource: return "Resource"
        case .inbox: return "Inbox"
        case .daily: return "Daily note"
        case .archive: return "Archived"
        }
    }
}

// MARK: - Footer

/// The legend, and for the chosen box: what it serves and what serves it.
struct MapFooter: View {
    /// Each device its own words (round 3).
    private var boxHint: String {
        #if os(macOS)
        return "Click a box to see what it serves and what serves it. The note opens on the right."
        #else
        return "Tap a box to see what it serves and what serves it, and to open its note."
        #endif
    }

    @EnvironmentObject private var model: AppModel
    let map: LinkMap
    let selectedID: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // A `WrappingHStack`, not an `HStack`: the legend gained two items in build 170
            // and a narrow window squeezes an HStack until its words break mid-word (138).
            WrappingHStack(spacing: 14, lineSpacing: 4) {
                // **Build 175, his ask**: the boxes carry symbols and the legend carried
                // coloured dots for four of the six, so the legend did not explain the thing
                // it sits under. Every entry is now the symbol the box itself draws.
                symbolLegend(ChainSymbol.aspiration, GoalWording.aspiration, ChainTint.aspiration)
                symbolLegend(ChainSymbol.datedGoal, GoalWording.datedGoal, ChainTint.datedGoal)
                symbolLegend(ChainSymbol.area, "Areas", ParaKind.area.tint)
                symbolLegend(ChainSymbol.project, "Projects", ParaKind.project.tint)
                symbolLegend(ChainSymbol.task, "Their actions", ParaKind.project.tint)
                symbolLegend(SidebarSection.kind(.resource).markName, "Resources", ParaKind.resource.tint)
                symbolLegend("archivebox", "Archive", ParaKind.archive.tint)
                Text("Solid line: sits under.  Dashed: also serves.")
                    .foregroundStyle(.soft)
            }
            .font(Txt.label)
            .lineLimit(1)
            if let selectedID, let node = map.node(selectedID) {
                let up = names(map.upstream(of: selectedID))
                let down = names(map.downstream(of: selectedID))
                HStack(alignment: .top, spacing: 8) {
                    if let kind = node.paraKind {
                        KindBadge(kind: kind, size: 18, markName: node.chainSymbol)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(node.title).font(Txt.label.weight(.semibold))
                        Text("Serves: " + (up.isEmpty ? "nothing above it" : up.joined(separator: " › ")))
                        Text("Served by: " + (down.isEmpty ? "nothing yet" : down.joined(separator: ", ")))
                    }
                    .font(Txt.label)
                    .foregroundStyle(.soft)
                }
            } else {
                Text(boxHint)
                    .font(Txt.label)
                    .foregroundStyle(.soft)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    /// The two goal symbols, named. Colour alone cannot tell them apart — they are both gold.
    private func symbolLegend(_ symbol: String, _ text: String, _ tint: Color) -> some View {
        HStack(spacing: 4) {
            MarkImage(symbol).foregroundStyle(tint)
            Text(text)
        }
    }

    /// Titles ordered top down: goals, areas, projects, then tasks and resources.
    private func names(_ ids: Set<String>) -> [String] {
        let order = map.allNodes.filter { ids.contains($0.id) }
        func rank(_ node: MapNode) -> Int {
            switch node.content {
            case .note(let note):
                switch note.kind {
                case .goal: return 0
                case .area: return 1
                case .project: return 2
                case .inbox: return 3
                case .archive: return 4
                case .resource: return 6
                case .daily: return 7
                }
            case .task, .more: return 5
            case .group: return 8
            }
        }
        let sorted = order.sorted { a, b in
            let ra = rank(a), rb = rank(b)
            if ra != rb { return ra < rb }
            return a.title.localizedCaseInsensitiveCompare(b.title) == .orderedAscending
        }
        var titles = sorted.prefix(10).map(\.title)
        if sorted.count > 10 { titles.append("and \(sorted.count - 10) more") }
        return titles
    }
}


// MARK: - Build 394: centring a box by the page's offset

@available(iOS 18, macOS 15, *)
private struct MapCentring: ViewModifier {
    let target: CGPoint?
    let count: Int
    let page: CGSize
    @State private var position = ScrollPosition()

    func body(content: Content) -> some View {
        content
            .scrollPosition($position)
            .onChange(of: count) { _, _ in
                guard let target else { return }
                // After the id-based scroll (0.35 s), so this one has the last word.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(Motion.scroll) {
                        position.scrollTo(point: CGPoint(x: max(0, target.x - page.width / 2),
                                                         y: max(0, target.y - page.height / 2)))
                    }
                }
            }
    }
}

private extension View {
    @ViewBuilder
    func mapCentring(on target: CGPoint?, count: Int, page: CGSize) -> some View {
        if #available(iOS 18, macOS 15, *) {
            modifier(MapCentring(target: target, count: count, page: page))
        } else {
            self
        }
    }
}
