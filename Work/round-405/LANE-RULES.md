# PARAGON build 405 — rules for every lane helper

- Work ONLY in your own copy (named in your brief). Never touch ~/Developer/AMS-PARA itself, other copies, his real vault, his running app, or TestFlight. Commit on your own branch; do not push.
- Read first: your copy's CLAUDE.md top part (how he wants words) and the newest "Build 40x" parts.
- Do NOT edit: Docs/VersionHistory.md, Docs/HowItWorks*, Docs/Guide*, the spec, CLAUDE.md, BuildStamp.number, project.yml version. I write those from your report.
- Look: Apple's standard text sizes, compact, colourful (each part its own colour; NO TEAL). The main button is full colour, never grey. Icons inside the app: use the app's existing `MarkLabel` / `MarkImage` helpers (same as neighbouring code). Pages where something is changed have Cancel and Save/Done; Escape = Cancel on the Mac. Buttons never break a word (`.lineLimit(1)` + `.fixedSize()` on button words).
- Signs: a mark or colour means ONE thing in the whole app; a symbol-only button gets a word.
- Words on screen: short, plain English, PARAGON in capitals.
- Never fail silently: when something cannot work (no on-device model, no calendar access, nothing found), the screen says so in one plain line.
- Tests (lean): every new rule = one small Core data test (`swift test --package-path Core --filter <YourTests>`); a new screen = one screen test that finds things by accessibility identifier (write it; you need not run it). Run only your own tests.
- Build check: `xcodegen generate` then build iOS for the simulator AND macOS with `-derivedDataPath build405` inside your copy, e.g.
  `xcodebuild -project Paragon.xcodeproj -scheme Paragon -destination 'generic/platform=iOS Simulator' -derivedDataPath build405 build CODE_SIGNING_ALLOWED=NO -quiet`
  `xcodebuild -project Paragon.xcodeproj -scheme Paragon -destination 'platform=macOS' -derivedDataPath build405 build CODE_SIGNING_ALLOWED=NO -quiet`
  (look up the right scheme names with `xcodebuild -list` if these differ). Both must succeed.
- No simulators, no screenshots (I do the picture round).
- Report (at most 15 lines): what you built, file + type names, the exact words on screen, accessibility ids, tests added and their result, both builds ok, anything not done or unsure.
