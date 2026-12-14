Lane ask (wt405-ask, 371d8b6): Core AskNotes.swift (words, sources ≤8 notes / 4,800 letters / 1,500 per note, Work notes left out, instructions → "The notes do not say."); App Views/AskNotesPage.swift (AskNotesPage, AskModel, AppSheet.ask, AppModel.openAsk). 90 s limit, retry with 3 best notes.
Words: "Ask your notes", "Ask a question about your notes", "Ask", "The answer is written on this device. Nothing leaves it.", "Reading N notes…", "From these notes", "Done", "No notes mention this.", "Apple's on-device model is not available on this device — here are the notes that fit", "The on-device model could not write an answer this time — here are the notes that fit".
Where: Jump line "Ask your notes: <words>"; Browse tile (iPhone) under the search field; Go › Ask Your Notes… ⇧⌘A (All keys card Find).
Look: AskTint leaf green #37801C / #8FD66B; mark "ask.notes" speech bubble with ?.
Tests: AskNotesTests green; screen test testAskYourNotesOpensFromBrowseAndSaysWhenNoNoteFits (not run).
TRAP: xcodegen drops NSServices + NSAppleEventsUsageDescription from Info.plist → move them into project.yml at merge.
