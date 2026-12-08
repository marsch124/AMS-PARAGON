# The look of PARAGON

Decided on 6 November 2026 with look B, "coloured panels with meaning". Built in build 280 (version 1.0 (280)); small changes in build 281 (version 1.0 (281)); the colour band at the top of every screen in build 282 (version 1.0 (291), look A, section 15); calmer screens in build 291 (version 1.0 (291), sections 6 and 10); the quiet sync pill in build 292 (version 1.0 (292), section 8); the sync button's clock ring on the iPhone in build 300 (version 1.0 (300), section 8); the same ring on the Mac and iPad sidebar and the small filter chips in build 301 (version 1.0 (301), sections 8 and 12); the same chips in Search in build 302 (version 1.0 (302), section 12); the sync ring in the Mac menu bar in build 303 (version 1.0 (303), section 8); one date style and plain words in build 309 (version 1.0 (309), sections 16 and 17); colours you can read by day and by night in build 310 (version 1.0 (310), sections 2, 3, 5, 9 and 15); icons you can tell apart in build 311 (version 1.0 (311), sections 5, 7, 9 and 13); a button or a hint line on every empty screen and the version in Settings in build 315 (version 1.0 (315), sections 6 and 10). Every function stays as it is; this document is only about how PARAGON looks and feels. Read it before you change any screen.

The look follows the one in the Subscriptions app (version 1.0): one place for text sizes, one place for part colours, one heading, one main button, one panel. The code is in `App/Paragon/Views/Look.swift` (the scale `Txt`, `Heading`, `Pill`, `MainButtonStyle`, `SoftInk`, `FaintInk`, `BandStyle`, `PanelStyle`, `SheetChrome`, `AppVersion`) and `Marks.swift` (the icons).

## 1. Text sizes

There is one scale, kept in one place in the code (`Txt` in Look.swift). No screen picks its own size. A rule test in Core (`LookRulesTests`) reads the sources and fails on any text size named outside the scale.

### Mac

| Name | Points | Weight | Colour | Used for |
|------|--------|--------|--------|----------|
| Band number | 34 | bold | white | The one big number in a band (section 15). `Txt.bandNumber`. |
| Page title | 26 | bold | black by day, white at night | The open note's title and the title of a screen that fills a column. |
| Reading | 20 | regular | white | Words meant to be read from a little way off: the live recording page on the iPhone and iPad (build 366). `Txt.reading`. |
| Section heading | 17 | semibold | the colour of the part | Every heading (`SectionLabel`, `Heading`) and the title in an edit window's bar. |
| Value | 15 | regular | black or white | Note text, facts, fields, and the words in panels. |
| Label | 12 | regular | soft grey | The small word above a value, footers. (Counts in headings are capsules since build 291.) |
| List | 13 | regular | black or white | Sidebar rows, menus, pop-ups. |
| List title | 13 | semibold | black or white | The title of a row. |
| List second line | 11 | regular | soft grey | The one second line of a row, numbers, badges. |
| Button | 13 | semibold | white on the part's deep day shade | The main button. |
| Code | 14 | regular, monospaced | grey | Code, and the settings block. |
| Capsule | 11 | medium | the part's colour on a 14 % tint; by day the words are 25 % deeper (section 2) | A status, or a count beside a heading (since build 291), that cannot be changed. |

The Map draws its box titles at 12.5 points and its labels at 11 points at normal zoom, and scales them with its zoom. The iPhone Map's zoom steps are 30, 40, 50, 60 to 150 % (30, 40 and 50 % new in build 324); it opens at the largest step at which the whole map fits the width, once per visit. Mac and iPad: unchanged. The widgets use Apple's own text styles (caption, headline, title), never a fixed point size (since build 309; before, fixed sizes of 8 to 10 points), so their text follows the text size set on the device. The share sheet uses Apple's text styles.

### The note editor on the Mac

Edit and Read use the same numbers (`Txt.Editor`), so the note does not move when you switch.

| Element | Points |
|---------|--------|
| Text | 15, with 6 points between lines and 8 points between paragraphs |
| Heading with # | 22, semibold |
| Heading with ## | 18, semibold |
| Heading with ### | 15, semibold |
| Code and the settings block | 14, Apple's monospaced font |

### iPhone

The iPhone uses only Apple's own text styles, so the text grows and shrinks with the text size set on the iPhone.

| Mac name | iPhone style | Normal size in points |
|----------|--------------|-----------------------|
| Band number | Large title, bold | 34 |
| Page title | Large title, bold. It shrinks to a small title when you scroll. | 34, then 17 |
| Reading | Title 2 | 22 |
| Section heading | Headline | 17 |
| Value, List | Body | 17 |
| Label, second line | Footnote | 13 |
| Capsule | Caption, medium | 12 |
| Editor text | Body, 5 points between lines | 17 |
| Editor headings #, ##, ### | Title 2, Title 3, Headline; semibold | 22, 20, 17 |
| Editor code | Callout | 16 |

## 2. Colour

Every part has one colour. It is the same everywhere the part shows: the icon in the sidebar, the section heading, the main button, the dot in a list, the tint of a panel, the band, the chosen tab on the iPhone, and the links in a note of that part. Each colour has a day shade and a night shade, kept in the colour sets of the app. Widgets use the same values. This section lists only colours and rules the app really uses (since build 310).

