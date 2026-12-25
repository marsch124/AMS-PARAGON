import Foundation
import ParagonCore
#if os(iOS)
import UIKit
#endif

// Where you have been: Back, Forward, and asking for a screen (audit finding 57: the second
// of three slices taken out of AppModel.swift). Only the functions live here. The history
// itself — `backStack`, `forwardStack`, `currentVisit` and the guards — is still declared in
// AppModel.swift, under "Where you have been". Nothing was changed in the move.

extension AppModel {
    /// Enough to get back through an afternoon's reading without growing without bound.
    private static let historyLimit = 60

    var canGoBack: Bool { !backStack.isEmpty }
    var canGoForward: Bool { !forwardStack.isEmpty }

    /// Forgets where we have been. Called when the vault changes: the same relative path
    /// means a different note in a different vault, and Back must not walk into it.
    func clearHistory() {
        if !backStack.isEmpty { backStack = [] }
        if !forwardStack.isEmpty { forwardStack = [] }
        currentVisit = nil
        expectedVisit = nil
    }

    /// Drops every work note from the history. Hiding the Work section has to mean hidden:
    /// otherwise Back or Forward would put one back on screen, and the section with it.
    func forgetWorkVisits() {
        backStack = backStack.filter { !isWorkVisit($0) }
        forwardStack = forwardStack.filter { !isWorkVisit($0) }
        if let currentVisit, isWorkVisit(currentVisit) { self.currentVisit = nil }
    }

    private func isWorkVisit(_ visit: Visit) -> Bool {
        if visit.section == .work { return true }
        guard let path = visit.path else { return false }
        return vault?.isWorkPath(path) ?? false
    }

    /// Called for every note that is opened, however it was opened.
    func recordVisit(_ path: String) {
        // A note opened is the place now; a screen change waiting to be recorded is part of it.
        screenChangeToken &+= 1
        if expectedVisit == path {
            expectedVisit = nil
            return
        }
        let visit = Visit(section: section, path: path)
        // Opening the same note again (from another list, say) is not a step.
        guard visit.path != currentVisit?.path else {
            currentVisit = visit
            return
        }
        if let currentVisit { backStack.append(currentVisit) }
        if backStack.count > Self.historyLimit {
            backStack.removeFirst(backStack.count - Self.historyLimit)
        }
        currentVisit = visit
        // Going somewhere new is what ends the forward road, exactly as in a browser.
        if !forwardStack.isEmpty { forwardStack.removeAll() }
    }

    /// Back to the note you came from. Notes deleted since are stepped over rather than
    /// opened as a blank screen.
    func goBack() {
        flushPendingEdits()
        while let target = backStack.popLast() {
            // A note that is gone, or the one already on screen: neither is a step back.
            guard canStep(to: target) else { continue }
            if let currentVisit { forwardStack.append(currentVisit) }
            go(to: target)
            return
        }
    }

    /// Forward again, after a Back.
    func goForward() {
        flushPendingEdits()
        while let target = forwardStack.popLast() {
            guard canStep(to: target) else { continue }
            if let currentVisit { backStack.append(currentVisit) }
            go(to: target)
            return
        }
    }

    /// A remembered place can be stepped to: a note that is still there and not on screen
    /// already, or (build 393) a screen that is not the one on screen now. Work stays hidden.
    private func canStep(to target: Visit) -> Bool {
        guard !isWorkVisit(target) else { return false }
        if let path = target.path, note(at: path) == nil { return false }
        return ScreenVisitRule.isAMove(toSectionKey: target.section?.key, toNote: target.path,
                                       nowSectionKey: (currentVisit?.section == .map ? SidebarSection.map : section)?.key,
                                       nowNote: selectedNotePath)
    }

    private static var isPhoneDevice: Bool {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .phone
        #else
        return false
        #endif
    }

