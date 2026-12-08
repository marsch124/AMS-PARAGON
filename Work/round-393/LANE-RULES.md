# Rules for every lane helper — PARAGON build 393 (25 navigation and clarity picks)

You build ONE lane of build 393 of PARAGON, in your OWN working copy (a git worktree named in your brief).
Three other helpers build other lanes at the same time in their own copies. Read this file, then your brief.
PARAGON is released and one non-technical person lives in it every day on iPhone, iPad and Mac, with real notes.
Everything that works today must keep working. Change only what your picks need.

## The app in six lines
- Native SwiftUI, iOS 26 + macOS 26. A folder of plain markdown notes (the "vault"), organised as Aspirations › Goals › Projects / Areas, Resources, Archive.
- A task is a line `- [ ] …` inside a note; every list is a view of those lines. Tasks sync two-way with Apple Reminders.
- Mac and iPad: sidebar (`SidebarView` in `Views/ContentView.swift`, rows = `SidebarSection` in `AppModel.swift`, groups = `SidebarGroups` in `Core/.../Model/WindowColumns.swift`) | list | note.
- iPhone: five tabs Today, Plan, Actions, Inbox, Browse (`Views/PhoneRootView.swift`); Browse lists every other screen.
- `Core/` = Swift package `ParagonCore` (rules, no UI). `App/Paragon/` = the app. `AppModel.swift` (one big main-actor object) is where things happen.
- The user's guide `Docs/Guide.md` describes every screen in plain words: read the parts your picks touch BEFORE you code.

## Already on this branch (groundwork — do not redo)
- `SidebarSection.putAway` ("Where did it go?", mark `questionmark.folder`) with a first-form page `Views/PutAwayView.swift`.
- Sidebar groups are now Do · Goals and PARA · Find (Tags, Map, Recent; Search row on iPad) · Look back · Tools (Templates, Snippets).
- iPhone Browse groups: Goals and PARA · Find · Look back (was called "Plan") · Tools.
- New source files are picked up by the project by themselves (no project file edit needed). Do NOT run `xcodegen`.

## Never
- Never run or `open` the built app, never run UI tests, never boot or touch a simulator, never take screenshots: the Mac's screen and simulators are shared. BUILD ONLY.
- Never touch anything outside your working copy: not the real notes folder, not /Applications/PARAGON.app, not other app folders, not memory notes, no `git push`, no merge.
- Never edit `Docs/`, `CLAUDE.md`, `README.md`, `BuildStamp`, `project.yml`, `Tools/`, the widgets, the share extension, the sync engine (`Core/.../Sync`), voice recording files (`Voice*.swift`, `CaptureDictation.swift`), or `Example Vault/`. A writer does all texts later from your report.
- Never write a note file directly. Every change to a note goes through the functions `AppModel` / `Vault` already have (look how a neighbouring feature saves). Never invent a second way to save.
- Never real people or real data in code, tests or comments — invented only ("Car", "Kungsleden", "Anna Berg").
- Never add a keyboard shortcut without checking: macOS does not own it, the app's own menus do not carry it (grep `keyboardShortcut`), and it exists on a Swedish keyboard (no `[` `]` `/` `\`).

## PARAGON's own build traps (each cost a build before)
- Text sizes: ONLY the scale `Txt.…` (Look.swift). Never `.caption`, `.headline`, `.font(.system(size:))`. A test (`LookRulesTests`) fails otherwise.
- Icons: NO SF Symbols. Never `Image(systemName:)`, `systemImage:`, `Label("x", systemImage:)`. Use `MarkImage("name")`, `MarkLabel("Words", "name")`, `Marks.image(…)` with a name that exists in `Views/Marks.swift`. You cannot draw new icons: pick an existing mark. No emoji.
- Colours: every part has its tint (`SidebarSection.tint`, `ParaKind` tints, `Theme.…`, `.soft` / `.faint` for grey words). NEVER teal or turquoise. Coral `Theme.signature` = PARAGON itself speaking (start screen, version) and nothing else. Orange/amber = "needs a look" only.
- The main button of a page is full colour: `.buttonStyle(.filled(tint))`. Every page where something is changed has Cancel and Save (or Done); Escape = Cancel on the Mac.
- Nothing but views inside a `@ViewBuilder` (no `var x = …`, loops, early returns): compute in a plain function or computed property.
- Nothing may be attached to a row in a `List(selection:)` that takes its click (`.onTapGesture`, `.draggable`): the Mac sidebar and Inbox became unusable that way. Row actions go on context menus or the row's own buttons.
- Model writes that SwiftUI triggers mid-update go through `afterUpdate` / the deferred bindings; navigation goes through `AppModel.show(...)`.
- The phone's navigation bar fits a back button, a title and ONE control.
- `NoteEditorView` is shared by Mac and phone: gate phone changes on `isPhone` / the size class; do not "improve" the shared layout.
- A helper type that touches `AppModel` needs `@MainActor`.
- `accessibilityIdentifier`: every control you add gets one, lower-case dotted (`jump.field`, `pinned.row.<title>`). On a container use `.accessibilityElement(children: .contain)` first or it hides its insides. Never rename an existing identifier or a `SidebarSection.key`: the screen tests find things by them.
- Words on screen: plain English, sentence case, short. "Remove" for a line leaving a list (never "Delete" unless it is gone for good). Dates only through `DayWords`. A mark or colour means ONE thing in the whole app. A button that is only a symbol also gets a word or an accessibility label + `.help`.
- Compact: small paddings (`Theme.gap` and friends), rows as tall as their words. Works by day and by night (use the tints and `.soft`/`.faint`, never fixed black/white except on a filled colour).

## Build and test — in YOUR copy only
- Rules: `swift test --package-path Core --filter <YourTestClass> 2>&1 | grep -E "error|Executed|failed" | tail -5` (seconds). Every NEW rule gets ONE small data test in `Core/Tests/ParagonCoreTests/`. Do not run the whole suite more than once.
- Mac: `xcodebuild -project Paragon.xcodeproj -scheme Paragon -destination 'platform=macOS' -derivedDataPath DerivedData CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build 2>&1 | grep -E "error:|BUILD (SUCCEEDED|FAILED)" | sort -u | head -30`
- iPhone/iPad: the same with `-destination 'generic/platform=iOS Simulator'` (this only compiles; it boots nothing).
- A NEW screen gets ONE screen test in `Tests/ParagonUITests/` that finds things by identifier — WRITE it (copy the style of a neighbour, it must compile: build-for-testing is not needed, just keep it simple), do NOT run it.
- Your lane is done only when BOTH builds say BUILD SUCCEEDED and your Core tests pass.
- Commit on your branch when done: `git add -A && git commit -m "393 <lane>: …"`. Do not push, do not merge.

## Your report — once, at most 20 lines, plain text
1. Per pick number: what now works, with the EXACT words, keys and numbers shown on screen, and where it is on iPhone / iPad / Mac.
2. Files written or changed. 3. Tests added + the real result line. 4. Both build result lines.
5. What you could not do, changed from the brief, or did not verify — say it plainly. Never claim something works that you did not build. You have not SEEN any screen: say "not seen on screen" where layout is a risk.