| Part | Colour | Day | Night |
|------|--------|-----|-------|
| Projects, Actions | green | #2E7D5B | #5FBF92 |
| Areas, Tags | pink | #C2417C | #F07FB2 |
| Resources, Recent, Templates, Search | blue | #2C6FB5 | #6FAEE8 |
| Archive, Deleted, Work | grey | #6E6E73 | #9A9AA2 |
| Goals, Map | gold | #8F6E10 (before #A7811A) | #E5BE55 |
| Aspirations | deeper gold | #8A5A12 | #E0A83E |
| Inbox, Snippets, Quick capture | leaf green | #5E7D12 (before build 310 amber #B0631A) | #B4D25A (before #E8A053) |
| Calendar, Today, Plan, daily and weekly notes | purple | #6B4EA8 | #A98FE0 |
| Weekly review, Done, Look back | indigo (since build 395; before teal #1E7F84 / #5FC2C7) | #4451B8 | #9AA6F2 |
| Blocks in Plan and the focus timer | copper brown (since build 365; before orange #C05E0C / #F2A45C) | #8E4B2A | #E0946A |
| Start (picking on Today), the Start the day colours | morning coral (since build 365; before orange #D4640A / #FFA23A) | #C8553D | #F08A74 |
| PARAGON itself (`Theme.signature`, since build 387): the two Mac menu bar icons, the start screen's name rule and weekday line, the empty Inbox's tray mark, the Version line in Settings › About | PARAGON coral | #F24A58 (builds 387–388: #F2523F) | #FF7684 (builds 387–388: #FF7A6E; the menu bar pictures use #FF5663 (builds 387–388: #FF5A4F), as a picture cannot follow day and night) |
| Close the day | dark lilac | #6E3A86 | #C79AE0 |
| The now-line | slate blue | #4B7F9E | #8FC0DC |
| Look at this (`Theme.attention`) | orange | #D4640A | #FFA23A |
| No part: Browse, Settings, a plain link, **Set** (`Theme.fallbackTint`, colour set FallbackTint) | purple | #6B4EA8 | #A98FE0 |
| Overdue and danger | red | Apple's red | Apple's red |

The day shades of Goals and Start (then called Start the day) marked "before" were darkened so that 17-point headings read on white. The Inbox moved from amber to leaf green in build 310, because amber was nearly the Plan orange (by day barely different, at night the same). Leaf green is the one hue no other part uses.

Apple's blue is not used anywhere (since build 310). On the iPhone the chosen tab, the links and the buttons wear the colour of their screen; a screen with no part wears the purple of the last row.

Neutral colours (`Theme` in Look.swift):

| Name | Day | Night | Used for |
|------|-----|-------|----------|
| Canvas (`Theme.canvas`) | #F3F5F8 | #15181C | The page behind the panels and cards, on the Mac and the iPhone |
| Surface (`Theme.surface`) | #FFFFFF | #1E2228 | Panels, and cards on the iPhone |
| Soft text (`Theme.soft`, written `.foregroundStyle(.soft)`) | #5C6470 (6.0 to 1 on white) | #A9B1BC | Helper sentences, a row's second line, small labels. About 240 places. Never Apple's `.secondary` (3.4 to 4.0 to 1 by day). |
| Faint text (`Theme.faint`, written `.foregroundStyle(.faint)`) | #737A86 (4.3 to 1) | #8B93A0 (6.8 to 1) | The quietest words that still say something: the hours beside Plan and Calendar, the project's name in a task chip, "Nothing planned". Never Apple's `.tertiary` (1.7 to 1 by day). |
| Line (`Theme.line`) | #E2E6EB | #2E333A | The night border round a panel |

On a row that is drawn as chosen, soft and faint text step aside for the row's own word colour, so the words stay readable on the fill.

### The steps of a colour

Since build 310 (review round 4, colours). A part has two shades: a deep one for the day and a bright one for the night. Which shade is drawn where is decided once, for every part, by `ShadeRule` in Core (`Core/Sources/ParagonCore/Model/Shade.swift`). The app reads it through `Color.deep`, `.ink`, `.capsuleWords`, `.waitingWords` and `.bandEnd` in Look.swift (the section "The steps of a part's colour"). No screen chooses its own step. The data test is `ShadeRuleTests`.

| Step | Where it is used | Rule | Example |
|------|------------------|------|---------|
| Ground (`deep`) | Everything with white words or a white count on it: the main button, the chosen row in the Mac sidebar, the band at night, the Inbox number on the iPhone tab. Also an icon on a white circle on the band. | The deep day shade, the same by day and at night. A day shade on which white measures under 4 to 1 is drawn 15.5 % deeper. Today that is only the Start orange (picking on Today; the colour was named Start the day before build 335). | Today #6B4EA8; Close the day #6E3A86; Start #D4640A → #B35300 (white 5.1 to 1) |
| Ink (`ink`) | The colour written as words on the page: a heading, a link, the word **Done** at the top of an iPhone sheet, the chosen tab. | By day the day shade, 15.5 % deeper when it measures under 4.5 to 1 on white (Start orange, Plan orange, the now-line blue). At night the night shade. | Start #B35300 (was #D4640A, 3.7 to 1); Plan orange about #A24F0A; now-line about #3F6B86 |
| Capsule words (`capsuleWords`) | The small words in a capsule: a status, a count beside a heading. | By day the day shade 25 % deeper, on the unchanged 14 % fill. At night the night shade. 5.1 to 8.8 to 1 by day (before 3.2 to 4.0). | green #2E7D5B → #225E44; orange #D4640A → #9F4B08 |
| Waiting button (`waitingWords`) | The main button while it cannot act yet. | By day a 40 % fill of the ground with the word in the day shade 30 % deeper. At night a 30 % fill of the night shade with the word in the night shade. | Projects by day: 4.8 to 1 |
| Night band (`bandEnd`) | The band at night. | From the ground to 80 % of the ground over black, towards the bottom right. | Today #6B4EA8 → #563E86; Projects #2E7D5B → #256449; Goals #8F6E10 → #72580D |

Fills, icons, dots and panel tints use the plain day and night shades of the table above. Only the five steps here differ from them.

### Families

Some parts share one colour on purpose (decided in build 310, finding colours-15). There are 13 colours for about 22 parts.

- Purple: Today, Calendar, Plan (Time Blocks), daily and weekly notes.
- Blue: Resources, Recent, Templates, Search.
- Gold: Goals, Map. Aspirations are a deeper gold.
- Green: Projects, Actions.
- Indigo: Weekly review, Done (since build 395; before teal).
- Pink: Areas, Tags.
- Leaf green: Inbox, Snippets, Quick capture.
- Grey: Archive, Deleted, Work.
- The Close the day lilac stays. It is one family with the purple of Today; the moon icon tells the two apart.


How a colour is worn:

- Sidebar icon: the part's hand-drawn icon, in the part's colour. The word stays black or white.
- Section heading: 17 points, semibold, in the part's colour (the ink step).
- Main button: the app's own filled button, never Apple's (`MainButtonStyle`, written `.buttonStyle(.main(tint))` for the one wide button of a form and `.buttonStyle(.filled(tint))` for a button as wide as its word; never `.borderedProminent`, which turns grey on the Mac when its window is behind another). This goes for every doing button: Done, Save, Add, Set, Make task. The fill is the ground step with white words, the same by day and at night. When it cannot act yet it is the waiting step: a pale fill with the word in the part's colour. Never grey. A button with no part uses `Theme.fallbackTint`.
- Mark in a list: a filled dot, 8 points, at the left of the row. When the note has its own icon, that icon is shown instead. In a list that mixes parts, the part's small icon is shown instead of the dot (section 3). There is no stripe.
- Panel: the surface colour with the part's colour laid over it, 7 % by day and 13 % at night. Corners 10 points round, 12 points of room inside. No border by day. A 1-point line at night.
- Links and tags in a note: the colour of the part the note is in.
- Selection: the chosen row in the Mac sidebar is filled in the ground step of its part, with white words and a white count, by day and at night (section 15). Selection in every other list is Apple's own.
- The colour wash over the whole note column (`ModeAccent`) is gone. Colour sits on panels, never over the words you read.

## 3. A row in a list

```
[dot, 8 pt, part colour]  Title, 13 pt semibold (Mac) or Body (iPhone), one line      [status capsule]
                          One quiet second line, 11 pt (Mac) or Footnote (iPhone), grey
```

- The height is the height of its words.
- **Icon, not dot, where parts are mixed (build 310).** In a list that shows rows from different parts (Search, Recent, Done, the Map) the mark is the part's small hand-drawn icon in the part's colour, not the plain 8-point dot. Colour alone does not tell the parts apart for everyone: with red-green colour blindness Projects green, Areas pink and Archive grey look alike, and so do Resources blue and Calendar purple. A list of one part keeps the dot.
- There is at most one second line, for example "0 of 2 · Due in 12 d". It depends on the kind of note: a project shows its progress and what it needs; a goal shows its progress and its target date or horizon; an area shows its open tasks ("3 open"); a resource shows its links ("4 linked"); a daily note shows its date; any other note shows open tasks and a due date. When there is nothing to show, a project shows its area and another note its goal. Everything else is in the facts panel at the top of the note.
- A date that has passed turns the row's second line red; "Due after its goal" turns a project's line orange. All else is soft grey.
- A status such as Paused, Someday or Ended is a small capsule at the right edge (11 points, the part's colour on a 14 % tint; by day the words are the capsule step, 25 % deeper).
- A group heading in a list is the 17-point heading in the colour of what the group is (an aspiration's gold, grey for "No goal"), with the count beside it. No band behind it. In a narrow column (the Projects list is about 280 points) the group's name wraps onto a second line. It is never cut off with "…" (`ProjectGroupHeader`, build 281).
- Every list uses this row, the **Projects** list included. A project's second line is its progress and what it needs: "0 of 2 · Next: Define the outcome and the first step", "All 3 finished · No next action", "No tasks yet", or for an ended project "Ended 2026-10-20 · 2 tasks finished". Its weekly bars sit at the right of the row when something has been finished; On hold, Done, Missed and Dropped are the status capsule. No card, no frame, no tile, no progress bar and no chips in a row. The goal, the deadline and the tags are in the facts panel. After that, when there is room: its deadline, an overdue count, "Due after its goal" and the goal it serves when the heading does not already name it.
- The goal rows and the aspiration rows are the same: "0 % · 2027-08-15 · in about 9 months", "1 goal · Not looked at yet · Health". A goal with no aspiration keeps its **Give it an aspiration** button at the right; a warning is an orange capsule there.

## 4. The top of a note

Since build 282 the top of a note is the band (section 15); what follows is what sits under it. The title is white on the band.

The title is 26 points, bold; pressing it renames the note where that is allowed. A daily or weekly note's title is a date: "Thursday 2026-11-12" for a daily note, "Week 46 · 2026" for a weekly note (section 16). It keeps one line and shrinks down to 70 % when the column is narrow; every other title wraps to two lines (build 281). Under it is the facts panel, in the note's colour. Its heading is the kind of note, for example "Project", with the note's icon beside it. Inside, the facts sit in a row that wraps. Each is a small grey label (12 points) with its value (15 points) under it: Status, In area (or Part of), Serves, Horizon, Target, Measure, Looked at, Deadline, Tags, Reminders list: (a pop-up with **Share this list…** since build 361), Shared with (a two-people mark and the names, only when shared) and Icon. Only the ones that fit the kind of note are shown. A fact you can change is a bordered pop-up or button, not coloured words. A fact you cannot change is plain words. Tasks and Linked notes are tinted panels too.

The goal's page in **Goals** and the aspiration's page in **Aspirations** (Mac and iPad) use this same header: the title at 26 points and the facts panel, headed **Goal with a date** or **Aspiration** with the **Icon…** button beside it. Its facts are Status, Serves, Horizon (a labelled pop-up: This year / Long term), Target, Progress (the per cent), Measure, Looked at, Tags and Reminders list:; only the ones that fit are shown. A notice such as "Target date passed" is a small orange capsule in the panel. Under the panel comes the aspiration's Reason box, then the projects (or the goals) in a panel in the project tint, headed **Projects**, with **Add a project…** at its foot. No rail or stripe beside them.

When the note column is short (Mac), the editor keeps at least 60 points of height and the sections above it, the header, Tasks and Linked notes, scroll instead. The editor never shrinks to nothing.

## 5. Edit windows

This is for **New**, **Add this note** (from a link), Close the day and Quick capture on the Mac. (Start the day was one of them until build 334; since build 335 picking happens on Today itself, with no sheet.) All use one shape, `SheetChrome` in Look.swift.

Mac: a bar at the top with the title (17 points, semibold, in the part's colour) at the left, and **Cancel** and the doing button (**Save** or **Done**; never Create or Make, section 17) side by side at the right, then one thin line, then the form.

- The doing button is the app's own filled button (`.buttonStyle(.filled(tint))`, section 2): the part's deep day shade with white words, by day and at night. It keeps its colour when the window is behind another. Close the day's **Done** is #6E3A86.
- **The kinds on New (build 311).** The chosen kind has the filled disc and the frame. The kinds not chosen (Aspiration, Goal, Project, Area, Resource) show their icon in the full line colour on a clear ground. Before, they were pale icons on pale discs, at under half strength.
- **Escape** is Cancel. **Return** and **⌘S** do the doing button (the second shortcut sits on a hidden button, because one button carries one shortcut).
- **Tab** moves between text fields as macOS does. The choice chips are buttons, not fields; do not promise that Tab reaches every chip.
- Quick capture (the **Inbox** button) inside the **New** sheet has no bar of its own; it keeps its one **Save**.
- **The quiet button (build 322).** Cancel, Stop, Close and Not now beside the main button on a Mac sheet use `QuietButtonStyle` (`.quietSheetButton()` in Look.swift): a grey fill (8 % of the text colour by day, 16 % at night, 8 points more while pressed) over the whole frame, corner radius 7, same height as the main button (padding 4 points, 6 for a large control, 3 for a small one). Before, Apple's push button drew its keyboard-focus ring wider than its bezel (Stop filled about 80 % of the ring, a white strip at the right). `MainButtonStyle`'s `contentShape` now follows the same corners as its fill (7, or the panel radius for a wide button); before it was always the panel radius, 1 point rounder. Mac only: on the iPhone and the iPad nothing changes. It is used on 9 sheets.
- The first field has the keyboard focus when the sheet opens on the Mac: Close the day's **One line, if you feel like it**. The focus ring never starts on Cancel.

iPhone: a navigation bar with the title small in the middle, **Cancel** on the left and the doing button on the right, in the part's colour and bold. The iPhone's own Quick capture screen keeps its full-width **Save** button; that button is the Inbox's leaf green, and while it cannot act it is the waiting step (pale fill, the word in leaf green).

The Date window keeps its field and calendar. **Set** is a filled button in the purple of `Theme.fallbackTint`.

## 6. Empty screens

Since build 291: the part's icon sits in a soft circle of the part's colour, above one calm title (15 points, grey), and, where there was a button, the filled main button in the part's colour (since the polish of build 315; before, a quiet bordered one). The explaining sentence is gone. "No note open" shows only the icon and the **New…** button (since build 309; before, **New Entry…**). A warning (for example "Still coming from iCloud") keeps its sentence. Since build 315 every empty screen has one button or one short hint line (see below). Before build 291 the icon stood alone at 60 % with a line of small grey explanation under the title (`CalmEmptyView`).

**One way forward on every empty screen (since build 315).** Under the icon and the title there is exactly one of two things, never both and never more:

- **One button**, where you can start something from the empty screen. It is the filled main button in the part's colour (`.filled`), described above. Its words say what it does and end with "…" when it opens a screen: **Make a line wait…** (**Waiting for**), **Capture something…** (**Inbox**), **Capture an action…** (**Actions**), **New goal…** (**Map**), **New aspiration…** (**Aspirations** with **All of them** on), **New template…** (**Templates**), **New…** (any other empty list of notes). **Open today's note** and **Start this day's note** (**Calendar**) have no "…", because they open the note at once.
- **One hint line**, where the screen fills by itself and a button would have nothing to do: **Deleted**, **Archive**, **Recent**, **Tags**, **Snippets**. It is the label size (12 points on the Mac, Footnote on the iPhone), soft grey (`.soft`), one line of plain words with no full stop, like "Open any note and it is listed here". It says how something gets there.

A warning page (for example "Still coming from iCloud") shows no hint line. A search with no result ("Nothing matches") and the "Pick a …" panels on the Mac get neither. In code: `EmptyStateView` with `actionTitle` or `hint`; the identifiers are `empty.action` (or the screen's own, like `waiting.empty.start`) and `empty.hint`. A new empty screen must have one of the two.

A "nothing here" line inside a list or a panel, such as "No events", "Nothing due today" or "Nothing planned", is always the label size (12 points on the Mac, Footnote on the iPhone), soft grey (`.soft`; the faint grey `.faint` for "Nothing planned" in a schedule), with no full stop at the end (since build 309; before, some were at the value size and most had a full stop). The one exception is "No project delivers this goal yet", which is orange because it asks for a look.

Counts beside headings (for example "Calendar 1", "Projects 7") are small capsules in the heading's colour (the capsule size, section 1), not loose grey numbers. A group in a list or on **Today** that can fold shows a chevron by its heading, and the app remembers which are folded. A round button on a row (for example "open in Calendar") is tinted in the row's own colour.

## 7. Icons

Reworked in build 311 (review round 5). Before, every icon was 16 points whatever stood beside it, a small icon's line went down to 0.7 points, and several marks stood for two things.

### The line

- Every icon in the app, the widgets and the share sheet is a hand-drawn mark from the AMS-Icons package, drawn on a grid of 24 points with one line of 1.9 points, round ends and no fill. `Marks.swift` turns a name into a mark (the app); `WidgetMarks.swift` does it for the widgets.
- At 16 points and above the line scales with the icon: 1.9 on the 24 grid.
- **Never thinner than 1.3 points on the screen.** An icon smaller than 16 points keeps a line of 1.3 points. Before build 311 the line shrank with the icon: 0.7 on the small tick in Search, 0.8 to 0.95 in the Calendar, 1.0 in the widgets, 1.1 in the sync ring.
- A dot inside a mark is a point of the line, never a filled blob (the four colour dots on the palette of the **Icon…** chip, the three rings of More).
- No typed character stands in for an icon. The five typed "✓" (the task time menu, the repeat menu, the done count in the Calendar, one in the note editor) are the hand-drawn tick since build 311.

### The size

An icon takes its size from the text beside it. No screen picks its own icon size.

| Text beside the icon (Apple's text style) | Icon, in points |
|----------------------|-----------------|
| Large title | 32 |
| Title | 26 |
| Title 2 | 21 |
| Title 3 | 19 |
| Headline | 16 |
| Body: normal text, a value, a list row, a button with words | 16 |
| Callout | 15 |
| Subheadline | 14 |
| Footnote: small grey text, a label, a second line, a capsule | 12 |
| Caption | 12 |
| Caption 2 | 11 |

- These eleven rows are the whole rule (`MarkRule` in Core); the icon is the size that sits level with its text.
- Beside normal text an icon is 16 points, as before build 311. Before, about 32 places asked for another size and still got 16.
- On the iPhone an icon beside text grows with that text when the text size is made larger in the iPhone's settings.
- Icons inside buttons that have no words, in toolbars and bars, and in boxes of a fixed size (a kind's round badge, the two-state switch, the tiles on **New**) have a fixed size, 16 points in most places. They keep it when text is made larger, because their box does not grow.
- On the Map a chip's icon follows the zoom and is never smaller than 10 points.
- A rule test checks the size and the line weight of an icon.

### Which mark means what

One mark, one meaning. Before build 311 the ring, the four squares, the hourglass, the stopwatch, the bare dash and the bare cross each stood for more than one thing.

| Mark | Means | Before build 311 |
|------|-------|------------------|
| Ring | An open task; also the status Active and a choice not picked. "3 open" in the Weekly review. | Also Actions |
| Ticked list | Actions (iPhone tab), Actions (Mac sidebar) | The ring |
| Four squares | Areas | Also the Browse tab |
| Folder | Browse (iPhone tab) | Four squares |
| Calendar page | Calendar, a date, the weekly note (Create / Open weekly note) | Unchanged |
| Eye | Looked at; "N notes due for a look" | Unchanged |
| Upright day line with two blocks | Plan and Time blocks | A calendar page with a tiny clock, which looked like Calendar |
| Round arrows with a tick | Weekly review | A tick with lines, which looked like Snippets |
| Two pages, one behind the other | Templates | A page with a tiny gear, a blob at list size |
| Three small rings | More (the … on a note) | Three specks; now about twice as visible |
| Archive box with a small arrow going into it | Move to Archive (Mac note toolbar) | Two icons stacked, an arrow on a box, twice as tall as its neighbours |
| Hourglass | Waiting (the Waiting-for switch, "N waiting") | Unchanged |
| Plain clock face | A time of day on a task | The stopwatch |
| Dash in a ring | Dropped; reminders deleted | A bare dash |
| Cross in a ring | Missed, cancelled | A bare cross |
| Star | An aspiration. Nothing else. | Unchanged |
| Target | A goal with a date; the By goal view of Projects; the goal in a project row (build 344) | Unchanged |
| Flag | A project | Unchanged |
| Books | A resource | Unchanged |
| Sun | Today. The same drawing as the library's sun. | Its own drawing |

### The app icon

- Flat dark slate, no gradient and no transparency, with one white line drawing: a tick and three squares. They are the four PARA boxes, and the first one is done.
- Before build 311: a gradient with four coloured tiles, a gold frame, a white frame and a filled star.

### The icon picker

- **Icon…** on a project, an area, a goal, an aspiration or a resource offers only the 134 hand-drawn icons. Before build 311 it also offered about 305 of Apple's symbols.
- A note that already has an Apple symbol keeps it until it is changed. That is the one place a stock symbol is still drawn.
- The clear cross in the picker's search box is a hand-drawn mark.

### Left as it is

Apple's own back arrow, the small arrows at the end of a row, the fold triangles, the search field and the sidebar button stay Apple's. They belong to the system frame, not to PARAGON.

### Where the icons come from

- The shared icon package holds 221 drawings: 134 hand-drawn icons, 69 app marks and 18 control marks. Build 311 added 3 app marks (folder, person, clock) and 2 control marks.
- The central AMS Icon Library folder is built from that package and holds all 221, with the Day / Night sheet. Before build 311 it held 50. The Today sun and the parcel box are the very same drawings as the library's sun and box.
- A new icon is drawn in the same style in the AMS Icon Library (source `TemplateIcons.swift`), and the library is built again.
- No stock icons and no emoji. `LookRulesTests` fails on `systemImage:`, `Image(systemName:)` or an emoji in the source.

## 8. Reading width and the window

- On the Mac the note's header, the panels and the text stop at 680 points (`Theme.readingWidth`) and sit centred in the column. On a wide window the rest is calm margin.
- The sidebar column is at least 180 points wide, normally 200. The list column is 220 to 280 points; the Map list is 420 to 720.
- **Full width until a note is open (build 314, Mac).** A screen that is only a list (**Today**, **Weekly review**, **Actions**, **Search**, **Done**, **Deleted**, **Recent**, **Tags**, **Projects**, **Areas**, **Resources**, **Archive**, **Work**) fills the whole window width, with no empty "New…" panel beside it. When a note is open the list is a column 300 points wide (his to drag, 220 to 480) and the note sits beside it. **Inbox**, **Calendar**, **Plan**, **Templates**, **Snippets**, **Aspirations** and **Goals** always show their two parts side by side. The note's toolbar has a **Close** button (the hand-drawn cross, spoken name "Close note"); **Go › Close Note** is ⌃⌘↑. Closing the note returns the list to full width.
- **The sidebar groups (build 314, Mac).** Four groups in this order: **Do** (Inbox, Today, Plan, Actions), **Goals and PARA** (Aspirations, Goals, Projects, Areas, Resources, Archive; the long press that reveals Work is on this heading), **Look back** (Calendar, Weekly review, Map, Recent, Done, Deleted), **Tools** (Templates, Snippets, Tags). Each heading is a button with a small fold arrow; the folded state is remembered between launches. **Tools** starts folded. No **Search** row on the Mac (the iPad keeps it). Go menu: ⌘1 Inbox, ⌘2 Today, ⌘3 Plan, ⌘4 Actions, ⌘5 Aspirations.
- **One search field (build 314, Mac).** The toolbar search field is on every screen and opens Search with the typed words; ⇧⌘F focuses it. The per-list "Search notes" field is gone on the Mac. The iPad keeps its list fields.
- Window toolbar: the one Search field (build 314: on every screen) and Quick capture. Sync is not there since build 292. Since build 301 it is the clock ring at the foot of the sidebar (before, a pill with a coloured dot and "Synced at 15:05"): `SyncRingMark` (in PhoneRootView.swift, shared with the iPhone's `PhoneSyncButton`) is 22 points wide, with the hand-drawn sync mark in the middle; the ring is full just after a sync and empties over 2 hours; green under 1 hour, yellow after that or while waiting for iCloud, full red when the last sync had conflicts, grey empty before any sync; the mark turns while syncing. The short word beside it uses the sidebar's small text size and is the time ("10:55"), "Yesterday", a date ("2026-11-09"), "Syncing", "iCloud", "Not synced yet" or "N conflicts"; one press syncs, right-click or press and hold has the menu. The iPhone, since build 300, has the same ring on the sync button at the top right of every screen (and since build 301 a soft tap you can feel when a sync ends, a warning buzz after conflicts) (full just after a sync, emptying over two hours, green the first hour then yellow, full red for conflicts, grey empty when never synced) with a small word under it ("10:05", "Yesterday", "9 Nov", "Syncing", "iCloud", "Not yet", "2 conflicts"; REMOVED in build 383: the iPhone ring has no word under it on any tab, and a never-synced ring is orange instead of grey; the accessibility label still carries the words); press syncs, press and hold has the menu. On the Mac a page's own actions live in the window toolbar too, on two pages: **Time Blocks** (the day arrows with Today, + Block, Week, the calendar-blocks button) and the **Calendar**'s right-hand column (+ Block time, the Note / Schedule switch). The page keeps the day's name and summary. The iPhone and the iPad keep these buttons in the page. The **+** New note button stays over the list column. **Start** and **Close the day** stay in Today's date row, and **Show all** stays in the Goals header. They are placed where the owner put them.

- **Menu bar ring (build 303).** A second `MenuBarExtra` (`.menu` style) in the Mac menu bar, beside the quick-capture item. Its label, `MenuBarSyncLabel`, draws `SyncRingGlyph` (the model-free ring shared by the sidebar, the iPhone button and the menu bar) into an `NSImage` with `ImageRenderer`, redrawn every minute: 16 points, hand-drawn sync mark in the middle, same colours and rules as the sidebar ring (green under 1 hour, yellow after that or while waiting for iCloud, full red ring on conflicts, grey empty before any sync; it empties over 2 hours), with the short word beside it ("10:55", "Yesterday", "Syncing…") in the menu bar's own text. The menu, `MenuBarSyncMenu`: the sync line ("Synced at 10:55"), Sync now, Show me what would change…, Last sync report…, Sync settings…, Show PARAGON. Shown unless the switch "Show the sync ring in the menu bar" (Settings › Reminders sync, `@AppStorage showSyncMenuBarItem`, on by default) is off.
- **Menu bar ring, build 304.** The label text is `SyncRing.menuBarTitle(dueToday:word:)`, which puts `SyncRing.dueTodayBadge` in front of the word: nil for 0 (nothing shown), the number up to 99, "99+" over 99, for example "3 · 11:20". Test `testTheMenuBarShowsTodaysCountBesideTheRing`. The ring pictures are cached per mood and fill step (1/24), and the label refreshes with a 60-second `Timer` instead of `TimelineView`: a `TimelineView` (or a freshly rendered `NSImage`) in a `MenuBarExtra` label looped forever and the Mac app never opened in build 303.
- **Swipe to tick, build 304.** Task rows have `.swipeActions(edge: .leading, allowsFullSwipe: true)` with id `task.swipeDone.<title>`: a green "Done" with the hand-drawn `checkmark.circle.fill` mark, or, on a ticked task, a grey "Not done" with the `circle` mark. Both call the same toggle as the circle (so `Haptics.done()` on iPhone and iPad when ticking). Cancelled tasks have none.
- **Swipe to tomorrow, build 305 (iPhone and iPad).** Task rows in `List` rows have `.swipeActions(edge: .trailing, allowsFullSwipe: true)` with accessibility id `task.swipeTomorrow.<title>`. Since build 306 it calls `AppModel.moveTasks([ref], to: DateOnly.today().adding(days: 1), offersUndo: true, message: "Moved to tomorrow.")` (before: `setDueDate` and a plain flash), so the bottom banner carries an Undo button (see Swipe to tomorrow on Inbox lines, build 306). Not shown when the task is done or cancelled. Only in `List` rows (not in other layouts). The time of day and the repeat rule are kept by `setDueDate`. The Mac right-click date options are unchanged.
- **Swipe to tomorrow on Inbox lines, build 306.** Inbox lines have `.swipeActions(edge: .trailing, allowsFullSwipe: true)` with accessibility id `inbox.swipeTomorrow.<title>`: a "Tomorrow" button with the hand-drawn sunrise mark (the same mark as the Tomorrow button and the sunrise over Overdue), tinted with the evening colour (the same tint as `task.swipeTomorrow.<title>`). A full swipe runs it at once. Shown only on open lines (not ticked, not cancelled). It keeps the line's time of day.
- **Undo after a swipe to tomorrow, build 306.** `AppModel.moveTasks(_:to:offersUndo:message:)` gained an optional `message`; both swipes (`task.swipeTomorrow.<title>` and `inbox.swipeTomorrow.<title>`) call it with `offersUndo: true` and message "Moved to tomorrow.". The bottom flash banner shows the message with the Undo button, id `flash.undo`, the same Undo the Overdue "Move to today/tomorrow" buttons have used since build 277 (about eight seconds). Undo restores the task's old date, or no date if it had none; the time of day is never changed by the move, so Undo does not touch it. Undo writes back only if the task still has the date the swipe gave it (the same rule as Overdue undo); otherwise the task is left as it is.
- **Launch check, build 305.** `Tools/launch-check.sh` builds Debug for the iOS Simulator and for macOS, launches each with `-paragon-test-vault`, and after 20 s samples the CPU with `ps`. It fails if the process is gone or the CPU is above 30 %. The ship script runs it first, so a hanging build is never uploaded. Screen test `LaunchCheck.testTheAppSettlesAfterLaunch` launches the app, waits for the Today screen, then checks the app is still running after 10 s (runs on Apple's and GitHub's test runs).
- **Tap on ticking (build 303, iPhone and iPad only).** `Haptics.done()` (Theme.swift), a soft impact when a task is ticked done, never when unticked and never on the Mac.

## 9. iPhone

Browse has a large title that shrinks when you scroll. The long press that reveals Work is on the version line at the foot of Browse (on the Mac it is on the Goals and PARA heading in the sidebar). The tab bar icons are the hand-drawn marks: Today the sun, Plan the day line with two blocks, Actions the ticked list, Browse the folder (section 7; before build 311 Actions was the ring, Browse the four squares and Plan a calendar page with a tiny clock). Swipe actions on rows are as before. On the iPad the three columns are used.

Colour on the iPhone (build 310):

- **The chosen tab** wears the colour of its screen (the ink step): Today and Plan purple, Actions green, Inbox leaf green, Browse the purple of `Theme.fallbackTint`. Never Apple's blue.
- **A screen opened from Browse** wears its own part's colour for its links and buttons; Settings and anything with no part wear `Theme.fallbackTint`.
- **The number on the Inbox tab** is white on the Inbox's leaf green (the ground step), not Apple's red. Red means overdue or danger.
- **The page and the cards** follow the Mac's panel rule: the page is the canvas (#F3F5F8 by day, #15181C at night) and a card is the surface with its part's colour over it, 7 % by day on the Mac and the iPad, 20 % by day on the iPhone (since build 324; 12 % in builds 316 to 323), and 13 % at night (at night Today #302E40, Projects #263632, Goals #383629). Never white on Apple's grey, and never grey on pure black.
- **Every list screen opens with the band** (section 15).
- **Since build 312:** the round **+** button above the tab bar on Today, Actions and Inbox; the search field, the recent line and the gear at the top of Browse (section 18).

The picture opened big marks the words you searched for with tinted boxes (build 298): each box is the tint of the part the picture is in, a soft fill with a thin outline of the same colour, drawn over the words and moving with zoom. With no search there are no boxes.

## 10. The version

The version shows as "PARAGON 1.0 (315)" at the foot of the Mac sidebar and at the foot of Browse on the iPhone. Since build 315 it is also in **Settings › About**, as the first row, **Version**, with the value "1.0 (315)", on the iPhone, the iPad and the Mac (before, it was not in Settings). `AppVersion.text` builds it. The number must be the same as the newest entry of **What's new**; a test checks that.

## 11. Day and night

Each colour in section 2 has a day shade and a night shade. By day a panel is white with a light tint and no border. At night a panel is #1E2228 with a stronger tint (13 %) and a 1-point line. Both were drawn and checked. Whatever carries white words (the main button, the chosen sidebar row, the band) uses the deep day shade at night too, never the bright night shade: white on a bright night shade measures about 2 to 1 (section 2, "The steps of a colour").

## 12. Filters in Search

Since build 302 the filter boxes in Search are the same chips as on Actions (`FilterBox(chip: true)`) on the Mac, the iPad and the iPhone, in rows under the field, and the rows end above the results bar. Before build 302 the Mac used its own checkbox control (`Toggle` with the `.checkbox` style), look 1.0. On the iPhone each group is one row (build 281): the group's name at the left (Tasks, Kind of note, How the note stands, Tags) and its chips in a row that slides sideways. All four groups fit in the pane, which is up to 240 points tall (before 200, with wrapping chips and the last groups hidden). A result's line shows the words of a task, never the "- [ ] " marker.

The When / Mark / Tags filter on Actions (build 301, `FilterBox(chip: true)`, same on Mac and iPhone) is smaller: the row names are small grey capitals ("WHEN", "MARK", "TAGS"), not large green headings; each choice is a rounded chip, off = soft grey fill, ticked = filled in the screen's colour (green) with white words and a small tick. The box area no longer has a fixed 260-point height: it is only as tall as its boxes. Since build 302 Search uses the same chips: ticked = filled in the group's own colour, group names small grey capitals (`groupName(_:)` in SearchView), 5 points between chips on every device.

## 13. Two-state buttons and the Icon… button

- A two-state button is one that is on or off: Edit (the pencil), Note / Schedule, Month, Arrange, Hide finished, All of them. (The Waiting for list was one until build 311; since build 312 it is half of the switch "Actions | Waiting for", section 18.) The off state is a thin solid grey line. The on state is filled with a tint of the part's colour and has a stronger line. No dashed line (`StateToggle.border`; the Core test `testTheTwoStateButtonIsNotDashed` fails if `dash:` returns).
- The one dashed shape is the **Icon…** button while nothing is chosen: a dashed grey capsule, a placeholder that means to look like one.
- Once something is chosen, the **Icon…** button is the tile itself, 24 points, with a 1-point ring in the note's colour, 2 points outside it. Before it was a 22-point tile in a capsule with gaps at the round ends.
- On an aspiration or a goal with a date, a colour alone draws the goal's own mark (the star or the target) on the colour. Other notes draw the first letter of the name.

## 14. Checks for every new screen

- The text sizes come from the scale in section 1. No new size.
- The part's colour comes from section 2. No new colour.
- A panel, a row, an edit window and an empty screen follow sections 3 to 6. A row is one title and one second line, never a card.
- An edit sheet's first field has the focus when it opens on the Mac (section 5).
- The main button is the app's own filled button (`.main` or `.filled`), in colour, never `.borderedProminent`.
- Quiet words are `.soft` or `.faint`, never `.secondary` or `.tertiary`. No Apple blue: a screen with no part uses `Theme.fallbackTint`.
- White words sit only on the ground step; coloured words on the page use the ink step (section 2).
- Every date, week, month and time is written by `DayWords` (section 16). No screen formats a date itself.
- The words follow section 17: one name for each thing, the device's own words, and one style for a "nothing here" line.
- Icons are marks, never stock symbols or emoji. An icon takes its size from the text beside it and its line is never thinner than 1.3 points on the screen (section 7). A new meaning gets its own mark; no mark is used for two things.
- The screen looks right on the iPhone and the Mac, by day and by night, at a normal iPhone size.

## 15. The band

Since build 282 (look A, chosen on 9 November 2026 from `Work/look-1.1/design/premium.png`, column A of `premium.html`). Every screen opens with a band in its part's colour. It is the shared view `Band` (drawn by `BandStyle`) in `App/Paragon/Views/Look.swift`, the same on the Mac and the iPhone.

- **Fill by day.** A gradient from the part's day shade to the same colour at 80 % over white, towards the bottom right. Unchanged since build 282.
- **Fill at night (build 310).** A gradient from the ground step (the deep day shade) to 80 % of itself over black: Today #6B4EA8 → #563E86, Projects #2E7D5B → #256449, Goals #8F6E10 → #72580D. White words measure 4.5 to 10 to 1. Before, it was the bright night shade dimmed with 30 % black, a dusty colour (Today #6F5E94).
- **Map and Search on the iPhone (build 322).** The small words in the band of **Map** are "N projects in M areas" ("1 project", "1 area" when 1), and in **Search** "Notes, tasks and words". Before, both repeated the date. **Today** keeps the date.
- **iPhone list screens (build 310).** Every list screen (Inbox, Plan, Actions, Goals, Projects, Calendar, Weekly review and the others) opens with Today's slim one-row band in its part's colour, with a count or the date in white. Before, only Today and an open note had the band. **Build 383 removed it on the Inbox tab, build 384 on the Plan and Actions tabs (iPhone):** Inbox, Plan and Actions have the heading in the part's colour on the left of the top line, a small count capsule (Plan: blocks in today's plan; Actions: open actions), the sync mark on the right, no centred bar title and no band; Screens opened from Browse keep their own title and the band. **Build 385:** the **Today** tab also has the heading on the left of the top line (no count) with the sync mark on the right, no centred bar title and no big title; it keeps its own coloured band. The iPhone Inbox has no capture field row. Each project group heading in Actions has a chevron (up = open, down = folded). The tab bar shrinks on scroll down (iOS 26+).
- **Title.** The page title in white, at the page-title size (section 1).
- **Small words.** The date or the facts, at the label size (12 points on the Mac), white at 85 % opacity. On **Today** the date is "Thursday 2026-11-12". On the Mac it has a line of its own under the title and the buttons, the whole width of the band, one line, shrinking to 80 % before it is ever cut (since build 309; before, it sat beside the buttons and was cut to "Thursday, 12 No…"). On the iPhone it stays in the one row beside the three buttons. Its identifier is `today.band.date`.
- **Big number.** One per band: 34 points, bold, white (`Txt.bandNumber`; on the iPhone Apple's large title, bold). Today (since build 291) has no big number, only small round white buttons (build 304: the calendar button for today's note, then Start and Close the day). A project, area or resource note: "2 open tasks · 0 of 2 done". A goal's page: "40 %" with "of the way · Target 2027-08-15" under it.
- **Buttons.** **Start** and **Close the day** keep their place, in the band's top row, drawn as white circles. The icon on a white circle is always the ground step, by day and at night (build 310): the calendar #6B4EA8, the cup #B35300, the moon #6E3A86. Before, at night they were the bright night shades on white (2.0 to 2.7 to 1). Since build 304 `today.note` is an icon-only `HeaderActionButton` (`markName` "calendar", `onBand`), first in `dayButtons`, before `today.startDay` and `today.closeDay`: three same-size round buttons in one row beside the date. It used to be a worded button on its own second row; the band is one row shorter. Its help text says "Today's note" or "Create today's note". Since build 312 each of the three has a tiny word under it: **Note**, **Start**, **Close** (section 18).
- **Sidebar (Mac).** The chosen row is filled in the ground step of its part (the deep day shade: Projects #2E7D5B, Today #6B4EA8, Goals #8F6E10, Weekly review #4451B8; before build 395 #1E7F84), with white words and a white count, by day and at night (build 310). Before, at night it was the bright night shade with white words (2.2 to 1). The count on a row that is not chosen is soft grey.
- **Under the band.** Everything is as in builds 280 and 281: tinted panels, 17-point coloured headings, 8-point dots, pop-ups, text sizes, icons. Nothing moves, no function changes, and the part colours are unchanged.
- **For a new screen.** Open with a `Band`; never draw a title bar of your own and never pick a size or colour for it.

## 16. Dates and times

Since build 309 (review round 3, his decision). PARAGON writes a date one way everywhere. The one place in the code is `DayWords` in Core (`Core/Sources/ParagonCore/Model/DayWords.swift`). No screen builds its own date text. The data test is `DayWordsTests`.

| What | Form | Example | In the code |
|------|------|---------|-------------|
| A date, plain | year-month-day | 2026-11-12 | `DayWords.plain` |
| A date with its weekday | full English weekday, a space, the plain date, no comma | Thursday 2026-11-12 | `DayWords.withWeekday` |
| A weekday alone | full, or three letters where there is little room | Thursday, Thu | `DayWords.weekday`, `DayWords.shortWeekday` |
| A month alone | year-month | 2026-11 | `DayWords.month` |
| A week | the word Week and the ISO week number | Week 46 | `DayWords.week` |
| The name of a weekly note | week, a middle dot, the year | Week 46 · 2026 | `DayWords.weekAndYear` |
| The heading over a week's seven days | week, a middle dot, Monday – Sunday | Week 46 · 2026-11-09 – 2026-11-15 | `DayWords.weekSpan` |
| A time of day | 24 hours, two digits each | 14:30 | `DayWords.time` |
| A time with seconds (the reminder test lines, the diagnostics log) | 24 hours | 14:30:05 | `DayWords.time(_:seconds:)` |
| A date with a time | plain date, a space, the time | 2026-11-12 14:30 | `DayWords.plainWithTime` |

**The weekday form** is for the places where the day of the week helps you plan:

- the band on **Today**;
- the top line of **Close the day**, and tomorrow's date in **Close the day**;
- the day's heading in **Calendar** (day), each day's heading in **Calendar › Week**, the seven days at the top of a weekly note, and the day's title in **Plan**;
- a day's card and square in **Done** (after "Today" and "Yesterday");
- the name of a daily note, in the top bar and in every list (`Note.dailyTitle`, `Note.displayTitle`);
- the first line of the **Weekly review**;
- the due line in **Quick capture** ("Due Thursday 2026-11-12");
- "Next reminder: Saturday 2026-11-14 at 07:30" in Settings;
- a day in the list of Apple Calendar blocks (after "Today", "Tomorrow", "Yesterday");
- the Mac's hover text on a day in the month grid, and the spoken name of a day in **Calendar › Month**;
- the message when a day's worked time could not be written.

**The plain form** is for everything else: a target date ("Target 2027-08-15", "by 2027-08-15"), a deadline ("Due 2026-12-01"), a due date in a row's second line, the day a project or goal ended ("Done on 2026-10-21", "Ended 2026-10-20"), a follow-up date ("Follow up 2026-11-06"), the sync line for an earlier day ("Synced 2026-11-09 at 21:40") and the word beside the sync ring ("2026-11-09"), and with a time: a backup, **Last made**, the restore question and the widget status in Settings ("2026-11-12 14:30").

**Other rules.**

- **The month** form is the heading of the month grid and of **Calendar › Month**, and the months above the squares in **Done**.
- **The week** form is the first part of the grey line under the day in **Calendar** ("Week 46 · 3 due · 2 events"; before build 309, "v. 46"). Inside a sentence the week is lower case and unchanged: "Goal for week 45", "week 41".
- **Time** is always 24 hours, whatever the region of the device says: events, plan blocks, time blocks, the sync time, "written 14:30" in the widgets. The hours down the side of the day's schedule are "09:00", "10:00".
- **Always English, always the Gregorian calendar.** Nothing in `DayWords` reads the device's language or region. The seven letters over a month grid are fixed: M T W T F S S, Monday first.
- **Relative words stay** where they were: Today, Tomorrow, Yesterday, "in about 9 months", "11 days over", "Looked at 12 days ago", "waited 5 days".
- **Display only.** File names keep their forms (`20261112.md`, `2026-W46.md`, "Trip (conflict 2026-11-06 2040).md"). What is written into a note keeps its form: `>2026-11-12`, `>2026-11-12T14:30`, `@done(2026-11-12 14:30)`, `@since(2026-11-01)`, `ended:`, `reviewed:`. The heading written into a **new** daily note is unchanged (`Note.dailyHeading`, for example "# Thursday, 12 November 2026"), and so is the heading of a new weekly note (`WeekRef.title`, "# Week 46, 9 Nov – 15 Nov 2026"). These two still follow the region of the device, because they are the note's own text.

## 17. Words

Since build 309 (review round 3). The list of the app's own words is `Docs/Words.md`. These are the rules behind it.

- **Each device shows only its own words.** "Tap" and "Hold" on the iPhone and the iPad, "Click" and "Right-click" on the Mac. Never both in one sentence, and no "long-press" or "press and hold". The one place in the code is `DeviceWords` in Look.swift (`click`, `clickSmall`, `holdARow`, `holdSmall`). A keyboard shortcut such as ⇧⌘N is named only on the Mac.
- **One name for each thing.** **Plan** is the screen with the day on an hour ruler: the sidebar row, the window, the **Go** menu ("Plan…") and the iPhone tab. The lane inside it is **Time blocks**. The identifiers did not change (`sidebar.Time Blocks`, `browse.Time Blocks`, through `SidebarSection.key`). **New** is the screen that adds something (menu "New…"); its sixth button is **Inbox**.
- **Add and Save.** A button that adds one thing at once says **Add** (a tag, a work note, a person in Waiting for). A sheet with fields ends with **Save** (**New**, a new template, **Add this note**). **Close the day** ends with **Done**. Picking on Today ends with **Done** on its strip or the plan button. The app does not say Make or Create for adding. ("Make task" in the Inbox and "Make this the next action" on a task turn one thing into another, and keep their words.)
- **No code where plain words will do.** Settings shows no link. The examples in Search start with plain words, with the typed form under them, small and grey. The Snippets list shows each line through `Snippets.plainLook`: no tick box, no {{ }}, a question in round brackets, a filled-in date as a word ("Ask (who) to (what), tomorrow").
- **A label starts with a capital and says what it is.** "How long?", "Not synced" (since build 312; before, "Not synced yet"), "Changed today", "Not looked at yet", "Not planned yet", "No blocks yet", "Reminders list:".
- **One and many are both right.** "1 open item", "2 open items". A number is not said twice ("Done · 1 this year").
- **A "nothing here" line** follows section 6: label size, soft grey, no full stop.
- **Colour names** are written in plain lower-case words, the same everywhere: green, leaf green, pink, blue, gold, deeper gold, purple, indigo, orange, lilac, slate blue, grey, red. The Inbox is "leaf green", never "amber" (build 310).
- **Every picture button has a spoken name** (`accessibilityLabel`), the same words as its hover text on the Mac.

## 18. Captions, the round + button and the recent line

Since build 312 (review round 6, "iPhone flow").

- **A tiny caption under a picture-only pill on the band.** The three white pills in the band on **Today** keep their icons and places. Each has one word under it: **Note**, **Start**, **Close**. The word is caption2 on the iPhone and 10 points on the Mac, white at 85 %, like the band's small words. The band is about 13 points taller. The spoken name stays the full name.
- **A word beside a toolbar picture (Mac).** **Move to Archive** in the note toolbar keeps its drawing (the archive box with the arrow) and has the word **Archive** beside it, 11 points, medium. The iPad keeps the drawing alone.
- **The round + button (iPhone).** One round button, 54 points, at the bottom right, just above the tab bar: a white hand-drawn plus on the Inbox's leaf green, with a soft shadow. Never grey. It is on Today, Actions and Inbox, not on Plan or Browse, and on those three tabs there is no **+** at the top left (Plan keeps its own). It hides while the keyboard is up. A list scrolls its last row clear of it. It is only on a tab's first page, never over an open note.
- **The capture sheet (iPhone).** One **Cancel** at the top left and one **Save** at the top right, in the full Inbox colour. **Save** is never grey; with nothing written it shows "Write something first" at the top for 2.5 seconds.
- **The round search button (iPhone, build 393).** Four tabs and Apple's round search button beside them; the button is Browse and wears the hand-drawn magnifier, not the folder. Never a sixth place in the bar.
- **Search on top of Browse (iPhone).** The first thing on Browse, above "Goals and PARA", is a button in the shape of a field: a magnifier and the words "Search or jump to…" (build 393; before, "Search notes"). It opens the Jump page with the keyboard up; its last row opens the Search screen. No iPhone note list has its own pull-down search field.
- **The recent line (iPhone).** Under that field: one line of up to 5 capsules, the notes opened last, newest first. It slides sideways. Each capsule has its part's mark and colour and the note's name (a daily note shows its date). With no recent notes the line is not drawn.
- **The gear (iPhone).** At the top right of Browse; it opens Settings. Its spoken name is "Settings and Help".
- **Settings on the iPad (since build 323).** A gear (`sidebar.gear`) at the top left of the sidebar, beside the name PARAGON, and a last row named Settings (`sidebar.settings`, the gear mark, 16 points) under Tools and above the version line. Both open Settings. The sync ring still opens it at the sync part.
- **A switch with names, not two icons.** Actions has one row: the switch "Actions 3 | Waiting for" with the counts inside it, and a button with the word **Filter** (on the Actions half only). On the iPhone the words of the chosen half are in the Actions colour. A second line (the ticked boxes, "2 of 5", **Clear**) is drawn only while a box is ticked.
- **A part that is done has a tick.** In the Weekly review a part with nothing left has the hand-drawn tick after its heading. A paragraph of explanation that folds away (picking on Today, Close the day) leaves a small hand-drawn info mark, spoken name "What to do here".
- **The sync words.** "Not synced", "Synced just now", "Synced 5 min ago", "Synced 3 h ago", "Synced 2026-11-09". The ring in the Mac menu bar keeps its short words.

## 19. Projects: four views (builds 344 and 345)

- **The switch.** A segmented switch at the top of the Projects page with four parts, each a hand-drawn mark and a word: **By goal** (the goal target), **List** (three rows), **Board** (three columns), **Cards** (two cards, each with a line; never four squares, which is an area). The chosen part is full project green with white words; the other parts are plain. On the Mac it sits in the top bar; the shortcuts are Command-Option-1 to 4. On the iPhone it is a strip under the title.
- **Memory.** The last view is stored on each device separately (not in the vault, not synced). Mac and iPhone can differ.
- **By goal.** The grouped page of section 3, unchanged except for the row changes below.
- **List.** Running and on-hold projects, one line each. Columns: Project, Goal, State, Next, Deadline. Default sort, "needs a look first": rank 0 a running project with a late date (an overdue task, a passed deadline, or a deadline after its goal's date); rank 1 running, no next action; rank 2 running, with a next action; rank 3 on hold. Inside a rank: the soonest deadline first (no deadline last), then the project's own `order:`. A click on a column heading sorts by it; a second click turns the order round. A click on a line opens the project; right-click gives the menu of **By goal**. Done, missed and dropped projects are not listed.
- **Board.** Four columns side by side: Needs a look, Running, On hold, Done. Needs a look = running projects with a late date, the same rule as the orange "needs a look" count above the list. Running and On hold hold the other projects of that state. A drag of a card onto Running, On hold or Done sets the state; Done also writes `ended:` with today's date, as **Mark done** does. Needs a look takes no drop: a project is there by its dates only. Missed and dropped projects are not shown.
- **Cards.** A grid of larger boxes, one for each running or on-hold project: its icon, its name, a progress bar with "5 of 8", its deadline with the days left (red when it has passed on a running project), and the goal it serves. A click opens the project.
- **Next-action button (List, build 345).** Above the column headings, a small capsule in the label font. Its mark is the dashed ring (`circle.dashed`), 11 pt, the same mark as "No next action" in a row. Text: "5 need a next action" (the number is the running projects with no next task: all finished, all waiting, or no tasks). Off: project green words on a light green fill. On: full project green fill, white words, text "Showing 5 that need a next action · Show all". It is hidden when the number is 0. On hold projects are never counted. The state is not stored: the List opens with it off.
- **Hover bars (Board, build 345).** With a pointer (Mac, iPad with a pointer) a card resting under the pointer shows `WeekBars` (height 12, bar width 4) under its words and the label "Finished in 8 weeks: N"; a project with no dated finished task shows "Nothing finished in 8 weeks". They appear and go with a 0.15 s fade. No pointer (iPhone): nothing is shown and the cards look as in build 344.
- **Marks in a project row.** Each part of the second line has a small hand-drawn mark before it, drawn inside the text so the line still shortens with "…": tasks count = ticked list (`checklist`); next task = ring (`square`); "All N finished" = ticked ring (`checkmark.square.fill`); "No next action" / "No tasks yet" = dashed ring (`circle.dashed`); all waiting = hourglass; time of the next task = plain clock; its date = calendar; project deadline = pennant (`deadline`); overdue or due after its goal = warning triangle; goal = target; "Ended …" = flag on a finish line. Mark size 10.5 points on the Mac, 12 on the iPhone. Every mark keeps the one meaning the table in section 7 gives it.
- **Row height.** Before: a row with a 30-point coloured icon square was taller than a row with a dot, because the square hung above the name. Now: every row has the same height.
- **Reading width.** On a wide window a project row stops at 680 points (`Theme.readingWidth`, section 8), so "On hold" and the 8-week bars sit a short way from the words, still stacked as before. Before, they sat at the far right edge of the window.


## 20. Alignment rules (build 346)

- **A mark beside words** (an `HStack` lined up on `.firstTextBaseline`) puts its centre on the middle of the capital letters of the first line: `alignmentGuide(.firstTextBaseline) { center + capHeight / 2 }`. `MarkImage` does this by itself, for its text style (`MarkRule.TextStyle.capMiddle`); `.centredOnFirstLine()` (body) and `.centredOnFirstLine(size:)` do it for any other view (`FirstLine`, Look.swift). A row that sets its own guide outside still wins. Used on: the task tick (`TaskRow`), the group heading's chevron and badge (17 pt), the goal badges on Goals, the project dot, the calendar event dot, the start screen's two marks.
- **Project rows**: the tile column is 30 points wide for an icon and for the dot alike (`ProjectRow`); the dot is centred on the name's line, the 30-point square keeps its top on the name's top. The List view's mark column is 18 points (`SmallProjectMark`), and the "Project" heading is inset 25 points so it starts over the names.
- **A heading that starts with an emoji** is drawn as the emoji and the words side by side (Core `LeadingEmoji`), so a second line starts under the first word.
- **`Theme.rowEdge` = 16**: where a list's rows start; the bars above lists (Actions switch, Inbox capture line, Plan tray rows) use it.
- **The note's "Settings block" fold** is inset `Theme.gutter + Theme.panelPad`, under the card arrows.
- **Project panel chips**: the status chip uses `Txt.value` like its neighbours, so every chip is one height.
- **Start screen**: weekday (`Txt.sectionTitle`, white), date (`Txt.value`, monospaced digits, quiet grey), 18 points, then a leading-aligned block of two rows (mark 18 pt white, 10 points, words `Txt.value` quiet grey, 8 points apart), centred as a block. No hint, no version.
- **Calendar event button**: `arrow.up.right` in the text colour on the page ground (`PlatformColor.systemBackgroundColour`) with a 0.5-point edge; the event dot keeps the calendar colour with a 0.5-point edge at 30 % text colour.

## 21. What is next? card (build 347)

- **Card.** Centred on the screen, maximum width 340, corner radius 18, page ground colour, 16-point padding. Same on iPhone, iPad and Mac.
- **Dim layer.** Black 35 % (iPhone, iPad) / 25 % (Mac). A tap on it is **Not now**.
- **Heading.** "What is next?" in `Txt.sectionTitle`. Under it the "for" line: "for" in `Txt.label` soft, then the goal's (or aspiration's) name semibold in `ChainTint` gold.
- **Tiles.** Side by side, 8 points apart, corner radius 14, fill = the tint at 14 %. Each has a mark, 18 pt white, in a 36-point full-colour circle; the title in `Txt.listTitle` in the tint's ink; small words in `Txt.listSecond`. Left: "New project", project green, flag mark, "keep going". Right: "Goal reached", gold, goal target mark, "mark it done". With one tile only (no "Goal reached"), it fills the whole width. For an aspiration the one tile is "New goal", gold, goal target mark, "keep going".
- **Not now.** A plain text button under the tiles, `Txt.value` soft; keyboard shortcut Escape.
- **Motion.** Appears with a 0.2 s fade and a scale from 0.96.
- **Identifiers.** `whatnext.card`, `whatnext.add`, `whatnext.done`, `whatnext.notNow`.

## 22. Navigation and clarity (build 393)

Rules a later builder must keep.
- **One name per screen.** The list of open tasks is **Actions** everywhere, never "All actions". **Plan** is the day screen; **Time blocks** is only its lane. The group that held Calendar and Weekly review on the iPhone is **Look back**, not "Plan".
- **A ring means sync only.** The one ring is the sync ring. A One-thing button is the figure 1 alone. A chosen icon sits on a soft filled square in the note's colour, not in a ring.
- **A dot means a part's colour only.** A project with no icon shows the project flag in its status colour, not a dot.
- **Orange means "needs a look" only.** Nothing else is orange, not an important mark, not a cancelled count.
- **Band words and page titles start 16 points in**, on iPhone, iPad and Mac (the band was 20). The **Plan** day header starts 42 points in, where the lanes' words start.
- **Tiles are equal in size, full colour, never teal.** The 14 tiles of Settings and the 6 tiles of **Goals and PARA** on the iPhone follow this; each has a white mark and its part's colour.
- **A door on the start screen has a chevron** at its end. A line without a chevron is not a door.
- **Chips, not dots, on the weekly review strip.** Ten numbered rounded squares; filled in the review colour with a white figure = nothing left; bold figure = where you are.
- **A path line**: names above the note are buttons in their colour, the note's own name is plain, "›" is faint, at most 4 names.
- **A faint underline under words on a band** marks a button. **Show** is a second capsule after **Undo**.
- **Grey keys in the Mac sidebar** are faint grey before the count, white at 65 % on the chosen row, and give way to the name.

- **No + (New) in the top bar (since build 396).** Where did it go?, Weekly review, Done, Deleted and Recent (`SidebarSection.withoutNewButton`; two of them since build 395). Command-N and the iPhone round + still make a note.