    /// Build 393 (his pick 10): a change of sidebar screen with no note open is a visit too.
    /// Judged a few turns later, when `show(section:notePath:)` has also had its say: arriving
    /// on a screen to open a note there is the note's visit, not two.
    func noteScreenChange(from previous: SidebarSection?) {
        guard !Self.isPhoneDevice, vault != nil else { return }
        screenChangeToken &+= 1
        let token = screenChangeToken
        afterUpdate { self.afterUpdate { self.afterUpdate {
            guard token == self.screenChangeToken else { return }
            self.recordScreenVisit(from: previous)
        } } }
    }

    private func recordScreenVisit(from previous: SidebarSection?) {
        // Build 400 (his 398 try-out, 3.2): on the Mac, choosing Map in the sidebar opens the Map's own window and puts
        // the section straight back (ContentView), so `section` never stays on .map. The arrival
        // is told apart by `previous == .map`: that is the Map having been chosen. It is the
        // Map that is visited, whatever the sidebar shows, so Back can return to it.
        var mapChosen = false
        #if os(macOS)
        mapChosen = previous == .map && section != .map
        #endif
        let arrived: SidebarSection? = mapChosen ? .map : section
        // Build 394: the screen of the place we are at, whether or not a note is open on it.
        let here = currentVisit?.section?.key
        guard ScreenVisitRule.counts(sectionKey: arrived?.key, previousKey: here,
                                     noteOpen: selectedNotePath != nil, onPhone: Self.isPhoneDevice) else { return }
        // The very first change since the app started: the screen it started on is the place
        // Back returns to (for a Map click that is the screen the sidebar went back to).
        if currentVisit == nil {
            let first = mapChosen ? section : previous
            if let first, first != .work { currentVisit = Visit(section: first, path: selectedNotePath) }
        }
        // Build 394: the note still open beside the new screen belongs to the place (the Mac
        // keeps it open), so Back returns to this screen with that note.
        let visit = Visit(section: arrived, path: selectedNotePath)
        guard visit != currentVisit else { return }
        if let currentVisit { backStack.append(currentVisit) }
        if backStack.count > Self.historyLimit {
            backStack.removeFirst(backStack.count - Self.historyLimit)
        }
        currentVisit = visit
        if !forwardStack.isEmpty { forwardStack.removeAll() }
    }

    private func go(to visit: Visit) {
        currentVisit = visit
        screenChangeToken &+= 1
        // Only a move that will really happen needs the guard: arming it for a note already
        // on screen would leave it set, and it would eat the next genuine visit there.
        expectedVisit = (visit.path == nil || selectedNotePath == visit.path) ? nil : visit.path
        expectedVisitToken += 1
        let token = expectedVisitToken
        // The Inbox's own middle column clears the selection as it appears, so a note
        // remembered while that section was open is shown in the list it belongs to instead.
        let remembered: SidebarSection?
        if visit.section == .inbox, let path = visit.path {
            remembered = note(at: path).map { sidebarSection(for: $0) }
        } else {
            remembered = visit.section
        }
        // Build 394 (reviewer): the place is where the note is shown now — an Inbox note filed
        // since opens in its new section, and that must not count as one more screen change.
        currentVisit = Visit(section: remembered ?? visit.section, path: visit.path)
        if let target = remembered {
            show(section: target, notePath: visit.path)
        } else {
            afterUpdate { if self.selectedNotePath != visit.path { self.selectedNotePath = visit.path } }
        }
        // Three turns is past the two `show` takes, so the guard cannot outlive its move.
        afterUpdate {
            self.afterUpdate {
                self.afterUpdate { if self.expectedVisitToken == token { self.expectedVisit = nil } }
            }
        }
    }

    // MARK: Asking for a screen

    func findInNote() { findInNoteRequests += 1 }

    /// Show a section, from anywhere, on either machine.
    ///
    /// `show` alone is enough on the Mac. The phone also needs the Browse tab chosen and the
    /// screen pushed, which is what the request is for — the **Week** button on **Plan**
    /// (build 225) is the first control that asks for a section from a different tab.
    func openSection(_ target: SidebarSection) {
        sectionRequest = SectionRequest(section: target, count: sectionRequest.count + 1)
        show(section: target, notePath: nil)
    }
}
