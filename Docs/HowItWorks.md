# How PARAGON works

PARAGON is a plain-text project and life management app. Everything you write is a markdown file in a folder you own. The app reads and writes those files; Apple Reminders and Apple Calendar stay in sync with them.

Every heading below opens and closes, so this page is a contents list you drill into rather than a wall of text. The box at the top searches it: type a word and only the parts that mention it are shown, already opened.

If a word is unclear, **Words in PARAGON** explains each of the app's own words in one or two sentences. On the Mac it is in the **Help** menu, and at the top of this window. On the iPhone it is in **Settings**, under **Help**.

Throughout: **right-click** on the Mac is **hold** (a long press) on the iPhone. Where this page says one, the other works on the other device. The app itself shows only the words of the device you use (since build 309): **Tap** and **Hold** on the iPhone and the iPad, **Click** and **Right-click** on the Mac.

## The start screen

At every fresh start, PARAGON shows a calm start screen first, on the iPhone, the iPad and the Mac (since build 329). It has the dark slate ground of the app icon, the same by day and by night, with the icon's white drawing, the name **PARAGON**, the weekday on its own line and the date under it, and then two lines, each with its mark: the calendar mark with what is due today ("Nothing due today" or "3 due today"), and the Inbox tray with the Inbox ("Inbox empty" or "1 in the Inbox"). Since build 346 there are no words at the foot: tap it, click it or press any key to start.

- **It waits for you.** It does not go away by itself. On the iPhone and the iPad, tap it. On the Mac, click it or press any key.
- **What is waiting.** One line such as "3 due today · 1 in the Inbox". **Due today** counts open tasks due today or earlier, deadlines included, the archive left out: the same number as the **Today** row. The Inbox number is the open tasks in the Inbox note. A zero is said in words: "Nothing due today", "Inbox empty". The numbers appear as soon as your notes have opened; until then only the day shows.
- **It never blocks a place you asked for.** When PARAGON is opened from a widget line or number, a note link, a Siri or Shortcuts action (**Open Today**, **Start the Day**, **Close the day**), one of PARAGON's reminders, or a note pressed in the iPhone's own search, you go straight there and the start screen is not shown. Coming back to PARAGON from another app does not show it again.
- **While your notes open.** One quiet line shows: "Opening your notes…". The welcome page, with the text about choosing a folder, shows only when there really is no notes folder.

**Doors and a news line (since build 393).**
- **Two doors.** The line with what is due ("3 due today") goes to **Today**; the **Inbox** line goes to the **Inbox**. Each ends with a small chevron. Before, the whole screen only went in. A tap anywhere else, and any key on the Mac, still just goes in.
- **New in build 394 — tap to read.** After an update, one coral line with a chevron shows under the two waiting lines. A press opens **What's new**: on the Mac the Help window on that page; on the iPhone and iPad a sheet with **Done**. The line is then gone. Since build 394 it stays until you tap it (before: it went by itself after 3 starts). It never shows on a first install.
- Not seen yet: the doors and the line on a real iPhone.

## The idea

- **Goals** say what you want in life. They sit above everything else.
- **Projects** are things with an end: a race, a move, a report. Each one should serve a goal.
- **Areas** are things you keep up over time: health, home, a client. They also serve goals. An area can sit under another one as a **sub-area** — Mobility under Health, say, or Yoga, Pliability and Stretching under Mobility. Right-click an area (long-press on the phone) › **Part of** to put it under another, or to take it back out. Areas nest one level, no deeper, so the list stays a list.
- **Resources** are reference material: articles, checklists, ideas.
- **Archive** is where finished projects and closed areas go. They stay searchable.
- **Inbox** catches everything you have not sorted yet. It has a screen of its own; see **The Inbox** below.

That is PARA with a Goals layer on top. Every note answers "what does this serve?".

## How PARAGON looks

Every part of PARAGON has one colour, and the colour means the same thing everywhere. **Projects** and **Actions** are green. **Areas** and **Tags** are pink. **Resources**, **Recent**, **Templates** and **Search** are blue. **Archive**, **Deleted** and **Work** are grey. **Goals** and the **Map** are gold, and **Aspirations** a deeper gold. **Inbox**, **Snippets** and **Quick capture** are leaf green (since build 310; before, amber, which looked like the orange in **Plan**). **Today**, **Calendar**, **Plan** and the daily and weekly notes are purple. **Weekly review** and **Done** are indigo (since build 395; before, teal, which broke your rule of no teal). Blocks in **Plan** and the focus timer are copper brown (since build 365; before, orange). **Start** (picking on **Today**) and the Start the day colours are morning coral (since build 365; before, orange). **Close the day** is lilac. Orange now means only "needs a look". Red is only for things that are overdue or will be deleted. The colour shows in the icon in the sidebar, in the headings, in the main button, in the small dot at the left of a list row, and in the links of a note of that part. Day and night each have their own shade: a deep one by day and a bright one at night. Some parts share a colour on purpose, as listed here; they are families. Anything that belongs to no part, such as **Browse** and **Settings** on the iPhone or **Set** in the date window, is purple, the colour of **Today**. PARAGON does not use Apple's blue (since build 310).

Every screen opens with a band in its part's colour (new in build 282). It is a soft gradient, from the part's colour to a slightly deeper shade of the same colour towards the bottom right. On it are the title in white, the date or the facts in small white words, and one big number, 34 points, bold. Since build 385 the iPhone **Today** tab has its heading on the left of the top line with the sync mark (no centred title, no big title), and keeps this band. Since build 291 **Today** has no big number: it carries three small round buttons (today's note, **Start**, **Close the day**). A project, an area or a resource says, for example, "2 open tasks · 0 of 2 done". A goal's page says "40 %" with "of the way · Target 2027-08-15" under it. The band is the same on the Mac and the iPhone. By day it runs from the part's day colour to an end that is 18 % deeper (since build 316; before, to a slightly lighter end), so the white words are easy to read along the whole band. At night (since build 310) it is the deep day colour, running to a darker end, so the white words are easy to read; before, it was a dull, dusty colour at night. On **Today** the band's top row holds three small white circles: today's note, **Start** and **Close the day**. Their icons are in the deep day colour, by day and at night. On the iPhone every list screen (**Goals**, **Projects**, **Calendar**, **Weekly review** and the others) opened with the same slim one-row band as **Today** (since build 310); since build 383 the **Inbox** tab, and since build 384 the **Plan** and **Actions** tabs, have no band (the same screens opened from **Browse** keep it): see "The top line of Plan and Actions". Since build 322 the band on **Map** says, for example, "12 projects in 5 areas", and on **Search** it says "Notes, tasks and words". Before, both said only the date. **Today** keeps the date. On the Mac, the row you have chosen in the sidebar is filled in its part's deep day colour, with white words and a white count, by day and at night. Everything under the band is as before: the tinted panels, the 17-point coloured headings, the dots, the pop-ups, the text sizes and the icons. Nothing has moved and no function has changed.

Information sits in panels. A panel is white by day and dark grey at night, with a light tint of its part's colour over it (7 % by day, 13 % at night). At night it also has a thin line round it. Since build 310 the iPhone follows the same rule: the page is a very light grey by day and a soft dark grey at night, never pure black, and each card carries the tint of its part. The note's facts, its **Tasks** and its **Linked notes** are panels. Where you can change something, you see a bordered pop-up or a bordered button. Where you cannot, you see plain words. The main button of a screen is always in colour: it is filled in the deep day colour of its part, with white words, the same by day and at night. Since build 310 this is PARAGON's own button, so on the Mac it no longer turns grey when the window is behind another window. When it cannot be used yet, the fill is pale and its word is written in the part's colour, so you can still read it. Headings are in the colour of their part, not in grey capitals. Helper sentences, the second line of a row and small labels are in a soft grey that is easy to read (since build 310, darker by day than Apple's grey). The quietest words, such as the hours down the side of **Plan** and **Calendar**, are one step lighter than that and can still be read.

There is one set of text sizes. On the Mac the page title is 26 points (white, in the band at the top of the screen). The one big number in a band is 34 points, bold. A heading is 17 points, in the colour of its part. Text is 15 points and small labels are 12 points. Lists use 13 points, with 11 points for the one quiet second line of a row. The note editor uses 15 points for text, its headings step from 22 to 18 to 15 points, and code is 14 points. Edit and Read show the note at the same size. The header, the panels and the text of a note stop at 680 points wide and sit in the middle, so lines are easy to follow on a big screen. On the iPhone the text uses Apple's own styles, so it grows and shrinks with the text size you set in the iPhone's settings. Every icon is a hand-drawn mark in one line weight, in the app, the widgets and the share sheet. Since build 311 an icon takes its size from the text beside it: 16 points beside normal text, 12 points beside small text, 32 points beside the largest title. A small icon keeps a line of 1.3 points and never gets thinner. On the iPhone the icons beside text grow with it when you make text larger in the iPhone's settings; icons inside buttons that have no words, in the bars and in boxes of a fixed size keep their size. Each icon means one thing (since build 311): the ring is an open task (and also the status **Active** and a choice not picked), the ticked list is **Actions**, the four squares are **Areas**, the folder is **Browse**, the day line with two blocks is **Plan** and **Time blocks**, the round arrows with a tick are the **Weekly review**, the two pages are **Templates**, the hourglass is waiting, a plain clock face is a time of day on a task, a dash in a ring is **Dropped** or reminders deleted, and a cross in a ring is missed or cancelled. Apple's own back arrow, the small arrows at the end of a row, the fold triangles, the search field and the sidebar button are left as they are: they belong to the frame the iPhone and the Mac draw. An Apple symbol you chose for a note before build 311 stays until you change it (see **Your own icon**). On the Mac, **Search** is the one field in the toolbar at the top of the window, on every screen (since build 314 there is no **Search** row in the sidebar and no search field in the lists) (since build 299 there is no separate **Quick capture** button there; **New** does it; the screen was called New note before build 301) (Sync is the small clock ring with a word at the foot of the sidebar; a pill from build 292, a ring since build 301), and the **+** **New** button stays over the list column. On **Plan** and on the **Calendar**'s right-hand column, the page's own buttons are in that toolbar too: the day arrows with **Today**, **+ Block**, **Week** and the calendar-blocks button; **+ Block time** and the **Note** / **Schedule** switch. On the iPhone and the iPad they stay in the page. **Start** and **Close the day** stay in Today's top row, now as white circles in the band, and **Show all** stays in the Goals header. The version shows in **Settings › About** on every device (since build 315, as **Version**, for example 1.0 (316)), at the foot of the Mac sidebar and at the foot of **Browse** on the iPhone, as PARAGON 1.0 (315).

**An empty screen shows a way forward** (since build 315). Under the icon and the title is one small button in the part's colour, such as **Make a line wait…**, **Capture something…**, **New goal…** or **Open today's note**. A screen that fills by itself (**Deleted**, **Archive**, **Recent**, **Tags**, **Snippets**) has one short grey line that says how something gets there, like "A note you delete is kept here for 30 days". Before build 315 an empty list was an icon and one title. (On the iPhone Inbox, since build 385, this button is the only **Capture something…** left; the field is gone.)

A row in a list is a coloured dot (or the note's own icon), one title, and at most one quiet second line, for example "0 of 2 · Due in 12 d". That goes for every list, the **Projects** list included, and for the rows in **Goals** and **Aspirations**. In a list that mixes parts (**Search**, **Recent**, **Done** and the **Map**), the row shows the small icon of its part in place of the dot (since build 310), so you can tell the parts apart without the colour. A status such as Paused or Someday is a small capsule at the right. By day the words in a capsule are a deeper shade of its colour, so the smallest words are easy to read. An empty screen shows the part's icon in a soft circle of the part's colour, above one calm title (since build 291 the explaining sentence is gone; a warning such as "Still coming from iCloud" keeps its sentence). Counts beside headings, for example "Calendar 1", are small capsules in the heading's colour. The old text continues: the explanation in small grey, and a quiet bordered button where there is one.
**Dates and times (since build 309).** PARAGON writes every date one way.

- A date is **2026-11-12**: year, month, day.
- Where the weekday helps, it comes first: **Thursday 2026-11-12**. You see this form on **Today**, in **Close the day**, on a day's heading in **Calendar**, **Calendar › Week** and **Plan**, on a day's card in **Done**, as the name of a daily note, in the due line of **Quick capture**, and in the next reminder in Settings.
- All other dates are plain: a target date, a deadline, a due date on a row, the day a project ended, a follow-up date, a backup, the sync line.
- A month alone is **2026-11**. A week is **Week 46**.
- A time is always 24 hours: **14:30**. It does not follow the region of your device.
- The weekday is always English, in full (**Thursday**) or short (**Thu**) where there is little room.
- **Today**, **Tomorrow** and **Yesterday** stay words where PARAGON used them before.
- This is only how PARAGON shows a date. Your files keep their names (`20261112.md`, `2026-W46.md`), and nothing inside a note is changed. The heading PARAGON writes into a new daily note is as before, for example "# Thursday, 12 November 2026", and into a new weekly note "# Week 46, 9 Nov – 15 Nov 2026".

**One name for each thing (since build 309).** The screen with your day on an hour ruler is **Plan** everywhere; the lane inside it is **Time blocks**. The screen that adds something is **New**, and its sixth button is **Inbox**. A button that adds one thing at once says **Add**. A screen with fields to fill in ends with **Save**. A line that says nothing is there, such as "No events" or "Nothing due today", is always small and grey, with no full stop.

**VoiceOver and text size (since build 309).** Every picture button has a name that VoiceOver reads, also **Previous day** and **Next day** in the Calendar, **Delete this one for good** in **Deleted**, **Open in Calendar** on an event, and **What you can write in a capture** in Quick capture. The text in the widgets follows your text size. Since build 311 the icons beside text do too: on the iPhone they grow when you make text larger. Icons in buttons without words, in the bars and in fixed boxes keep their size.

**Orange means one thing (since build 365).** Before, orange meant four things: needs a look, plan time blocks, the focus timer and the morning. Now orange means only "needs a look" (warning words, a late date, a line that says something is still coming from iCloud). Plan blocks and the focus timer are **copper brown**: by day #8E4B2A (before #C05E0C), at night #E0946A (before #F2A45C). The morning (the **Start** button on **Today** and the Start the day colours) is **morning coral**: by day #C8553D (before #D4640A), at night #F08A74 (before #FFA23A). One colour set moves everything that belongs to it: the plan blocks and their capsules in **Plan**, the **Today's plan** widget, the focus bar, the **Now** line on **Today**, the Mac's menu bar, the Lock Screen and the Dynamic Island. White words on copper brown by day read 6.6 to 1, dark words at night 8.6 to 1; on coral 4.4 to 1 by day (the app makes small words deeper by its own rule) and 8.6 to 1 at night. Warnings stay orange, #B35300 by day and #FFA23A at night, as in build 316. Nothing here was seen on a screen before it shipped.

**Colours by day (since build 316).** Three things were made easier to read by day. Warning words in orange are a darker orange, #B35300 (before, Apple's orange #FF9500, which was too pale on white); at night they are #FFA23A, as bright as before. The small words on a band are full white. On the iPhone, a card carries 12 % of its part's colour by day (before 7 %), so you can tell a card from the page; in **Settings** and **Today** a card is #EDEAF5 on the page #F3F5F8. Since build 324 the card on the iPhone carries 20 % by day (before 12 %); in **Settings** and **Today** it is now #E1DCEE on the page #F3F5F8 (before #EDEAF5). The night colours, and the cards on the Mac and the iPad, are unchanged. The exact values are in **Exact details (build 316)**.

**Buttons on a Mac sheet (since build 322).** **Cancel**, **Stop**, **Close** and **Not now** beside the coloured main button are drawn by PARAGON, on 9 sheets: a soft grey fill, the same shape and height as the main button. The outline that shows where the keyboard is now sits exactly round the button. Before, it was wider than Apple's grey button (on **Stop** the grey filled about 80 % of it). The touch shape of the main button also has the same corners as its fill. The iPhone and the iPad are unchanged.

## The colour of PARAGON

Every part of PARAGON has its own colour, so you know where you are without reading (see **How PARAGON looks**). Orange means one thing: look at this. Red is only for danger: something late or about to be deleted. One colour belongs to no part, and that is coral. You chose it on 7 December 2026, as the happy colour of PARAGON itself, from coral, pink, sky blue and sunshine. You see it in two small icons in the Mac menu bar, on the start screen under the name PARAGON, in the empty Inbox and on the Version line in Settings. It is kept rare on purpose, because a colour that is everywhere means nothing. When you see coral, PARAGON itself is speaking.

### The sidebar's colours
Each group in the Mac and iPad sidebar has a colour: Do is PARAGON coral, Goals and PARA gold, Look back indigo (since build 395; before, teal), Tools grey. The heading and a very soft panel behind the rows use it. Each icon has a small tile and each count a pill, both in the colour of that row's own part. The chosen row is filled deep, with a short white strip at its left edge.

## Signs in this app

- **"5 of 8" behind a small green bar (since build 424)** — how many of a project's tasks are finished. ONE count on every screen: the tasks at the top level of the note; steps under a task, tasks called off, repeating tasks, someday tasks and milestones are left out. "3 open" is the same count. A green bar always means "tasks finished".
- **Orange capsule "Stalled 16 days" (since build 424)** — a running project in which no task was finished for that many days (from 14 on; from the day it was made when nothing was ever ticked; when a ticked task says no day, from the later of the last dated tick and the day the note was last changed). On Today, in the four views of Projects, on an area's page and in the weekly review. It is one kind of "needs a look", so it is orange. Nothing rings for it.
- **Pennant with "Deadline in 11 days" (since build 424)** — a project's date, in these words on every screen: "Deadline today", "Deadline in 11 days", "Deadline 4 days over". Before, the note list said "Due in 11 d", the Map "due 2027-01-09", the project's page "Due 2027-01-09" behind a calendar, an area's page a finish flag.
- **Late is orange (since build 424)** — a date that has passed is orange on every screen: a task's date and deadline, Today's **Overdue** heading, Waiting for, the Calendar's month grid, Goals, Projects, an area's page, the Inbox, the note list, the weekly review and the widgets. Before: red on task dates, lilac on Today's Overdue, orange on project rows. **Late means passed**, for a task and a project alike: on the day itself nothing is orange yet ("Due today", "Deadline today" stay grey); from the next day on it is. A task's deadline pennant is grey up to and on its day and orange after it (before: red from the start).
- **Copper timer mark with "Start the clock" (since build 424)** — starts the focus clock, on every screen. Before, the button on a project's or area's page had a play triangle in the note's colour. The weekly time bar under "Time spent" is copper too (before: the note's colour).
- **Five marks, each with one meaning (since build 424)**:
  - **Stopwatch (the timer mark, copper)** = the focus clock: Start the clock, the timer bar, the time it counted, the weekly time goal. Nothing else.
  - **Clock face** = a time of day: a task's time ("09:00"), **Schedule** in a day's note, **Reminders each day** in Settings. It no longer stands before how long a task takes; that is plain words now ("45 min").
  - **Hourglass** = waiting for someone: the **Waiting for** list and "All 3 open tasks are waiting for others". **How long** on a task's menu is plain words now (it had the hourglass too).
  - **Warning triangle** = needs a look. With a number it reads **"2 overdue"**, in the late colour, and it is the only mark of "overdue": on Today's project rows, in Projects, on an area's page (before: a ringed exclamation mark), in the weekly review (before: a clock with an exclamation mark) and in the widgets (before: by mistake the project's flag).
  - **"Due after its goal"** is plain orange words (it had the triangle too, beside "2 overdue").
- **"N running" (since build 424)** — a project is running when it is active: not on hold, not over, not archived. One rule for Today's **Projects** heading, the band under **Projects** on the iPhone ("3 running · 1 on hold"; before, "4 running" counted the ones on hold too), the rows' colours, Stalled and "No next action". The Board's column **Running** holds the running projects that need no look; the others stand beside it in **Needs a look**.
- **"No tasks yet" and "No next action" (since build 424)** — "No tasks yet" only when the note has no task line at all. A project whose lines are all for someday, steps, milestones or called off says "No next action". The same words on Today, in the List, the Cards, By goal and an area's page.
- **A bell with a time (since build 423)** — after a task's date on its row ("09:00", or "Tue 12 Jan 09:00" when it rings on another day), under a project's deadline ("Alarm Mon 25 Jan and Sun 31 Jan, 09:00"): **Apple Reminders rings for this.** It is drawn only from what Reminders gave back at the last sync and only while the time is still to come. Grey, like the other facts of a row. The bell means nothing else anywhere in the app.
- **"No alarm yet" (since build 423)** — grey words without a bell, in the bell's place: a task with a date (or a project with a deadline) that has no alarm in Reminders yet. The date window says why in a sentence.
- **Five small marks in the Material panel (since build 421)** — what kind of thing a line is: **a middle with four branches** = a mind map, **a paper clip** = a file or scan, **a window with a play triangle** = a web page or video, **an envelope** = a mail, **the arrow up and to the right** = anything else: it opens another app, as everywhere. All in the project's green. A tap on the line opens it.
- **Full-colour "Add" capsule at the end of a project row (since build 421)** — in the share page and in **Add to a project**: tap the row and what you are handing over goes into that project. Green for a project, olive for the Inbox.
- **"+ Add link", "+ Add file", "+ Add mind map" capsules (since build 421)** — under the Material list: put one more thing into this project's Material.
- **Blue Record button on a meeting row (since build 405)** — the meeting is on now (15 minutes before the start until the end). Press it to record notes.
- **Blue meeting box (since build 405)** — the box on the recording page with the meeting name, people, earlier notes and where the notes go.
- **Wine-red speech bubble with a question mark (since build 405)** — Ask your notes.
- **Underlined words in the link colour in a task (since build 404)** — a link. A click or tap opens another app, or the mail. The long address stays out of sight.
- **Coral note, top right of the Mac screen (since build 403)** — "1 mail sent to the Inbox": the mails you chose in Mail are in the Inbox. It goes away after 3 seconds.
- **Dark red note, top right of the Mac screen (since build 403)** — nothing was sent, and the note says why (Mail not open, no mail chosen, PARAGON not yet allowed to talk to Mail). It stays 10 seconds.
- **Indigo (since build 395; before, teal)** — Weekly review, Done and the Look back group in the sidebar. Orange still means only "needs a look".
- **No + on five screens (since build 396; build 395 had two)** — **Where did it go?**, Weekly review, Done, Deleted and Recent have no **+** in the top bar, because it only made an Inbox note that these lists do not show. **Command-N** and the round **+** on the iPhone tabs still make a note.
- **Ring means sync only (since build 393)** — the clock ring is the one ring that says something: when Reminders last synced. A task's own tick circle, the plain circle of an "N open" count, status **Active**, "not chosen" in a pick list and the Plan time cards stay as they were; about 10 screens use a plain circle and are not changed yet.
- **Chevron at the end of a start-screen line (since build 393)** — a door. The line with what is due goes to **Today**, the **Inbox** line goes to the **Inbox**, and **New in build 394 — tap to read** opens **What's new**. A tap anywhere else still just goes in.
- **Faint underline under the words on Today's band (since build 393)** — a button. "3 due today · 2 overdue": each part opens its section and scrolls to it.
- **Numbered chips on the weekly review strip (since build 393)** — rounded squares 1 to 10. Filled in the review colour with a white figure: nothing left to do in that step (steps 3, 8, 9 and 10 never fill). Bold figure: the step you are at. No dots. Above them, since build 394: "Step 3 of 10" and the step's name.
- **"›" in a note's path line (since build 393)** — faint; it only separates names. Each name before the last is a button in its colour that opens that note; the last, the note itself, is plain.
- **Grey ⌘ keys in the Mac sidebar (since build 393)** — faint grey before the count on **Inbox**, **Today**, **Plan**, **Actions**, **Aspirations**, **Projects** and **Weekly review** (⌘1 to ⌘7). On the chosen row they are white at 65 %. They give way when the name would be cut.
- **Capsule button Show after Undo (since build 393)** — on a message: it takes you to where the thing went.

- **Chevron on a heading band (since build 383)** — the part under it folds. Press the band: the chevron turns and the part closes or opens; PARAGON remembers it. On the iPhone Inbox it is the **Notes** band; since build 385 it is also the heading of each project's group in **Actions** (chevron up = open, down = folded; same meaning); on the Mac the **Projects** and **Areas** groups in the Inbox's right-hand column use the same chevron.
- **Sync ring, four colours (since build 383, iPhone; no word under it)** — **green**: synced within the last hour. **Yellow**: the last sync is older than an hour, it is waiting for iCloud, or it stopped to ask you something (since build 417). **Orange**: never synced. **Red**: the last sync had conflicts. The ring empties over 2 hours; while a sync runs the mark turns. Before build 383, "never synced" was grey and empty, and a small word sat under the ring. The Mac and iPad ring is unchanged: grey and empty before any sync, with a short word beside it. The ring in the Mac menu bar is different since build 387: coral always, red only after conflicts (see PARAGON coral).
- **Bin on a Note row in the Inbox (since build 383)** — removes that note. Only the icon is shown (the tap area is 44 points wide); VoiceOver says **Remove**. **Undo** is in the message.

- **Green Action label (since build 371)** — goes to the Inbox.
- **Blue Meeting label (since build 371)** — goes to your calendar.
- **Orange Note label (since build 371)** — a new note in Resources.
- **Created with a tick (since build 371)** — this item is made.
- **Skipped (since build 381)** — not made; **Undo** brings it back.
- **Created … Open (since build 381)** — made; a press on **Open** opens it.
- **Orange (since build 365; since build 393 it means only this)** — needs a look: a warning word, a late date, a line that says something is still coming from iCloud. It no longer means plan blocks, the focus timer or the morning.
- **Copper brown (since build 365; before, orange)** — a plan block in **Plan** and the focus timer (its bar, pause button, mark in the menu bar, Lock Screen card and Dynamic Island).
- **Morning coral (since build 365; before, orange)** — the morning: the **Start** button on **Today** and the Start the day colours.
- **Red dot on the recording card on the Mac (since build 365)** — PARAGON is recording your voice right now, the same as the red dot on the iPhone's Lock Screen card.
- **Small bullet in front of a line on the Lock Screen card (since build 363)** — one key point of what you have said so far.
- **Mine box under WHO on Actions (since build 362)** — it looks like every other box there: grey when off, the screen's green with a tick when on. On, the list shows only your tasks: those with your name or with no name. Since build 365 it shows a number, for example **Mine 12**: the open actions that are yours, the same as the rows you see once it is ticked. It is not a new sign, only a new box.
- **Two-people mark with "Shared with Anna" (since build 361)** — this project or area is shared with someone. It sits in the panel under the title; press it to open the **Share** window.
- **Grey name at the right end of a task (since build 361)** — who does the task (who is responsible for it, not who made it). Set with **Who does it** on the task's menu.
- **Red dot on the Lock Screen or in the Dynamic Island (since build 348)** — PARAGON is recording your voice right now. Press **Stop** to end it.
- **Second button on that card (since build 349)** — it stops and files to the other place: the sun mark (**Today**, Today's purple) files into today's note, the tray mark (**Inbox**, green) files into the Inbox. The heading says which one **Stop** uses: "Listening · Inbox" or "Listening · Today's note".
- **Sun mark on "Saved to today's note" (since build 349)** — the thought went into today's note, not the Inbox.
- **"N tasks heard" on the card (since build 349)** — so many spoken tasks (you started a sentence with "task") are caught while you record.
- **Inbox tray on that card (since build 348)** — the thought is saved in the Inbox ("Saved to Inbox"). A pale dot means it is getting ready or writing it up.
- **Open on an Inbox note line (since build 348)** — the line leads to a note (a recorded thought); **Open** shows that note. Such a line has no **Make task**.
- **Microphone mark on a Shortcut tile (since build 348)** — the action **Record a Thought**.
- **Eye on a Shortcut tile (since build 366)** — the action **Record a Thought on Screen**: it opens PARAGON on the live page.
- **Pause and Mark on the Lock Screen card (since build 350)** — **Pause** stops the recording for a while; the dot turns pale and the heading says "Paused". **Mark** (words only) marks the moment; the card says "N marked".
- **Microphone mark on Voice notes (since build 350)** — the row **Voice notes**: every thought you recorded.
- **Pin mark on a task (since build 350)** — the task has a place to remind you at. The place's name is beside it.
- **Person mark on a task (since build 350)** — the task is about one person from your Contacts. The name is beside it.
- **Pie in the tick circle (since build 350)** — some of the task's small steps are done, like "2/4" beside it. The pie is never a tick: only the filled circle with the tick means the task is done.
- **"Moved 5 times" (since build 350)** — you have moved this task to a later day that many times. Its menu offers **Do it now**, **Split it** and **Drop it**.
- **Snooze (since build 350)** — an Inbox line put aside until a day. It is out of the Inbox and the count until then. "N lines are snoozed" with **Bring back** is at the foot of the Inbox.
- **Energy (since build 350)** — the tag #easy, #medium or #hard on a task, set with **Energy** on its menu. Not the same as **Task time**.
- **Pale dot while paused (since build 350)** — the recording is not running. Press **Go on**.
- **"Already in the Inbox" (since build 350)** — under the capture field: an open Inbox line has these words already.
- **Badge with ! (since build 352)** — something needs a look in **Safety**. It sits on the Settings gear, in front of each Safety line that needs a look, and in front of the Mac's line at the foot of the sidebar. Before, it was a plain amber dot.
- **Timer mark while the focus timer runs (since build 352)** — in the bar at the foot, in place of the clock button on the **Now** line on **Today**, and in the Mac's menu bar. Copper brown while it runs (before build 365, orange), grey while it is paused (in the Mac's menu bar the pause sign takes its place while paused). Before build 352, it was an orange dot.
- **Short upright notch at the start of the now line (since build 352)** — the time right now, in **Plan**, in the Calendar's day and in the **Today's plan** widget. Before, the line started with a dot.
- **Short bars under a day in the month grid (since build 352)** — that day holds something: tasks due (the colour of the text, orange when one is overdue; red before build 424), calendar events (the Calendar's purple), a daily note (grey). In **Calendar › Month**, a short purple bar marks a day with only a daily note. Before, they were small dots.
- **Bold date with a short line under it, in the month grid (since build 352)** — today. The day you chose has a filled circle. Before, today had a ring round it.
- **Short grey dash in the copy steps (since build 352)** — a step of **Copying your notes** that has not been reached yet. Before, it was an empty ring.
- **Two tiles in "What is next?"** — green flag tile = start a new project for this goal; gold target tile = the goal is reached, mark it done.
- **"Training:" in copper brown with the "opens another app" mark at its end (since build 369)** — the line on **Today** from AMS Triathlon Training. The mark is the same one as on **Open in Steward** and on **Thinking about it in Steward** (since build 407): a press leaves PARAGON and opens the other app. The word "done" in that line is only words; the line has no tick and never turns orange, red or green.
- **Marks beside words (since build 346)** — every mark in front of words (a task circle, a dot, a badge, an arrow) sits on the middle of the first line of those words. A dot in a project row stands in the same column as an icon.
- **Round arrow at the end of a calendar event** — open it in Calendar. White by day, black at night; the calendar's own colour is the dot in front of the event.

Every mark and colour that means something, in a few plain words. A mark means one thing in the whole app.

**Parts of the app**
- **Tray** — the Inbox: lines waiting to be sorted.
- **Sun** — Today.
- **Calendar** — Calendar. **Calendar with a clock** — Time blocks.
- **Ticked list** — the Weekly review.
- **Three joined dots** — the Map.
- **Clock with an arrow** — Recent.
- **Bin** — Deleted. **Archive box** — the Archive.
- **Star** — an aspiration, and only that.
- **Target** — a goal (with a date), and the **By goal** view of Projects.
- **Flag** — a project. **Flag on a finish line** — a finished project.
- **Four squares** — an area.
- **Books** — a resource.
- **Notebook with rings on its left edge** — the Notebook menu of a note (a link to a Google notebook, and sending the note to it).
- **Chain link** — a link between notes (Linked notes).
- **Open-link arrow** — opens the thing in its own place, such as **Open notebook**.
- **Share mark** — hands out a copy of a note, such as **Share…** and **Send to notebook**.
- **Pencil** — change it. **Minus** — remove it.

**Tasks**
- **Empty box** — an open task. **Ticked box** — a task that is done.
- **Ring** (on the Map) — one open task.
- **The figure 1 alone, no ring (since build 393; before, a ring with a 1)** — One thing on Today: the one task to do next. The button on **Today** and the page **One thing** both use it. A ring now means sync only.
- **Pennant on a pole, on a finish line** — a deadline: a task's, or since build 344 also a project's in its row, and since build 424 a project's on every screen. The project itself keeps the flag.
- **Capsule** (small rounded label at the right of a row) — a status you cannot change here, such as Paused or Someday, or a count.
- **Pause mark (since build 394)** — a project on hold, and a task put aside as Someday (on the task menu and on **Where did it go?**). It means put aside. Since build 424 the hourglass means waiting for someone only; **How long** is plain words.

**Sync**
- **Clock ring** (foot of the Mac sidebar, the Mac menu bar, the iPhone and iPad menu) — when Reminders last synced.
  - **Green:** synced less than 1 hour ago.
  - **Yellow:** longer ago, or waiting for iCloud.
  - **Red, full ring:** changes clashed (conflicts).
  - **Grey, empty:** no sync yet.
  - While a sync runs, the ring turns once a second.
- **Small amber badge with ! on the Settings gear** (on the Mac, an amber line at the foot of the sidebar, with the same badge) — something needs a look. Before build 352 it was a plain amber dot.

**Goals and projects**
- **Dashed box on the Map** — a note with no goal, or an archived note.
- **Project flag in the status colour (since build 393; before, an 8-point green dot)** — on a project row with no icon of its own yet. Its colour is the project's status.
- **Soft filled square behind the icon on a note's Icon… chip (since build 393; before, a 1-point ring)** — the icon you chose, on a square in the note's colour.
- **Flags on a project, area or goal** (see **The flags**) — no next action, overdue, past its date, stalled (a project, since build 424) or not changed for a long time (an area), due for a look, or on hold.

**The four views of Projects (since build 344)**
- **Target** — the **By goal** view (projects under their goals).
- **Three rows** — the **List** view.
- **Three columns of different heights** — the **Board** view.
- **Two cards with a line each** — the **Cards** view. (Four squares stay an area.)

**Marks in a project row (since build 344)** — each mark means what it means everywhere else in PARAGON:
- **Ticked list** — tasks: here, how many of the project's tasks are done ("2 of 5").
- **Ring** — an open task: here, the next task.
- **Ticked ring** — done: "All N finished".
- **Dashed ring** — not set yet: "No next action", or "No tasks yet" for a note with no task line at all.
- **Hourglass** — waiting: every open task waits for somebody else.
- **Plain clock face** — a time of day. Since build 424 how long the next task takes is plain words ("45 min") with no mark.
- **Calendar** — a date: here, the date of the next task.
- **Pennant on a finish line** — a deadline: here, the project's own deadline.
- **Warning triangle** — needs a look: here "2 overdue" (a task's day or deadline has passed). Since build 424 "Due after its goal" is plain orange words.
- **Target** — a goal: here, the goal the project serves.
- **Flag on a finish line** — a project that is over: "Ended …".
- **Dashed ring button above the List (since build 345)** — show only the projects that need a next action. Press it again to show all.

**Colours**
- **Each part has one colour** — the same in its sidebar icon, heading, main button, dot, panel and band (see **How PARAGON looks**). The dot at the left of a row has the colour of its part. Since build 393 a dot means only this: a part's colour. It no longer stands for "no icon yet".
- **Red** — will be removed, or something failed. Since build 424 it no longer means overdue: late is orange.
- **Orange** (since build 365, only this; build 393 took away the last two other uses) — needs a look: a warning word, a late date, a line that says something is still coming from iCloud. **Tasks cancelled in notes** in the sync report is grey now (before, orange), and the **!** of an important task in the editor is the part's colour, bold (before, orange).
- **Copper brown** (since build 365; before, orange) — a plan block in **Plan**, and the focus timer: its bar, its pause button, its mark in the menu bar, the Lock Screen and the Dynamic Island.
- **Morning coral** (since build 365; before, orange) — the morning: the **Start** button on **Today** and the Start the day colours.
- **PARAGON coral (since build 387)** — PARAGON itself: the two Mac menu bar icons, the short line under the name on the start screen and its weekday line, the tray mark in the empty Inbox, and the **Version** line in **Settings › About**. It is not "needs a look" (orange) and not the morning (morning coral). The Mac menu bar ring is coral always; only a sync with conflicts is red.
- **Dashed grey capsule** — an empty choice you can still make, such as **Icon…**.

## Movement

Since build 318. PARAGON moves only to show what changed: a ticked task fades and the list closes up, a group folds under its heading, a bar fills. Nothing bounces, glows or celebrates. Every movement takes between 0.15 and 0.35 seconds. The note is always written first, at once; the movement only draws what has already happened.

- **Ticking a task.** The row fades out and the list closes up in 0.25 seconds. Where a ticked task stays on the screen (a note's **Tasks** box, **Done**), the circle fills in 0.2 seconds and the words go grey in 0.2 seconds. A second press on a row that is fading away does nothing. Since build 327, on the iPhone, only the words of the row fade; the coloured card behind keeps its colour while the rows below close up over it, also when a row leaves by a swipe. Before, the page showed through as a pale band for about a quarter of a second. The last row of a card still fades with the card, because the card really gets shorter. With **Reduce Motion** on, nothing moves. The iPad and the Mac are unchanged.
- **A row that leaves or moves** (a task moved to another day or another note, a deleted Inbox line, **Next action** on and off): it fades out where it was and the list closes up, in 0.25 seconds. If it moves to another group on the same screen, it fades in there.
- **A new line** (**Quick capture**, **Add to Inbox**, a new task or sub-task in a note): the list makes room and the line fades in, in 0.25 seconds.
- **Folding a group.** A group opens and closes in 0.2 seconds, and its small arrow turns with it.
- **The pages of a window** (**Date · Deadline · Repeat**, **Day · Week · Month · Notes**, **Actions | Waiting for**, **How it works | What's new** on the Mac) fade into each other in 0.2 seconds.
- **The focus timer's bar** comes up from the foot of the screen in 0.25 seconds and goes back down in 0.25 seconds.
- **Progress bars and the sync ring** fill to the new value in 0.35 seconds. While a sync runs the ring turns once a second.
- **Small controls** (buttons with 2 states, filter chips in **Search**, cards on the **Map**) change in 0.15 seconds.
- **The message at the foot of the screen** slides up in 0.2 seconds.
- **Reduce Motion.** When **Reduce Motion** is on in the device's Accessibility settings, nothing slides, grows or turns anywhere in PARAGON, and the sync ring does not turn. The screen changes at once. Only the message at the foot of the screen still fades in and out. On the iPhone and the iPad the switch is in **Settings › Accessibility › Motion**. On the Mac it is in **System Settings › Accessibility**.
- **Not animated, on purpose.** The Mac's sidebar, the groups of the **Projects** list and the **Templates** list. Showing and hiding the note with the **Note** button. Text while you type. The line through a ticked task appears at once; only the colour fades. There are no new taps you can feel.

## Your vault

The vault is one folder. Pick it once under Settings › Notes folder. Since build 330 the screens call it "your notes folder" and what is in it "your notes"; the word "vault" is gone from the screens, about 44 places. The part of Settings was called **Vault** before build 330, the button **Close notes folder** was **Close vault**, and **Choose your notes folder…** was **Choose a vault folder…**. Inside it the app keeps:

Since build 316, **Settings › Notes folder** shows the folder in plain words: its name and where it is, for example "PARAGON Vault · in iCloud Drive". The place is "in iCloud Drive", "in Dropbox", or "on this Mac" (on the iPhone "on this iPhone", on the iPad "on this iPad"). On the Mac the button **Show in Finder**, under **Choose folder…**, opens Finder with the vault folder chosen, and the full path shows when the pointer rests on the row. Before build 316 the row showed the raw path.

Since build 319, **Settings › Notes folder** has more rows. Which ones you see depends on where your notes are.
- On the iPhone and the iPad, **Show in Files** opens the Files app at the vault folder. It is there for every vault.
- While your notes are in a folder you chose: **Copy to PARAGON's own folder…**, with the grey line "PARAGON can copy the notes into a folder of its own in iCloud Drive and open it by itself on every device. Your old folder stays as it is. Nothing happens until you say so." The row is shown only when PARAGON can reach its folder in iCloud Drive.
- When another device has copied the notes to a new place: **Your notes are in a new place…** instead.
- When the notes are in PARAGON's own folder: the row says "PARAGON · in iCloud Drive", with the line "PARAGON keeps your notes in its own folder, iCloud Drive › PARAGON, and opens it by itself on every device." While the old folder can still be reached, there is also a line such as "Your old folder “PARAGON Vault” is still there, as it was on 2026-11-14. PARAGON only reads it." and the button **Go back to the old folder…**.
- **Choose folder…** and **Close notes folder** are as before.
The chapter **PARAGON's own iCloud folder**, below, explains all of this.

- `Inbox.md`
- `Goals/`, `Projects/`, `Areas/`, `Resources/`, `Archive/`
- `Calendar/` for daily notes (`20260906.md`) and weekly notes (`2026-W36.md`)
- `Templates/` for the note skeletons, which you can edit
- `.ams-para/` for the app's own settings and sync bookkeeping

You can open the same folder in NotePlan, Obsidian or any text editor. If the folder lives in iCloud Drive, your iPhone can use the same vault.

**Choosing a folder looks first (since build 308).** When you choose a folder, PARAGON looks inside before it writes anything and a sheet tells you what it found. While it looks it says "Looking at this folder…" and "Nothing is written." A folder that is already a vault says "This folder has 1,412 notes." and "It is a PARAGON vault.", with the button **Open it**. Any other folder says "This folder is not a PARAGON vault.", "It has 12 notes of its own. They stay as they are." (when it has notes) and "Setting it up adds the PARAGON folders, an Inbox note and templates.", with the button **Set it up here**. While iCloud is still listing the folder it says "iCloud is still listing this folder." and "PARAGON is waiting and has written nothing. This can take a minute."; it never calls a folder empty that is only still arriving, and a caution line appears when an iCloud folder may not be fully listed yet. A folder that cannot be read says "PARAGON cannot read this folder." and "Nothing was written. Choose another folder." **Cancel** (Escape on the Mac) leaves everything as it was. Starting the app and **Open … again** open your folder directly, without the sheet.

**Very long titles (since build 308).** A note with a very long title gets a shortened file name in the folder (at most 180 bytes). The full title is kept in the note's `title:` line and shown everywhere in PARAGON, and links find the note by that title. If two shortened names would be the same, the later ones get " 2", " 3".

## PARAGON's own iCloud folder

Since build 319. PARAGON has a folder of its own in iCloud Drive. Files and Finder show it as **PARAGON**, and PARAGON writes it as "iCloud Drive › PARAGON". A device that uses this folder opens it by itself at every start. There is no folder to choose and no folder to lose.

**Nothing is copied by itself.** Your notes stay in the folder you chose until you press **Copy my notes**. You copy them 1 time, on 1 device. The other devices follow. Since build 325 PARAGON does not even make the empty **PARAGON** folder in iCloud Drive when you only look at this page. The folder is made when you press **Copy my notes**. A note you deleted before the copy does not come back when a device that was offline for a long time follows.

**It is a copy, and the old folder is always kept.** PARAGON copies your notes, checks every file, and then uses the copy. Your old folder stays as it is. PARAGON never deletes the old folder and never deletes a note in it. You delete it yourself, when you are sure.

**First, on every device.** Open PARAGON 319 or newer 1 time on your iPhone, your iPad and your Mac. Each device then writes 1 small file into the notes folder that says "I have build 319". PARAGON does not copy the notes while a device is not ready.

**The offer.** Open **Settings › Notes folder** and press **Copy to PARAGON's own folder…**. The page **Copy your notes to PARAGON's own folder** opens. Opening it copies nothing. It says:
- what happens: "PARAGON copies your notes, checks every file, and then uses the copy. Your old folder stays as it is." Then the steps: a backup copy is made and checked, then your notes, pictures and settings are copied, and every file is compared with its original; only then does PARAGON switch;
- that your old folder stays as it is, with 1 small text file added that says where the notes went;
- that Reminders sync is paused while the notes are copied and goes on afterwards;
- which devices use your notes, 1 line each, for example "Martin's Mac: PARAGON 319, this device" and "iPhone: PARAGON 319, seen 2026-11-14". Since build 325 an iPhone or iPad shows its model name, for example "iPad mini" or "iPhone 17 Pro", not just "iPhone" or "iPad".

The buttons are **Cancel** and **Copy my notes**. On the Mac, Escape is **Cancel**.

**When the main button is Check again.** PARAGON does not start the copy in these 3 cases, and the button **Copy my notes** is replaced by **Check again**:
- A device has not opened build 319 yet. The list shows "A device with an older PARAGON: has not opened PARAGON 319 or newer yet, last synced 2026-11-10" (before build 334 it said "Another device"). Open PARAGON on that device, then press **Check again**.
- Another device started copying less than 1 day ago and has not finished. The page names the device. Finish it there, or wait 1 day.
- PARAGON cannot reach iCloud Drive on this device. Check that you are signed in to iCloud and that iCloud Drive is on for PARAGON.

**The copy, in this order.** The page is called **Copying your notes** and shows each step with a count. A step not reached yet has a short grey dash in front of it (since build 352; before, an empty ring).
1. Reminders sync is paused, and the text you are writing is saved.
2. "Reading your notes: 212 files…": every file is read, and fetched from iCloud when needed.
3. A backup copy is made outside the notes folder, in the place of your second copy, and checked file by file.
4. PARAGON checks that the device has room, and marks the new folder as "being filled".
5. "Copying 87 of 412 files…": every file is copied, the hidden folder `.ams-para` too.
6. "Comparing copies and originals: 300 of 824 files…": both folders are listed again and compared. Each file is counted 2 times, 1 time in each folder.
7. "Sending to iCloud: 87 of 412 files…": PARAGON waits until iCloud has taken every file, 20 minutes at most. Since build 334 the page adds the line "This can take some minutes on a slow connection." while this step is at work; before, there was no hint and a long wait looked like a hang.
8. Both folders are compared 1 more time, so that what you changed during the wait is in the copy too.
9. "Finishing…": the new folder is marked "complete", the text file **PARAGON has moved these notes.txt** is added to the old folder, PARAGON opens the new folder, and Reminders sync goes on. (The name of this file still says "moved", because devices with build 319 look for exactly this name. The text inside it says "copied".)

**Stop** works until "Finishing…". If you stop, your notes stay where they are.

**The end.** The page **Your notes are in PARAGON's own folder** says how many notes and files were copied and checked, for example "125 notes, 412 files in all (14 MB): every one copied and checked." Press **Done**.

**When the copy is stopped halfway.** You pressed **Stop**, PARAGON was closed, the connection was lost, or a check failed. Then your notes are where they were: PARAGON goes on using the old folder, and Reminders sync goes on. The files copied so far stay in iCloud Drive › PARAGON with the mark "being filled". No device opens a folder with that mark as your notes. The next try from the same device goes on where it stopped. Another device may take the copy over after 1 day.

**On your other devices.** A device that still uses the old folder shows a bar at the top of the window:
- "Your notes are in a new place. Waiting for iCloud: 87 of 125 files." with **More…**, while iCloud still brings the files. You can go on working.
- "Your notes are in a new place: iCloud Drive › PARAGON." with **Open…**, when everything is there.

The page **Your notes are in a new place** says which device copied them and on which day, for example "On 2026-11-14 “MacBook Pro” copied them to iCloud Drive › PARAGON." Press **Open the new folder**. What you changed on this device since then comes along first. Then PARAGON switches and says **Your notes are open in their new place**. **Not now** closes the page; the bar stays.

**Reminders sync is paused there until the device has followed.** From the moment a device sees that the notes are in a new place, it does not sync the old folder with Reminders. **Sync now** then says "Reminders sync is paused: your notes are in another folder now." After **Open the new folder** the sync goes on by itself.

**Changes in the old folder after the copy.** A device with an older PARAGON, or a device that has not followed yet, still writes into the old folder. Every device that has copied the notes or followed looks at the old folder when it opens your notes, and then 1 time an hour at most. When files of yours changed there, a bar says "3 files were changed in the old folder since the copy." with **Look…**. The page lists them, with **Not now** and **Bring them over**. The rules of **Bring them over**:
- a new file is copied;
- a note changed only in the old folder, after the copy, replaces the one in the new folder; the replaced text is kept in a set-aside folder first;
- a note changed in both folders is kept 2 times; the old folder's version gets "(conflict 2026-11-14 1412)" in its name;
- an older copy never replaces a newer note; both are kept;
- nothing is deleted. A file deleted in the old folder stays in the new one.

The old folder is only read.

**Going back.** On a device that uses PARAGON's folder, and while the old folder can be reached, **Settings › Notes folder** has **Go back to the old folder…**. The page **Go back to the old folder** has **Cancel** and **Go back**. It is the same copy in the other direction: changes waiting in the old folder are brought over first, a backup copy is made and checked, everything is copied to the old folder, and every file is compared. A file in the old folder that is replaced, or that is no longer among your notes, is set aside in `.ams-para/Set aside by a move/`. It is not deleted. Your other devices follow by themselves, and iCloud Drive › PARAGON stays as it is.

**A new device, or a device that lost its folder.** Before the welcome screen, PARAGON looks into its own folder:
- Complete notes are there: **I found your notes here — use them?** with, for example, "iCloud Drive › PARAGON: 125 notes, last changed 2026-11-13." Press **Use them**. **Choose a different folder…** is there too.
- The notes are still arriving: "Your notes are in iCloud Drive › PARAGON and are still arriving on this iPhone: 87 of 412 files are here."
- A copy did not finish: PARAGON says so, and by which device. Finish it on that device.
- Nothing is there: the welcome screen with **Choose your notes folder…**, as before.

**Seeing the folder.** **Settings › Notes folder › Show in Files** on the iPhone and the iPad, **Show in Finder** on the Mac.

**Obsidian and other apps.** They may open and read iCloud Drive › PARAGON. Please do not let another app write into the old or the new folder while the notes are copied.

**What build 319 does even if you never copy your notes.** Each device writes 1 small file into the notes folder, in `.ams-para/devices/`. And PARAGON looks for the marks of a copy before every Reminders sync and every 30 seconds; this look only reads. A folder **PARAGON** may appear in iCloud Drive; it is empty until you copy your notes.

The exact rules, numbers and messages are in **Exact details (build 319)**. Build 320 changed the words from "move" to "copy"; the list is in **Exact details (build 320)**.

## Notes

A note starts with a small block of settings between two `---` lines, then the text. The settings are plain `key: value` lines, for example:

```
---
title: Perform IM Jönköping 2027
type: project
status: active
area: Health
goal: Train for and do IM 70.3 for five years
due: 2027-08-15
tags: [sport, training]
---
```

Useful keys: `status` (active, on hold, done, missed, dropped — see **How a note stands**), `area`, `goal`, `due`, `tags`, `icon` and `icon-colour` (a note's own icon: a project, an area, a goal, an aspiration or a resource, see **Your own icon**), `related`, `reviewed`, `order` (where the note sits when you have arranged the list by hand), `reminders-list` to sync into a Reminders list with a different name, `sync: false` to keep a note out of Reminders.

Several of these have a button at the top of the note as well, and it writes the same line: **Serves…** for `goal`, **In area…** for `area` (projects only), **Part of…** for `parent`, **Due** for `due`, **Tags…** for `tags`, and **Icon…** for `icon` and `icon-colour` (projects, areas, goals, aspirations and resources). On a goal, **Set a target date…** writes `target` and **Set a measure…** writes `measure`. On an aspiration, a goal or an area, **I looked at it today** writes `reviewed` (see **When you last looked at it**).

The top of a note is the band in its part's colour: the title (26 points, bold, white), the small white words (for example "2 open tasks · 0 of 2 done") and the big number. A note without tasks used to say its kind twice, in the band and in the panel's heading. Now the band says something else: a daily note says how far the day is from today (**Today**, **Yesterday**, **Tomorrow**, **3 days ago**, **In 3 days**), and any other note without tasks says **No tasks yet**. Under the band is a panel of facts in the note's colour. The panel's heading says what kind of note it is, for example **Project**. The note's icon sits beside it. Inside are the facts, each a small grey label with its value after it on the same line, level with the buttons beside them (**Tags…**, **Status**): **Status**, **In area** or **Part of**, **Serves**, **Horizon**, **Target**, **Measure**, **Looked at**, **Deadline**, **Tags**, **Reminders list:** and **Icon**. Only the ones that fit the kind of note are shown. A fact you can change is a bordered pop-up or button. A fact you cannot change is plain words. Before this look, the same facts were a row of small chips, and until build 290 the label sat over its value. On the Mac and the iPad, a goal's page in **Goals** and an aspiration's page in **Aspirations** have the same title and the same panel (see **Changing a goal's date and measure**). When the Mac window is short, this top part of the note, the title, the facts panel, **Tasks** and **Linked notes**, scrolls on its own, so the text under it always keeps at least 60 points of room.

You do not have to look at the block while you write. Since build 312 it is folded on every note. Above the text one line says **Settings block hidden**; press it and the block opens, and the line says **Settings block**. Press it again to fold the block away. Before build 312 the block was showing until you folded it; on the iPhone it took about half the screen. Build 312 folds it once, the first time it starts; if you open it after that, it stays open. The block stays in the file either way, and the buttons at the top of the note keep writing into it. The choice holds for every note until you change it.

**⌘Z** undoes your typing in the note you are in. Each note has its own undo, so after you open another note, ⌘Z does not reach back into the one you left. When anything other than your typing changes the note while it is open — your other device, **Settings block**, a tick or a new task in the task box, a button at the top of the note, or a title picked from the `[[` list — its undo starts again from that point. On the Mac, the grey word suggestions macOS can show after the cursor, and the grey answer after a sum such as "120+35=", are switched off in notes, because they made PARAGON crash. Spelling is still checked and underlined.

Links between notes use `[[Note title]]`; see **Linking notes with [[ ]]** below.

### Making one

**⌘N** opens one screen with six buttons across the top: **Aspiration**, **Goal**, **Project**, **Area**, **Resource** and **Inbox**, each in its own colour. The kind you chose has a filled disc and a frame. The others show their icon in the full line colour on a clear ground, inside a thin grey outline (since build 311; before, pale icons on pale discs). Under them is the name field with the cursor already in it, so a note is usually a name and Return, and one line says what the kind you chose is for.

Under that, everything else a note can be given as it is made, each choice with its small label. **Cancel** and **Save** are side by side at the top right of the window on the Mac, and **Save** is filled in the colour of the kind. **Escape** is Cancel, **Return** and **⌘S** are Save, and **Tab** moves from one text field to the next, as it does everywhere on the Mac. The choice chips are buttons, so Tab does not stop on each one. On the iPhone, **Cancel** is on the left of the bar and **Save** on the right. **Make this note** (from a link) has the same bar.

- **Aspiration** — the aspiration it serves is not asked for: an aspiration is the top of the chain. Only its name and its tags.
- **Goal** — a **Target** date and the aspiration it serves. Write the date as 2031-12-01 or pick it from the calendar. The two buttons carry the two icons: the star for an aspiration, the target for a goal with a date. The measure is not asked for here. Set it later with **Set a measure…** at the top of the goal.
- **Project** — the goal it delivers, and **In area…**: the area it is part of. The list has a field on top: type to find an area, or type a new name and press **Add area**. A name already in use chooses that area.
- **Area** — the area it is part of, and the aspiration it serves.
- **Tags** — the whole list of tags you already have, with a tick on the ones you pick and a number beside each saying how much of your vault carries it, so a tag that means the same as one you already use but is spelled differently stands out. A field at the top makes a tag that does not exist yet. It is the same list the tag button in a note's header opens.
- **Template** — which template to start from, when that kind has more than one.

Only the choices that apply to the kind you have chosen are shown.

Two lists have a field at the top to find a thing or make a new one (since build 433, what you type also narrows the list; Return takes a thing with exactly that name, otherwise it makes the new one): **Serves…** (a goal or an aspiration) and **In area…** (an area). They work the same way. If a thing of that kind already has the name, it is chosen and nothing new is made. If the name cannot be used, the box says why in orange and your words stay in the field. For example, an aspiration and a goal with a date cannot have the same name, because both are kept in the **Goals** folder. And a goal that is Done, Missed or Dropped, and still in the **Goals** folder, is not in the list, so it cannot be chosen: the box tells you, and you use another name. A goal or an area that you put away with **Archive** is not looked at: its name can be used again, because the archived note is parked in the **Archive** folder.

**Which choice it starts on (build 299).** In a section with its own kind (Projects, Areas, Resources, Goals, Aspirations) the screen starts on that kind. On Today it starts on **Inbox**. Everywhere else (Inbox, Calendar, Search and so on) it starts on the choice you used last time, not always Project.

**Inbox** is the last button. It turns the lower half into the quick capture screen, so the same screen takes a project and a line you must not forget. See **Quick capture** below; since build 299 this is the only capture button in the Mac and iPad window (the tray is gone), and **⇧⌘N** still opens it directly. The menu bar capture and the iPhone's one **+** are as before.

### Renaming a note

Press the note's **name**, the big title at the top of the note. Or right-click the note in the list (long-press on the phone) › **Rename…**; on the iPhone it is also in the **…** menu at the top of the note. The file is renamed with it, and every note that pointed at the old name — `goal:`, `area:`, `parent:`, `related:` or a `[[wikilink]]` — is updated, so no link comes loose. The note's own `# Heading` follows when it still said the old name.

A name another note already uses is refused. A rename that only changes capitals ("website" to "Website") works since build 308; before, it was refused as a name already in use. In Apple Reminders the list follows on the next sync; the tasks keep their reminders. The Inbox and daily notes cannot be renamed. A rename stops, with the message “Title” was changed on another device a moment ago, so it was not renamed, when the note's file is newer than the copy PARAGON holds (since build 330; see **Archive and Deleted**).

### Archive and Deleted

- **Archive** moves a project, area, resource or goal to the Archive folder, marks it archived and stops syncing its tasks. On the Mac it is **Move to Archive** in the note's toolbar: the archive box with a small arrow going into it (since build 311 one drawing, as tall as the buttons beside it; before, an arrow stacked on a box). Since build 312 the word **Archive** is beside the drawing on the Mac; the iPad keeps the drawing alone. Use it for finished work. A note that is **Done**, **Missed** or **Dropped** keeps that word and the day it ended, so an archived project that was done still counts for its goal. Any other note is marked archived.
- **Delete** (⌘⌫, or right-click the note; long-press on the phone) moves a note to the **Deleted** section in the sidebar. If the note has open reminders in Apple Reminders, PARAGON asks once (since build 307): remove those reminders too, or keep them. Either way the repeating "missing or unreadable" warnings stop. **Put back** links the reminders to the note again. Nothing is lost: each entry has **Put back**, which returns it to the folder it came from (or beside it, if that name has been taken since), and **Delete for good**. **Empty** in the toolbar clears the lot.
- **The newer file is never removed (since build 330).** Before **Rename…**, **Archive** and **Delete** act, PARAGON asks whether the note's file on disk is newer than the copy it holds, for example an edit from another device that arrived a moment ago. If it is, nothing is renamed, archived or deleted. The notes are read again and a message says: “Title” was changed on another device a moment ago, so it was not archived. The newer version is here now. Look at it, then try again. For **Delete** it says "not deleted", for **Rename…** "not renamed". A note that iCloud is still bringing up to date is stopped the same way: “Title” is being updated from iCloud, so it was not archived. Try again in a moment. Before build 330 **Archive** and **Delete** put the older copy away and removed the newer file without a word; **Rename…** did the same, but made a backup first.
- Deleted notes are kept for **30 days**, then cleared out on their own. A note in Deleted whose "deleted" date cannot be read counts from the day its file was last written (since build 330); before, it was cleared out at the very next clear-out. The list of deleted notes is read from its files only when the names in the folder have changed. They live in a hidden folder inside the vault, so the phone and the Mac behave the same way and nothing there syncs to Reminders. The Inbox note cannot be deleted.
- Only whole notes go here. A task you delete from a list is gone from the note straight away. A task deleted in the Inbox has an **Undo** for a short time; see **Undo for one-press changes**.

### Which aspiration an area serves

An area can say which aspiration it belongs to, and a project which goal it delivers: **Serves…** at the top of the note, or right-click it in the list. A project is offered the dated goals first, an area the aspirations first. The list is the same as on the **Goals** and **Aspirations** screens: only goals that are still running, in their order, and never the note itself. A goal the note already serves stays in the list even if it has ended, with its ending in brackets, such as (Done), so the tick is never lost. That is what makes Endurance the home of "an endurance athlete still racing at seventy" rather than leaving the aspiration floating on its own. An area is allowed to serve nothing — it is a standard you keep up, not a path to an outcome — so the review never asks about an area without one.

### Which area a project is in

Open a project and press **In area…** at the top. Pick an area, for example Health. The button then says **In Health**, in pink. A sub-area is listed after its own area, as **Health › Yoga**. **In no area** takes the project out again, and **Open Health** goes to the area.

- The same list is on the right-click menu of a project in the **Projects** list (press and hold on the iPhone) › **In area**.
- On the **New** screen, a new project has the same **In area…** button. Its list has a field on top: type to find an area, or type a new name and press **Add area**. A name already in use chooses that area; no second one is made.
- It is kept in the note's settings block as `area: Health`. You can also write that line yourself.
- **Only this line puts a project in an area.** A `[[Health]]` link in the project's text, or Health in its `related:` line, links the two notes, but the project is not in Health because of it.
- If the line names an area that does not exist, for example after a spelling mistake, the button shows the name in grey, and its list says **No area is called …**. Pick the right area to fix it.
- If the area it names has been archived, the button says **(archived)** after the name, and its list says the area is archived and offers to open it.
- While notes are still coming from iCloud, the button is orange, and its list says the area may still be coming from iCloud instead of **No area is called …**. Wait for it to arrive before you change anything.
- On the **Map**, the project sits under the area you chose. The **Projects** list does not change: it stays grouped by aspiration.

### Find in a note

Since build 315. On the Mac press **⌘F**, or choose **Edit › Find in Note**. A find bar appears above the text: type a word, and use the arrows, Return, or **⌘G** and **⇧⌘G** to go to the next and the previous place. The bar shows how many places it found. On the iPhone open the note's **…** menu and choose **Find in note**. The find bar belongs to the text you edit, so a note in **Read** is turned to **Edit** first, and stays in **Edit**. To search all notes, use **Search** (**⇧⌘F** on the Mac).

Since build 316 the iPad has it too: the toolbar over an open note has a **Find in note** button, a magnifying glass, right after the pencil. It opens the same find bar as on the iPhone. On the iPhone, while the find bar is up, the top bar is solid, so the note's title no longer lies on top of the text.

### Share a note

Since build 315. Choose **Share…** (in the note's toolbar on the Mac and the iPad, between **Archive** and **Delete**; in the **…** menu on the iPhone) and pick one:

- **As PDF** makes A4 pages that look like **Read**, with tasks as boxes and dates like 2026-11-13. The pages are always light, also at night.
- **As plain text** is what you wrote, without the settings block at the top.
- **The file itself** is the note's own .md file.

PARAGON always hands over a copy, never the note in your vault, so nothing another app does can change your note. What you typed last is saved first. On the Mac, **Show in Finder** in the same menu shows where the note's file is.

### A notebook for a Resource

Since build 343. A note can point to a notebook in Google's NotebookLM. The same notebooks also show in the Gemini app, as "notebooks in Gemini". Google gives other apps no way to read a notebook, ask it a question or add a source to it. So PARAGON does the two things it can do: it keeps the link, and it hands over a copy of the note. There is no deeper link, because Google leaves no door open for one.

**The link.** The note carries one line in its settings block (the `---` block at the top): `notebook: https://notebooklm.google.com/notebook/…`.

- Only addresses on **notebooklm.google.com** or **gemini.google.com** are accepted, and only with https. If you leave "https://" out, PARAGON adds it.
- Anything else is refused with this message: "That is not a notebook address. Copy the link from the notebook's Share button in NotebookLM or Gemini. It starts with notebooklm.google.com or gemini.google.com."

**The Notebook menu.** It has its own hand-drawn mark, a notebook with rings on its left edge (not the chain link of Linked notes), and the word "Notebook". The items have marks too: **Open notebook** the open-link arrow, **Send to notebook** the share mark, **Link a notebook…** and **Change notebook link…** the pencil, **Remove notebook link** the minus. On the Mac and the iPad it sits in the note's toolbar, beside **Share…**. On the iPhone it is inside the note's **⋯ More** menu, as a sub-menu **Notebook**. It shows on every Resource note, and on any other note that already has a link, so a Resource you moved to the Archive keeps its way to the notebook.

- **Open notebook** shows only when the note has a link. It opens the notebook in NotebookLM, or in the web browser.
- **Send to notebook** works in a different way on each device:
  - **iPhone and iPad:** PARAGON makes a PDF copy of the note (the same PDF as **Share… › As PDF**) and opens the share list. You pick NotebookLM there and choose the notebook. The NotebookLM app must be on the phone.
  - **Mac:** there is no NotebookLM app on the Mac. PARAGON copies the note as plain text (no settings block and no hidden task codes, the same as **Share… › As plain text**) and opens the linked notebook in the web browser. With no link yet, it opens notebooklm.google.com, your list of notebooks. A message says: "Note copied. In the notebook, choose Add source, then Copied text, and paste."
- **Link a notebook…** (the note has no link) or **Change notebook link…** (it has one) opens a small window with one field, "Notebook address", and the buttons **Cancel** and **Save**. If the clipboard already holds a notebook address, the field is filled with it. On the Mac, Escape is Cancel.
- **Remove notebook link** shows only when the note has a link. It removes the `notebook:` line.

**Rules.** The note itself is never changed by **Send to notebook**. Setting the same link again saves nothing. The other lines of the settings block, and the text, are never touched by any of these buttons.

**Details, the path line, pins and the Map (since build 393).**
- **Details.** The fold above a note's text reads **Details** (before: "Settings block hidden"). Chevron right = folded, down = open.
- **Path line.** Under the title band, one line such as "Healthy body › Kungsleden 2027 › Buy boots". Each name before the last is a button in its colour that opens that note; the note's own name is plain; "›" is faint. It scrolls sideways when long. It goes up through the goal, then a project's area, then an area's parent, at most 4 names. A note that serves nothing has no line. The old plain "Serves <goal>" fact is gone; the **Serves…** button that sets it stays.
- **Pin and Unpin.** A note is pinned by `pinned: true` in its settings block, so the pin follows to every device. **Pin** / **Unpin** are words only, no pin mark: in the iPhone note's **…** menu, as a text button in the Mac and iPad note toolbar, and in the context menu of note rows (not for Inbox notes; a pinned row says **Unpin**). At most 5: the sixth says "5 notes are pinned. Unpin one first." Notes in Work cannot be pinned. Pinned notes are listed A to Z. Where they show: see **Finding things again**.
- **Show on the Map.** The note's **…** menu on the iPhone, the context menu of rows (note list, **Projects**, **Areas**, **Goals**, **Aspirations**), and **Go › Show on the Map** on the Mac and iPad (no key). Only for notes that have a box on the Map: not daily notes, not Work. The Mac opens the Map window, the iPad and iPhone the Map screen. The box is scrolled to the middle and lit with a soft fill in its colour for about 2 seconds, no ring. Since build 394 the Map opens at full size (100 %) at least, and the box stays chosen: its links lit, the rest pale, its name and what it serves in the line at the foot.
- **Icon chip.** The icon you chose sits on a soft filled square in the note's colour (before, a 1-point ring). A project with no icon shows the project flag in its status colour (before, an 8-point dot).
- Not seen yet: all of this on a real iPhone.

## The Projects list

The **Projects** page has four views (since build 344). A switch at the top has four parts, each with a mark and a word: **By goal**, **List**, **Board** and **Cards**. On the Mac it is in the top bar, and Command-Option-1 to 4 choose the parts. On the iPhone it is a strip under the title. PARAGON remembers the last view you used, on each device. The chosen part is full green with white words.

### The four views

- **By goal.** The page as it always was: projects grouped by what they work towards (described below).
- **List.** Every running project and every project on hold, one line each. The columns are **Project**, **Goal**, **State**, **Next** and **Deadline**. It opens sorted "needs a look first": projects with a late date (an overdue task, a deadline that has passed, or a deadline after its goal), then running projects with no next action, then running projects with a next action, then projects on hold. Inside each group the soonest deadline comes first, then your own order. Click a column heading to sort by it; click it again to turn the order round. Click a line to open the project; right-click gives the same menu as in **By goal**. Done, missed and dropped projects are not in the List.
  Since build 345, above the column headings, a small button with the dashed ring says, for example, **5 need a next action**. That is how many running projects have no next task: all their tasks are finished, they only wait for somebody, or they have no tasks yet. Press it and the List shows only those projects; the button turns full green with white words and says **Showing 5 that need a next action · Show all**. Press it again to see all projects. When no running project needs a next action, the button is not shown. Projects on hold are never counted. The filter is not remembered: the List opens showing all projects.
- **Board.** Four columns: **Needs a look**, **Running**, **On hold** and **Done**. **Needs a look** holds running projects with a late date, the same rule as the orange "needs a look" count. Drag a card onto **Running**, **On hold** or **Done** to change its state. **Done** records the day it ended, like **Mark done**. You cannot drop a card on **Needs a look**: a project comes there by its dates. Missed and dropped projects are not on the Board. Since build 345, on the Mac (and on an iPad with a pointer), when the pointer rests on a card, the card shows the project's 8-week bars under its words (the same small green bars as in **By goal**: tasks finished each week for the last 8 weeks, newest on the right; a grey stub is a week with nothing finished) and the words **Finished in 8 weeks: N**. When the pointer leaves, they go away. A project with no finished task that has a date shows **Nothing finished in 8 weeks**. On the iPhone there is no pointer, so the cards look as before.
- **Cards.** Larger boxes in a grid, one for each running or on-hold project. A box shows the icon, the name, a progress bar with "5 of 8", the deadline with the days left (orange when it has passed on a running project; red before build 424), and the goal. Click a box to open the project.

### By goal

The **By goal** view groups your projects by what they work towards.

- **Under an aspiration.** A project that serves an aspiration, or serves a goal with a date
  that serves an aspiration, sits under that aspiration's heading. The heading is in the aspiration's gold, with
  the star and the count. The aspirations come in the same order as in **Aspirations**.
- **Not linked to an aspiration.** The project serves a goal, but that goal has no aspiration
  yet, or the `goal:` line names a goal that cannot be found (drawn with a dashed line). To fix
  the first, go to **Goals** and press **Give it an aspiration** under the goal. To fix the
  second, right-click the project (press and hold on the iPhone) › **Serves** and choose a goal.
- **Projects with no goal.** No `goal:` line at all. Right-click the project (press and hold
  on the iPhone) › **Serves** to give it one. This is not an error; the list only says so.
  Its heading is grey.
- **Done**, **Missed** and **Dropped** at the bottom, folded at first. An empty group is not
  shown. A project that says `status: archived` but is still in the Projects folder gets an
  **Archived** group at the very end.

A group's heading is a 17-point heading in the colour of what it is: the aspiration's gold,
grey for **Projects with no goal**. The count sits beside it, and there is no band behind it.
Press a heading to fold the group or to open it again.

Above the groups, one line speaks for the whole list: bars for all projects together, how many
tasks were finished in the last eight weeks and this week ("14 tasks finished in 8 weeks · 2
this week"), and "⚠ 1 needs a look" in orange when a project has a date that has passed or
a deadline after its goal's target date.

### What a row says

Each project is one row, like every other list in PARAGON. Every row has the same height, whether it has an icon or a dot (since build 344). On a wide window a row stops at a reading width of 680 points, so the capsule and the bars sit a short way from the words. From left to right:

- The **mark**: the project's own icon, or a small green dot until you pick one. On
  **Automatic** the colour is green while the project is running or done, and grey when it is
  on hold, missed, dropped or archived. See **Your own icon** below.
- The **name**, on one line.
- One quiet **second line** in grey: how far it has come, then what it needs. Since build 344 each piece has a small mark before it (see **Signs in this app**): the ticked list for the number of tasks, the ring for the next task, the ticked ring for "All N finished", the dashed ring for "No next action", the hourglass when every task waits for somebody, plain words for how long the next task takes (since build 424; before, a clock face), the calendar for its date, the pennant for the deadline, the warning triangle for "2 overdue" (since build 424 "Due after its goal" is plain words), the target for the goal, and the flag on a finish line for "Ended …".
  - **0 of 2 · Next:** and the task to do next. That is the open task marked `#next`, or else
    the first open task in the note. When every task is ticked but a subtask under one of them
    is still open, it is that subtask. The Goals and Aspirations screens and **Plan** use the
    same rule. The `#next` itself is not shown there. A line you are waiting on somebody else
    for is never the next task, not even with `#next` on it (see **Waiting for** under **All
    actions**).
  - **All 15 finished · No next action** (or **Its one task is finished**): every task is
    ticked, but the project still says it is active. Either mark it done, or write its next
    task. The grey is on purpose; the weekly review is where this is asked with orange.
  - **Its one open task is waiting for someone · No next action** (or **All 3 open tasks are
    waiting for others**): every task that is still open is a line you are waiting on somebody
    else for. There is nothing there for you to do yourself, so no task is "next". It does
    not say "finished", because the project is not.
  - **No tasks yet**.
  - A project that has ended says the day instead, for example **Ended 2026-10-20 · 2 tasks
    finished** (see **Finished projects, newest first**).
- **Weekly bars**, at the right of the row: eight small green bars, the tasks finished in
  each of the last eight weeks, with this week on the right. A week is Monday to Sunday, as
  in the weekly notes. A task counts on the day in its `@done(…)` mark; subtasks count too.
  A project where no finished task carries a date shows no bars.
- A small **capsule** at the right edge when the project is **Paused**, **Done**, **Missed**
  or **Dropped**.

The goal it serves, the deadline, the tags and the next task's date are all in the project's facts panel, at the top of the note.

A heading shows an orange ⚠ and a number when a project in it has a date that has passed or
a deadline later than its goal's target date. "No next action" is never orange.

### Finished projects, newest first

- In **Done**, **Missed**, **Dropped** and **Archived**, the project that ended last is at the top.
- The order comes from the `ended:` line, the day you marked the project. Two projects that ended on the same day keep your own order.
- A project that ended before build 262 has no `ended:` line. Those sit at the bottom of their group, in your own order.
- Each row in these groups says the day it ended in its second line, for example **Ended 2026-10-20 · 2 tasks finished**. The year is always part of the date (since build 309). A project with no day shows no date there.
- The **Done** heading also says how many of the projects in it ended this year, for example **Done 6 · 4 this year**. When the two numbers would be the same, only the second is shown: **Done · 1 this year** (since build 309; before, "Done 1 · 1 this year"). "This year" means since 1 January. Only projects with an `ended:` day are counted. A project you have archived is no longer in the Projects list, so it is not counted. When none ended this year, nothing is shown.
- **Missed** and **Dropped** do not get this count. Only the order and the day.
- A finished row does not show a next task, so the day it ended is the only date on it.
- To change the day of a project in **Done**, **Missed** or **Dropped**, open the project and press the line under its header (see **How a note stands**). In **Archived** there is no such line: change the `ended:` line in the note's settings block.

### What you can do from the list

- **Click** a project to open it, as before.
- **Right-click** (press and hold on the iPhone): **Rename…**, **Serves**, **In area**, **Set active**,
  **Mark done**, **Mark missed**, **Mark dropped**, **Put on hold**, **Archive** and **Move to
  Trash…**. Only the lines that would change something are shown. A project you mark done
  moves into **Done** at the bottom of the list, where the projects are in the order they
  ended (see **Finished projects, newest first**).
- **Drag** a project up or down inside its group to arrange it by hand. A drag never moves a
  project into another group, and the projects in the other groups keep their places. The
  order is written into the note as `order:`, so the Mac and the iPhone agree. **Done**,
  **Missed** and **Dropped** cannot be arranged: they are in the order the projects ended.
- Drop a task from another list onto a project to move the task into it.
- **Search** in Projects shows the plain list of every project, as before. While a search is
  shown, projects cannot be dragged: the list then holds only the matches, so a new order could
  not be worked out for the rest.

The number beside **Projects** in the sidebar counts every project except those marked Done,
Missed, Dropped or archived. A project on hold is counted.

### Your own icon

Each project, area, goal, aspiration and resource can have its own icon. Open the note and press **Icon…** at the top, right after the kind of note (**Projects**, **Areas**, **Goal with a date**, **Aspiration** or **Resources**). On the Mac and the iPad, a goal or an aspiration opens on its page first, and there **Icon…** is in the heading of the facts panel, beside the words **Goal with a date** or **Aspiration**. On the iPhone, press a goal with a date or a resource to open it. For an aspiration, press and hold its row and choose **Open the note**. A picker opens. From the top:

- **Colour**: **Automatic** and fifteen colours. **Automatic** is the colour of the kind of note: green for a project, pink for an area, gold for a goal with a date (a deeper gold for an aspiration), blue for a resource. Each colour is a small tile with the icon on it, so you see how it will look.
- **Icon**: a field called **Find an icon**, then **No icon**, then the icons in groups. They are the 134 hand-drawn icons (**Hand-drawn · Travel**, **Hand-drawn · Outdoors** and so on). Since build 311 Apple's symbols are no longer offered (before, about 305 of them came after the hand-drawn ones). A note that already has an Apple symbol keeps it until you change it. The cross that clears the field is hand-drawn too.
- **Find an icon** searches the names and some words that are not shown. English and Swedish words both work: **bike** and **cykel** find the same icon.
- One press on a colour, an icon or **No icon** is a choice. It is written to the note at once and the picker closes. To change the colour and the icon, open the picker twice.
- **Cancel** closes the picker and writes nothing. So does the Escape key on the Mac, when the search field is empty. (While something is typed there, Escape empties the field first.)
- **No icon** takes the icon away. The colour you chose stays. On a project, an area or a resource the tile then shows the first letter of the name. On an aspiration or a goal with a date it shows the star or the target on your colour. Press **Automatic** to take the colour away as well.

Where the icon is shown:

- At the left of the project's row in the **Projects** list, and in front of each project on its area's page.
- At the left of an area's row in the **Areas** list, and in front of a sub-area's row on its parent's page.
- At the left of a resource's row in the **Resources** list. A resource with no icon keeps its thin blue line.
- On an aspiration or a goal with a date, **instead of the star or the target**: at the left of its row in the **Aspirations** and **Goals** lists, at the top of the aspiration's page, in front of each goal in an aspiration's chain, and on the goal rows in steps 4 and 5 of the **Weekly review**. A goal with no icon keeps its star or target. A goal with only a colour shows its star or target on that colour.
- In **Recent**, in the **Archive** and when you search inside a list, where the row's thin coloured line is replaced by the icon. A note you put in the **Archive** keeps the icon it had; you can no longer choose a new one for it.
- In the button at the top of the note itself. It says **Icon…** in a dashed grey capsule until something is chosen. Once something is chosen, the button is the tile itself, 24 points, with a thin ring in the note's colour just outside it. A screen reader says "Icon: Star" or "Icon: Target" for a goal that has only a colour.

The **Map**, the sidebar, the **Search** screen and the lists of linked notes keep the symbols for the kind of note (the flag, the four squares, the books, the star and the target). There the symbol tells you what kind of note it is, and an icon of your own would hide that.

**To go back to the star or the target:** press **Icon…** on the goal or the aspiration, then **No icon**. The star or the target comes back, drawn on your colour if you chose one. To lose the colour as well, open the picker again and press **Automatic**.

An icon replaces an emoji:

- A project that already has an emoji from an earlier version keeps showing that emoji. Nothing is changed in a note you do not touch.
- When you choose an icon, a colour or **No icon** for that project, the old `emoji:` line is removed from the note. The picker is the only button that gives a project a mark.
- Pressing **Automatic** when the colour is already **Automatic** changes nothing, so the old emoji stays.

The choice is kept in the note's settings block, for example `icon: hand:bike` and `icon-colour: blue`. With **Automatic** there is no `icon-colour` line. You can also write the lines yourself: `hand:` and the icon's key, or `symbol:` and the name of an Apple symbol, for example `symbol:figure.run`. A line PARAGON cannot read, for example an icon from a newer version, stays in the note and is shown as a dashed circle.

## An area's page

Open an area, for example Health. Above its text there is a part that shows what the area holds and whether work in it is moving. Press **Icon…** at the top of the note to give the area its own icon and colour; see **Your own icon**.

- **Standard**: at the very top, the first sentence of what "good" looks like in this area, for example "Three runs a week, one rest day, a yearly check-up." It shows two lines at most. When there is more, it ends with "…".
- Press **Standard…** and the whole text opens right there. Write it, then press **Save**. **Cancel** closes the box and writes nothing.
- When no standard is written, a dashed grey line says **No standard written yet**, and the button says **Write the standard…**.
- The question the Area template puts under **Standard**, "What does "good" look like in this area?", is not a standard. It counts as nothing written. The same goes for the question in your own Area template, if you have reworded it.
- The standard is kept in the note's text, under the heading `## Standard`. **Save** puts your words in place of the question. A note with no such heading gets one, above its first section. Writing it by hand in the note's text works as well.
- **Save** with an empty box takes the standard away, heading and all. When no standard was written, it changes nothing, so the template's question stays.
- If the standard was changed on your other device while the box was open, nothing is written. An orange line says what it is now, and your words stay in the box. Press **Save** again to use yours instead.
- **Weekly bars**: eight small pink bars, the tasks finished in each of the last eight weeks, in the area itself and in every project in it. Beside them, for example, "14 tasks finished in 8 weeks · 2 this week". A week is Monday to Sunday. When no finished task carries a date, no bars are shown. When the last finished task is older than eight weeks, the bars are left out too, and one grey line says when it was, for example "last task finished about 3 months ago".
- **Projects in this area**: every project whose **In area…** names this area, in the order you arranged them in the **Projects** list. The number beside the heading says how many.
- Each project shows its tile with its icon, its name and what it needs, in the same words as its row in the **Projects** list: **Next:** and the task to do next, **All 3 finished** and a grey **No next action**, **All 2 open tasks are waiting for others** and a grey **No next action**, or **No tasks yet**.
- "2 overdue" is orange (red before build 424): open tasks in the project whose date or deadline has passed (deadline since build 325). The deadline is orange once it has passed, and grey before that. A project on hold says **On hold**.
- Projects that are done, missed, dropped or archived are not listed. One line under the list says how many there are.
- **Press a project** to open it. To come back to the area, press ⌃⌘← on the Mac, or the back arrow at the top on the iPhone.
- **Right-click** a project (press and hold on the iPhone) for **Serves**, **In area**, **Set active**, **Mark done**, **Mark missed**, **Mark dropped** and **Put on hold** — the same lines as in the **Projects** list.
- **Add a project…**, beside the heading, makes a new project that is already in this area. Write the name and press **Add project** or Return. You stay on the area, and the new project is listed at once.
- If a project with that name is already there, the box says so in orange and keeps your words. **Cancel** closes the box and makes nothing.
- **Sub-areas**: under the projects, one row for each sub-area, like "Yoga · 1 project · 3 open". The open number counts the open tasks in the sub-area and in its projects. Press the row to open the sub-area.
- The projects of a sub-area are listed on the sub-area's own page, not on its parent's, so each project is shown in one place. Their finished tasks are in the sub-area's bars too.
- Press **Projects in this area** to fold the list away, and press it again to bring it back. The choice holds for every area. **Add a project…** stays beside the heading while the list is folded. The sub-areas fold away with the list; the orange iCloud line stays.
- On the Mac the list is never taller than a short box. When there are many projects, scroll inside it; the text of the note keeps its room below.
- Only the `area:` line puts a project here. A project that only has `[[Health]]` in its text is not listed. See **Which area a project is in**.
- While notes are still coming from iCloud, an orange line under the heading says that more projects may appear. It stays on screen when the list is folded.

## Sub-areas

**Making one.** Open the area note and click **Part of…** in the top row, then pick the area it belongs to. "Not part of another area" takes it back out. The same choices sit on the right-click menu of an area in the list (long-press on the phone), and **New › Area** has a **Part of** chip for making one from the start.

A sub-area is an ordinary area note with one extra line in its frontmatter, `parent: Health`. That means it behaves like any other area:

- Its own tasks and its own list in Apple Reminders.
- Its own box on the Map, drawn under the area it belongs to.
- A destination of its own in the Inbox "File it" column and in a task's **Move to** menu, where it reads "Health › Mobility".

In the Areas list a sub-area is indented under its area, and the chevron on the area folds its sub-areas away. Dragging to arrange works inside a family: a sub-area moves among its brothers and sisters, an area among the other areas. The note itself shows **Part of Health** at the top — click it to go there. The parent's own page lists its sub-areas under its projects, one row each; see **An area's page**.

Any area can be picked as the parent. Picking one that is already a sub-area lifts it up a level first, since areas nest one level only — asking for "Yoga under Mobility" means Mobility is the level above.

## Tasks

Tasks are ordinary list lines inside the notes:

- `- [ ] Book the hotel` is open
- `- [x] Book the hotel @done(2026-09-06)` is done
- `- [-] Cancelled` and `- [>] Moved to another day`
- `>2026-09-10` sets a date, `>2026-09-10T14:30` a date with a time of day. You do not have to type the time: the **At** line in the date window writes it (see **The date window and its At line**).
- `@deadline(2026-11-20)` sets a deadline: the day the task must be finished by (since build 316). See **A deadline besides the date**.
- `!`, `!!`, `!!!` set the priority
- `~45m`, `~1h` or `~1h30m` says how long the task takes. Picking on **Today** asks for it before it plans a task, adds up what you picked, and **Plan** makes each block that long. The small button on the right of a task row writes it for you. Since build 337 the dashed **How long?** button is shown only in the **Actions** column of **Plan**, where the time matters (from build 312 to 336 it was also shown while you pick on **Today**; while you pick, **Pick** on a task with no time already asks "How long?", so the button was a second way to the same question). Everywhere else (**Today** when you are not picking, **Actions**, the pages of projects and notes, **Close the day**, **Inbox**, **Weekly review**) a task shows its time only when it has one, such as **45 min** (while picking too); to give it one there, right-click the task (hold it on the iPhone) and choose **How long**. Before build 312 **How long?** was on every task with no time, in every list. **Settings › Tasks › Use task times** hides all of it.
- `#tag` adds a tag
- an indented `- [ ]` under a task is a subtask
- `^t3cd432` at the end is the marker the app uses to match the task with its reminder. The editor hides it, so you will only see it in another editor. If it ever goes missing, the next sync puts it back.
  Since build 342 the code is worked out from the note's place and the task's words (see **Steady task codes** under Reminders sync), so every device writes the same one.

While you type, the editor shows what the markdown means: headings grow, task boxes are coloured, a finished task is struck through, dates and tags stand out, and the symbols themselves fade. Nothing in the file changes; it stays plain markdown for NotePlan and every other editor.

### Swiping a task to tick it

Since build 304, swipe a task from the left edge, in any list, to tick it done (Today, Actions, Search, Inbox and the others). A full swipe ticks it at once. On the iPhone and iPad you feel the same gentle tap as when you tap the circle. On a task that is already ticked the swipe says **Not done** and opens it again. Cancelled tasks have no swipe. On the Mac it works with two fingers on the trackpad.

### Swiping a task to tomorrow

Since build 305, on the iPhone and iPad, swipe a task from the right edge to the left, in any task list, to move it to tomorrow. A full swipe moves it at once, and a message "Moved to tomorrow." appears at the bottom with an **Undo** button for about eight seconds (since build 306). **Undo** gives the task its old date back, or no date if it had none; it only does so if the task still has the date the swipe gave it. The task keeps its time of day (a call at 14:00 becomes a call at 14:00 tomorrow) and its repeat rule, and **Undo** never changes the time of day. Finished and cancelled tasks do not offer it. Swiping from the left still ticks a task done. Since build 306 the same right-edge swipe works on lines in the **Inbox**: a **Tomorrow** button with the sunrise mark, in the evening colour, and a full swipe moves the line at once, with the same message and **Undo**. Only open lines have it. On the Mac the right-click menu's date options are as before.

### Swiping a task to focus on it

Since build 316, the swipe from the right edge shows 2 buttons: **Tomorrow** and, beside it, **Start the clock**. **Start the clock** starts the focus timer on that task, like **Start the clock** in the menu. **Tomorrow** stays first, and a full swipe still means **Tomorrow**. On the Mac the same swipe works with two fingers on the trackpad. Also on the Mac, when the pointer is over a task's row, a small timer button shows at the right end of the row; a press starts the clock. **Focus** is not offered on a finished task, on a task in a Work note, or on a line in the **Inbox**.

### Ticking a task in the note's text

In Edit, the box of every task line can be pressed: tap it on the iPhone and iPad, click it on the Mac. It works exactly like ticking the task in a task list. The box becomes `[x]` and the line gets the done date, so Reminders sync and the Done list see it. A repeating task gets its next copy below its own steps (build 426). Pressing a ticked or cancelled box opens the task again. Pressing anywhere else in the line only puts the cursor there. The box is drawn a little bolder, in the note's colour, so you can see it is a button.

On the iPhone and the iPad, a slim bar sits above the keyboard while you type in a note. Its checkbox button turns the line the cursor is on into a task, or a task back into an ordinary line; the other buttons are described next. On the Mac there is no bar: type `- [ ] ` as before, or click the box.

### Bold, italic, strikethrough and headings

The note file stays plain markdown, but while you write it looks finished: **bold** is bold, *italic* is italic, ~~struck through~~ text has a line through it and headings are big. The marker characters (`**`, `*`, `~~` and the `# ` of a heading) are hidden on every line except the one the cursor is on; on that line they show faintly so you can still edit them. On the iPhone and iPad, when you are not typing in the note, all markers are hidden.

On the iPhone and iPad the bar above the keyboard has these buttons for it:

- **B** makes the selected text, or the word the cursor is in, bold. Pressed again on bold text it takes the bold off.
- **I** does the same for italic.
- **S**, the letter S with a line through it, does the same for strikethrough. In the file it is `~~` around the text.
- With no word at the cursor, B, I and S put in an empty pair and leave the cursor between, ready to type.
- **H** steps the line: plain, big heading, middle heading, small heading, plain again.

At the end of the bar there are also a pencil button, for drawing a sketch, and a photo button, for adding a photo (see **Sketches and photos**).

On the Mac the Format menu has Bold (Command-B), Italic (Command-I), Strikethrough (Shift-Command-X) and Heading (Option-Command-H), with the same rules.

**Very large notes (since build 308).** While you type, only the lines you changed are restyled; the whole note is restyled 0.4 seconds after your last key. A note of several thousand lines stays quick to type in, and a short note behaves as before.

### Sketches and photos

**Pictures in the text.** A picture link in a note, to a file in your vault (`.png`, `.jpg`, `.jpeg`, `.heic` or `.gif`), shows as the picture itself, right where the line is, while you write. This is the same on the iPhone, iPad and Mac, and it covers sketches, photos and pictures added in Obsidian. You do not see the link text, but the file still holds the normal markdown link, so other apps show the picture too. The picture is as wide as the text at most, and at most 320 points tall, with rounded corners. A picture that iCloud has not sent yet shows a small grey box, **On its way from iCloud**.

**Pressing a picture.** A sketch on the iPhone or iPad opens the drawing page, so you can draw on it again; **Done** saves over it. A photo, or any picture on the Mac, opens bigger; press **Done** to close it (Escape on the Mac).

**Removing a picture.** Put the cursor right after the picture and press Backspace (Delete on the Mac). The picture and its link go from the note. The picture file stays in its folder.

**Sketches (iPhone and iPad).** Press the pencil button at the end of the bar above the keyboard. A drawing page opens with Apple's own tools: pen, marker, pencil, eraser, lasso, colours and ruler. Draw with Apple Pencil or with your finger. **Cancel** throws the sketch away. **Done** saves it. The sketch goes into the **Sketches** folder of your vault, as a picture (PNG, for example `Sketch 2026-11-11 114005.png`) and a drawing file (`.drawing`) with the same name, which lets you draw on it again later. A line like `![Sketch](../Sketches/Sketch%202026-11-11%20114005.png)` goes into the note where the cursor was. The Mac cannot draw, because it has no Pencil. A sketch opened to draw on has a **Copy words** button at the top, like a photo. PARAGON reads the handwriting in sketches too, so search finds it; after you draw on a sketch again, its new words are read straight away.

**Photos (iPhone and iPad).** Press the photo button, beside the pencil. Choose **Take photo** (the camera; the phone asks once if PARAGON may use it) or **Choose photo** (your photo library, no permission needed). The photo is saved as a JPEG, longest side 2048 pixels, in the vault's **Photos** folder, for example `Photo 2026-11-11 123005.jpg`. A line like `![Photo](../Photos/Photo%202026-11-11%20123005.jpg)` goes into the note where the cursor was, and the photo shows at once.

**Captions.** The alt text of a picture (the words in `![My caption](…)`) shows as a small grey line under the picture, on the iPhone, iPad and Mac. The default words **Sketch**, **Photo** and **Picture**, and empty alt text, show no caption. To set one, right-click (or Control-click) the picture on the Mac, or press and hold it on the iPhone and iPad, and choose **Caption…**. A small window has a text field, **Cancel** and **Save**. **Save** writes the words as the picture's alt text, so Obsidian and other markdown apps show the same caption. Clearing the field removes the caption.

**Copy words (iPhone, iPad and Mac).** **Copy words** puts the words PARAGON read in a picture on the clipboard, to paste anywhere. You find it in three places: a **Copy words** button at the top of the picture opened big; in a note's text, press and hold the picture (iPhone and iPad) or right-click it (Mac), where it sits in the same menu as **Caption...**, **Show words** and **Make tasks**; and in the **Pictures** gallery, press and hold (iPhone and iPad) or right-click (Mac) a thumbnail. If the words have not been read yet, PARAGON reads the picture right then. A picture with no words says **No words found in this picture**. A short note, **Words copied**, confirms it. The note and the picture file are not changed. **Select part:** a picture opened big has a **Select part** button at the bottom. Press it, then drag a box over just the words you want; when you let go, only the words inside the box are read and copied, and it says **Words copied** (or **No words in that part**). Press the button again (it reads **Stop selecting**) to leave without copying. It works for photos and pasted pictures; on the iPhone and iPad a sketch opens for drawing, so there use the **Copy words** button.

**Show words (iPhone, iPad and Mac).** Press and hold a picture in a note (right-click on the Mac) and choose **Show words**, in the same menu as **Caption...**, **Copy words** and **Make tasks**. The words PARAGON read in the picture are written into the note right under the picture, as a quote: each line starts with ">". They can be read, edited and searched like normal text. If the words have not been read yet, PARAGON reads the picture right then. A picture with no words says **No words found in this picture**, and nothing is written.

**Zooming a picture.** On a picture opened big, pinch with two fingers (or pinch on the Mac trackpad) to zoom in, up to 5 times. While zoomed, drag to move around. Double-tap to go back to normal size; at normal size a double-tap zooms in to 2.5 times. **Done** (Escape on the Mac) closes it. While you select part of a picture, the zoom goes back to normal.

**Make tasks (iPhone, iPad and Mac).** Press and hold a picture in a note (right-click on the Mac) and choose **Make tasks**, in the same menu as **Caption...**, **Copy words** and **Show words**. PARAGON reads the words in the picture and writes each line as an open task (a line starting with "- [ ]") straight under the picture in the note. Handy for a photo of a handwritten list or a whiteboard. The tasks are normal tasks: tick them, edit them, search them. If the words have not been read yet, PARAGON reads the picture right then. A picture with no words says **No words found in this picture**, and nothing is written.

**Words marked on a picture.** After you have searched for words (in **Search**), open a picture big (tap it in a note or in the **Pictures** gallery). The places on the picture where those words are get soft tinted boxes. The boxes stay on the words while you pinch to zoom and move the picture. If you have not searched, there are no boxes.

**Pictures from Finder (Mac).** Drag picture files (`.png`, `.jpg`, `.jpeg`, `.heic`, `.gif`) from Finder into a note. Each is copied into a **Pictures** folder in your notes folder (new, made when needed), with the same file name, or "name 2.jpg" if that name is taken. Its line goes where you dropped it. The original file stays where it was. Since build 318 the file name is made safe first (a name like `Scan (1).png` used to break the link), and a PDF can be dragged in the same way: it goes into the **Attachments** folder and shows as a row. See **Pictures and PDFs in a note**.

**Pasting a picture (Mac).** Copy a picture (a screenshot, or an image copied from Safari, Preview or Photos), put the cursor in a note's text and press Command-V (or **Edit › Paste**). The picture is saved as a PNG in the **Pictures** folder of your notes folder, named like `Pasted 2026-11-11 15.42.07.png` (a number is added if that name is taken), and its picture line goes where the cursor is. It shows at once, like any other picture. If you copied picture files in Finder, pasting copies them into **Pictures** too, like dragging them (see above). If the clipboard holds text, the text is pasted as text: text wins.

**Pasting a picture (iPhone and iPad).** Copy a picture, press and hold in a note's text and choose **Paste** (on an iPad keyboard, Command-V). The picture is saved as a JPEG, its longest side at most 2048 points, in the **Pictures** folder of your notes folder, named like `Pasted 2026-11-11 154207.jpg` (a number is added if that name is taken), and its picture line goes where the cursor is. If the clipboard holds text, the text is pasted as text. The Mac keeps saving PNG.

**The Pictures gallery.** A note with two or more pictures shows a **Pictures** row above its text, on the iPhone, iPad and Mac. It has a small square thumbnail (about 64 points) of every picture in the note, in the order they appear, and the number of pictures beside the heading. Press the heading to fold the row away or open it again; PARAGON remembers it. Press a thumbnail to open that picture bigger, as pressing the picture in the text does (press **Done** to close it, Escape on the Mac). A note with one picture, or none, shows no gallery.

Press and hold a thumbnail (iPhone and iPad) or right-click it (Mac) and choose **Copy words** to copy the words in that picture (see below).

**Searching the gallery.** The **Pictures** panel has a small **Search pictures** box. Type, and only the pictures whose words contain everything you typed are shown (capital letters do not matter). Clear the box to see all pictures again. If none match, it says **No picture has these words**.

**Sorting the gallery.** Drag a thumbnail onto another to change the order. On the Mac, drag with the mouse; on the iPhone and iPad, press, hold and drag. The pictures move in the note's text too: each picture takes the place of another, and the text around them stays where it was.

### Long press on a task's box

Long-press a task's box in the note text (right-click it on the Mac) for a small menu:

- **Cancel task**: the box becomes `[-]` and the line is struck through, like Cancel elsewhere in the app.
- **Move to tomorrow**: the due date becomes tomorrow and keeps its time of day, the same rule as Reschedule.

Undo takes either back.

### Return continues a list

Press Return on a task line and a new empty task starts below it with the same indent, like Apple Notes. Text after the cursor moves onto the new task. Press Return on an empty task line and the box goes away and the list ends. Plain bullets (`- `, `* ` and `+ `) work the same way, and the new line gets the same bullet. Numbered lists work too: Return on `1. milk` starts `2. ` on the next line with the same indent, and `1)` becomes `2)`. Return on an empty numbered line removes the number and ends the list. With the cursor before the box, Return works as before.

The task box under the note header shows the same tasks as a checklist. Ticking there edits the line in the file. Its header row has a **Hide finished** switch (also in Settings › Tasks) that leaves out what is done or cancelled; a finished task with open subtasks always stays visible, and nothing is removed from the file.

Right-click any task, anywhere in the app — long-press on the phone — for the task menu:

- **Reschedule**: Today, Tomorrow, Next Monday, In a week, Pick a date, Remove date. **Pick a date** opens the date window, where you can also give the task a time of day. The quick choices change the day only and **keep the time**: a call at 14:00 moved to tomorrow is a call at 14:00 tomorrow. **Remove date** takes the time off with it.
- **How long**: 3 min, 5 min, 10 min, 15 min, 30 min, 45 min, 1 h, 1 h 30, 2 h or 3 h, or **No time**. Only there while **Use task times** is on in Settings.
- **Waiting for…**: you handed this task to somebody else. A small window asks **Who?** and the line goes into the **Waiting for** list under **Actions**. On a line that is already waiting there is also **Not waiting any more**. See **Waiting for** under **Actions**.
- **Deadline** (since build 316): **Pick a date…**, **In a week**, and **Remove deadline** when the task has one. See **A deadline besides the date**.
- **Repeat**: every day, week, 2 weeks, month, 3 months or year. Since build 316 also **On weekdays…**, **Last day of the month**, **Other…** and **Count from the day I finish it**. When you tick a repeating task, the next one appears below it and its steps, with the next date and all steps open again (build 426). In the file this is `@repeat(weekly)`. See **Repeat: the choices**.
- **Make this the next action** (in a project): the task gets a `#next` tag and a badge, and Today shows it as the project's next task in its row under **Projects** (before build 424: under "Next actions"). One per project. It is not offered on a line you are waiting on somebody else for.
- **Someday** (since build 330): puts the task aside. It writes the tag `#someday` on the line, as `#next` marks a next action, so it can be typed by hand too, and it takes the date, the time and the `#next` mark off; a deadline stays. A task already put aside shows **Not someday any more** instead, which takes the tag off. The message after **Someday** is: Put aside for someday. Since build 393 that is the whole message, with a **Show** button that opens **Actions** (before: "Put aside for someday. Find it in All actions under Someday.") A task put aside is never a project's next action, and **Actions** leaves it out until its **Someday** box is ticked. Since build 394 the entry is in the **When** group of the task menu (iPhone, iPad, Mac), second line after **Reschedule**, with the pause mark.
- **Block time for this…**: opens **Plan** with the title filled in.
- **Rename…**: turns the line into a field. Type and press Return. The date, repeat, tags and subtasks stay, and so does the reminder it is linked to.
- **Move to**: the Inbox, any active project or any active area. Since build 331, when there are more than 6 places, it opens with **Suggested** and **Recent** (see **Suggested and Recent in File it** under the Inbox). Subtasks move along. The reminder follows on the next sync. You can also drag the task onto another note in the middle column.

You can also **drag** a task: onto a note in the middle column or onto Inbox to move it, onto a day in the Calendar's month grid or week list to set its date, or onto a day in the weekly note.

### The date window and its At line

**Pick a date**, in the task menu and in the Inbox, opens the date window. It has a field for the date, a calendar, and under them a line called **At**: a small field for the time of day, four quick times (**09:00**, **12:00**, **14:00** and **16:00**) and a button, **No time of day**.

- Press a quick time, or write the time yourself as `14:00` (`9:30` is fine too). The field must be a time: if it is not, a red line says how to write it and **Set** cannot be used yet.
- **Set** is a filled button in purple, with white words. It writes the date and the time together. Return in either field does the same. On the iPhone, while the keyboard is up, a **Set** button also sits above the keys.
- **At** empty means no time of day: the task is due on that date, for the whole day. **No time of day** empties the field; press **Set** to keep the date without a time. It is not the **No time** in **How long**, which takes away how long a task takes.
- **No date** takes the date and the time off.
- The time is written on the task's line as `T14:00` after the date. A task row shows it beside the date, with a small clock.
- **Apple Reminders rings at that time**, for a task in a note that syncs to Reminders. After the next sync, a task you gave a time gets an alarm in Reminders at that time. Before, a task with only a date did not ring. A note marked Not synced, a Resource and a Goal never go to Reminders, so no alarm rings for their tasks.
- The word is **At**, not "Time", because a task's **time** already means how long it takes (`~45m`).

A task with a time is a fixed point in the day. **Plan** draws it at its hour (see **Plan** below), and picking on **Today** keeps that hour free, as long as no note is still coming from iCloud: a task in a note that has not arrived yet cannot be kept free, and the message after the plan button says so. The Calendar section's day draws it at its hour too, as long as the task's own time. 

Since build 315 the same window, with its **At** line, opens wherever a task gets a date: on a task, in the Inbox, behind **Date…** in **Quick capture**, and behind **Day…** in **Close the day**. In Quick capture, **Set** writes the date and the time onto the line you are typing, like `>2026-11-14T14:00`. If the line already has a date, it is changed, not added a second time. In **Close the day**, the window opens on the task's own time, so you can keep it, change it or take it away. A project's deadline, a goal's target date and the day something ended are still a date only: they have no time of day. Before build 315, Quick capture's date window had no **At** line.

### A deadline besides the date

Since build 316 a task can have 2 days. Its **date** is the day you plan to do it. Its **Deadline** is the day it must be finished by. Before build 316 only a project had a deadline.

- **To set it**: right-click the task (hold it on the iPhone) › **Deadline** › **Pick a date…** or **In a week**. **Remove deadline** takes it off.
- **Or in the date window**: it has 3 pages, chosen at the top: **Date**, **Deadline** and **Repeat**. Press **Deadline**, pick the day and press **Save**. **Remove deadline** clears it. **Cancel** (Escape on the Mac) changes nothing. A deadline is a day only, with no time of day. Each page writes only its own thing.
- **On the row**: a small red flag and words: "7 days left", "1 day left", "Due today", "1 day late", "3 days late". The words are grey while there is time, and red on the day itself and after it. A finished task shows a grey flag and the date. The flag is on task rows and on lines in the **Inbox**.
- **Moving the task never moves the deadline.** **Reschedule**, the swipe to **Tomorrow** and dragging change the date only.
- **Late means past the deadline.** A task with a deadline does not show its date in the late colour when that day has passed; the pennant shows it (orange since build 424; red before).
- **A repeating task** keeps the same number of days between its date and its deadline when you tick it. With only a deadline, the next task gets the next deadline.
- **In the file** it is `@deadline(2026-11-20)` on the task's line.
- **Apple Reminders** does not get the deadline. The reminder's date is the task's date, as before. A change in Reminders never removes the deadline.
- **A deadline counts since build 325.** A task is overdue when its date **or** its deadline has passed. A task whose deadline is today shows under **Due today** on **Today**, even when its date is later or missing. The same rule holds in the widgets, the **Weekly review**, a project's health, the shortcut **What Is Due Today?**, **Start Focus** and **Plan**. Before build 325 only the date counted, and a passed deadline showed only the red flag. **Close the day** still moves only tasks whose date is today or earlier, because moving a task never changes its deadline.
- On build 315 and older the deadline is not lost, but it shows as the text "@deadline(2026-11-20)" in the task's title.

### Repeat: the choices

The **Repeat** menu has the 6 quick choices: every day, week, 2 weeks, month, 3 months or year. Since build 316 it has 4 more lines under them:

- **On weekdays…** opens the date window on its **Repeat** page, to choose the days.
- **Last day of the month** sets it with one press. It knows short months (28 or 29 February).
- **Other…** opens the **Repeat** page too, for any other number.
- **Count from the day I finish it** is shown when the task repeats every so many days, weeks, months or years. A tick shows when it is on.

The **Repeat** page of the date window has 4 choices: **Does not repeat**, **Every…**, **On weekdays** and **Last day of the month**.

- **Every…**: write a number and choose days, weeks, months or years, for example every 10 days. The chip **Count from the day I finish it** is here too.
- **On weekdays**: 7 chips, **Mon** to **Sun**, and the button **Monday to Friday**.
- One grey sentence says what the choice does. The buttons are **Cancel** and **Save**; on the Mac, Escape is **Cancel** and Return is **Save**. Nothing is written before **Save**.

The task's row says the rule in words: "Every Mon, Wed, Fri", "Every working day", "Last day of the month", "10 days after it is done".

**Count from the day I finish it**, an example: water the plants every 10 days. It was planned for the 1st and you did it on the 13th. The next one is on the 23rd. Counted from its date it would be the 21st.

**Use the new repeats only when both devices have build 316.** Build 315 does not know chosen weekdays, the last day of the month, or counting from the day you finish. If a device on build 315 changes such a task (ticks it or moves it), it writes the task without the repeat, and the repeat is lost. The 6 quick choices are safe on every build.

### Adding a task at the bottom of a note

The field says **Add a task…**. Type the words and press Return, or press the arrow.

Since build 316 you can write the date in plain words here, for example "Call the bank tomorrow 14:00". While date words are in the field, a dashed chip under it says what was read, like **Due tomorrow 14:00**. The **x** on the chip takes the date away and keeps the words as text. See **A date in plain words** under **Quick capture**. The field **Capture something…** at the top of the **Inbox** works the same way.

The **ⓘ** beside the field opens the list of what else you can write in it: a date, a date and a
time, a priority, a tag, a repeat. Up to build 141 that list was the grey text inside the field,
where it was too long to read on the phone and disappeared as soon as you typed.

Beside it: **Snippet**, a ready-made block of tasks from Templates › Snippets, and on the phone
the **pencil** that turns writing on and off.

### Undo for one-press changes

Three changes happen in one press, with no question first. Each can be put back for a short time.

- **Move every overdue task to today or tomorrow**: the two small buttons over **Overdue** on Today. The message at the bottom says how many tasks moved. Since build 424 the **Overdue** heading is orange, the one colour of late (builds 330 to 423: the evening colour), and from 10 overdue tasks on one line stands above them: It happens. The two buttons beside the heading move them all to today or to tomorrow. The word **Overdue** stays everywhere: one name for one thing.
- **Swipe to tomorrow** (since build 306): the right-edge swipe on a task row or an Inbox line. The message says "Moved to tomorrow."
- **Delete** in the Inbox: the Delete key, or **Delete** in the line's menu. The message says which line was deleted.

While the message has an **Undo** button it stays for about eight seconds. The **Undo** button goes earlier if another message takes its place, and when you open or close a vault. One press on **Undo** is enough; a second press does nothing.

- After a move, **Undo** gives every task its own old date back, not one date for all of them. After a swipe to tomorrow it gives that task its old date, or no date if it had none. The time of day is never changed by a move, so **Undo** leaves it alone.
- After a delete, **Undo** puts the line back with its subtasks, in the same place. If the Inbox has changed since — a capture from your other device came in, for example — the line is added near where it was and nothing is written over. If the line is already there, the message says so and nothing is added. If iCloud is still bringing a newer copy of that note, **Undo** does not put it back: the message says the line stays deleted, because a write over an old copy could lose a newer capture.
- **Undo** only changes what is still as the press left it. A task you ticked off, gave another date or deleted in the meantime, or that another device changed, is left as it is.
- The message after **Undo** says how many were put back, and names the ones that were not, with the reason. For example: "5 of 6 tasks put back. “Send the invoice” was changed after the move, so it was left as it is." That message has no **Undo** of its own, so it goes away after the usual two and a half seconds.

There is no **Undo** on the buttons in **Close the day**, because that screen covers the message on the phone. A date set on one task, and a task deleted inside a note, have none either.

### New in build 350: tasks

- **Small steps.** A task with subtasks shows a pie wedge inside its tick circle and "2/4" after the title. Only direct subtasks count; cancelled ones count neither way; deeper levels belong to their own task. No wedge at 0 done, and none on a done or cancelled task. The circle still ticks the whole task. **Since build 352, when you tick the last open step, the task is ticked too**, and PARAGON says "All steps done, so “Pack the car” is done too." This works on a task row in any list and on a box in the note's text. A cancelled step counts as finished, but at least one step must be done. If the task repeats, its next time is added, as with any tick. If the task is itself a step of another task, that one is ticked too when all its steps are done. Unticking a step does not untick the task: untick it yourself. A step ticked in Apple Reminders does not tick its task. Before build 352, ticking every step did not tick the task.
- **Energy.** Task menu › **Energy**: **Easy**, **Medium**, **Hard**, **None** (the choice is ticked; one at a time). It writes #easy, #medium or #hard. **Actions** has a row **Energy** with a box for each; within the row it is an or, between rows an and. In the **Tags** screen these three cannot be renamed or removed: "#hard is one of the three effort tags (easy, medium, hard). Renaming or removing it would break the Energy boxes in All actions."
- **Moved N times.** `@moved(N)` on the task line (dimmed in the editor, never in a reminder). It goes up by 1 when a day already set moves to a later day, by any way: the date window, the swipe to tomorrow, the **Overdue** buttons. It does not count an earlier day, a first date, taking the date off, or a change of the time only. **Undo** of a move takes one off. From 5, the row says "Moved 5 times" and the menu starts with that and **Do it now** (due today, count starts again), **Split it** (opens the note, count starts again) and **Drop it** (cancels the task). **Follow up next week** on a waiting line is not counted.
- **Remind me at a place….** On the task menu. A popover (sheet on the iPhone) "Remind me at a place": **Arriving** or **Leaving**, "Search a place", **Search**, the results, **Cancel**, **Save**; when one is set "Now: Arriving at Home" and **Take place off**. Under it: "Apple Reminders watches the place and rings when you arrive/leave. The task needs to be in a note that syncs with Reminders." The line gets `@place(Home|59.32940,18.06860|arrive)`. The row shows the pin and the name. Messages: "Arriving at Home. It rings once the task has synced with Reminders." and "Place taken off." If nothing is found: "No place found. Try other words." Apple Reminders does the watching (a circle of 150 metres), so PARAGON needs no location permission for it. A place set in Apple Reminders is taken into the note; PARAGON never clears the note's place.
  - **Your places (since build 352).** Above the search field, **Your places** shows places you can press at once: **Home** and **Work** if you have set them, then the places you already used on tasks, the most used first (at most 8 in all). Press one and then **Save**. Set **Home** and **Work** once in Settings › **Home and Work** (right under **Place name**): press **Set…**, search the address, and press the right answer ("Press the right answer to keep it as Home."). **Change…** and **Remove** are there once one is set; an empty one says "Not set". They are kept on this device only, and no contacts are used. A task given **Home** reads "Arriving at Home". When there is no Home, no Work and no place used before, **Your places** is not shown.
- **Person….** On the task menu: "Who is it about?" with a Name field and **Add**, the people already used as chips under "People you already use", and on the iPhone and iPad **Choose from Contacts…** (Apple's picker, no permission) or on the Mac **Search Contacts** (asks for Contacts; up to 8 names). **Cancel** and **Save**; **Save** with nobody chosen takes the link away. On the task it is `@person(Anna Svensson)`; a task has one person. A note has **Person…** in its header ("People in this note", several allowed), kept as `people: [Anna Svensson]` in the settings block.

**The task menu in groups (since build 393).** The menu has **Start the clock** first, then four groups, each with a heading. It had 24 entries before and has 24 now; nothing is lost. The Inbox line menu is unchanged.
- **When:** **Reschedule**, **Deadline**, **Repeat**, **Block time for this…**.
- **Who and where:** **Waiting for…** (or **Not waiting any more**), **Who does it**, **Person…**, **Remind me at a place…**.
- **When:** since build 394 **Someday** (or **Not someday any more**) is the second line, right after **Reschedule**, with the pause mark (before: the foot of **What kind**, with the same hourglass as **How long**).
- **What kind:** **Energy**, **How long**, **Make this the next action** (or **Clear next action**).
- **Move and change:** **Rename…**, **Add subtask…**, **Move to**, the "moved often" choices **Do it now**, **Split it**, **Drop it**, and **Open** the note.

**One name (since build 393).** The screen is **Actions** everywhere. On the Mac and iPad it was **All actions**. The messages say "Find it in Actions under Someday" and "…Energy boxes in Actions." In the **All keys** window, ⌘3 reads **Plan** (before, "Time Blocks") and ⌘4 reads **Actions**. Kept as they were: the lane **Time blocks** inside **Plan**, "1 time block today" and the Settings line **Time blocks go to**. The important mark **!** of a task in the editor is the part's colour, bold (before, orange).

**Messages with Show (since build 393).** A message can have a second capsule button **Show** after **Undo**. The message stays 6 seconds.
- "Put aside for someday." — **Show** opens **Actions**.
- "Moved to X" (a task or Inbox line) — **Show** opens that note.
- "X deleted." — **Show** opens **Deleted** (before: "X is in Deleted").
- "Added to …" and "Time block updated" — **Show** opens **Plan**.
- "X archived." — **Show** opens the Archive. New: archiving gave no message before.
- Voice: "It is made." — **Show** opens the Inbox or Resources; "The note is not here yet." — **Voice notes**; "A recording from earlier is now in …" — there.
- No **Show**: "X is back", a saved template, tags and sync messages.

## The Inbox

Everything you capture lands here, and the screen is built for emptying it.

**The newest line is on top (since build 367).** Before, the lines stood in the order they were captured, the oldest first. Now the line captured last is first, and the **Notes** part under the tasks is turned round the same way. Only the list on screen is turned round: the Inbox note is written as before, with a new capture at its end. The arrow keys, the line picked next after you file one, and **Select all** follow the order on screen.

**The whole text of a long line (since build 367).** A line shows 2 lines of its words. The line you pick shows all of them, right above the four buttons. On the iPhone and the iPad a long press on a line shows a card with all its words (and its date, when it has one) above the line's menu; tap beside it to close it. On the Mac a right-click shows the menu without the card, and the **File it** column on the right shows the picked line whole.

The middle column is the list of lines waiting to be sorted, with a capture field on top (on the iPhone, since build 385, there is no field: the round **+** above the tabs opens **New** with **Inbox** chosen). Click a line to pick it, and four buttons appear: **Today**, **Tomorrow**, **Pick a date** and **File it**. The first three set the line's date, and the button for the date it already has is filled in and outlined in orange, so the four buttons also tell you where the line stands. The other date buttons have a thin solid grey border (since build 352; before, a dashed one). Nothing on these buttons is dashed. **Today** and **Tomorrow** keep a time the line already has; **Pick a date** opens the date window with its **At** line, and the line then shows its time beside the date. On the Mac **File it** is a menu: move the line to a project or an area, turn it into a note, block time for it, take the date off again, or delete it. On the iPhone, since build 312, **File it** lists your projects, then your areas, at once: tap one and the line moves there. That is 3 taps (the line, **File it**, the project). Before it was 4, because the projects were one menu deeper, under **Move to**. With no project and no area it says "No project or area yet". Since build 352 the list ends with a line and **Snooze until…** (**Tomorrow**, **Next Monday**, **Pick a day…**), the same as on the line's own menu; it is there also when there is no project or area yet. Since build 331 the list opens with two short groups before the whole list; see **Suggested and Recent in File it** below. On the iPhone the other choices are in the menu that opens when you hold the line: **Move to**, **Turn into a note**, **Block time for this…**, **Remove the date**, **Rename…** and **Delete**. **Delete** asks nothing first: the message at the bottom has an **Undo** button for about eight seconds (see **Undo for one-press changes**). Since build 306 you can also swipe an open line from the right edge to move it to tomorrow without picking it first: a **Tomorrow** button with the sunrise mark, in the evening colour; a full swipe does it at once, keeps the time of day, and shows "Moved to tomorrow." with an **Undo** button. To rename a line, right-click it on the Mac or hold it on the phone — the same menu opens there, with **Rename…** on it.

**Suggested and Recent in File it (since build 331).** Before, **File it** on the iPhone opened one flat list of every project and every area. Now two short groups come first, and the whole list follows:

- **Suggested**: up to 2 places whose name shares a telling word with the line. A telling word has 3 letters or more; capitals do not count; a plural "s" is taken off, so "trips" and "trip" are one word; little words such as "the", "and", "for", "with", "from", "about", "this", "that", "next", "someday", "waiting", "due" and "deadline", and the same little words in Swedish and German, do not count. The place with the most shared words comes first; with the same number, the one higher in the usual list. Example: the line "Book the ferry for the Kungsleden trip" suggests the project "Plan the Kungsleden trip".
- **Recent**: up to 3 places a task was last moved to on this device, newest first. A place already under **Suggested** is not repeated here, and a place that is no longer in the list (for example archived) is skipped. The device remembers the last 8 places, so the group can stay full. **Recent** is kept on each device on its own and is not synced.
- **All projects and areas**: the whole list in its usual order. Nothing is hidden or moved out of it.
- With 6 places or fewer there are no groups at all, only the list. A place shown twice in a list of four would be noise.
- The same groups are in **Move to** on a line's menu: hold the line on the iPhone and the iPad, right-click it on the Mac.

**Search in File it (since build 332).** Before, **File it** (and **Move to**) was a menu: **Suggested** (up to 2), **Recent** (up to 3), then **All projects and areas**. With many places that is a long scroll, and a menu cannot hold a field to type in. Now the menu is unchanged, with one new row on top, **Search…**. It is shown when there are more than 6 places, the same limit from which the groups show; with 6 places or fewer the menu is as before. The row is in the phone's **File it** and in **Move to** on the iPhone, the iPad and the Mac. Since build 433 it is on top of every menu with more than 6 names: **Move to** on a task, **File N lines**, **In area**, **Part of**, **Serves** and **Snippet**.

- **The page.** **Search…** opens a small page, **File it**. On top is one small grey line with the words of the line you are filing. Under it is a search field, with the cursor in it at once. Under that are the same three groups as in the menu, cut down as you type. A group with no match is not shown; a list without groups has none here either.
- **The rule.** Every word you type must be somewhere in the place's name. Capitals and accents do not count: "norrkop" finds "Norrköping". Two words must both be in the name, in any order. Places where a word of the name begins with the first word you typed come first; the others follow. Inside each part the usual order is kept. Example: "ferry" shows "Ferry to Gotland" before "Plan the ferry trip".
- **Filing.** A tap on a row files the line and closes the page. **Return** files it to the first row shown (the first under **Suggested**, else under **Recent**, else under **All projects and areas**). **Cancel** (Escape on the Mac) closes the page and files nothing. Nothing matches: "No project or area with these words." A place you file to this way also counts for **Recent**.

On the Mac the four buttons are in the right-hand column, under the line you are sorting and above the places it can go, so everything about one line is in one place. On the phone there is no right-hand column, so the buttons appear just under the line you tapped. On both, the line you picked keeps its ordinary colours and the other lines fade, so the one you are working on stands out.

### Notes in the Inbox (build 299)

A capture saved as **A note** into the Inbox is written into the Inbox note under a **Notes** heading. The Inbox screen shows them in a **Notes** part under the tasks, one row for each captured note. **Make task** turns a note into a task in the list above, to sort like any other line. The bin button deletes the note. **Inbox zero** shows only when there are no tasks, no notes and no snoozed lines.

**Build 386, Record a Thought: Swedish, no lost recordings, smoother page (iPhone and iPad).** (1) Apple's speech model does not offer Swedish on some iPhones (Settings › Voice said "Languages: English ready · Swedish missing"). Now Swedish is recorded with Apple's dictation model instead: **Get ready** fetches it, **Settings › Voice** counts it as ready, and kept sounds in Swedish are written up the same way. English is unchanged. The press log says "Dictation model: using sv-SE". (2) The sound was saved to a file while recording but listed only at Stop, so a file was orphaned if iOS closed PARAGON or it crashed. Now, at the next start, PARAGON finds files at least 2 minutes old and at least 2 seconds long, writes up the words and files them like a kept sound, and a flash says "A recording from earlier is now in the Inbox". Shorter files are thrown away. (3) The recording page fades and scales in and out instead of cutting; the sorted cards slide in from the top and out when skipped. **Reduce Motion** is respected. Not proven on a real iPhone: the Swedish dictation model, the recovery, a press with the phone locked and a press with PARAGON closed. A locked iPhone asks for Face ID before an app-opening action runs (an iOS rule; expected, untested).

**The top line of Plan and Actions, on the iPhone (since build 384).** Before, **Plan** and **Actions** had a small title in the middle of the bar, a big title under it, and a coloured band with a line such as "3 open". Now the heading (**Plan**, **Actions**) is on the left of the top line in the part's colour (Plan's copper, Actions' green), with a small count capsule beside it, and the sync mark is on the right. **Plan**'s capsule counts the blocks in today's plan; **Actions**' counts the open actions (the number the band said before). The centred bar title and the band are gone, so the list starts higher. It is the same top line as the **Inbox** (build 383). Screens opened from **Browse** are unchanged: they keep their own title and the band. The Mac and the iPad are unchanged.

**Build 385, on the iPhone: Today's top line, no capture field in the Inbox, Actions folds, the tab bar shrinks.** (1) **Today** now has the same top line as **Inbox**, **Plan** and **Actions**: the heading **Today** on the left in the part's colour, with no count, and the sync mark on the right. The centred bar title and the big title are gone; Today keeps its own coloured band with the three round buttons, so the screen starts about one row higher. (2) In the **Inbox** the field **Capture something...** and the line under it are gone on the iPhone. A new line comes from the round **+** above the tabs, which opens **New** with **Inbox** chosen. The iPad and the Mac keep the field. On an empty Inbox the button **Capture something...** is still there and works. (3) In **Actions** each project's group folds when you tap its heading: the chevron points **up** when the group is open and **down** when it is folded. PARAGON remembers the choice between visits. The **Open** button on the heading stays. **Done** and **Recent** do not fold: Done's day card already is its heading, and Recent is one flat list. (4) The floating tab bar shrinks while a list scrolls down and comes back when it scrolls up (iOS 26 and newer); the list gets about 80 points more room. The iPad and the Mac are unchanged.

**The Notes part folds, on the iPhone (since build 383).** Before, every note was always listed. Now the **Notes** heading band (the Inbox's leaf green, with white words and the number of notes) has a chevron. Press the band to fold the part or open it; the choice is remembered on that device. Open, it shows the **3 newest notes**; with more than 3 a row under them says **Show all 12** (12 being the number of notes) and, once open, **Show fewer**. With 3 notes or fewer there is no such row. The bin on a note row is bigger: a tap area at least 44 points wide (before, about 24), still only the icon with no word; VoiceOver says **Remove** (before, "Delete"). The band and the note rows carry a stronger Inbox colour (a deeper green band, a green tint and dot on each row). The **Inbox** heading and the sync mark share the top line, moved up one row; the green "N waiting" band is gone and the count sits beside the heading.

### The keys

↑ and ↓ move down the list, **T** gives a line today's date, **M** tomorrow's, **D** ticks it off and **⌫** deletes it, with an **Undo** in the message that follows. Typing in the capture field never triggers them.

### Where it goes

The right-hand column shows the line you are on, the four buttons, and everywhere the line can go. Click a destination and the line moves there, and the next line is selected so you can keep going.

The destinations are grouped into **Projects** and **Areas**, with sub-areas indented under the area they belong to and a chevron to fold a family away. Since build 291 the **Projects** group and the **Areas** group each have a chevron by their heading too: press it to fold the group away, and again to open it. The app remembers which ones you folded. The grey box "Pick a line on the left..." is not shown until a line is picked.

**New in build 350: Snooze and Select.**

- **Snooze until….** On a line's menu (right-click on the Mac, hold on the iPhone; also on the Mac's **File it** button): **Tomorrow**, **Next Monday** or **Pick a day…**. **Pick a day…** opens a date window titled "Snooze until" with the button **Snooze**; a day that is not after today says "Pick a day after today.". The message says "Back in the Inbox on Monday 23 November." A snoozed line comes back on the day itself. It is not counted in the Inbox number, the start screen, the widget or the Weekly review. The last row of the list says "N lines are snoozed" with **Bring back** (all at once). If every line is snoozed, since build 352 the Inbox says **All lines are snoozed** and when the first one comes back: "1 line comes back on Monday 23 November." or "3 lines are snoozed. The first comes back on Monday 23 November." A full-colour **Bring back** puts them all back at once. Before build 352 it said **Inbox zero**. On the iPhone, since build 352, **File it** under a picked line also has **Snooze until…** at the end of its list; before, you had to hold the line.
- **Select.** **Select**, above the list, with two lines or more. Each line's round button now picks it (empty or ticked). The bar shows **Cancel**, "Pick lines" or "N picked", **All** and **None**, and a full-colour **File N lines** menu: Recent places, then all projects and areas. The lines move one by one, each found again in its note as it is now. Message: "Moved 3 lines to Health." Since build 352 the place also goes to the top of **Recent**, as when you file one line, and the notes folder is read once at the end instead of after every line. If some fail: "N of M lines were moved. The others stayed where they were; look at the Inbox and try again." Leaving the Inbox ends Select. The **Search…** page is not offered for many lines.

**Doors and messages (since build 393).** On the start screen the **Inbox** line is a door to the Inbox (chevron at its end). Messages after moving or filing a line carry **Show** (see **Tasks**). The Inbox line menu is unchanged.

## Reminders sync

The sync goes both ways. Click the sync ring at the foot of the sidebar and choose **Sync now**, the last choice in the panel (or **File › Sync with Reminders**, ⇧⌘R), or let auto sync run at the interval set in Settings.

- Inbox tasks go to the Reminders list called Inbox.
- Each project and area gets a Reminders list with the note's name.
- Tasks in daily and weekly notes go to the Daily Notes list.
- Goals are never synced. They are direction, not to-dos.
- Completing, renaming, dating or deleting on either side carries over.
- If the same task changed in both places since the last sync, the note version wins and the sync report says so.
- **No doubled tasks after you change the notes folder (since build 322).** Before PARAGON writes a reminder as a new line in a note, it looks in that note for a task with the same words (capital letters do not count) that no reminder owns yet. It must be open, or ticked like the reminder. If there is one, the reminder is linked to it and no line is added. Before, two devices could each write the same new reminder into the Inbox after **Choose folder…**, and iCloud kept a conflict copy.
- Which side wins is a choice in **Settings › Reminders sync**. On the Mac and the iPad the row is **When both sides changed**, with **The note wins** and **The reminder wins**. On the iPhone, since build 316, the same row is **If both changed**, with **Note wins** and **Reminder wins**, so it fits on 1 line. The setting is the same one.
- During a restore from the outside copy, the sync line, the sync ring, the Mac menu bar item and the button in **Settings › Reminders sync** say **Restoring…** (since build 316; before, "Syncing…"). No sync runs until the restore has ended.
- **Renaming a list in Reminders** (since build 307) does not cancel its tasks. When a task's reminder is not in its list, PARAGON looks for it in all your lists, by its identity and its PARAGON mark, and follows it to the new list.
- **Lists are known by their own identity** (since build 308). Once a note and its Reminders list are linked, PARAGON remembers the list itself, not only its name. If two lists have the same name, PARAGON uses the one it is linked to and leaves the other alone; the sync report says "There are two Reminders lists called "Trip". PARAGON uses the one it is linked to and leaves the other alone." A new note whose name matches a Reminders list holding reminders PARAGON did not make (your own list "Trip", say) makes the sync stop and ask, with the alert **Sync stopped to ask you** and the buttons **Keep them apart**, **Do it** and **Cancel** (see **Keep them apart** below): "Reminders already has a list called “Trip” with 3 reminders that PARAGON did not make. This sync would join it to the note “Trip” and add those reminders to the note as tasks. If the note and the list are two different things, choose Keep them apart: PARAGON leaves both as they are and does not ask about this list again. Nothing was changed." **Cancel** changes nothing in the note or in your list, and the next sync asks again. After **Do it** the report says "The note "Trip" was joined to the Reminders list "Trip", which was already there." You are not asked for an empty list, the Inbox and daily lists, a list named in the note's `reminders-list:` line, or a list that is already linked.
- **Steady task codes (since build 342).** Before, when two devices synced in the same minute and found tasks with no code yet (the `^t…` at the end of the line), each picked its own random code, the two saved different lines, and PARAGON raised "Something went wrong — "Inbox" was changed on two devices at the same time" with "(conflict …)" copies although nothing had changed (20 November 2026, 09:27 to 09:33: four Inbox copies, nothing lost). Now the code comes from the note's place and the task's own words, so every device gives the same task the same code and both write the very same line. This also holds for a reminder that comes in as a new task. If two tasks would get the same code, the second steps on to the next one, the same way on every device. A version that says exactly the same as the note raises no alarm and makes no copy. Different words typed on two devices still get the alarm and the conflict copy.
- **No twin reminders** (since build 308). If two devices each made a reminder for the same task, the sync finds the two by their PARAGON mark, keeps the older one and removes the twin, and the sync report says ""Buy milk" was in Reminders twice; the extra one was removed." A tick on the removed twin moves to the one that stays. A twin with a different title is not removed. A task that has just arrived from your other device, with no reminder for it anywhere in Reminders, waits one sync before a reminder is made for it, so the other device's reminder can arrive first; the second sync makes it if there still is none.
- **A deleted task's reminder waits about 2 minutes (since build 331).** Before, a sync that found a task's line gone from its note deleted the reminder at once. Now the first sync that finds the line gone only writes the time down, on this device. The reminder is deleted by a later sync that runs at least 2 minutes after that and still finds the task in no note. The app plans that one quiet extra sync by itself, so after you delete a task its reminder disappears about 2 minutes later, not at once. A task that turns up in another note in the meantime keeps the same reminder, and the written-down time is forgotten. Why: when a task is moved from one note to another on one device, another device can receive the note it left from iCloud before the note it went to. Before build 331 a sync in that moment took the task for deleted, deleted its reminder and made a new one later, and anything set only in Reminders (its notes, an alert) was lost. A new test found it. **Since build 332 this wait is only for a task that goes without you deleting it here.** Before build 332, every task whose line was gone waited about 2 minutes (120 seconds), also one you had just deleted. Now the app writes down the tasks a change made on this device removed: **Delete** in the Inbox, **Turn into a note**, and a line taken out by typing in a note's editor. It compares the note's tasks before and after each save made here, and a task that is afterwards in no note was removed here. A task moved to another note is still in a note and is not a delete. A task that comes back (**Undo** after **Delete**, a line pasted back) is forgotten again. The next sync deletes the reminders of these tasks in that same sync: 0 minutes of waiting instead of about 2. What arrived from another device or from iCloud still waits the 2 minutes. The list is kept in the device's settings, so closing the app before the sync loses nothing (at most 500 tasks). The brake for more than 5 deletions and **Undo** are unchanged. **Since build 334 a delete does start a quiet sync by itself** (see the next paragraph). Limits (as of build 332): a delete did not start a sync by itself, so the reminder went at the next sync; a line cut from one note and pasted into another counts as removed if a sync runs between the cut and the paste (the reminder is then made new and loses what was set only in Reminders), while **Move to** does not; not tried on two real devices.
- **A quiet sync after a delete here (since build 334).** Before (builds 332 and 333), when you deleted a task on this device, its reminder in Apple Reminders stayed until the next timed sync or until you pressed **Sync now**. Now PARAGON starts one quiet sync by itself shortly after the delete. It waits **12 seconds** after a delete by a button, a menu or a swipe; the **Undo** offer (about 8 seconds) is over by then, so **Undo** never finds the reminder already gone. It waits **60 seconds** after a task line is taken out by typing in a note; that may be a line you cut to paste into another note, and pasted within the minute it keeps its reminder and nothing is deleted. Several deletes in a row make **one** sync, counted from the last delete; a delete by button never cuts short the minute of a typed line. It is quiet: no message at the foot of the window. If a sync is already running, the quiet one runs once right after it. It is not started when the timed sync is switched off (set to never) or when PARAGON may not use Reminders. **Undo** brings the task back and its reminder is left alone; **Undo** also takes the task off the list of tasks removed here. Limit: a line cut and pasted into another note more than a minute later gets a new reminder. Not tried on two real devices.
- **The brake for mass changes** (since build 307; since build 331 it counts only reminders that would really be deleted in that sync, not those still waiting). If one sync would cancel or delete more than 5 tasks or reminders, or more than a third of one list that has 3 or more tasks, it stops before it changes anything and shows what it would do, with **Do it** and **Cancel**. The timed automatic sync never does this on its own: it waits until you press **Sync now**. A list that fails to load is never read as "everything was deleted".
- **Only the clashing note is held back (since build 423).** Before, a new note with the name of a list that was already in Reminders stopped the whole sync until you answered. Now everything else is synced; that note alone waits, its page says so, and the question comes after the sync ("Synced. One question"). A timed sync says it once in a line.
- **Keep them apart** (since build 315). When the sync stops to ask about a list with the same name as a note, you have three answers. **Do it** joins the two: the reminders come into the note as tasks. **Cancel** changes nothing, and the next sync asks again. **Keep them apart** is for when the note and the list are two different things: PARAGON remembers the list, leaves the list and the note exactly as they are, and does not ask about that list again. A short message says "The list “Trip” is kept apart", and the sync runs again by itself. The note's tasks do not go to Reminders while its list is kept apart. A list that is already joined to its note stays joined. Before build 315 the only way was to cancel and rename the note or the list.
- **Lists kept apart** (since build 315). The lists you keep apart are shown in **Settings**, in the group **Lists kept apart**, just under **Reminders sync**. **Connect again** beside a list forgets the choice; nothing is joined by that press, and the next sync asks you about the list once more. With no list kept apart, the group is not shown. The choice is kept in the vault, so your iPhone and your Mac share it. When you delete a list you kept apart, the device you made the choice on forgets it at the next sync, and a new list with the same name is asked about like any other.

**In the Mac menu bar.** Since build 387 both PARAGON items (this ring and the quick-capture tray) are the icon alone, about 20 points each, in PARAGON coral (#FF5663 since build 389; #FF5A4F before). Since build 389 each item also has a hidden name of its own, "paragonCapture" and "paragonSync" (`MenuBarNames`, EveningReminder.swift): nothing of it is drawn, it is only the name macOS files the icon's place under, so AMS Tidy Bar can tell the two apart from other apps' icons. The saved place is copied to the new name first, so neither icon moves. Before, the ring had its short word and the number of tasks due today beside it (124 points, for example "3 · 11:20") and the tray had "PARAGON quick capture" (181 points). The ring's fill still shows the time since the last sync (it empties over 2 hours); it is coral always, and red only after conflicts (before: green, yellow or grey). The words are in the ring's right-click menu and in the VoiceOver label. The rest of this paragraph is how it was built in builds 303 and 304; the short words and the task count beside the ring are gone. Since build 303 a second PARAGON item sits beside the quick-capture one: the same clock ring as at the foot of the sidebar (green under an hour, yellow after that or while waiting for iCloud, full red after conflicts, grey and empty before any sync), with the short word beside it ("10:55", "Yesterday", "Syncing…"). Click it for a menu: the sync line (such as "Synced at 10:55", "Synced yesterday at 21:40" or, for an earlier day, "Synced 2026-11-09 at 21:40"), **Sync settings…**, a line, **Last sync report…** (after a sync), **Show me what would change…**, **Sync now** with its key ⇧⌘R, a line, and **Show PARAGON** (this order since build 392, the same as the panel at the foot of the sidebar and the iPad; before, **Sync now** came first and **Sync settings…** last). Since build 304 it also shows the number of tasks due today right beside the ring, for example "3 · 11:20"; nothing is shown when no task is due, and over 99 it says "99+". The ring is drawn once per minute (in build 303 it redrew without pause and the Mac app would not open). To hide it, switch off **Show the sync ring in the menu bar** in Settings › Reminders sync (on by default).
- Subtasks become separate reminders named "Parent › Child". Tasks with a time get an alarm; since build 423 tasks with a date and no time get one too, at 09:00 (see **Alarms** below).
- **Shared projects (since build 361).** In a project you share, the sync also writes a first line **Who: Anna** into the reminder's notes and a line `ams-para-from: Martin`, and takes in the other person's tasks. See **Sharing a project**.

**When the notes are in a new place (since build 319).** Before every sync PARAGON looks for the marks of a copy in the vault folder. When the notes are used in another folder now, or are being copied into this one, no sync runs from it, and **Sync now** says "Reminders sync is paused: your notes are in another folder now." A mark that is still coming from iCloud pauses the sync too, until it can be read. The sync also rests while a copy runs on this device. See **PARAGON's own iCloud folder**.

Each device keeps its own sync bookkeeping, so the Mac and the iPhone can both sync the same vault. Since build 307 the device keeps its identity in a second safe place. If its bookkeeping is missing, the first sync takes over the ticks and edits from Reminders and does not undo them. If the bookkeeping file is there but cannot be read, the sync stops with a message and you try again in a moment; it never starts from zero. Since build 308 the sync also has its own access to the vault folder, separate from the screen's, so a sync in the background and your typing cannot trip over each other.

### Alarms (since build 423)

- **A task with a date and no time rings at 09:00 on that day; a task with a time rings at that time.** PARAGON keeps exactly one alarm of its own on the task's reminder. An alarm you set yourself in Reminders is never moved or removed; when you already have one on that day (or at that time), PARAGON adds none.
- **A project's deadline rings 7 days and 1 day before, at 09:00.** The two alarms are reminders in the list **PARAGON Deadlines** in Apple Reminders ("Garden shed: deadline in 7 days (Mon 1 Feb)", "Garden shed: deadline tomorrow (Sun 7 Feb)"). Only for a running project whose tasks are synced. A deadline alarm is ticked off, never removed, when its day is over or the deadline is taken away; it moves when the deadline moves.
- **Never in the past.** An alarm whose time has gone by is not made.
- **The bell.** After a task's date its row shows a bell and the time, read from what Reminders gave back at the last sync, and only while that time is still to come. Otherwise it says **No alarm yet**. The date window says the same in a sentence. A project's page shows the bell and its days under the deadline.
- **Asked once on each device**: "Alarms for tasks with a date?" **Turn on** sets Reminders sync to every 15 minutes on that device and starts a sync (the same sync as **Sync now**); **Not now** is remembered as your no. Only a press on one of the two buttons is an answer: a tap beside the card, or Escape on the Mac, puts the question off until PARAGON starts the next time. A device where sync was already on, or set to Off by you, is not asked. A device that does not sync makes no alarms; it shows the bells your other devices read back last.
- **Settings › Reminders sync** says where this device stands, names a device that used the folder in the last 60 days with a build older than 423 (such a build takes PARAGON's alarm off when it writes a reminder; this device puts it back at each sync), and says once that PARAGON cannot see a muted Reminders or a Focus.
- **A reminder is never removed because of an alarm**, and a task that loses its date keeps its reminder.
- **A deadline alarm's life.** Made by the second sync that finds none (two minutes on), so a device that made it a moment ago is not doubled. It stays open for the whole day it rings and is ticked off the day after; it is also ticked off when the deadline goes or the project is finished, archived or removed. A removed project's alarms are ticked at the second sync (two minutes on), in case it was only renamed on another device. A deadline that comes back rings again, whichever device ticked it; your own tick is never undone. After it rang, one you move on in Reminders is yours until that day is over. One you removed in Reminders stays gone until the deadline moves; if the whole list was removed, they are made again. While the list itself is missing, one device makes it first and the others give it up to an hour; a device that does not sync is not waited for, and an alarm due within the hour is made at once.
- **Alarms that count from the due time** ("15 minutes before") are yours. PARAGON reads them for the bell and for "this day is covered", and never writes or removes one.
- **09:00 is never a time of day in your note.** A time of exactly 09:00 that you set in Reminders on a task without a time is therefore not taken into the note.
- **Known limits.** Travel to another time zone while a device at home keeps syncing can make a task with a time ring twice. The bell follows the last sync: after a new date it says **No alarm yet** until the next sync.

### Seeing what a sync will do

The toolbar buttons explain themselves when you hold the pointer over them: the coloured **+** is **New** in this section (⌘N); since build 299 the tray button is gone, because **New** has **Inbox** as one of its choices, and **Quick capture**, a thought into the Inbox, stays on ⇧⌘N; and the sync runs by itself every few minutes (set in Settings). Since build 292 there is no sync button in the toolbar: the sync ring at the foot of the sidebar (a pill until build 301) does it (see below), and **File › Sync with Reminders** (⇧⌘R) still works. The ring's tip says, for example, "Synced with Reminders at 15:05 - all fine". When the sync had notes for you, it says "... N things worth knowing, nothing to do (see Last sync report...)" instead of the old "Last sync: 8 warnings"; the word "warnings" became "worth knowing".

In **Settings › Reminders sync**, since build 330, a grey line says: PARAGON remembers on each device what it has synced, and marks each task with a small hidden code so a task and its reminder stay linked. Before, it talked about a hidden folder and task ids.

Since build 312 one click on the sync ring at the foot of the sidebar opens a small panel (on the iPad, one tap opens a menu; on the iPhone, since build 352, a tap syncs at once and a press and hold opens the menu): **Sync settings…** on top, a line, **Last sync report…** (only when there is a report), **Show me what would change…**, and **Sync now** at the bottom, nearest the ring. Since build 391 the Mac panel is the same as the iPad's: roomier rows (body text, 7 points above and below; before, small text with 5), a soft highlight under the pointer, 260 points wide, and **Sync now** shows its key ⇧⌘R. Before build 391 the order was **Sync now**, **Show me what would change…**, **Last sync report…**, a line, **Sync settings…**. Before build 312, a click synced at once, and the other choices opened only on a right-click or a hold, which nothing told you. So **Sync now** is 2 clicks now; before it was 1. The words at the ring say "Not synced" before any sync (before build 312: "Not synced yet"), then "Synced just now" (under 1 minute), "Synced 5 min ago", "Synced 3 h ago" (under 24 hours), then the date, "Synced 2026-11-09". The ring in the menu bar keeps its short words. **Show me what would change…** rehearses the entire sync on a copy of your notes folder and a copy of your reminders and shows the result. Nothing is touched. From that sheet you can press **Sync now** to do it for real. **Last sync report…** shows the same for the sync you ran.

## Sharing a project

Since build 361. You can share a project or an area with another person, for example Anna. Sharing happens in Apple Reminders; PARAGON adds the names. The name on a task means **who is responsible for it**, not who made it.

### Setting it up (both people do it)

1. Open the project's page. In the panel under the title, press **Reminders list:** and choose **Share this list…**. The **Share** window opens.
2. Fill in **Your name** (kept for the whole notes folder, so it is the same on all your devices) and **Shared with** (one or more names, separated by commas).
3. Follow the steps in the window: open **Reminders**, press and hold the list with the project's name (on the Mac: right-click it), choose **Share List**, and invite the person.
4. The other person accepts the invitation, makes a project with the **same name** in her PARAGON, and shares it the same way: her name, shared with you.
5. Press **Save**. **Cancel** changes nothing. When a project is already shared, the window also has **Stop sharing**.

A shared page shows **Shared with Anna**, with a two-people mark, in the panel under the title. Press it to open the same window.

### Who does it

- Press a task's menu and choose **Who does it**. You see your own name, the people the project is shared with, and **Nobody**.
- The chosen name shows at the far right end of the task's row, in small grey words.
- In the note the name is written at the end of the line as `@who(Anna)`.

### Seeing only your own tasks (since build 362)

- In **Actions**, press **Filter** and tick **Mine** in the row **WHO**. The list then shows your tasks: those whose **Who does it** is your name, and those with no name (in your own projects nobody else does them). Tasks that name someone else, for example Anna, are hidden.
- The row **WHO** appears once **Your name** is set in the **Share** window. Before that PARAGON cannot tell whose a task is.
- **Mine** is added to the other boxes: **Mine** and **Overdue** show your own overdue tasks.
- **A box for each person (since build 402).** Beside **Mine 12** there is now a box for each person who appears in your shared projects or is named on a task, for example **Anna's 4**: only the actions named for that person (`@who(Anna)`). The number is how many actions you would see. Only one box of the row can be ticked at a time: ticking **Anna's** unticks **Mine**, and back. When the filter is folded, the row's words at the top say "Anna's".
- **The number on the box (since build 365).** Before, the box said **Mine**. Now it says, for example, **Mine 12**: the number of open actions that are yours, with the other boxes and the search words as they are. It is the number of rows you see once the box is ticked, and it is the same whether the box is ticked or not. **Mine 0** means none are yours right now. VoiceOver reads "Mine, 12 tasks, ticked" (or "not ticked"; "Mine, 1 task" for one). The line under the boxes still says **Mine**. The number counts your search words, but the header's **Actions 12** does not, so while you search the two can differ.

### What you see in Apple Reminders

- The reminder's notes start with a line **Who: Anna**. If you change that line in Reminders, the task in PARAGON changes; change it in PARAGON and the line changes.
- The notes also hold a line `ams-para-from: Martin`. It is PARAGON's own mark, so each app knows which tasks came from the other person. Leave it alone.
- In a shared project both PARAGONs take in each other's tasks, ticks, dates and who does it. (Before build 361 each PARAGON skipped the tasks the other person's PARAGON had put in the shared list.)
- A task typed straight into Apple Reminders comes in as before, with no name.

### The limit

Apple's own **Assign** in shared Reminders lists cannot be seen by PARAGON, because Apple gives apps no way to read it. Use the **Who: …** line or PARAGON to say who does a task.

A project that is not shared works as before: no name shows and the reminder's notes get no **Who:** line.

## Aspirations and Goals

There are **two rows in the sidebar**, because there are two different things.

**Aspirations** says what you are becoming. An aspiration has no date, because you never tick one off. It is the A in PARAGON. Press **Aspiration** at the top of the **New** screen to make one.

**Goals** says what you will have done, and by when. A goal has a target date, a measure of what success looks like, since build 318 a number to follow if you want one (see **A goal with a number**), and the aspiration it serves, chosen in the **Serves aspiration** box. Press **Goal** at the top of the **New** screen.

A project or an area serves a goal with the `goal:` line. Press **Serves…** at the top of the project or area to choose the goal, or press **Add a project…** on the goal itself (see below). A goal note shows how many projects and areas serve it, open tasks, activity in the last 30 days, and flags such as "No project or area serves this", "Past its target date" or "Done".

Both are goal notes in your vault, so nothing was moved or rewritten. The line that tells them apart is `horizon:`, and it is the same line as before.

### Changing a goal's date and measure

The top of a goal says what it is: **Goal with a date** or **Aspiration**, as the heading of its facts panel. After the name and the status come its facts, each with a small grey label:

- **Serves…** — the aspiration a goal with a date serves. Press it to choose another one.
- **Set a target date…** — the day the goal should be reached by. When a date is set, the button shows it instead, for example **Target 2027-08-15**. Press it to change the date, or press **Clear** to take it away. Write the date as 2027-08-15 or pick it in the calendar.
- **Set a measure…** — one line that says how you will know the goal is reached, for example "All 440 km in 30 days". When a measure is set, the button shows it. Press it to change the words, write them, and press **Set** or Return. **Clear** takes the measure away.
- **This year** or **Long term** — how far ahead the goal reaches. This year is one or two years, Long term is three to ten. The button shows the one the goal has. Press it to see both, with a tick on the one the goal has now, and press the other to change it. It is kept as `horizon:` in the settings block, and a goal with no `horizon:` line counts as This year.

An aspiration has **Set a measure…** but no date button, because an aspiration has no date. It has no **This year** / **Long term** button either. An aspiration is not a longer goal, it is another kind of note, and changing it would move it to the other list.

If the measure was changed on your other device while the box was open, **Set** writes nothing the first time. The box stays open with your words in it, and an orange line says what the measure is now. Press **Set** again to use your words instead. **Clear** works the same way.

A new date changes the weekly review at once: "Past its target date" and "Due after its goal" are worked out from it.

On the Mac and the iPad, the goal's page in **Goals** has the same band (the title, "40 %" large and "of the way · Target 2027-08-15" under it) and the same facts panel as the note itself: the heading **Goal with a date** with **Icon…** beside it, then **Status**, **Serves**, **Horizon**, **Target**, **Progress** (the per cent), **Measure**, **Looked at**, **Tags** and **Reminders list:**, each a small grey label with its value under it, and a bordered pop-up or button where you can change it. **Horizon** is a labelled pop-up with **This year** and **Long term**. A notice such as **Target date passed** is a small orange capsule in the panel. An aspiration's page in **Aspirations** has the same panel, headed **Aspiration**; only the facts that fit are shown, so it has no **Target**, no **Horizon** and no **Progress**. On the iPhone, **Set a measure…** is also under an aspiration when you open it in **Aspirations**.

### A goal with a number

Since build 318. A goal with a date can carry a number beside its measure: where you started, where you want to be, and where you are now. An aspiration gets no number, because you never finish an aspiration. A goal without a number looks exactly as before.

- **Set a number…** is in the goal's header, beside **Set a measure…**. It opens a small window with 4 fields: **Start**, **Target**, **Now** and **Unit**. The unit is your own word (km, kg, kr, pages), 16 characters at most. The buttons are **Cancel** and **Save**; on the Mac, Return is **Save** and Escape is **Cancel**.
- An empty **Start** means 0. An empty **Now** means the same as **Start**. **Save** is off while **Target** is empty or a field does not hold a number.
- When the goal has a number, the button says **Edit number…**, and the window also has **Remove**. **Remove** asks first; the button to confirm says **Remove the number and its history**. It takes the number out of the note and nothing else.
- **The bar.** On the goal's page, under the header, a bar in the goal's colour shows the number, with words like "86.5 of 82 kg" and the per cent.
- **Update…** is the full-colour button at the right end of that line. It opens a small window with 1 number field, the unit beside it, **Cancel** and **Save**. The new value is saved with today's date. A second update on the same day replaces that day's value. On the iPhone the field opens the number pad.
- **Typing a number.** A comma and a dot both work ("86,5" and "86.5"). Spaces between thousands work ("100 000"). A minus sign works.
- **The per cent** says how far **Now** has come from **Start** to **Target**. Start 90, target 82, now 86 is 50 %. It never says "100 %" before the target is met (it says "99 %"), and never "0 %" when the number has moved the right way (it says "1 %").
- **Reached.** When the target is met or passed, the bar is full, the per cent says the real number (for example "113 %") and a small mark **Reached** stands beside it.
- **A target that goes down** works the same way: start 90 kg, target 82 kg. Moving the wrong way (92 kg) shows 0 % and an empty bar, never a minus number.
- **The curve.** Under the bar a small hand-drawn curve shows every update, the oldest on the left, one point for each update. The newest value has a dot and the target is a dashed line. Under it 1 quiet line says, for example, "From 90 kg · last update 2026-11-13 · 3 updates". With fewer than 2 values there is no curve, and the line ends with "press Update… when the number changes". The curve keeps up to 120 days of updates; over that the oldest go, but the very first value stays.
- **Where else it shows.** In the **Goals** list a goal's row gets a third line with the bar only and the value now ("86.5 kg"). In the **Weekly review**, the goals step shows the number's bar with "86.5 of 82 kg" and the per cent, beside the bar for the projects. It is not on the **Map** and not in the chain under an aspiration.
- **In the file.** The number is 5 plain lines in the goal note's settings block. You can change them by hand, in PARAGON or in Obsidian:

      number_start: 90
      number_target: 82
      number_current: 86.5
      number_unit: kg
      number_history: [2026-10-01 90, 2026-11-01 88, 2026-11-13 86.5]

- In the file a number has a dot for decimals and no spaces. On screen PARAGON uses your device's own way ("86,5" and "100 000" on a Swedish device).
- The per cent from the ticked tasks of the goal's projects is unchanged; the number has its own bar. Goals still never go to Reminders.

### Adding a project from its goal

A goal can make the projects that serve it, and an aspiration can make the goals that serve it. You stay on the page you are on.

- Open a goal. Under the projects that serve it there is **Add a project…**. Press it, write the name, and press **Add project** or Return.
- The new project appears in the list at once, and it already serves the goal: its `goal:` line names the goal. Press it to open it. Press **Add a project…** again for the next one.
- On an aspiration the button is **Add a goal…**, and the box has **Add goal**. The new goal serves the aspiration. It has no target date yet: open it and press **Set a target date…**.
- An aspiration makes a goal, never a project. The work then goes under that goal, which is the step that gives it a date.
- When nothing serves a goal yet, its note says "Nothing serves this goal yet" and shows the same button under it. On the Mac and the iPad, the goal's page in **Goals** lists its projects in a tinted panel headed **Projects**, with **Add a project…** at its foot; when no project serves it, the panel says "No project delivers this goal yet" in orange. An aspiration with nothing under it says "Nothing works towards this yet".
- If a project or goal with that name is already there, the box says so in orange and keeps your words. Change the name and press **Add project** or **Add goal** again.
- **Cancel** closes the box and makes nothing.

An area has **Add a project…** too, beside **Projects in this area** at the top of the area; see **An area's page**.

Where the button is: at the foot of a goal's own note, on the Mac and on the iPhone. On the Mac and the iPad it is also at the foot of the **Projects** panel on the goal's page in **Goals**, and under the goals on an aspiration's page in **Aspirations**. Inside an aspiration's chain, a goal with no project yet has **Add a project…** under the orange line that says no project delivers it. On the iPhone, **Add a goal…** is also under an aspiration when you open it in **Aspirations**.

### When you last looked at it

At the top of an aspiration, a goal with a date or an area, a grey button with an eye says when you last looked at it: **Looked at 12 days ago**, or **Not looked at yet**.

- Press it. A small box says how often that kind of note gets a look, and when the next look is due, for example "Goals with a date get a look every 3 months. The next look is due in 78 days."
- Press **I looked at it today** in the box. PARAGON writes `reviewed:` with today's date into the note's settings block, and the button says **Looked at today**.
- When the note already says today, **I looked at it today** is grey, because pressing it would change nothing.
- The same **I looked at it today** is on the right-click menu of a row in **Aspirations**, **Goals** and **Areas**. On the iPhone, press and hold the row.
- On the Mac and the iPad it is also in the facts panel of an aspiration's page in **Aspirations** and of a goal's page in **Goals**, as **Looked at**.
- It is the same date the **Weekly review** reads, so the note leaves **Due for a look** until it is due again. How often each kind gets a look is set in **Settings › Review rhythm**.
- A goal or an area that has ended, or is archived, has no button: it no longer comes up for a look.
- Projects do not have the button. They get a look every week, in step 6 of the **Weekly review**.

### How a note stands

Press the button in a note's header to say how it stands. A project or a goal can end in three
different ways, and the difference matters:

- **Done** — finished, and it did what it was for.
- **Missed** — it is over and it did not happen. A date passed, or you decided it had not worked.
- **Dropped** — you decided not to do it. Nothing failed; you called it off.

**Only Done counts towards a goal's per cent.** A missed or dropped project is left out of the sum
altogether: counting it as finished would be untrue, and counting it as nothing done would hold the
goal below full for ever.

**The day it ended is written down.** When you mark a project or a goal Done, Missed or Dropped,
PARAGON adds `ended:` with today's date to its settings block (frontmatter). The line goes at the
end of the block. A finished project then shows one grey line under its coloured band: **Done on
2026-10-21 · after 41 days · 17 tasks finished**. "After 41 days" counts from the `created:` line,
which every new note has had from the start; "17 tasks finished" counts the ticked top-level tasks.
A part PARAGON cannot know is left out.

- **Press the line to change the day.** Type it or pick it in the calendar.
- Changing from one ending to another (Done to Missed) **keeps the day**. **Set active** or **Put
  on hold** removes it, because the project is not over any more.
- **A project marked done before build 262 has no day.** PARAGON never guesses one: the line then
  says **Set the day it ended…** in a dashed grey frame, and you can press it if you remember.

Anything that has ended leaves the working lists — the weekly **Review**, the next actions, the
**Map**, and the list of notes you can move a task into. On the **Goals** screen it drops into a
closed group at the foot named after the ending.

The other two words are **Active** (you are working on it) and **On hold** (not now, but not given
up). The weekly **Review** offers the same choices when you right-click a project.

Older words still read as they always did: `achieved` and `completed` mean Done, and `paused` and
`someday` mean On hold. Nothing in your notes was rewritten.

### What is next for this goal?

When you mark a project **Done**, **Missed** or **Dropped**, PARAGON looks at the goal the project worked for. If nothing else is working on that goal, a card comes up in the middle of the screen, over a dimmed page, on the iPhone, the iPad and the Mac (since build 347; before, it was Apple's standard question box). It does not matter whether you marked the project in its own note, in **Projects** or in the weekly **Review**. The card reads **What is next?**, and under it "for" and the goal's name in goal gold. It has two big tiles side by side and a **Not now** button under them:

- **New project** (green, the project flag in a green circle, small words "keep going") opens **New** on **Project**. The goal is already chosen in the button that otherwise says **Serves a goal…**. Write the name and press **Save**.
- **Goal reached** (gold, the goal target in a gold circle, small words "mark it done") is there only after **Done**. It marks the goal itself Done, with its own day, and a short message at the bottom of the window says so. When it is not there, **New project** fills the whole width alone.
- **Not now** closes the card and changes nothing. So does a tap on the dimmed page around the card, and on the Mac the Escape key.

When the question comes, and when it does not:

- It comes only at the moment a project goes from working to over. Changing **Done** to **Missed** does not ask again. A project in the **Archive** does not ask.
- "Nothing is working" means no project and no goal with a date is still running under that goal. A project that is **On hold** is still the goal's project, so no question comes. An area does not count: an area keeps a standard, it does not deliver a goal.
- If the goal has itself ended or been archived, nothing is asked.
- While notes are still coming from iCloud, or iCloud is updating some, nothing is asked. PARAGON cannot know yet that nothing else works on the goal, and a wrong answer could lead you to mark the goal done. The goal's own page still has **Add a project…**.
- If you mark several projects one after another in the **Review**, the question comes once for each goal that is left with nothing.
- An aspiration is never finished. If a project that serves an aspiration directly ends and nothing else works towards it, the card reads **What is next?** for the aspiration's name, and has one tile, **New goal** (the goal target in gold, small words "keep going"), which opens **New** set to a goal serving that aspiration, and **Not now**. There is no **Goal reached** for an aspiration.
- Marking a goal Done with **Goal reached** does not start a second question about the aspiration above it.
- A reminder that you press while the question is on screen opens when you have answered it.
- After **Not now**, the goal's own page still has **Add a project…** (see **Adding a project from its goal**).

### The Aspirations screen

The **Aspirations** row lists your aspirations, one after another. Choose one and everything
working towards it appears beside it. On the Mac and the iPad that page begins with the
aspiration's band (title at 26 points in white) and its facts panel (see **Changing a goal's date and
measure**), then **The reason** (see below), then, in order:

- the **goals with a target date** that serve it, soonest first;
- the **projects** under each goal — finished ones struck through;
- the **next action** on each project. **No next action** in orange means there is nothing on
  that project you could start. A project where every open task is a line you are waiting on
  somebody else for is not orange: it shows a grey line, such as **All 3 open tasks are waiting
  for others**, as it does in the **Projects** list.

**Add a goal…** under the goals makes a new goal that serves the aspiration, and **Add a project…** under a goal with no project yet makes a project for it. You stay on the aspiration.

Each row is one title and one quiet second line, for example "1 goal · Not looked at yet ·
Health": how many goals serve it, **when you last looked at it** ("Looked at 12 days ago", or
"Not looked at yet"), and an area that serves it. When one of its goals needs attention, a small
orange capsule sits at the right of the row. An aspiration with nothing under it yet says
**Nothing serves this yet** in its second line.

Right-click a row (press and hold on the iPhone) for **Open the note** and **I looked at it today**.

**The reason** sits at the top of an aspiration, under its name. It is why this matters to you, in your own words, in the deep gold of an aspiration. It comes from the part of the note under `## Why`.

- Press **Reason…** and the whole text opens right there. Write it, then press **Save**. **Cancel** closes the box and writes nothing. Return does not save; press **Save**.
- The page shows the first four lines. When you wrote more, the box shows all of it.
- When no reason is written, a dashed grey line says **No reason written yet.**, and the button says **Write the reason…**.
- The Goal template puts a question under `## Why`: "What changes in my life when this is true?". The question is not a reason. It counts as nothing written. The same goes for the question in your own Goal template, if you have reworded it.
- **Save** puts your words in place of the question. A note with no `## Why` heading gets one, above its first other section. Writing it by hand in the note's text works as well.
- **Save** with an empty box takes the reason away, heading and all. When no reason was written, it changes nothing, so the template's question stays.
- If the reason was changed on your other device while the box was open, nothing is written. An orange line says what it is now, and your words stay in the box. Press **Save** again to use yours instead.
- While iCloud is still bringing a newer copy of the note, the button is grey. If no reason is shown yet, an orange line says why. Try again in a moment.
- On the iPhone the reason is the first thing inside an aspiration when you open it in the list.
- Only an aspiration shows a reason. A goal with a date does not show one yet, and neither do the picking list on **Today** and the **Weekly review**. The text under `## Why` in a goal with a date stays in its note.

**There is no per cent on an aspiration, and that is deliberate.** You never finish one, so a
figure would be a promise the idea does not make. Each goal under it keeps its own bar, where
the number is true.

### The Goals screen

The **Goals** row lists **every goal that has a target date**, whether or not an aspiration
holds it. You do not have to choose anything first. Three groups, in this order:

- **Needs a look** — the goals the weekly review has something to say about: past their target
  date, nothing serving them, no next action. It is where to start, not a fault list.
- **By date** — the rest, soonest first.
- **Done**, **Missed** and **Dropped** — closed, with the count on the heading. Press a heading
  to look back.

A goal with no aspiration above it carries a **Give it an aspiration** button at the right of
its row. Right-click any
row (press and hold on the iPhone) for the same list, with **Open the note** and
**I looked at it today** above it.

Every link in the chain has its own icon: an **aspiration** is a **star** — the north star,
what you steer by and never tick off — and a **goal with a target
date** is a **target**, what you aim at and hit on a day. A **project** is a flag, a **task**
is a ring, and an **area** is the four squares. They are the same icons the sidebar uses: the
row named **Aspirations** carries the star, the row named **Goals** carries the target, and the
star is used for one thing only in the whole app — an aspiration. A note's own header shows
which of the two it is, with the icon and in words: **Aspiration** or **Goal with a date**.
If you give an aspiration or a goal an icon of your own (see **Your own icon**), your icon takes the place of the star or the target in the lists and on its page. The row you are in (**Aspirations** or **Goals**) and the words at the top of the note still say which of the two it is.

They also have their own colours: an **aspiration is a deeper gold** and a **goal with a date**
is the lighter gold the Goals list has always used.

A goal with no aspiration above it carries a **Give it an aspiration** button at the right of
its row, which opens the list of your aspirations. Nothing is wrong with such a goal — it is a
loose end, not an error — but the chain only works when each link points at the next.

Each row is one title and one quiet second line: its **per cent**, then its **target date and
how long is left**, for example "0 % · 2027-08-15 · in about 9 months" ("11 days over" once it
has passed). When it **needs attention**, a small orange capsule sits at the right of the row;
the checks are the same ones the weekly **Review** makes, so the two screens agree. The measure
is in the facts panel on the goal's page.

Press a row and, on the Mac and the iPad, the goal's page opens beside the list: its band (title at
26 points in white, per cent large) and its facts panel (see **Changing a goal's date and measure**), and the projects that
deliver it in a tinted panel headed **Projects**, with **Add a project…** at its foot.

A goal that has ended leaves the live lists and gathers at the foot under the name of its
ending — **Done**, **Missed** or **Dropped** — closed, with the count beside it. Press the
heading to look back. Inside an aspiration the same groups sit below the live goals.

A goal or aspiration also shows **what changed lately**: tasks finished in the last 30 days,
how many projects are finished, and when something last moved. When nothing can be counted the
line is not shown at all.

**All of them.** The button at the top right of the **Aspirations** screen opens every
aspiration at once, as one outline: each aspiration, the goals that serve it, the projects under those, and
the next action on each. Goals with no aspiration are at the foot, so nothing is missing. Press
it again for one at a time. On the iPhone the same button opens every row; tapping one row
closes the rest.

The **Note** button at the top of the column shows the goal's own text instead of the chain.
Press it again to go back. On the iPhone there is no second column, so an aspiration folds open
where it stands. Type in the search field and the ordinary note list comes back.

### How far a goal has come

Every goal with a target date shows a bar and a per cent, on its own page, in the Goals list and on its row in **Weekly review**. The figure is worked out from the projects under the goal. You never type it in.

Every project counts the same, whatever its size, so a project with forty small tasks does not drown one with three big ones.

- A project marked **done** counts as a whole one.
- A project still running counts as the share of its tasks that are ticked. Sub-tasks and cancelled tasks are left out, and so a project with no tasks yet counts as nothing done.
- The goal's figure is the average of its projects.

**Areas are not counted.** An area is something you keep up, not something that finishes, so counting one would hold its goal below full for ever.

**An aspiration has no bar of its own.** You never finish one, so there is nothing for a per cent to mean. Each goal under it has a bar, and that is where the figure belongs.

**No bar at all means there is nothing to measure yet** — no project under the goal. That is not the same as nought per cent, so the app draws nothing rather than an empty bar.

The per cent never says 100 until everything really is finished, and never says 0 once something has moved.

## Today, Calendar, daily and weekly notes

- **Today** shows the day's calendar events, a row for each running project with its next task (since build 424, see **Projects on Today** below; before, a list **Next actions** with one task per project; a line you are waiting on somebody else for is never a next task), overdue tasks (date or deadline passed, since build 325), tasks due today (date or deadline is today), and undated tasks marked `!!` or more. The events are kept short here — one line each, with the place after the name — because they share the screen with everything else. Press the word **Calendar** in that heading to fold the events away; the number beside it (a small capsule in the heading's colour) still says how many there are, and pressing it again brings them back. **Projects** (before build 424, **Next actions**), **Overdue** and **Due today** fold the same way (since build 291), and the app remembers which are folded. The big "0 due today" number is no longer in the purple band: the **Due today** list says it. Instead the band carries a small round white calendar button (since build 304): it opens today's note, or creates it while there is none (hold the pointer over it on the Mac to read **Today's note** or **Create today's note**). Tasks written in today's note still show under **From today's note**, but only when there are some. In a calendar row, the "open in Calendar" mark is a small round button tinted in the event's calendar colour. The day's date is in the band, in small white words, written like **Thursday 2026-11-12** (since build 309; before, "Thursday, 12 November"). On the Mac it has a line of its own under the title and the three round buttons, the whole width of the band, so it is never cut off. On the iPhone it is in one row beside the buttons. The **Overdue** heading carries two small buttons: a **sun** moves every overdue task to today, a **sunrise** moves them all to tomorrow. They are the same two pictures the Inbox uses for those dates. One press does the lot, and nothing is asked first. A short message says how many moved, and it has an **Undo** button for about eight seconds: each task gets back the date it had before (see **Undo for one-press changes**). Since build 304 the buttons are in one row: at the top are three small round buttons, the same size, in this order: today's note (a calendar), **Start** (an orange cup; since build 335 it turns Today into the picking list, before it opened the page Start the day) and **Close the day** (a lilac moon): the note, the morning step and the evening step. Since build 312 each has one tiny word under it: **Note**, **Start** and **Close**. The pictures and the places are unchanged, and the band is about 13 points taller. Before, they were pictures only. On the Mac, hold the pointer over one and its full name appears. The band is one row shorter than in build 303, so the lists start higher.

- **Projects on Today (since build 424).** Before, Today had a list **Next actions**: one task per project, with the project's name in small words under it. Now the section is **Projects**, one row per running project (status Active, not archived).
  - **A row says**: the project's name; **"5 of 8"** behind a small green bar (how many tasks are finished); **"Deadline in 9 days"** behind the pennant, orange once the day has passed; an orange capsule **"Stalled 16 days"** when no task was finished for 14 days; "2 overdue" behind the warning triangle, in orange, when a task other than the one shown is late; and the project's real next task, with its tick circle, its date (orange once it has passed) and the button **Start the clock**. A `#milestone` line is never the next task.
  - **Where the button stands** is a fixed rule: on the iPhone beside a task of up to 14 letters that shows no time and no name at its right end, at Apple's standard text size or smaller; under the task in every other case, always on the Mac and the iPad. So the row never changes shape while you rename the task in place.
  - **Start the clock** is full-colour copper with the timer mark. It starts the focus clock on that task. While the clock runs on that task the place says "The clock is running" or "The clock is paused" and is no button. It is left out where no timer bar can be shown.
  - **The order**: late projects first (the deadline has passed, or an open task's day or deadline has; the same rule as **Overdue** and the weekly review), then stalled ones, then the rest; inside each group the fewest days left first, a project with no deadline last, in the order you gave them in Projects.
  - **Five rows, then "Show all 7".** Press it for every running project; it turns into **Show the first 5**. Today opens with five again. With five or fewer there is no button.
  - **No next task**: grey words say what the project needs: "All 3 finished · No next action", "Its one open task is waiting for someone · No next action", "No next action" (its lines are all for someday, steps, milestones or called off), or "No tasks yet" when the note has no task line at all. No clock button.
  - **A row is the project's summary, not a task list.** **Overdue** and **Due today** are complete, as before build 424: every task whose day has come stands there, whatever project it belongs to. So folding **Projects** away hides no task that is due, "Nothing due today" is true, the band's "2 overdue" and the headings count every late task whether five rows show or all, and **Move every overdue task** moves every one. A project's row names its real next task also when that task stands under **Overdue** or **Due today**; there its date is orange in both places, so it reads as the same thing.
  - **Each task once among the task lists**: From today's note, Overdue, Due today, Important. The number at **Today** counts every task for today once (overdue, due today, in today's note); a next task with no date is a suggestion and is not counted.
  - **While picking**, every running project shows (no "Show all", so no pick is ever folded out of sight). A row offers **Pick** only for a next task that stands in no list; for one that stands under **Overdue** or **Due today** the row says "Next: Call the insurer. Pick it under Overdue, below.", so each task has one Pick. A task marked **First** last evening stands at the top only, also when it belongs to the sixth project or a later one, and its row says so. No clock button while picking.
  - **A press on the row** opens the project. With no running project the section is not drawn.
  - **Narrow and large**: in the 220 to 280 point column on the Mac and the iPad, and at the largest text sizes, whole facts move to the next line and the button goes under the task; its words are never cut.
- **One thing on Today (since build 332).** Before, every screen was a list and nothing showed only the one next task; the band had 3 small buttons: **Note**, **Start**, **Close**. Now there is a fourth, **One** (a ring with the figure 1), to the left of the three. They keep their places. It opens the page **One thing**: the heading, one task in large type, one small line, three buttons and a tiny line at the foot. No start screen shows it; you asked for a page of its own.
- **Your reason on One thing (since build 334).** Before, the reason written on an aspiration showed only on the aspiration's own page. Now the page **One thing** shows it as one line under the task's why-line, when the task leads to an aspiration with a reason: from the task's note (a project or an area) to the goal in its `goal:` field, on to that goal's own goal, up to a goal with the horizon **life** (an aspiration). At most 6 steps, and a circle in the links ends the search. The line is in the aspiration's gold, in italics, centred, at most 2 lines, 10 points under the why-line. The template's own question under **Why** does not count as a reason. No aspiration or no reason: no line and no gap. The line cannot be pressed.
  - **The small line** says why it is the one and the note it is in: "Overdue since Friday · Car". Overdue is "Overdue since yesterday" for 1 day, "Overdue since Friday" (the weekday) for 2 to 6 days, "Overdue since 2026-11-03" from 7 days on. A task due today is "Due today at 14:00", or "Due today" with no time. A next action is "Next action".
  - **Done** (full colour) ticks the task, and the next one comes. **Not now** sets the task aside for today and the next one comes. **Start focus** starts the focus timer on the task and closes the page; it is not shown where a task cannot be focused on. The tiny line says "3 more after this", "1 more after this" or "The last one for now". **Close** is top left (Escape on the Mac) and changes nothing.
  - **Which task.** 1. Overdue, the one overdue longest first; on the same day a task with a time comes before one without, then the earlier time. 2. Due today: tasks with a time first, by time, then those without. 3. The next task of each running project, one per project (the tasks that stand in the rows of **Projects** on **Today**, all of them, also those behind **Show all**; before build 424 the **Next actions** list). Their order here is the order of the notes, not Today's order of projects. Never offered: done or cancelled tasks, someday tasks, tasks you are waiting on someone for, and tasks dated in the future. "Overdue" and "due" go by the same day **Today** uses: the earlier of the do-day and the deadline.
  - **Not now is only for today, only on this device.** Nothing is written into the note. The task is not shown again on the page today. The next day the list is forgotten and the task is offered again. **Show them again** (on the "nothing left" page) brings them back at once.
  - **Nothing left.** "Nothing for now." Under it: "Nothing is overdue, nothing is due today, and no project has a next action waiting." or, when you set tasks aside, "You set 3 tasks aside for today." with **Show them again**. The main button is **Close**.
- **Now and Then** on **Today**: on a day with a plan, two short lines under the date say where you are in it. The first starts with **Now** and names the plan block you are in, for example **Now 09:30 – 11:00 Write the offer**. On its right is a small copper brown button with a clock (before build 365, orange). Press it and the focus timer starts on that block, and the bar appears at the bottom, as usual. If exactly one open task has the same name as the block, the timer can tick that task off when you stop it (see **The focus timer**). While the focus timer runs on that block, the timer's mark is shown in place of the button (since build 352; before, a small dot): copper brown while the clock runs (before build 365, orange), grey while it is paused. The mark also shows when the clock runs on a task with the same name as the block, such as the task the block was made from. The second line is grey and starts with **Then**: the next block and when it starts, for example **Then 11:00 Call Anna**. It has no button. The lines change by themselves when a block starts or ends. When nothing is on now, only the **Then** line is shown. When the day has no plan, or the last block is over, nothing is shown, and **Today** is as short as before. Only plan blocks are shown here; your calendar events are under **Calendar** further down. On the Mac, hold the pointer over the clock button and its name appears.

- **The Training line** (since build 369). When AMS Triathlon Training has a plan for today, one line under **Now** and **Then** says what it is, for example **Training: Run 45 min** or **Training: Swim done, Run 45 min**. Everything done says **Training: done**, a rest day says **Training: rest day**, and a missed session says **missed** after its sport. It is one row, cut off at the end if it is long, and it has the small "opens another app" mark at its end. Press it and AMS Triathlon Training opens: on the session when exactly one is still to do, otherwise on its Today page. PARAGON only reads; it changes nothing in Triathlon and has no Done button for it. Nothing is shown when Triathlon has not been opened today on this device, or is not installed, or its note is more than 36 hours old. It needs Triathlon 2.8 or newer on the same device (the iPhone's note does not reach the iPad or the Mac). It is not drawn while you pick (see **Picking for today**).

- **The weekly review is late** (since build 315). When the last **Review done** is more than 7 days old, one line under the date on **Today** says so, for example **Last weekly review: 9 days ago**, in the Weekly review's colour. Since build 330 it reads **Last weekly review: 9 days ago. Whenever you are ready.** Tap it (click on the Mac) to open the **Weekly review**. A review done exactly a week ago is on time, so a review every Sunday never shows the line. Before the first **Review done** there is nothing to count from, and the line is not shown.
- **No weekly review yet** (since build 316). When PARAGON has been used on this device for 7 days or more, and **Review done** was never pressed, the same place on **Today** says **No weekly review yet**. A press opens the **Weekly review**. After the first **Review done** it is gone for good, and the line above takes over. It is not shown while notes are still coming from iCloud. At the first start of build 316, PARAGON notes your first day: today, or the day of the oldest backup inside the vault when that is earlier.

- **Picking for today (since build 335).** Before (up to build 334), **Start** on Today's band opened a second page, **Start the day**, with its own copy of the list. Now there is no second page. Press **Start** and Today's own list becomes the picking list. Press **Start** again, or **Done**, and it turns back. While you pick, the **Start** button on the band is drawn filled. Since build 330 the overdue tasks have no exclamation mark and the calm evening colour, not orange. A line you are waiting on somebody else for is not a next action; it shows with the dated tasks once its follow-up date has come.
  - **The dark strip.** Right under the band: **Picking for today** on the left, **Done** on the right. **Done** plans nothing and drops the picks.
  - **This morning.** At the top of the list a card with up to two lines. **Last evening:** the line you wrote yesterday in **Close the day**, under **How was today?**. The line belongs to the day on which you pressed **Done**: if you close the day after midnight, it goes into the new day's note, and the next morning nothing is shown here. **This week:** the goal for the week, the same line as on **Today** (you write it on **Calendar › Week**). Each line is shown only when it has something to say, and with neither there is no card. If yesterday's note or this week's note is still coming from iCloud, the card says so. While you pick, the week's goal line that Today normally shows under the band is not drawn a second time. Today's own **Calendar** section is there as always; the old folding box of events is gone.
  - **Add an action for today.** Under the card, a field with a **+** beside it. On the Mac the cursor is already in it when picking starts, so you can type at once. Type something that came to mind and press **+** (or Return). It goes to the Inbox, dated today, and appears under **Due today** already picked. The field stays ready for the next one. If you type your own date, for example `>2026-10-02`, that date is kept, and the action is saved to the Inbox but not shown in today's list. On the iPhone, drag the list down to put the keyboard away.
  - **Pick on every task.** Every task row on Today has **Pick** in front of it (**Picked** once chosen), in Today's own sections and order: **From today's note**, **Projects** (each project's next task, since build 424; before, **Next actions**), **Overdue**, **Due today**, **Important, no date**. Tasks under **From today's note** and **Important, no date** can be picked too; the old page did not list them. On the iPhone **Pick** is the large button in front of the tick circle; on the Mac and the iPad, where Today is a narrow column, it is the small **Pick** capsule. The round circle after it marks the task as done, as everywhere else. Tasks you marked **First** in **Close the day** come first, in their own section **Marked first last evening**, and are not drawn a second time below. An action already in today's plan says **In plan** and the time (for example **In plan 09:30**) in place of **Pick**.
  - **How long? (changed in build 337).** Before (builds 335 and 336): while you picked, a task with no time showed a dashed **How long?** button at the right of its row, although **Pick** on such a task already asks "How long?" first. With **Pick**, the circle, the title and the button, a title such as "Water the plants" wrapped to 2 lines on the iPhone and a long one to 3, also in the Mac's 300-point column. Now: while you pick, a task with no time shows nothing at the right. **Pick** asks "How long?" (when **Use task times** is on) and then picks it, as before. One row keeps the button: a task you typed into the field is picked at once, with no time, and the foot counts it as 1 hour. That row still shows the dashed **How long?**, so you can give it a time there. A task that has a time keeps its time pill, such as **45 min**. On the Mac the small **Start the clock** button that appears under the pointer is not drawn on picking rows either. **Plan** is unchanged: the dashed **How long?** stays there.
  - **The foot.** As soon as one task is picked, a bar appears at the foot: the lines "Picked", "Free until 16:00" and "It fits before 16:00." (only with **Use task times** on), and one full-colour button, **Plan 1 action** or **Plan 2 actions**. With nothing picked there is no button; **Done** on the strip is the way out. **How wide (since build 336).** Before (build 335), on the Mac and the iPad the foot ran the whole width of Today, so with no note open the button was about 1,060 points wide on a large Mac window. Now on the Mac and the iPad the foot is at most 420 points wide and sits at the left. With a note open beside Today (a column of about 300 points) it is as wide as the column, as before. On the iPhone the button is as wide as the screen, as before.
  - **What the plan button does.** Each pick goes into today's plan as a block as long as the task's own time, or one hour when it has none, in the free time left today: after the time it is now, and never on top of a block you already have, a calendar event or another task that has a time of day (a call at 14:00 keeps its hour). A task in a note that is still coming from iCloud is not known yet, so its hour is not kept free; the message after the button then says so, and **Plan** shows the task once its note has arrived. **A picked task that has a time of day goes in at that time, if the hour is free**; if it is taken, or the time has already passed, the block goes into the first free time instead. Nothing is placed after midnight; if not all of them fit, a message says how many did ("Added 2 actions to today's plan."). The blocks are ordinary plan blocks — move them or make them longer on **Plan**. Then picking ends.
  - **Ways out.** **Done** on the strip; the plan button; **Start** on the band again; **Escape** on the Mac. Picking also ends by itself when the day changes. Your picks are kept while you look at another section or open a note and come back. **Escape on the Mac (since build 337).** Before: Escape left picking only when something in **Today** held the keyboard (after a click into the list or the field); otherwise nothing happened. Now: Escape presses **Done** on the dark strip wherever the keyboard is in the main window. Nothing is planned, and the picks are kept for the day, as with **Done**. Not tried with a real key press on a Mac.
  - **While you pick.** The round **+** button of the iPhone steps aside, because the foot belongs to the plan button. Swipes on a task row (**Done**, **Tomorrow**) are off; the tick circle and the row's menu work as always.
  - **Gone since build 335:** the separate page with **Cancel** in its top bar, and its three count capsules ("N overdue", "N due today", "N picked"). The section headings and the plan button carry those numbers.
- **Morning reminder.** In **Settings › Morning reminder**, turn on **Remind me to start the day** and choose a time (07:30 unless you change it). PARAGON then sends one notification every morning at that time: "Start the day. What matters most today? Pick it and put it in your plan." Press it and **Today** opens in picking (since build 335; before, the page Start the day opened). On the iPhone the keyboard does not come up by itself, so you see the whole list first. It comes every day, at the weekend too, because your leisure tasks are in PARAGON as well. Turn the switch off and it stops.
- **Evening reminder.** In **Settings › Evening reminder**, turn on **Remind me to close the day** and choose a time (21:00 unless you change it). PARAGON then sends one notification a day at that time. Press it and **Close the day** opens. Turn the switch off and it stops.
- **The explanation in picking and in Close the day (since build 312).** **Close the day** shows its paragraph of explanation by itself the first 3 times you open the screen; from the 4th time there is only a small hand-drawn info mark, called **What to do here**; press it to show the paragraph, and again to hide it. Picking on **Today** has the info mark from the very first time (since build 338; before, it showed the paragraph by itself the first 3 times, like **Close the day**). Since build 337 the paragraph under the field while picking is short. Before: four to five sentences (55 words with **Use task times** on, 46 with it off), about half an iPhone screen. Now, with task times on: "Pick marks what matters today. Each pick becomes a block in today's plan; a task with no time asks how long first." (22 words); with task times off: "Pick marks the two or three that matter most today. Each pick becomes a one-hour block in today's plan." (19 words). (Before build 352 both started "Press Pick on…".) It is folded behind the info mark from the first time (since build 338); the list of tasks starts about 2 lines higher on the iPhone. The one-line hints under the fields are unchanged. Before, both paragraphs were shown every day and pushed the tasks down the screen.
- **Both reminders work the same way.** The first time you turn one on, the iPhone or the Mac asks whether PARAGON may send notifications. That one answer is for both reminders and for the focus timer. Under the time, Settings says when the next reminder will come, for example "Next reminder: tomorrow at 07:30", or with the day when it is further away: "Next reminder: Saturday 2026-11-14 at 07:30". Times are always 24 hours. If no reminder can come, it says why in orange and where to change it. Each part has its own **Try it now**, which sends the same notification once, so you can try it now. Press that notification and the same screen opens as from the real one. Below the button it says what happened: when it was sent, and 15 seconds later whether the iPhone or the Mac delivered it. The iPhone and the Mac each have their own switches and times. A Focus mode, such as Do Not Disturb, can hold a notification back, and PARAGON cannot see that.
- **When you press a reminder and a screen is already open.** If it is the same screen, it stays as it is, with what you typed in it. If another screen is open, such as **New**, nothing is closed and nothing you typed is lost: **Today** in picking or **Close the day** opens as soon as you close that screen. If the focus timer's question is open, or the card **What is next?** is on screen, it opens after you have answered it. On the Mac, if the main PARAGON window is closed, it opens when you next open the main window. The Settings, Help and **Plan** windows do not open it.
- **Close the day** is one page you work down and finish. From the top:
  - **Did not happen**: everything still open that was due today or earlier. Each has a
    **Tomorrow** button and a **Day…** button for another date, and **Move all to tomorrow** is
    under them. These are real tasks, so you can tick one off if you did it after all. Tasks
    with no date are not here, because a task that was never promised to today did not fail
    to happen.
  - **Tomorrow's calendar events**, with tomorrow's date, then **To do tomorrow**:
    everything dated tomorrow (including what you just moved there) and a few next actions. Press **First** at the left of the
    ones that should come first. That only marks them: in the morning, picking on **Today** shows
    them first in its list, above everything else, under **Marked first last evening**. No block is made. Press **First** again
    to take the mark off. The marks are kept in the vault, so a mark made on the iPhone is also
    there on the Mac.
  - **How was today?**: one line ("One line, if you feel like it"), kept in that day's daily
    note under a heading called **Looking back**. On the Mac the cursor starts in this field when
    the screen opens. It is ordinary text: nothing counts it and it never becomes a task. The
    next morning, picking on **Today** shows it in the **This morning** card, and step 8 of the
    **Weekly review**, which looks back at a whole week, shows it again, and so does that day's
    card in **Done**. Clear it and the heading goes too.
  - **When nothing was ticked** (since build 330), this part says: No task was ticked off today. That is a day too.
  - **What you did today**: how many tasks you finished, and what they went towards — an
    aspiration, a goal, an area, or the project itself — with how many for each. The names of
    the tasks are on the **Done** screen.
  - **Planned and worked**: a small table with three columns, **Task**, **Planned** and
    **Worked**, and **All of today** at the bottom. **Planned** is the length of the block in
    **Plan**. For a task you worked on without a block, it is the task's own time, such
    as **45 min**. **Worked** is what the focus timer wrote under **Worked** in today's note. A
    time worked that is longer than the time planned is orange and bold. A dash means there is
    nothing to show: no block and no task time, or the timer was not used on it. Blocks and work
    are put on one row by their name. A block made by picking on **Today** has the same name as the
    work on that task, so they meet on one row. If you change the name of the block or of the
    task afterwards, also by adding a tag, they show on two rows, and **All of today** counts the
    planned time of both. If two tasks have the same name but different times, neither time is
    used. With **Use task times** off, a task's own time is not used here. A timer that is not
    stopped yet is not in the table: its time is added when you stop it, and a line under the
    table says so.
  **Done** saves the line; **Cancel** does not — but the tick boxes, **Tomorrow**, **Day…** and
  **First** save as soon as you press them.
- **Actions** lists every open task in the vault, grouped by its note. On the iPhone (since build 385) a tap on a group's heading folds that group (chevron up = open, down = folded; remembered between visits; the **Open** button stays). Since build 301 the boxes at the top are small, rounded chips on the Mac and the iPhone alike (**Search** got the same chips in build 302). Each row has a small grey capital name (**WHEN**, **MARK**, **TAGS**) instead of a big green heading; a chip that is off has a soft grey fill, a chip that is ticked is filled in the screen's green with white words and a small tick. The empty gap under the boxes is gone: the area is only as tall as its boxes. The chips narrow the list: **When** (Overdue, Today, Next 7 days, Later, No date), **Mark** (Next action, Important, and since build 330 **Someday**) and **Tags**. Tasks put aside for someday are left out of the list until the **Someday** box is ticked, even when no other box is; ticked, the list shows them with the rest. The word `someday` is not one of the boxes under **Tags**: it has its own box under **Mark**. Boxes in the same row mean "any of these"; boxes in different rows are all required together. Since build 362 there is a fourth row, **WHO**, after **Tags**, with one box, **Mine** (box id `actions.box.who.mine`; hover text: "Only your actions: those with your name or no name"). Ticked, the list shows the tasks whose **Who does it** name is your name (capitals do not matter) and the tasks that have no name at all; tasks that name somebody else are left out. It is added to the other rows like any row, and the line under the boxes says **Mine**. Since build 365 the box shows how many actions are yours, for example **Mine 12** (the rows you would see once it is ticked; **Mine 0** when none). The row shows only once **Your name** is set (in the **Share** window; the notes folder keeps it as `myName`), because without your name PARAGON cannot tell whose a task is; a ticked **Mine** stays visible so it can be unticked. Since build 312 the top of the screen is one row: the switch **Actions 3 | Waiting for**, with the number of open actions inside it, and a button with the word **Filter**. **Filter** shows the boxes and folds them away; it is there only on the **Actions** half. Only while a box is ticked, a second line shows the ticked boxes, a count such as "2 of 5", and **Clear**, which unticks everything. So the list is never quietly narrowed. Before build 312 the filter was a picture with no name, and the line "Every open action" stood under the title; both are gone.
  - **Waiting for.** Since build 312 it is the right half of the switch **Actions | Waiting for**, on the iPhone and on the Mac. When lines are waiting, the half shows how many, for example **Waiting for 2**. On the iPhone the words of the chosen half are in the green of **Actions**. Before, it was a small hourglass button with no name beside the heading. While **Waiting for** is chosen, the column shows the lines you are waiting on other people for, one heading for each person, instead of the boxes: the boxes sort actions, and this list sorts people.
  - **What a waiting line is.** An open task with the tag `#waiting`, or one that starts with the words **Waiting for** (capitals do not matter). It looks like this in the file: `- [ ] Waiting for Anna: the quote >2026-11-06 #waiting @since(2026-11-01)`. Lines you wrote by hand are found too, even with no tag. The name is the words between **Waiting for** and the first colon; the thing is what follows. A line with no colon has no name. It is listed under **Someone**, with **No name given**. Anna and anna are one person. A ticked or cancelled line is not waiting any more, and neither is a line in a project that is done, missed, dropped or archived.
  - **The list.** First a count line, for example **4 things · 2 people**. Then one heading for each person, A to Z, with **Someone** last. Under a heading every line is an ordinary task row, with the note it lives in: tick it when the answer came, and the line is done. Under it a grey line says when to follow up and how long you have waited, for example **Follow up 2026-11-06 · waited 5 days** (before build 309: "Follow up Fri 6 Nov"). The follow-up date is the line's ordinary date. A line with no date says **No follow-up date**. When the date has passed it says **Follow up was 3 days ago**, in red. Inside a heading the lines go by follow-up date, then the longest wait.
  - **How long you have waited needs `@since`.** `@since(2026-11-01)` on the line is the day the waiting began. A task line has no date for when it was made, so without `@since` the line never says **waited**: PARAGON would have to guess. **Waiting for…** and the **Waiting for** snippet both write it. A snippets file you already have is not changed; add `@since({{date}})` to its **Waiting for** line by hand if you want it.
  - **Follow up next week**, under a line, moves its date one week on: from its date, or from today when the date has passed or there is none.
  - **Nothing waiting.** The list says **Nothing is waiting for anyone**, with one button (since build 315): **Make a line wait…**. It opens Quick capture with the words "Waiting for " already typed. Write the name, a colon and the thing, like "Waiting for Anna: the quote", and press **Save**. The line lands in the Inbox and shows in this list under Anna. While notes are still coming from iCloud it says that instead, and an orange line under the count says how many are missing: the list may be short until they arrive.
  - **Making a line wait.** Right-click a task (press and hold on the iPhone) and choose **Waiting for…**. A small window asks **Who?**. Type a name, or press one of the people you already wait for, and press **Add** (or Return). PARAGON writes `Waiting for Anna: the quote` with the tag `#waiting` and today as `@since`. A task with no date also gets a follow-up date one week from today; a task that has a date keeps it as the follow-up date. Choose **Waiting for…** on a line that is already waiting and the window starts on its person: a new name changes the name and keeps the day the waiting began. **Not waiting any more** takes the words, the tag and `@since` off and keeps the date. If nothing but the name follows **Waiting for**, the name becomes the task's words. The Inbox's own line menu has no such item; file the line first.
  - **A task put aside for someday is never your next action** (since build 330). It is left out of the next task on a project's box, of the next actions on **Today** (picking too) and **Plan**, and of the next task on the Goals and Aspirations screens, even when it carries `#next`.
  - **A waiting line is never your next action.** It is left out of the next task on a project's box, of the next actions on **Today** (picking too) and **Plan**, and of the next task on the Goals and Aspirations screens, even when it carries `#next`. **Make this the next action** is not offered on a waiting line, so it cannot take `#next` off the real next action. A line that has a date is still in the lists by date, and that includes **Overdue** and **Due today** on **Today** (picking too) and on **Plan**: when its follow-up date comes, chasing it is something to do. It is also in **Actions** and the Calendar. The **Next action** box under **Mark** means the `#next` tag and is unchanged.
- **Done** is a diary of the last 12 weeks: this week and the 11 weeks before it, each from Monday to Sunday. The newest day is at the top. The line at the top says how many tasks you finished this week and in the 12 weeks, for example **6 done this week · 212 in 12 weeks**. It is not shown until a finished task carries a day. Under it, **Last 12 weeks** shows one small square for each day: each column is one week, with Monday at the top and this week on the right, and the months above the columns, written like **2026-11**. The stronger the colour of a square, the more tasks were done that day; a grey square means nothing was ticked off. A day whose note is still coming from iCloud has an empty square with an orange dashed edge, and it says so: that day may not be empty, its note is just not here yet. The days still to come this week have no square, and nor do the days before you first ticked off a task with a day: for those the notes cannot say. Today's square has a frame around it. On the Mac, hold the pointer over a square to see its day and how many tasks were done. Press a square to go to that day in the list below; only a day that is listed can be pressed. Press **Last 12 weeks** to fold the squares away, and again to bring them back. The iPhone and the Mac each remember this on their own. Each day starts with a small card:
  - The day's name, for example **Today**, **Yesterday** or **Tuesday 2026-10-14**.
  - A grey line with how many tasks you finished and the time on the focus timer, for example **6 done · 2 h 40 min worked**. When the timer was not used that day, no time is shown.
  - The line you wrote that evening under **How was today?** in **Close the day**, beside a lilac moon.
  - Small labels for what the work went towards: an aspiration, a goal, an area, or the project itself, each with how many tasks. Tasks ticked in that day's own daily note share one label, **Daily note**. A weekly note, or an earlier day's note, keeps its own name, for example **Week 43 · 2026** for a weekly note or **Monday 2026-10-19** for a daily note.
  - Under the card are the tasks you finished that day. Press one to open the note it came from.
  - A day when you ticked nothing, but wrote a line in **Close the day** or used the focus timer, is listed too. Its grey line says **Nothing ticked off**.
  - A task counts on the day in its `@done(…)` stamp. A task ticked with no stamp has no day, so it is not listed here.
  - If a day's own note is still coming from iCloud, its card says **Still coming from iCloud** in orange, in place of the evening line. That line and the timer time are in the note, so they show when it arrives. On the iPhone an orange line at the top of **Done** also says that notes are still coming. When nothing is listed while notes are still coming, **Done** says so instead of saying there is nothing.
- **Calendar** lets you pick a day, week or month. The day view can show a month grid with week numbers and a short bar under every day that holds something — in the colour of the text for tasks due, orange if one is overdue (red before build 424), the Calendar's purple for calendar events, grey for a day that already has a note. Today's date is bold with a short line under it; the day you chose has a filled circle. (Before build 352 these were small dots, events were in your Mac's accent colour, and today had a ring.) Under the grid is the day itself: its events, what is due, what got done, and a button to open or create the daily note. The grid is off to begin with, because the day itself is what the screen is for: press the **calendar** button in the day's top row to show it, and press it again to put it away. The button is lit while the grid is showing, and the app remembers your choice. Move with the arrows, the Today button, or the left and right arrow keys. Drop a task on a day to give it that date. The day's heading is written like **Thursday 2026-11-12**. The grey line under it starts with the week, for example **Week 46 · 3 due · 2 events** or **Week 46 · nothing planned** (before build 309 it said "v. 46"). The heading of the month grid and of **Calendar › Month** is the month, written **2026-11**, and the seven letters over the days are always M T W T F S S.
- **Calendar › Week** is where you plan a week. At the very top is **Goal for this week**:
  one line that says what the week is about. When the arrows move to another week, the box
  says so: **Goal for next week**, **Goal for last week**, **Goal for week 45**. Press the box, write the line, and press Return
  or **Done**. An empty box is grey and dashed; a written goal is gold. Save an empty line to
  remove the goal. It is kept in the week's note as `focus: …`, and **Today** shows it in one
  line under the date. Below the goal is **Not planned yet**: every open task
  with no date yet, next actions first, drawn as dashed tiles. Under it is a row of seven small
  cells, one per day, each with the number of tasks due on it — today's cell is marked. Under
  the number is the total of their task times, for example **2 h 30**; a task with no time
  adds nothing. **Drag a
  tile onto a cell** and the task gets that day. You can drag onto a day's heading further down
  as well, and you can drag a task from one day to another the same way.
  The tray shows the first twelve and says how many more there are. It is not drawn at all when
  there is nothing to put in it. A task written in a daily note is never in the tray: it is already on that
  day by being there.
  The quickest way in is the **Week** button at the top of the **Plan** screen. On the iPhone, since build 312, that button shows the week inside the **Plan** tab, under the title **Plan the week** (see **Plan**).
  The heading over the seven days names the week and its first and last day, for example
  **Week 46 · 2026-11-09 – 2026-11-15**. Each day's heading is written like **Thursday 2026-11-12**,
  and the seven small cells say **Mon**, **Tue** and so on. A day with nothing on it says **Nothing planned**.
- A daily note shows the day's events and the tasks due that day above its own text. A weekly note shows all seven days as a plan: drop tasks onto a day, tick them off there. Each of the seven days is written like **Thursday 2026-11-12**.
- **The name of a daily or weekly note (since build 309).** In the top bar, in **Recent** and in every other list, a daily note is called by its day, for example **Thursday 2026-11-12**, and a weekly note by its week, **Week 46 · 2026**. Before, they showed the file's name, "20261112" and "2026-W46". The files keep those names. The heading PARAGON writes as the first line of a **new** daily note is unchanged, for example "# Thursday, 12 November 2026" (a new weekly note: "# Week 46, 9 Nov – 15 Nov 2026"). It is part of your note, so PARAGON does not rewrite it, in new notes or in old ones.
- **Reading a note on the Mac (since build 309).** While the cursor is not in the note, every "#" and "**" is hidden, on the first line too. So a daily note opens as "Thursday, 12 November 2026", not "# Thursday, 12 November 2026". Click into a line and the signs of that line show, so you can change them. The iPhone already did this.

### New in build 350: Your year and an older Resource

- **Your year.** In **Done**, the button **Your year** replaces the diary with one page until you press **Close** (Escape on the Mac). ‹ (**Earlier year**), the year, and › (**Later year**) change the year. The card says "Your year 2026", "N goals done", "N projects finished", "N tasks done", "Busiest month: March, with 34 tasks", twelve bars for the months, and the lists **Goals done** and **Projects finished** (40 at most, then "and N more"). Only goals with a date and projects marked Done with an ending day in that year are listed (aspirations never); tasks count by the day written on them; anything with no day is left out because it cannot be proved. Empty: "Nothing dated in 2026 yet. A task you tick off, or a goal or project you mark Done, shows up here on the day it happened." Notes still coming from iCloud: "Some notes are still coming from iCloud, so the year may be missing some of its days." **Share as PDF** makes one light page as tall as needed.
- **From your Resources.** A card on **Today**, after **Important, no date** (not while picking): one Resource note at least 30 days old, with its title and first line, **Open** and **Not today**. It is the same one all day on every device, and a new one the next day. **Not today** hides it for the day, on this device. Settings › Tasks › **Show an older Resource on Today** (on at start).
- **A project as a PDF.** Share › **As PDF** on a project adds one grey line under the title: "Active · Serves <goal> · In area <area> · Deadline 2026-12-01 · 3 of 8 tasks done".

**Today's band, swipe line and One button (since build 393).**
- **Band line.** Under the date: "N due today · N overdue". Each part is a button with a faint underline. A press opens that section if it is folded and scrolls to it. A part with 0 is left out. Not shown while you pick. iPhone, iPad and Mac. The band is one row taller (before, one row less).
- **Swipe line.** iPhone and iPad: under the first task one faint line, "Swipe right: done · swipe left: tomorrow". It goes once each swipe has been used 3 times on this device. Not while you pick.
- **One button.** The button and the page **One thing** show the figure 1 alone (before, a ring with a 1).
- **One left edge.** Band words and page titles both start 16 points in (the band's words were 20). In **Plan**, the day header starts 42 points in (before, 12), where the words of the lanes start. iPhone, iPad and Mac.

## Apple Calendar and Time Blocks

The app reads events from the calendars you choose in Settings › Apple Calendar. Events appear in Today and in daily notes. Double-click an event, or use its arrow button, to open it in the Calendar app.

The Calendar section shows the day's schedule in the right-hand column: hours down the side (always 24 hours: 09:00, 10:00), events in place, your time blocks on top, a line for the time it is now, and a strip at the top for all-day events and tasks with no time. A task that has a time of day is drawn at its hour, as long as the task's own time (`~45m`), or half an hour when it has none. An event that began the day before is drawn from 00:00 on this day, and one that goes on past midnight is drawn down to 24:00, so nothing runs out of the day; the time written under its name is still the event's own. Press **+ Block time** or double-click an hour to reserve time; click a block to change or delete it; drag a task onto an hour to block that hour for it. The **Note** / **Schedule** switch swaps between the schedule and the daily note. On the Mac, **+ Block time** and the switch are in the toolbar at the top of the window; on the iPhone and the iPad they are at the top of the column.

### Plan

There is a second kind of block, and it is the opposite of a Time Block: it stays inside
PARAGON. It is what the **Plan** section shows. **Go › Plan** (⇧⌘P) on the
Mac opens the same thing in a window of its own, which can stay up while you work in a note.

On today, a slate blue line crosses both lanes at the time it is now, starting with a short upright notch (since build 352; before, a dot). It moves as the day goes on. It is the same line the Calendar section's day view draws. The colour is its own on purpose: every other colour in PARAGON means a kind of note or a warning, and the time of day is neither.

The screen has three parts:

- **Actions** in the middle column: what is due that day, then your next actions. Each row is a
  real task: tick the circle to finish it, right-click (long-press on the iPhone) for the task
  menu, and press **+** to make a block for it. Under each one is what it serves — the goal its
  note belongs to, in gold, or the area it sits in, in pink.
- **Calendar** on the right: what is already booked that day, read from Apple Calendar. An event that began the day before is drawn from 00:00 on this day, and one that goes on past midnight is drawn down to 24:00. This screen draws the hours from 06:00, so the box is drawn from 06:00 on, and the times written in it are the event's times on this day. An event that ends before 06:00 is not drawn on this screen.
- **Time blocks** beside it: your own blocks. They hang on the same hours as the calendar, so
  you can see whether a block lands inside something already booked. Two things at the same
  time stand side by side at half the width, so nothing is hidden behind anything else. **Drag an
  action from the Actions column onto an hour here** and it becomes a block of one hour at that
  hour, named after the task. Nothing is asked first: drag its edge to make it longer, or
  right-click it to remove it. The task keeps its own tick box in the Actions column — a block
  says when you mean to do the work, it does not do the work.

**A task with a time of day is drawn there too.** Give a task a time with the **At**
line in its date window, and on the day it is due **Plan** shows a small card in the **Time
blocks** lane at that hour, as long as the task's own time (`~45m`), or half an hour when it
has none. Two things at the same hour share the width, as everything here does. The card looks
different from a block on purpose: no copper brown, a thin border in the colour of the text and a small circle, because it
is a fixed point in your day and not a block of yours. It cannot be dragged or made longer.
Press it to open the task's note; tick the task in the **Actions** column. Only open tasks are
drawn. A task that ends before 06:00 is not drawn on this screen, but it is in the Actions list.
A task that starts before 06:00 and ends after it is drawn from 06:00 on, and its card still shows
its own times. When a block of yours has the task's name and lies over its hour, only
the block is drawn, so one task is not shown twice.

On the iPhone the parts are one page instead. At the top, above the hours, the actions are
shown again as small dashed tiles under **Actions**, and they stay there while the hours scroll
under them. **Scroll to the hour you want, hold a tile, and drag it onto that hour** in the
**Time blocks** lane. **Since build 312 you can also tap a tile.** A small menu opens, with the
action's name as its title: **Next free time**, **Pick a time…** and **Cancel**. **Next free time**
adds a block and says "Added to your plan at 14:15." (with the real time). The block is as long as
the task's own time, or 60 minutes when it has none. It starts at the time it is now, rounded up to
the quarter hour (at 06:00 on another day), and never lies on a block, a calendar event or a task
with a time of day. It looks for room before your working day ends (Settings › Tasks › **Working day ends**) first, then until midnight. Since build 352, when the block ends after your working day, the message says so: "Added to your plan at 17:00. That is after your working day, which ends at 16:00." The block is still placed at the first free time, the same time as before: PARAGON does not refuse it. When there is no room, nothing is placed and
it says "No free time left on this day. Pick a time instead." **Pick a time…** opens the **New
block** sheet, the same one as **+ Block**, with the action's name, its length and the next free
start filled in. The hint above the tiles says "Tap one for a time, or hold and drag it onto an
hour." Up to six tiles are shown; the line beside the heading says how many more
there are. The full **Actions** list is still at the foot of the page, below the evening, for
ticking a task off, the task menu and the **+** button (which makes a one-hour block at the next
free hour). Tap a block to change its time. A short event or block — under about three quarters of an hour — is drawn on one line,
with its start time and its name.

The **Week** button shows the week, where you spread work across the seven days. On the Mac and the iPad it opens **Calendar › Week**. On the iPhone, since build 312, the week slides in inside the **Plan** tab: the title says **Plan the week**, the **Plan** tab stays lit, and the back arrow returns to your day. Before, the button moved you to **Browse › Calendar**, and the back arrow led to **Browse**. On the Mac the
**calendar** button beside it leads to the other kind of block, the ones that are real events in
Apple Calendar. On the iPhone and the iPad, since build 312, the last button in the row is the three small rings that mean "more"; it opens a menu with **Blocks in Apple Calendar**. Before, it was a calendar picture with no name. **+ Block** makes a new block. On the Mac these buttons, with the day arrows and
**Today**, are in the toolbar at the top of the window; the page keeps the day's name and its
summary. On the iPhone and the iPad they are at the top of the day.

**On the Mac you can drag a block.** Pick it up and slide it up or down to move it in time; it
snaps to five minutes and shows its new time as you go. Drag the small **grip** at the foot of a
block to make it longer or shorter. A click without moving opens the block instead. On the
iPhone a block is tapped, not dragged — the lane sits inside the page's scroll.

Opening a block gives you its name, a time field with **−** and **+** for quarter hours, and a
row of lengths to press. The line underneath says what it comes to, for example
**09:30 – 11:00 · 1 h 30 min**. Right-click a block (long-press on the iPhone) for **Remove**.
The arrows move a day at a time; on the Mac they are in the window's toolbar.

**A block is only for you.** It says where you mean to be, or what you mean to work on. It
never becomes a task, and nothing outside the app sees it — unless you ask for one to, which is
the next part.

**Putting one block into Apple Calendar.** Right-click a block (long-press on the iPhone) and
tick **In Apple Calendar**. The same tick is in the block's sheet, as **Also put this block in
Apple Calendar**. The event goes to the calendar under **Settings › Apple Calendar › Time
blocks go to**.

- A block that is also an event has a small **calendar** symbol beside its time.
- Change the block's name, its time or its length and the event follows it.
- Take the tick off, or remove the block, and the event is deleted.
- This is per block. Every other block stays inside PARAGON.
- If you edit a block's line **by hand** in the daily note, the app can no longer tell which
  event belonged to it. The event is left where it is rather than deleted; you can remove it
  from the **Blocks in Apple Calendar** list.

**Where the blocks are kept.** In that day's daily note, under a heading called **Plan**:

```
## Plan

TB: 09:30-11:00 Deep work on the IM plan

TB: 13:00-14:00 Pack for Granden
```

**One block per row, with a blank line between them.** In markdown, two lines written under
each other with nothing between them are one paragraph, and any reader — this app's own
**Read** mode included — draws them joined on a single row. The blank line is what keeps each
block a row of its own, here and in every other editor.

So they sync like everything else, and you can read and correct them by hand in any editor. If
the daily note does not exist yet, the first block makes it. In **Read** mode a plan line is
drawn as a block in its own copper brown (before build 365, orange), not as ordinary text.

Time Blocks are the one thing the app writes to Calendar. They are blocks of time you reserve, separate from tasks. Add one in the **Plan** section: it becomes an ordinary event in the calendar chosen under "Time blocks go to", and shows on all your devices. Click a block to edit it, right-click (long-press on the phone) to open it in Calendar or delete it. Nothing else in your calendars is ever changed.

## The focus timer

A clock you start on one task while you work on it. When you stop it, the time goes into
today's daily note, so you can see later how long things really took.

### Starting it

- Press the **How long?** button on a task (or its time, such as **45 min**) and choose **Focus on
  this** at the bottom of the list. Since build 312 a task with no time has that button only while you pick on **Today** and in **Plan**; everywhere else use the menu, as follows. Or right-click the task (press and hold on the iPhone) and
  choose **Start the clock**, the first line of the menu.
- A block in **Plan** has **Start the clock** on its right-click menu too. If exactly one open task has the same name as the block, the clock also belongs to that task, so you can tick it off when you stop. See **A clock on a block** below.
- On **Today**, the line that starts with **Now** has a small copper brown clock button (before build 365, orange). It starts the focus timer on the plan block you are in.
- Since build 316, on the iPhone and the iPad: swipe a task from the right and press **Start the clock**, beside **Tomorrow**. On the Mac: move the pointer over a task's row and press the small timer button at the right end of the row. The menu still has **Start the clock** as its first line.
- Since build 317 you can also say "Start focus in PARAGON" to Siri, or use the action **Start Focus** in the **Shortcuts** app. With no task named, it starts on what is next today. See **Siri and Shortcuts**.
- **Start the clock** is not offered inside **Close the day**, nor in the
  Mac's separate **Plan** window (⇧⌘P), because the bar cannot be seen there. Nor is it
  offered on a task in a work note.
- Only one clock runs at a time. Starting a new one stops the one running and writes its time
  down first, as not done. A clock that had run for more than 12 hours is stopped without
  writing anything: it was almost certainly left running.

### While it runs

A bar shows the task and the time: "23:14 of 45 min" when the task has a time, or just "23:14".
It is dark on a light screen and light in dark mode, with the timer's mark in copper brown (before build 365, orange; faded while
the clock is paused; before build 352, a small orange dot). On the iPhone it sits above the tabs on every screen, and steps aside while
the keyboard is up. Starting a clock puts the keyboard away, so the bar shows at once. On the
Mac it sits at the foot of the window. It has two round buttons:

- The **pause** button (two bars) stops the clock; it then shows a triangle, which goes on.
  Paused time is not counted. Since build 334 it is full plan colour (orange until build 364, copper brown since build 365; the mark on it is white by day and dark at night), like on the Lock
  Screen. Before, it was a pale grey circle (28 points, 18 % see-through). The size is the same, 28 points.
- The **stop** button (a square) ends it and asks one question.
- The clock keeps going when PARAGON is closed or the device sleeps. It works from the time it
  was started, not by counting, so it is right when you open the app again. Each device has its
  own clock: one started on the iPhone does not show on the Mac.

### When the planned time is up

When the task has a time, such as **45 min**, or the clock runs on a block from **Plan**, one notification comes when that much work time has passed. It comes even when PARAGON
is closed, with the ordinary notification sound, once. When **Use task times** is off in
Settings, no task has a time, so no notification comes for a task.

- Paused time does not count: a pause moves the notification later. Going on after the time is
  up brings no second notification.
- The clock does not stop by itself. Press the stop button when you are done.
- **Start of the app (since build 322).** The notice of the focus timer and the morning and evening reminders are set up in the background, so the window shows at once. Before, on a fresh iPhone with iOS 27, PARAGON waited for the notification service at start and stayed a white screen.
- It is the same permission as the morning and evening reminders. If you have already answered
  that question, nothing is asked. If PARAGON has never asked, it asks the first time a clock with a
  planned time starts.
- If notifications for PARAGON are turned off, or set to **None** (**System Settings ›
  Notifications** on the Mac, **Settings › Notifications** on the iPhone), none appears. PARAGON
  then says so at the foot of the screen, once each time you open PARAGON.
- When you press stop, or start a clock on another task, a notification still shown in
  Notification Center is taken away.

### In the Mac menu bar

While a clock runs, the Mac's menu bar shows it on the right, among the small icons there: a
the timer's mark in copper brown (before build 365, orange) and the time, for example "23:14" (before build 352, a small orange dot). While the clock is paused, a pause sign
(two small bars) takes the mark's place, in the same colour as the time. It is there whatever **Show capture panel in the menu bar** says; that setting is only about
quick capture. To put it next to the clock, hold ⌘ and drag it there. It stays there the next
time.

Click it for a short menu: the task, how long you planned (when the task has a time),
**Pause** (or **Go on**), **Stop…** and **Show PARAGON**.

- **Show PARAGON** brings the PARAGON window forward, also when it is in the Dock or PARAGON is
  hidden. If you have closed the window, it opens a new one.
- **Stop…** does the same, because the question is asked in that window. After **Stop…** the
  pause sign and the time stay until you answer the question. Then they go away.
- While the question is open, **Pause**, **Go on** and **Stop…** are grey and cannot be pressed.
  If a reminder is pressed then, **Today** (in picking) or **Close the day** opens after you have
  answered the question.
- If another screen is open in PARAGON, such as **New** or **Close the day**, **Stop…**
  stops the clock but does not close that screen. The question comes when you close it.

### On the Lock Screen and in the Dynamic Island

Since build 317, on the iPhone and the iPad. Nothing changes on the Mac.

- When you start a focus timer, it also shows on the Lock Screen and in the Dynamic Island.
- On the Lock Screen you see a copper brown dot, the task's name, the running clock in large numbers, "of 45 min" when a time was planned, and a thin copper brown bar that fills up to the planned time (since build 365; before, orange). There are 2 round buttons: **Pause** (copper brown) and **Stop**.
- While it is paused, the dot is pale, the clock stands still, the words say "paused", and the button is **Go on**.
- The Dynamic Island, closed, shows the timer mark in copper brown on the left (the pause mark while paused) and the clock on the right. Held open, it shows the name, the clock, the bar, and the buttons **Pause** or **Go on**, and **Stop**. When another app shares the island, PARAGON shows a small ring that fills up to the planned time.
- **Pause** and **Go on** work without opening PARAGON.
- **Stop** stops the clock at once and opens PARAGON on the usual question (see **Stopping it**). Until you answer, the Lock Screen says "stopped" and "Open PARAGON to save the time", and shows no buttons.
- A tap on the timer, on the Lock Screen or on the island, opens PARAGON.
- When the timer is over, it leaves the Lock Screen and the island at once: after you stopped it and answered, when a new timer replaced it, or when the vault was closed.
- The timer does not end by itself at the planned time. The bar is then full, the usual notification comes, and the clock counts on.
- If you swipe it away from the Lock Screen, it comes back the next time PARAGON comes to the front while the timer runs.
- A timer started with **Start Focus** from Siri or Shortcuts shows there at once too.
- The first time, the iPhone itself asks on the Lock Screen "Allow Live Activities from PARAGON?" Press **Allow**. Later it asks 1 more time; press **Always Allow**. These are Apple's questions. "Live Activity" is Apple's name for this kind of display.
- If Live Activities are turned off for PARAGON in the iPhone's Settings, nothing shows on the Lock Screen and PARAGON asks nothing. The bar in the app is unchanged.

### Stopping it

PARAGON says how long you worked, for example "You worked 52 minutes on Write the offer for the
shed. You planned 45 min." Then:

- **Done, tick it off** ticks the task in its note. If the task can no longer be found there —
  renamed, moved or already ticked — the time is still saved and nothing else is ticked.
- **Not done yet** leaves the task open. For a block from **Plan** that belongs to no task, this answer is called **Save the time**, and there is no **Done, tick it off** (see **A clock on a block** below).
- **Don't save the time** writes nothing, for a clock that was left running by mistake.

The first two write the time into today's daily note under a heading **Worked**, one line for
each stretch between pauses:

```
## Worked
- 08:02-08:54 Write the offer for the shed
- 09:05-09:15 Call the bank
```

The heading is made the first time, above **Looking back** when that is there. PARAGON only adds
lines; a line you change or delete by hand stays as you left it. Each stretch is rounded to whole
minutes, so the lines add up to what the question said. A stretch under half a minute is no
line, so when no stretch reached half a minute nothing is written and nothing is asked. A
stretch that runs past midnight is written on both days. If the time cannot be written, the
question says why and the clock is kept, paused, so you can try again later. Opening another
vault folder, or closing the vault, writes a running clock's time first; if that cannot be done,
the vault is not changed. In **Read** mode these lines are
drawn as an ordinary list, not as plan blocks. In the evening, **Close the day** shows them
beside what you planned, under **Planned and worked**.

### A clock on a block

A clock started on a block from **Plan**, from the block's right-click menu (press and hold on the iPhone) or from the clock button on **Today**, can belong to a task too.

- It belongs to a task when exactly one open task has the same name as the block. That is usually the task the block was made from, for example by picking on **Today**.
- Then the question after stop is the same as for a task: **Done, tick it off** and **Not done yet**. **Done, tick it off** ticks that task in its note.
- Big and small letters and extra spaces do not matter, and `#next` is left out, as on the block itself. Another tag does matter: a block called "Write the offer" does not belong to the task "Write the offer #work".
- A task dated after the block's day does not count, such as the next copy of a repeating task. Neither does a task with no date in a later day's daily note, nor a task in an archived note.
- If no open task has the block's name, or two or more do, PARAGON cannot tell which one to tick. Then there is no **Done, tick it off**, and the answer that writes the time is called **Save the time**.
- While notes are still coming from iCloud, PARAGON cannot be sure no other task has the same name, so the clock belongs to the block alone, and the answer is **Save the time**.
- Either way the line under **Worked** carries the block's name, so **Planned and worked** in **Close the day** shows the block and its work on one row.

## Weekly review

The review is a walk you do once a week, in order, from the top of the screen down.

### What the top of the screen says

Today's date, written like **Thursday 2026-11-12**, then one line saying how many tasks you finished in the last seven days. Under that, one orange capsule for each thing that wants looking at: overdue tasks, projects needing attention, goals needing attention, items waiting in the Inbox, notes due for a look, projects that serve no goal. Since build 312 the capsules on the iPhone are one under the other, with words, as on the Mac, for example "1 project needs attention". Before, the iPhone showed a picture and a number only.

**When there is nothing to look at, one green capsule says so.** That matters: a row of zeroes reads as if the app had failed to count, and it is easy to miss that a week was simply a good one.

### Every part folds

Everything under the summary folds away: **Due for a look**, steps 1 to 10, and **Projects with no goal**. Press a heading to open that part, and press it again to fold it. **Since build 352 the review remembers which parts you left open**, and the next visit starts with exactly those. If you folded them all, all stay folded. **Open all** and **Close all** count as your choice too. Until you have opened or folded a part yourself, each visit starts with only the first part that has something to do open, as from build 312 to 351. When nothing is left to do and nothing is remembered, no part is open. (From build 312 to 351 the review always started that way and did not remember your parts; before build 312 it remembered them, and the first time every part was folded.) A part with nothing left in it has a hand-drawn tick after its heading. Steps 7, 8, 9 and 10 and **Projects with no goal** never get a tick and never open by themselves. For steps 3 to 6, "something to do" means the goals, projects or areas that need attention: the numbers in the orange capsules.

**A folded heading still says how much is in it.** "2. Reschedule or drop overdue tasks · 3" means three overdue tasks are waiting inside. When a part has nothing in it, the heading has no number at all, never a 0; open it and it says so in words, such as "Nothing is overdue". Steps 7 and 8 have no number: there is no list in them to work through. Step 10 shows the number of events in it.

Under the summary is one button for all of them: **Open all** while any part is folded, **Close all** when every part is open.

### Due for a look

Under the summary is **Due for a look**: everything whose review rhythm has come round. Its heading says how many notes are due.

Each level of the chain is on its own rhythm, because they do not change at the same speed:

| Level | How often | Why |
| --- | --- | --- |
| Aspiration | every 6 months | What you are becoming changes slowly. More often makes it feel like a task. |
| Goal with a date | every 3 months | Is it still what you want, and is anything delivering it? |
| Project | every week | Live work, looked at with the rest of the weekly review. |
| Area | every month | No finish line, so the question is whether the standard is still being kept. |

All four can be changed under **Settings › Review rhythm**, where each one is a row of named lengths — every week, every month, every 6 months — rather than a count of days. The project one is the same setting the review has always had, so there is one number for it, not two.

Each row says which level the note is, when you last looked at it, and how far past the rhythm it is. A note nobody has ever looked at says **not looked at yet**, with **due now** on the right, and is always at the top — that is not the same as "looked at a very long time ago", and the app does not pretend it is.

Press a row to open the note with the review still beside it. **Right-click a row** (long-press on the phone) for **I looked at it today**, which writes `reviewed:` with today's date into the note and starts that note's rhythm again; the row then leaves the list. The line under the heading says so, so the menu is not something you have to know about. Because it is written into the note, both devices agree and it is in your backups. The same button is at the top of an aspiration, a goal or an area; see **When you last looked at it**.

Work that is over is never asked about: a project you dropped, a goal you missed, anything archived. A review is a question about work you are still doing.

### The steps

Every step's heading is always on screen, even when the step is empty. Open a step you have finished and it says "Inbox is empty" or "Nothing is overdue" rather than disappearing. A step that vanished was impossible to tell from one the app had decided not to show you.

1. **Empty the inbox.** How many loose items are waiting. Press it to go to the Inbox and file them.
2. **Reschedule or drop overdue tasks.** Every task whose date or deadline has passed (deadline since build 325), with the note it lives in. Tick it, move it, or drop it, straight from the row.
3. **Thin out the loose tasks** (since build 330). Loose tasks are the open tasks that nothing else in the week looks at: no date, no deadline, not a waiting-for line, not put aside for someday, not a subtask, not the next action of their project, not in the Inbox, and not in a note that is archived, ended or on hold. The heading counts all of them. The step shows 10 at a time (`Someday.shownAtOnce`), from the notes you left alone longest, by the day the note's file was last changed. Under each task are three answers: **Today** gives it today's date, **Someday** puts it aside (see the task menu), **Drop** crosses it out; the line stays in the note. The tick box works as everywhere. The line under the list says: Tasks with no date that nothing else looks at, from the notes you left alone longest. 10 of N are shown. A few each week is enough. With 10 or fewer it ends: Give each a day, put it aside for someday, or drop it. With none, the step says **No loose tasks**. It never opens by itself and never counts as something still to do. Why it is there: about 360 tasks were open and nothing ever brought the undated ones back.
4. **Read the aspirations again.** One row per aspiration — what you are becoming, with no date. Is each one still true?
5. **Check the goals with a date are on course.** One row per goal with a date: how far the work under it has come, how many projects and areas serve it, and its flags.
6. **Give every project a next action.** One row per active project, with its flags, the open and overdue counts, and when you last looked at it. **I looked at all of them** in the heading stamps today's date on every one. It is there while the step is open.
7. **Look over the areas.** The same row for each area, with two differences. The row has no open count, because an area's work is in its projects. And an area is flagged **No next action** only when nothing is left to do in it, in its projects or in its sub-areas (see **The flags**). Under its name is the area's Standard: "Standard:" and the first sentence of what you wrote. When none is written, a dashed grey **No standard written yet** says so. Write or change it on the area's page. The point of the line is to check the area against it.
8. **Look back at last week.** A whole week, from your own notes, and a box where you can write one line about it. The heading names the week the step shows: **last week** on Monday and Tuesday, **this week** from Wednesday, and the week's number, such as **week 41**, when you press **‹** further back. See below.
9. **Write the goal for the week.** One line for the week you are about to work in: on Monday and Tuesday the week you are in, from Wednesday next week. The heading says which. It is the same box as at the top of **Calendar › Week**: press it, write the line, press Return or **Done**. It is shown on **Today** during that week. Pressing **‹** in step 8 does not move it.

10. **Events ahead** (since build 368). Before, the review ended with step 9. Now it ends with the events of Finance Steward that are coming up. It lists every event that is running now or starts in the next 8 weeks and is not finished. Each row says the event's name and days, "Planned 9 800 kr · spent 6 400 kr", the name of its project when it has one (press it and the project opens), and **Open in Steward**. Under the list: "As Steward knew it on 2026-11-24." (the day Steward last wrote its list on this device). With no event: "No events in the next 8 weeks." When PARAGON has never seen Steward's list on this device: "Open Finance Steward once on this device, then its events show here." It needs Finance Steward 0.16 or newer on the same device. The step folds like the others and never gets a tick.

**Review done** (since build 315). Under the last step (step 10 since build 368, step 9 before), is one button, **Review done**, filled in the review's colour. Press it when you have walked through the review. PARAGON writes today's date into this week's note, as `review-done: 2026-11-13` in its settings block, so the iPhone and the Mac both know. The line beside the button says **Last done Thursday 2026-11-05**, or **No review recorded yet**. After a press the button is gone until tomorrow: a tick and **Review done today** stand there, in the review's colour, and under them the line That is enough for this week. If this week has no weekly note yet, the press makes it. When the last **Review done** is more than 7 days old, **Today** says so in one line under the date (see **Today**).

**Headings and room on the Mac (since build 333).** Before, in the Weekly review on the Mac, the heading of the part you were in stayed stuck at the top of the list while you scrolled, and the next heading slid under it, so for a moment one heading lay over the top half of the next. With the review folded, as it starts, every heading is followed by another, so it showed at almost every scroll. Now the headings scroll with the list like every other row; none sticks to the top and none lies over another. The price: inside a long open step, the step's heading no longer stays in view while you scroll through its rows. Also, scrolled to its end, **Review done** sat 16 points above the window's lower edge; now there are 42 points of room under it, so it ends 56 points above the edge. This is the Mac only; the iPhone and the iPad are unchanged (their headings never stuck).

**A reminder for the review** (since build 315). **Settings › Weekly review reminder** has the switch **Remind me to do the weekly review**. Turned on, it shows **On** (the day, Monday to Sunday) and **At** (the time). It starts as Sunday at 17:00, and it is off until you turn it on. It is one notification a week; press it and the **Weekly review** opens. **Try it now** sends one in 10 seconds. The reminder is set on each device by itself, like the morning and the evening one.

Aspirations and goals with a date (steps 4 and 5) are two steps, not one. They are different questions asked at different speeds — the review rhythm says so, a goal every three months against an aspiration every six.

Under the steps, when there are any, comes **Projects with no goal** — a loose end to tidy when you have time rather than a step in the walk, so it has no step number.

### Step 8: looking back at a week

Steps 1 to 7 look forward. Step 8 looks back, at a whole week, and step 9 looks forward again, at the coming week. Everything in step 8 comes from your own notes:

- **The week's goal**, the one you wrote in **Calendar › Week** or in step 9 of an earlier review. When none was written, a grey dashed box says so.
- **Seven days, Monday to Sunday.** A green bar for the tasks you finished each day, with the number above it. A day with none shows a dash, never a zero. A day still to come shows nothing. A day whose note has not reached this device from iCloud yet shows a small cloud.
- **How many tasks you finished** in the week.
- **Your evening lines.** What you wrote under **How was today?** in **Close the day**, one line per day. Press a line and that day's note opens, with the review still beside it on the Mac.
- **How was the week?** A box under the evening lines, for one line or two about the week itself. Press it, write, and press **Done**. **Cancel** throws the words away. The words go into that week's note, under a heading called **Looking back**, and nothing else in the note is changed. Empty words take the heading away again. If the week has no note yet, no note is made while the box is empty.
- **The time on the focus timer**, added up from the **Worked** lines in your daily notes.
- **Projects that ended in the week**, with how they ended: **Done**, **Missed** or **Dropped**. Press one to open it.
- **What it served**: what the week's finished tasks went towards — an aspiration, a goal, an area, or, when a task's note serves none of these, that note itself — the same way **Close the day** shows a single day. Tasks ticked in the days' own notes are one row, **Daily notes**. At most six rows, then "…and 3 more".

**Which week it shows.** On Monday and Tuesday it shows the week that has just ended, because that is when a week is looked back on. From Wednesday it shows the week you are in. The heading of the step says which, for example **8. Look back at last week**. The week's name between the arrows is written like **Week 46 · 2026-11-09 – 2026-11-15**. The arrows **‹** and **›** beside the week's name move one week at a time, and the heading changes with them. **›** stops at the week you are in.

**The box belongs to the week shown.** Press **‹** and it is that older week's note you are writing in. If that week has no note yet, one is made when you press **Done** with words in the box, and only then. While the week's note has not reached this device from iCloud, the box says so in orange and cannot be pressed. If the words cannot be written, the box stays open with them and says why.

**Two places in a weekly note look back, and PARAGON writes in one of them.** A weekly note made from the Weekly template already has a heading called **Review** with two questions, **What went well?** and **What to change next week?**. They are yours to answer by hand, and PARAGON never changes them. **How was the week?** writes under its own heading, **Looking back**, at the end of the note, below those two questions. It is the same heading **Close the day** uses for a day.

A task counts on the day of its `@done(…)` stamp — the day you ticked it. A task ticked without a stamp has no day and is not counted. While notes are still coming from iCloud, an orange line says so, because the numbers may still grow. When the week's own note has not arrived yet, the goal box says so in orange rather than "No goal was written".

The count at the top of the review, "tasks finished in the last 7 days", is today and the six days before it. Step 8 counts Monday to Sunday, so the two numbers are the same only on a Sunday when step 8 shows the week you are in.

### What you can do to a row

Right-click any goal, project or area row (long-press on the phone):

- **I looked at it today** — writes `reviewed:` with today's date into the note, and starts that note's rhythm again. It is grey when the note already says today. A goal that has ended does not have it.
- **Put on hold** / **Set active** — a project or goal you are deliberately not working on now. On hold is never counted as needing attention.
- **Mark done**, **Mark missed**, **Mark dropped** — the three ways a thing can be over. Done means you delivered it; missed means the date passed without it; dropped means you decided not to. Only *done* counts towards a goal's per cent.
- **Archive** — moves the note to the Archive folder and stops syncing its tasks.

### The flags

A project is flagged when it has no next action, has overdue tasks (date or deadline passed), is past its due date, is due after the goal it serves, is **Stalled** (since build 424: no task finished for the number of days set in Settings, 14 unless you change it; the flag says "Stalled 16 days"), is **Due for a look** (not looked at within its rhythm), or is on hold. Before build 424 the flag was **No changes recently** and looked at when the file was last changed; an area still has that flag.

An area gets the same flags, but **No next action** is judged in another way. The work of an area normally lives in its projects, so the area's own text is not the only place that counts. An area is flagged **No next action** only when nothing is left to do anywhere in it: not in its own text, not in a project in it that is running or on hold, and not in a sub-area (its text or its projects). A project that is done, missed, dropped or archived does not count. So an area whose projects have something to do is not flagged. It does not matter that the area's own text has no task. A line you are waiting on somebody else for counts as something to do here: a project of nothing but waiting lines is not flagged **No next action** in step 6, and an area whose only work is such a project is not flagged in step 7.

**Due for a look** follows each kind's own rhythm: a project is due after a week and an area after a month, unless you change them in **Settings › Review rhythm**.

Two of those deserve a word.

**"Due after its goal"** means the project's own deadline falls later than the target date of the goal it serves. That cannot be true and the goal still be reached, so either the project has to come forward or the goal has to move. Set a project's deadline from the **Due** button at the top of the project note. Write the date in the field as 2031-12-01, or pick it in the calendar below; press the button again to change or clear it. A goal can be years away, so typing is usually quicker than clicking.

**"Projects with no goal"** is its own short list at the foot of the review: the projects with no `goal:` line at all. Work with nothing above it is not an error — plenty of good work is simply something you want to do — so these are never counted as needing attention and never coloured as a problem. The review asks once. To answer, open the project and press **Serves…** at the top of the note; the same choice is on the right-click menu in the project list.

A goal is flagged when nothing serves it, when its target date has passed, when nothing has moved for 30 days, or when the only thing serving it is an area. A goal whose projects are all finished counts as served, not as neglected. That last one, **"No project yet"**, is the difference between a dated goal and a wish: an area is a standard you keep up, not a path to an outcome on a date. It applies to dated goals only. A goal reached through dated sub-goals is fine — those carry the projects — and so is an aspiration held by an area, which is exactly where an aspiration belongs.

**The step strip (since build 393).** At the top: "Step N of 10" and ten small numbered chips, 1 to 10, rounded squares, on one line (it scrolls sideways on the iPhone). A press on a chip opens that step and scrolls to it. A chip filled in the review colour with a white figure means that step has nothing left to do; steps 3, 8, 9 and 10 never fill. The step you are at has a bold figure. Not seen yet on a real iPhone.

## PARAGON and Finance Steward

Since build 368. A project here can be linked to an event in **Finance Steward** (a race or a trip). It needs Finance Steward 0.16 or newer on the same device.

**Before:** the two apps knew nothing about each other. **Now:** you link a project to an event, and each app can open the other.

- **Open in Steward / Make a Steward event.** The project's menu (on its page and on its row) says **Open in Steward** when the project is linked, and **Make a Steward event** when it is not. The second opens Steward on a new event, filled in with the project's name and its deadline as the first day. A linked project's page also shows the small fact **Steward event**; press it to open the event. It is a fact in words, not a mark.
- **Projects that Steward makes or links.** An event made in Steward can make a project here (the switch **Also make a project in PARAGON**, on at the start). Its deadline is the event's first day. An event can also be linked to a project you already have. A project belongs to one event: linking an event to a project takes it off any other project first. Taking the link off, or removing the event, keeps the project.
- **Days in step.** When you change the deadline of a linked project, PARAGON asks "Move the event in Steward to start on <day> too?": **Move the event** (the event keeps its length) or **Only here**. When you move the event in Steward and say yes there, the project's deadline moves here.
- **Done in step.** When the event is finished in Steward and the project is still running, PARAGON asks once: "<event name> is finished in Steward. Mark the project done?": **Mark done** or **Not now**. After **Not now** it never asks again, on any device.
- **Wishes from Thinking about it** (since build 407). In Finance Steward 1.9.1 or newer, a wish in **Thinking about it** can be linked to a project here. The project's page then shows one small fact per wish: **Thinking about it in Steward · New tent · 4 500 kr** (whole kronor; no amount when the wish has none). A planned wish says **Planned in Steward · <name> · <amount>** instead. A name longer than 28 letters is cut with "…". The wish follows the project when you rename it, archive it or put it back. Press it and Steward opens at that wish; when Steward is not on the device PARAGON says "Finance Steward is not on this device." The project's menu also has **Open the wish in Steward** (with two or more wishes: **Open the wish in Steward: <name>**). With an older Steward nothing changes.
- **Talk about it.** In Steward, flagging a purchase of a linked event puts a task in the project: "Talk about it: <shop>, <day>". No amount. Taking the flag off leaves the task. A purchase flagged before the event was linked makes no task later.
- **Events ahead.** Step 10 of the **Weekly review** (see there).
- **What is not there.** No money on the project page or in the Projects list; over-plan is not a "needs a look"; Anna does not see it. A message waits until the other app is opened on the same device. The money in **Events ahead** is as fresh as Steward's last opening on that device.

## Map

The Map draws what serves what: goals at the top, then areas and projects, then open tasks and resources. Notes without a goal and archived notes sit in dashed boxes. Click a box to highlight its connections and open the note.

On the Mac the Map opens in its own window. Choose **Map** in the sidebar, or **Go › Map** (⇧⌘M), and one big Map window opens; there is only ever one, so choosing it again brings it to the front. The main window stays where it was, with your note in it. Clicking a box lights up its links and opens that note in the main window, behind the Map, so the Map stays in front. On the iPhone and iPad the Map is a screen in the app, as before, and a tap on a box opens the note. Since build 324, on the iPhone the Map opens showing the whole map: it picks the largest zoom step at which everything fits the width, once per visit (before, it opened at 100 % and a box at the right edge was cut off). The steps are 30, 40, 50, 60 to 150 %; the zoom buttons work as before. The Mac and the iPad are unchanged.

A project sits under the area its `area:` line names — the line **In area…** writes. A project that only links to an area in its text, like `[[Health]]`, does not sit under that area.

The Map and the Goals screen answer the same question — what serves what — and they are built from the same reading of your notes, so they can never tell you different things. The difference is the shape. The Map is the picture: it shows the whole vault at once, including the parts that hang from nothing. The **Aspirations** screen is the list: one aspiration at a time, with dates, per cents and next actions a drawing has no room for, and **Goals** is every goal with a date in one list.

### What each box says

Every box carries the same icon the rest of the app uses for that kind of note (an icon you chose yourself is not drawn on the Map, so the map reads the same for every goal):

- **A star** is an **aspiration** — a goal with no date, which says what you are becoming. It is the north star: what you steer by and never tick off.
- **Two circles, a target**, is a **goal with a date** — what you will have done, by a day.

**The difference is the date.** An aspiration has no target date; a goal has one. That one rule is the whole distinction, and everywhere the two sit side by side the app says it in a line under the heading.
- **A flag** is a **project**, **four squares** an **area**, **books** a **resource**, and a **ring** is one open task.

The colour is the note's kind: goals gold, areas pink, projects green, resources blue, the archive grey. An **aspiration** is a deeper gold than a **goal with a date**, so on the Map the colour and the icon say the same thing. The legend along the bottom names every one of them, with the same icon and colour the box itself carries.

Under the name, the second line begins with **what the note is** — Aspiration, Goal, Project, Area, Resource — and then how it stands.

For a goal that word is **Aspiration** or **Goal**. Then, if the note has been marked, its state — **Done**, **Missed**, **Dropped**, **On hold** or **Archived**, in the same words the rest of the app uses. Then the open task count for a project or an area, a deadline (`due`) and a target date (`by`).

### The lines between the boxes

- A **solid line** means *sits under*: this box's only home is the one above it.
- A **dashed line** means *also serves*: a second link the tree cannot draw as a parent. A project that belongs to an area and also delivers a goal sits under the area and has a dashed line to the goal. An archived note keeps dashed lines to the goal and area it still names.

Click any box and the footer says, in words, what it **serves** (everything above it, in order) and what is **served by** it.

### Wiring it up by dragging

The Map is not only something to look at. Drag one box onto another and the link is written into the notes:

- A **project onto an area** — the project now belongs to that area.
- A **project or area onto a goal** — it now serves that goal.
- An **area onto another area** — it becomes a sub-area of it.
- A **goal onto a goal** — the first becomes a subgoal of the second.
- A **task chip onto a project or area** — the task moves into that note, subtasks and all.

The box you are over is outlined in its own colour while it would accept the drop (since build 352; before, in your Mac's accent colour); anything that does not go together is refused and the drag springs back. The map redraws itself afterwards, so the new arrangement is on screen at once.

The boxes themselves are placed by the app, worked out from your links — there is no way to drag a box to a position of its own, because the next change would move it again.

### Arranging it by hand

The boxes are placed by the app, worked out from your links. If you would rather put some of them where you want them, press **Arrange** — the hand button in the Map's toolbar, to the right of the zoom buttons. While it is on, a tinted strip across the top of the map says so, says what a drag will do, and has **Done** to leave the mode (Esc also works).

**While Arrange is on**, dragging a box moves it. Let go and it stays there. Dragging no longer links things — that is the whole point of the switch, so one drag never means two things.

**Moving several at once.** There are two ways to mark boxes, and they work together:

- **Tap a box** to mark it, tap it again to unmark it.
- **On the Mac, drag a rectangle across the empty background** and everything it touches is marked as well. The rectangle is the Map's gold (since build 352; before, your Mac's accent colour). It adds to whatever you had already tapped rather than replacing it. (On the phone a drag across the background scrolls the map, so there is no rectangle there — tapping does the job.)

The toolbar counts what is marked. Then drag any marked box and the whole set moves together, keeping its shape. Dragging a box that is *not* marked moves only that box and leaves your marks alone. Tap the empty background to clear the marks, and turning Arrange off clears them too.

**While Arrange is off** (the normal state), dragging links things as described above and nothing moves.

#### Where the position is kept

In the note itself, as one line in its frontmatter:

```
---
title: Mobility
type: area
map: 320,180
---
```

Two numbers: how far from the left and how far from the top, in points, measured at normal zoom. That has some useful consequences:

- **It travels with the note.** Rename the note, move it between folders, open the vault on the iPhone — the box stays where you put it, because the position is part of the file.
- **Both devices agree**, through iCloud, like everything else in the vault.
- **It is in your backups**, and in any other editor you open the file in.
- **Zoom does not disturb it.** The numbers are stored as if the map were at normal zoom, so zooming in and out moves the box on screen without changing what is written down.
- **If it is ever wrong**, the worst that happens is a box in an odd place. Delete the `map:` line in any editor and the app places it again.

#### Placed and unplaced boxes together

A note with no `map:` line is placed by the app as before. So the two live side by side: the boxes you have parked stay put, everything else is arranged around them by the layout.

That means a **new note appears wherever the layout puts it**, which can be on top of a box you placed. Move either one and they sort themselves out. Task chips and the dashed group boxes are never parked — only proper notes are.

#### Putting a box back

- **Right-click a box while arranging › Place this one automatically** takes its `map:` line out. If the box is one of several marked, it offers to place all of them.
- **Reset all** in the toolbar (also only while arranging) does the same for every note at once, after asking.

Nothing else in the note changes either way.

### Exporting the map

The **Export** button in the Map's toolbar offers:

- **PDF** — vector, so it stays sharp however far you zoom or print it. The one to send to someone.
- **PNG** — a picture, for pasting into a mail or a document.
- **Copy image** — the same picture, straight to the clipboard.
- **Copy as outline** — the same tree as an indented list of text, which is often easier to read than a diagram and can be pasted anywhere.

On the Mac a save dialog asks where to put the file. On the iPhone the share sheet opens, so it can go to Files, Mail, Messages or anywhere else.

**Show on the Map (since build 393).** See **Notes**. The Map scrolls the chosen box to the middle and lights it with a soft fill for about 2 seconds. Since build 394 it opens at full size at least, so the box is big enough to see on the iPhone, and the box stays chosen after a zoom or a scroll. **Back** and **Forward** also count a change of screen, see **Finding things again**.

## Linking notes with [[ ]]

Type two square brackets in any note and a list of your notes appears under the cursor. Keep typing to narrow it down, use the arrow keys to move, and press Return — or click one — to put it in. What lands in the text is `[[The note's title]]`.

**Opening one.** Hold ⌘ and click the link on the Mac. On the iPhone, switch to **Read** with the button below the note and tap the link there. A plain click on the Mac still just puts the cursor where you clicked, so a link never gets in the way of writing. The pointer turns into a hand when it is over one.

**Links to the web and to other apps (since build 339).** An ordinary link, written `[words](address)`, also opens while you write. On the Mac, hold ⌘ and click anywhere on it: a web page opens in the browser, a mail address in Mail, a link to another app in that app. The pointer turns into a hand over the words, and the words take the note's colour, like a `[[link]]`. On the iPhone and iPad, one tap on the words of a link that opens another app opens it, for example the line "Open the board in Seedboard" that AMS Seedboard writes into a note it made from a board. A tap on the words of a link to the web still puts the cursor there, as before; to follow a web link on the iPhone or iPad, switch to **Read**. A link to a file on the device never opens from a note, and a picture opens as a picture, as before.

**Coming back.** Following a link takes you to the other note; **Back** brings you here again. On the Mac it is the ‹ button at the top left of the window, or ⌃⌘←, with ⌃⌘→ to go forward again — the same as a web browser, and it remembers the whole trail, not just the last step. On the iPhone the ordinary back arrow does it.

**Press the name to open it.** **Linked notes** and **Tasks** are both boxes that fold. Press anywhere on the heading — the arrow at the left turns to show whether the box is open.

**Both directions.** A note's **Linked notes** section lists **Links to** — the notes this one points at — and **Linked from** — the notes that point at it. You never have to remember who mentioned what: point from wherever you happen to be writing, and the other end knows.

**Linking to a note you have not written yet.** Write the link anyway. It appears under **Not made yet** in the Linked notes section, and clicking it — or ⌘-clicking the link in the text — offers to make that note there and then, with the link's own words as its title. Choose whether it should be a goal, project, area or resource and it is created, opened, and the link is a real link from that moment.

**What counts as a link.** Both `[[double brackets]]` in the text and the `goal:`, `area:`, `parent:` and `related:` lines at the top of a note. All of them show under **Linked notes**. But which area a project is in is decided only by its `area:` line, the one **In area…** writes: a `[[Health]]` in the text links the two notes and does not put the project in Health.

**Renaming.** If you rename a note, every `[[link]]` to it is rewritten. Links are for connections that cut across the structure — a resource three projects use, a person who turns up in two areas — while Goals, Areas and Projects are the structure itself.

## Finding things again

- **On the iPhone (since build 312)** the first thing on **Browse** is a search field with the words **Search notes**. Tap it and the **Search** screen opens with the keyboard up. That is 2 taps; before it was 3 taps and a scroll (**Browse**, scroll down, **Search**, the field). The **Search** row lower down is gone. The **Search notes** field that showed when you pulled a list down is gone from all note lists on the iPhone too (**Projects**, **Archive**, **Areas**, **Resources**, **Inbox**, **Actions**, **Done**, **Deleted** and the others); to search only in the **Archive**, tick **Archive** in **Search**. **Search the daily notes** in the **Calendar** and **Find a tag** in **Tags** are unchanged. Since build 314 the Mac works the same way: its lists have no **Search notes** field either; the one search field in the toolbar does it (see the next point). Only the iPad keeps the field in its lists. **Since build 324 the iPhone has a search field inside 12 lists opened from Browse:** pull the list down and it says **Search in Projects**, **Search in Areas** and so on. The lists are **Projects**, **Areas**, **Resources**, **Archive**, **Goals**, **Aspirations**, **Actions**, **Done**, **Recent**, **Deleted**, **Tags** and **Work**. It finds by title (in the task lists by the task's words, in **Tags** by the tag's name), ignores capitals and accents, and says **Nothing found** when empty. There is none in **Inbox**, **Today**, **Calendar**, **Review**, **Map**, **Plan**, **Templates** and **Snippets**.
- **On the iPhone (since build 312)** under that field is one line with up to 5 small capsules: the notes you opened last, newest first. The line slides sideways. Each capsule has the icon and the colour of its part and the note's name; a daily note shows its date. Tap one to open the note: 2 taps, before 3 (**Browse**, **Recent**, the note). With nothing opened yet, the line is not shown. Since build 352, under that line, a row **All recent notes**, with the number at the right, opens the whole list (up to 40, newest first). **Clear** at the top right empties it. Before build 352 the full list and its **Clear** were on the Mac only.
- **On the Mac (since build 314)** there is one search field, in the toolbar, on every screen. Type in it and the **Search** screen opens with your words. **⇧⌘F** still jumps to it. The **Search** row in the sidebar is gone, and so is the small **Search notes** field at the top of each list. The iPad keeps its **Search** row.
- **Recent** in the Mac's sidebar (under **Look back**) lists what you opened last (up to 40 notes), newest first, whatever kind it was. It is remembered between launches; **Clear** empties it.
- **Calendar › Notes** lists every daily and weekly note you have written, newest first, with the first line of each and its own search field. Day, Week and Month are for finding a date; Notes is for finding what you wrote.
- **Search Everywhere** (⇧⌘F) looks inside every note and task; see below.
- **Outside PARAGON (since build 317)**: your notes are also in the search of the iPhone, the iPad and the Mac. The switch is in **Settings › System search**. See **System search**.

### Search Everywhere

**The field is for words. Everything else is a tick box.**

Write a word in the field at the top. Under it are rows of boxes, and ticking them is the
search — one look at the boxes tells you what you are asking for. Since build 302 the boxes are the same small, rounded chips as on Actions, on the Mac, the iPad and the iPhone: a chip that is off has a soft grey fill, and a chip that is ticked is filled in its group's own colour, with white words and a small tick. The group names are small grey capitals instead of big coloured headings, and the space between chips is 5 points. Before build 302 the Mac showed Apple's own tick boxes here. The rows of boxes end above the results. On the iPhone each group is one row: the group's name at the left (**Tasks**, **Kind of note**, **How the note stands**, **Tags**) and its boxes beside it, in a row that slides sideways. All four groups fit in the pane, so none is hidden. Before, the chips wrapped onto many lines and the last groups were out of sight.

- **Tasks**: Not done, Done, Overdue, Today, This week, This month, No date. **Tick any one of
  these and the results are tasks rather than notes.**
- **Kind of note**: Goals, Projects, Areas, Resources, Archive, Calendar, Inbox.
- **How the note stands**: Active, On hold, Done, Archived.
- **Tags**: every tag in the vault.

Two boxes in the **same row** mean either of them — tick **Not done** and **Done** and you get
both. Boxes in **different rows** are added together: Projects *and* overdue.

A result that is a task shows the task's words only, without the marker that stands before them
in the file.

The word and the boxes are two different questions, and this is the one that used to catch
people out. Writing **done** looks for the letters d-o-n-e in your notes. Ticking the **Done**
box asks for tasks you have finished. Neither is wrong; the boxes just make it plain which one
you asked.

The field holds **your words only**. Ticking a box never puts anything in it. If you prefer to
type the syntax by hand, write it in the field anyway — `type:project` ticks the **Projects**
box, and the words move out of the field when you leave it.

The button beside the field folds the boxes away. On the iPhone they start folded, so the
results have the screen; on the Mac they start open. While they are folded, a line says what
the search is in words.

**Words inside pictures.** Search also finds the words written inside the pictures a note shows (a photographed receipt, a screenshot, a whiteboard), on the iPhone, iPad and Mac. PARAGON reads them with Apple's text recognition on the device itself; nothing leaves it. It reads in the background, a few pictures at a time, and remembers what it has read (in the app's own storage, not in your notes folder), reading a picture again only when its file changes. A note whose pictures hold all your search words is found, and its result shows a line "In a picture: ..." with the words around the match. When the words come from a sketch, the line says "In a sketch: ...". Handwriting in sketches is read the same way; after you draw on a sketch again, its new words are read straight away. A picture still on its way from iCloud is read once it has arrived.

**When a search with boxes ticked finds nothing.** The hint "The words are in N notes..." tells you your words do exist, only not together with the boxes you ticked. Since build 295 N counts every note that holds the words, in its text or inside one of its pictures. Before, only the text was counted, so the hint could stay silent when the words were only in a picture.

**On the iPhone**, three things put the keyboard away so the results have room: **Search** on
the keyboard, a swipe down over the result list, and the **Done** button above the keys. The
keyboard does not open by itself when you arrive with a search already in the field — after
tapping a tag, for example.

Every box also has a word you can type instead, if you prefer typing:

- `type:project`, `type:area`, `type:goal`
- `status:active`, `status:done`, `status:missed`, `status:dropped`, `status:on-hold`
- `tag:web` or `#web`
- `area:Health`
- `in:Projects` to limit to a folder
- `due:overdue`, `due:today`, `due:week`, `due:month`, `due:none`, `due:any`
- `is:open`, `is:done`, `is:task`
- quotes for an exact phrase: `"race day"`

The help list in **Search** has a part called **Examples** (since build 309; before, "The same thing, typed"). Each example starts with plain words, for example **Everything overdue**, with the typed form under it, small and grey: `due:overdue is:open`. Press an example and it is filled into the field.

### Saved searches

A search you run often can be kept.

**Saving one.** Set up the search — the word, the boxes, or both — and press the **bookmark**
button beside the field. A name is offered already, the same plain words the line under the tick
boxes uses; change it if you like and press **Save**. The button only appears when there is
something to save.

**Running one.** Saved searches appear as chips under the field, above a line that keeps them apart from the tick boxes below, on the Mac and the phone.
Press one and it runs. The one you are looking at right now is filled in and has a solid
border; the others have a thin solid grey line — the same two states every other button in the
app uses. Press the heading **Saved searches** to fold them away.

**Changing one.** Right-click a chip (long-press on the phone) for **Rename…** and **Delete**.
Saving again under a name you already used changes that one rather than making a second with
the same name. A name another saved search already has is refused.

**What is actually saved is the search, not the results.** It is the same text the field and the
boxes make between them, so running a saved search is exactly like typing it again: it answers
for your vault as it is today, not as it was when you saved it. And because it is only text, you
can still change any box after running one.

They are kept in `.ams-para/searches.json` inside the vault, so they travel between your Mac and
your iPhone through iCloud like everything else, and they are in your backups. They are not
notes, so they never appear in Today, the Map, the review or Apple Reminders.

### Navigation and clarity (build 393)

**Jump field (Mac and iPad).** Menu **Go › Jump to…**, or **⌘J** (since build 394; before, ⌘K; also in the **All keys** window, card **Find**, which also lists ⌘K for **All keys**). It also finds parts of Settings: up to 3 rows with the grey word "Setting" (typing "sync" gives **Reminders sync**); choosing one opens Settings with that name in its search field, so only that part shows. A small panel over the window with a field, **Jump to a screen or a note**. Each row has the part's mark in its colour, the name and a small grey kind word ("Project", "Area", "Goal", "Aspiration", "Screen"). At most 8 rows. The last row is always `Search all notes for "<typed>"` (with an empty field: "Search all notes"); it puts the words into **Search** and opens it. Up and Down move, Return goes, the **Cancel** button or Escape closes. An empty field lists the 5 notes opened last. Screens are every sidebar screen plus **Settings**. Matching: every typed word must be in the name, capitals and accents ignored; names where a word begins with what you typed come first; screens before notes on a tie.

**Round search button and Jump on the iPhone.** The bar has four tabs — Today, Plan, Actions, Inbox — and Apple's round search button beside them, on every tab (before build 393: five tabs, the fifth **Browse** with a folder). The round button is **Browse**: it opens the Browse screen, whose title is still **Browse**; VoiceOver reads the button as Browse. The field at the top of Browse reads **Search or jump to…** (before build 393: **Search notes**, which opened **Search** directly). It opens the jump field as a full page with the title **Jump**, the cursor in the field, cleared each time. Since build 394 the field is a filled grey rounded box (like a search field) and one line under it says what to type: "Type a name: a screen (Today), a note, or a part of Settings (sync). Or tap a row below." Choosing a row closes the jump page first, so Back from the note or screen lands on **Browse**. The last row, **Search all notes**, puts the words into **Search** and opens it. There is no pull-down on the iPhone. **Never a sixth place in the bar:** the iPhone's bar holds five places and the search button counts as one; with Browse as a fifth tab AND a search button, iOS folded **Browse** and **Search** into a "More" tab (seen on iOS 26.5 and 27). His choice on 8 December 2026: Browse becomes the round button.

**Back and Forward through screens (Mac and iPad).** ⌃⌘Left Arrow, ⌃⌘Right Arrow and the two arrow buttons. A change of sidebar screen (Today, Map, Search, Weekly review and so on) counts as a step. Before, only notes did. Since build 394 this also works while a note is open beside the list (before, a screen change only counted with no note open, and on the Mac a note usually stays open, so Back did nothing). A place is now the screen plus the note open on it. The Work screen is never a step.

**Where did it go?** Sidebar group **Look back**; on the iPhone **Browse › Look back**. It lists the last 20 things put away on this device since build 393, newest first: a task ticked done, put aside for Someday or dropped; a note archived or deleted. Each row has the part's mark, the title, a grey line ("Done · today 14:20 · in Car", "Someday · yesterday · in Car", "Archived · Monday", "Deleted · Saturday · kept 30 days") and a button **Put back**. **Put back** unticks the task, takes it out of Someday, reopens it, takes a note out of the Archive to its old place and status, or puts it back from **Deleted**. A press on the row opens where the thing is now. After **Put back** the row leaves the list. Since build 394, **Put back** on a Done, Dropped or Someday task shows a message naming the note it is open again in ("“Buy rope” is open again in “Plan the Kungsleden trip”") with a **Show** button that opens that note; the page's foot says so too. A Someday row has the pause mark. Empty: "Nothing put away on this device yet." The list lives on this device only: each device has its own, at most 50 remembered. Things ticked in a widget or on another device are not in it. New: a note can now be taken out of the Archive in one press (before there was no way back). **Put back** is offered only when it is certain which line is meant: exactly one line in the note fits; two lines with the same words, or a repeating task that has already made its next line, show no **Put back**. A note archived before build 393, or on another device, has no row here and stays in the Archive as before. If a note cannot be moved back (it changed on another device), a message says so and the row stays. Nothing from a Work note is listed. A note that had `sync: false` before it was archived keeps it.

**Sidebar groups (Mac and iPad).** Before: 4 groups, **Do**, **Goals and PARA**, **Look back**, **Tools**. Now 5: **Do** · **Goals and PARA** · **Find** (**Tags**, **Map**, **Recent**; a **Search** row on the iPad) · **Look back** (**Calendar**, **Weekly review**, **Voice notes**, **Done**, **Where did it go?**, **Deleted**) · **Tools** (**Templates**, **Snippets**). **Tags**, **Map** and **Recent** moved to **Find**. **Browse** on the iPhone: **Goals and PARA**, **Find** (**Tags**, **Map**), **Look back**, **Tools**. The old **Plan** group of **Browse** is now **Look back**.

**Browse tiles (iPhone).** **Goals and PARA** shows 2 rows of 3 equal coloured tiles, each with a large white mark, the name and the count. **Find**, **Look back** and **Tools** stay rows.

**Pinned.** On the Mac and iPad a group **Pinned** above **Do**, only when a note is pinned: rows with an icon tile and the title; it folds; its heading is in the **Resources** colour. On the iPhone **Pinned** sits in **Browse** under the search field, above the recent strip. At most 5, A to Z. See **Notes** for **Pin** and **Unpin**.

**Grey keys (Mac).** ⌘1 to ⌘7 show faint grey before the count on **Inbox**, **Today**, **Plan**, **Actions**, **Aspirations**, **Projects** and **Weekly review**; white at 65 % on the chosen row; they give way when the name would be cut.

**About this screen.** Mac **Help › About This Screen**; iPad keyboard **Help › About this screen**; on the iPhone and iPad the contents list of **How it works** starts with a row **About <screen name>**. Each opens **How it works** at the part for the screen you are on: Inbox and Voice notes → 2; Today → 3; Plan → 4; Actions → 5; notes, Templates, Snippets → 6; Goals, Aspirations → 7; Weekly review → 8; Map, Search, Calendar, Done, Deleted, Recent, Tags, Where did it go? → 9; sync → 10; Settings → 11.

Not seen yet: all of this on a real iPhone.

## Tools: templates, snippets and tags

The sidebar group **Tools** holds the three things you use *on* your notes rather than notes
themselves. Press the word **Tools** to fold the group away and again to open it. Since build 314
**Tools** starts folded the first time, and every other group heading folds the same way (see
**The Mac window**).

### Tags

A tag is a single word you put on a note or on a task, so that everything about one subject
can be found together later. `#travel`, `#waiting`, `#next` are tags. A tag has no spaces in
it: write `#next-week`, not `#next week`.

#### The three ways to add one

There are three ways to put one on something, and the Tags screen can also make, rename and
delete tags on their own.

**1. The Tags… button at the top of a note.** This is the easy one. Open the note and press
the button in the top row. It says **Tags…** when the note has none and lists them once it
has. A small panel opens:

- A field at the top. What you type narrows your tags (since build 433). Is the tag not there yet?
  Press **Add** under the field. The `#` is added for you, a space becomes a hyphen, and any `#` you type yourself is taken out — so "Claude #Productivity"
  becomes the one tag `#Claude-Productivity`. For two tags, add them one at a time.
- Under it, every tag you already use anywhere. Press one to put it on this note, press it
  again to take it off. A ticked box means the note has it. The number says how often it is used.

**2. Typing the `tags:` line yourself.** Press the **pencil** so you are writing, go to the top
of the note, and edit the line between the two `---`. Both of these work:

```
tags: [travel, summer]
```

```
tags:
  - travel
  - summer
```

The button writes the first form, so a list you typed the second way is rewritten to one line
the next time the button saves. Nothing is lost — the two mean the same thing.

**3. On a task, with `#`.** Write the tag anywhere on the task's own line. Two tags is two
words:

```
- [ ] Book the ferry #travel #summer
```

A task's tag belongs to that task, not to the note it sits in. That is why the Tags screen
counts notes and tasks separately.

#### Making a tag before you use it

The **Tags** screen has a field at the top. Write a word there and press **Add**. The tag is
kept even though nothing carries it yet, so it is offered in the **Tags…** panel of every note
from then on. It is marked **not used yet** in the list until something takes it.

#### Renaming a tag, and deleting one

Right-click a tag in the **Tags** screen (long-press on the iPhone):

- **Rename…** changes it in every note and every task that carries it, in one go. Both places
  are rewritten: the `tags:` lines and the `#tag` words.
- **Delete…** takes it out of every note and every task. The notes and the tasks themselves are
  kept — only the tag is removed.

Two things are left alone on purpose. `#next`, which is how the app marks a next action, and
`#waiting`, which is how it marks a line you are waiting on somebody for, cannot be renamed or
deleted; doing so would break the **Next actions** and **Waiting for** lists. And a longer tag that starts with the same
letters is never touched: renaming `#travel` leaves `#travelling` as it is.

If a note cannot be written — it is open elsewhere, or iCloud has not finished with it — the app
says which ones still carry the old tag rather than letting it pass.

#### The Tags screen

**Tags** in the sidebar lists every tag you have used, the most used first, with how many notes
and how many tasks carry each one. Press a tag to open it: the notes that carry it, then the tasks, open
ones first. Press a note to open it, or tick a task where it stands — the list stays where it
is. The field at the top finds a tag by name. On the iPhone (since build 324) the field is the one you pull the list down to, **Search in Tags**; the separate **Find a tag** field is gone there.

Right-click a tag (long-press on the iPhone) for **Search for #tag**, which hands it to the
Search screen where you can combine it with anything else.

### New in build 350: the People page

In the **Tags** screen a switch **Tags | People** sits at the top (in the bar where you make a tag). **People** shows one folding heading per person, A to Z, with "1 open · 1 done · 1 note". Open it for the person's notes (buttons) and open tasks (ordinary task rows). Empty: "No people yet" and "Choose Person… on a task's menu or in a note's header to link it to someone in your Contacts. Everything linked to one person is then here." Reach it: Browse or the sidebar › **Tags** › **People**.

**Where Tools sit (since build 393).** **Templates** and **Snippets** are the two rows of **Tools** (before, **Tags** was a third). **Tags** moved to the group **Find**.

## Templates and snippets

Two kinds of ready-made text, both ordinary markdown files in the `Templates` folder inside your vault. **Templates** are what a new note starts as; **snippets** are blocks of tasks you drop into a note you are already in. The **Templates** section in the sidebar lists them all and lets you edit them without leaving the app.

### The templates

Every new note is a copy of the matching file, with `{{title}}` and `{{date}}` filled in.

- **Project** — Outcome ("what does done look like?"), Tasks with a first step already written, Notes, and a Log with the day it was created. Frontmatter: `status: active`, empty `area:` and `due:`, `tags`, `related`.
- **Area** — Standard ("what does good look like here?"), Tasks, Notes. Frontmatter: `status: active`, `tags`. The question under Standard counts as nothing written until you answer it, also in a template of your own; see **An area's page**.
- **Resource** — a plain note for reference material, with `related` ready to point at what it supports.
- **Goal** — Why it matters, the measure, and a "Serving this goal" section reminding you that projects and areas link here with `goal:`. Frontmatter: `horizon`, `target`, `measure`.
- **Daily** — the shape of a day's note.
- **Weekly** — the shape of a week's plan.

### The snippets

**Snippets** in the sidebar lists every block and what is in it; the file itself is edited beside the list on the Mac, and one tap down on the iPhone. Pick a block to use from the **Snippet** button beside **Add a task** in any note (a symbol rather than the word on the phone), and its lines are added to that note's Tasks. The ones the app starts with:

- **Delegate** — "Ask {{who}} to {{what}}" due tomorrow, with a subtask to check they have it in a week. In the **Snippets** list this reads **Ask (who) to (what), tomorrow** (since build 309): the list shows each line in plain words, with no tick box and no {{ }} signs. The signs are still in the Snippets file, and what goes into your note is unchanged.
- **Waiting for** — one line tagged `#waiting`, dated a week out, with `@since` set to today. It shows in the **Waiting for** list under **Actions**, and in the lists by date when its day comes, so it is not forgotten. A snippets file you already have is not changed: add `@since({{date}})` to its **Waiting for** line by hand if you want the days waited.
- **Meeting** — prepare it today (with agenda and "what do I need from them" as subtasks) and write it up tomorrow.
- **Decision** — "Decide: …" a week out at high priority, with the options, who else has a say, and telling the people it affects.
- **Errand** — one line tagged `#errand`.
- **Follow up** — one line a week out.

### Filling in the blanks

- `{{title}}` is the note's name and `{{date}}` is today; in snippets `{{tomorrow}}` and `{{week}}` (a week from today) work as well.
- Anything **else** in double braces — `{{who}}`, `{{what}}`, `{{meeting}}` — is a question. The app asks for it when you use the snippet and puts your answer in everywhere that name appears. Leave one blank and the braces stay in the task, so you can see what is still missing.

### More than one template for the same thing

A template says what it makes in its own `type:` line, so you can keep several side by side — a plain **Project** and a **Client project**, say. The Templates section groups them under the kind of note they make, in that kind's colour, and each group folds.

- **+** in the toolbar adds one. Give it a name and say what it makes; it starts as a copy of the one that kind uses now.
- The template **named after its kind** — Project, Area, Resource, Goal — is the one used unless you choose another.
- When a kind has more than one, **New** grows a **Template** chip.
- Right-click a template — long-press on the phone — to **Rename** or **Delete** it. Deleting the template only removes the template; notes already made from it are untouched.

### Changing them

Open **Templates** in the sidebar, pick a file and edit it. It saves itself a moment after you stop typing, and when you move to another template or leave the section; **Save** (⌘S) is there when you want to be sure. Or edit the files in `Templates/` in any other editor — it is the same thing.

- Add a snippet by writing a new `## Heading` with task lines under it. Delete one by deleting its heading and lines. Rename it by renaming the heading.
- Add a template of your own by putting a file in the folder; the six named above are the ones the app looks for when it makes a note, so a new file is for your own use.
- Delete a template and the app falls back to a bare note with just a title and a type.

**This page describes the ones the app starts with.** Once you change them, the manual will not follow — the Templates section always shows what you actually have.

## Quick capture

- ⇧⌘N opens the capture panel in the app. On the Mac there is also a panel in the menu bar.
- **From any app, on the Mac** (since build 315). In **Settings › Quick capture**, choose a key under **Key from any app**: **⌃⌥Space**, **⌃⇧Space** or **⌃⌥⌘Space**. It is **Off** until you choose one. Pressing the key anywhere opens a small capture panel in the middle of the screen, without leaving the app you are in. Write, press Return, and it closes by itself; Escape or the key again closes it without saving. From build 390 the key also starts dictating at once: the **Dictate** chip is already on and your words appear as you speak. macOS asks for no permission for the key itself. If the key does nothing, another app or macOS is using it; **Settings** then says "Another app already uses this key. Pick a different one." The choice is kept on each Mac by itself.
- **Record my own key…** (Mac, since build 316). Under the list **Key from any app** is the button **Record my own key…**. A small window opens: press your keys and they show as symbols, for example ⌥⌘K. The buttons are **Cancel** and **Save**; Escape is **Cancel**, Return is **Save**. A key needs ⌘ or ⌃: a key by itself, or with only ⌥ or ⌥⇧, is refused, and a line says why. A key that nearly every app already uses (⌘C, ⌘V, ⌘Z, ⌘Q, ⌘Tab, ⌘Space and others) is refused too. Other keys that macOS uses get a warning, and you may still save them. After **Save** the list shows **My own key: ⌥⌘K** and the key works at once. **Save** is always full colour; pressed with nothing recorded it says "Press the keys first." Before build 316 there were only **Off** and the 3 fixed keys.
- **New** (⌘N) has **Inbox** as its last button, which gives the same screen.
- On the iPhone, since build 312, it is the round **+** button at the bottom right, just above the tab bar, on **Today**, **Actions** and **Inbox**: a white plus on the leaf green of the **Inbox**, 54 points wide. Your thumb reaches it with one hand. It opens the **New** screen with **Inbox** already chosen. It hides while the keyboard is up, and it is only on the first page of each tab, never over an open note. Before, the **+** was a small circle at the top left; on those three tabs that one is gone. **Plan** keeps its own small **+**, and **Browse** has none.
- On the iPhone the capture screen has one **Cancel**, at the top left, and one **Save**, at the top right, in the full leaf green (since build 312). **Save** is never grey: pressed with nothing written, the screen says "Write something first" at the top for 2.5 seconds. Before, there was a second **Cancel** and a wide **Save** at the foot. The Mac and the iPad are unchanged.
- On the iPhone and the iPad, Share › PARAGON sends text or a link. Since build 318 it also takes up to 20 pictures and PDFs, and the Mac has PARAGON in its Share menu. See **Sharing into PARAGON**.
- **With Siri or the Shortcuts app (since build 317).** Say "Add to PARAGON" to Siri, or use the action **Add to Inbox** in the **Shortcuts** app. It adds 1 task to the Inbox without opening PARAGON. See **Siri and Shortcuts**.
- **From other apps, with a link.** This is the older way and it still works. In the Shortcuts app, use the action **Open URL** with this link: `amspara://capture?text=Call%20the%20bank&target=inbox`. Put your own words after `text=`; a space is written `%20`. `target=inbox` sends the line to the Inbox. Since build 309 this link is only here, and no longer in Settings.
- **Settings › Quick capture** says it in plain words. On the iPhone: "Use Share › PARAGON from any app". On the Mac (since build 315): "⇧⌘N opens quick capture in PARAGON; the key above opens it from any app. A Shortcut can add to the Inbox too: see How it works."

Captures land in the Inbox, today's note or a project, and are filed the next time the app is active.

### What the chips under the field mean

Write a line and the app reads it back to you in chips:

- **Due Tuesday 2026-09-15** — it found a date. A date of today or tomorrow says **Due today** or **Due tomorrow**. With a time of day the chip shows it too, like **Due tomorrow 14:00** (since build 316).
- **Priority !!** — it found the marks.
- **#travel** — it found a tag.

The **#tag…** button under the field opens the whole list of tags you already have, the same one the **New** screen and a note's header use, so you can see what you have before making a new one. Tags on a capture are written into the words as `#travel`, which is how a task carries a tag.

**If a chip does not appear, the app did not read that part.** That is the point of them: you
see what will be saved before you save it. The chips are dashed because they are not buttons;
they are what the app heard.

The row under them **writes the syntax for you**: **Today**, **Tomorrow**, **Date…**, **!**,
**!!** and **#tag** all put the right thing at the end of your line. You can still type it by
hand, and the **ⓘ** at the top right shows the whole list.

**Date…** opens the date window with its **At** line (since build 315; before, a date only). Pick a day, and a time if you want one, and press **Set**: the date is written onto your line, like `>2026-11-14T14:00`. Press **Date…** again to change it; the old date is replaced, not added a second time.

Under that, **where it goes** (Inbox, today's note, or one of your projects) and whether it is
**a task** or **a note**.

### A date in plain words

Since build 316 you can write the date in English words, and PARAGON reads it. Before, a date was only read as `>2026-11-14`, or set with **Today**, **Tomorrow** and **Date…**.

- Examples: "Call the bank tomorrow 14:00", "Send the report next Friday", "Water the plants in 3 days", "Buy presents 13 Dec 9:00".
- What was read shows as the dashed date chip before you save: **Due tomorrow 14:00**, **Due Friday 2026-11-20**.
- The chip has a small **x**. One press takes the date away, and the words stay as normal text (for a title like "Watch Tomorrow"). If you then write other date words, they are read again.
- It works in **Quick capture**, in **Capture something…** at the top of the **Inbox** (not on the iPhone since build 385; there use the round **+**), and in **Add a task…** at the foot of a note.
- The file gets the normal date. "Call the bank tomorrow 14:00", written on 2026-11-13, is saved as `- [ ] Call the bank >2026-11-14T14:00`. The date words leave the title.
- Words that are read: today, tomorrow, day after tomorrow; a weekday (on Friday, by Friday, next Friday); in 3 days, in two weeks, in a month; next week, next month; 13 Dec, December 13th; 2026-12-13.
- A time may follow: 14:00, 14.00, 9:30 am, 2pm, noon, at 14. "at 2" (1 to 6 with no am or pm) means the afternoon, 14:00. A number with a dot counts as a time only when no word follows it, so "tomorrow 12.50 kr" keeps the amount in the title.
- "Friday" is the next Friday after today, never today itself. "next Friday" is the Friday of the week after this one. Weeks start on Monday.
- PARAGON never guesses. Not read: a weekday in the middle of a sentence ("Prepare Friday meeting"), a short weekday alone ("Enjoy the sun"), a time without a day, words in quotation marks, in a link or in `code`, and number dates such as 13/12.
- A line that already has a `>` date keeps it. Only the first date in a line is read.
- With **A note** chosen, nothing is read: only a task has a date.
- If you use **Date…** while words are read, the date you pick replaces them.
- English words only. Not read: the **+** in **Add an action for today** (while you pick on **Today**), the share sheet, a capture by link, and a line typed directly into a note's text.

The full list of words is in **Exact details (build 316)**.

### New in build 350: Quick capture

- **Dictate.** A chip **Dictate** in the row under the field (iPhone, iPad, Mac). The first press asks for speech and microphone permission. The words appear in the field as you say them, after the words already there. The chip is **Stop** while it listens; pressing **Save** also stops it. It works on the device only: if a language cannot be understood on the device, PARAGON says so and sends nothing to a server. Problems are written in orange. Since build 390, on the Mac, the capture key from any app starts this chip at once; the menu bar tray, Shift-Command-N and the iPhone and iPad leave it off until pressed. Typing while it listens stops it.
- **Scan a list.** A chip **Scan a list** (iPhone and iPad, only where there is a camera). The page **Scanned list** shows every line read, with a small x to take a wrong one away: "Each line becomes a task in the Inbox. Take away the ones that are wrong." **Add N tasks** saves them, each as its own capture with the same choices as a typed line. No writing found: "No writing was found. Try again with more light, and the page flat."
- **Paste many lines.** Pasting two lines or more asks **Make 5 tasks?** (or "notes" when **A note** is chosen): **One task each** saves every line as its own capture ("Saved 5 tasks"; bullets, numbers and tick boxes are taken off); **Keep as one** changes nothing. Typing a second line is not a paste.
- **Already in the Inbox.** A small note under the field while the words match an open Inbox line (capitals, accents and spaces do not count; date, priority and length marks are left out). Only for tasks going to the Inbox. **Save** still works.
- **Place name.** Settings › **Place name** › **Add the place name** (off at start). A line saved from Quick capture then ends "— at Malmö". Since build 352 so does a line typed into the Inbox's own capture field; the field is empty again at once, so you can type the next line while PARAGON looks. It looks once, when you save, for at most 3.5 seconds; no permission, no answer or no name: saved as typed. If the permission is refused, an orange line says where to change it (Settings, under PARAGON, Location).

## Sharing into PARAGON

Other apps can send things to PARAGON with their **Share** button. Text and links have worked on the iPhone and the iPad for a long time. Since build 318 pictures and PDFs work too, and the Mac has PARAGON in its Share menu.

- **On the iPhone and the iPad.** Press **Share** in Photos, Files, Mail, Safari or on a screenshot, and choose PARAGON. You can share up to 20 pictures and PDFs at a time.
- **On the Mac.** Choose **Share** in Safari, Finder, Preview or Photos, and choose PARAGON. It takes text, links, pictures and PDFs. If PARAGON is not in the Share menu, open **System Settings**, go to **General**, then **Login Items & Extensions**, and tick PARAGON under the **Sharing** extensions. The words can differ a little between macOS versions.
- **The sheet.** For text it is as before: the field **Text**, **Save to** (**Inbox** or **Today's note**), the switch **As note, not task**, **Cancel** and **Save**. With files it shows each file with a small picture, its name, and "Picture" or "PDF" with its size; the field is called **A few words (optional)**, and the switch **As note, not task** is hidden. On the Mac, Escape is **Cancel** and Return is **Save**.
- **What PARAGON keeps.** Pictures of the kinds `png`, `jpg`, `jpeg`, `heic` and `gif`, and `pdf` files. A picture of another kind (WebP, TIFF and others) is kept as a JPEG, its longest side 3000 pixels at most. Any other kind of file is left out, and the sheet says so in red. More than 20 files: the first 20 are taken and the sheet says how many were left out.
- **Where the files go.** Pictures go into the folder `Pictures/` in your vault. PDFs go into the folder `Attachments/`.
- **The line.** PARAGON writes 1 line for each file under the heading **Notes** in the **Inbox** (or in today's note). A picture: `- ![Picture](Pictures/IMG_0412.heic)`. A PDF: `- [Invoice.pdf](Attachments/Invoice.pdf)`. Your words replace "Picture" or the file name, on the first file only. A share with files is always lines under **Notes**, never a task.
- **Nothing is written over.** If a file with that name is already in the folder, the new one gets ` 2`, then ` 3`: `IMG_0412 2.heic`.
- **When it is filed.** The share sheet never writes into your vault. It keeps a copy of each file in a waiting place on the device. PARAGON files them as soon as the notes folder has opened, and on the Mac every time it comes to the front (a click, ⌘-Tab, the Dock); on the iPhone and iPad every time it comes back from another app (since build 340). If PARAGON is not open, the files wait as long as needed.
- **When iCloud is slow.** If the **Inbox** (or today's note) is still coming from iCloud, nothing is copied. The share keeps waiting and PARAGON tries again as soon as the folder has opened and each time it comes to the front (since build 340). The message says, for example, "2 filed, 1 kept for later".
- **Done in AMS Seedboard (since build 341).** A bar or milestone that went from a Seedboard board to PARAGON as a task and is then marked Done on the board sends a "done" line through the same waiting list. When PARAGON files the waiting lines it ticks the ONE open task with exactly those words in the place it was sent to (the Inbox, or the note or project made from the board) as `- [x] words @done(day)`. No match, two matches, an already ticked task or a missing note: nothing changes and nothing is created. These lines are never counted as filed shares, so no message shows. Rule: `Vault.tickSeedboardDone` in Core, the optional `seedboardDone` part of `CaptureItem` (`Vault/Capture.swift`); checked by `SeedboardDoneTests`.
- **Nothing is lost when PARAGON is closed half-way.** Waiting shares are filed 1 at a time, and each is struck from the waiting list only when it is in its note. The waiting copies of the files are removed only after the note is saved.
- **Cancel** removes the copies made for that share.
- **In the Inbox.** A shared picture shows as a small square picture; a shared PDF shows its first page, its name and its number of pages. A press opens it large. The row has the bin but no **Make task** button. The bin removes the line only; the file stays in its folder.

### Send Mail to PARAGON (Mac only, since build 403)

Before, from Apple Mail you could only select some text and use Share › PARAGON. The Inbox line had no subject, no sender and no link back to the mail. Now the mails you chose in Mail become Inbox tasks. Nothing changed on the iPhone and the iPad: Share from Mail works as before. There is no email address to forward mail to.

- **Four ways in.** (1) In Mail, click one or more mails and choose **Mail › Services › Send Mail to PARAGON**; the entry shows only in Mail (Info.plist `NSServices`, message `sendMail`, required context `com.apple.mail`). (2) **File › Send Mail to PARAGON** in PARAGON. (3) The button **Send chosen mail to Inbox** in PARAGON's menu bar window, under **Record a thought**. (4) The link `amspara://mail`, for a Stream Deck key or a Shortcut. All four do the same thing.
- **How it asks.** PARAGON asks Mail for its chosen mails (their subject, sender and Message-ID) with a short AppleScript. The first time, macOS asks "PARAGON wants to control Mail": press **OK**. The choice is kept in System Settings › Privacy & Security › Automation › PARAGON › Mail.
- **The line.** One open task for each mail, in the **Inbox**: `Subject — from Name [Open the mail](message://%3C…%3E)`. The name is the sender's name, or the address when the mail carries no name. The link is made from the mail's own Message-ID and opens that very mail in Mail on the Mac; on the iPhone and the iPad a tap on a link to another app opens it.
- **How the line reads (since build 404).** The brackets and the address no longer show. The line reads "Subject — from Name Open the mail", and **Open the mail** is underlined in the link colour. A click or tap on it opens that very mail. This is so in the Inbox, on the **File it** card (Mac), in the whole-text view (long press, iPhone) and in every task row. It works for any link in a task's words. The note keeps the full text. Rule: `MarkdownLinks.titlePieces` in Core (`TitlePieceTests`); drawn by `TaskTitleText` (`Views/Look.swift`). AMS Mail Companion 0.20 sends its mails in the same shape.
- **Small rules.** No subject: "Mail with no subject". A subject over 140 letters is cut at 140 and ends with "…". Square brackets in the subject or the name become round ones. A line break in the subject becomes a space. No Message-ID: the line is filed without the link.
- **At most 20 mails at a time.** The first 20 are filed, in the order Mail gives them. The note names how many were left out: "20 mails sent to the Inbox (3 left out: 20 at a time)".
- **The note.** A small note at the top right of the screen, so you see it while PARAGON stays in the background. Coral, 3 seconds: "1 mail sent to the Inbox" or "N mails sent to the Inbox". Dark red, 10 seconds, when nothing was sent: Mail is not open; no mail is chosen in Mail; PARAGON may not talk to Mail yet (go to System Settings › Privacy & Security › Automation › PARAGON and switch on Mail); or Mail did not answer.
- **Never silent.** Every way it can go wrong ends in a dark red note that says what to do. Nothing is filed in that case.

## Pictures and PDFs in a note

Since build 318 a note shows pictures in **Read** too, and shows a PDF as a row. For pictures in **Edit**, captions, **Copy words** and the **Pictures** gallery, see **Tasks**, the part **Pictures in the text**.

- **A picture in Read.** A line that is 1 picture shows the picture, at most 420 points wide and 260 points high, with its caption small under it. A press opens it large in Apple's Quick Look.
- **A PDF in Read.** A line that is 1 link to a PDF in your vault shows a row: the first page small, the name, and "PDF · 1 page" or "PDF · 3 pages". A press opens it in Quick Look.
- **A PDF in Edit.** The link `[words](Attachments/x.pdf)` is drawn as the same row inside the text, 52 points high and up to 340 points wide. A press opens it in Quick Look.
- **The name on the row** is the link's words, or the file name without `.pdf`. When the words are your own, the file name follows on the second line.
- **Not on this device yet.** The row says **On its way from iCloud**, and PARAGON asks iCloud for the file. When the file is gone, the row says **This file is not in the vault**.
- **Quick Look gets a copy.** Nothing you do in Quick Look can change the file in your vault.
- **Drag a PDF onto a note (Mac).** Drag a PDF from Finder onto a note, or paste it as a file. It is copied into `Attachments/` and the link is written where you dropped it. The file in Finder stays where it was.
- A PDF row has no picture menu: **Caption…**, **Copy words**, **Show words** and **Make tasks** are for pictures only.
- On paper and in **Share… › As PDF**, a picture line or a PDF line prints as its words and its file name, without the image.
- **Backups.** The second copy outside the vault holds your pictures and, since build 318, your PDFs. The backups inside the vault hold notes only, no pictures and no PDFs. See **Backups**.

## Siri and Shortcuts

Since build 317, on the iPhone, the iPad and the Mac. PARAGON has 9 actions on the iPhone and the iPad, 6 on the Mac (6 before build 348; the 7th is **Record a Thought**, build 348, the 8th is **Record into Today's Note**, build 349, the 9th is **Record a Thought on Screen**, build 366; see **Record a thought**). You set up nothing: they are in the **Shortcuts** app under PARAGON, in the system search, and Siri understands them. You can also put one on the Action Button, on the Home Screen, or into a longer shortcut of your own.

Each phrase must have the name PARAGON in it. That is Apple's rule: the name is what Siri listens for.

### The actions and what to say

- **Add to Inbox**: "Add to PARAGON". Also "Add to PARAGON Inbox", "Add to Inbox in PARAGON", "Add a task to PARAGON", "Capture in PARAGON". PARAGON does not open.
- **What Is Due Today?** (its tile says **Due Today**): "What is due today in PARAGON". Also "What is due in PARAGON", "What is due today PARAGON", "PARAGON what is due today". PARAGON does not open.
- **Open Today**: "Open Today in PARAGON". Also "Open PARAGON Today", "Show Today in PARAGON". PARAGON opens on **Today**.
- **Start the Day**: "Start the day in PARAGON". Also "Start my day in PARAGON", "Start the day with PARAGON". PARAGON opens on **Today**, in picking (since build 335; before, on the page Start the day).
- **Close the Day**: "Close the day in PARAGON". Also "Close my day in PARAGON", "Close the day with PARAGON". PARAGON opens on **Close the day**.
- **Start Focus**: "Start focus in PARAGON". Also "Start a focus in PARAGON", "Start the focus clock in PARAGON", "Focus with PARAGON". PARAGON does not open.
- **Record a Thought** (iPhone and iPad only, build 348): "Record a thought in PARAGON". Also "Record in PARAGON", "Voice note in PARAGON". Press once to start, again to stop. PARAGON opens on its recording page (since build 370). See **Record a thought** below.
- **Record into Today's Note** (iPhone and iPad only, build 349): "Record into today's note in PARAGON". Also "Today's note recording in PARAGON". Like Record a Thought, but the thought goes into today's note, not the Inbox. Press again to stop. See **Record a thought** below.
- **Record a Thought on Screen** (iPhone and iPad only, build 366): "Record on screen in PARAGON". Also "Record a thought on screen in PARAGON". It opens PARAGON on the live page and starts recording. Press again to stop. The iPhone must be unlocked. See **The live page** in **Record a thought** below.

**Settings › Siri and Shortcuts** (after **Quick capture**) lists the actions with the first phrase of each (8 on the iPhone and the iPad, 6 on the Mac). Under them is a button that opens the **Shortcuts** app: Apple's own **Shortcuts** button on the iPhone and the iPad, **Open Shortcuts** on the Mac.

### Add to Inbox

- Siri asks "What do you want to add?" when you gave no words. Your words become 1 task in the **Inbox**.
- In the **Shortcuts** app the action has 2 fields: **Text** and **Day**. **Day** is a date without a time; you may leave it empty.
- `>2026-11-14`, `>2026-11-14T14:00`, `!`, `!!`, `!!!` and `#tags` in the words work as in **Quick capture**. If the words already have a `>` date, that date wins over **Day**.
- A date in plain words ("tomorrow") is not read here. Use **Day**, or the `>` date.
- The answers are "Added to your Inbox.", or with a date "Added to your Inbox, for 2026-11-14.", or with a time "Added to your Inbox, for 2026-11-14 14:00."
- When the Inbox cannot be reached now (no vault is open on this device, or the Inbox is still coming from iCloud), the words are kept, and PARAGON puts them into the Inbox the next time it sees your notes. The answer is then "Saved. It goes into your Inbox the next time PARAGON opens your notes."
- If the words can neither be written nor kept, the action never says "Added". It says "PARAGON could not save this, so it was not added. Nothing was lost from your notes. Please try again."
- The task counts in "caught today", like any capture.
- The action runs inside PARAGON itself. The system starts PARAGON quietly in the background when it is not running. No second program writes your Inbox.

### What Is Due Today?

- It says 1 sentence and shows a short card. It uses the same tasks as **Due today** and **Overdue** on **Today**, so since build 325 a task with a deadline today is in it. Tasks in work notes are never in it.
- "Nothing is due today." · "One thing is due today: Call the bank at 14:00." · "3 things are due today: A, B and C." · with more than 3: "7 things are due today: A, B, C, and 4 more."
- A task with a time is read with "at 14:00". `#tags` are not read out.
- Overdue tasks add "One more is overdue." or "2 more are overdue." With nothing due today it is "One thing is overdue." or "2 things are overdue."
- If notes are still coming from iCloud, it adds, for example, "2 notes are still coming from iCloud, so this may not be everything."
- The card shows **Due today** with the sun mark in the colour of **Today**, the date at the right, and up to 5 tasks. Each task has an empty round box, its words, the name of its note in small grey, and its time at the right. A grey line under them says, for example, "and 2 more · 1 overdue".
- In a longer shortcut the action gives the list of task names to the next action.

### Open Today, Start the Day, Close the Day

- They open PARAGON on that screen. With no vault open they say "PARAGON has no notes folder open. Open PARAGON and choose your folder first."
- If another screen is open in PARAGON at that moment, **Start the Day** (Today in picking) or **Close the Day** waits until you close that screen. Nothing you typed is thrown away.
- On the Mac the main window comes to the front. If it was closed, it opens.

### Start Focus

- In the **Shortcuts** app the action has 1 field, **Task**; you may leave it empty. The list it offers: tasks due today and overdue first, then the next action of each project. You can search for any open task by its words. Tasks in work notes are never offered.
- With no task, PARAGON picks in this order: the block of today's plan that runs now; else the first task due today; else the next block of today's plan. With none of these it says "Nothing is planned or due today. Choose a task to focus on." and starts nothing.
- It is the same clock as after **Start the clock**. A clock that runs on another task is stopped first, and its time is written under **Worked**.
- The answers: "Focus started on Call the bank, 45 minutes planned." (the minutes only when the task or block has a time) · "The clock is already running on Call the bank." · "That task is no longer open in PARAGON." · "PARAGON is asking about the clock you stopped. Answer that first."
- On the iPhone and the iPad the timer shows on the Lock Screen and in the Dynamic Island at once.

## Record a thought

Since build 348, on the iPhone and the iPad with iOS 26 or newer. You speak, and PARAGON writes it up for you. Since build 365 the Mac records too (macOS 26 or newer); see **On the Mac** below. Siri and Shortcuts actions are not on the Mac.

**On the Mac (since build 365).** Before, **Record a Thought** worked on the iPhone and the iPad only, and the Mac only showed the notes. Now the Mac records too, with macOS 26 or newer. What it makes is exactly what the iPhone makes. Only the way you start it and the card you watch are different.
- **Three ways to start.** **File** menu › **Record a Thought** (keys Option-Command-R; while it records, the same item reads **Stop Recording**). **File** menu › **Record into Today's Note**. And the button **Record a thought** in PARAGON's menu bar window (the quick capture window behind the mark in the menu bar).
- **The card while it records.** A small dark card floats at the top right of the screen, above every window. It shows a red dot, "Listening · Inbox" (or "Listening · Today's note"), the running time, the last words heard, up to 3 key points (when **Key points while you speak** is on), "1 task heard · 1 marked" when there are any, and four buttons with words: **Mark**, **Pause** (then **Go on**), **Stop to Today** (it reads **Stop to Inbox** when the recording was started for today's note) and the red **Stop**. You can drag the card to another place.
- **After Stop.** "Writing it up…" with the time and the words, then "Saved to Inbox" (or "Saved to today's note"): the line "Recorded 1:12 · saved to the Inbox", the title in a field you can change, **Summary** (whole) and **Key points while you spoke**.
- **What I heard (since build 371).** Under them PARAGON sorts what you said into **Action**, **Meeting** and **Note**. Each item is a small card with its kind, where it goes or when, and the words.
- **Change the kind.** Three buttons, **Action**, **Meeting** and **Note**, change what the item is. **Create** makes it; then the card says **Created**.
- **Create all.** **Create all N** makes every item that is left, at once.
- **Where each one goes.** An action goes to the Inbox (or today's note). A meeting goes to your calendar, one hour long. A note goes to Resources.
- **Actions are already saved.** They were put in the Inbox at Stop. **Create** on an action only confirms it. An action you change to a meeting or a note leaves the Inbox when you close the page.
- **Day and time.** PARAGON reads them from your words ("Friday at 10"). With no time the meeting is all day. With no day it goes on today, all day, and the card says so.
- **If the summary comes late.** The page shows only the tasks, not meetings and notes. Meetings and notes are not made on the Mac.
- **What is made.** A note in **Resources** with the tag voice (**Summary**, **Tasks**, **Full text**), the tasks, and one line in the Inbox, or in today's note. Saying "task", "idea", "title", "tag …" and "stop recording" works the same. **Check after filing** and **Read the summary aloud** work the same. A recording stops by itself after the same longest time as on the iPhone (2 hours since build 402).
- **Settings › Voice on the Mac.** **Voice language** (Mac's language, English, Deutsch, Svenska), **Key points while you speak**, **Check after filing**, **Read the summary aloud**, the lines **Microphone** and **Speech model** (a green tick when ready, the "!" badge when something is missing), the button **Get ready** (asks for the microphone once and fetches Apple's speech model) and **Copy what the last recordings did**.
- **Who does the work.** The words are written on the Mac itself by Apple's speech-to-text. The title, summary, tasks and key points need Apple Intelligence. Without it the words are still filed, with the first words as the title.
- **Not on the Mac (still the iPhone only).** The list **Words it mishears**, **Summary in English**, the Action Button, Siri and Shortcuts actions, the Control Center buttons and the Lock Screen card.
- **Sign.** The red dot on the card means "recording now", the same as on the iPhone's Lock Screen card.

**Starting and stopping.**
- The action is **Record a Thought**. It is in the **Shortcuts** app under PARAGON. Say "Record a thought in PARAGON", "Record in PARAGON" or "Voice note in PARAGON".
- You can put it on the **Action Button** (iPhone 15 Pro or newer): Settings app › Action Button › Shortcut › PARAGON › Record a Thought.
- **Get ready first (since build 353).** In PARAGON › Settings › **Voice**, press **Get ready** once. It asks for the microphone and gets Apple's speech model for your voice language. Do it once even though a press now opens PARAGON (build 370): the press may come while PARAGON is still opening, and then it cannot ask. Until it is done, a press says what is missing instead of recording. The lines **Microphone** and **Speech model** above the button say how things stand. Changing the voice language may need **Get ready** again. Since build 354 there is a third line, **Live Activities**: iOS lets PARAGON record in the background only while the recording shows on the Lock Screen, so they must be on (Settings app › Apps › PARAGON › Live Activities). Each line shows a green tick when it is fine and an orange **!** when it needs a look; when all three are fine the last line says **Ready to record**. **What the last presses did**, at the foot of Settings › **Voice**, lists each step of the last presses with the time (the last 40 lines, kept on this iPhone only), with **Copy all lines** and **Clear the list**. Since build 357 it also says when iOS takes the microphone away during a recording (a call, Siri or another app) and when it gives it back. Since build 363 it also has the lines "Key points: shown after N words." (the first time they show in a recording), "Key points: the iPhone did not answer (reason)." (the first time an ask fails), "Key points: stopped asking after 3 tries without an answer." and "Key points: Apple Intelligence is not available, so the card shows your words only." If iOS does not show the Lock Screen card, the press does not start the microphone and says why (since build 360: iOS 27 stops an app that records from a press without the card). Since build 353, a stop never keeps PARAGON busy for more than about a minute: at most 20 seconds for the title and summary, then the words are filed and the summary is added the next time PARAGON opens. A new recording can start as soon as the last one is filed.
- **Get ready fetches two languages (since build 381).** It fetches English and Swedish, one after the other. Since build 386, where Apple's speech model has no Swedish on the iPhone, Swedish uses Apple's dictation model instead (the press log says "Dictation model: using sv-SE"); **Get ready** fetches that and **Settings › Voice** counts it as ready.
- **A recording is never lost (since build 386).** At the next start PARAGON finds a recording file left behind by a crash or by iOS closing PARAGON (at least 2 minutes old, at least 2 seconds long), writes up the words, files them like a kept sound and flashes "A recording from earlier is now in the Inbox". Shorter files are thrown away. Not yet tried on a real iPhone.
- **When one is missing,** the line says "Not ready yet: … is missing" and not "Ready".
- **What the last presses did** lists each step.
- First press: recording starts. PARAGON opens on its large recording page (since build 370; the phone asks for Face ID first when it is locked). The phone gives a short tap, and the recording also shows on the Lock Screen and in the Dynamic Island. Since build 360 PARAGON asks for the Lock Screen card first and starts the microphone only once the card is there. iOS allows the card from the background because the action says it starts one, as the focus timer's start does. (Builds 355 to 357 opened PARAGON for the start instead. That was a step away from the design. Build 358 started the microphone first, and iOS 27 then stopped PARAGON with a crash, because the card was still refused.) If PARAGON is on screen when you press, a short message at the foot says "Recording. Press again to stop." Since build 357 there is no white card with only **Done** any more.
- Second press, or the red **Stop** button on the Lock Screen: it stops. The Lock Screen card then says what was saved. If PARAGON is on screen, a short message at the foot says it too, for example "Saved to the Inbox: Drawer screws and Saturday." or "Nothing heard, so nothing was saved."
- **Into today's note (since build 349).** The action **Record into Today's Note** works the same, but files into today's note. Say "Record into today's note in PARAGON" or "Today's note recording in PARAGON". You can put it on the Action Button instead of Record a Thought: Settings app › Action Button › Shortcut › PARAGON › Record into Today's Note. Press again to stop. iPhone only. A long press on the Action Button cannot choose, because Apple's Action Button sends only one kind of press; the choice is on the Lock Screen card instead.
- The first time, iOS asks to use the microphone and speech recognition.
- The longest recording is 2 hours (since build 402; before, 30 minutes). Then it stops and saves by itself.
- **Meeting notes (since build 402).** A recording of 30 minutes or longer becomes a **meeting note**, not a voice note. Its parts: **Summary**, **Decisions** (what was agreed), **Actions** (what someone will do), **Ideas** (only if there are any) and **Full text**. The top line reads "Meeting note · Thursday 14:00 · 45:12"; a shorter recording still reads "Voice note · …". Tags: voice and meeting.
- **A meeting is read whole (since build 402).** Before, only about the first 6,000 letters (the first 5 minutes) were summed up. Now the whole meeting is read, in pieces, so the summary, decisions and actions come a little later. The note first shows the key points and "The summary is still being written. PARAGON adds it the next time it opens." PARAGON fills them in the next time it is open; for a long meeting it may take a few minutes, so keep PARAGON open.
- **Meeting actions (since build 402).** They go to the Inbox like a voice note's tasks, at most 10. The Inbox line reads "[[Title]] — meeting, 45:12".

- **The language (since build 370).** English uses Apple's main English model (US). When you speak Swedish, choose **Svenska** in Settings › Voice › Voice language. One recording uses one language. Since build 386 the recording page eases in and out and the sorted cards slide in from the top (no movement with Reduce Motion).

**Other sound (since build 360).** While you record, music or a podcast is turned down. It comes back up when the recording stops.

**What you see while you record.**
- On the Lock Screen: a card with a red dot, "Listening · Inbox" or "Listening · Today's note" (it says where the thought will go) and the time running (0:42), and the last words you said, live, as you speak.
- **Key points (since build 363).** Once you have said about 30 words, the card lists up to 3 key points of what you have said so far, one short line each with a small bullet in front, and under them one line with the last words you said, live. The four buttons are then in one row. Until the first key points arrive, and when **Key points while you speak** is off or the phone has no Apple Intelligence, the card looks as before: two lines of live words and two rows of buttons. See **New in build 363** below.
- **Buttons (since build 349).** The red **Stop** files where the heading says. The second button stops and files to the other place: **Today** (purple, sun mark) when the heading says Inbox, **Inbox** (green, tray mark) when it says today's note. The Dynamic Island, opened, has the same buttons.
- **"1 task heard" / "N tasks heard" (since build 349).** Once you have said a task (see **Say "task"** below), the card shows this line in front of the live words (since build 363, in front of the one line of last words).
- In the Dynamic Island: a red dot and the time. Open it to see the key points (since build 363), the live words and the buttons.
- After you stop, the card says "Writing it up…". Then it says "Saved to Inbox" with the tray mark (or, since build 349, "Saved to today's note" with the sun mark), with the title and "N tasks found". Since build 363 the summary is under them (up to 4 lines, at most 240 letters; when the summary comes late, the last key points), and the card stays on the Lock Screen for up to 4 hours, or until you swipe it away or start the next recording. Before, it went away after 3 minutes. The "Nothing heard — nothing saved" card still goes after 1 minute.
- The first recording in a language may need to fetch Apple's speech model once. The card says "Getting the speech model ready…".

**What is saved.**
- **A new note in Resources.** It has the title the phone made and the tag #voice. It has "## Summary" (two or three sentences), "## Tasks" (the tasks it found, as plain list lines) and "## Full text" (everything you said). It also has the day, the time and the length.
- **In the Inbox.** Every task found is its own open task line. One line under Notes links to the new note, for example "[[Drawer screws and Saturday]] — voice note, 0:42". File them from there like any Inbox line.
- **In today's note (since build 349, when you chose that).** The note still goes to Resources as above. The tasks become open tasks in today's daily note, under **Tasks**, so they count on **Today**. The line "[[Title]] — voice note, 0:42" goes under **Notes** of today's daily note. Nothing goes into the Inbox. A summary that comes late puts its new tasks into that same day's note.

**Say "task" (since build 349).**
- A sentence that starts with the word "task" becomes a task, without that word. Also "new task"; in German "Aufgabe" and "neue Aufgabe"; in Swedish "uppgift" and "ny uppgift". "Task: call Anna about Saturday." becomes the task "Call Anna about Saturday".
- When the word stands alone ("Task. Order screws."), the next sentence is the task.
- Only at the start of a sentence: "This task is hard" is not a task.
- A spoken task has at most 25 words.
- These tasks are always filed, even without Apple Intelligence and even when the summary comes late. They come first; the tasks the AI finds that say the same thing (or less) are left out.

**Who does the work.** The title, the summary and the tasks come from Apple's own on-device AI (Apple Intelligence). Speech to text is Apple's own too. All of it happens on the phone: it is free, private and works without internet.

**Only tasks you said (since build 357, gentler since build 359).** A task the AI finds is kept when at least one of its real words (three letters or more, not a small word like "the" or "and") is a word you said, or begins like one. So "Call the plumber about the leak" stays when you said "ring the plumber". A task with no real words ("Go") is kept. This leaves out tasks the AI made up: once it gave back a line of its own instructions ("Respond using the following JSON…") as a task. A task that names "JSON" or "schema" is always left out unless you said that word. When the summary is written in English from another language (**Summary in English**), words cannot be compared, so only that last check is made. The same rule applies to **Write it up again**. Tasks you said with the word "task" are always kept.

**When something is missing.**
- **No Apple Intelligence** (turned off, or an older iPhone): the text is still saved. The title is the first words. No summary and no AI tasks are made, and the note says so in one line. Tasks you said with the word "task" are still filed (since build 349).
- **Phone locked and the summary is slow** (the iPhone slows Apple's AI down while locked): after 20 seconds the words are saved anyway, with the first words as the title, and the note says "The summary is still being written. PARAGON adds it the next time it opens." The next time you open PARAGON, the summary goes into the note and the tasks into the Inbox.
  - Since build 364, when the card had key points at **Stop**, the note's **Summary** part first reads "Key points while you spoke:", the points (one dash line each), an empty line, and then the waiting line, so the note is useful at once. When the summary is written, the key points line and its points are taken out and the summary stands in their place; the waiting line goes too. If no summary can be made then either, the key points stay as the summary and only the waiting line is taken out. If Apple's AI gave key points at **Stop** but then no summary at all, the key points stand under **Summary** instead of "No summary: Apple Intelligence was not available on this phone." With no key points, the note is written as before.
- **Nothing heard:** nothing is saved. The card says "Nothing heard — nothing saved".
- **iOS older than 26:** Siri says "Record a thought needs iOS 26 or newer."

**Settings › Voice.** The row **Voice language**: "Phone's language" (the default), English, Deutsch or Svenska. Under it: "The language you speak when you record a thought." Since build 363 the switch **Key points while you speak** (on at start), with "With Key points while you speak, the Lock Screen card lists up to 3 key points of what you have said so far; when the summary comes late, they stand in the note until it arrives. It needs Apple Intelligence." under it (the part after the semicolon since build 364; before: "…what you have said so far; it needs Apple Intelligence.").

### New in build 350: more for voice notes

**Words you say.**
- **Dates.** "today", "tomorrow" and "the day after tomorrow" (also in German and Swedish) become the task's date. So does a weekday after a word ("on Friday", "next Monday", "am Freitag", "på måndag"): the first such day after today. And a day of the month ("the 25th", "den 25:e", "am 25ten"): the next such date, today included. Since build 352, in German also "am 25.", "zum 25." and "bis zum 25." (the 25th), but only when the voice language is German; "am 25.11" is not read. The day words are taken out of the task's title. A bare weekday ("about Saturday") stays words. In the note's **Tasks** it reads "(due 2026-11-27 15:00)".
- **Times.** "at 3", "at 3:30", "at 3 pm", "um 15 Uhr", "klockan 15". Without am or pm, the next 3:00 or 15:00 after now. If both have passed, 3:00 tomorrow. With a day in the future spoken, 1 to 6 means the afternoon and 7 to 11 the morning.
- **Remind me.** "Remind me", "erinnere mich" and "påminn mig" make a task, without the word "task".
- **Tag.** A sentence that starts "tag" (Swedish "tagga") and one word adds that tag to the note. The words are taken out of the text.
- **Idea.** A sentence that starts "idea" ("Idee", "idé") is listed under **Ideas**, between **Tasks** and **Full text**. It also stays in the full text.
- **Title.** "Title …" (German "Titel") at the very start, up to 8 words, becomes the title and wins over the one the phone makes.
- **Stop recording.** "Stop recording", "stoppa inspelningen" or "Aufnahme beenden" at the end stops the recording and files it. The words are taken out of the text.
- Not understood yet: number words like "three", "tonight", German "am 25.11", and the month in "am 25. November" (the day is read, the month is lost).

**On the Lock Screen card.**
- **Pause** and **Go on**: since build 363 the key points stay on the card while paused. The clock stops, the heading says "Paused · Inbox" or "Paused · Today's note", the dot is pale. The paused time is not in the note's length. The 30-minute limit counts the pauses too. If the microphone cannot start again, it stays paused and says "Could not go on. Stop keeps what you said." (before build 352: "… Press Stop to keep what you said.")
- **Mark**: the card says "N marked". The sentence you were saying is shown in bold in **Full text** and listed under **Marked**, after **Full text**.

**After you stop.**
- **Check after filing** (Settings › Voice, on at start; called **Check before filing** until build 352, nothing else changed). The thought is filed first. When PARAGON is in front, the card **Check the thought** opens: "Recorded 0:42 · saved to the Inbox" (or "today's note"), the title, the summary, and **Tasks** with one switch each ("Switch off a task you do not want. It is taken out of the Inbox."). **Save** keeps the changes (a new title renames the note, so links follow), **Cancel** keeps it as filed, **Throw it away** moves it to **Deleted**. When PARAGON was not in front, the card comes the next time it is active. A thought filed while no notes folder is open has no card.
- **Throw it away.** The newest thought of this device only, while its note still exists. The note goes to **Deleted** for 30 days. Its open tasks and its Inbox or daily-note line are taken out; a task you ticked or changed stays, and the message says so ("Thrown away. The note is in Deleted for 30 days."). Reminders of thrown-away tasks go at the next sync. Asked for by **Throw it away** on the Voice notes page ("The last thought") and on the check card, with "Throw away this thought?" first.
- **Read the summary aloud** (Settings › Voice, off at start): the phone says the title, the summary and the number of tasks, in the language of the recording.
- **Headings.** A recording of 4 minutes or more, or over 600 words, is cut at sentence ends into at most 8 parts, each with a short heading (### in the note). The words are never rewritten. If Apple Intelligence is off or slow (12 seconds), you get plain text.
- **Summary in English.** Settings › Voice › **Summary in English**, shown only when the voice language is Svenska (or the phone is Swedish and the language is the phone's). Title, summary and tasks are written in English; **Full text** stays as said. A summary that comes late is also in English.
- **Names become links.** The first mention of each project, area, resource or goal name (4 letters or more, whole words, capitals do not matter) in the summary and the full text becomes a [[link]]. Not in a summary that comes late.

**The live page (since build 366; iPhone and iPad).** The Lock Screen card is small (iOS allows it 160 points of height) and iOS turns a locked screen dark after some seconds. No app can change that. So PARAGON has a large page of its own for a recording.
- **When it shows.** Whenever a recording runs and PARAGON is in front: you press the Lock Screen card or the red dot at the top of the screen (the iPhone asks for Face ID when it is locked), you open PARAGON yourself, or you start with the action **Record a Thought on Screen**. If you recorded with the iPhone locked and open PARAGON afterwards, the page shows the result. If a window such as **New** is open in PARAGON, the page is under it and shows when you close that window.
- **While it records.** A red dot and "Listening · Inbox" (or "Listening · Today's note"), the running time in large numbers, **Key points so far** (up to 3), what you said in large letters with the newest words at the foot (about 700 letters; the card shows 110), "1 task heard · 1 marked", and 4 large buttons: **Mark**, **Pause** (then **Go on**), **Stop to Today** (or **Stop to Inbox**) and the red **Stop**. After **Stop** is pressed the buttons are pale and the small line says "Stopping…" until the recorder answers.
- **The screen stays on** while the page is open and it records or writes up, and for 2 minutes after the thought is saved. After that the iPhone's own Auto-Lock decides. The page is still there when you unlock.
- **Hide** (top right, only while it records) takes the page away; the recording goes on. The page comes back the next time PARAGON comes to the front while it records.
- **After Stop.** "Writing it up…" with the time and the words, then "Saved to Inbox" (or "Saved to today's note"): the line "Recorded 1:12 · saved to the Inbox", the title in a field you can change, **Summary** (whole), **Key points while you spoke**, and the tasks under "3 tasks found" ("1 task found", "No tasks found"), each with a switch. Under them: "Switch off a task you do not want. It is taken out of the Inbox." (or "…of today's note.").
- **If there is no summary.** "The summary is still being written. PARAGON adds it to the note when it is ready." when it came late (the page then asks for it again after 30 seconds and shows it when it arrives), or "No summary. It needs Apple Intelligence."
- **Cards (since build 381).** What you said is sorted into cards: **Action**, **Meeting** and **Note**.
- **Skip.** A small **Skip** sits beside **Create** on each card.
- **Skipped.** A skipped card folds to one line, "Skipped", with **Undo**.
- **Create all** leaves skipped cards out.
- **An action in the Inbox** leaves it when the page closes, if you skipped it.
- **Created and Open.** A made card is one line with **Created** and **Open**.
- **Open** opens the task's note, the meeting in Calendar, or the new note.
- **Today's note.** A small remark about your day (like "Slept 2 hours extra") becomes one line in today's note.
- **The summary is folded.** One line, "Show the summary and key points", opens it.
- **Two things in one sentence** become two actions.
- **Not on the Mac:** **Skip** and **Open**.
- **Two buttons.** **Done** keeps the thought with your changes (a new title renames the note) and closes the page. **Open the note** does the same and opens the note. **Throw it away** moves the note to **Deleted** (30 days) and takes its tasks and its line out.
- **It stays until one of them is pressed.** The line "This page stays until you press Done." says so. A new recording replaces what the page shows; a thought you had not looked at is still filed.
- **Check the thought** does not open while the page is up; the page does that job. Without the page (after **Hide**, or when iOS closed PARAGON meanwhile) the card comes as before.
- **Nothing heard:** "Nothing heard — nothing saved" and **Done**. If PARAGON was not in front then, no page is shown for it.
- **No notes folder open:** the page shows the title and "It is filed the next time PARAGON opens your notes."
- **The action Record a Thought on Screen** opens PARAGON on this page and starts recording; a second press stops. **Record a Thought** does the same since build 370. Put either on the Action Button: Settings app › Action Button › Shortcut › PARAGON.
- **Not on the Mac.** The Mac has its floating card (build 365).
- Not yet tried on a real iPhone or iPad.

**The Voice notes page.** The row **Voice notes** (microphone mark, green): under **Look back** on the Mac (after **Recent**), in **Browse › Look back** on the iPhone (after **Map**). It lists notes tagged voice, newest first: title, "2026-11-20 14:03 · 0:42" and the first words of the summary (of what was said when there is none). A search field, **Find a voice note**. A press opens the note and the page stays. The **More** menu on a row, and the right-click or hold menu: **Read aloud** (a second press stops), **Write it up again** (iPhone and iPad) and **Throw it away** (newest only). Empty: "No voice notes yet" and "Record a thought with the Action Button or Siri. It lands here as a note, with a summary and its tasks." No match: "No voice note has these words."

**Write it up again.** (On the iPhone and the iPad, and since build 365 on the Mac too; before, not on the Mac.) Reads **Full text**, makes the summary again, adds tasks the note does not list yet (to **Tasks** and to the Inbox), takes nothing out, and renames the note if the title is new. Messages: "Writing it up again…", "Written up again. One new task is in the Inbox.", "Apple Intelligence took too long. Try again in a moment.", "Apple Intelligence is not available here, so nothing was changed.", "This note has no full text to write up.", "Writing it up again needs iOS 26 or newer."

**Words it mishears.** Settings › Voice › **Words it mishears**: a page with **Add a word** ("Word as it should be written", "Heard as (optional, separate with commas)"), **Cancel** and **Save**. Swipe a row to remove it. PARAGON listens for these words and puts them right when the speech-to-text writes them wrong.

**Control Center and the Lock Screen.** Since build 350, on iOS 18 or newer, you can add **Capture** and **Record a Thought** as buttons. They open PARAGON, so the phone must be unlocked (Apple's rule; the phone asks Face ID or the passcode first). **Capture** opens Quick capture. **Record a Thought** starts a recording (a press when recording stops and files it). For recording with a locked phone use the Action Button.

### New in build 363: key points while you speak

iPhone and iPad only; the Mac is unchanged.

- **Up to 3 key points on the Lock Screen card**, one short line each with a small bullet in front, while you record (**Record a Thought** or **Record into Today's Note**). They come from Apple Intelligence on the phone: free, private, no internet.
- **When they come.** The first ones after about 30 words. After that PARAGON asks again when you have said 25 more words and at least 20 seconds have passed. One ask at a time. New points replace the old ones; the old ones stay until the new ones arrive.
- **If an ask gets no answer.** After 45 seconds with no answer it is dropped. After 3 asks in a row with no answer, this recording asks no more, and the card shows your words as before. **What the last presses did** says why.
- **Size.** Each point is at most 70 letters, cut at a whole word with "…". Of a long recording the newest 6,000 letters are summed up.
- **The card.** Key points, then one line of last words (with "N tasks heard" or "N marked" in front), then one row of four buttons: **Mark**, **Pause** (**Go on**), **Today** or **Inbox**, **Stop**. Before the first key points: two lines of live words and two rows of two buttons, as before. The Dynamic Island, opened, shows the same.
- **They stay.** While paused, and while the card says "Writing it up…".
- **After Stop.** "Saved to Inbox" (or "Saved to today's note"), the title, "N tasks found", and under them the summary (up to 4 lines, at most 240 letters). A summary that comes late: the last key points instead. The card stays up to 4 hours (before: 3 minutes), until you swipe it away or start the next recording. 4 hours is the longest Apple allows. "Nothing heard — nothing saved" goes after 1 minute.
- **Stop does not wait.** An ask still out when you press **Stop** is dropped.
- **Switch.** Settings › **Voice** › **Key points while you speak**, on at start. Without Apple Intelligence the card shows your words only, and **What the last presses did** says so.
- **Not changed.** The note (**Summary**, **Tasks**, **Full text**), the Inbox, tasks and sync.
- **Not seen.** A real microphone on a real iPhone; whether Apple's AI answers fast enough while the phone is locked. Seen on the iPhone simulator only.

### New in build 364: key points in the note

iPhone and iPad only; the Mac is unchanged (it only shows the notes).

- **Before.** The key points were only on the Lock Screen card. A summary that came late left the note's **Summary** part with only "The summary is still being written. PARAGON adds it the next time it opens."; no summary at all left "No summary: Apple Intelligence was not available on this phone."
- **Now, summary late.** If the card had key points at **Stop**, **Summary** reads "Key points while you spoke:", the points as dash lines, an empty line, and the waiting line. The note is useful at once, also on the Mac and the iPad through iCloud.
- **Summary arrives.** The next time PARAGON opens, the "Key points while you spoke:" line and its points are taken out and the summary stands in their place. The waiting line goes too. Tasks are added as before.
- **No summary then either.** The key points stay as the summary; only the waiting line is taken out.
- **Key points but no summary at Stop.** The key points stand under **Summary** instead of "No summary: Apple Intelligence was not available on this phone."
- **No key points** (switch off, under about 30 words, no Apple Intelligence): the note is written exactly as before.
- **In short views.** The **Check after filing** card and the short preview of a voice note show a note that has only key points as one line, with " · " between them.
- **Your own changes.** If you changed the note so the waiting line is gone, nothing is touched.
- **Words under the Voice rows** (Settings › **Voice**): "With Key points while you speak, the Lock Screen card lists up to 3 key points of what you have said so far; when the summary comes late, they stand in the note until it arrives. It needs Apple Intelligence."
- **Signs.** No new switch, mark or colour. In the note, a dash line under "Key points while you spoke:" is one key point.
- **Not seen.** A real iPhone; the late path with the phone really locked.

### Record a meeting (since build 405)

- **Start.** Hold (iPhone, iPad) or right-click (Mac) a meeting in **Today**, **Plan** or a daily note, and choose **Record notes** (microphone, above **Open in Calendar**). It is not on time blocks, and only shows when PARAGON may read your calendar.
- **The blue Record button.** While a meeting is on (15 minutes before the start until the end; not all-day, not a time block) its row shows a blue **Record** button with a microphone. It does the same.
- **Where it records.** The recorder starts in meeting mode: the live page on the iPhone and iPad, the floating card on the Mac.
- **The meeting box (meeting blue).** Meeting name; "With Anna Berg, Lars Ek" (at most 4 names, then "+ 2 more") or "No one else is invited."; **Earlier notes** with up to 3 lines "Note title: line" or "Nothing earlier about this meeting."; and "Goes to: <project>", "Goes to: Inbox" or "Goes to: Today".
- **Which project.** Same name; or a project name inside the meeting name (the longest); or the meeting name inside exactly one project name. At least 4 letters, whole words, open projects only. Rule: `MeetingProject.match`; the lines come from `MeetingBrief.lines`.
- **With a project.** The page says "Listening · <project>" and "Saved to <project>", and the last line "Recorded 5:00 · saved to <project>". The Lock Screen card says the same. **Stop to Today** wins over the project.
- **Filing.** The meeting note stays in Resources with the tag meeting, **Decisions** and **Actions**; its title is the event name. It gets `related: [Project]` and a line "With: …". Its actions and the line "[[name]] — meeting, 5:00" go into the project note, not the Inbox. If the project is gone, they go to the Inbox. A recording from a meeting is a meeting note whatever its length.
- **Messages.** "A recording is running. Stop it first, then press Record notes again." "Recording could not start: <reason>". "Record notes needs iOS 26 or newer."
- **Limit.** A meeting whose sound is kept with no words is filed at the next start, and goes to the Inbox, not the project.
- **Recording page buttons (fixed in build 405).** "+ Create" broke its word on an iPhone with big text. The kind buttons, **Skip** and **Create** now stay on one line when they fit; if not, **Skip** and **Create** go to their own line, on the right. No button word breaks.
- **Code.** Core `MeetingContext.swift`; app `MeetingRecord405.swift`; `CalendarEvent.people`. Tests `MeetingContextTests`.

![Record notes: the meeting box on the recording page](guide-405-meeting)

## Ask your notes

Since build 405. Ask a question in plain words; PARAGON answers from your notes with Apple's on-device model.

- **Where.** Jump: type "Ask your notes: " and your question. iPhone: the tile under the search field in **Browse**. Mac: **Go › Ask Your Notes…** (Shift-Command-A; also on the All keys card **Find**).
- **The page.** **Ask a question about your notes**, the button **Ask**, "Reading N notes…" while it works, the answer, then **From these notes** and **Done**.
- **Private.** "The answer is written on this device. Nothing leaves it."
- **What it reads.** At most 8 notes, 4,800 letters in all, 1,500 from each note. Notes in Work are left out. If the notes do not say it, the answer is "The notes do not say."
- **Time.** After 90 seconds it tries once more with the 3 best notes.
- **When there is no answer.** "No notes mention this." Or: "Apple's on-device model is not available on this device — here are the notes that fit". Or: "The on-device model could not write an answer this time — here are the notes that fit".
- **Look.** Wine red (#8C2341 by day, #E57A96 by night) and the mark "ask.notes": a speech bubble with a question mark.
- **Code.** Core `AskNotes.swift`; app `Views/AskNotesPage.swift` (`AskNotesPage`, `AskModel`, `AppSheet.ask`, `AppModel.openAsk`). Tests `AskNotesTests`; screen test `testAskYourNotesOpensFromBrowseAndSaysWhenNoNoteFits` (not run).

![Ask your notes: the answer and the notes it came from](guide-405-ask)

## Question boxes are cards

Since build 405. A question is a PARAGON card on a dimmed page, not Apple's grey box.

- **Buttons.** The main answer is full colour and **Return** presses it. A button that deletes is full red. The quiet answer is **Escape** (Mac) or a tap on the dimmed page.
- **Which questions.** "Mark the project done?", "Move the event too?", "Delete all N for good?", Delete from Apple Calendar, "Throw away this thought?", Delete template, Reset the Map boxes, Delete note (in the note and in the list), Delete tag everywhere, Restore backup, "Make N tasks?".
- **Still Apple's.** Boxes with a text field, error boxes, the sync safety boxes, the Planner tap-to-place menu and removing a goal number.
- **Code.** `Views/QuestionCard.swift`: `QuestionCardShell`, `QuestionQuietButton`, `QuestionCard`, `.questionCard(...)` (replaces `confirmationDialog`). Test `testTheEmptyDeletedQuestionIsACard`. To check on the Mac: the card covers only the detail column.


![The same card at night, beside the Mac cards](guide-405-cards)

## System search

Since build 317, on the iPhone, the iPad and the Mac. The search of the device itself (Spotlight) finds your notes. Swipe down on the Home Screen, or press ⌘Space on the Mac, and type a few letters.

- Each result shows the note's title, and under it the part and the first words of the note, for example "Project · Call the bank about travel money · Book the cabin".
- Each result has a small coloured tile with the part's hand-drawn mark in white: green with a flag for a project, pink with 4 dots for an area, blue with books for a resource, gold with a target for a goal, a star for an aspiration, a calendar for a daily or weekly note, a tray for the Inbox, grey with a box for the Archive.
- A press on a result opens that note in PARAGON. If the note no longer exists, PARAGON says "PARAGON could not find that note. It may have been moved or deleted."
- Found: projects, areas, resources, goals, aspirations, daily notes, weekly notes, the Inbox and archived notes (they say "Archive"). A note is found by its title, its first words and its tags.
- Never found: work notes, conflict copies, deleted notes, templates and snippets.
- The list keeps itself current: 2 seconds after a change to your notes, only the changed notes are handed over, and notes that are gone are taken out.
- While notes are still coming from iCloud, nothing is taken out of the search.
- The list stays on this device. Each device builds its own. Building it never reads or writes a file in your vault.

**Settings › System search** (after **Siri and Shortcuts**):

- The switch **Show notes in system search**. It is on unless you turn it off. Off: every PARAGON note is taken out of the system search at once. On again: the list is built from nothing.
- The row **Notes in the search** shows the number, for example "1204". It says "Building…" during the first pass, "1204, updating…" during an update, "None" with the switch off, and "No vault open" with no vault.
- The button **Build the list again** empties PARAGON's part of the system search and builds it anew.
- The list is also built from nothing after every new version and when you open another vault. Closing the vault empties it.

## Backups

The app saves a copy of the whole vault before every sync and once a day. The day's first copy is made a few seconds after the app opens. Since build 307 the copy before a sync and the copy by **Back up now** are also made in the background, so the screen does not freeze and the sync starts when the copy is done. Clearing notes deleted more than 30 days ago is also done in the background. Backups live inside the vault, in a hidden folder called `.ams-para/Backups`, as ordinary folders of markdown files.

**How many are kept (since build 307).** In tiers, not just the last ten:
- the last 5 copies made before a sync,
- one copy per day for 14 days,
- one copy per week for 2 months.
Copies made by **Back up now** and before a restore count as daily or weekly, by their date.

- **Settings › Backups › Back up now** saves one immediately. Nothing is saved twice if nothing changed.
- **Show in Finder** opens the folder, where you can drag a single note back by hand.
- **Restore a copy** writes a whole backup back into the vault. What you have at that moment is saved as a backup first, and notes you created after the backup are left where they are. The backup you restore is never deleted by the restore; old backups are cleared only after it is finished. If nothing was put back, the app says so plainly.

**A second copy outside the vault (since build 308).** The backups above sit inside the vault folder, so they do not protect against losing that folder itself. For that, PARAGON keeps a second copy outside it, set in the Settings section **Second copy, outside your notes folder**. Without any choice from you it is kept on this Mac (on the iPhone: on this iPhone), in the app's own storage. **Choose a folder…** puts it in a folder of your own instead (for example in Dropbox); the button is then called **Change folder…**, and **Keep it on this Mac** goes back. A folder inside the vault is refused. On the Mac, **Show in Finder** opens the place. The copy is made once a day, after the daily copy, and with **Back up now**, and old ones are thinned out by the same rules as above. It holds the notes, the settings and also the pictures and sketches, and since build 318 the PDFs in **Attachments** too; the copies inside the vault have no pictures and no PDFs, on purpose. The section shows **Kept** ("on this Mac" or "in the folder “Dropbox”") and **Last made** (the date and time, like "2026-11-12 14:30", "Being made now…" while the first one is being made, or "Not yet"). A second copy that has never been made is made as soon as the vault is open, in the background; the first one copies every picture and can take a while. If the folder you chose cannot be reached, the copy is kept on this device instead and the section says "The folder you chose could not be reached, so this copy was kept on this Mac. Choose the folder again."; the backups inside the vault are made as always. There is no restore from the outside copy inside the app yet: take notes back from it by hand.

**Putting the outside copy back (since build 315).** Press **Restore from the outside copy…** in **Settings › Second copy, outside your notes folder**. PARAGON names the vault and shows the newest copy: when it was made, like 2026-11-13 14:05, where it is kept, and how many notes it holds. With more than 1 copy it lists them, newest first, each with its date, its number of notes, and "made just before a restore" for a copy a restore saved; the newest is chosen, and a press on another row chooses that one. Only copies of this vault are offered: each new outside copy says which vault it is of. A copy made before build 315 does not say it; it is shown with the words "made before build 315" and the names of its folders. The buttons are **Cancel** and **Restore**; on the Mac, Escape is **Cancel**. **Restore** puts its notes, pictures and sketches back into the vault, over the versions you have now. Before that, what you have now is saved twice: as a backup inside the vault, named "before restore", and as a fresh outside copy that holds your pictures. If these cannot be saved, nothing is restored. Nothing is ever deleted: what you made after the copy stays, and so does the copy. A note that is still coming from iCloud is never written over, and while notes are still coming from iCloud the restore does not start. A file of the copy that is not on this device is not put back and is named; the note in the vault stays as it was. No sync runs during a restore, and a restore does not start during a sync. With no outside copy yet, the question says "There is no outside copy yet." and has only **Cancel**. To undo a restore, use **Restore a copy** and choose the one marked "before restore". Before build 315 the outside copy could only be put back by hand, in Finder.

**After a restore, one line stays (since build 316).** Under the button **Restore from the outside copy…** one line says what the last restore did, for example **Restored 15 notes from 2026-11-13 08:57**. The day and time are the copy's. With pictures or other files too it says "Restored 15 notes and 4 other files from 2026-11-13 08:57"; if some files could not be written, it says how many. The line is still there after you close **Settings** and after you quit PARAGON, until the next restore. It is kept on each device by itself. While a restore runs, the same place says **Restoring…**, and so do the sync line and the sync ring. Before build 316 there was only a short message that went away after a few seconds, and it counted files, not notes.

**One folder per vault (since build 316).** Inside the folder **PARAGON Backups**, each vault has its own folder. Its name is the vault's name and the vault's identity (36 letters and numbers), for example "Notes 6F1C…". New outside copies go there. Clearing out old copies only touches copies that are surely this vault's own; a copy with no mark, and a copy of another vault, is never cleared out. Copies made by earlier builds stay where they are, straight in **PARAGON Backups**; they are still listed under **Restore from the outside copy…** and can still be restored. Nothing is moved. Before build 316 all copies of all vaults were in the one folder, and 2 vaults there could clear out each other's older copies.

**One vault, one identity (since build 316).** If the iPhone and the Mac each gave the vault an identity before iCloud had brought the first one across, both now keep the older one. The other one stays known as an older name of the same vault, so copies marked with it are still offered for a restore.

**Backups and the copy to PARAGON's own folder (since build 319).** Before PARAGON copies your notes to its own folder, or back, it makes an outside copy in the place of the second copy and checks it: every file in the copy must be the same as in the vault, nothing may be left out, and the number of notes must be the same. If the check fails, nothing is copied. The backup copy is listed under **Restore from the outside copy…** like the others. The files the copy writes for itself (`.ams-para/move/`, **PARAGON has moved these notes.txt**, and `.ams-para/Set aside by a move/`) are not part of any backup, inside or outside the vault, and a restore never writes them. The backups inside the vault and the deleted notes are copied with the vault. The outside copies stay in the same folder as before, because the vault keeps its identity.

Time Machine is a good third net on the Mac.

## Safety

Since build 326, the top of **Settings** (iPhone, iPad and Mac) is **Safety**. It answers one question: are my notes safe? It only looks. Nothing on it changes anything.

One line says it:
- **Everything is safe**, with a green tick, when nothing needs a look.
- **N things to look at**, in amber, for example "2 things to look at", when something does.

A line that needs a look is shown straight away, in amber, with a small amber badge with **!** in front of it (since build 352; before, an amber dot). Under each line that needs a look, **How to fix it** lists the steps (since build 378); on the Conflict copies line the button `settings.safety.showFolder` opens the notes folder (since build 378). Press **Details** to see one line each for all five things; the lines that are fine carry a green tick. On the iPhone **Safety** sits straight under **Help**.

- **Devices.** Every device that uses these notes, with its PARAGON build number and the day it was last seen. This device is marked "this device". When every device runs the same build it says, for example, **All 3 devices run PARAGON 326**. When one is behind it says which, for example **iPad mini runs PARAGON 325, the newest here is 326. Update iPad mini in TestFlight.**, in amber. When the device in your hand is the one behind, it says **This device runs PARAGON 325, iPhone 17 Pro runs 326. Update this device in TestFlight.** A device that has not been seen for 60 days is not counted, so an old phone you stopped using does not keep the line amber.
- **Copies inside the notes folder.** When the newest was made. Amber when there is none, or when the newest is older than 2 days.
- **The second copy outside the notes folder.** When it was last made (see **Backups**). Amber when it was never made, or when it is older than 2 days.
- **Conflict copies.** **No conflict copies**, or how many there are and their names. A conflict copy is a note named like "Meeting (conflict 2026-11-16 0752)", made when two devices changed a note at the same time. It also counts a doubled file that iCloud makes, such as "Inbox 2" when "Inbox" also exists. A note that only ends in a number, such as "Chapter 2" with no "Chapter" beside it, is an ordinary note and is not counted. Amber when there is any.
- **Reminders sync.** When it last ran since PARAGON was opened. Amber when the last sync reported conflicts (see **Reminders sync**).

**Why different builds matter.** A device on an older PARAGON can rewrite a task line and drop the parts that only the newer build knows. This happened with the new repeat rules in build 316. So when the devices run different builds, Safety says so and names the device to update. Update it in TestFlight. Until it is updated, avoid changing tasks on the old device.

**The amber badge.** When Safety has something to look at, a small amber badge with a white **!** sits on the Settings gear (on the iPhone and the iPad; before build 352, a plain amber dot). The Mac has no gear on screen, so there one small amber line, with the same badge in front, for example **Safety: 1 thing to look at**, shows at the foot of the sidebar; a click opens Settings. When all is safe neither is there. The lines are looked at again when Settings opens, after a sync, after a copy is made, and otherwise at most every five minutes.

**Settings search and tiles (since build 393).**
- **Search settings.** Settings opens with a field, **Search settings**. While it is empty, 14 equal coloured tiles show: **Safety**, **Notes folder**, **Tasks**, **Reminders sync**, **Backups**, **Calendar**, **Reminders**, **Quick capture**, **Voice**, **Siri**, **Places**, **Review rhythm**, **Help**, **About**. On the iPhone and iPad **Health** is the 15th. A press scrolls to that block.
- **Typing.** Only the blocks that hold every typed word stay (capitals and accents ignored). With none: "No setting with these words."
- **Show Work.** **Settings › Notes folder** has a switch **Show Work**, with the grey line "Work is a part of its own, kept apart on purpose: its notes stay out of Today, the Map, search and Reminders. Off, only its row is hidden; no note is touched." On shows the Work row (it does not jump to Work); off hides only the row. The long presses stay. The switch is greyed while no notes folder is open.

## Exact safety rules (build 307)

The precise rules behind the sync and the backups, for reference.

- **Mass-change brake.** Counted per sync: open tasks that would be cancelled plus open reminders that would be deleted. The brake stops the sync when the count is more than 5, or when it is more than one third of the tasks in one list that has 3 or more tasks. Nothing is changed before you answer. Buttons: **Do it** (the sync runs as planned) and **Cancel** (nothing changes). The timed automatic sync never runs a mass change; it waits for **Sync now**. A list that cannot be loaded counts as "not known", never as "all deleted".
- **Following a reminder.** A task is cancelled only when its reminder is found in no list. First the reminder is looked up by its own identity, then by its PARAGON mark across all lists. If found in another list, the task follows it.
- **Backup tiers.** The newest copy of all; the 5 newest before-sync copies; every other copy of today and yesterday; 1 per day for 14 days; 1 per week for 2 months (61 days). The day's and the week's copy is one that is not a before-sync copy when there is one. Clearing runs after a new copy or a restore, never on the copy being restored.
- **Restore.** The restored backup is protected until the restore is done. The result says how many notes were written; zero is reported as "nothing was put back".
- **Background copies.** The copy before a sync and **Back up now** run in the background. The sync starts when the copy is finished. The copy before a rename is still made in the foreground.
- **Sync memory.** Missing: the first sync takes over ticks and edits from Reminders (no note-wins on that first run). Unreadable: the sync stops with a message. The device identity is stored in two places.
- **Deleting a note with open reminders.** One question, **Remove reminders** or **Keep reminders**. Reminders that are already done always stay. Links are dropped either way, so no "missing or unreadable" warning is repeated. **Put back** links them again by their PARAGON mark.
- **Test copy of the Mac app.** Own name and own storage. Test mode refuses to run, and never erases settings, where a real notes folder is remembered.

## Exact safety rules (build 308)

The precise rules added in safety round 2, for reference.

- **Typing while the other device changes the note.** The editor remembers the version its text started from. On saving, if the note on disk is no longer that version, PARAGON compares the start, your text and the other text line by line. Changes to different lines, also neighbouring ones: both are kept in the note, with no message. Changes to the same line: your text is saved beside the note as "… (conflict date time).md", the note shows the other version, and a message says so. The sync's hidden mark on a task is not counted as a change to its line. A second copy in the same minute gets " 2" after the time; no copy is written over another. A "(conflict …)" copy is left out of the Reminders sync while it has that name. Nothing is ever written over a newer file.
- **Task code rule (build 342).** The code of a task without one is `"t"` plus 6 lowercase hex digits: the FNV-1a 64-bit hash (offset 0xcbf29ce484222325, prime 0x100000001b3) of the UTF-8 bytes of a key, lower 24 bits. The key is the note's relative path, a line break ("\n"), and the reminder's title: for a task found in a note, the task's title as it is made into a reminder; for a reminder that comes in new, the reminder's title. If that code is already taken in the note (or in the same run), the key gets "\n#1" added and the code is worked out again, then "\n#2", and so on until a free one is found. The function is `TaskItem.steadyID(for:avoiding:)` in `Core/Sources/ParagonCore/Markdown/TaskParser.swift`. A note version that is identical to the one on disk (also a parked iCloud version) is never reported as a conflict and no copy is written.
- **Versions parked by iCloud.** Looked for after each re-read, for the notes that changed, and every 10 minutes for all notes. Each parked version is saved beside its note as "… (conflict date time).md", then marked as dealt with in iCloud, and you are told which notes are affected. A parked version that is the same as the note makes no copy. PARAGON does not merge or delete these for you. Build 426: the two are put together into the one note first; the copy is made only in doubt.
- **Twin reminders.** Two reminders with the same PARAGON mark: the older one is kept, the twin is removed, a tick on the twin moves to the one kept, and the report says so. A twin with a different title is not removed. A task that arrived from another device, with no reminder for it anywhere, gets no new reminder in the sync it arrives in; it gets one in the next sync if none has turned up by then.
- **Reminders lists.** A linked list is found by its own identity first; its name is only used the first time. Of two lists with one name, the linked one is used and the other left alone. A list holding reminders PARAGON did not make is joined to a new note of the same name only after **Do it** in the alert **Sync stopped to ask you**; **Cancel** changes nothing. Not asked for empty lists, the Inbox and daily lists, lists named in `reminders-list:`, and lists already linked.
- **Outside backup.** A second copy outside the vault folder: on this device's own storage, or in a folder you choose (never one inside the vault). Made once a day after the daily copy and with **Back up now**, and at once when none has ever been made, with notes, settings, pictures and sketches, thinned out by the same rules as the copies inside the vault. The Settings section **Second copy, outside your notes folder** shows where it is kept and when it was last made. If the chosen folder cannot be reached, the copy is kept on this device and the section says so. A failed outside copy never stops the backup inside the vault. No restore from it inside the app in build 308; since build 315 there is one (see **Exact details (build 315)**).
- **Choosing a folder.** Looked at first, nothing written before you agree. An existing vault is opened with **Open it**, its note count shown; any other folder is set up only after **Set it up here**. A folder iCloud is still listing is waited for, not called empty. Starting the app and **Open … again** open directly.
- **Re-reading the vault.** Only notes whose file changed are read again. The check every 10 seconds, coming to the front and iCloud's notices read in the background. Task counts for the sidebar are worked out once per change of a note and kept.
- **File names.** A very long title gets a file name shortened to at most 180 bytes; the full title stays in the note's `title:` line and links find the note by it. Shortened names that would be the same get " 2", " 3". A rename that only changes capitals is allowed.
- **Sync and screen.** Each has its own access to the vault folder.
- **Very large notes.** While you type, only the lines you changed are restyled; the whole note is restyled 0.4 seconds after your last key.

## Exact details (build 315)

The precise rules and names behind round 8 of the premium review, for reference. The words in `code letters` are names in the app's code, in its files and in its tests. You do not need them to use PARAGON.

- **Keep them apart: the rule.** `ListsKeptApart` and `KeptApartList { id, name, device }` in `Core/Sources/ParagonCore/Sync/ListsKeptApart.swift`. `device` is the device that made the choice. A list is kept apart when one of its own identities in Reminders is remembered. On another device than `device` the name also decides, when the remembered identity belongs to no list there (the same list can have another identity on the other device). On `device` itself only the identity counts. `droppingDeleted(deviceID:deviceListIDs:from:)` forgets this device's entries whose list is gone; `AppModel.forgetDeletedListsKeptApart` calls it after each finished sync, and never when Reminders gave no lists. `adding(id:name:device:to:)` never stores an identity twice and sorts by name; `removing(_:from:)` forgets one.
- **Keep them apart: where it is kept.** `VaultConfig.listsKeptApart`, the key `listsKeptApart` in `.ams-para/config.json` in the vault, beside `conflictPolicy`, `syncAreas` and `createMissingLists`. Both devices share it through the vault. An older file without the key reads as "no list kept apart". The file is read again when iCloud reports a change (`cloudFilesChanged`), at the start of each sync, and just before **Keep them apart** and **Connect again** (`Vault.reloadConfigIfChanged()`). Any other settings change takes `listsKeptApart` from the file as it is at that moment, so one device cannot erase a choice made on the other.
- **Keep them apart: in the sync.** `SyncEngine.sync`, step 2b-3. After the checks for "is this list ours", a list that is kept apart takes its note out of that sync whole: no link to a list, nothing written, no reminders made, none taken in, whatever the list holds, also when it is empty now. The order matters: a list that is already linked (by its remembered identity, by earlier links, or by a reminder with one of the note's marks) stays linked. `MassChangeSummary.ListJoin` has a new field `listID`. The timed, quiet sync never shows the question, as before.
- **Keep them apart: on screen.** `AppModel.keepApart(_:)` and `AppModel.connectAgain(_:)` in `SyncSafetyDialogs.swift`. The button is shown only when the question is about joining a list. After the press: the message "The list “X” is kept apart" (or "2 lists are kept apart"), then `syncNow()` again, without a yes to any mass change. Identifiers: `sync.mass.keepApart` (beside `sync.mass.doIt` and `sync.mass.cancel`), `settings.keptApart`, `settings.keptApart.connect.<list name>`. Test: `RoundEightATests.testAListKeptApartIsNeverJoinedAndNeverAskedAbout`.
- **Restore from the outside copy: the order.** `Vault.restoreOutsideCopy(_:in:now:)` in `VaultBackup.swift`. (1) A backup inside the vault, named "before restore". (2) A new outside copy in the folder `PARAGON Backups`, named "before restore"; none is made when the newest outside copy already equals the vault. If (1) or (2) fails, the restore stops before any file is written. (3) Every file of the copy is copied back, except `signature.txt`, `skipped.txt` and `paragon-copy-of.json`. Each file is first copied beside its place under a name starting `.paragon-restore-`, and only the finished copy takes the place (`Vault.putBack`, `replaceItemAt`); the vault file is never removed first. A file of the copy that is not on this device (`CloudFiles.presence == .away`, or `CloudFiles.isDataless` for Dropbox) counts as failed before anything is touched. The same holds for a restore of a backup inside the vault. A picture the vault already holds unchanged (same size and date) is skipped and not counted. A file that is still an iCloud placeholder, in the copy or in the vault, is never written over and is named in the result. Outside copies are not cleared out by a restore.
- **Restore from the outside copy: whose copy.** The vault has a lasting identity in `.ams-para/vault-id.txt`, made with the first outside copy of build 315 (`Vault.identity(creating:)`). Each new outside copy holds `paragon-copy-of.json` with that identity and the vault folder's name. `Vault.outsideCopiesForRestore(in:)` returns the copies with this vault's identity and the copies with no such file (`OutsideCopy.unmarkedFolders` then holds their top folder names). A copy with another vault's identity, or with a mark that cannot be read, is never offered. Tests: `RoundEightATests.testOnlyThisVaultsOutsideCopiesAreOfferedForRestore`, `testAFileThatCannotBeCopiedLeavesTheVaultFileUnchanged`.
- **Restore from the outside copy: on screen.** `AppModel.lookAtOutsideCopy()`, `cancelOutsideRestore()`, `restoreOutsideCopy()`; `chooseOutsideCopy(_:)`; the state is `OutsideRestoreChoice` with `.looking`, `.none`, `.copies` and `.restoring`, the vault's name and the chosen copy. The copies come from the place in use (the folder you chose, else this device), newest first, the newest chosen. The list is shown with more than 1 copy, or when a copy has no mark; it is at most 150 points high and scrolls. Looking and restoring run in the background. A restore is refused while a sync runs, and holds `isSyncing` until it ends, also when it fails, so no sync or re-read starts meanwhile. Refused, with the usual message, while notes are still coming from iCloud. The sheet is `OutsideRestoreView` in `SettingsView.swift`: 420 points wide on the Mac, 340 points high on the iPhone (half or full height when the list is shown). Identifiers: `settings.outsideBackup.restore`, `outsideRestore.sheet`, `outsideRestore.headline`, `outsideRestore.cancel`, `outsideRestore.confirm`, `outsideRestore.copy.<n>` (rows, from 0). Test: `RoundEightATests.testRestoringTheOutsideCopyPutsNotesAndPicturesBackAndSavesTheVaultFirst`. In the screen tests the place is a throwaway folder, so real copies are never read.
- **The version.** **Settings › About**, first row, `LabeledContent("Version", value: AppVersion.text)`, identifier `settings.about.version`. The foot of the sidebar (`sidebar.version`) and the foot of **Browse** are unchanged. Test: `RoundEightATests.testTheBuildNumberIsTheNewestWhatsNewEntry` reads `BuildStamp.number` in `App/Paragon/AppModel.swift` and the first "## Build N" heading of `Docs/VersionHistory.md`. The two must be the same number, and the file must contain "1.0 (N)".
- **What's new: the name.** `HelpView.Page.title` is "What's new" for `.versionHistory`. Its stored value stays "Version history", because an open Help window is remembered by it. The file is still `Docs/VersionHistory.md`; `HelpDocument(fileName:title:)` shows the title **What's new** in place of the file's first heading. Mac **Settings › Help** uses `HelpWindowButton(page:label:)`. The item in the Help menu is **What's New**. Identifiers: `settings.howItWorks` (now on the Mac too) and `settings.whatsNew`.
- **Review done.** `WeeklyReviewDone` in `Core/Sources/ParagonCore/Vault/WeeklyReviewDone.swift`. The key `review-done`, with a day like 2026-11-13, in the settings block of the weekly note of the week the button was pressed in. `NoteIndex.lastWeeklyReview()` is the newest such day over all weekly notes. `isLate(last:today:)` is true only when there is a last day and it is more than 7 days ago (`lateAfterDays = 7`); no day at all is never late; a day in the future counts as 0 days. `lateLine` gives "Last weekly review: N days ago". `AppModel.markWeeklyReviewDone()` makes the weekly note if it is missing and does nothing when the day is already today. Identifiers: `review.done`, `review.done.last`, `today.reviewLate`. Tests: `WeeklyReviewDoneTests` (2), and the screen test `testTheReviewEndsWithReviewDone`.
- **Weekly review reminder.** `DayReminder.weeklyReview`. Notification names `paragon.weeklyReview` and, for **Try it now**, `paragon.weeklyReview.test`. Kept on each device by itself, under `weeklyReviewReminderOn` (off at first), `weeklyReviewReminderMinutes` (1020, which is 17:00) and `weeklyReviewReminderWeekday` (1 to 7, where 1 is Sunday; 1 at first). One notification that repeats each week, on that weekday, hour and minute. Its title is "Weekly review"; its text is "Time to walk through the week: the Inbox, what is overdue, your projects and areas." A press opens the **Weekly review** as a place, not as a sheet; a sheet that is open is left alone. Identifiers: `settings.weeklyReviewReminder`, `settings.weeklyReviewReminder.day`, `settings.weeklyReviewReminder.test`.
- **Empty screens.** `EmptyStateView` has `hint` (label size, soft grey, identifier `empty.hint`, not shown on a warning page) and `actionIdentifier` (`empty.action` when none is given). `AppModel.capturePreset` holds the words **Quick capture** opens with; it is read once, then cleared. Button identifiers: `waiting.empty.start`, `inbox.empty.capture`, `actions.empty.capture`, `map.empty.new`, `calendar.empty.today`, `calendar.empty.startNote`, `templates.empty.new`; the others use `empty.action`.
- **The date window with At.** **Quick capture** uses `DateTimeChoiceView`; **Set** calls `CaptureReading.line(_:dated:at:)`, which changes a date mark `>YYYY-MM-DD` or `>YYYY-MM-DDTHH:MM` that is already on the line, or adds one at the end. **Close the day › Day…** opens on the task's own time: the same time moves the task as before, a changed time sets date and time together. Still a date only: a project's deadline, a goal's target date, the day something ended, and the **Target** chip in **New**. Identifiers are the window's own: `date.field`, `date.time`, `date.time.09:00` and the other quick times, `date.time.clear`, `date.set`, `date.cancel`. Test: `CaptureReadingTests.testTheDateWindowWritesDateAndTimeAndReplacesAnOlderDate`.
- **Widget links.** On the scheme `amspara`, with no host: `amspara:///list/today`, `amspara:///list/overdue`, `amspara:///list/inbox`, `amspara:///list/review`. A line that opens a note keeps `amspara://<note title>`, unchanged since build 174. `WidgetList`, `WidgetSnapshot.link(toList:)`, `WidgetSnapshot.list(for:)` and `WidgetSnapshot.firstWaitingList` (order: due today, overdue, Inbox, for a look; all zero gives **Today**) are in `Core/Sources/ParagonCore/Vault/WidgetSnapshot.swift`. On the medium and large sizes each line is its own link; the small sizes have one link for the whole widget. `AppModel.handle(url:)` looks for a list link after the link to **Plan** and before the capture link: today and overdue open **Today**, inbox the **Inbox**, review the **Weekly review**. With no vault open, nothing happens. The file the widgets read is unchanged, so an old widget beside a new app still works.
- **iPhone: opening a section.** `openSection` chooses the tab that owns the section (**Today**, **Plan**, **Actions**, **Inbox**) and puts that tab back on its first screen. Every other section is pushed on **Browse**, as before. A request made before the tabs are on screen (the app started by a widget) is answered when they appear.
- **Find in a note.** Mac: **Edit** menu, **Find in Note** ⌘F, **Find Next** ⌘G, **Find Previous** ⇧⌘G, all off while no note is open; Apple's find bar on the note's text (`usesFindBar`, searching as you type); `NoteFind.run(.show/.next/.previous)`. iPhone: Apple's find bar on the text (`isFindInteractionEnabled`), without replace; menu item `note.find` in the **…** menu `note.more`. `AppModel.findInNoteRequests` carries ⌘F from the menu to the open note. The change from **Read** to **Edit** is the stored `editorMode`, so the note stays in **Edit**.
- **Go menu keys.** `SidebarGroups.numbered`: **Inbox**, **Today**, **Plan**, **Actions**, **Aspirations**, **Projects**, **Weekly review**, on ⌘1 to ⌘7.
- **The capture key.** `CaptureHotKey` (`off`, `controlOptionSpace`, `controlShiftSpace`, `controlOptionCommandSpace`), kept on each Mac under `captureHotKey`; missing or not known means off. Not in the vault. `App/Paragon/CaptureKey.swift`, Mac only: the key is claimed at launch only when it is not off, and again on every change in **Settings**. The panel floats, does not bring PARAGON to the front, is 380 points wide and centred, and closes 1.2 seconds after a save, on Escape, or on the key again. Since build 390 `CaptureKey.toggle()` opens it with `QuickCaptureView(listenAtOnce: true)`, which gives `DictateChip(startAtOnce: true)` (`App/Paragon/Views/CaptureExtras.swift`), so listening starts with the panel; the tray and Shift-Command-N do not pass it. Identifiers: `settings.captureKey`, and `settings.captureKey.refused` for the line shown when macOS did not give the key.
- **Share.** Menu `note.share` with `note.share.pdf`, `note.share.text`, `note.share.file` and, on the Mac, `note.showInFinder`. `NoteShare.fileName(title:ext:)` turns `/`, `:` and `\` into `-`, and an empty name into "Note". `NoteShare.plainText(of:)` leaves out the settings block and the hidden task marks. The copy is written to the temporary folder `PARAGON share`, as `<Title>.pdf`, `<Title>.txt` or the note's own file name. What you typed and did not save yet is saved first. The PDF is A4 (595 × 842 points) with margins of 48 points, always light; the note's name is on top unless the note starts with it as a heading; a page break falls between blocks. **Show in Finder** selects the real file in the vault. Tests: `Round8CTests` (4), and the Mac screen test `testAnOpenNoteOffersShare`.

## Exact details (build 316)

- **After the designer's look (build 316).** Task row facts: 5 points between a mark and its words, 12 points between facts, 2 points between the two fact lines; whole facts wrap, only the project's name shortens; about 88 points with two fact lines, 68 with one. A task's date window on the iPhone: 730 points on all pages, Apple's segmented control **Date · Deadline · Repeat**, **Save** on all pages, **Remove deadline**, the colour of the task's note. Choices 32 points tall with 15-point words. **Every…**: number 1 to 999 with a stepper, unit menu (day, week, month, year), switch **Count from the day I finish it** (`RepeatEvery` in Core). The six quick repeat choices are in the task menu under **Repeat**, not in the window. The deadline's mark: a red pennant on a pole on a finish line (24-point grid, 1.9 stroke, round ends, no fill). Date chip under a field: 28 points tall, x 10 points in a 28 by 28 touch area, the screen's colour. Main buttons never pale: **Save** on the New sheet says "Give it a name first."; a date that cannot be read says "Write the date as 2031-12-01." Inbox keyboard: Return on the empty field, a drag of the list or a press on a line closes it. Calendar › Day: **Create the daily note** and **Open the daily note** open the note on the iPhone. Tests: `RoundNinePolishTests`.

The precise rules and names behind round 9 of the premium review, for reference. The words in `code letters` are names in the app's code, in its files and in its tests. You do not need them to use PARAGON.

**Task dates**

- **A date in plain words: the rule.** `PlainDate` in `Core/Sources/ParagonCore/Markdown/PlainDate.swift`: `PlainDate.read(_:today:calendar:)` finds the first date in a line; `PlainDate.line(_:understoodOn:ignoring:)` gives the line as it is saved, with the words replaced by the mark `>YYYY-MM-DD` or `>YYYY-MM-DDTHH:MM`. English words only, capitals or small letters. Weeks start on Monday. Only the first date in a line is read.
- **A date in plain words: what is read.** `today`, `tomorrow`, `day after tomorrow` (also with "the" in front). A weekday with `on`, `by`, `due` or `this` in front, or alone as the last words of the line: the next such day after today, never today itself. `next Friday`: the Friday of the week after this one (on Friday 2026-11-13 both "Friday" and "next Friday" give 2026-11-20; on a Monday "Friday" is this week's and "next Friday" is next week's). Short weekday names (mon, tue, tues, wed, thu, thur, thurs, fri, sat, sun) only with on, by, due, this or next in front, or with a time after. `in 3 days`, `in two weeks`, `in a month`, `in 2 years`: a number from 1 to 999, or a, an, one to twelve. `next week`: its Monday. `next month`: its first day. `13 Dec`, `13th December`, `Dec 13`, `December 13th, 2026`: without a year, the next time that day comes, and today counts. `2026-12-13` written without the `>`. The words "on", "by" and "due" in front of a date belong to it and leave the title with it.
- **A date in plain words: the time.** A time may follow the date: `14:00`, `14.00`, `9:30 am`, `2pm`, `2 pm`, `noon`, `at 14`, `at 14:00`.
- **A date in plain words: fixes after the review (build 316).** A bare "at 1" to "at 6" is 13:00 to 18:00. A dot time (`14.00`) counts only when no word follows. A time that does not exist (45.00, 25:00) keeps the day without a time and leaves the number in the text. Dates inside `@deadline(…)`, `@since(…)`, `@done(…)` and `@repeat(…)` are never read as the task's date.
- **Repeats and deadlines beside a build 315 device (build 316).** A task with one of the new repeats gets its `^id` in the same write, so build 315's id pass does not rewrite the line. A `@repeat(…)` value PARAGON cannot read is kept word for word (`TaskItem.unreadRepeat`) until you choose a repeat or **Does not repeat**. A `@deadline(…)` already in a reminder's title is kept there (refreshed to the task's deadline) and is never shown in the task title; PARAGON never adds the mark to a reminder title that has none. Tests: `Round9FixTests`.
- **A date in plain words: never guessed.** A line that already has a `>` date mark: the mark wins and no words are read. A weekday alone in the middle of a sentence ("Prepare Friday meeting"): a weekday alone counts only as the last words of the line; a tag, `!`, `~45m`, `@repeat(…)` and one full stop may follow it. A short weekday alone ("Enjoy the sun"). A time without a day ("Call at 14:00"). Words in quotation marks, in a link, in `[[a note link]]`, in a web address or in `code`. "tomorrow's" and "today's". A day that does not exist (31 Feb). Number dates such as 13/12.
- **A date in plain words: on screen.** In **Quick capture** the date chip is the one that was there before (`capture.dueChip`); it shows the time since build 316 and gets the **x** (`readChip.remove`) only while the date comes from words. Under **Capture something…** in the **Inbox** and under **Add a task…** in a note it is `PlainDateChip` (`plainDate.chip`), shown only while date words are in the field. The chip's words are `PlainDateChip.title`: "Due today", "Due tomorrow", "Was due yesterday", else "Due " and the weekday and date; a time is added after it. The **x** remembers the words taken away; they stay plain text only while those very words are in the field. With **A note** chosen in **Quick capture** nothing is read. **Date…** first writes words already read as their mark, so the picked date replaces them. Not read: the **+** in **Add an action for today** (while you pick on **Today**), the share sheet, the link `amspara://capture`, and lines typed in a note's text. The **ⓘ** lists show "tomorrow 14:00 — a date in words" and "next Friday — also: in 3 days, 13 Dec". Tests: `TaskDatesRound9Tests`.
- **Deadline: in the file.** `@deadline(YYYY-MM-DD)` on the task's line, for example `- [ ] Send the form >2026-11-17 @deadline(2026-11-20) ^t3fa2c1`. It is written after the date, `@repeat(…)` and `@since(…)`, and before `@done(…)` and the `^t` mark. A day only, no time of day. `TaskItem.deadline`, `TaskParser.deadlineRegex`; the editor dims it like the other marks.
- **Deadline: the words.** `TaskDeadline.words(until:from:)`: "N days left", "1 day left", "Due today", "1 day late", "N days late". `TaskDeadline.isPressing`: true on the deadline's day and after it; the words and the pennant are then `Theme.late` (orange since build 424; before, red, and the pennant red always). A finished task: a grey flag and the date. The row view is `DeadlineLabel`, on task rows (`TaskRow`), on **Inbox** lines and on the Inbox's chosen line. A task with a deadline does not draw its date in red when the date has passed.
- **Deadline: setting it.** Task menu **Deadline**: **Pick a date…** (opens the date window on its **Deadline** page), **In a week** (today and 7 days), **Remove deadline** (only when there is one). The date window `TaskDateWindow` has 3 pages, `TaskWindowTab`: **Date**, **Deadline**, **Repeat**; identifiers `task.window.date`, `task.window.deadline`, `task.window.repeat`. It opens on **Date** unless the menu asked for another page. The **Deadline** page has no **At** line; **Set** writes, **No deadline** clears (shown only when there is one), **Cancel** changes nothing. Its grey line says: "The day it must be finished by. It stays where it is when you move the task to another day." `AppModel.setTaskDeadline(_:_:)`.
- **Deadline: with a repeat.** `TaskItem.nextOccurrence`: the next task keeps the number of days between date and deadline (never less than 0). A task with a deadline and no date gets the next deadline and still no date.
- **Deadline: Reminders and older builds.** The deadline is not sent to Apple Reminders, like the task's length `~45m`. The sync's comparison of the two sides leaves it out, so setting or clearing it starts no sync. `@deadline(2026-12-01)` typed into a reminder's title is read as a deadline when it comes back. Build 315 and older do not know the mark and leave it in the task's words, so it shows as text in the title and in the reminder's title; it is not lost. **Overdue** on **Today**, the **Weekly review** and the widgets go by the task's date.
- **Repeat: in the file.** One word in `@repeat(…)`. As before: `daily`, `weekly`, `monthly`, `yearly`, `2w`, `3m`, `10d`, `every 2 weeks`. New in build 316: `mon,wed,fri` (any of mon tue wed thu fri sat sun, in week order; full names are read too); `weekdays` for Monday to Friday (`workdays` is read too); all 7 days are written as `daily`; `monthend` (`month-end`, `eom` and `last day of month` are read too); and `10d after done`, `weekly after done`: any every-N rule followed by ` after done`.
- **Repeat: the next date.** `RepeatRule.next(after:)`. Chosen weekdays: the next chosen weekday after the task's date, and after the day it was ticked when that is later. Last day of the month: the last day of the task's month when its date is before it, else the last day of the next month. After done: counted from the day the task was ticked, whatever date it had. Chosen weekdays and the last day of the month cannot be joined with "after done". Ticking in Apple Reminders uses the same rule.
- **Repeat: the words on a row.** `RepeatRule.label`: "Every Mon, Wed, Fri", "Every working day", "Last day of the month", "10 days after it is done".
- **Repeat: on screen.** Task menu **Repeat**: the 6 quick choices, then **On weekdays…** (it shows the chosen days when there are some, like "Every Mon, Wed, Fri…"), **Last day of the month**, **Other…** (it shows the rule's own words when it is none of the 6, like "Every 10 days…"), and **Count from the day I finish it** for the every-N rules only. A quick choice keeps **Count from the day I finish it** as it was. The **Repeat** page is `RepeatChoiceView`: **Does not repeat**, **Every…**, **On weekdays**, **Last day of the month**; at least 1 weekday stays chosen; 300 points wide on the Mac. Identifiers: `repeat.kind.*`, `repeat.day.1` to `repeat.day.7`, `repeat.count`, `repeat.afterDone`, `repeat.save`, `repeat.cancel`.
- **Repeat: older builds.** The old values read and write exactly as before (tested). A build before 316 does not know `mon,wed,fri`, `weekdays`, `monthend` or `… after done`. When such a build writes the task's line again (a tick, a move), it leaves the repeat out. Use the new repeats only when both devices have build 316.

**Backups**

- **The restore line.** `RestoreResult.line(stamp:)` in `Core/Sources/ParagonCore/Vault/VaultBackup.swift`; `stamp` is the copy's day and time. "Restored N notes from STAMP". With other files (pictures, settings): "Restored 15 notes and 4 other files from STAMP". No notes: "Restored 3 files from STAMP". Some not written: "Restored 2 of 3 files from STAMP. 1 could not be written." Nothing: "Nothing was put back from STAMP. Your notes are as they were." The restore failed before anything was written: "The copy of STAMP was not restored. Nothing was changed." `RestoreResult.notes` counts the written files that end in `.md`. Kept on each device under `lastOutsideRestoreLine` and `lastOutsideRestoreVault` (the vault folder's path; the line is shown only for that vault). Identifiers: `settings.outsideBackup.restored`, `settings.outsideBackup.restoring`. Test: `RoundNineCTests.testTheRestoreLineNamesNotesAndTheCopysDay`.
- **Restoring….** `AppModel.isRestoring` is true from the yes in the restore sheet until the restore has ended, also when it failed. The sync ring's short word is "Restoring"; the sync line, the Mac menu bar item's first line and the button in **Settings › Reminders sync** say "Restoring…".
- **One folder per vault.** Inside `PARAGON Backups`, a sub-folder named `<vault folder name> <identity>` (`Vault.outsideSubfolderName(for:)`). A folder belongs to a vault when its name is the identity, or ends in a space and the identity, so a renamed vault keeps its folder. Only an identity shaped like PARAGON's own (36 letters and numbers, a UUID) gets a sub-folder. `VaultBackup.subfolder` is empty for a copy inside the vault and for a copy in the old place. Read (`Vault.outsideCopies(in:)`): every copy straight in `PARAGON Backups` (the old place) and the copies in this vault's own sub-folders, one per identity the vault has had. Another vault's sub-folder is never opened.
- **Offered for a restore.** As in build 315: copies marked as this vault's, now also with an older identity of it, and copies with no mark (shown with their top folders). A copy marked as another vault's is never offered.
- **Clearing out.** `Vault.pruneOutsideCopies(in:now:protecting:)` runs the tiers of build 307 over this vault's own marked copies only: copies whose `paragon-copy-of.json` can be read on this device and names one of this vault's identities, in the sub-folders and in the old place. Never cleared out: a copy with no mark, a copy of another vault, a copy whose mark is not on this device, and anything else in the folder. "Nothing changed since the last copy" compares with the newest copy that is surely this vault's. A vault whose identity cannot be read or written at that moment still gets its copy: in the old place, with no mark, and nothing is cleared out that time. A device on build 315 does not see the sub-folders, so it cannot clear them out; it still clears out the old place as before. Test: `RoundNineCTests.testTwoVaultsInOneFolderNeverThinOutEachOthersCopiesAndOldCopiesStayFindable`.
- **The older identity wins.** `VaultIDs` in `Core/Sources/ParagonCore/Vault/VaultIDs.swift`. The folder `.ams-para/vault-ids` holds one file per identity, named `<yyyyMMdd'T'HHmmss'Z'>~<identity>.txt`, in UTC. The name says everything, so a file still in iCloud counts, and a file iCloud renamed ("… 2.txt") counts too. `VaultIDs.winner(of:)`: the oldest day wins; equal days: the identity that sorts first; an identity noted twice counts with its oldest day. An identity from build 315 has no day and is noted with 2026-11-13 00:00 UTC, the same on every device. `.ams-para/vault-id.txt` stays one line, so build 315 can still read it; it is written again when it holds a younger identity. Identities are noted when an outside copy is made, also the ones in versions of the file that iCloud set aside. While `vault-id.txt` is still in iCloud, no identity is used or made. An identity typed by hand (not a UUID) is kept as it is, with no sub-folder and no file. Limit: an identity lost before build 316 cannot be found again; copies marked with it stay on disk but are not offered. Tests: `RoundNineCTests.testTheOlderIdentityWinsAndTiesGoToTheOneThatSortsFirst`, `testBothDevicesAdoptTheOlderIdentityAndCopiesMarkedWithTheOtherStillCount`, `testAnIdentityFromBuild315IsKeptAndNoted`.

**The weekly review**

- **No weekly review yet.** `WeeklyReviewDone.isNoneYetDue(last:firstUse:today:)`: no review day at all, and the first day of use is 7 or more days ago. With no first day known: never. The first day is kept on each device under `firstUseDay`, a day like 2026-11-13, noted at the first start of build 316: today, or the day of the oldest backup inside the vault when that is earlier. Not shown while notes are still coming from iCloud. The words are `WeeklyReviewDone.noneYetLine`, "No weekly review yet"; identifier `today.reviewNoneYet`. Test: `RoundNineCTests.testNoWeeklyReviewYetShowsAWeekAfterFirstUseAndNeverAfterAReview`.
- **Weekly review reminder.** Unchanged: **On** (the weekday) and **At** (the time), shown while **Remind me to do the weekly review** is on; Sunday 17:00 and off at first.
- **The steps.** On the iPhone the parts of the list use Apple's compact spacing. The tick of a finished step sits at the right end of the heading's line on every device. A heading takes up to 2 lines.

**Capture, focus and find**

- **Record my own key….** `RecordedKey` in `Core/Sources/ParagonCore/Model/RecordedKey.swift`: the key's number, the keys held with it, and the key's name (the letter on your keyboard, or Space, Return, Tab, Delete, Esc, the arrows, F1 to F12). Kept on each Mac under `captureHotKeyOwn`; not in the vault. `CaptureHotKey.custom` is the new choice (`captureHotKey` holds "custom"); `CaptureHotKey.fixedChoices` is **Off** and the 3 fixed keys. The rule `RecordedKey.isAllowed`: ⌘ or ⌃ must be held; ⌥ alone, ⌥⇧ alone and Shift alone do not count. The every-app keys (the ⌘ letters Q, W, H, M, C, V, X, Z, A, S, N, O, P, F, T and comma, ⌘Tab, ⇧⌘Tab, ⌘Space, ⌘Return, ⌘Delete, ⌘Esc, ⇧⌘Z, ⌃C, ⌥⌘Esc) are refused, not warned about (`RecordedKey.refusalLine`). The line for a refused key: "Hold ⌘, ⌃ or ⌥ together with the key. A key by itself would stop you typing it in every app." A warning, and **Save** still works, for: ⌘Space, ⌥⌘Space, ⌃Space, ⌃⌥Space, ⌃⌘Space, ⌘Tab, ⇧⌘Tab, ⌥⌘Esc, ⌥⌘D, ⌃⌘Q, ⌃⌘F, ⇧⌘3, ⇧⌘4, ⇧⌘5, ⌃ with an arrow, ⇧⌘N (PARAGON's own quick capture), and ⌘ with Q, W, H, M, C, V, X, Z, A, S, N, O, P, F, T or comma. The window `RecordKeySheet` is 380 points wide. It reads key presses only while it is open and only inside PARAGON; no permission is needed. While it is open PARAGON lets go of the capture key in use, and takes the chosen one again when the window closes. **Save** with nothing recorded says "Press the keys first." Identifiers: `settings.captureKey.record`, `recordKey.sheet`, `recordKey.keys`, `recordKey.refused`, `recordKey.warning`, `recordKey.cancel`, `recordKey.save`. Test: `RoundNineCTests.testARecordedKeyNeedsAModifierAndWarnsAboutKeysMacOSOwns`.
- **Focus by swipe and on the Mac row.** `TaskRow` in `NoteEditorView.swift`. The swipe from the right has **Tomorrow** first and **Focus** second; a full swipe is **Tomorrow**. The Mac's timer button is shown while the pointer is over the row, only where the time button is not, keeps its place when not seen (the row does not jump), and is hidden while renaming. Both are offered under the same conditions as **Start the clock** in the menu: a timer bar can be seen there, the task is open, and it is not in a Work note (`AppModel.canFocus`). Identifiers: `task.swipeFocus.<title>`, `task.focus.<title>`. **Inbox** lines have neither.
- **Find in note.** iPad: a button in the wide toolbar over a note, after the pencil and before Archive, Share and Delete; identifier `note.find`, the same as the iPhone's menu item. A note in **Read** is turned to **Edit** first, as before. iPhone: while the find bar is up, the top bar has its solid background.

**Widgets**

- **One list.** `App/ParagonWidgets/OneListWidget.swift`, kind `ParagonOneList`, small size only. The choice **List** in **Edit Widget** is **Today**, **Overdue**, **Inbox** or **Review**; **Today** at first. It reads the same shared file as the other widgets; the numbers are due today, overdue, in the Inbox and due for a look. The link is `amspara:///list/today`, `/overdue`, `/inbox` or `/review`, the links of build 315. The words at zero: "Nothing due today", "Nothing overdue", "The Inbox is empty", "Nothing for a look". A zero is grey. The widgets of earlier builds are unchanged.

**Settings and help**

- **Dates in help headings.** `HelpDates.plain(_:)` in Core: "D Month YYYY" with an English month name becomes YYYY-MM-DD; "7-8 September 2026" becomes "2026-09-07 to 2026-09-08"; a heading with no date stays as it is. It is used for every `##` heading of **How it works**, **What's new** and **Words in PARAGON**. Only what is shown changes: the file `Docs/VersionHistory.md` still says "## Build 316 · 13 November 2026". On the iPhone and the iPad the 3 help pages use the small title in the bar.
- **If both changed.** On the iPhone the row in **Settings › Reminders sync** is **If both changed** with **Note wins** and **Reminder wins**. On the Mac and the iPad it is **When both sides changed** with **The note wins** and **The reminder wins**. One setting, `conflictPolicy`.
- **About.** **Version**, then the row **Details**, closed at first. Inside: **Device id**, with the id under it on 1 line in small fixed-width letters (it shrinks to fit, to 60 % at most, and can be copied), and the sentence about the `.ams-para` folder and the task marks `^t…`.
- **The vault's folder.** `VaultPlaceWords` in Core. The name is the last part of the path. The place is "in iCloud Drive" when the path holds "/Mobile Documents/"; "in Dropbox" when it holds "/Dropbox" (capitals or not); else "on this Mac", "on this iPhone" or "on this iPad". The row reads "Name · place". **Show in Finder** is on the Mac only, while a vault is open; it opens Finder with the vault folder chosen. The full path is the row's hover tip.
- **Mac menus.** **File › Search Everywhere** and **Go › Plan** have no dots. With dots, because they open a sheet or a window: **New…**, **Quick Capture…**, **Show me what would change…**, **Last sync report…**, **Sync settings…**.
- **The sync ring's tip (Mac).** "The sync with Apple Reminders. A click opens Sync now and the other choices; ⇧⌘R syncs at once." (Before build 352 it said "Press for Sync now …".) The rest of the tip is unchanged.

**Colours by day**

- **Cards, build 324.** `ShadeRule.tintShare(night:phone:)` is now 0.20 by day on the iPhone (before 0.12 since build 316, 0.07 before that); 0.13 at night and 0.07 by day on the Mac and the iPad are unchanged. **Settings** and **Today** card #E1DCEE on the page #F3F5F8 (before #EDEAF5). You chose option 3 of 12 / 16 / 20 %.
- **Orange words.** `Theme.attention.ink`: #B35300 by day (5.1 to 1 on white, 4.6 to 1 on the page #F3F5F8), #FFA23A at night. Before: #FF9500, 2.2 to 1 on white. Small words in an orange capsule: #9F4B08 (`capsuleWords`, the day colour #D4640A a quarter deeper). Orange icons, the capsule's own fill and orange borders are as before. About 50 places.
- **The band by day.** `ShadeRule.bandDayStart`: the part's day colour, made 5 % deeper at a time until white words read 4.5 to 1. Three change: **Plan** #C05E0C to #B6590B, the blue of the line for now #4B7F9E to #477996, the morning orange #D4640A to #B65609. The other 10 keep their colour. `ShadeRule.bandDayEnd`: the start 18 % deeper, for example **Today** and **Calendar** #6B4EA8 to #58408A, **Inbox** #5E7D12 to #4D660F, **Projects** #2E7D5B to #26664B. White words read 4.7 to 8.0 to 1 at the start and 6.4 to 10.1 to 1 at the end (before: 2.9 to 3.5 to 1 at the far end). The small words on a band are full white (before, white at 85 %). The night band is unchanged.
- **Cards.** `ShadeRule.tintShare(night:phone:)`: 0.13 at night, 0.12 by day on the iPhone, 0.07 by day on the Mac and the iPad. iPhone cards by day: **Settings** and **Today** #EDEAF5 (1.09 to 1 against the page #F3F5F8; before #F5F3F9, 1.01 to 1), **Inbox** #ECEFE3, **Projects** #E6EFEB, **Areas** #F8E8EF, **Resources** #E6EEF6, **Goals** #F2EEE2. Soft grey words on the new card read 5.0 to 1. It holds for list cards and for the tinted panels, such as the facts panel of a note, on the iPhone.
- **The iPhone's fields.** **Add a task…**, **Search for a word** and **Capture something…**: fill #FFFFFF by day and #1E2228 at night; a line of 1 point, #E2E6EB by day and #2E333A at night; corners of 8 points; 10 points of room left and right and 7 above and below. The Mac and the iPad keep Apple's rounded field.

**Lists and screens**

- **Add in the Inbox.** Always full colour. Pressed with an empty field it puts the cursor in the field and adds nothing.
- **Save on the iPhone's sheets.** The filled button in the part's colour; when it cannot act, a pale fill with the word in the part's colour. iPhone and iPad.
- **Daily note on the iPhone.** No title in the top bar. The band says the date. The Mac and the iPad keep the title.
- **Bands and the line under them (iPhone; the Inbox's band went in build 383 and the Plan and Actions bands in build 384, so this holds for the Mac and the iPad).** **Inbox**: the line "… to sort" is not drawn. **Plan**: when the day shown is today, the line under the day's name does not count blocks; it counts events, and is not drawn with no events. On another day it is as before ("3 blocks · 1 event").
- **Plan.** The iPhone's count capsule beside the heading (until build 383, its band) counts the blocks of today's plan, the ones the **Plan** tab draws. Messages at the foot of the iPhone sit 66 points up (16 before; 128 while a focus timer runs, as before). **Not planned yet** leaves out an action that has a block on any day of the week shown: a block's name is the action's plan name, capitals and extra spaces ignored (`NowAndNext.isPlanned`).
- **One note, one tab (iPhone).** Each tab remembers the note on top of its own stack. A tab that comes to the front opens the chosen note only when no other tab is showing it.
- **Lines of text.** **Projects** list, second line: up to 2 lines. **Not planned yet** tiles: the note's name gives way before the action's words. Snippets list: a preview of 3 lines. **Map** box titles: 2 lines. **Calendar** day heading: 1 line, shrinking to 75 %.
- **Map.** The actions under a box share one line, to the first of them. No empty slot between **Arrange** and **Export** on the iPhone. A map smaller than its page starts at the top, centred left to right.
- **Mac Projects.** A group heading of 1 line: 4 points above and below. A name on 2 lines: 8 points.
- **Mac Search.** The area of the tick boxes is as tall as the boxes. While Search is open the sidebar shows a **Search** row under **Look back**, as the chosen row.
- **Small things.** **New** sheet tiles: 5 points left and right of the word; the word shrinks to 65 % at most. Fold arrows: 16 points in **Projects**, 14 points in **Aspirations** and the **Goals** list.
- **The build number.** `BuildStamp.number` is 316; **Settings › About** says 1.0 (316).

## Exact details (build 317)

- **After the designer's look (build 317).** `Marks.byName` has `play.fill`, `pause.fill` and `stop.fill` (the stop square `M7 7h10v10h-10Z`), 16 points in a 28-point round button on the focus bar. **Today's actions**, medium: `WidgetRows.plan(size:count:)` — 1 or 2 tasks with their second row, 3 or 4 tasks with one row each, "and N more" at the right end of the foot; small (3 lines) and large (7 lines, two rows each) as before. The medium and large heading has Today's sun, 15 points. Lock Screen wide shape: `LockGlance.heading` says "3 due, 1 overdue" when both numbers are there; the two task lines are one text step smaller. **Settings › Siri and Shortcuts**: the names are **Add to Inbox**, **Due Today**, **Open Today**, **Start the Day**, **Close the Day**, **Start Focus**; on the iPhone the phrase stands under the action. Tests: `WidgetTickTests`.

The precise rules and names behind build 317, for reference. The words in `code letters` are names in the app's code, in its files and in its tests. You do not need them to use PARAGON.

**Siri and Shortcuts**

- **Where the code is.** `App/Paragon/Intents/`: `ParagonIntents.swift` (the 6 actions), `ParagonShortcuts.swift` (the phrases and tiles), `FocusTaskEntity.swift` (the task list of **Start Focus**), `ShortcutBridge.swift` (how an action reaches the app). What an action says is decided in `Core/Sources/ParagonCore/Vault/ShortcutAnswers.swift`.
- **One model, one writer.** `AppModel.shared` is the one model for the windows and for the actions. An action runs inside the app; the system starts the app in the background when it is not running. Nothing in `App/Paragon/Intents/` opens a file.
- **The actions.** `AddToInboxIntent` ("Add to Inbox"), `DueTodayIntent` ("What Is Due Today?", tile "Due Today"), `OpenTodayIntent` ("Open Today"), `StartTheDayIntent` ("Start the Day"), `CloseTheDayIntent` ("Close the Day"), `StartFocusIntent` ("Start Focus"). The 3 that open PARAGON have `openAppWhenRun` true; the other 3 have it false.
- **The phrases.** 5 for Add to Inbox, 4 for What is due today, 3 each for Open Today, Start the Day and Close the Day, 4 for Start focus: 22 in all, as listed in **Siri and Shortcuts**. Each holds the app's name.
- **The tiles.** `shortcutTileColor` is purple. Apple's symbols: `tray.and.arrow.down`, `checklist`, `sun.max`, `cup.and.saucer.fill`, `moon.fill`, `timer`.
- **Add to Inbox: fields.** **Text** (needed; Siri asks "What do you want to add?") and **Day** (a date, may be empty).
- **Add to Inbox: the line.** `ShortcutCapture.item(text:day:)`: line breaks become spaces, spaces are collapsed. Empty words: nothing is written and Siri asks again. **Day** adds `>YYYY-MM-DD` only when the words carry no date; a typed date wins. The target is always the Inbox, as a task (`- [ ] …`).
- **Add to Inbox: the writing.** `AppModel.captureFromShortcut` calls `AppModel.capture`, the path of **Quick capture**: unsaved typing in the open note is written first, the line is added, the Inbox is saved. It counts in "caught today".
- **Add to Inbox: kept for later.** With no vault open, or the Inbox still coming from iCloud, or a failed write, the words go into `capture-outbox.jsonl` in the App Group folder (the file the share extension uses) and are filed as soon as PARAGON has the vault open, and on the Mac each time PARAGON comes to the front (since build 340; before, only at start and when coming back from the background).
- **Add to Inbox: the answers.** `ShortcutCapture.answer(for:filed:)`: "Added to your Inbox." · "Added to your Inbox, for 2026-11-14." · "Added to your Inbox, for 2026-11-14 14:00." · kept: "Saved. It goes into your Inbox the next time PARAGON opens your notes." · kept with a date: "Saved, for 2026-11-14. It goes into your Inbox the next time PARAGON opens your notes."
- **Add to Inbox: neither written nor kept.** When the line is not in the Inbox and not in the outbox, the action throws `ShortcutProblem.notSaved`: "PARAGON could not save this, so it was not added. Nothing was lost from your notes. Please try again." It never says "Added" then.
- **What is due today: the tasks.** `DueTodayAnswer`: open tasks dated today (`due`) and the number dated before today (`overdueCount`), from `index.openTasks(dueOnOrBefore:)`, in the order of **Today**. Before answering, unsaved typing is written and the notes are read again (only changed notes), unless a sync is running.
- **What is due today: the sentence.** `DueTodayAnswer.spoken`. At most 3 names are said (`spokenLimit`); the rest is "and N more". A time is said as "at 14:00". `#tags` are left out (`spokenTitle`). Overdue: "One more is overdue." / "N more are overdue."; with nothing due today "One thing is overdue." / "N things are overdue.". Notes still coming: "One note is still coming from iCloud, so this may not be everything." / "N notes are still coming from iCloud, so this may not be everything."
- **What is due today: the card.** `DueTodaySnippet`: at most 5 tasks (`shownLimit`); the grey line is `footnote`, "and N more · N overdue". The action returns the task names as a list of text.
- **Open Today, Start the Day, Close the Day.** With no vault: `ShortcutProblem.noVault`, "PARAGON has no notes folder open. Open PARAGON and choose your folder first." The day's screens go through `AppModel.openDayStep`: when another sheet, the stop question or the "what next" question is open, the screen waits (`openWhenFree`). On the Mac `showMainWindowForShortcut` brings the main window to the front.
- **Start Focus: the list.** `AppModel.focusSuggestions`: tasks due today or earlier in Today's order, then each project's next action, at most 30. `focusMatches`: open tasks whose words hold the text, at most 30. Never a task in a work note.
- **Start Focus: the pick.** `FocusPick.pick(plan:dueToday:)`: the block running now, else the first task due today, else the next block, else nothing ("Nothing is planned or due today. Choose a task to focus on.").
- **Start Focus: the answers.** "Focus started on X, N minutes planned." (minutes only when planned) · "The clock is already running on X." · `taskGone`: "That task is no longer open in PARAGON." · `busy`: "PARAGON is asking about the clock you stopped. Answer that first." · when the app refuses to start a clock, its own words are said (`cannotFocus`).
- **Start Focus and the Lock Screen.** On iOS `StartFocusIntent` is a `LiveActivityIntent`, so the timer shows on the Lock Screen at once, also when PARAGON is in the background.
- **Settings.** `SiriShortcutsSection` in `App/Paragon/SystemSearch/SystemSearchViews.swift`, heading "Siri and Shortcuts", 6 rows, the button with the identifier `settings.shortcuts.open` (iPhone and iPad: Apple's `ShortcutsLink`; Mac: **Open Shortcuts**, which opens `shortcuts://`).

**System search**

- **Where the code is.** `Core/Sources/ParagonCore/Vault/SystemSearch.swift` (the rules), `App/Paragon/SystemSearch/SystemSearchIndexer.swift`, `SystemSearchThumbnails.swift`, `SystemSearchViews.swift`.
- **What is in it.** `SystemSearchRule.entries(for:)`: every note of the vault, also archived ones. Left out: notes in the Work folder, conflict copies, deleted notes, templates, snippets.
- **A result.** Title: the name the app shows. Part word: Project, Area, Resource, Goal, Aspiration, Daily note, Weekly note, Inbox, Archive. A goal with no end is an Aspiration. The line under the title is the part word, " · ", and the first words.
- **The first words.** The note's lines without headings, empty lines, picture lines, code fences, rules and comments; without task boxes and hidden task marks (`^t…`); `[[Health]]` reads "Health", `[the bank](https://…)` reads "the bank"; `**`, `__`, `==` and backticks are dropped. Lines are joined with " · ". At most 300 characters (`snippetLimit`), cut at a whole word, with "…".
- **Found by.** Title, part word, first words, and tags. The keywords are the tags, the part word and "PARAGON".
- **The tiles.** One picture per part, the day colour, the same by day and by night.
- **Kept current.** 2 seconds after the last change to the notes, the notes whose result would look different are handed over and the notes that are gone are taken out. A rename is "old one out, new one in".
- **Built from nothing.** When the build number changes, another vault is opened, the switch is turned on, **Build the list again** is pressed, or the memory file is gone.
- **Still coming from iCloud.** While any note is still coming, nothing is taken out.
- **Switch off or vault closed.** PARAGON's part of the system search is emptied. A build that is running stops, and what it handed over in that moment is taken out again.
- **The memory file.** `paragon-system-search.json` in the app's Caches folder: which build and vault the list was made for, and one short mark per note. Indexing uses the notes the app holds in memory; it reads and writes no file in the vault.
- **Names.** Setting `showNotesInSystemSearch` (on when never set). Apple's group name `com.schabbauer.amspara.notes`. A result's identity is `note:` and the note's path in the vault. Results never expire.
- **A result that is gone.** "PARAGON could not find that note. It may have been moved or deleted."
- **Test runs.** The test vault is never put into the system search of the machine, unless `PARAGON_SYSTEM_SEARCH_TEST` is 1.
- **Settings.** `SystemSearchSection`, heading "System search": the switch `settings.systemSearch.switch`, the row **Notes in the search** `settings.systemSearch.count` ("None", "No vault open", "Building…", "Not built yet", "1204", "1204, updating…"), the button **Build the list again** `settings.systemSearch.rebuild`. The grey line on the Mac: "With this on, Spotlight (⌘Space) on this Mac finds your notes by title, first words and tags, and a press on a result opens the note in PARAGON. The list stays on this device. Work notes are never in it." On the iPhone and the iPad the place is "the search on this device (swipe down on the Home Screen)".

**A tick on the widget**

- **Where the code is.** `Core/Sources/ParagonCore/Vault/WidgetTicks.swift` (`WidgetTick`, `WidgetTickQueue`), `App/ParagonWidgets/WidgetTickIntent.swift` (`TickWidgetTaskIntent`, `ActionLine`), `App/Paragon/WidgetTickApply.swift` (`AppModel.applyWidgetTicks`). Tests: `WidgetTickTests`.
- **The file.** `widget-ticks.jsonl` in the App Group folder (`group.com.schabbauer.amspara`; on the Mac `D24ENP83QQ.group.com.schabbauer.amspara`), beside `widget-snapshot.json`. One line per press, added at the end, never rewritten in place.
- **A line.** `key` (the widget line: note path, `#`, line number), `notePath`, `taskID` (the task's `^t` id, may be missing), `title` (the task's words exactly as in the note), `due` (may be missing), `at` (the time), `ticked` (true; false means the tick was taken back).
- **The last press counts.** A tick and then a take-back on the same line leave nothing waiting.
- **When the app writes.** `applyWidgetTicks` runs at launch, when PARAGON comes to the front, and in the 10-second look while it is open. It first writes what is being typed. Build 426: on the iPhone and iPad also in the background, when iOS starts PARAGON for it.
- **Finding the task.** By its `^t` id among the open tasks of that note. Else by exact words and date, when exactly 1 open task matches. A task with that id that is already done: dropped. 2 tasks that cannot be told apart: dropped.
- **Writing the tick.** Through `AppModel.toggle`, the path of every tick in the app. If the note changed on disk at that moment, the app reads it again and tries 1 more time; if that fails too, the tick is dropped.
- **Waiting.** The tick goes back into the file when its note is missing while notes are still coming from iCloud, or when the note is here as an older copy while iCloud holds a newer one (`notesBeingUpdated`).
- **The message.** "Ticked on the widget: X" for 1, "N tasks ticked on the widget." for more. Only for ticks that are really in the note. Then the widget summary is written at once.
- **The summary file.** Each item of `widget-snapshot.json` has 4 new fields that may be missing: `notePath`, `taskID`, `rawTitle`, `due`. A line without `notePath` (written by an older build) shows no tick circle. Since build 340 the file also carries a format number, `format`, now 1. If the names Deck Mate reads ever change, the number goes up and Deck Mate says "Update Deck Mate"; an older file without it still reads. Nothing changes on screen.
- **The widget.** Tick circles on the medium and large **Today's actions** only. A waiting tick is drawn ticked, grey and struck through, and is left out of the Lock Screen widget's number and lines.
- **The Mac test copy.** It has no App Group, so the tick circle does nothing there.

**The Lock Screen widget Due today**

- **Where the code is.** `App/ParagonWidgets/LockScreenWidgets.swift`; the words are `LockGlance` in `WidgetTicks.swift`.
- **Names.** Widget kind `ParagonLock`, name "Due today", description "How much is due today, and your next two actions." 3 shapes: round, wide, and the line above the clock. iPhone and iPad only.
- **The words.** "N due today" · "N due today, M overdue" · "M overdue" · "Nothing due today". The round number is due today plus overdue; at zero a drawn tick.
- **No file, or a file from another day.** "Open PARAGON"; the round shape shows the sun mark.
- **The wide shape.** The first 2 lines of **Today's actions**; with none, "Nothing due, nothing waiting".
- **A tap** opens **Today**.

**Today's plan on the iPhone**

- The iPhone's and iPad's widget list now holds: **Today's actions**, **What is waiting**, **One list**, **Today's plan**, **Due today** (Lock Screen), and the focus timer's Lock Screen display. The Mac's list is unchanged.
- `AppModel.hasPlanWidget` is true on every device. The iPhone's `widget-snapshot.json` now holds `plan`, and `events` when Calendar access is given and events are shown. It never asks for Calendar access.
- On a day with no blocks the iPhone says **Tap to plan the day**; the Mac says **Click to plan the day**.
- Tinted and clear widgets: the block's name and the plan blocks are marked `widgetAccentable`.
- The line **Today's plan** in **Settings › Widget** is still on the Mac only.

**The focus timer on the Lock Screen and in the Dynamic Island**

- **Where the code is.** `App/Shared/FocusActivityShared.swift` (in the app and in the widgets), `App/Paragon/FocusLiveActivity.swift`, `App/ParagonWidgets/FocusLiveActivityWidget.swift`, `Core/Sources/ParagonCore/Vault/FocusGlance.swift`.
- **It never counts.** It holds dates (`FocusGlance`: `isPaused`, `awaitingAnswer`, `workedSeconds`, `countsFrom`, `plannedSeconds`) and the system draws the clock and the bar. The app sends an update only on pause, go on and stop. No push messages are used.
- **The small words.** "of 45 min" · "of 45 min · paused" · "paused" · "stopped". Under a stopped clock: "Open PARAGON to save the time".
- **No end of its own.** The clock counts on past the planned time. It ends only when the timer ends.
- **One rule.** `FocusLiveActivity.sync` makes the Lock Screen display match `AppModel.focus`. It runs on every change of the timer, at launch, when PARAGON comes to the front, and when the stop question opens or closes. Every display that is not the timer now running is ended at once. So none is left behind and there are never 2.
- **Starting.** A display can be started while PARAGON is in front, or by **Start Focus**. If it was swiped away, it comes back the next time PARAGON comes to the front while the timer runs.
- **The buttons.** `PauseFocusIntent` ("Pause the focus timer"), `ResumeFocusIntent` ("Go on with the focus timer"), `StopFocusIntent` ("Stop the focus timer"; it opens PARAGON). They call `pauseFocus`, `resumeFocus`, `stopFocus` in the app. They are not shown in the **Shortcuts** app. They also work when the iPhone had closed PARAGON completely.
- **Switched off.** With Live Activities off for PARAGON in the iPhone's Settings, nothing is shown and nothing is asked.
- **Settings of the app.** `NSSupportsLiveActivities` is true in the app's Info.plist.
- **Test runs.** Nothing is put on the Lock Screen under `-paragon-test-vault`, unless `-paragon-live-activity` is also given.
- **The look.** White words on black at 62 %; the plan's copper brown (orange until build 364) for the dot, the bar and the main button; hand-drawn play and pause marks; the stop square is drawn in the same line.

**The build number.** `BuildStamp.number` is 317; **Settings › About** says 1.0 (317).

## Exact details (build 318)

- **After the designer's look (build 318).** `GoalProgressBar` is one drawn bar everywhere and fills in 0.35 seconds; per cent is written "65 %". On the iPhone the number words stand on their own line above the bar and are never cut; **Update…** is 32 points high. The number window's hint: "The target may be lower than the start."; its button mark is `chart.line`. A PDF row in a note being edited is 52 points high. Identifiers: `goal.number.line`, `goal.number.update`.

The precise rules and names behind build 318, for reference. The words in `code letters` are names in the app's code, in its files and in its tests. You do not need them to use PARAGON.

**Sharing pictures and PDFs in**

- **Where the code is.** `Core/Sources/ParagonCore/Vault/SharedFiles.swift` (names, folders, link lines, filing), `Core/Sources/ParagonCore/Vault/Capture.swift` (the outbox), `App/ParagonShare/ShareViewController.swift` (the share sheet, iPhone, iPad and Mac), `App/Paragon/Views/Attachments.swift` (how a picture or a PDF is shown).
- **Kinds kept.** Pictures `png`, `jpg`, `jpeg`, `heic`, `gif`, and `pdf` (`SharedFiles.accepts`). Another picture kind is kept as a JPEG: longest side 3000 pixels, quality 0.9, made 1 at a time (`jpegLock`). Any other file is left out, with the red line "“name” was left out: PARAGON keeps pictures and PDFs."
- **Limit.** 20 files in 1 share (`SharedFiles.maxItems`). More are left out, with the line "PARAGON takes 20 files at a time. N more were left out."
- **Share sheet: when PARAGON is offered.** In `App/Config/ParagonShare/Info.plist`: `NSExtensionActivationSupportsImageWithMaxCount` 20 and `NSExtensionActivationSupportsFileWithMaxCount` 20; text, web address and web page as before.
- **Share sheet: on screen.** Field **Text**, or **A few words (optional)** when files are shared (`share.words`). **Save to**: **Inbox** (the default) or **Today's note** (`share.target`). Each file row (`share.file`): a small picture, the name, "Picture · size" or "PDF · size". The switch **As note, not task** is hidden with files. **Cancel** and **Save**; on the Mac Escape and Return.
- **Folders.** Pictures into `Pictures/`. PDFs into `Attachments/` (`SharedFiles.attachmentsFolder`), new in build 318, made when needed.
- **File names.** `SharedFiles.safeName`: the last part of the name the other app gives. Taken out: `/ \ : * ? " < > | [ ] ( ) # ^ %`, control characters and line breaks. No dot and no space at either end. At most 80 characters before the ending. The ending in small letters. A file with no usable name, or with only a random identifier as name, is called `Shared 2026-11-13 101500.png` (date and time of the share).
- **Never over an existing file.** `SharedFiles.freeName`: a taken name gets ` 2`, ` 3` and so on (`IMG_0412 2.heic`). Capital and small letters count as the same name. A file that iCloud has not sent yet (`.Name.icloud`) counts as taken (`SharedFiles.takenNames`). The copy itself refuses to write over a file and then tries the next name, 5 tries.
- **The line in the note.** `SharedFiles.link(toFile:fromNote:words:)`. Picture: `- ![Picture](Pictures/IMG_0412.heic)`; with words `- ![Receipt Clas Ohlson](Pictures/IMG_0412.heic)`. PDF: `- [Invoice.pdf](Attachments/Invoice.pdf)`; with words `- [Pay before Friday](Attachments/Invoice.pdf)`. The path is as seen from the note; in a note inside a folder it starts with `../`. A space is written `%20`.
- **The words.** On the first file only. `[`, `]` and line breaks are taken out of them. When a web link was shared with the files, the words and the link are a line of their own first, and the file lines carry no words.
- **Where the lines go.** Under the note's `## Notes` heading, made when missing. A share with files is always note lines, never a task.
- **How a share travels.** The share sheet never writes into the vault. It copies each file, by file and never through memory, into the App Group folder: `capture-files/<item id>/<n>/<name>` (`SharedFiles.stagingFolder`, `SharedFiles.stage`). It adds 1 line to `capture-outbox.jsonl` with the new, optional field `files`. Old lines without `files` still read.
- **Filing.** `Vault.fileShared(_:into:filesRoot:)`, when PARAGON comes to the front and at start: copy into the vault, write the lines, save the note, and only then remove the waiting copies. If the note cannot be saved, the copies just made are removed and the item stays whole in the outbox.
- **iCloud is slow.** If the Inbox or today's note is still coming from iCloud, nothing is copied and the item keeps waiting. Message: "N filed, M kept for later".
- **Nothing lost when the app stops.** `CaptureOutbox.drain(filing:)`: the taken lines stay in `capture-outbox.<id>.jsonl` beside the outbox. After each item that file is written again without it; it is removed when empty. A file of that name left by a stopped run is read first by the next run. At worst the 1 item being filed at the moment of the stop is filed twice. `AppModel.drainOutbox` uses it for each outbox.
- **Never filed twice.** The waiting folder `capture-files/<item id>` is made before the outbox line and removed only after the note is saved. An item with `files` whose folder is gone was filed already and is skipped. **Save** in the sheet writes 1 line only (`ShareModel.saved`); **Cancel** after a **Save** removes nothing.
- **Clearing up.** **Cancel** removes that share's copies. `SharedFiles.sweep`: copies that no outbox line names are removed when they are 1 day old (`SharedFiles.orphanAge`, 24 hours). The files of every item kept in this run are never cleared.
- **Shared folder missing.** "PARAGON’s shared folder is not available. Open PARAGON once and try again." **Save** is off.
- **Inbox rows.** `InboxNoteWords`: a picture as a small square, a PDF with first page, name and page count. No **Make task** (`inbox.note.makeTask`) on such a row. The bin removes the line; the file stays.

**Share on the Mac**

- **One target, not two.** `ParagonShare` builds for iPhone, iPad and Mac (`project.yml`: `supportedDestinations: [iOS, macOS]`). Same bundle identifier `com.schabbauer.AMSPara.Share`, same `Info.plist`. `Tools/ship.sh` is unchanged.
- **Entitlements.** `App/Config/ParagonShare/ParagonShare-macOS.entitlements`: app sandbox, App Group `D24ENP83QQ.group.com.schabbauer.amspara`, `files.user-selected.read-only`. `ParagonShare-macOS-Debug.entitlements` has no App Group, so a Debug build on the Mac says the shared folder is not available. Only the TestFlight build can share on the Mac.
- **Two outboxes on the Mac.** `AppModel.outboxURLs`: the old one in Application Support, and `capture-outbox.jsonl` in the App Group folder. Both are emptied the same way.

**Pictures and PDFs in a note**

- **Read.** `MarkdownPreview`: a line that is 1 picture or 1 PDF of the vault (`SharedFiles.attachment(inLine:notePath:)`) is drawn by `AttachmentBlock`. Picture: at most 420 × 260 points, caption under it (`attachment.picture`). PDF: a row with the first page, the name and the pages (`attachment.pdf`).
- **Edit.** `SharedFiles.pdfMatches`: `[words](Attachments/x.pdf)` and `![…](x.pdf)` are drawn as a row, 52 points high, 200 to 340 points wide. Pictures in Edit are unchanged.
- **Row words.** Title: the link's words, or the file name without `.pdf`. Second line: "PDF · 1 page", "PDF · N pages", or "PDF" when the count cannot be read (`SharedFiles.pagesWords`); then " · file name" when the title is your own words.
- **Not here.** "On its way from iCloud" (the download is asked for); a press says "“name” is still on its way from iCloud. Try again in a moment." Missing: "This file is not in the vault"; a press says "“name” is not in the vault any more."
- **Quick Look.** It opens a copy in the temporary folder `AttachmentPreview`, emptied at each open.
- **Mac drop and paste.** A PDF file dropped on a note or pasted as a file is copied into `Attachments/` under its safe, free name; the link is written at that place. Dropped pictures use `SharedFiles.safeName` too.
- **Not built.** Printing and **As PDF** show a picture or PDF line as words and file name. A PDF row has no picture menu.
- **Backups.** `VaultBackup.pictureExtensions` gained `pdf`: the outside copy holds PDFs, and reuses an unchanged PDF from the last copy. The backups inside the vault hold notes only.

**A goal with a number**

- **Where the code is.** `Core/Sources/ParagonCore/Model/GoalNumber.swift`, `App/Paragon/Views/GoalNumberViews.swift`.
- **Keys.** `number_start`, `number_target`, `number_current`, `number_unit`, `number_history`, in the goal note's settings block. All optional.
- **When a goal has a number.** When `number_target` reads as a number. Missing start: the first history value, else 0. Missing current: the newest history value, else the start.
- **Per cent.** (current − start) ÷ (target − start), for targets that go up and that go down. Below 0: shown as 0 %. Above 100: shown as it is (113 %); the bar stays full. Never 100 % before the target is met (99 %). Never 0 % once it moved the right way (1 %). Start = target: no per cent, unless current = target (100 %). Held at 1 000 000 000 % at most.
- **Reached.** Current ≥ target for a target that goes up; current ≤ target for one that goes down. The mark says **Reached**.
- **History.** 1 settings line, a list of `YYYY-MM-DD value`, oldest first, 1 value for each day (the same day replaces). At most 120 days (`GoalNumber.historyLimit`); over that the oldest go and the very first entry stays. Items that do not read as "date value" are left out of the curve. A history written by another editor as a list over several lines reads the same; PARAGON writes it back as 1 line.
- **Set a number….** Writes all lines and the first history entry (today's date, the value of **Now**). Empty **Start** = 0; empty **Now** = the start. **Save** is off while **Target** is empty or a field is not a number.
- **Edit number….** Keeps the history. A changed **Now** is added with today's date. Changing only start, target or unit adds nothing to the history. The fields are filled by `GoalNumber.typed(_:locale:)`: no sign between thousands, the device's decimal sign ("100000", "86,5").
- **Update….** `GoalNumber.updating(_:on:day:)`: the value with today's date; the same value on the same day writes nothing.
- **Remove.** Takes out the 5 lines and nothing else. Question: "Remove the number from this goal?"; button **Remove the number and its history**.
- **Numbers in the file.** A dot for decimals, no spaces, at most 2 decimals, no zeros at the end (`86.5`, `100000`). No dot at the end of a very long number.
- **Numbers on screen.** The device's own format ("100 000", "86,5" in Sweden).
- **Numbers typed.** `GoalNumber.parse`: comma or dot, spaces or `'` between thousands, a minus sign. "1.250,75" and "1,250.75" both read as 1250.75. On the iPhone the number pad; the keyboard with a minus sign when a value is below 0.
- **Unit.** 1 line, at most 16 characters. An empty unit removes the `number_unit` line.
- **Saving.** An edit still waiting in the note editor is saved first; then the number is written to the note as it is on file.
- **Older builds.** Build 317 and before do not know the 5 keys and keep them, unchanged and in place, when they rewrite the note (test `testAnOlderBuildKeepsTheNumberLinesWhenItRewritesTheNote`).
- **The curve.** `GoalNumber.curve`: 1 point for each update, spaced evenly, not by calendar distance. The start is drawn first when the history does not begin there. A `number_current` changed by hand is drawn as the last point. Fewer than 2 points: no curve.
- **Where it shows.** Goal header: `GoalNumberChip` (**Set a number…** / **Edit number…**). Goal page: `GoalNumberPanel` (bar 160 points wide, words, per cent, **Reached**, **Update…**, curve, the line under it). **Goals** list row: the bar only, 72 points wide, and the value. **Weekly review**, goals step: `GoalNumberLine`. Not on the **Map**, not in a chain, not for an aspiration.
- **Identifiers.** `goal.number` (header button), `goal.number.panel`, `goal.number.line`, `goal.number.update`, `number.field`, `number.start`, `number.target`, `number.now`, `number.unit`, `number.save`, `number.cancel`, `number.remove`.
- **Not built.** No "on course" or "behind" against the target date.

**Movement**

- **Seconds.** `MotionTiming` in `Core/Sources/ParagonCore/Model/MotionTiming.swift`: `tick` 0.20, `settle` 0.25, `fold` 0.20, `arrive` 0.25, `page` 0.20, `toast` 0.20, `fill` 0.35, `press` 0.15, `fade` 0.15. Limits: `shortest` 0.15, `longest` 0.35. `spin` 1.0 is one turn of the sync ring, the one number outside the limits.
- **Names.** `Motion` in `App/Paragon/Views/Motion.swift`. `tick`, `fold`, `arrive`, `page`, `fill`, `scroll`: ease-out. `settle`: a spring without bounce. `press`: snappy. `spin`: linear, repeating. `toast` and `fade`: ease-out, and kept with Reduce Motion.
- **Transitions.** `Motion.rise` (up from the foot, with a fade) and `Motion.grow` (from 60 % to 100 % size, with a fade). Both are a plain fade with Reduce Motion.
- **Reduce Motion.** Read in 1 place, `Motion.isReduced` (`UIAccessibility.isReduceMotionEnabled` on the iPhone and the iPad, `NSWorkspace.accessibilityDisplayShouldReduceMotion` on the Mac). Every moving name is then nothing, so the screen changes at once.
- **The tick.** `TickMark` in `Motion.swift`: the open ring and the filled circle lie over each other and fade across; the filled one grows from 60 % to 100 %. Same 15-point drawing, same 22-point press area, same identifier `task.tick.<title>`.
- **Rows.** `AppModel.saveSettling(_:)` and `reloadSettling()` put the ordinary save and reload inside `Motion.settle`. Used by `toggle`, `setDueDate`, `setDue`, `makeNextAction`, `clearNextAction`, `addTask`, `addSubtask`, `deleteTask`, `moveTasks`, `moveTask`, `capture`. The write comes first and is not delayed.
- **A second press.** `Note.holdsDone(_:)`: by the task's `^t` identifier, else by line and title. `AppModel.toggle` asks it before ticking, so a row that is fading away cannot be ticked again. Un-ticking is unchanged.
- **Folds.** `FoldButton` puts its change inside `Motion.fold`. A fold remembered in the settings (Today's groups, the Inbox's groups, an area's projects, **Last 12 weeks**, the Weekly review's steps, Search's boxes, **Filter**, the ended goals, the month grid, **Pictures**, **Hide finished**) also carries `.animation(Motion.fold, value:)` on its list.
- **Not animated.** The Mac sidebar, the groups of the **Projects** list, **Templates**, the **Note** button's editor, text while typing, the line through a ticked task.
- **The test of the rule.** `MotionRulesTests`: every duration in `MotionTiming.bounded` is within 0.15 to 0.35 seconds and `fold` is 0.2; and in `App/**/*.swift` every line with `withAnimation` or `.animation(` names `Motion.`, and no file but `Motion.swift` names a curve.

**Tests.** `SharedFilesTests` (5), `GoalNumberTests` (7), `MotionRulesTests` (2), and `testATickedTaskIsKnownFromAStaleCopy` in `NoteTests.swift`.

**The build number.** `BuildStamp.number` is 318; **Settings › About** says 1.0 (318).

## Exact details (build 319)

The precise rules and names behind build 319, **PARAGON's own iCloud folder**, for reference. Build 320 changed the words from "move" to "copy": the words in quotes and in bold below are the new ones. Where this chapter still says "a move", it means the copy; the code and some file names still use that word. The words in `code letters` are names in the app's code, in its files and in its tests. You do not need them to use PARAGON.

**The place**

- **Where the code is.** `Core/Sources/ParagonCore/Vault/VaultMove.swift` (the rules of a move), `Core/Sources/ParagonCore/Vault/VaultDevices.swift` (the list of devices), `App/Paragon/OwnFolder.swift` (finding the folder, switching), `App/Paragon/Views/OwnFolderViews.swift` (the pages, the bar, the rows in Settings).
- **The folder.** The iCloud container `iCloud.com.schabbauer.AMSPara` (`VaultMove.containerID`). The vault is its `Documents` folder. Files and Finder show it as **PARAGON** in iCloud Drive; PARAGON writes "iCloud Drive › PARAGON" (`VaultMove.ownFolderWords`). It is always looked for off the main thread.
- **Reachable.** PARAGON's folder counts as reachable when the device is signed in to iCloud and iCloud gives the app its container. While it is not, **Settings › Notes folder** does not show **Copy to PARAGON's own folder…**.
- **Kept on each device** (not in the vault): `vaultInOwnFolder` (this device opens PARAGON's folder), `lastVaultInOwnFolder`, `previousVaultBookmark` and `previousVaultName` (the folder before the copy), `oldFolderChangesSeen` (the list you answered **Not now** to).
- **First build.** `VaultMove.firstBuild` is 319.

**The files a move writes**

- In the folder the notes go to: `.ams-para/move/arriving.json` (the mark "being filled"), `.ams-para/move/complete.json` (the mark "complete"), `.ams-para/move/manifest.json` (the list of every file with its size and fingerprint), and later `.ams-para/move/seen-<device id>.json` (what that device last saw in the old folder).
- In the folder the notes leave: `PARAGON has moved these notes.txt`, at the top of the folder (the mark "moved"). It holds plain sentences and then the same data as the other marks. Its text: "PARAGON copied these notes to PARAGON's own folder (iCloud Drive › PARAGON) on 2026-11-14. The copy was made on the device “Martin's Mac”." "This folder is the old folder. PARAGON does not use it any more and has not changed it." "Keep it until you are sure that everything is in the new place." "Please leave this file here: it tells PARAGON on your other devices where the notes are now." "The lines below are for PARAGON. Please do not change them." The name of the file is not changed in build 320, because devices with build 319 look for exactly this name.
- Set aside: `.ams-para/Set aside by a move/<yyyy-MM-dd HHmmss>/<path>`. A name that is taken there gets " 2", " 3".
- In every vault, from the first start of build 319: `.ams-para/devices/<device id>.json` with `deviceID`, `name`, `build`, `kind` ("iPhone", "iPad" or "Mac") and `seenAt`. Written when it is not there, when the build, the name or the kind changed, or when the last one is 1 day old. A file still in iCloud is not written over.
- **What each mark holds** (`MoveStamp`): `format` 1, `moveID`, `generation` (the move number: 1 for the first move, 2 for a move back, and so on), `vaultID`, `at`, `deviceName`, `deviceID`, `toOwnFolder`, `placeName`, `build`. The mark "complete" also holds `fileCount`, `byteCount`, `noteCount` and `manifestDigest` (one fingerprint over path, size and fingerprint of every file). Fingerprints are SHA-256.

**What a folder is** (`VaultMove.standing`)

- The mark with the highest move number decides.
- `plain`: no mark. `vault`: the mark "complete" is highest. `halfMade`: a mark "being filled" with a higher number than any mark "complete" beside it. `movedAway`: a mark "moved" with a higher number than the mark "complete". `unclear`: a mark is there but its content is still in iCloud; nothing is decided.
- Equal numbers: "complete" wins over "moved".
- `openVault` refuses a `halfMade` folder, whoever asks: "Martin's Mac started copying notes into this folder on 2026-11-14 and has not finished. The notes are still in their old folder."
- A folder chosen by hand with **Choose folder…** that is PARAGON's own is treated as PARAGON's own.

**The devices** (`VaultDevices`)

- The list holds every device with a file in `.ams-para/devices/`, and every device known only by its Reminders sync file that synced in the last 60 days (`recentDays`). A device of the second kind is shown as "A device with an older PARAGON: has not opened PARAGON 319 or newer yet, last synced 2026-11-10" and is not ready.
- A ready device is shown as "name: PARAGON 319, this device" or "name: PARAGON 319, seen 2026-11-14". On the Mac the name is the Mac's own name; on the iPhone and the iPad it is "iPhone" or "iPad".
- Not ready first, then by name. `VaultDevices.allReady` must hold for **Copy my notes** to be offered, and it is asked again when the copy starts (`startMove`). There is no way round it.

**The order of a move** (`AppModel.startMove`, then `VaultMove.run`)

1. A sync is running: "A sync is running. Try again when it has finished." Otherwise the text in the editor is written and the sync is held.
2. Copying to PARAGON's folder: the devices are checked again.
3. Going back: the changes waiting in the old folder are brought over first; a failure there stops it.
4. Every file is read, which brings it down from iCloud. A file still in iCloud is waited for, 20 seconds each. A file of which the device holds an older copy than iCloud is asked for and looked at every 0.25 seconds; if the newer one does not come in time, the file counts as not here. If a file does not come, the move stops and names it.
5. Versions of notes that iCloud had set aside are saved as "(conflict …)" copies, by the existing rule.
6. An outside copy with the reason "before move" is made in the place of the second copy and checked (`checkNewestOutsideCopy`): every file in it has the same bytes as the vault's, nothing was left out, the number of notes is equal. Otherwise "The backup copy could not be confirmed, so nothing was copied." followed by the reason.
7. The place the notes go to (`checkDestination`): it must be empty, or carry marks of this same vault. A complete vault of this vault there: refused, "Your notes are already in that place: …". A mark "being filled" by another device that is less than 1 day old (86 400 seconds): refused, "… is copying your notes too. …". Files that PARAGON did not put there: refused. A mark not readable yet: "iCloud has not finished listing the new place. Try again in a minute."
8. Room on the device: the bytes to copy and 20 MB more.
9. `arriving.json` is written. PARAGON waits until iCloud has it, 2 minutes at most, then checks that the mark is still its own (`checkOnlyOurMove`).
10. Copy. Each file is read 1 time; the bytes whose fingerprint is taken are the bytes that are written. The write goes through iCloud's file coordination, and the file keeps its dates.
11. Check: both folders are listed again and compared by number of files, size and fingerprint. Files that changed are copied again, 3 rounds at most; then "The copy could not be checked because these files kept changing: …".
12. Wait for iCloud: every file must be taken. Looked at every 2 seconds, 20 minutes at most (`uploadPatience`). iCloud full: "iCloud is full, so the copy could not be sent to your other devices. …". Too slow: "iCloud has not taken 12 files yet (no connection, or iCloud is busy). …".
13. Both folders are listed 1 more time. Differences are copied and sent too, 3 passes at most.
14. `checkOnlyOurMove` again. From here the move is not stopped any more ("Finishing…").
15. `manifest.json` and `complete.json` are written. An old mark "moved" in that folder is removed.
16. The text file is written into the folder the notes left. If it cannot be written, the move still counts; the next device that follows writes it.
17. The app opens the new folder, remembers the old one as "previous", and the sync goes on.

- **What is copied.** Every ordinary file under the vault folder, hidden ones too: notes, pictures, PDFs, sketches, templates, settings (`config.json`), the vault's identity, the Reminders memory of every device (`sync-state-<device>.json`), the backups inside the vault and the deleted notes. Left out: the move's own files, `.DS_Store`, files whose name starts with `._`, and Finder's `Icon` file.
- **What stops a move.** A link or another thing that is not an ordinary file: "The folder holds something PARAGON cannot copy safely: … Nothing was copied." The new place inside the old one, or the other way round.
- **Stop.** The button is on the pages **Copying your notes** and **Going back to the old folder** until the step "Finishing…". After a stop or a failure the folder the notes are in is not changed and not marked; the other folder is `halfMade`. The next try by the same device, in the same direction, goes on under the same move number and `moveID`; files that are there and equal are not copied again. The copied files are not removed by themselves.
- **Only 1 device.** `checkOnlyOurMove` fails when `.ams-para/move` holds a second file whose name starts with "arriving", when `arriving.json` cannot be read or carries another `moveID`, or when `complete.json` carries another `moveID` with the same or a higher move number.
- **Progress words** (`MoveProgress.words`): "Reading your notes…", "Reading your notes: 212 files…", "Copying 87 of 412 files…", "Comparing copies and originals: 300 of 824 files…", "Sending to iCloud: 87 of 412 files…", "Finishing…". Before the first one: "Getting ready…".

**Following a move on another device**

- A device knows that its notes are in a new place when its own folder carries the mark "moved", or when PARAGON's folder holds a complete vault with one of this vault's ids and a higher move number than its own folder shows.
- The device opens the new place only when the mark "complete" can be read, `manifest.json` has the fingerprint the mark names, and every listed file outside `.ams-para/Backups` and `.ams-para/Deleted` is there and downloaded (`PlaceLook.isComplete`).
- **Listed files that are not there.** **Open the new folder** is offered all the same when nothing is still arriving, at most a tenth of the listed files are not there (`mayOpenDespiteMissing`: missing × 10 ≤ expected), and 4 looks 30 seconds apart agree. The page names up to 8 of them. On the welcome screen: 12 looks 5 seconds apart, and only with `config.json` listed; the caution then reads "2 files from the list made when the notes were copied are not here. They may have been deleted or renamed since."
- **Open the new folder** (`followMove`): the new place is looked at again; `bringOver` from the folder the device leaves; the mark "moved" is written there if it is missing; the app switches. Not complete yet: the page **Not yet** with "The notes are not complete in the new place on this device yet. Nothing has changed."
- The new place cannot be reached: "PARAGON cannot reach iCloud Drive on this iPhone. Check that iCloud Drive is on for PARAGON." After a move back, on a device that does not know the old folder: "PARAGON cannot find that folder on this iPhone. Choose it in Settings › Notes folder › Choose folder…".
- **A move back that never finished.** A device in the old folder shows the bar "… is copying your notes back into this folder. Reminders sync is paused until that is done.", with no button. If PARAGON's folder still holds the complete vault, the bar is "Your notes are in a new place: iCloud Drive › PARAGON." with **Open…** instead.

**Reminders sync**

- `syncNow` looks at the marks first (`refreshOwnFolder`), every time. Standing `movedAway`, `halfMade` or `unclear`, or a complete vault of this vault in PARAGON's folder with a higher move number: the sync rests, with "Reminders sync is paused: your notes are in another folder now." on a sync you asked for.
- The same look runs every 30 seconds while a vault is open.
- During a move, a move back, **Open the new folder** and **Bring them over**, the sync is held as during a sync.

**Bring over** (`VaultMove.bringOver`)

- Compared with `seen-<device id>.json`, or the first time with `manifest.json`.
- The old folder's file equals the list: nothing. Not in the new folder: copied. In the new folder with the same bytes: nothing.
- The new folder's file equals the list, and the old folder's file is under `.ams-para/` or its date is later than the date of the mark "complete": the new one is first copied to `.ams-para/Set aside by a move/<yyyy-MM-dd HHmmss>/<path>`, then replaced.
- Anything else for a file of yours: a conflict copy "<name> (conflict yyyy-MM-dd HHmm).md" beside the note; " 2", " 3" when the name is taken; never 2 copies with the same bytes. For PARAGON's own files under `.ams-para/`, the new folder's stays.
- Deleted in the old folder: reported only.
- `.ams-para/Backups` of the old folder is not looked at. The old folder is only read.
- What the device saw is remembered only when no file failed; a file that failed is offered again.
- The result lines: "2 files new in the old folder: copied.", "1 file changed in the old folder: brought over.", "1 file changed in both places: both versions kept, the old folder's with “(conflict …)” in its name.", "1 file deleted in the old folder: still here, nothing was deleted.", "2 files could not be brought over and are still in the old folder: …".

**Looking at the old folder**

- Only devices in PARAGON's folder that still know the old one. When the vault opens, and then 1 time an hour at most (3600 seconds). It never waits for iCloud: a file that is not down yet is asked for, and the look is tried again at the next 30-second look.
- Only your own files, outside `.ams-para`, raise the bar. The page lists 12 at most, then "and N more".
- **Not now** stores the list; the bar comes back when the list is a different one.

**Go back**

- Shown while the device is in PARAGON's folder, knows the old folder, and can reach it.
- `bringOver` from the old folder first; then the same move with `toOwnFolder` false and the next move number.
- In the old folder: equal files stay; files that differ and files that are no longer in the vault are moved to `Set aside by a move`. Its mark "moved" is removed when the mark "complete" is written.
- Afterwards the device forgets the "previous" folder.

**Start, and the welcome screen**

- `vaultInOwnFolder` is set: the folder is looked for off the main thread, with "Opening your notes…". It is opened only when its standing is `vault` or `movedAway` and `config.json` is listed. Otherwise: "Your notes are in iCloud Drive › PARAGON, and iCloud has not brought them to this iPhone yet. PARAGON is waiting and opens them when they are here." PARAGON then looks every 5 seconds.
- iCloud cannot be reached: "PARAGON cannot reach its folder in iCloud Drive on this iPhone. Check that you are signed in to iCloud and that iCloud Drive is on for PARAGON."
- No folder known: PARAGON looks into its own folder every 5 seconds, writing nothing, and shows what is there: **I found your notes here — use them?** with **Use them** and **Choose a different folder…**; or the line that the notes are still arriving; or "Martin's Mac started copying the notes into iCloud Drive › PARAGON on 2026-11-14 and has not finished. Finish it on that device; the notes are still in their old folder."
- No vault is ever set up afresh in PARAGON's folder at a start.
- **Siri and Shortcuts.** `AppModel.vaultOnceOpen()` waits while the folder is being opened, 40 times 250 milliseconds at most (10 seconds), before an action answers that there is no vault.

**Backups**

- `Vault.backedUpPaths` and `Vault.restore` skip every path for which `VaultMove.isMoveOwn` holds.

**Page titles**

- **Copy your notes to PARAGON's own folder**, **Copying your notes**, **Your notes are in PARAGON's own folder**, **Your notes were not copied**, **Nothing was copied**, **The copy is complete, but PARAGON could not switch yet**.
- **Your notes are in a new place**, **Opening your notes in their new place**, **Your notes are open in their new place**, **Not yet**.
- "3 files were changed in the old folder since the copy" (the title of the page behind **Look…**), **Bringing the changes over**, **The changes are here**, **Nothing was brought over**.
- **Go back to the old folder**, **Going back to the old folder**, **PARAGON is back in the old folder**, **PARAGON did not go back**.
- Buttons: **Cancel**, **Copy my notes**, **Check again**, **Stop**, **OK**, **Done**, **Not now**, **Open the new folder**, **Bring them over**, **Go back**; on the bar **More…**, **Open…**, **Look…**. On the Mac, Escape is the left button and Return is the coloured one.

**Identifiers**

- The page: `ownFolder.page`, `ownFolder.title`, `ownFolder.cancel`, `ownFolder.confirm`.
- The bar: `ownFolder.banner`, `ownFolder.banner.button`.
- **Settings › Notes folder**: `settings.vault.move`, `settings.vault.moved`, `settings.vault.show`, `settings.vault.goBack`.
- The welcome screen: `ownFolder.found`, `ownFolder.found.use`.

**For trying without iCloud** (debug builds only, never in TestFlight): `-paragon-own-folder <path>` uses an ordinary folder as PARAGON's own; `-paragon-own-step offer`, `move` or `back` opens that step by itself.

**Not changed.** The share extension and the widgets do not open the vault and know nothing of a move. The debug Mac app has no iCloud right, so it never offers the copy unless `-paragon-own-folder` is given.

**Tests.** `VaultMoveTests` (16): a move copies and checks every file and leaves the old folder as it was; a stopped move is never a vault and can be run again; a note changed during the copy; iCloud full, no room, a folder with other files; a second device opens only a complete folder; changes in the old folder; going back sets aside and never deletes; devices not on this build hold the offer back; the backup check; never into a vault in use; 2 devices at the same time; a note changed during the wait for iCloud; odd names, empty files and links; an older copy never replaces a newer note; many listed files not there means still arriving; backups and restore leave the marks alone.

**The build number.** `BuildStamp.number` is 319; **Settings › About** says 1.0 (319).

## Exact details (build 321)

- **A waiting sync starts again.** `AppModel.checkForExternalChanges` (every 10 seconds): while `notesBeingUpdated` is not empty, the presence of those notes is asked again (metadata only, `CloudFiles.presence`). When every one is here and current (`SyncWait.updatedNotesHaveArrived`), the vault is read again in the background, and `SyncWait.step` then starts the waiting sync. Before, only `notesWaitingForCloud` was looked at again; a note that became current with no file date changing was never noticed. Test: `Round9FixTests.testNotesBeingUpdatedAreSeenArriving`.
- **The sync ring's arrows.** `SyncRingGlyph` turns the arrows with `.animation(_:body:)`: the animation (`Motion.spin` while a sync runs, `Motion.fade` after it) reaches only the `rotationEffect` inside its body, never the mark's place. Before (build 318) `.animation(_:value:)` on the whole mark let the repeating animation move the mark sideways on the iPhone. A `TimelineView(.animation)` turn was tried and refused by `Tools/launch-check.sh` (the iPhone stayed at 100 % CPU at start). The Mac menu bar's ring is a picture and never turns.

## Exact details (build 320)

The precise list behind build 320, **Words only: copy, not move**, for reference. Build 320 changes words. No rule, no check, no order and no button place is changed. The words in `code letters` are names in the app's code. You do not need them to use PARAGON.

**Settings › Notes folder**

- Button: **Move to PARAGON's own folder…** → **Copy to PARAGON's own folder…**
- Grey line: "PARAGON can keep the notes in a folder of its own in iCloud Drive and open it by itself on every device. Nothing happens until you say so." → "PARAGON can copy the notes into a folder of its own in iCloud Drive and open it by itself on every device. Your old folder stays as it is. Nothing happens until you say so."
- Button on a device that has not followed yet: **Your notes have moved…** → **Your notes are in a new place…**

**The offer page**

- Title: **Move your notes to PARAGON's own folder** → **Copy your notes to PARAGON's own folder**
- New first line under **What happens**: "PARAGON copies your notes, checks every file, and then uses the copy. Your old folder stays as it is."
- "Reminders sync is paused during the move and goes on afterwards." → "Reminders sync is paused while the notes are copied and goes on afterwards."
- "Move on one device only. On your other devices PARAGON then shows “Your notes have moved”: press Open… there." → "Copy on one device only. On your other devices PARAGON then shows “Your notes are in a new place”: press Open… there."
- Main button: **Move my notes** → **Copy my notes**
- Warning: "Another device is moving the notes" → "Another device is copying the notes"
- Warning: "… So PARAGON does not move the notes yet." → "… So PARAGON does not copy the notes yet."
- Warning: "… started a move on 2026-11-14 and has not finished it. Finish the move on that device, or try again tomorrow." → "… started copying on 2026-11-14 and has not finished it. Finish it on that device, or try again tomorrow."

**While it works, and the end**

- Title: **Moving your notes** → **Copying your notes**
- Title: **Your notes were not moved** → **Your notes were not copied**
- Title: **Nothing was moved** → **Nothing was copied**
- "… so nothing was moved." → "… so nothing was copied." (4 messages: a device not ready, no place for the backup copy, the backup copy not confirmed, the vault's id still coming from iCloud)
- On the last page: "On your other devices PARAGON shows “Your notes have moved”. …" → "On your other devices PARAGON shows “Your notes are in a new place”. …"

**On your other devices**

- Bar: "Your notes have moved to iCloud Drive › PARAGON." → "Your notes are in a new place: iCloud Drive › PARAGON."
- Bar: "Your notes have moved. Waiting for iCloud: 87 of 125 files." → "Your notes are in a new place. Waiting for iCloud: 87 of 125 files."
- Bar: "Your notes have moved. PARAGON cannot reach the new place on this iPhone." → "Your notes are in a new place. PARAGON cannot reach it on this iPhone."
- Bar: "… is moving your notes back into this folder. …" → "… is copying your notes back into this folder. …"
- Bar: "3 files were changed in the old folder after the move." → "3 files were changed in the old folder since the copy." The title of the page behind **Look…** changes in the same way.
- Page title: **Your notes have moved** → **Your notes are in a new place**
- "They are now in iCloud Drive › PARAGON. The move was made on 2026-11-14, on the device “MacBook Pro”." → "On 2026-11-14 “MacBook Pro” copied them to iCloud Drive › PARAGON."
- "What you changed on this iPhone since the move comes along." → "What you changed on this iPhone since then comes along."
- "2 files from the list made at the move are not there. You have probably deleted or renamed them after the move:" → "2 files from the list made when the notes were copied are not there. You have probably deleted or renamed them since then:"
- "Nothing had changed on this iPhone since the move." → "Nothing had changed on this iPhone since the copy."
- **Sync now**: "Reminders sync is paused: your notes have moved to another folder." → "Reminders sync is paused: your notes are in another folder now."

**Go back to the old folder**

- "A file in the old folder that is replaced, or that you have deleted since the move, is set aside there, not deleted." → "… since the copy, …"
- "They follow: PARAGON shows “Your notes have moved” there. Press Open… on each." → "They follow: PARAGON shows “Your notes are in a new place” there. Press Open… on each."

**The welcome screen, and opening a folder**

- "2 files from the list made at the move are not here. …" → "2 files from the list made when the notes were copied are not here. …"
- "A move into iCloud Drive › PARAGON was started on 2026-11-14 by Martin's Mac and has not finished. …" → "Martin's Mac started copying the notes into iCloud Drive › PARAGON on 2026-11-14 and has not finished. …"
- "A move into this folder was started on 2026-11-14 by Martin's Mac and has not finished. …" → "Martin's Mac started copying notes into this folder on 2026-11-14 and has not finished. …"

**Messages when something stops the copy** (`MoveError`)

- "The move was stopped. Your notes are where they were." → "The copy was stopped. Your notes are where they were."
- "… Nothing was moved." → "… Nothing was copied." (3 messages: something PARAGON cannot copy safely, other files in the new place, not enough room)
- "The move could not be finished: …" → "The copy could not be finished: …"
- "The list of files made at the move is not on this device yet." → "The list of files made when the notes were copied is not on this device yet."
- "Your notes are already in that place: … moved them. … PARAGON will soon show “Your notes have moved” on this device." → "Your notes are already in that place: … copied them. … PARAGON will soon show “Your notes are in a new place” on this device."
- "… is moving your notes too. Two devices must not move them at the same time, so this move stopped. …" → "… is copying your notes too. Two devices must not copy them at the same time, so this copy stopped. …"

**The text file in the old folder**

- Inside the file: "PARAGON moved these notes to … The move was made on the device …" → "PARAGON copied these notes to … The copy was made on the device …"; "This folder is the old copy." → "This folder is the old folder."; "… where the notes went." → "… where the notes are now."
- The lines for PARAGON at the end of the file are the same as before. PARAGON reads only those.

**Not changed, and why**

- The name of that text file is still **PARAGON has moved these notes.txt**. Devices with build 319 look for exactly this name.
- The hidden folder `.ams-para/Set aside by a move/` keeps its name, so the page after **Go back** still says “Set aside by a move”.
- The backup copy made before the notes are copied is still listed with the reason "before move". The reason is part of the backup folder's name.
- "A note comes here with Move to Archive", "Moved to tomorrow." and the other words about moving a task or a note are not about this, and are as before.
- **Go back to the old folder…**, **Go back**, **Bring them over**, **Open the new folder**, **Show in Files**, **Show in Finder**, **Check again**, **Stop**, **Done** and **Not now** are as before.
- `VaultMove.firstBuild` is still 319: a device with build 319 or build 320 is ready.
- No name in the code, no identifier and no stored key is changed. In the code the work is still called a move.

**Tests.** `VaultMoveTests` reads the new first 2 sentences of the text file. No other test changed.

**The build number.** `BuildStamp.number` is 320; **Settings › About** says 1.0 (320).

## On the iPhone

**Reading or writing.** A note opens ready to write in. The **pencil** button at the bottom of the note (in the toolbar on the Mac) turns writing on and off. When the pencil is lit and its frame is solid, you are writing. When it is grey with a thin solid frame, you are reading: the note is shown rendered — headings, bold, tappable links — and there is no cursor. If a note ever seems to refuse your typing, look at that button.


Sync with Reminders from the phone with the button in the top right of every screen (Today, Inbox and the others), or Settings › Reminders sync › Sync now. Since build 300 the button has a clock ring round it that shows how fresh the last sync is: full just after a sync, emptying over two hours, green for the first hour and yellow after that (and yellow while a sync waits for iCloud), a full red ring when the last sync had conflicts, a grey empty ring when there has never been a sync; while syncing it turns and the ring is full. **Since build 383 there are no words under the ring on the iPhone, and a never-synced ring is orange (before, grey and empty); a ring is green when the last sync was within the hour, yellow when it is older or waits for iCloud, orange when there has been no sync, red for conflicts.** Before that, since build 312 the small words under it said "Not synced" before any sync, then "Synced just now" (under 1 minute), "Synced 5 min ago", "Synced 3 h ago" (under 24 hours), then the date, "Synced 2026-11-09". "Syncing", "iCloud" and "1 conflict" or "2 conflicts" are as before. Before build 312 the words were only a time, such as "10:05", or "Not synced yet". **Since build 352 a tap syncs at once.** Press and hold the button for the menu: **Sync now**, **Show me what would change…**, **Last sync report…** (only when there is a report), a line, and **Sync settings…** (opens Settings at Reminders sync). From build 312 to 351 one tap opened the menu, so **Sync now** took 2 taps. The iPad and the Mac are unchanged. Since build 301 the phone also gives a gentle tap you can feel when a sync finishes: a soft tap when all is well, a warning buzz when it ended with conflicts. The first sync is when iOS asks for permission to use Reminders. Since build 303 the phone also gives a soft tap you can feel when you tick a task done, in any list and on a box in a note; unticking gives nothing, and the Mac gives nothing.

On the phone, a note's own actions — Rename, Archive and Delete — are behind the **⋯** button at the top right of the note (three small rings since build 311; before, three specks). On the Mac they are buttons in the toolbar; since build 312 **Move to Archive** has the word **Archive** beside its picture. The pencil is not in there: it is always on screen.

On the phone, **Browse** opens with a large title. It becomes a small title when you scroll. (Since build 385 **Today** has the heading on the left of the top line too, with no count; since build 384, **Plan** and **Actions** have the heading on the left of the top line instead, like the **Inbox** since build 383.) Since build 310 list screens opened with a slim band in its part's colour (see **How PARAGON looks**); the **Inbox**, **Plan** and **Actions** tabs no longer have it (the same screens opened from **Browse** keep it). The tab bar icons are hand-drawn marks: **Actions** is a ticked list (since build 311; before, an empty ring, which now means an open task only), **Browse** is a folder (before, four squares, which **Areas** keeps), and **Plan** is an upright day line with two blocks on it (before, a calendar page with a tiny clock). The tab you are on has the colour of its screen: purple for **Today**, **Plan** and **Browse**, green for **Actions**, leaf green for **Inbox** (since build 310; before, Apple's blue on every tab). The number on the **Inbox** tab is white on leaf green, not red, because red means overdue or danger. Since build 385 the floating tab bar shrinks while a list scrolls down and returns when it scrolls up (iOS 26 and newer). The phone shows five tabs: **Today**, **Plan**, **Actions**, **Inbox** and **Browse**. **Plan** is the day on an hour ruler and **Actions** is the list of every open task (called **All actions** on the Mac and iPad before build 393). **Browse** holds everything else: Aspirations, Goals, Projects, Areas, Resources, Archive, Calendar, Weekly review, Map, Done, Deleted, and Settings with Help. Since build 312 **Browse** opens with a search field (**Search notes**) at the very top and, under it, one line with the notes you opened last, up to 5; the **Search** row and the **Recent** row lower down are gone (see **Finding things again**). Since build 352 a row **All recent notes** under that line opens the whole Recent list, with **Clear** at the top right. A gear at the top right of **Browse** opens **Settings**; the **Settings and Help** row at the foot of **Browse** is still there too. On the iPhone **Settings** opens with **Help** first (**How it works**, **Words in PARAGON**, **What's new**; the last was called "Version history" before build 315), then **Notes folder** and the rest as before. The version, PARAGON 1.0 (315), is at the foot of **Browse**, and since build 315 also in **Settings › About**; a long press on it shows the **Work** section. On the Mac the same long press is on the **Goals and PARA** heading in the sidebar (named **PARA** before build 314). Since build 312 **Today**, **Actions** and **Inbox** have a round **+** button at the bottom right, just above the tab bar, in the leaf green of the **Inbox**. It opens **New** with **Inbox** chosen, for a quick line into the Inbox. Before, these tabs had a small **+** at the top left. **Plan** keeps its own small **+**. Tap a note to open it and swipe from the left edge to go back. Long-press a task for the task menu. The share sheet in other apps has a PARAGON entry that sends text or a link to the Inbox. Since build 315 a widget or a link that opens **Today** or the **Inbox** changes to that tab and shows the tab's first screen; before, the iPhone stayed on the tab you were on. The **Weekly review** and the other screens that are not a tab open on **Browse**, as before.

## Moving between the tabs

Press a tab in the bar at the bottom to move to it: Today, Plan, Actions, Inbox, Browse. The
**Inbox** tab shows how many lines are waiting in the Inbox.

You cannot swipe sideways between the tabs any more. The swipe made the app crash on the
iPhone, so since build 232 the tabs work the same way as in Apple's own apps.

A drag from the very **left edge** still means *go back*, as it does everywhere in iOS.

**Actions** has its own filter at the top: **All**, **With a date**, **No date** and **Next
actions**.

## The Mac window

Since build 314 (premium review round 7, Mac only; the iPhone is unchanged).

**The sidebar has four groups.**
- **Do**: **Inbox**, **Today**, **Plan**, **Actions**.
- Since build 393 the sidebar has 5 groups (before, 4) and the **Look back** and **Tools** lists below changed: see **Navigation and clarity (build 393)** at the end of **Finding things again**.
- **Goals and PARA**: **Aspirations**, **Goals**, **Projects**, **Areas**, **Resources**, **Archive**. A long press on this heading shows **Work**, as before.
- **Look back**: **Calendar**, **Weekly review**, **Map**, **Recent**, **Done**, **Deleted**.
- **Tools**: **Templates**, **Snippets**, **Tags**.

Before build 314, **Actions** sat next to **Recent** and **Done**; it is now under **Do**. Click any group heading to fold the group shut, and again to open it; a small arrow shows which. PARAGON remembers what you folded. **Tools** starts folded the first time. There is no **Search** row on the Mac any more: the search field in the toolbar replaces it. The iPad keeps the row.

**Go menu shortcuts.** **⌘1** **Inbox**, **⌘2** **Today**, **⌘3** **Plan**, **⌘4** **Actions**, **⌘5** **Aspirations**, and since build 315 **⌘6** **Projects** and **⌘7** **Weekly review**. **⇧⌘P** (**Plan**) and **⇧⌘M** (**Map**) still work.

**Settings › Help** (since build 315) has **How it works**, **Words in PARAGON** and **What's new**, on the iPhone and on the Mac. Since build 330 **How it works** opens a new short guide of about 3,300 words that follows a normal day in 13 parts, and the long text, with the same content, is **Every detail**: **Settings › Every detail**, **Help › Every Detail** on the Mac, and a fourth page in the Help window. Before, **How it works** was the long text, 72,525 words. On the Mac each row opens the Help window on that page; the **Help** menu has the same three. Before build 315 the Mac had only **Words in PARAGON** there. **What's new** lists every version, newest first; before build 315 it was called "Version history".

**A list uses the whole window until you open a note.** These screens are only a list: **Today**, **Weekly review**, **Actions**, **Search**, **Done**, **Deleted**, **Recent**, **Tags**, **Projects**, **Areas**, **Resources**, **Archive** and **Work**. On the Mac they are as wide as the window. Open a note and the list narrows to a column, with the note beside it. Close the note and the list is full width again: press the **Close** button (a small cross) in the note's toolbar, or choose **Go › Close Note** (**⌃⌘↑**, beside Back and Forward on ⌃⌘← and ⌃⌘→). **Inbox**, **Calendar**, **Plan**, **Templates**, **Snippets**, **Aspirations** and **Goals** keep their two parts side by side, because the right side has real content there. Before build 314 the list-only screens were a narrow column with an empty **New…** panel beside it.

**One search field.** It is in the toolbar on every screen. Type in it and **Search** opens with your words; **⇧⌘F** jumps to it. The small **Search notes** field at the top of each Mac list is gone.

## On the iPad

The iPhone app is also an iPad app. Install it from TestFlight on the iPad in the same way.

The iPad shows the Mac's three columns, not the iPhone's tabs: the sidebar, the list, and the note. The build 314 changes to the Mac window (four sidebar groups, full-width lists, one toolbar search field) are for the Mac only. The iPad keeps its sidebar **Search** row and its list fields.

- **Settings on the iPad (since build 323).** Two ways in, in both positions of the iPad: the gear at the top left of the left-hand list, beside the name **PARAGON**, and the row **Settings** at the end of the list, under **Tools**, above the version line. The sync ring at the foot of the list still opens Settings at the sync part. Before, on an iPad held upright, the sync ring was the only way in. The iPhone has **Browse › Settings**; the Mac has **PARAGON › Settings…** (⌘,).
- **In landscape** (wider than tall), all three columns fit on the screen, side by side. On the iPad mini the note column is about as wide as an iPhone screen.
- **In portrait** (taller than wide), iPadOS decides how the columns are shown. PARAGON is made for the iPad in landscape.

Since build 316 the toolbar over an open note has a **Find in note** button (a magnifying glass, right after the pencil). See **Find in a note**.

## Widgets

Four widgets on the Mac (five since build 326, with the wide **Today** widget where the Mac offers its size; the iPad has it too). On the iPhone and the iPad, four for the Home Screen and one for the Lock Screen (since build 317; before, three, and none for the Lock Screen). Since build 317 **Today's plan** is on the iPhone and the iPad too, and you can tick a task on **Today's actions**.

**On the Mac**: click the date and time at the right of the menu bar to open Notification Centre, scroll to the bottom and click **Edit Widgets**. Search for **PARAGON** and drag one in. You can also right-click the desktop and choose **Edit Widgets**, which puts the widget on the desktop itself.

**The first time after an update, PARAGON may not be in that list.** macOS only learns about a new widget once the app it came with has run. Open PARAGON, quit it with ⌘Q, open it again, and look in **Edit Widgets** once more. If it is still missing, restart the Mac: macOS keeps its own list of known widgets and that list is stubborn about new ones.

**On the iPhone**: press and hold the Home Screen, press **+** at the top, search for **PARAGON**, and pick one.

**Today's actions** is the same list the planner shows: everything due today or earlier, then your next actions. Each line shows the note it lives in and, under it, **what it serves** — the goal in gold, or the area in pink. It comes in three sizes; the small one shows three lines, the medium four, the large seven.

**Ticking a task on Today's actions** (since build 317; iPhone, iPad and Mac). In the medium and the large size each line starts with a tick circle, in the colour of the task's kind of note.

- Press the circle and the line is ticked at once: the circle is ticked, and the words turn grey with a line through them.
- Press the rest of the line and its note opens, as before.
- Press a ticked circle again and the tick is taken back. This works until PARAGON has written the tick.
- The small size has no tick circle. The whole small widget opens **Today**.
- **The widget does not write into your notes.** It leaves a short line in a small file that the widget and PARAGON share. PARAGON itself writes the tick into the note: when it starts, when it comes to the front, and every 10 seconds while it is open.
- So on the Mac, with PARAGON open, the tick is in the note within about 10 seconds. On the iPhone, with PARAGON closed, the tick waits until you next open PARAGON. Until then the widget shows the task as ticked, but the note, Apple Reminders and your other device still have it open.
- When the tick is written, the line leaves the widget, and PARAGON says "Ticked on the widget: Book the hotel", or "3 tasks ticked on the widget."
- It is written the same way as a tick in the app: what you are typing is saved first, a repeating task gets its next copy, and Reminders follows at the next sync.
- A tick only lands on the task you pressed. If that task is gone, already done, or cannot be told apart from another task with the same words and date, the tick is dropped and nothing else is ticked. The task then shows as open again on the widget.
- If the note is still coming from iCloud, or iCloud holds a newer copy of it, the tick waits.
- After an update from an older build, the tick circles show once you have opened PARAGON one time.

**Overdue is orange in the widgets** (since build 424, the app's one colour of late; red in builds 352 to 423), as in the app's task rows: "2 over" in **Today's actions**, an overdue date on a line, the **overdue** number in **What is waiting**, and the **Overdue** list in **One list**.

**What is waiting** is four numbers (since build 325 the date or the deadline counts for due today and overdue): due today, overdue, waiting in the Inbox, and due for a look. A zero is grey and a number that wants you is in its own colour, so the one to read finds you first. The Inbox number is leaf green (since build 310; before, amber).

**One list** (since build 316) is a small widget for one list. It shows the list's name and mark, one big number, and a few words, like "3 due today" or "Nothing overdue". A press opens that list. Choose the list with the widget's own **Edit Widget** (hold the widget on the iPhone, right-click it on the Mac): **Today**, **Overdue**, **Inbox** or **Review**. It starts as **Today**. You can place one for each list. A zero is grey, as on **What is waiting**; the words at zero are "Nothing due today", "Nothing overdue", "The Inbox is empty" and "Nothing for a look". **Today** and **Overdue** open **Today**, **Inbox** opens the **Inbox**, and **Review** opens the **Weekly review**. It comes in the small size only.

**Today's plan** shows your plan for today. Since build 317 it is on the iPhone and the iPad as well as on the Mac (before, on the Mac only). It comes in three sizes. At the top it says **Today's plan**. Under that, in big copper brown letters (before build 365, orange), is the plan block you are in now, or else the next one, for example **Swim**. Under the name, a few words say when it is: **Now · 20 min left**, **Now · until 11:00**, **in 25 min** or **at 14:00**. Under that, in grey, comes the block after it, like **Then 11:00 Write the report**.

- The big line is made from your plan blocks only. It names the same block as the **Now** and **Then** lines on **Today**. Your calendar events are never in it.
- The medium widget has a small ruler of the next three hours on its right, and the large one has a ruler of six hours below the words. The small widget has the words only.
- The ruler has two lanes, like **Plan**: **Calendar** on the left and **Time blocks** on the right. A plan block is a copper brown box with an edge (before build 365, orange). A calendar event is a purple outline with no fill. When your desktop is not in front, macOS draws widgets in grey, and then the shape still tells them apart.
- The thin blue-grey line with a short upright notch at its start is the time right now (before build 352, a dot).
- The words and the line move by themselves, also when PARAGON is closed. The widget has a new picture ready for every minute of the next hour, and then for every quarter hour. macOS decides when it really draws them. If it is late, the line and **at 14:00** stay right, and **in 25 min** can be up to a quarter of an hour old.
- A block that you also put into Apple Calendar shows in both lanes, as it does in **Plan**. The big line uses the block only, so it never shows it twice. Two events at the same time are drawn on top of each other in the small ruler.
- On a day with no blocks it says **No blocks planned today** and **Click to plan the day** (on the iPhone and the iPad: **Tap to plan the day**). After the last block it says **Nothing more planned today**.
- Click it and PARAGON opens on **Plan**, on today. If PARAGON already has its window open, the click uses that window and brings it to the front. It does not open a second window.
- If you add, move or remove a block in **Plan**, or an event changes in Apple Calendar, the widget follows after a few seconds.
- The Calendar lane needs **Show the day's events in Today and in daily notes** to be on in Settings, and Calendar access to be allowed. If not, the lane says **Calendar not shown**, on the medium widget inside the lane and on the large one above it. The widget never asks for Calendar access: that question belongs to PARAGON itself.
- On an iPhone that shows its widgets tinted or clear, the block's name and the plan blocks take the tint and the calendar's outlines stay plain. So the 2 lanes can still be told apart.

**Today, wide** (since build 326) is a widget for the iPad, in the extra-large size. PARAGON also offers it on the Mac, where macOS has that size. It shows the two widgets you already know side by side: on the left **Today's actions** (what is due today or earlier, then your next actions, each with its tick circle), on the right **Today's plan** (the time block on now or next, and the next hours with your blocks and calendar events). Tapping a line opens its note, tapping the plan opens **Time Blocks**, tapping anywhere else opens **Today**.

- **Left: today's tasks.** The tasks due today and the overdue ones (date or deadline, as in **Today's actions**). Each line starts with a tick circle that works exactly as on **Today's actions**: press it and the line is ticked at once, and PARAGON writes the tick into the note when it next runs (see above). Press the rest of the line and its note opens.
- **Right: today's plan.** The day's time blocks, in order, with their times, as in **Today's plan**. Press a block and PARAGON opens on **Plan**, on today.
- With no tasks the left side says so, and with no blocks the right side says **No blocks planned today**.
- To add it: on the iPad, press and hold the Home Screen, press **+**, search for **PARAGON** and pick the wide one. On the Mac, **Edit Widgets**, as above.

**Due today** (since build 317) is a widget for the Lock Screen of the iPhone and the iPad. It comes in 3 shapes.

- Round: the number of open tasks due today or earlier (date or deadline, since build 325), with the word "due" under it. At zero it shows a drawn tick.
- Wide: 1 line in words, for example "3 due today", and under it your next 2 actions (the first 2 lines of **Today's actions**). With no actions it says "Nothing due, nothing waiting".
- The line above the clock: words only, for example "3 due today".
- The words are "3 due today", "3 due today, 1 overdue", "2 overdue" or "Nothing due today".
- If PARAGON has written nothing for today yet, it says "Open PARAGON" and never shows yesterday's number. The round shape then shows the sun mark and no number.
- A task you ticked on a widget is already left out of the number and the lines.
- A tap opens PARAGON on **Today**.
- To add it: hold the Lock Screen, press **Customise**, choose the Lock Screen, press the widget area, and pick PARAGON.

Clicking or tapping a widget opens PARAGON, and since build 315 it opens the right place. A press on a line of **Today's actions** opens that action's note. A press on a number of **What is waiting** opens its list: *due today* and *overdue* open **Today**, *in the Inbox* opens the **Inbox**, *for a look* opens the **Weekly review**. Anywhere else on these two widgets opens **Today**. Overdue has no screen of its own: it lands on **Today**, and if the **Overdue** part is folded there, it stays folded. The small size can open only one place (Apple's rule): small **Today's actions** opens **Today**, and small **What is waiting** opens the first of its four lists that is not empty. **Today's plan** opens **Plan**, as before. Before build 315 a press only opened PARAGON, wherever it was.

Each side is fed by the app on that machine: the Mac widget by PARAGON on the Mac, the iPhone widget by PARAGON on the iPhone. They can therefore show slightly different things for a moment, until both apps have seen the same notes through iCloud.

### How they get their information

The widget never opens your vault. It cannot: the vault is a folder you chose, and only the app itself is allowed to open it.

Instead, **PARAGON writes a short summary for the widget a few seconds after a change that the widget would show**, and the widget reads only that. These changes reach it: you tick a task, you change a task's date, you add a task that is due today or is a next action, a line comes into the Inbox or leaves it, a sync finishes, or a file arrives from iCloud. Two more changes reach it (since build 317 on the iPhone too, before on the Mac only): you add, move or remove a plan block, or an event today changes in Apple Calendar. A change that the widget does not draw writes nothing. So:

- The widgets are right as of the last time the app noticed a change.
- The few seconds are on purpose. While you type, PARAGON waits until you stop. When you leave PARAGON for another app or the Home Screen, or quit it, it writes at once. It writes only when the widget would show something different.
- **After midnight** the widgets move on to the new day by themselves, as long as PARAGON is running.
- **Open PARAGON once after installing**, or the widget has nothing to read yet and says so. On the Mac that means PARAGON on the Mac; on the iPhone, PARAGON on the iPhone.
- If PARAGON has not seen today yet — it was not running at midnight and you have not opened it — the widget says **"Nothing since you last opened PARAGON"** rather than showing yesterday's list as though it were this morning's.
- When there is genuinely nothing due and nothing waiting, it says that too. An empty widget and a widget with nothing to say are different things, and it never leaves you guessing which one you are looking at.

The widget never writes into your notes, and nothing about your notes leaves the machine it is on. Since build 317 one thing is written by the widget: a tick on **Today's actions** leaves a short line in a second small file, `widget-ticks.jsonl`, in the same shared folder, and PARAGON itself then ticks the task in its note (see **Ticking a task on Today's actions** above). The plan is in the summary too: the titles of today's plan blocks and today's calendar events are kept in the same small file, which stays on this device, inside PARAGON's own shared folder. Since build 317 PARAGON on the iPhone writes them too, because the iPhone now has the **Today's plan** widget. The events are written only when PARAGON already has Calendar access and shows events.

### When the app asks for a vault folder

If PARAGON shows the welcome screen with **Choose your notes folder…**, it has no folder open. A
widget on that device stays empty, because the app writes nothing for it to read.

If PARAGON knows the folder you used last, the first button is **Open <your folder> again**.
That is the way back. If it could not open that folder by itself, it says so in orange above
the buttons: the folder may have been renamed or moved, or iCloud may not have it on this
device yet. Pressing the button again after iCloud has caught up is usually enough.

**Choose a different folder…** is the second button, for when you really do want another vault. Since build 308 PARAGON looks into the folder you choose before it opens it, says how many notes it has or that it is not a vault yet, and waits while iCloud is still listing it; see **Your vault**.

### When a widget looks empty

Every widget carries one small grey line at the very bottom, for example **PARAGON 315 ·
written 09:41**. It is there so that a widget can never be a blank box with no explanation.
Read it like this:

- **written 09:41** — the widget is working. 09:41 is the time of the last change that PARAGON passed on to it, not the time of the last look, so an old time is normal when nothing has changed. If the rest of the widget is empty, there is genuinely nothing due and nothing waiting.
- **nothing written yet** — the app has not written a summary on this phone. Open PARAGON once.
- **shared folder missing** — the widget cannot reach the small file the app writes. Nothing
  you do on the phone will mend this; it has to be fixed in the build. Tell me and I will.
- **Open PARAGON once and your plan appears here** — on **Today's plan**: the file has no plan in it yet, because it was written by an older build. Open PARAGON once.
- **no line at all, a completely blank box** — the widget itself is not running. That is also a
  build problem, not something you can fix yourself.

**Settings › Widget** says the same thing from the app's side: whether the shared folder was
found, when the summary was last written (that is, when something the widget shows last
changed), and how many actions are in it. On the Mac a line **Today's plan** says what that widget has to draw, like **3 blocks · 2 events** or **3 blocks · Calendar not shown**. There is a **Write it again now** button for when you
want to be sure. It writes at once, even when nothing has changed.

## Mac and iPhone together

Keep the vault in iCloud Drive and pick the same folder on both devices. iCloud carries the files across. Each device syncs with Reminders on its own.

### How iCloud moves the files

There is no PARAGON server. Everything the app knows lives in the markdown files in your vault folder, and iCloud is what copies those files between the Mac and the phone — the same way it does for any other folder in iCloud Drive.

That has one consequence worth knowing. iCloud does not push every file to every device the moment it is written. It tells the other device that a file exists and leaves the contents behind until something asks for them. Until then there is only a marker where the file should be: the name is reserved, but the note is not really on the phone yet. This is normal iCloud behaviour, and it is why "Optimise storage" on a phone with little space left can leave a lot of your vault as markers.

The app therefore asks. When it starts, when you open a vault, and once a minute while it runs, it looks through the vault for anything that has not arrived and asks iCloud to fetch it. A few seconds later the file is there and the app reloads by itself. You do not have to do anything. Since build 308 a re-read reads only the notes that changed and runs in the background, so the screen does not stop for it, however many notes you have.

**PARAGON never waits for iCloud while it starts.** It opens at once with the notes that are on the device and fetches the rest in the background, the Inbox and today's note first. While notes are still coming, a short orange line says how many — at the foot of the sidebar on the Mac, at the top of **Today** on the iPhone — with a button, **Ask iCloud again**. If the Inbox note itself has not arrived, the Inbox says **Still coming from iCloud** instead of **Inbox zero**. A capture that cannot be filed yet is kept and filed when the note arrives.

Some things wait until every note is here, because they reach across the whole vault. **The Reminders sync waits by itself**: if you press **Sync with Reminders** (or the timer starts a sync) while notes are still arriving or being updated, nothing goes wrong and no alert appears. PARAGON remembers the sync and starts it as soon as the first re-read of the vault finds every note here. If you pressed the button, a short note says "Notes are still arriving from iCloud. The sync starts by itself as soon as they are here."; a sync from the timer waits quietly. Since build 301 the foot of the sidebar on the Mac and iPad (under the orange iCloud warning, if that is there too) shows the same **clock ring** as the iPhone's sync button (build 300), and no longer the pill that said "Synced at 10:55" (a pill since build 292, before that a grey line). It is a small ring, 22 points wide, round the hand-drawn sync mark, with a short word beside it. The ring is full just after a sync and empties over two hours, like a clock running down. It is green for the first hour and yellow after that, and also yellow while a sync waits for notes from iCloud. It is a full red ring when the last sync had conflicts, and a grey empty ring before any sync since the app started. While a sync runs the mark turns and the ring is full. The word beside it is the time of the last sync today (**10:55**), **Yesterday**, the day (**2026-11-09**), **Syncing**, **iCloud** (waiting for iCloud), **Not synced yet**, or **2 conflicts** (**1 conflict**); warnings ("worth knowing") do not change the colour. On the Mac and iPad one press syncs now; right-click (press and hold on the iPad) opens the menu **Sync now**, **Show me what would change…**, **Last sync report…** and **Sync settings…** (opens Settings at **Reminders sync**). The iPhone's button at the top right looks and works the same way: the Mac, the iPad and the iPhone now show the sync alike. It never runs over half a vault or over an older copy of a note, and closing the vault forgets a waiting sync. The sync rehearsal, renaming or removing a tag everywhere, renaming a note with its links, and restoring a backup still say why they cannot start and ask you to try again in a moment. The same is true while iCloud is bringing a newer version of a note that is already on the device. The widget also keeps its last complete picture until every note is here.

### When something takes a moment to arrive

Make a note or a template on the Mac and it usually appears on the phone within seconds of opening the app. If it does not, it is nearly always one of these:

- The phone has no connection, or is on a network that is being slow. iCloud is doing nothing until it can.
- The Mac has not finished uploading. Look at the file in Finder: a small cloud with an arrow means it is still on its way up.
- The phone app has been open the whole time and is between checks. Switch away and back, and it looks again.

While a template is on its way, the Templates list names it and says "coming from iCloud" instead of pretending it is not there.

### If a file seems stuck

Open the Files app on the iPhone, find your vault folder, and tap the file once. That is the same request the app makes, and it usually settles it. If a whole folder looks empty on the phone but is full on the Mac, check that both devices point at the same folder under Settings › Notes folder, and that iCloud Drive is switched on in iOS Settings.

### Editing the same note on both devices

The app checks every few seconds whether files changed outside it and reloads them. It never writes over a newer file.

**If you were typing in a note that changed elsewhere at the same time (since build 308).** The editor remembers which version your text started from. When the two devices changed **different lines**, also lines next to each other, PARAGON keeps both changes in the one note, shows no message, and you have nothing to do. When both changed **the same line**, your text is saved as a copy named "… (conflict date time).md" next to the note, the note shows the other version, and a message says: "Trip" was changed outside the app while you were editing it. Your version is saved as "Trip (conflict 2026-11-06 2040)" next to it; the note now shows the other version. Merge those two by hand; it is rare. The hidden mark the Reminders sync puts on a task does not count as a change: a task typed right under one the sync has just marked is simply kept. The copy is not synced to Reminders while it has "(conflict …)" in its name, so its tasks are not there twice. (Before build 308 your text was always set aside as a copy, even when the lines were different.)

**Versions parked by iCloud (since build 308).** When both devices save the same note at nearly the same moment, iCloud keeps one version and parks the other where no app shows it. PARAGON looks for parked versions after each re-read, for the notes that changed, and every 10 minutes for all notes. It saves each one beside its note as "… (conflict date time).md" and tells you: "Trip" was changed on two devices at the same time. The other version is saved as "Trip (conflict 2026-11-06 2040)" next to it. With several notes: 3 notes were changed on two devices at the same time. The other versions are saved next to them, with "(conflict …)" in their names. A parked version that is the same as the note makes no copy. Open the copy, take what you need, and delete it.

A note that has not arrived yet is treated as a note that exists. The app will not make a fresh empty one in its place, which would leave you with two versions of the same note for iCloud to argue about. If you open one before it has landed, it says so and you can try again a moment later. If **Close the day** cannot save your line because today's note is still coming, it stays open with your words in it and says so; press **Done** again in a moment. If the note then turns out to have a line already, written on your other device, that line is kept and your words go below it. The goal for the week and **Plan** work the same way: nothing you typed is thrown away, and the box stays open until it can be saved. While a week's note is still coming, its goal box says so in orange and cannot be pressed. If the goal was changed on your other device while you were typing, the box does not write over it: a message says what the goal now is, your words stay in the box, and pressing **Done** again puts yours in its place.

## Getting new versions

Both apps come from TestFlight. When a new build is sent, TestFlight tells you and you press
Update: on the iPhone in the TestFlight app, on the Mac in TestFlight for Mac. The Mac app
lives in your Applications folder like any other app.

To see which version you have, look at **Settings › About**: **Version** says, for example, 1.0 (317). Since build 316 the technical lines are behind the row **Details** under it, closed at first: open it to see **Device id**, which you can copy, and one sentence about how the sync keeps its links. To read what a version changed, open **Settings › Help › What's new** (called "Version history" before build 315). Since build 316 a date in its headings is written like 2026-11-13. It lists every version, newest first.

## Keyboard shortcuts

- **All keys** (since build 381): ⇧⌘? (Shift-Command-?), and since build 394 also ⌘K (as in the other apps), opens a window with every key in small topic cards, or press Settings › Help › **All keys** (it did not open with the key in build 381; fixed in build 382). The cursor starts in the search field; **Tab** goes to **Help** (PARAGON's keys are fixed, so there is no Open Settings button); **Return** or **Escape** closes it. **Help** in that window opens How it works. ⇧⌘? no longer opens How it works. Since build 394 the window uses the shared keys page, and since build 397 page 1.1.3: it fits an upright iPad beside the sidebar and an iPhone (one column, scrolls, **Done** whole); before it was held 680 points wide and was cut, and build 394 still showed it cut on an iPhone.
- **Escape** closes an edit window without saving (Cancel). **⌘S** saves it (in **New** too). **Tab** moves to the next text field.
- ⌘N new entry, ⇧⌘N quick capture, ⇧⌘F search everywhere, ⇧⌘R sync with Reminders
- ⌘F Find in Note, ⌘G Find Next, ⇧⌘G Find Previous (since build 315; Mac)
- A key for quick capture from any app, if you chose one in **Settings › Quick capture** (since build 315; Mac): ⌃⌥Space, ⌃⇧Space or ⌃⌥⌘Space
- Go menu (since build 314): ⌘1 Inbox, ⌘2 Today, ⌘3 Plan, ⌘4 Actions, ⌘5 Aspirations, and since build 315 ⌘6 Projects and ⌘7 Weekly review; ⌃⌘↑ closes the open note (the list goes full width again)
- ⌃⌘← back to the note you came from, ⌃⌘→ forward again
- ⌘-click a link in a note: opens a `[[link]]` to another note and, since build 339, a `[words](address)` link (Mac)
- ⌘⌫ delete the open note (it waits in Deleted)
- ⌃⌘D copy diagnostics, a log you can paste when reporting a problem
- One click on the sync ring (since build 312; before, a right-click) shows **Sync now**, the sync preview and the last report

## The launch check

Since build 305, before every upload to TestFlight, the iPhone app (in the simulator) and the Mac app are started with a test vault and watched for 20 seconds. If either one is still busy (the processor working hard) or has stopped, the upload is stopped, so a build that hangs at start does not reach you. A screen test does the same check on the automatic test runs. You do not see it in the app.

Since build 326 the same step also runs the rule tests (the tests of PARAGON's core, not the screens) before every upload. If one fails, nothing is uploaded.

## When something looks wrong

Help › Copy Diagnostics (⌃⌘D — control, not option) copies a short log: the build number, what was clicked, which section and note are open, and the window layout. Paste it into the chat with the developer. The version is also shown, as PARAGON 1.0 (315), at the foot of the Mac sidebar and at the foot of **Browse** on the iPhone, and as **Version** in **Settings › About**.

## Exact details (build 325)

- **Overdue.** A task is overdue when min(do-day, deadline) is before today. With only 1 of the two, that one is used. With none, the task is never overdue.
- **Due today.** A task is due today when min(do-day, deadline) is today.
- **Where it applies.** **Today** (**Overdue** and **Due today**), the widgets (counts and red rows, including the Lock Screen widget), the **Weekly review** step "2. Reschedule or drop overdue tasks", a project's health and its "overdue" count, the shortcut answer **What Is Due Today?**, the suggestions of **Start Focus**, and the actions in **Plan**.
- **Close the day.** It goes by the do-day only: it moves tasks whose do-day is today or earlier. Moving a task never changes its deadline, so a task kept by its deadline can show again as overdue or due today.
- **Before build 325.** Everything went by the do-day only. A passed deadline made only the red flag on the row.
- **Devices list.** An iPhone or iPad writes its model name in its small file in `.ams-para/devices/`, for example "iPad mini".
- **Own folder.** The folder **PARAGON** in iCloud Drive is made by **Copy my notes**, not when the page is opened.
- **Note deleted before the copy.** It is not brought back by a device that follows late.

## Exact details (build 326)

- **Where.** **Settings › Safety**, the first group in Settings on the iPhone, the iPad and the Mac. It holds one summary line and, behind **Details**, five lines. It writes nothing and changes nothing.
- **Summary line.** "Everything is safe" with a green tick when no line is amber. Otherwise "N things to look at" in amber, N being the number of amber lines (1 thing to look at when N is 1).
- **Devices line.** It reads the small files in `.ams-para/devices/`, one per device: build number, model name and the day last seen. A device last seen more than 60 days ago is not counted. "All N devices run PARAGON B" when every counted device has the same build B. When a device has a lower build than the highest one, the line is amber and names it: "<device> runs PARAGON <build>, the newest here is <B>. Update <device> in TestFlight."; for this device "This device runs PARAGON <build>, <other> runs <B>. Update this device in TestFlight."; for two or more "N devices run an older PARAGON than <B>. Update them in TestFlight." With one device only: "Only this device uses these notes (PARAGON B)." This device always counts with the build that is running, whatever its own small file still says. The rule is `SafetyCheck` in Core (`SafetyCheckTests`).
- **Inside copies line** ("Copies in the notes folder"). The newest copy in the notes folder's backups: "Newest copy: 2026-11-16 10:21." Amber when there is none ("No copy has been made yet.") or when it is more than 2 calendar days old ("The newest copy is 3 days old (…).").
- **Outside copy line** ("Second copy, outside"). When this device last made its second copy outside the notes folder. Same words and the same 2-day rule.
- **Conflict copies line.** Counts (a) notes whose name ends in "(conflict YYYY-MM-DD HHMM)" and (b) notes iCloud parked as "name 2" … "name 9" when a note "name" also exists in the same folder. Green with "No conflict copies" at 0. Amber with the number and the names otherwise.
- **Reminders sync line.** "Last sync: 2026-11-16 12:36, no conflicts.", or "Not synced yet since PARAGON was opened." (not a fault). Amber when the last sync reported conflicts: "The last sync had 2 conflicts."
- **The amber dot.** A 7-point amber dot on the Settings gear (iPhone Browse, iPad sidebar) whenever the summary line is amber (since build 352 a 12-point amber badge with a white !, see **Exact details (build 352)**); on the Mac the line `sidebar.safety` at the foot of the sidebar. Identifiers: `settings.safety.summary`, `settings.safety.line.devices` / `.insideCopy` / `.outsideCopy` / `.conflictCopies` / `.sync`, `safety.dot`. One screen test: `testSettingsHasTheSafetyLineAndItsDetails`.
- **Today, wide widget.** The extra-large widget size (`systemExtraLarge`), on the iPad, and on the Mac where macOS offers it. Kind `ParagonTodayWide`, name "Today, wide". Left column: **Today's actions** at its large size, each line with its tick circle. Right column: **Today's plan** at its large size, with the ruler of the next 6 hours. It reads the same small summary file as the other widgets and decides nothing of its own. A line opens its note, the plan opens **Time Blocks**, anywhere else opens **Today**.
- **Release script.** `Tools/ship.sh` now runs the Core package tests (the rule tests) before every upload, in addition to the launch check. If one fails, it prints that nothing was uploaded and stops.
- **Automatic tests.** The runs on GitHub use the macOS 26 test Mac (`macos-26`). The goal number curve's label uses the smallest size of the type scale. The Mac screen tests start without the windows of the run before (`-ApplePersistenceIgnoreState YES`): a Map window brought back by macOS had covered the sidebar.

## Exact details (build 327)

- **Where.** iPhone only, in every list that draws tasks on coloured cards: **Today**, **Actions**, **Inbox** and the lists opened from **Browse**. The iPad and the Mac are unchanged.
- **What you see.** When a row is ticked, or leaves by a swipe (**Done** from the left, **Tomorrow** from the right), only its words fade. The card keeps its colour for 0.6 seconds, and the rows below close up over it. Before (builds 318 to 326) the row faded together with its part of the card and the page showed through as a pale band for about 0.25 seconds.
- **The tick.** The circle shows filled for 0.1 seconds (build 325), then the row leaves and the card is held.
- **The first row of a card.** The rounded top corners stay round (26 points on iOS 26, 10 points before).
- **The last row of a card.** Nothing is held: the card really ends higher afterwards, so the row fades as before.
- **Reduce Motion.** With it switched on in the iPhone's settings nothing moves, as before.
- **Checked.** Filmed on the iPhone simulator at 60 pictures a second, before and after, for a middle row and for a first row. Not filmed: the last row, night mode, a swipe, a real iPhone.

## Exact details (build 328)

- **Where.** The Map (**Browse › Map**) on the iPhone and the iPad. The Mac's Map is unchanged.
- **What you see.** The Map opens at once and shows the whole map. Before (builds 316 to 327) it could freeze the app. On the iPhone the map sits in the middle of the page, not at the top.
- **Seen.** On the iPhone simulator with the small set of test notes. Not known: whether it also froze with real notes on a real iPhone.
- **Automatic tests.** The iPhone screen tests run to the end (59 tests, about 30 minutes here). The iPad walk-throughs pass. On the Mac 43 of 65 screen tests pass; 22 still fail on GitHub, most because the app is not the front window when the test clicks. The time limits of the test jobs are 90 minutes (iPhone) and 75 minutes (Mac).
- **Unchanged:** every note, copy and sync rule.

## Exact details (build 329)

- **Rule.** `StartScreenRule` (Core, `Model/StartScreenRule.swift`). `Opening`: `byHand`, `link`, `shortcut`, `reminder`, `systemSearch`, `test`. `shows(_:)` is true only for `byHand`. `dayLine` is "Monday 2026-11-16" (`DayWords.withWeekday`). Since build 346: `weekdayLine` ("Friday") and `dateLine` ("2026-11-20") are the two lines of the screen; `dueLine(_:)` is "3 due today" or "Nothing due today"; `inboxLine(_:)` is "1 in the Inbox" or "Inbox empty". No hint and no version on the screen. `versionLine` is "1.0 (329)" (Settings). Tests: `StartScreenRuleTests`.
- **Numbers.** Due is `SidebarCounts.dueByToday`: open tasks due today or earlier, deadlines included, archive left out. Inbox is the open tasks in the Inbox note. Both are shown once the notes have opened; until then only the day.
- **View.** `StartScreen` in `App/Paragon/Views/StartScreen.swift`, identifier `start.screen`. `AppModel.startScreenUp` and `leaveStartScreen(_:)`. It stays until a tap (Mac: a click or any key). It does not time out. A widget line, a note link, a Siri or Shortcuts action, a reminder press or a system-search note leaves it at once or never shows it. Coming back from the background does not show it again.
- **Welcome page.** While PARAGON finds its own folder at a start (`ownFolder.opening`), `WelcomeView` draws only a `ProgressView` "Opening your notes…" (`welcome.opening`). The welcome page itself ("PARAGON", the text about choosing a folder) shows only when there is no notes folder, and it carries the app icon as a tile (`AppIconTile`, 64 pt) in place of the four coloured squares of the logo before build 311. `IconDrawing` draws the icon's tick and three squares from the numbers in `Tools/make_icon.py`.
- **Screen tests.** They start without the start screen (the test vault counts as `.test`). One new screen test asks for it with the launch argument `-paragon-start-screen` and taps it away.
- **iPad walk-through.** On its side it presses a sidebar row up to three times when a press changed nothing (GitHub run 43893159835, step "landscape 07 All actions"). Tests only.

## Exact details (build 330)

- **Someday, the tag.** `#someday` on the task's line (`Someday.tag`). **Someday** on the task menu calls `AppModel.setSomeday`; it takes off the date, the time and the `#next` mark and keeps a deadline. **Not someday any more** takes the tag off. A someday task is never a project's next action. The message after putting one aside: Put aside for someday. Since build 393 that is the whole message, with a **Show** button that opens **Actions** (before: "Put aside for someday. Find it in All actions under Someday.")
- **Someday in Actions.** A new box **Someday** in the **Mark** row. Without it ticked, someday tasks are left out, even when no other box is ticked. `#someday` is not among the boxes under **Tags**.
- **Step 3 of the Weekly review: "3. Thin out the loose tasks".** (Step 9 in build 330, moved to step 3 in build 331, so the old steps 3 to 8 became 4 to 9; the remembered open steps are mapped once, flag `reviewStepsRenumbered331`.) Right after step 2. Loose tasks: open, no date, no deadline, not a waiting-for line, not someday, not a subtask, not the next action of their project, not in the Inbox, not in a note that is archived, ended or on hold. The heading counts all of them. 10 are shown at a time (`Someday.shownAtOnce`), from the notes whose file was last changed longest ago. Answers under each task: **Today** (today's date), **Someday**, **Drop** (crossed out, line kept). Identifiers: `review.part.3`, `loose.today.<title>`, `loose.someday.<title>`, `loose.drop.<title>`. With none: **No loose tasks**. It never opens by itself and never counts as something still to do.
- **Rename, Archive and Delete.** `Vault.stopIfNewerOnDisk` runs in `rename`, `archive` and `moveToDeleted`. A file newer than the held copy stops the action, the notes are read again (`AppModel.readAgainAndSay`) and the message says the note “was changed on another device a moment ago, so it was not renamed / archived / deleted. The newer version is here now. Look at it, then try again.” A note still being updated from iCloud: “is being updated from iCloud, so it was not archived. Try again in a moment.” (`AppModel.stopsWhileUpdating`). Tests: `NewerOnDiskTests` (3).
- **Deleted.** A note whose "deleted" date cannot be read counts its 30 days from the day its file was last written. The list is read again only when the folder's names changed.
- **Restore.** A restore puts back the Reminders sync memory from the day of the copy, with the notes. Looked at in build 330 and kept: notes and memory go back together, and what changed in Reminders since then comes in again at the next sync.
- **Search and Calendar.** Search keeps its result until the words, the notes, the pictures' words or the day change (`AppModel.searchHits`). The month in Calendar counts its 35 to 42 days in one walk through the tasks (`NoteIndex.dayOverviews(for:)`, test `DayOverviewsTests`). Looking through the notes for their pictures runs in the background.
- **Words.** Overdue count while picking: no exclamation mark, evening colour (before build 335, the capsule in Start the day). **Today**: the **Overdue** heading in the evening colour; from 10 overdue tasks one line above them. Late review: Last weekly review: 9 days ago. Whenever you are ready. **Close the day**, nothing ticked: No task was ticked off today. That is a day too. After **Review done**: That is enough for this week (`review.done.enough`). Tests: `SomedayTests` (3).

## Exact details (build 331)

- **Filing order.** `FilingOrder` (Core, `Model/FilingOrder.swift`). `offer(for:places:recentPaths:)` gives `Offer { suggested, recent }`. `suggestedLimit` 2, `recentLimit` 3, `rememberedLimit` 8, `shortList` 6: with `places.count` of 6 or fewer the offer is empty and the screen shows only the list. A place's score is the number of telling words it shares with the line (3 letters or more, lower case, a plural "s" taken off, the little words left out; Swedish and German little words too). Places with a score of 0 are never suggested. Order: highest score, then position in the whole list. **Recent** takes the remembered paths in order, skips a path already suggested, a path seen twice and a path that is no longer a place, and stops at 3. `remembering(_:in:)` puts the filed-to place first, once, and keeps at most 8. The screen tests use `shortList: 0`, because their notes have two places only. Tests: `FilingOrderTests` (2), and one screen test for the groups on the iPhone, found by identifier.
- **Reminders: a task found gone.** `SyncState.goneSince` is a list, per device, of task id to the time a sync first found that task's line gone from a note that was read. `SyncEngine.goneGrace` is 120 seconds (`standardGoneGrace`). `hasBeenGoneLongEnough` is true when `goneSince` holds a time at least 120 seconds old. First sync: it writes the time down if none is there, counts the reminder in the report as waiting (`remindersWaitingToGo`) and keeps the reminder and the link. A later sync with the task still in no note and the time 120 seconds old or more: the reminder is deleted and the link dropped. A task that is back in some note: the reminder stays and the written-down time is forgotten when the list is cleaned. Sync memory written by an older build has no such list and reads as empty. **Build 332: removed here.** Core `RemovedHere` (`Sync/RemovedHere.swift`): `ids(before:after:elsewhere:)` and `ids(before:after:all:)` give the task ids that were in a note before a save and are in no note after it; `remembered(_:adding:nowInNotes:limit:)` adds them and forgets those that are back in a note, keeping at most 500 (limit 500). `AppModel.removedHere` (a set of task ids) is kept in UserDefaults under `sync.removedHere`. `AppModel.rememberRemovedHere(before:after:)` is called from `save(_:)` and from `saveText(_:forNoteAt:startedFrom:)`; there it compares what the editor started from with what it holds, so a line the other device removed is never counted as removed here. `syncNow` hands the set to `SyncEngine.removedHere` and clears it. For an id in that set `hasBeenGoneLongEnough` is true at once; the other tests stay (the id is in no note, and the note it was in was read). Tests: 4 new in `MovedTaskAcrossNotesTests` (6 in that class): `testATaskDeletedOnThisDeviceLosesItsReminderInTheFirstSync`, `testATaskGoneByAnotherDevicesChangeStillWaits`, `testATaskMovedOnThisDeviceIsNeverTakenForADelete`, `testWhatWasRemovedHereIsForgottenWhenItComesBack`.
- **Mass-change brake.** An open reminder whose task is gone counts as "to delete" only when `hasBeenGoneLongEnough` is true. Those still waiting do not count. The rule of more than 5, or more than a third of one list with 3 or more tasks, is unchanged.
- **Tests.** `MovedTaskAcrossNotesTests` (2): a task moved from one note to another keeps its reminder, and a task really deleted loses it only after the wait. `ICloudDuplicateFileSyncTests` (2): a note copy "Name 2" does not double, steal or delete reminders (the guards that were already there hold; no change). A note of your own that simply ends in " 2" stays an ordinary note.
- **Weekly review.** "Thin out the loose tasks" moved from step 9 to step 3 in build 331; the old steps 3 to 8 are 4 to 9, and remembered open step numbers are carried over once. The text of the review parts above was written before this and still uses the old numbers where it says so.
- **Not seen.** The two-device case on real devices. The filing groups on a real iPhone, on the Mac and on the iPad.

## Exact details (build 332)

- **Search in File it.** `FilingSearchPage` (`App/Paragon/Views/FilingSearchPage.swift`), shown by a second `.sheet(item:)` on `ContentView` that follows `AppModel.filingSearch` (a `TaskRef?`). `FilingPlaces` (`InboxView.swift`) draws the row **Search…** (magnifying glass) first, when `AppModel.filingOffersSearch(among:)` is true (more places than `FilingOrder.shortList`, 6). The page filters with `FilingOrder.matching(_:_:)` and `FilingOrder.Offer.matching(_:)`: the query and the name are lowered and stripped of accents (`.folding(options: [.caseInsensitive, .diacriticInsensitive])`); every typed word must be contained in the name; names with a word that has the first typed word as its start come first, the others after, each part in the order given; an empty query gives the places back unchanged. Return files to `offer.suggested.first ?? offer.recent.first ?? whole.first` through `AppModel.moveTask`, which also remembers the place for **Recent**. Identifiers: `file.search.open` (the menu row), `file.search.field`, `file.search.task`, `file.search.cancel`, `file.search.none`, `file.search.suggested.<title>`, `file.search.recent.<title>`, `file.search.row.<title>`. Tests: Core `FilingSearchTests` (5); screen test `testFileItHasASearchPageThatFilesTheLine`. In DEBUG with the test notes `filingOffersSearch` passes `shortList: 0`, as `filingOffer` does.
- **One thing.** `OneThingView` (`App/Paragon/Views/OneThingView.swift`), opened by `AppSheet.oneThing` from the band button in `TodayView.dayButtons` (id `today.one`, caption "One", mark `one.thing` drawn in `Marks.swift` as `oneThingPath`, spoken title "One thing: only the one next task"). Core `OneNextThing` (`Vault/OneNextThing.swift`): `queue(in:today:)` (every candidate in order; `Reason` is `.overdue(days:)`, `.dueToday`, `.nextAction`), `words(for:today:)` (the small line), `key(for:)` (the task's `^t` id, else note path + title), `setAside(_:writtenOn:today:)` (a list written on another day reads as empty). Overdue and due use `TaskItem.pressingDay` (the earlier of do-day and deadline); group 3 is `NoteIndex.nextActions()` minus anything dated or already in groups 1 and 2. `AppModel.oneThingQueue` removes the set-aside keys; `setAsideOneThing(_:)` and `clearOneThingAside()` write UserDefaults `oneThing.setAside` (task keys) and `oneThing.setAsideDay` (the day, written in the date form). **Done** is `AppModel.toggle`; **Start focus** needs `AppModel.canFocus(on:)` and calls `startFocus(on:)` after closing the sheet. Identifiers: `today.one`, `one.heading`, `one.title`, `one.why`, `one.done`, `one.notNow`, `one.focus`, `one.more`, `one.close`, `one.nothing`, `one.nothing.why`, `one.nothing.close`, `one.again`. Tests: Core `OneNextThingTests` (8); screen test `testOneThingShowsOneTaskAndNotNowBringsTheNext`.
- **Not seen.** The **Search…** row and its page on the iPad and in the Mac's right-click menu; **One thing** on a real phone; both pages at night and with VoiceOver; the band's four buttons with the largest text size.

## Exact details (build 333)

- **Headings (Mac).** `UnpinnedHeadings` (a private `NSViewRepresentable` at the end of the heading code in `App/Paragon/Views/ReviewView.swift`) is set as the `.background` of `ReviewPartHeading` on macOS. It walks up to the `NSTableView` and sets `floatsGroupRows = false`, again at each update. Not on iOS.
- **Room under Review done.** `ReviewDoneStep.roomUnder` is 42 on macOS and 2 elsewhere. `.contentMargins` has no effect on the Mac's list (tried).
- **Tests.** In `Tests/ParagonUITests/ScreenTests.swift`, `bringIntoSight` stops when two steps moved nothing and the element's middle is in the clickable room, and takes one step back when a step emptied the frame. `testTheReviewEndsWithReviewDone` uses `pressInSight` and `look("review-done-not-recorded")`. In `.github/workflows/ci.yml` the Mac job sets `TEST_RUNNER_LOOK_DIR` and uploads `screen-test-pictures-mac`. No new rule test; rule tests in all: 1,145.
- **Not seen.** An open long step on the Mac, night, a real mouse click on **Review done**; whether GitHub's Mac run is green was not known when this was written.

## Exact details (build 334)

- **Quiet sync after a delete here.** Core rule `QuietSyncAfterRemoval` with `waitAfterDelete` 12 seconds and `waitAfterTyping` 60 seconds, `due(removalAt:byTyping:plannedFor:)` (when the quiet sync is due; several deletes make one, counted from the last) and `plan(due:removedHereIsEmpty:syncRunning:)` (what to do: nothing, run at the due time, or run once after the running sync). App side: `AppModel.removalSyncDue`, `planQuietSyncAfterRemoval`, `noLongerRemovedHere(id:)` (called by **Undo**, takes the task off the removed-here list) and `rememberRemovedHere(before:after:byTyping:)` (tells the rule whether the removal was typed). Not planned when the timed sync is set to never or when PARAGON may not use Reminders. No message is shown. Test: Core `QuietSyncAfterRemovalTests`.
- **Pause button on the focus bar.** Before: a pale grey circle, 28 points, 18 % see-through. Now: full plan orange (the mark on it is white by day and dark at night), like on the Lock Screen. **Stop** is unchanged. Same size.
- **Devices list.** A device that has synced but has not opened a new enough PARAGON is called "A device with an older PARAGON" (before: "Another device"). The second line is unchanged.
- **Copy page.** While the step "Sending to iCloud" is at work, the page adds the line "This can take some minutes on a slow connection."
- **Not tried.** The quiet sync on two real devices. A line cut and pasted into another note more than a minute later gets a new reminder.
- **Reason on One thing.** Core `OneThingWhy.reason(forNotePath:in:placeholders:)` (`Core/Sources/ParagonCore/Vault/OneThingWhy.swift`): follows `goal:` with `NoteIndex.goal(matching:)`, reads the reason with `NoteReason.text`. Drawn in `OneThingView` under `one.why`: `Txt.label.italic()`, `ChainTint.aspiration.ink`, identifier `oneThing.reason`. Test: Core `OneThingWhyTests` (2).

## Exact details (build 335)

- **Picking replaces the page.** The rules are in Core `Model/TodayPicking.swift` (what can be picked, which section comes in which order, which tasks are marked first); `TodayPickingTests` has 4 checks. The old page `StartDayView` is gone; Today draws the strip, the card, the **Pick** buttons and the foot bar itself while picking is on. Siri's **Start the Day** and the morning reminder switch picking on instead of opening a page.
- **Unchanged.** What a pick does (a block of the task's own time, one hour without a time, the free time left today, a task with a time of day at that time if free) and its messages. Today when not picking is as in build 334.
- **Not tried.** A real device; Siri's **Start the Day** and the morning reminder on a real phone.

## Exact details (build 337)

- **Picking rows.** Core `TaskTimePill` (`Core/Sources/ParagonCore/Model/QuietRules.swift`) decides what a row shows at the right; `QuietRulesTests` checks it. While picking, a task with no time shows nothing there until it is picked; a task picked with no time (one typed into the field) shows the dashed **How long?**; a task with a time keeps its time pill. **Plan the day** is unchanged.
- **The explanation while picking.** `StartDay.instructions` in `App/Paragon/Views/StartDayView.swift`: 22 words with task times on, 20 with them off (before 55 and 46).
- **Escape on the Mac.** **Done** on the dark strip carries `.keyboardShortcut(.cancelAction)`. Not tried with a real key press.
- **Re-reading the notes.** Before: every re-read (after each save, and the look for changes from other devices every 10 seconds) also read every template in full three times, the snippets, the saved-but-unused tags and every Work note. Now: those are read again only when one of their files has another date or size, or a file came or went. Core `FilesStamp` (`Core/Sources/ParagonCore/Vault/FilesStamp.swift`), `FilesStampTests` (2). Nothing to see; with 124 notes it is not felt, and it matters as the notes grow.

## Exact details (build 338)

- **The explanation while picking.** Core `HintRule.showsByItself(opens:place:)` in `Core/Sources/ParagonCore/Vault/GuidedOpening.swift`: `Place.picking` is never shown by itself, `Place.closeDay` is shown by itself the first 3 times. `GuidedOpeningTests` checks both. The view is `HintParagraph(place:)` in `App/Paragon/Views/StartDayView.swift`, given `.picking` from `TodayView`. The words are unchanged (22 words with task times on, 20 with them off).
- **Who sees a difference.** A device where picking (or the old Start the day page) was opened more than 3 times had the lines folded already: no difference. A new device, or one with fewer than 4 openings, now sees them folded from the start.
- **Close the day.** Unchanged: by itself the first 3 times, then the info mark.
- **Review done on the Mac (tests only).** The test makes one direct press at the place where the button is read right after the End key; where that Mac cannot say where the button is, it is skipped with the reason written in it. iPhone and iPad as before.
- **Not seen.** Night, iPad, Mac, real devices.

## Exact details (build 339)

- **The rule.** Core `MarkdownLinks` (`Core/Sources/ParagonCore/Markdown/MarkdownLinks.swift`), checked by `MarkdownLinksTests`. A link is `[words](address)` where the address starts with a scheme (such as `https:`, `mailto:` or `seedboard:`), has no space or bracket, and the words have no line break. Not a link: a picture (`![words](address)`) and an address without a scheme, which is a file path. Never opened from a note: schemes `file`, `javascript`, `data`, `blob` and `about`.
- **Mac.** ⌘-click anywhere on `[words](address)`, brackets and address included, opens it (`commandClicked` in `App/Paragon/Views/MarkdownSyntaxEditor.swift`). A plain click still places the cursor. The pointer is a hand over the words (`resetCursorRects`), and `MarkdownHighlight` gives the words the colour of a `[[link]]`.
- **iPhone and iPad.** One tap on the words, brackets included, of a link that opens another app opens it. A link to `http`, `https` or `mailto` does not count as another app, and nor does a link to PARAGON itself (`amspara:`): a tap on those puts the cursor there, as before. The tap recogniser (`linkTap`) only begins on such words, so a tap anywhere else, and on the box of a task, is handled as before.
- **Not seen.** A real iPhone or iPad; the Mac click and hand were not tried on a real Mac either.

## Exact details (build 350)

- **Settings, all new rows.** Voice: **Summary in English** (only with Swedish), **Words it mishears**, **Check before filing** (on; called **Check after filing** since build 352), **Read the summary aloud** (off). **Place name** › **Add the place name** (off). **Health** (iPhone and iPad) › **Health line in the daily note** (off). Tasks › **Show an older Resource on Today** (on).
- **Permissions, and when each is asked.** Microphone and speech: the first recording or **Dictate**. Camera: **Scan a list**. Location: turning on **Add the place name**. Health: turning on **Health line in the daily note**; refused: "Health did not allow it. You can change this in Settings > Health > Data Access." Contacts: **Search Contacts** on the Mac. Nothing is asked at launch.
- **Health line.** Written under `## Health` in today's daily note: `Steps 8,412 · Walk 35 min · Strength 40 min`. Workouts of one kind add up; under a minute counts as 1 min. Nothing is written with no steps and no workout, and an earlier line is never removed. It is updated when the app comes to the front, at most every 30 minutes, and never while notes are coming from iCloud. PARAGON only reads steps and workouts.
- **Voice rules.** Core `VoiceWords.swift` and `VoiceControls.swift` (Vault folder), with `VoiceWordsTests` and `VoiceControlsTests`. The late summary remembers English and puts new tasks above **Ideas**. **Marked** comes after **Full text** on purpose.
- **Marks on the task line.** `@snooze(YYYY-MM-DD)`, `@moved(N)`, `@place(name|lat,lon|arrive or leave)` and `@person(Name)`, written after the deadline and before `@done`. They are dimmed in the editor and never part of a reminder's title. An older PARAGON keeps them as plain words in the title.
- **Snooze rule.** A line is snoozed while its day is after today and comes back on the day. A snoozed line with a date still shows in **Actions** and the Calendar.
- **Control Center.** The two buttons open `amspara://capture` and `amspara://record`. Not seen on a real phone.
- **Not done.** Home and Work places from your own contact card (since build 352 Home and Work are set in Settings instead, see **Exact details (build 352)**). Ticking all small steps does not tick the task (done in build 352). The phone's four-button card has no Snooze (since build 352 **File it** has it). The Inbox's own field, Siri, Share and the widget add no place name (since build 352 the Inbox's own field does). No in-app picture of any of this was taken; nothing was run on a real device.

## Exact details (build 352)

- **Your places.** In **Remind me at a place**, the row **Your places** is worked out once, when the window opens. Order: **Home**, **Work**, then the places used on tasks (open or done), the most used first, then A to Z; at most 8 in all. A used place at the very spot of Home or Work is left out. Two place marks are one place when the name is the same (capitals and accents do not count) and the position is the same to 5 decimals; the spelling met first is kept. Pressing a chip chooses it like a search answer. The task line then reads, for example, `@place(Home|59.32940,18.06860|arrive)`.
- **Settings › Home and Work.** Two rows, **Home** and **Work**, each with the saved address under it or "Not set", a button **Set…** or **Change…**, and **Remove** when set. The footer: "Set them once. Then Remind me at a place… offers Home and Work without a search. Kept on this device only." **Set…** opens "Set Home" or "Set Work": **Cancel**, the field "Search an address or a place", **Search**, the answers, and "Press the right answer to keep it as Home." Messages as in the place search: "No place found. Try other words." and "PARAGON could not search for places now. Check the connection and try again."
- **Snooze in File it (iPhone).** The list ends with a line and **Snooze until…** (**Tomorrow**, **Next Monday**, **Pick a day…**), the very menu of the line's long press. The Mac's **File it** already had it.
- **All lines are snoozed.** Shown when the Inbox has no open line and no captured note but has snoozed lines. The words: "1 line comes back on Monday 23 November." or "N lines are snoozed. The first comes back on Monday 23 November."; with no day that can be read, "1 line comes back later." or "N lines are snoozed. They come back later." The day words follow the device's language. **Bring back** takes every snooze off.
- **File N lines.** After each line PARAGON keeps the two notes the move wrote and finds the next line in that newest copy, instead of reading the whole notes folder. After a line that went wrong (an error, or a line left in the Inbox), it reads everything again before the next line. One re-read at the end when any line moved. The place goes to the top of **Recent** once.
- **The Inbox's own field and the place.** With **Add the place name** on, the line first gets its date mark, then " — at Malmö" at the end, the same order as Quick capture. Marks such as `>date` are written after the title, so the file reads `Buy milk — at Malmö >2026-11-22`. A `#tag` stays in the title: `Buy milk #shop — at Malmö`. While PARAGON looks (at most about 3.5 seconds) the line is not yet in the list.
- **Small steps tick the task.** After a step is ticked done: if its task is still open and every direct step under it is now done or cancelled (at least one done), the task is ticked the ordinary way (`@done(…)` stamp; a repeating task gets its next time). This goes on one level up while the same is true, at most 20 levels. Message for one: "All steps done, so “X” is done too."; for several: "All steps done, so “A”, “B” and “C” are done too." With a repeating step the two messages are joined. Unticking never opens a task again. In a note's text the task's line is changed in the same edit, so one ⌘Z on the Mac takes back both. A tick that comes from AMS Seedboard follows the same rule, with no message. A tick from Apple Reminders does not.
- **Check after filing.** Only the name changed; the setting and what it does are the same. The footer: "With Check after filing, the thought is filed first; then a card lets you change the title, take out a task or throw the thought away."
- **German "am 25.".** Only when the recording's language is German: "am 25.", "zum 25." or "bis zum 25." followed by no digit is the 25th, the next such date, today included. "am 25.11" is not read. In English, "I am 25." is never a date. The counts on the Lock Screen card do not use this rule; there "am 25" can stay in a title.
- **Next free time.** The search starts at the time it is now (06:00 on another day), as before. It looks for room before **Working day ends** first; when it is already past that time, or nothing fits before it, it looks until midnight. The start is always the same one the old search found. The words: "Added to your plan at 10:00." / "Added to your plan at 17:00. That is after your working day, which ends at 16:00." (when the block starts at or after the end of the working day) / "Added to your plan at 15:30. It runs past the end of your working day at 16:00." (when it starts before the end and ends after it) / "No free time left on this day. Pick a time instead." **Pick a time…** fills the same start into **New block**. Picking on **Today** is unchanged.
- **The Weekly review's open parts.** Two remembered values per device kind: which parts are open (as before) and whether you have ever opened or folded a part yourself (new; one for the iPhone, one for the Mac and the iPad). Any heading's fold button and **Open all** / **Close all** set the second. While it is not set, a visit opens the first part that has something to do. A device that used the review before this build starts with it not set.
- **Texts that wrap.** "Next: …" on a project row may take 2 lines also when other facts follow. The second line of an aspiration row and of a goal row may take 2 lines.
- **Warnings in the darker orange.** The problem line under **Dictate**, "PARAGON may not use the location…" in Settings › **Place name**, the heading **Changed in both places** in the sync report and the heading **Goals with no aspiration**. Left as they were: the big orange mark on three empty pages, the orange mark of **Tasks cancelled in notes** in the sync report, and pale orange fills behind capsules.
- **The Add a task bar (iPhone).** When the keyboard has gone, the bar's bottom space moves by half a point and back, so the screen measures the bar again. The fault was never seen twice, so it is not known if this cures it.
- **Hints.** Every hint that started "Press …" now says what the control does. Kept: "Press the keys…" in the shortcut recorder, and the Action Button words, because there a real key or button is pressed.
- **Widgets.** Overdue has the late colour (red until build 423, orange since 424) in four places: "N over" in the heading of **Today's actions**, an overdue date on a line, the **overdue** number in **What is waiting**, and the colour of the **Overdue** list in **One list**.
- **The iPhone's sync button.** A tap is **Sync now** (nothing while a sync runs). Press and hold for the menu. The soft tap you feel when a sync ends is unchanged.
- **All recent notes (iPhone).** A row under the strip of 5 notes on **Browse**, only when there is a strip. The number at the right is the length of the Recent list (up to 40). It opens the Recent list, which has **Clear** at the top right.
- **Signs.** Month grid: today is the date in bold with a 12-by-2-point line under it, in Today's purple; the chosen day keeps its filled circle. Bars under a day are 7 by 3 points: tasks due in the text colour (red when one is overdue), events in the Calendar's purple, a daily note grey. **Calendar › Month**: a day with only a daily note has a short purple bar. The copy steps: a step not reached yet is a 9-by-2-point grey dash. Safety: a 12-point amber badge with a white **!** on the gear and in front of a line that needs a look; the spoken name is "Something needs a look". Focus timer: the timer mark, 13 or 14 points, orange running, grey paused; in the Mac's menu bar the running mark is orange and the paused sign is the plain pause mark. Now line: a 3-by-9-point upright notch, same colour as the line. Map: the box a drag is over is outlined in its own colour; the area you sweep is the Map's gold, at 12 % with a 1-point edge.
- **Still in the accent colour (not signs).** The bar shown while arranging the Map, the background of a place in **File it** while a line is dragged over it, a task drop target, and the words of the **Undo** button.
- **Not done.** Some dots stay: the dot on the focus timer's Lock Screen card (orange, pale while paused), the pale dot on the recording card while it is paused, and the end point of a goal's number chart. Number words in a recording ("three") are not read. New colours, so that orange means only "needs a look", came in build 365 (see **How PARAGON looks**). Nothing here was seen on a screen before it shipped; no new screen test.

## Exact details (build 363)

- **Core.** `Vault/VoiceLiveSummary.swift`: `isDue` (is it time to ask again), `points` (cleans the answer into at most 3 short lines), `textToSumUp` (the newest 6,000 letters), `cardSummary` (the summary for the saved card). Constants: `firstWords` 30, `moreWords` 25, `rest` 20 s, `tooLong` 45 s, `mostFailures` 3, `mostPoints` 3, `longestPoint` 70, `mostLetters` 6000, `cardStays` 4 h, `longestCardSummary` 240. Tests: `VoiceLiveSummaryTests`.
- **App.** `VoiceRecorder.swift`: `considerKeyPoints` asks while recording; `@Generable KeyPoints` is the shape of the answer; the ask is cancelled in `stopAndFile`. `VoiceActivityAttributes.ContentState` gains `points: [String]` and `summary: String`. `VoiceLiveActivityWidget.swift`: `VoiceListeningBody` shows one button row when points show.
- **Setting.** Key `voiceKeyPoints` (UserDefaults, on by default); identifier `settings.voiceKeyPoints`.
- **Demo hook.** The launch argument `-paragon-voice-demo` now also shows key points.
- **Not seen.** A real iPhone.

## Exact details (build 364)

- **Core.** `Vault/VoiceThought.swift`: `keyPoints` (the points the card had at Stop), `keyPointsLine` (the line "Key points while you spoke:"), `noteText` (writes the Summary part), `enriched` (swaps in the late summary). `Vault/VoiceControls.swift`: `VoiceNoteText.summary(of:)` (the short form of a note's summary; key points only are joined into one line with " · "). Test: `VoiceLiveSummaryTests.testKeyPointsStandInTheNoteUntilTheSummaryArrives`.
- **Order in the Summary part, summary late:** the line "Key points while you spoke:", then one dash line per point (up to 3), then an empty line, then "The summary is still being written. PARAGON adds it the next time it opens."
- **What replaces what.** Late summary written: the key points line, its points and the waiting line are removed and the summary stands there. No summary can be made: only the waiting line is removed, the key points stay. No summary at Stop but key points: the key points stand under Summary (no "No summary: Apple Intelligence was not available on this phone."). No key points: as before. Waiting line gone (changed by you): nothing is touched.
- **App.** `VoiceRecorder.swift`: `stopAndFile` sets `thought.keyPoints`.
- **Setting text.** The footer under the Voice rows is changed (see **New in build 364**). No new setting or identifier.
- **Not seen.** A real iPhone; the late path with the phone really locked.

## Exact details (build 368)

The bridge to Finance Steward. The facts of both apps are in Steward's `Docs/drafts/0.16-bridge.md`.

- **Contract.** `EventBridge.swift`, one file, identical in Steward's Core (`StewardCore`) and PARAGON's Core. It holds the two lists, the messages, the matching rule `EventBridge.suggestion`, the rule `EventBridge.ahead` and the money words. The keychain side in PARAGON is `BridgeBox.swift`.
- **Where the link is kept.** On the project note, in its settings block: `steward-event: <event id>`. After "Not now" on the done question: `steward-asked: done` (read on every device, so no device asks again). A renamed project keeps its line; its new path and title reach Steward through the list, and Steward corrects what it stored.
- **Keychain.** Shared group `D24ENP83QQ.com.schabbauer.ams.bridge` (entitlement `keychain-access-groups`, `$(AppIdentifierPrefix)com.schabbauer.ams.bridge`). No App Group, nothing in iCloud. Four boxes:
  - `bridge.paragon.projects` / `list`: PARAGON's projects (every live one and every linked one). PARAGON writes it, Steward reads it.
  - `bridge.steward.events` / `list`: Steward's events (every linked one and every one not over or ended in the last 60 days), each with its plan and what is spent so far (kronor). Steward writes it, PARAGON reads it.
  - `bridge.to.paragon`: one item per message for PARAGON.
  - `bridge.to.steward`: one item per message for Steward (PARAGON writes `moveDays`).
- **When PARAGON reads messages.** At start, when it comes to the front, and with the existing outbox drain. Each handled message is deleted. A message of an unknown kind is left alone. After handling, PARAGON rewrites its project list.
- **Messages for PARAGON, and what it does.**
  - `makeProject`: makes a project with the title (the event's name) and the day (first day) as its deadline; or, when a live, unlinked project has exactly that title, links that one.
  - `link` (a path): sets `steward-event` on that project and takes the same event off any other project first.
  - `unlink`: takes `steward-event` away; the project stays.
  - `setDue` (a day): sets the linked project's deadline.
  - `addTask` ("Talk about it: <shop>, <2026-11-12>"): adds the task to the linked project's note.
- **Message from PARAGON.** `moveDays`: sent when the deadline of a linked project is changed and he answers **Move the event** (button identifier `steward.moveEvent`; **Only here** is `steward.onlyHere`). Steward moves the event at once and keeps its length.
- **When PARAGON rewrites its list.** At start, when it comes to the front, and after a change to a project (made, renamed, deadline, status, link).
- **Test, sample and screen-test runs never touch the real keychain.** They use a made-up bridge in memory. The launch argument `-paragon-bridge-sample` fills that made-up bridge with sample events and projects.
- **Links.** Opening Steward: `amsfinancialsteward://event/<event id>`; a new event: `amsfinancialsteward://new-event?project=<path>&title=<title>&due=<2027-03-12>`. Steward opens PARAGON with `amspara://<percent-encoded project title>` (existing).
- **Project menu.** **Open in Steward** (`steward.open`) when `steward-event` is set, else **Make a Steward event** (`steward.makeEvent`). Same on the page and the row menu. A linked project's page shows the fact **Steward event** (press = Open in Steward).
- **Wishes (build 407, Steward 1.9.1).** `EventList.wishes: [Wish]?` (optional; an older Steward writes no key and PARAGON reads the list as before). `Wish`: `id`, `name`, `amount` (öre, 0 = none), `state` (`parked` / `planned`), `project` (note path), `projectTitle`. Rule `EventBridge.wishes(for: path, in: list)`: the wishes whose `project` is that path, sorted by name. Words `StewardLink.wishWords`: "Thinking about it in Steward · <name> · <amount> kr" (state `planned`: "Planned in Steward · …"; whole kronor, no amount under 0.50 kr; name over 28 letters cut to 27 + "…"). Former paths: frontmatter `former-paths: [..]` (oldest first, last 10, projects only), written by `Vault.rename`, `Vault.archive` and `takeOutOfArchive` (`Note.rememberingFormerPath`); sent to Steward as `Project.formerPaths` (a project with former paths is always in the list); matched by `StewardLink.wishes(for: note, in:)` → `EventBridge.wishes(for:in:formerPaths:)`. Open failure: `AppModel.openSteward(_:with:)` uses `openURL(url) { ok in }` and sets `errorMessage` "Finance Steward is not on this device." — for the wish fact and menu, **Steward event**, **Open in Steward**, **Make a Steward event** and review step 10. Wish menu items hidden on an archived project. Link `StewardLink.wishURL(id:)` = `amsfinancialsteward://thinking/<id>` (letters, digits and `-._~` kept, the rest percent-encoded). Page: `StewardWishChips` (bordered button, project green ink, mark `arrow.up.forward.app`, identifier `steward.wish.<id>`), after the **Steward event** fact. Menu: `StewardMenuItem` adds **Open the wish in Steward** (`steward.openWish`) per wish, after Open in Steward / Make a Steward event; with two or more wishes the name is added. The page and menu show for any project status. Test sample (`-paragon-bridge-sample`): wish "New running watch", 4 500 kr, linked to "Lisbon Marathon". Tests: `StewardWishTests` (Core), `testAProjectShowsItsWishFromSteward` (screens).
- **Done card.** When the linked event has a finished day in Steward's list and the project is live and `steward-asked` is not `done`: "<event name> is finished in Steward. Mark the project done?" Buttons **Mark done** (`steward.doneCard.markDone`) and **Not now** (`steward.doneCard.notNow`, writes `steward-asked: done`).
- **Weekly review step 10, "Events ahead"** (identifier `review.eventsAhead`). Rule `EventBridge.ahead`: events running now or starting within 8 weeks, not finished. A row: name, days, "Planned 9 800 kr · spent 6 400 kr" (thin spaces in the number, "kr"), project name when linked (press = open project), **Open in Steward**. Line under the list: "As Steward knew it on <day>." Empty: "No events in the next 8 weeks." No list ever seen on this device: "Open Finance Steward once on this device, then its events show here." No tick, never opens by itself, no number in the heading other than the event count.
- **Signs.** No new sign. Orange stays "needs a look" only.
- **Known limits.** A message waits until the other app opens on the same device. The money is as fresh as Steward's last opening on that device. A purchase flagged before its event is linked makes no task later. Not tried: two real apps handing over on a real iPhone, iPad or Mac.

## Exact details (build 369)

The "Training:" line on Today. The contract is Triathlon's `round-28/today-note-contract.md`; Triathlon is the only writer.

- **Core.** `Vault/TrainingToday.swift`: `TrainingToday.Note` (read from the bytes as far as they make sense; unknown and missing fields are ignored), `line(from:today:now:)` returning `Line { words, link }` or nil, and `spoken(_:)` ("Training: " + words). Constants: service `ams.training.today`, account `v1`, group `D24ENP83QQ.com.schabbauer.AMSWorkoutSync`, `knownFormat` 1, `todayLink` `amsworkoutsync://today`.
- **When there is no line (nil).** No data; bytes that are not a JSON object; `v` above 1; `day` is not the device's own local today ("yyyy-MM-dd"); `written` missing, unreadable or more than 36 hours before now (`staleAfter`); no sessions.
- **The words.** Every session a rest (state `rest` or sport `rest`): "rest day". Every session `done`: "done". Otherwise every session in the note's order, joined with ", ": to do "<sportWord> <length>" (only "<sportWord>" when the length is empty or missing), done "<sportWord> done", missed "<sportWord> missed"; rest sessions are left out. An unknown state counts as to do. An empty `sportWord` becomes the sport with a capital first letter.
- **The link.** When exactly one session is to do and its `open` link starts with `amsworkoutsync://` (any capitals), that link; otherwise `amsworkoutsync://today`. No other scheme is ever returned, and the view opens a link only if it starts with that scheme.
- **Reader.** `App/Paragon/TrainingReader.swift`: `TrainingSource` (`read() -> Data?`), `KeychainTraining` (one read-only generic-password query on the service, account and group above, `kSecUseDataProtectionKeychain` true; it never writes or deletes), `MemoryTraining` (fixed bytes, none by default). `TrainingReader.make()` gives `MemoryTraining` in every test-vault run and never touches the real keychain there.
- **Model.** `AppModel.trainingLine` (published, set only from the model) and `refreshTraining()`: reads and works out the line OFF the main thread and publishes on the main actor only when the line changed. Called when the app comes to the front (with the other work in `scenePhase` `.active`) and when Today appears.
- **View.** `TodayView.swift`, `TrainingLine`: outside the `List`, directly after the Now and Then lines and before the week goal line; not drawn while picking; nothing when `trainingLine` is nil. Label "Training: " semibold in the Now tint (`Theme.planBlockTint.ink`), words in `Txt.label`, one line, cut at the tail, then the mark `arrow.up.forward.app` (the "open another app" mark of **Open in Steward**). The whole line is one plain button. Identifier `today.training`; spoken label "Training: <words>"; hint "Opens it in AMS Triathlon Training".
- **Entitlement.** `keychain-access-groups` has a third entry `$(AppIdentifierPrefix)com.schabbauer.AMSWorkoutSync` (iPhone/iPad and Mac Release; the app's own group stays first; the Mac Debug file is unchanged). `project.yml`, `Paragon.entitlements`, `Paragon-macOS.entitlements`. `Info.plist` has `LSApplicationQueriesSchemes` = `amsworkoutsync` (also in `project.yml`).
- **Launch argument.** `-paragon-training-sample`, only with `-paragon-test-vault`: the memory source holds a made-up note for today's date, written now, one session: Run, "Easy run", 45 min, to do, open link `amsworkoutsync://session/sample-run`. Without it a test-vault run has no note, so no line.
- **Tests.** `TrainingTodayTests` (Core): one to do with its link, mixed sessions, all done, rest day, yesterday's note, a note 37 hours old, `v` 2, a link with another scheme, garbage bytes. Screen test `testTheTrainingLineShowsOnToday`: with the two launch arguments `today.training` exists and reads "Training: Run 45 min".
- **Not seen.** The real keychain across the apps (also an iPad-on-Mac Triathlon read by the sandboxed Mac PARAGON); the press really opening Triathlon on a device; Triathlon not installed (the press then does nothing visible).

## Exact details (build 398)

- **Inbox keys:** with a line picked and the capture field not focused, **R** and **Return** ask the row to open its rename field (`AppModel.inboxRenameRequest` = the line's `triageID`; the row takes it and clears it). The line stays picked (unlike T, M, D, ⌫, which move on). The hint line reads "T today · M tomorrow · D done · R rename · ⌫ delete".
- **Rename field:** Return saves (`renameTask`), Escape (`onKeyPress(.escape)`) closes it with the old words. Identifier `inbox.renameField`.
- **File it title (Mac):** the big title has a context menu: **Rename…** (same request as R), a divider, then `InboxLineMenu` without its own Rename. Identifier `inbox.fileIt.title`. Before 398 it had no menu.

## Exact details (build 399)

- `Marks.bar` (top-bar marks) and `Marks.tap` (buttons that are only a mark): 22 pt on iPhone/iPad, 16 pt on the Mac. Buttons keep their frames. Settings search: magnifier `Marks.bar`, clear x `Marks.tap` in 36×36. Capture chip x 16 in 32×32. Calendar row arrow 17 (compact 14) in its 24/20 circle. Rule: on the iPhone, no button that is only a mark draws it under 20 points.

## Exact details (build 400)

- iPhone tab icons drawn at 28 pt (was 24); the bar keeps its height. Browse's mark is `browse` (`Marks.browsePath`: folder + magnifier lower right), was the bare magnifier.
- Browse list rows: `BrowseRowIcon` = 20-pt white mark on a 30-pt rounded tile (corner 7) of the part's colour; also Settings and Help (app purple) and Work.
- Inbox rename: `AppModel.inboxRenaming` is true while a rename field is open; R / Return are ignored then, so Return reaches the field's onSubmit and saves. Click-away saves; Escape keeps the old words.
- Jump › a Setting row on the Mac raises `settingsWindowRequest`; `OpensSettingsWindow` (on the main window) calls SwiftUI's `openSettings`. The old `showSettingsWindow:` selector did nothing on current macOS.

## Exact details (build 401)

- Mac sidebar: the key (⌘1–⌘7) sits in a 26-point column, right-aligned; the count pill in a column at least 30 points wide, present on every row, so keys line up whatever the count.
- Today band (iPhone, iPad): the pill marks are `Marks.bar` (22 pt); pill inner room 6 × 1.5 pt (was 9 × 4), so the pill keeps its size.
- Menus (iPhone, iPad): `.menuMarks()` sets every `MarkLabel` in a task's long-press menu and the note's … menu to `Marks.menu` (32 pt). The Mac keeps Apple's menu size. Line spacing in menus is Apple's.
- Note's … button (iPhone): mark `more.dots`, three dots of radius 1.6 on the 24 grid, at 30 pt; no ring. Pin line: mark `pin` (push pin).
- Settings search: magnifier and x 26 pt; the x frame 32 × 26 (was 36 × 36, which made the row taller).
- Browse gear 28 pt (was 22). Browse row tile 32 pt with a 26-pt mark (was 30 with 20).
- Map: after layout, an automatically placed box that overlaps any other box steps down (chips by chip height, cards by card height + 6 pt, at most 200 steps). Hand-placed boxes never move; two hand-placed boxes that overlap stay where they are.

## Exact details (build 402)

- Meeting notes: `VoiceThought.meetingFrom` = 30 minutes; `VoiceThought.longest` = 2 hours (was 30 minutes); `VoiceThought.isMeeting` is true from `meetingFrom`. A shorter recording is unchanged.
- Parts of a meeting note: `## Summary`, `## Decisions` (what was agreed), `## Actions` (the tasks part; a voice note calls it `## Tasks`), `## Ideas` (only when there are some), `## Full text`. Top line "Meeting note · <day> <time> · <length>" (a voice note: "Voice note · …"). Tags: voice and meeting. Inbox line "[[Title]] — meeting, 45:12". At most 10 actions go to the Inbox.
- Write-up: `VoiceRecorder.writeUpMeeting` reads the whole text in pieces of about 5,000 letters (before: only the first 6,000 letters, about 5 minutes of talk), then joins the pieces' results into one summary, decisions and actions. It is slower, so a meeting can be filed first with the key points and the line "The summary is still being written. PARAGON adds it the next time it opens." A late meeting gets up to 15 minutes at the next opening of PARAGON to finish.
- Person boxes: `ActionFilter.person` holds the one chosen person (nil = none); `ActionFilter.people(among:sharedWith:me:)` lists the people from shared projects and from `@who(...)` names on tasks, without me. Mine and a person are exclusive: choosing one clears the other. The box reads the possessive: "Anna's", and "Lars'" for a name ending in s. Number = rows shown once ticked. The folded row's words: "Anna's".


## Exact details (build 408)
- **Time spent.** The focus clock's `## Worked` line ends with ` · [[Note title]]` (space, middle dot, space) when the task's note is a project, area or goal; otherwise unchanged. `WorkLog.span(in:)` reads the link into `WorkedSpan.place`; `title` never contains it (Plan and worked still match by title). A hand-typed line counts for its first `[[link]]`. Core `TimeSpent`: minutes per note, counted once for the note and once for every note above it (`PathRule.above`: area, goal, aspiration; loop-safe); unknown links count for nothing; `former-paths:` names count. Stored per week (Monday–Sunday, `WeekRef.current()`). Worked out off the main thread after each change of the notes (`AppModel.timeSpent`). Page fact `TimeSpentFact` (id `page.timeSpent`, mark `timer`), two lines: "Time spent: 2 h 10 min this week" / "14 h 5 min in all" (measured as one line it ran into the Tags button); only the total when this week is 0; nothing when the total is 0. Archived projects (`declaredKind`) count for their area and show their own line. Name lookup prefers open project → area → goal → archived; never a resource, daily or Inbox note; the whole "A/B" title before its last part. " · still counting" while a daily note is in `notesWaitingForCloud`/`notesBeingUpdated`. Doubles = same start, end and title (`WorkedSpan.isSameStretch`). Scans debounced 2 s and cancellable. A running clock follows a rename/archive (`focus.notePath`, `NoteIndex.note(nowAt:)` via `former-paths:`).
- **Build 409 — weekly time goal.** Frontmatter `week-hours:` (hours; `5`, `2.5`, `2,5`, `5 h` read; 0, words or empty = none). Core `WeeklyTimeGoal`: `minutes(of:)`, `setting(_:on:)` (whole hours written without a point, else `%g`), `choices` 30, 60, 120, 180, 240, 300, 360, 480, 600, 720, 900, 1200 min, `progress` "2 h 10 min of 5 h this week", `perWeek` "5 h a week", `share` 0…1. Set on open projects and areas only, from `WeeklyGoalChip` (id `page.weeklyGoal`, a Menu: the choices, a checkmark on the one set, **No weekly goal**; grey "Set a weekly time goal…" when none, "Goal: 5 h a week" in the note's ink when set); `AppModel.setWeeklyGoal` saves and reloads, the same goal again writes nothing. With a goal, `TimeSpentFact` shows even with no time ever written: line 1 "Time spent: X of Y this week" (+ " · reached" when X ≥ Y), a 150×4 bar in the note's kind colour (no green: green = Projects), line 2 "N in all" (+ still counting); without a goal it is build 408's two lines.
- **Build 409 — Start the clock on a page.** `NoteClockButton` (id `page.clock`) beside Time spent on an open project or area, not a Work note (`AppModel.canFocus(onNote:)`), only where a focus bar is drawn (`focusBarShown`). Prominent, the kind's deep colour, mark `play.fill` "Start the clock"; while the clock runs on this note (`isFocusing(onNote:)`, follows a rename via `note(nowAt:)`) `stop.fill` "Stop the clock" → the usual stop question. Session `FocusSession.onNote(path:title:startedAt:)`: `taskTitle` empty, title = the note's shown title, no planned time, `wholeNote = true` (optional field: a clock saved by 408 decodes as a task's clock). `hasTask` = has a note and is not whole-note: the stop question then shows no **Done, tick it off** and its quiet answer is **Save the time**; `finishFocus(done:)` ticks nothing. The Worked line is "08:00-09:00 Garden shed · [[Garden shed]]", so it counts like a task's.
- **Build 409 — Where my time went.** Weekly review step 8, under the timer line: `WhereTimeWentBox` (id `review.timeWent`) from Core `WhereTimeWent(spent:index:week:workedMinutes:)` for the week the step's arrows show. Rows: every area (`declaredKind == .area`, archived included) with minutes that week and no area above it (`PathRule.above`), most first, then by title — pink bar scaled to the biggest row, "3 h 20 min" (ids `review.timeWent.<title>`, tap opens the note in the review); **Not in an area** = the week's worked minutes (`WeekLook.workedMinutes`) minus those areas, grey, when above 0. Then **Weekly time goals**: every project/area with `week-hours:`, not archived or over, furthest behind (lowest share) first: stopwatch (tick when reached) in the kind colour, title, "X of Y" (ids `review.timeGoal.<title>`). Nothing at all when there is no time and no goal. Review of 409: goals are listed only when the step shows this week (goals are today's); before the first count after launch (`timeSpentRead` false) or while `timeSpentStillCounting` (not after each edit: it flickered), an orange line "Still counting — notes are being read."; an archived or ended note shows no goal on its page; a whole-note clock writes the note's current name (rename while running) and never counts as a plan block's clock on Today; a 0 % bar is empty.
- **Build 433 — A search field in every long list (1 Jan 2027).** Tests `SearchLists433Tests`, screen test `testInAreaHasASearchListThatSetsTheArea`. (1) **One list.** `SearchPick.swift` is the list shared by all AMS apps, copied whole, never changed here. Every typed word must be in the name, the detail or the section; capitals and accents do not count; names that begin with the words come first. Filing keeps its own page, `FilingSearchPage`. (2) **Menus.** With more than 6 names (`AppModel.offersSearch`, the limit of File it) a menu has **Search…** on top and is otherwise unchanged. Move to (`task.menu.move.search`): `FilingSearchPage` titled "Move to", places = Inbox when the task is not in it, active projects, active areas ("Health › Yoga"); Suggested and Recent as in File it. File N lines (`inbox.select.search`): the same page, "N lines", Recent only, files through `fileInboxLines`. In area (`area.search.open`), Part of (`parent.search.open`), Serves and Give it an aspiration (`goal.search.open`): `AppModel.listSearch` → `ListSearchPage`, a sheet of the main window. Its first row is "In no area", "Not part of another area" or "Serves nothing"; the one set now has a tick; choosing it again writes nothing; a line that names a note that is not here ticks nothing. Serves has the headings "Goals with a date" and "Aspirations"; an ended goal the note names stays, with its word. Snippet (`note.snippet.search`): a popover. (3) **Inbox, right column** (`inbox.places.search`): more than 6 places. While something is typed the list is flat, by the rule of File it; Return files the picked line to the first row; filing or picking another line empties the field. (4) **Save to, Mac** (`capture.saveTo`): Inbox and Today's note stay on top, then the running projects; a chosen project that is no longer running stays in the list. While any list is open over Quick Capture, New or a time block, Return does not save there and Escape closes the list only. (5) **Tags** (`TagChoices`, `tags.pick-search`): tags of this note first, then all others, each with the number of its uses; Return ticks the tag with the very name typed, else makes the new one; it never unticks. **Add “…”** makes one too, cleaned as before, in the spelling of a tag that is there already. (6) **New screen chips** (`new.pick.search`): one field that narrows and names. Shown for lists that can be added to and for any with more than 6 names; only the latter open the keyboard. Return takes the name that is exactly the one typed, or the row reached with an arrow key; otherwise it makes the kind the list is for. In lists where nothing can be made (Part of, Template) it takes the marked first row. The Add buttons always make. (7) **People**: Name narrows the people already used, 12 shown at most. (8) **Tag filters** in Search (`search.tags`) and All actions (`actions.tags`): more than 10 tags (`AppModel.longList`) give **Choose tags…** and boxes for the ticked ones only. (9) **Calendars**: more than 10 writable calendars give the list with a search field, with the account under the name; **Calendars to show** gets a field above its ticks (`settings.calendars.search`). (10) **After the page.** Filing, In area, Part of, Serves and a snippet with questions act once the list is gone, so a message or a question page can show. A task that cannot be moved says why: the note it was in, or the place, is no longer there.
- **Build 432 — Two more edges (1 Jan 2027).** Look only: Quick Capture's box (`capture.text`) and the filing page's search field (`file.search.field`) have a line of the text colour at 34 %.
- **Build 431 — Text boxes, round 2 (1 Jan 2027).** No new rule (look only). (1) A box's edge belongs to its field (`SeenBox` takes the focus on a tap there). (2) Boxed now: Voice words (both fields per row), the share sheet's words and "Find a project" (iPhone and iPad). (3) Jump page, iPhone: the second fill round the box is gone. (4) `DateFieldLook` is `.seen` on the iPhone too. (5) Ask your notes and the recording's title: an edge round their own fill. (6) Time block: `ams-para:timeblock` is not shown in Notes (new block: empty box). `saveTimeBlock` takes any copy out of the notes and writes exactly one at the end of the event's notes, with the event's link as before, so an edited block stays a PARAGON block.
- **Build 430 — Text boxes that are seen (31 Dec 2026).** No rule test (look only). (1) One style, `SeenFieldStyle` / `SeenBox` (`App/Shared/SeenBox.swift`, `.textFieldStyle(.seen)`): padding 8 × 5 points, corner 7, white by day and white at 10 % by night, edge primary at 28 % by day and 38 % by night. In the app and in the share extension. (2) It replaces every `.roundedBorder`, also the Mac and iPad branch of `DateFieldLook` (the iPhone branch keeps its surface and hairline). (3) Time block sheet: `LabeledContent` "Title" and "Notes", field labels hidden, prompts "Write the report" and "Anything to remember", text from the left. (4) Settings search: prompt "Search settings", label hidden, boxed. (5) "Find a project" (chooser) and the Jump field are boxed. (6) Make project, Mac: the answer editors use `SeenBox`. (7) Unchanged: note editors, fields with their own framed or filled box (capture on the iPhone, week line, close the day, start the day, filing search, Ask your notes, recording title), fields in system alerts.
- **Build 429 — A Pomodoro from a task (release R8 of the plan "from idea to project", 31 Dec 2026).** Tests `Pomodoro429Tests`, screen test `testAPomodoroStartsFromATaskAndItsTimeComesBack`. (1) **When it is offered.** `AppModel.pomoTimerThere`: `abilities/pomotimer.json` in the app group says `taskStart` and `report`, and the system opens `amspomotimer://`. Looked at with each look at the waiting list (start, return, wake). Then for the tasks the clock is offered for (`canFocus(on:)`: open, not in a Work note). (2) **Where.** The task menu, second line; the window of the time button, under Start the clock (`pomodoro.fromTime`); One thing (`one.pomodoro`). Not on a whole project, a plan block, the swipe or Today's Projects row, whose task has the menu. (3) **The link.** `amspomotimer://start?task=&taskID=&project=&title=`: the words without `#next` and `#milestone`, at most 300 letters; the `^t` mark when the task has one; the project's id (`NoteIndex.projectID(of:)`); the name of the project, area or goal. No template: PomoTimer takes the last one used. Nothing is written into a note. If the system does not open it, a message says that no Pomodoro was started. PomoTimer itself says why it cannot start one. (4) **The clock is on (running or paused).** A question card (`pomodoro.card`): **Stop it, start the Pomodoro** writes the clock's time by the usual rule (over 12 hours: dropped with a message; not writable: the clock is kept, paused, and nothing starts) and then opens PomoTimer; **Keep the clock** changes nothing. A task ticked, moved or renamed meanwhile: nothing is changed, and it says so. PARAGON does not know whether a Pomodoro runs, so Start the clock asks nothing about it. (5) **The time back.** `worked/pomotimer.jsonl` in the app group, PomoTimer's own file, only read here: one line per kept session. A line with no key, no end, under 1 or over 1440 minutes is passed over. Read at the end of each look at the waiting list and after the clock's stop question. (6) **Once.** The keys taken are in `worked/paragon-taken.json` beside it, kept 180 days (PomoTimer's lines go after 60). A file that is there and cannot be read stops the look: nothing is taken. (7) **What is written.** `- 09:35-10:00 Title · [[Project]]` in the note of the day it ran, split at midnight. When the line has `runs` (`[{"start","end"}]`, ISO 8601, in order, adding up to the focus minutes) each real stretch is a line. PomoTimer 0.3 does not send them: then the end is the session's end (the moment of Stop), the length its focus minutes, and the start is worked out; after a pause or a phase left waiting that can be the wrong hours, or the next day. (8) **Which project.** By its id; else the project, area or goal that holds the task by its mark; else by name. An id that is not here waits a day, and up to 7 days while notes are still coming from iCloud; then the line is written without a place. The title is the task's of now, else the words PomoTimer sent. (9) **Both clocks at once.** Minutes that already stand under Worked for the same place (one of the two without a place: for the same words, now or as sent) are left out, the rest is written (`WorkLog.uncovered`). Without `runs` this goes by the worked-out hours. A clock on an area and a Pomodoro on a project under it both count for the area. A session whose stretches overlap those of PARAGON's running or paused clock waits until that clock is stopped; it is said once. (10) **Waits** also while PARAGON is in the background or a restore runs, while a newer copy of the day's note comes, and when the end lies more than 2 minutes ahead of this device's clock. A failed write is said and tried again at the next look. (11) PARAGON's ability file says `worked`. (12) **Limit:** a line is only on the device where the session was kept. A clock on another device for the same time is seen only when its line has come through iCloud first.
- **Build 428 — Milestones (release R7 of the plan "from idea to project", 31 Dec 2026).** Tests `Milestones428Tests`, screen test `testMilestonesAreShownAddedAndReached`. (1) **What it is.** A task line tagged `#milestone`, written under `## Milestones` (made when missing), with its day as the due date. Known by the tag, wherever the line stands. Milestones from Seedboard (since 421) and typed ones are the same. (2) **The panel** stands on a project's page between Tasks and Material; also on an archived project that has milestones, without buttons. (3) **The line** goes from the project's `created:` day (without one: the earlier of today and the first milestone) to the deadline (without one: the last milestone). A milestone outside makes the line longer. No line without a milestone that has a day, or when all is on one day. Called-off ones are not on it. (4) **Diamonds**: hollow = ahead, filled = reached, orange = its day has passed and it is not reached (running projects only). Today is not late. (5) **Rows** by day, those without a day last ("no day yet"). Over 8: the two reached last and the next six, then Show all N. (6) **Add, change.** Name and day; a new one stands on a week from now, or on the deadline when that is sooner. The day picked wins over a day written in the name. A change writes only what was changed in the window and keeps the rest of the line (id, time of day, person, repeat, steps), also what another device changed meanwhile. (7) **Remove** takes its steps along and offers Undo. (8) **After the deadline**: "N milestones are after the deadline", those not reached only. (9) **Alarm** as for every task with a day: 09:00 when no time is set. In Apple Reminders the title keeps `#milestone`; a title tidied there does not take the tag off the note (a device on 427 that does the sync still does). (10) **Tasks** on the project page leaves milestones out, except one with steps under it. (11) **Other lists** show the diamond and "Milestone" in place of the tag; a rename keeps the tag. Calendar, planner, tiles, One thing, Map and widgets leave it out. A time block, a calendar event and the focus clock keep the task's raw words, because they are matched by them. (12) The Tags page neither renames nor removes `#milestone`.
- **Build 427 — A folder per project (31 Dec 2026).** Tests `ProjectFiles427Tests`, screen test `testAProjectsFolderIsListedUnderMaterial`. (1) **Place.** `Project Files/<name>` at the top of the notes folder, outside the kind folders, so a `.md` in it is a file and never a note. The name comes from the project's title at the first use (Open folder, Add file, Scan, a file shared into the project) and is written once as `files: Project Files/<name>` in the project's frontmatter. It is never changed: not by rename, archive, Removed or Put back. (2) **Free name.** Never a place another project has, archived and removed ones counted; then "name 2". A folder on the disk that no project claims is taken over (made by the other device a moment ago), but only when it is empty or less than a day old and no note is still coming from iCloud; else the next free name, so a new project never gets the files of one that is gone. (3) A `files:` line that is not PARAGON's is never read as a place nor changed; Add file and Open folder say so. (4) **The folder is the list.** Material shows what lies in it, newest first, 8 and then Show all N; nothing is written into the note for an added file. A Material line that points at a file of the folder is one row with it. The folder is watched while the page is open. (5) **Add file** takes every kind, copied off the main thread under a hidden name and named in one step when whole; never over a file, a taken name gets " 2"; the ending is kept whole; copies cut off are cleared after a day, when the project is opened. (6) **Scan** (iPhone, iPad): all pages in one PDF, "Scan 2026-12-31 1531.pdf". The folder is settled before the camera opens; a scan that cannot be stored is kept and the button says Save the scan again. (7) **Share into a project**: pictures and PDFs go into its folder and keep their Material line; into any other note as before. (8) **Opening**: pictures and PDFs as before, others in their app (Mac) or Quick Look; a file in iCloud is fetched at the press. (9) **iCloud.** Project files never hold back a sync. The iPhone and iPad fetch none by themselves; the Mac fetches the kinds its backups hold. (10) **Backups.** Only outside copies hold project files: pictures, PDFs, md, txt, json that are on the device; inside copies hold none. Material counts the files of the kinds that are in no backup, subfolders too. One still in iCloud comes into the copy once it is on that device. (11) **Remove file…** asks, then the system's Trash, together with the line that named it. (12) An archived project shows Material when it has any, without the Add buttons; so does a project that became another kind and has a folder. (13) Up to 200 files are listed; Open folder shows the rest. (14) Moving the notes folder needs every project file on that device; it stops at a link (alias of the file system) and names it. (15) Limit: a project restored from a backup made before its folder's first use has no `files:` line; the next Add file makes a new folder "name 2", and the old files stay in the old one.
- **Build 426 — Reliability 2 (30 Dec 2026).** No screen moved. Tests `JoinVersions426Tests`, `FreshSteps426Tests`, `WidgetCatchUp426Tests`. (1) **Records of saves.** From the opening of a folder, each `Vault.save` of a note up to 1 MB writes a record: the note, a fingerprint of the text written and one of the text it was made from, the time of the save and the date of the file it started from. Files: `.ams-para/note-writes/<device>-<0…f>.json`, at most 60 records a note, a long stretch of writing in steps of ten minutes; no words. The texts themselves stay on the device (Application Support, `AMS PARA/note-bases-<folder>`), at most 40 a note and 30 days long; they go with a note that is removed for good. Neither is in a backup. A save on a file another program changed gets no record. (2) **Two versions iCloud set aside.** The shared start is taken only when the records can be read in one way: every step back is written down, the dates fit, no text on the way was there twice (a tick set and taken off), and both sides started from the same moment. A record of a join names both versions, so the next clash starts from the right one. Then the changes of both are put together line by line; new lines on both sides at one place stand one after the other, the same new line stands once, the task mark is kept from the side that has it. The result is counted: no line of either side may be missing or doubled. (3) **In doubt a copy** "(conflict …)", as in 425: the same line changed on both, a line changed here and removed there, a new line that could hang steps under another task, no records, two possible starts, a text that was there before. (4) **Waiting.** Records not here yet: looked at again every 10 s for 10 minutes, then a copy. A note written less than 5 s ago is left alone. Before a folder is moved nothing waits. (5) **The message**: "“Inbox” was changed on two devices. Both changes are in it.", 6 s; a Work note is not named while Work is hidden. (6) **Widget ticks while PARAGON is closed** (iPhone, iPad). An app refresh job, `com.schabbauer.AMSPara.widget-ticks`, asked for when PARAGON is left (after 15 minutes at the earliest) and at each tick on a widget (1 minute). It opens the notes, gives iCloud 3 s, writes the ticks, then syncs with Reminders once, twice when a next copy needs its reminder; not when the timed sync is off or access is missing. Ticks that cannot be written within 15 s stay in their file. When iOS ends the time, the sync stops before its next write. A tick that could not be made is said at the next opening. **Settings › Widget**: "Ticks with PARAGON closed" (Written by itself / Wait until you open it) and "Last looked while closed". (7) **Fresh steps.** Ticking a repeating task writes the next one behind the task and everything indented under it. The next one gets copies of all steps and indented lines: open, without marks, their days moved as far as the task's. Steps still open under the finished one become `[-]` with the task's done time. A step that repeats by itself and has its own next line is not copied twice. Taking the tick off removes the next one when it is untouched and opens exactly the steps that were crossed out then; a next one that was changed stays. Lines written by build 425 or older come back as before. (8) **A tick taken off** in PARAGON is not brought back by another device that syncs later. While it is unclear (the other device's note may still be on its way) nothing is changed on either side; a day after this device first saw it so, when its syncs since then add up to three hours and no note is on its way from iCloud, the note counts. (9) **A repeating task's tick taken off in Apple Reminders** gives the note back like in the app: the untouched next one goes, the crossed-out steps are open again, and the reminders of the next one go without a question.
- **Build 425 — Reliability (30 Dec 2026).** No screen moved. Tests `Fix425…Tests` (sync, life, vault, handover, voice, outside, screens, fuzz). (1) **Quiet sync after a change.** A changed date, time or deadline starts one quiet sync 12 s after the last change by a button, 60 s after typing; at most one a minute; 30 s after the notes open. On the iPhone, leaving PARAGON with a change waiting, or while a sync runs, asks iOS for time and syncs at once; when iOS's time ends the sync stops before its next write. Never when the timed sync is off or Reminders access is missing. (2) **A sync held still** for 5 minutes writes nothing from its old reading and starts once afresh. After 5 minutes awake it says so. (3) **A line changed during a sync** keeps his words; a tick from Reminders is put on the changed line. (4) **A tick in Reminders** is carried into the note before words and dates are compared, unless another device has seen the tick or synced the task as open after it. (5) **Archived projects**: PARAGON's own alarm comes off (20 reminders a run, looked at once an hour); his alarms and the reminder stay; shared projects are left out; back from the archive, the alarm is set again. (6) **Repeats**: the next line gets its mark by a rule, the same on every device. (7) **The deadline list** is known by its identity and by what it holds, also after a rename. (8) **Put back and Undo**: tasks whose reminders are gone get new marks and new reminders; the note carries `put-back: <time> ^t…`, and other devices do not cancel those tasks. A put-back that could not finish is tried again for 7 days. (9) **A newer note on its way from iCloud**: lines from outside, Seedboard ticks, voice lines and late voice tasks wait, 120 s of time at work at most; 3 s pause at a start, after 30 s away and when the Mac wakes. (10) **A rename cut off** is finished at the next start, up to 7 days later. (11) **Backups**: a copy is checked against its own list; files left out are marked `@skipped`; such a daily or sync copy is tried again after 6 hours, every other copy at once; a restore says what could not be put back. The daily copy is made at each new day. (12) **Voice**: the sound goes only after the note was read again with every word; three tries, none counted while the speech model is missing (7 days) or PARAGON is put away; a late summary is given up after 14 days; a renamed note is found by its words and its time. (13) **Presses before the notes are open** (reminder, widget, link) are kept two minutes and answered when they open. (14) **Widget ticks** carry the day of the press and are made once. (15) **Calendar**: one day of a repeating event is changed or removed by its own date; a day moved or removed in Calendar is refused, nothing is saved. (16) **Pages**: ⌘N, quick capture and the capture button wait for the open page; a swipe down keeps typed words. (17) **Midnight**: Time Blocks moves on when it stood on today; "Caught today" starts at nothing. (18) **Handed-over things** wait 7 days for a project still in iCloud; a Steward task goes to the Inbox after a day; a Seedboard tick is given up after a day, and PARAGON says so.
- **Build 422 — Make project (release R3 of the plan "from idea to project", 29 Dec 2026).** Tests `MakeProject422Tests` (one per rule) and the screen test `testAnIdeaInTheInboxBecomesAProjectOnOnePage`. (1) **Doors.** `Make project…` on an Inbox note row (`inbox.note.makeProject`; a written line and a voice line, not an attachment), in the line menu of a line to sort (`inbox.line.makeProject`; **Turn into a note › Project** and **New note from this line… › Project** stay as in 421: an empty project from his template), on the page of a recorded thought (`page.makeProject`; a resource with `source: voice`, not archived, not a conflict copy) and on the recording page after Stop (`voiceLive.makeProject`; it keeps the thought, closes the page and opens Make project once a rename started by a new title is finished (`startMakeProject(fromVoicePath:renamedTo:)`, asked every 0.2 s for at most 90 s, "Giving the note its new title…" after one second; it gives up in words, never opens over an error message, and takes the note at its old place or under its new title, never "the newest thought"); when the note is not on the device yet it says "The note is not here yet. Make project is on its line in the Inbox."). (2) **The page** (`AppSheet.makeProject`, `MakeProjectSheet`, title "Idea to project"): the idea's words (4 lines, **Show all** over 220 letters; for a voice note its Full text, else its Summary; a remark when the note has no words or is not here), **Name** (suggested: the first sentence, at most 60 letters, without `[ ] | # ^ / \ : " *`; for a voice note its title without the date), four questions `Done when`, `Why`, `First step`, `What could stop it`, each with **Answer by voice** (the on-device dictation of Quick capture, one listener for all four; typing into the listening box stops it; Stop keeps the words), **Deadline** (2 weeks, 1 month, 3 months, Pick a date… with a calendar from today on; a second press clears), **Shared with <name>** as a switch (the name most often found in `shared-with:`, else Anna) with the one line about sharing the list in Apple Reminders, and the mind-map line. Nothing is required but a name. Cancel and a full-colour **Make project**; the page cannot be swiped away. Mac: Return in a box is a new line, Tab goes to the next question (⇧Tab back), ⌘Return makes, Esc cancels; the keys line is pinned at the foot. An Inbox note line counts as a recorded thought only when it reads `[[Title]] — voice note, …` or `… — meeting, …` and the linked note, when it is here, is a voice thought; any other line that starts with a link is plain words. (3) **What is written** (`MakeProject.note`): one new note in the projects folder with `type: project`, `id: p-…`, `status: active`, `created:`, `due:` when a deadline is set, `shared-with: [name]` when the switch is on, `made-from: <key>`; then `# Name`, `## Idea` (the words; for a voice note also "From the voice note [[Title]]."), the answered questions as `## Done when`, `## Why`, `## First step`, `## What could stop it`, `## Tasks` with the first step as `- [ ] …` (one line, list marks and `^` removed, at most 200 letters; with a line to sort its own task line and what stood under it move in too), and `## Material` with `- [Mind map](seedboard://project?…)` only when `seedboardOpensProjectMaps` (ability file says `projectMap` AND `seedboard://` opens). Answers and the idea's words go through `MakeProject.plain`: a line's leading `#` marks and code-fence marks (three or more backticks or tildes) go, a tick box becomes a plain bullet, a line of only dashes becomes a blank line; nothing is cut. (4) **One write.** Order: the edits in hand are saved; guards (no folder; the folder still arriving); a project already made from this idea is opened instead; the note is built in memory under a free file name (a taken name makes nothing); a **slip** is written on the device (`make-project-<vault>.json` in Application Support: key, project path and id, the Inbox line and how many equal lines stood before it); the project is written in ONE atomic save (on failure the slip goes and nothing was made); the idea's line is taken out of the Inbox (`Vault.settle`, two tries); the slip goes. At every look at the waiting list (`drainOutbox` → `finishMakeProjects`) each left-over slip is settled: project there → the line leaves; project file there but not readable → kept, at most 7 days; project not there and not merely away in iCloud → the slip is forgotten and the idea stays; the Inbox not readable → later, for at most 7 days. Closed at any point this leaves the idea, or the project and (until the next start) the idea's line, never neither. (5) **Never twice.** The key of an idea: `n-<hash of the folded words>` for a written line, `t-<mark>` for a line to sort with a mark, `v-<hash of the voice title>` for a recorded thought. `MakeProject.project(madeFrom:voiceTitle:in:today:)` finds the live project with that `made-from`; a second press opens it, takes the line out and says "This idea is the project … already." Asked with every key the idea may have had (`keys(for:)`: a line to sort with a mark also answers to the key of its words, because the sync may have written the mark after the project was made). A `n-` key answers only for a project made within 7 days (`wordsKeyDays`): the same short words captured again later are a new idea. A `v-` project is also found by its line "From the voice note [[Title]]." (a rename keeps that link pointed at the note). Before the write the line to sort is found again in the Inbox as it is now (`AppModel.current`: the same block, else its mark while it still says the same words, else its words when exactly one open line of its own says them); when no line can be found the project is made and the message says its line "changed meanwhile and was not taken out. If it is still there, remove it by hand." A line to sort that was reworded after its project was made is not taken on a second press either: "The project … was made from this line, and the line was changed since. It stays in the Inbox." One page at a time: a second press while the page is up does nothing. A line that left is told to the Reminders bookkeeping with the existing `rememberRemovedHere` (through `taskLinesLeft`, after the notes were read again), as every other removal in the app. (6) **The mind-map link** (contract for Seedboard, plan section 7 "From R3"): `seedboard://project?board=<uuid>&project=<id>&title=<title>&outline=<text>`; the outline is plain text, one thing a line, a tab = one level deeper, with the heading lines Done when, Why, First step, What could stop it, Deadline; each answer one line of at most 240 letters; `(`, `)` and `+` are percent-encoded. `Add mind map` on the project page sends the same outline, read back from the note's chapters. (7) **Not changed:** the waiting-list line, the Reminders sync, **+ New › Project**. A build 421 or 420 shows such a project like any other and leaves `made-from` alone. (8) Test switches: `-paragon-idea-sample` (one idea in the Inbox), `-paragon-voice-idea-sample` (a recorded thought with its line), `-paragon-day` (the test copy by day on a Mac set to dark; test vault only). `SheetChrome` has `returnActs:` (false = the main button answers to ⌘Return).
- **Build 424 — Projects on Today (release R5 of the plan "from idea to project", 29 Dec 2026), with one count, Stalled, one wording for a project's date, one late colour and one clock mark.** Tests `ProjectsOnToday424Tests` (12), the screen test `testTodayListsRunningProjectsWithTheirNextTask`, pictures `Pictures424` (only with `TEST_RUNNER_PICTURES=1` and `TEST_RUNNER_LOOK_DIR`). (1) **The ONE count** (`TaskCount`, Core, `ProjectsOnToday424.swift`): `TaskCount.counts(_:)` is true for a top-level line that is not cancelled, not repeating (`repeatRule` or an unread repeat), not someday and not `#milestone`; `done`/`total`/`open`, `ofText` ("5 of 8"), `openText(_:)` ("3 open"). `Note.taskCount`; `Note.progress`, `ProjectLine.done/total/openCount`, `ChainProject.openTaskCount`, `ProjectHealth.openTaskCount`, the goal health's open count, an area's sub-area count and `WeeklyFinished`'s bars all read it. `WeeklyFinished.lastFinished` and `Stalled` still look at any ticked line (a ticked step is work). Views: the page heading "Tasks, N open", "N finished", the band "N open tasks · X of Y done", the note list, Goals, the Map, the Inbox's area and project rows, the Calendar's note rows. Counts of a list (sidebar Actions, a tag, a section's capsule) stay counts of the rows. (2) **Stalled** (`Stalled`, Core): `Stalled.days(of:tasks:today:after:)` gives the quiet days of a project that is `.active`, not archived, and not "only waiting" (open lines, no next thing, one of them waiting); counted from the newest `@done` day not after today of any line; **when any ticked line has no day** (it may be newer than every dated tick), from the later of that day and `Note.contentChangedAt`, and never when neither is known; nothing ticked at all: from `created`, else never; stalled from `after` days on (`Stalled.days` = 14; the app passes `VaultConfig.staleProjectDays`, the stepper in Settings › Weekly review, 3...90, now worded "A project is stalled after N days with no task finished"). `Stalled.text(days:)` = "Stalled 16 days". `ProjectLine.stalledDays` (nil when the need is waiting-only); `ProjectLine.needsALook` is also true when stalled, so the Projects band's figure, `BoardColumn.needsALook` and the group headings count it. Review: `ProjectHealth.Flag.stalled` replaces `.stale` for a project (an area keeps `.stale` by file change), `ProjectHealth.stalledDays`, `words(for:)`. No notification. View `StalledCapsule` (ids `project.stalled.<path>`, `today.project.stalled.<path>`; the area page has it as the fact `stalled`). (3) **Today** (`TodayProjects`, Core; `TodayProjectRows`/`TodayProjectRow`, `TodayProjects424.swift`): `isRunning` (active, not archived), `ProjectLine.isLate` (running and deadline passed or `overdueCount` > 0), `ordered(_:)` (late, stalled, rest; inside each the earliest deadline, none last, then the handed-in order of the Projects list), `shownFirst` = 5, `shown(_:showingAll:)`, `showAllText(count:)` ("Show all 7", nil up to five), `showFewerText`, `nextTasks(of:)`; `NoteIndex.todayProjects(today:stalledAfter:)`. `TodayView` reads the lines from `model.projectGroups`. **The task lists are complete** (fix round after the second reviewer; the first 424 took a project's next task out of Overdue / Due today / Important, which made the page untrue: a folded Projects section hid due tasks, the band and "Nothing due today" left them out, "Move every overdue task" skipped them, and a pick dropped out with "Show the first 5"): `TodayTasks(index:today:)` is the 423 rule again (`overdue`, `dueToday`, `fromTodayNote`, `important`, each task once among them, `allLists`); `count` = overdue + due today + today's note = `SidebarCounts.today`. A project's row is a summary and names `ProjectLine.nextTask` whatever list holds it; its `TaskRow` has `idPrefix: "today.project.task"`, so the copy in the row and the one in a list are each found alone (`task.<title>` stays the list's). `TodayTasks.sectionByID` says which list holds a task; `nextTasksOnlyInRows(of:)` gives the next tasks that no list holds. Picking: `shownProjects` is ALL projects (no Show all button), `PickingLists.projectNext` = `nextTasksOnlyInRows(of: every running project)`, so **Marked first** finds a task of project 6+; the row draws `PickingRow` only for those, else the line `today.project.pickElsewhere.<path>` ("Next: …. Pick it under Overdue, below." or "Marked first, above"); no clock. **Layout** of the next task and its button is `clockBeside(_:)`, a fixed rule (iPhone, title ≤ 14 letters, no minutes, no `who`, text size ≤ `.large`: beside; else under) — no `ViewThatFits` around a row whose title can be renamed in place, and never one inside another. **Next task**: `Note.nextThing(in:)` skips `#milestone` lines at both steps. **Late, one rule** (`ProjectLate`, Core): `overdueTasks(in:on:)` = open lines with `isOverdue` (do-day or deadline passed), `deadlinePassed(_:on:)`, `hasPassedDate`; `ProjectLine.overdueCount`/`deadlinePassed`/`isLate` and `NoteIndex.health` (`overdueTaskCount`, `.pastDue`) read it, so Today's order, "N overdue" on rows and the review agree (until 423 the row counted the do-day only). `TaskDeadline.hasPassed` (strictly before today) colours a task's deadline; `isPressing` (on or before) only decides that it stands on Today. **Running, one rule**: `Note.isRunningProject`, `ProjectLine.isRunning`, `SidebarCounts.runningProjects` (the phone band's "N running · M on hold"); `liveProjects` stays running + on hold (the sidebar's number, "N projects in M areas"). **Words**: `ProjectLine.noNextText` ("No tasks yet" only when `hasTaskLines` is false), `noNextActionText`, `noTasksYetText`; Today, `ProjectRow`, `ProjectOverviewWords.next`, the Cards (which say "Next: …" or these words when nothing is counted) and the area page use them. **Marks**: "N overdue" = `exclamationmark.triangle` in `TodayProjectRow`, `ProjectRow`, `AreasView` (was `exclamationmark.circle`), `ReviewView` (was `clock.badge.exclamationmark`, twice) and the widgets (was `clock.badge.exclamationmark`, which `WidgetMark` did not know and drew as the project flag); `ProjectFacts.Fact("", words)` is a fact in words only ("Due after its goal", the next task's "45 min"); **How long** on the task menu is a plain `Text`. The review's project date and `ProjectDeadlineChip` use `deadlineText` and `Theme.late` once passed. The note page shows no "N finished" at 0. `NoteShare.factsLine` counts with `TaskCount`. `WidgetLook.overdue` = D4640A / FFA23A, the widget's own copy of `Theme.late`. Ids: `today.projects` (heading), `today.project.<path>` (row, children contained), `.name.`, `.count.`, `.deadline.`, `.overdue.`, `.stalled.`, `.clock.`, `.clockRunning.`, `.noNext.` + path, `today.projects.showAll`. `TaskRow.ownClockButton` (false in the row, so the Mac's hover timer is not a second button). The button's label is an `HStack` of mark and words, never a `Label` (in a list a fixed-size label drew the mark alone). (4) **One wording**: `ProjectLine.deadlineText(_:today:withDay:)`; the note list, the Map box, the area page (mark `deadline`, was `flag.checkered`) and `ProjectDeadlineChip` (mark `deadline`, was `calendar`; `withDay: true`) use it. (5) **Late**: `Theme.late` (`Look.swift`) = `Theme.attention`; Debug builds read `-paragon-late orange|red|lilac`. Used by `ProjectRow`, `ProjectOverviews`, `AreasView`, `DeadlineLabel` (mark grey until pressing), `TaskRow`'s date, Inbox, Waiting for, Calendar month grid, Goals, the note list, the review's overdue fact and Today's Overdue heading; the widget target has its own copy, `WidgetLook.overdue`, to be changed together. (6) **Clock**: `NoteClockButton` = mark `timer`, tint `Theme.planBlockTint`; `GoalBar` copper; the timer mark of `TimeSpentFact`, the weekly goal chip and the review's hours row copper. (7) **Test switches** (Debug, `TestVault.addProjectsSample`): `-paragon-projects-sample` = six invented running projects (late, stalled 16 days, 9 days left, all tasks finished, one more, one with no tasks) and one late task in an area "Home"; `-paragon-late-sample` = only the late project and that late task, so the late row and the Overdue heading fit one screen (the three pictures of the late colour).
- **Build 423 — Alarms you can trust (release R4 of the plan "from idea to project", 29 Dec 2026), with the template's parts and Undo for Make project.** Tests `Alarms423Tests` (33), `MakeProject423Tests` (11), the screen tests `testTheAlarmQuestionIsAskedOnceAndABellShowsOnlyARealAlarm` and `testUndoAfterMakeProjectBringsTheIdeaBack`. (1) **The rule** (`Alarms`, Core): the moment a task wants is its date at its time, or at 09:00 (`Alarms.nine`) when it has no time, in the device's time zone. `Alarms.settled(_:for:lastOwn:now:)` gives the dated alarms a reminder should carry: every alarm that is there stays, except PARAGON's own former one (`TaskLink.ownAlarm`, what this device last put or saw at the wanted moment) when the wanted moment has moved; the wanted moment is added only when it is still to come and not covered (a timed task: an alarm at that moment, within 60 s; a day without a time: any alarm on that day). A done task is not touched. (2) **Reading back.** `ReminderRecord.alarms` holds the reminder's time alarms (an alarm with a date, or one counted from the due time); `RemindersStore.update` returns the record as Reminders kept it; `TaskLink.alarms` is what came back, and the bell reads only that (`Alarms.shown`: `.rings(next alarm after now)`, `.noAlarmYet` while the wanted moment is ahead, else nothing). (3) **09:00 handed back as a time** (`Alarms.withoutOwnNine`): a reminder of a task without a time that comes back with due time 09:00 and PARAGON's alarm at that moment is read as "no time"; the note is never given 09:00. (4) **In the sync** (`SyncEngine`): a new reminder is created with its alarm; a linked one gets it (or gets it back) in the branch "nothing changed" as one more write, counted in `SyncReport.alarmsSet` ("3 alarms set"); when the note or the reminder won, the alarm is settled in the same write. A task that loses its date keeps its reminder and loses only PARAGON's alarm. Fingerprints are taken without PARAGON's own 09:00, so an alarm alone never makes "both changed". (5) **Deadlines** (`settleDeadlineAlarms`): for each running project (`Alarms.deadlineRings`: kind project, `due:`, not archived, not a conflict copy, not ended, sync on) two reminders in the reserved list `PARAGON Deadlines`, 7 days and 1 day before at 09:00, marked `ams-para-deadline:<project id>|<days>` in their notes, titled "<title>: deadline in 7 days (Mon 1 Feb)" / "<title>: deadline tomorrow (…)". Only moments still to come are made. A missing one is made by the second sync at least `goneGrace` (120 s) after the first that missed it, so two devices do not both make it; two with one mark → the older stays, the other is ticked off. The memory is `SyncState.deadlineAlarms` (`DeadlineLink`: reminder, day, alarms) and `deadlineAlarmsWaiting`. Deadline moved → the reminder's day, title and alarm move. Day over, or the deadline taken away on this device → ticked off, never removed. One he removed in Reminders is not made again until the deadline moves. A deadline reminder of a project this device does not know is left alone. A note whose list would be called `PARAGON Deadlines` is left out of the sync with the reason. (6) **A list clash holds only its note:** a new note named like a list PARAGON did not make is treated as kept apart for that run (`SyncReport.listsToJoin`, `notesLeftOut` with the reason); the run finishes; the app then asks with `MassChangeSummary(heldJoins:)` (alert "Synced. One question"; Do it / Keep them apart / Cancel), a timed sync says it once. Only a real mass change still stops a run. (7) **Asked once per device** (`Alarms.Choice.from(minutes:asked:)`): never chosen (no `autoSyncMinutes` in the device's settings and no answer) → the card "Alarms for tasks with a date?" (`alarms.card`, `alarms.turnOn`, `alarms.notNow`) once the notes are here, no other dialog is up and the start screen has gone; **Turn on** = 15 minutes (`Alarms.standardMinutes`) and a sync; **Not now** (also a tap beside the card) is stored as "no". (8) **On screen:** `AlarmFact` on every task row after the date (`task.alarm`, `task.noAlarm`), the hint line of the date window's Date page (`AppModel.alarmLine`), `ProjectAlarmFact` under the deadline chip (`project.alarm`, `project.noAlarm`), `AlarmSettingsLines` in Settings › Reminders sync (`settings.alarms`, `settings.alarms.older`), the line in the sharing window (`share.alarms`). A task in a note that is not synced shows nothing on its row. A device that does not sync by itself reads the newest sync memory of any device in the folder when that is newer than its own. (9) **Older devices:** `Alarms.olderDevices` (build below 423, seen in the last 60 days, from the device files) → "iPad mini is on PARAGON 422: an alarm can be lost when it syncs. This device puts it back at each sync." (10) **Apple Reminders through EventKit** (`EventKitRemindersStore.applyAlarms`): only dated alarms that are not wanted are removed; a wanted one is added unless an alarm counted from the due time already rings then; place alarms are not touched. (11) **Make project, the template's parts** (`MakeProject.note(…template:)`, `Vault.projectToMake(…template:)`, `projectTemplateForMake()` which never waits for iCloud): the template's text with `{{date}}` filled, then his name; each part PARAGON writes (Idea, Done when, Why, First step, What could stop it, Tasks, Material) goes under the template's heading of that name (level 2 or deeper, any case; **Done when** also under **Outcome**, `otherNames`), below what stands there; a part with no heading is added after the part before it in 422's order, Material at the foot. The template's facts are taken; id, title, deadline, `shared-with`, `made-from`, `created`, type and status are the project's own. Answers go through `MakeProject.plain` first. No template or an emptied one → 422's form; not here yet / unreadable / the first task cannot be read back → 422's form and one line saying so. (12) **Undo** (`MakeProject.UndoSlip`, `Vault.putIdeaBack`, `removeMadeProject`, `AppModel.undoMakeProject`): offered for 10 s (`undoSeconds`) only when the lines that left are known. Order: slip written (`make-project-undo-<vault>.json`) → the idea's lines added to a fresh read of the Inbox (at the exact index when the Inbox is unchanged; else between its old neighbours; else at the end of Tasks or Notes) → the project to Removed (`vault.trash`, put-away log) → slip gone. Already back (same `^t` mark, or one more equal line than stayed) → not added again. At the next start a left-over slip is settled: idea back and project there → the project goes; idea not back → the undo is forgotten and the project stays; unreadable → asked again for up to 7 days. Never in the middle of a sync (waits up to a minute). (13) Test switches: `-paragon-alarm-sample` (three dated tasks and a deadline with a sync memory written by hand), `-paragon-ask-alarms` (the question in the test notes), `-paragon-alarm-probe` (simulator only, Debug only: the real sync against the simulator's Reminders, result in `Documents/alarm-probe.txt`). (14) **After the second review (same build):** a deadline reminder stays open for the day it rings (`standing`) and is ticked the day after; those of a removed, finished or archived project are ticked by the device that had them in its memory; `DeadlineLink.tickedHere` = PARAGON's own tick, undone when the deadline comes back (his tick never); `DeadlineLink.listID` = the list it was in, gone → made again; the list is held like other lists on a device whose Reminders are arriving (`holdsLists && otherDevicesSynced`), and while it is missing only `Alarms.makesDeadlineListFirst` (smallest device id among devices on 423+ seen in 7 days) makes it after `goneGrace`, the others after `listsWait`. `ReminderRecord.alarmOffsets` = alarms counted from the due time, read only; `ringMoments` (dated + counted) feeds `TaskLink.alarms` and the bell; `Alarms.settled(_:moving:)` counts them as cover and never writes them. `withoutOwnNine` strips a 09:00 due time on any day of a task without a time (price: 09:00 set by him in Reminders on such a task is not taken; a 09:00 time removed in the note stays as a time in Reminders). `SyncEngine.lastOwn(of:in:)`: a link from 422 (`alarms == nil`) takes the reminder's due time as the former own alarm. The question is `AlarmQuestionCard` (not `.questionCard`): only its two buttons answer; `putOffAlarmQuestion()` (tap beside, Escape) closes it for this run. `deadlineAlarmWords(for:)`: "No alarm yet" / "No alarm: ticked off or removed in Reminders" / nothing. `Alarms.shown` is `.nothing` when his own alarm on the day has rung. No bell in Settings or the share window. `refreshAlarms` takes another device's memory only when it holds alarms. `MakeProject.outline(of:)` reads only the last block under the template's own heading (Outcome). **Known limit, not built:** two devices in two time zones can leave a timed task with two alarms. (15) **After the re-review (same build):** PARAGON's own tick is the line `ams-para-ticked` in the reminder's notes (`Alarms.ownTickMark`, `isOwnTick`), so every device may open it again; `DeadlineLink.tickedHere` only mirrors it for the words on the page. A reminder whose project is not among the notes read is ticked by a later sync, `goneGrace` on (`SyncState.deadlineGoneSince`), and only when every note was read. One he moved on after it rang (`known.day == standing day`) stays open until its day is over. While the list is missing: `listsWait` when another device's sync memory (30 days) holds deadline alarms; else the first among devices whose sync memory was written in the last day makes it after `goneGrace`; an alarm due within `listsWait` + 30 min is made at once; only the short wait counts into `report.alarmsWaiting` (the app's quiet follow-up sync). `settledAlarms(…found:)` counts "from the due time" alarms from 09:00 when the reminder came back with 09:00 folded in; `keepFoldedNine` keeps that due time on a write. `noteAlarms` keeps `ownAlarm` on a ticked task. `MakeProject.outline(of:template:)` leaves out the lines the template itself has under a heading (replaces "last block only"). Third review, small: an alarm due soon is made at once also when another device has the list; a refused move keeps the old day in the link; a sync memory that cannot be read now counts as "has the list"; an unreadable note only blocks ticking for projects that are not among the notes; only PARAGON's own lines in a reminder's notes are replaced (words beside them stay).
- **Build 421 — project identity, Material, Share into a project (release R2 of the plan "from idea to project", 28 Dec 2026).** Tests `Build421Tests` (14), `UnreadPage421Tests` (1) and the screen tests `testAHandOverGoesIntoTheProjectHePicksAndShowsInMaterial` and `testAHandOverNotReadCanBeShownAndRemoved`. (1) **A project's id.** Frontmatter `id: p-<12 hex>` (`ProjectID`). `Vault.createNote` writes a new one into every new project (a template's own `id:` is written over). A project without the line has a worked-out id (`Note.ownProjectID`): the first 6 bytes of SHA-256 over `created:` and the project's first known place (the oldest entry of `former-paths:`, else its path now), so every device works out the same one and a rename does not change it (the rename writes `former-paths:`). The id is written to the file only inside a write that happens anyway: rename, Archive, Put back, a hand-over into the project, a Material line added or removed, and the first change the app itself makes to the project (`AppModel.save`: a tick, a status, a new task). No write is ever made for the id alone, and typing in the editor never writes it (`saveText`), so the editor's text never changes under him because of it. `ProjectIDs` (built with every `NoteIndex`) is the one list that answers "which note has this id" and "which id has this note": when two notes claim one id, the winner is live before archived, a written id before a worked-out one, the older `created:`, the shorter path, then the path; the loser answers to a second worked-out id, and its next write puts exactly that id into its file (`idToWrite`: the same at every call and on every device, never a random one). A conflict copy ("… (conflict yyyy-MM-dd HHmm).md") never answers to an id; renamed, it gets a new one. An archived project keeps its id and is found by it. The Steward's own project notes have none. (2) **Links.** `AppModel.link(to:)` writes `amspara://<title>?id=<id>` for a project (time blocks in the calendar); `note(forLink:)` looks by id first, then by title, so a link made before 421 and a 420 device both still work by title. (3) **The waiting-list line** keeps its shape; three optional fields: `targetID` (a project id), `key` (up to 80 letters) and `as` (`task`, `milestone`, `material`). Writers leave `target` at `inbox`, so build 420 files the line in the Inbox. A field of the wrong shape is read as absent; an unknown `as` word is filed as `asTask` says. The capture link takes the same three (`targetID`, `key`, `as`) and `pick=project`. (4) **Where a line goes** (`NoteIndex.place`): no `targetID` → as before. Project found and live → into it. Archived → the Inbox, message "Filed in the Inbox: “X” is in the Archive." Not found → the line waits (goes back to the waiting list as its original bytes) while the notes folder is still arriving, while the line is under 24 hours old, and until a second look at least 5 minutes after the first miss in this run; then the Inbox, "Filed in the Inbox: its project is not on this device." The first miss is kept in the settings, so the second look may be in a later run of the app. While a line waits it is not counted as "kept for later" and the notes are not read again for it; the app says once "1 hand-over waits for its project to arrive from iCloud." (5) **What it becomes** (`Vault.hand`): `material` → `- [Title](address)` under `## Material` (made at the end of the note when missing; only a heading of level 2 or deeper counts, so a project that is itself called "Material" keeps its tasks out of the panel; the same for Milestones); pictures and PDFs sent along are copied in and linked there; `milestone` → a task tagged `#milestone` under `## Milestones`; else a task under Tasks, or a line under Notes when `asTask` is false. The project's id line is written in the same write. Message: "Added to <project>" with **Show**. (6) **A key is never added twice.** A line with `key` becomes a task whose mark (`^t…`) is made from the key. It is not added when the mark is already anywhere in the notes (index), was filed earlier in this run, or stands in the project's file as just read: "Already in <project>." Material is not twice by its address; a keyed line of notes (`asTask` false) and a Material line that ends in the Inbox are not twice by the line itself. The marks of all notes are read once per look at the waiting list (`NoteIndex.taskMarks`), not once per line. The rule holds per device: the same key filed on two devices before their notes have met gives two tasks. (7) **The age rule.** A line that came out of `capture-unread.jsonl` (kept by an older build) and is more than 7 days old goes to the Inbox as a plain line "Handed over on <day>, read only now: …", never into a project; a Seedboard tick that old ticks nothing and becomes the line "Ticked in Seedboard on <day> …". Such a line that cannot be filed goes back into the unread file, not the waiting list. The taken file that was the unread file is named `capture-outbox.unread-<id>.jsonl`, so a look that was stopped half-way still knows next time where its lines came from. (8) **Material** (`Material`, Core): the lines of `## Material` up to the next heading of the same or a higher level; a line is `- [Title](address)` or `- ![Title](address)`. Group by address: `seedboard:` → Mind maps; `http`, `https` → Pages and videos; `message:`, `mailto:`, `amsmail:`, `amsmailcompanion:` → Mails; a path in the notes folder, `amsfilemate:`, `file:` → Files and scans; anything else → Other. In a title square brackets become round ones and a line break a space; what another app or the share page hands over is kept to the last letter, only a name typed in **Add link** is held to 300 letters; in an address a space and round brackets are percent-written. The same address is one line. The panel (`MaterialPanel`) stands under Tasks on a live project's page, folds (one setting for all projects), shows each group that has lines, "Nothing yet. Add a page, a video or a file, or share it to PARAGON from any app." when empty, and the capsules **Add link** (a sheet: address, **Paste**, an optional name, "Goes to <group>", Cancel and Add; `www.` gets `https://`; an address without a scheme or with `javascript:` is refused with a line of words), **Add file** (pictures and PDFs; copied into the notes folder like any attached file) and **Add mind map** (only when Seedboard's ability file says `projectMap` and the system can open `seedboard:`). A tap opens: a web or app link through the system, a picture or PDF in PARAGON's own viewer (found through `LinkPlaces`, so also after Archive and Put back); another file gives a message. **Remove from Material** (hold / right-click) removes the line only and offers Undo, which puts that very line back at the end of the section (`Material.remove` gives back the text it took out). (9) **Two devices.** `Material.threeWay` runs before the old text merge in the editor's save: when the section differs on both sides and both only added lines, the result holds the base lines, then theirs, then mine, each address once; when either side removed or changed a line, the old merge decides (a conflict copy when it cannot). (10) **Share into a project.** The app writes `share-projects.json` into the app group (`ShareProjects`: build, and each live project's id and title, most recently changed first), with the widget snapshot and at each look at the waiting list, only when the notes folder is not arriving and holds notes; so a new phone shows no projects in the share page until PARAGON has been opened with its notes. The share page shows "Or add to a project": 6 rows, a **Find a project** field above 6 projects, at most 30 matches; a tap writes the line with `targetID` and `as: material` when a link, file or address is shared, else a task (a line of notes with "As note"), shows "Added to <project>" for 0.9 seconds and closes. Save still goes to the Inbox; on the Mac, Return in the search field does not save. (11) **The chooser.** `amspara://capture?…&pick=project` (also `amspara-pick://…`) without a `targetID` puts the hand-over into `projectPicks` (kept in the settings, so it survives a quit) and shows **Add to a project**: what is to be added, the live projects (most recently changed first, a search field above 6, 40 rows at most), **Inbox**, **Cancel** ("Not added."). The sheet cannot be swiped away (on the Mac Escape is Cancel); several hand-overs are asked one after the other; a tap counts only for the thing that was shown when it was made, so a double tap never files the next one unseen; what waited from the last run is read before a new one is added, also when the pick link itself started the app. With `targetID` the line is filed straight away by rule 4. (12) **For other apps.** `abilities/paragon.json` is now `{"build":421,"can":["targetID","key","pickProject"]}`; the second link name `amspara-pick` is registered, so "can this PARAGON take a project pick" can also be asked of the system. PARAGON asks the system for `seedboard:` (`LSApplicationQueriesSchemes`). **R1's open points, settled here:** (a) the age rule above; (b) a reader of an ability file also asks the system whether the app is there, because the file stays when an app is removed; (c) writers look at the ability file first; the share page is the same build as the app, so it needs no look; (d) the three words are in; (e) Material file lines use `LinkPlaces`; (f) **Show** (his yes of 28 Dec): `UnreadHandOversRow` has a **Show** button when the count is above 0; `UnreadPage` lists `CaptureOutbox.unreadLines()` of every waiting list (the app from a `kind` that starts with `seedboard` or `filemate` or from an `app` / `source` field, else "From another app"; the words from `text`, else "No words can be read"; the day from `createdAt`; "Damaged, cut off half-way" for a line that is not a whole JSON object). **Remove** asks "Remove this hand-over?" — "It cannot be brought back." (with ", and its picture is removed too" / "its N pictures" / "files" when some wait with it); `removeUnread` reads the file again, takes out that one line by its bytes, writes the rest in one step with every other byte and the order untouched (the file is removed when nothing is left), and removes the line's waiting folder unless another waiting line names the same id. The page closes itself when nothing is left; Done, on the Mac also Escape. Nothing a kept line says is ever acted on by this page. Test `UnreadPage421Tests`, screen test `testAHandOverNotReadCanBeShownAndRemoved`. **From the second reviewer (same build):** nothing handed over is cut; the level-2 rule for the section; Undo puts back the right line; the settled id for a copy; picks read before a new one is added; the wait message and the kept first miss; one pass for the marks; the double-tap guards; the name of the taken unread file; the id written at the first app-made change; the "Other" mark is the "opens another app" arrow, not a diamond (the milestone's sign in the plan) and not the chain link (Linked notes). **From the review of the fix round (same build, tested, not reviewed a third time):** a tap in the chooser carries the id of the thing its rows were drawn for, and no pick counts for half a second after the thing on top changed; an `id:` line that is not PARAGON's (a Zettelkasten number, a value with a comment, a list) is never written over, such a project goes by its worked-out id; the first app-made change writes an id only into a project with no `id:` line at all and never into a conflict copy (changing a written id stays with rename); the keys filed in a look are forgotten at the next look, when the notes have been read again, so a key he removed may come again; the wait words are said in the same message as whatever else the look did; a keyed note line or Material line that stands in the Inbox already is reported as "Already in your notes", not as filed; the Show page shows at most 300 letters of a line on one line and builds its date readers once; a first miss is not recorded while the folder's list is still arriving; only plain hex letters make a key a mark; the test sample never writes over an unread file that is there. **Known and left:** an old project's id is not in its file until 421 first changes the project; until then a device on 420 that archives it and puts it back, or renames it and renames it back, changes what the id works out to (a waiting line for it then goes to the Inbox after a day, a link falls back to the title), and so does a `created:` line edited by hand; two devices that hand Material into one project at the same moment make a conflict copy (the merge of Material lines runs only for the editor's own save); on a new phone the share page lists only the projects that have arrived; the Material panel is open on every project page, also when empty; an archived project shows no panel (its lines stay in the note); "As note" has no effect on a link shared into a project (it is Material); a mail has no Add capsule of its own (it comes by Share, by Mail Companion, or by pasting its link into Add link); files added with Add file are copied on the main thread; `as: milestone` is filed but has no panel yet (R7); the share page's project list is as old as the last time PARAGON ran on that device. A `## Material` heading inside a code block is read as the section. The new screens were seen on the iPhone by day and by night; on the Mac they were built and their screen test runs on GitHub, but no picture was looked at (the Mac was locked). Not touched: the Reminders sync.
- **Build 420 — safe hand-overs (release R1 of the plan "from idea to project", 28 Dec 2026).** Tests `SafeHandOversTests`, one per rule. Nothing visible changes except Settings › Quick capture › **Hand-overs not read**. (1) **The waiting list keeps what it cannot read.** `capture-outbox.jsonl` in the app group is written by PARAGON's share sheet, Seedboard, Packing (scans), Beast Mode and SimCard Menu; its line shape is unchanged. `CaptureOutbox.lines(in:)` splits a waiting file into lines this build reads (each with the bytes it was written with) and lines it does not (unknown `kind`, a missing field, a line cut off, not JSON); a blank line is nothing and a CR at a line's end is dropped. Before a taken file (`capture-outbox.<id>.jsonl`) is written again or removed, its unread lines are appended, byte for byte, to `capture-unread.jsonl` beside the outbox (`keepUnread`: `O_APPEND`, each line once however often it is handed in, so a run stopped half-way does not double it); when that file cannot be written, the lines stay in the taken file and the file stays. At every `drain(filing:)` the unread file is looked at: when at least one of its lines can be read by now (PARAGON was updated), the whole file becomes a taken file, the readable lines are filed and the rest goes into a new unread file. A line `file` throws for goes back into the outbox as its original bytes (not re-encoded), so fields a newer writer added (`targetID`, `key`, `as`) reach a newer PARAGON. A writer that had the outbox open before it was taken may still add to the taken file: before each rewrite and before the removal, bytes after those last seen are read as further lines. `SharedFiles.sweep` now also keeps the waiting folder of every id named anywhere in the outbox, the taken files and the unread file (`idsNamedInWaitingFiles`, read from the bytes, so a cut-off line still keeps its pictures). Settings reads `unreadCount` when the row appears: "None" or "N kept", and one line of explanation (`UnreadHandOvers`). The log says "capture: N lines this build cannot read" at each look. The unread file is per device (the app group does not sync) and is never removed or shortened by PARAGON except by taking a line in. (2) **Ability file.** `Abilities` writes `abilities/paragon.json` into the app group, `{"build":420,"can":[]}`, whole and in one step, at each look at the waiting list (also with no notes folder open) and only when what it says changed. `can` holds the agreed words (`targetID`, `key`, `pickProject`, `filemateGroup`, `worked`); each goes in with the release that can do it, none in 420. Reading another app's file (`seedboard.json`, `pomotimer.json`) is lenient: unknown fields passed over, a missing `can` is empty, a build written as text is a number, a missing or half file is nil = "can do nothing". The file stays when PARAGON is removed from a device. (3) **A frontmatter value is one line.** `Frontmatter.oneLine`: every kind of line break in a value (LF, CR, CR LF, U+2028, U+2029, U+0085, vertical tab, form feed) with the spaces around it becomes one space, when the value is set (`subscript` setter, so strings and each list item) — what is held equals what is read back. Before, `title: a⏎b` was written on two lines, the second read as prose and the whole block stopped being frontmatter: title, due, status and type were lost at the next read. `createNote` and `rename` make the title one line before it goes into the template's `title:` line, the heading and the file name. Lines read from a file are not touched. (4) **File links after a move.** Links to pictures and PDFs stay as written (`../Pictures/x.png`, relative to the note); only the note moves on Archive, so from `Archive/Projects/X.md` the same words pointed at `Archive/Pictures/x.png`. `LinkPlaces` reads a link as written first; when no file is there, from each former place of the note, the first where the file exists wins; with none, the answer is the one as written. Former places (`formerPlaces`): the path with the archive folder taken off (an archived note), `former-paths:` newest first (projects), and for a note outside the archive its path inside the archive (a link added while it was archived, then Put back). "Exists" counts a file iCloud still holds (`CloudFiles.exists`). Used by the editor (pictures, PDFs, gallery and its reorder), Read (`MarkdownPreview`, from `root`, so print works without a model), picture reading for Search and the search itself (there "exists" = "has read words"). The note's text is never rewritten, so a device on 419 loses nothing; it only still shows the broken links in archived notes. Not covered: the Inbox (never archived) and links that leave the vault. **From the second reviewer (same build):** (a) `Frontmatter.parse` heals a title broken over two lines by a build before 420: an unindented line without a colon straight after an unquoted `title:` line is the rest of the title (joined with a space; several lines in a row), unless it starts a list, a task or a quote (`- `, `* `, `+ `, `>`); a `title: "…` whose quote does not close on its line runs to the line that closes it (`closesItsQuote`, an escaped `\"` does not close), whatever those lines look like; only for `title`, so prose between two rules that starts with `Word: …` stays prose, and a blank line or a comment after the title ends it as before. A healed title has no source lines any more, so the note's next save writes it on one line and a device on 419 reads the note's facts again. Block-list items are made one line too. Values are also made one line when read (a lone CR or U+2028 inside a line). (b) `append(raw:)` writes a line break first when the file ends inside a line, in the same single write. (c) A former place from `former-paths:` with a `..` or `.` part, a backslash or a leading `/` is never used. (d) Only a link that ends in a picture ending or `.pdf` asks the disk; any other link is read as before. (e) `takeWhatWasAdded` asks for the file's size first and reads only when it grew. (f) `CaptureOutbox.unread` also counts the damaged lines (not a whole JSON object); the Settings hint then says "N is damaged (cut off half-way) and cannot be read" and promises an update only for the rest; `AppModel.readUnreadHandOvers` counts after every look at the waiting list and publishes both numbers (`unreadHandOvers`, `damagedHandOvers`), so the row is never behind; the row asks once more when it appears. (g) Read, print, Search and Ask your notes get the Archive folder's name from the settings, so a link added while a note was archived is found there too after Put back. The fixes after the second review round (quoted titles, list lines, published count) were tested but not reviewed a third time. **Known and left:** every picture or PDF link of a note costs one file check when it is shown (two or more when the file is missing); two unread lines with the very same bytes are kept as one; the unread file only grows and has no screen to look into or clear (a damaged line and its waiting pictures stay for good); everything in the unread file is taken in at once when a later build can read it, however old — the release that ships the first new `kind` or field must decide an age rule first; the ability file is not taken back when PARAGON is removed from a device; SimCard Menu on the Mac writes into the folder without the Team ID, which PARAGON's Mac app cannot read (to be changed in SimCard Menu).
- **Build 419 — quicker, one wording, one mark one meaning (audit 25 Dec 2026, findings 37, 38, 39, 51, 52, 54, 56, 57).** (37, 38, 39) `QuickerScreens.swift`: answers kept in a box inside `NoteIndex`, which is made anew with every change of the notes, so none outlives a change; the day and the name are part of the key. Kept: linked from, goal by name, open tasks, tag counts, goal chains. Search shows the letter at once and looks after 0.2 s (`SearchPause`); Return, boxes, Clear and saved searches at once. `OutsideLook` compares file dates off the main thread every 10 s and only asks for a re-read; dropped when the folder or settings changed or a sync began. Calendar notices are answered once after 0.5 s. Help pages are parsed once, guide pictures kept in memory. Tests: `QuickerScreensTests` set the quick way beside the plain way. (51) The visible word is Remove; the place reads "Removed". Its key, its identifiers and the folder `.ams-para/Deleted` keep their names. Where older lines of this document say Delete or Deleted for a button or that list, read Remove and Removed. (52) Escape = Cancel in the block, standard and reason sheets; Close notes folder… asks. (54) Safety = lock, Where did it go? = arrow back, loose notes on the Map = dashed ring; an unticked search box has no mark. (56) Guards for endless week hours, date-word patterns, days a month lacks (read as its last day), a fixed calendar and locale; an unreadable Steward message is set aside after 30 days. (57) `AppModelMessages`, `AppModelNavigation`, `AppModelVaultStatus` as extensions; stored values stay in `AppModel`.
- **Build 418 — honest screens, backups, iCloud (audit 25 Dec 2026, findings 26, 27, 30, 31, 32, 35, 40, 41, 43, 46, 47, 48).** Tests `HonestScreensTests` (26, 27, 32, 41, 43, 46, 48), `BackupsAndArrivalTests` (30, 31, 35, 40, 47). (26) Counts go by `pressingDay`; `TodayTasks` gives list and number, each task once: Overdue, Due today, today's note; Next actions and Important are listed, not counted. (27) Messages follow the answer of the save; `moveTasks` counts only tasks really moved. (30) `DailyCopy`: waits for notes still coming, 1 h at most (kept over a restart), then a part copy and the day stays open; "n notes missing" in Settings. Restore runs off the main thread behind a cover (`RestoreStage`), holds every save (`Vault.isHeldForRestore`, `VaultError.restoreUnderWay`), leaves out other devices' sync memory, device lines and old removed notes; a restore writes `.ams-para/restored.json` before its first file: until a device has finished one full sync, restored tasks get new reminders and older differences in Reminders lose (changes made there after the restore count; on the other devices the mark counts for a day); reminders of tasks made after the copy stay and are named in the report. The mark "restore under way" is written when copying starts; a cut-off restore is said at the next start. (31) `VaultArrival`: nothing is made by itself until iCloud has reported and been quiet for 5 s, at most 10 minutes while a folder is not listed or iCloud is at work (looks back off from 2 s to 2 min); what he opens himself always works; captures wait in the outbox. (32) `arranged: <save time> <last real change>` in the note keeps the day of the last real change. (35) `StartLog` (last 5 starts: phase and time, no titles) and the newest 5 MetricKit reports, on the device only. (40) Newest 5 of each kind a day, all under 10 minutes old, the oldest "before restore" of the day (14 days), always the newest whole copy. (41) `@repeat(day 31)` beside the typed rule, only while the month is too short. (43) `NoteMoves`; a system-search press waits up to 15 s. (46) `Note.isOnlyForReading` for a file that is not UTF-8; unchanged front matter lines, CRLF and the byte-order mark stay; `RowIdentity` = path, words, twin number. (47) The 10-minute look for second versions includes Work notes, templates, settings, saved searches, tags and first picks: lists are joined, settings kept as a file. (48) 5 s for the place, one look-up shared by several captures; default templates only for a folder with no settings file. An open editor with a refused save shows `note.notSaved` and tries again every 10 s; Read draws only the blocks `DayPlan` counts.
- **Build 417 — Reminders, widgets, captures (audit 25 Dec 2026, findings 18, 19, 20, 21, 22, 23, 24, 25, 49; release tooling 33, 50).** Tests `CapturesAndOldDaysTests` (18, 19), `RemindersTrustTests` (the rest). (18) `AppGroup` in `Vault/Capture.swift`: the Mac uses `D24ENP83QQ.group.com.schabbauer.amspara`, iOS the unprefixed group. (19) `snapshot.isStale(on:)` in Today's actions, What is waiting and One list; `WidgetSnapshot.dayEntryDates` puts an entry at midnight. (20) At every first link Reminders wins only when the reminder changed after the note's last write, else the ordinary conflict rule with its report; a tick on either side is kept; a completed reminder is passed over only when it was completed a day or more before the note's last write. (21) Up to 20 tasks removed on this device do not count for the brake; other changes count as before; the stop is a lasting state until a sync finishes. Own removals are remembered for 7 days and forgotten when another folder is opened. (22) A refused write is reported per task, the sync's own Reminders store is reset, and it is retried at the next sync; no access or a failed read still ends the run. (23) After a rename the same list is renamed at the end of the run; shared or name taken = `reminders-list: <old name>` is written into the note; a refused rename is tried again at every sync. Other devices follow the note's present list when it is provably the renamed one. A list renamed in Reminders is written into the note only at a later sync, at least 2 minutes on. (24) A missing reminder cancels its task, and a note with no file and no iCloud placeholder loses its link, only at a later sync at least 2 minutes on; the reminders stay. `Vault.save` refuses to make a file again that has gone. Archive and Remove wait for a running sync. (25) Shown on the note's page; "· N to look at" on the sync line. (49) A new device makes lists that other devices' notes need only once Reminders shows a PARAGON mark or list, or after 1 hour; a new user gets them at once. A failed note write is not remembered as done; the same `^t` id twice in a note is split; questions queue; reminders with the same mark are left alone when one of them repeats. Repeat rules set in Apple Reminders are still not read.
- **Build 416 — notes keep every word (audit 25 Dec 2026, findings 4, 5, 6, 7, 11, 14, 15, 16, 17, 34).** Tests `NotesKeepWordsTests` (4, 5, 6, 17), `ScreensKeepWordsTests` (7, 11, 14, 15, 16, 34). (4) `DayPlan.note` rewrites only block lines under "## Plan"; a line under a block travels with it, later text stays below; times inside a closed code block are not blocks; an indented line is never a block; after a paragraph, heading, checkbox, other bullet or code block only lines starting with `TB:` are blocks; blank lines between blocks become one. (5) `Note.taskBlock` and `removeTaskBlock` use the same line numbers: small steps plus text, bullets and closed code blocks indented under the task; unindented lines stay. After a refused save `Vault.move` leaves the task in both notes and says so. (6) `AppModel.makeNote` → `Vault.createNote(taskLines:)`: small steps go into the new note's Tasks in the same write, the line itself too when it holds more than words; `UndoableChange.madeNote`, refused when the note was changed since. (7) `Vault.purge(list)` removes exactly the notes listed when the question opened; ids `deleted.remove`, `deleted.removeCard`, `deleted.removeConfirm`, `deleted.removeCancel`. (11) Quick capture closes only with an empty field, no save under way and no question open; a refused line comes back in front of newer words. (14) `readTemplate` off the main thread, a new look every 2 s, no editor before the text is here; a missing template reads as still coming until iCloud's first report, 60 s at most; a refused background save is a quiet line (`template.notSaved`), an alert only on Save or leaving; `saveTemplate(startedFrom:)` merges a file changed meanwhile or keeps his version as "Name (conflict …)". (15) `AppModel.openEditors`, one entry per open editor (before: one shared `flushEditor`); a refused save keeps text and mark; words of a closed editor stay in memory, are retried at every flush and handed back on reopening. They, and the refused words of an open editor, are also kept in `Application Support/AMS PARA/unsaved-words.json` on this device (not in iCloud), tried every 10 s, and handed back at the next start by merging or as "Name (conflict …)". A path outside every notes folder becomes a conflict copy in Resources. (16) `addTask` returns Bool; `new.name.problem` shows the reason; `interactiveDismissDisabled` while there are words. (17) `WidgetTicks`: found by task id or by a project's former path, no age limit, a second tick only when the first save did not land, none while notes could not be read; a tick on a note that stays unreadable for a day is dropped and said once; one message names ticks that could not be made. (34) `UndoableChange.inboxNote`, 8 s; Return files only with words typed; borderless buttons in Settings.
- **Build 415 — the voice recorder never loses what was said (audit 25 Dec 2026, findings 1, 2, 3, 8, 9, 10, 28, 29, 45).** Rules in Core `Vault/VoiceWaiting.swift`, tests `VoiceSafetyTests`. (1) From its first second (refreshed each minute and at Stop) the recording is written into `VoiceRecorder.keptSounds` (UserDefaults `voiceKeptSounds`, `KeptRecording`: sound file, words, `wordsComplete`, marks, key points, meeting, state); `forget` removes entry and sound only after `fileVoiceThought` answered. No notes folder = the entry waits (no Inbox line any more). (2) `VoiceInterruption.step` decides: taken → stand still; given back / set-up changed → a new engine into the same words and sound; retries after 1, 2 and 4 s; then stop and file; also tried when PARAGON comes to the front. (3) `VoiceSoundSession.mayHandBack`. (8) `VoiceThought.datedTitle`: day, then a number, at most 80 letters. (9) `speechDied`, `speechFailed` or a wait in `tearDown` that ran out = words not whole → read from the sound (40 s at Stop, else later); the longer text wins. (10) `VoiceWaiting.next`; `readLimit` = length, at least 90 s; 3 tries; states waiting, nothingHeard (7 days), unreadable, wordsFiled, stuck; Settings › Voice › Recordings waiting (`RecordingsWaitingRows`). A .caf cut off by a kill was tried on the Mac and reads whole. (28) `speechLocaleCandidates` holds only the chosen language; order: speech model, dictation model of the same language, then `speechLastResort` (en-US), always said. (29) `readsInPieces` above 6,000 letters; `catchUpLimit` a minute per piece, at most 15. (45) `VoiceFiling.listed`, `VoiceTasksNotListed`, `skippedLine`, stale date on the Live Activity (4 minutes, renewed by a heartbeat each minute), `clearLeftOverCards`, sound kept as 16 kHz mono 16-bit, `isStarting`.
- **Build 414 — ten data-safety fixes (code check 25 Dec 2026, points P1–P10).** (1) *Small shared files*: `Vault/StateFiles.swift` — `StateFileRead` (`none`, `coming`, `value`, `unreadable`), `Vault.contentsNotHere(_:)` (placeholder beside the file, or `presence == .away`, or dataless), `readStateFile` (never waits; asks iCloud when coming), `stateFileForChange` (throws `VaultError.listNotHereYet(name)`), `fetchStateFiles()` (config.json, searches.json, tags.json, first.json; called by `downloadCloudFiles()`, not part of its result). `savedSearches()`, `knownTags()`, `firstPicks()` show nothing while coming; `addSavedSearch`/`renameSavedSearch`/`deleteSavedSearch`, `rememberTag`/`forgetTag` (now `throws`; `forgetTag` writes nothing when the tag is not on the list) and `firstPicksForChange()` refuse a change. An unreadable file that IS here starts from nothing, as before. (2) *Settings*: `Vault.configIsStandIn` is set in `init(rootURL:)` when config.json is coming (the file is not read there: no wait at launch); `save(config:)` then throws `settingsNotHereYet`, or — when the file has arrived — takes it over and throws `settingsJustArrived`; `reloadConfig()`/`reloadConfigIfChanged()` go by `configOnDisk()` and clear the flag; `bootstrap()` does nothing while the stand-in stands for a file still coming. (3) *Save check*: `Vault.isAnotherVersion(onDisk:loaded:)` = dates more than 1 s apart **either way**; used by `save(_:force:)` and `stopIfNewerOnDisk`. (4) *One file all the way*: `Vault.moveThenWrite(_:from:)` (move, then `save(force:)`, moved back when the write fails) in `rename` and `archive`; `moveToDeleted` writes the two keys into the note where it is and THEN moves it into Deleted (a file there never lacks them; the move failing writes the note's own words back); `deletedAt` = the `deleted:` line, else `Vault.deletedStamp(inFileName:)` (the first 15 letters of the name, "yyyy-MM-dd HHmm"), else the file's date; `deletedFileNames()` = name + file date, without files that are `.away`; `takeOutOfArchive` uses `moveThenWrite` too; `restore(_:)` moves back and writes, takes a placeholder at the target for "taken" (`CloudFiles.exists`) and throws `notDownloadedYet` for a Deleted file still coming; `deletedNotes()` skips and asks for a file that is `.away`. (5) *Rename*: `AppModel.renameNote` awaits `backUpOffMain(reason: "rename")`, then `finishRename` asks everything again (folder still the same, part-vault reason, newest copy, title still differs). (6) *Backups*: a copy holds `being-copied.txt` (`Vault.unfinishedFileName`) from its folder's making until after signature.txt; `copies(in:)` lists no folder that holds it (inside and outside copies); `clearUnfinishedCopies` removes marked folders older than a day at the next copy. `backUpDaily` sets `lastBackupDay` only on success; after a failure `dailyBackupFailed` holds the day and moment, the next try is 15 min later, the message shows once a day. (7) *Captures*: `AppModel.keepForLater` — "Saved …" only after `CaptureOutbox.append` succeeded, else an error carrying the words. (8) *Editor*: `NoteEditorView.write` returns before `isDirty = false` when `saveText` gave `.failed`; `saveText` says so when the typing of a note that left the list could not be kept as a copy. (9) *Widget ticks*: `WidgetTickQueue.take()` (leftover `widget-ticks.<id>.jsonl` files first, then the queue moved aside) and `finish(_:waiting:)` (waiting ticks appended back, then the taken files removed; a tick that cannot be put back leaves them); `drain(applying:)` is the two together; `applyWidgetTicks` uses take/finish. Tests: `DataSafetyTests` (12). (10) *Review round*: `Vault.textIfHere` (snippets, `templateText(named:)` never wait); `stateFileForChange` also refuses a `.stale` file and copies an unreadable one aside (`<name>.unreadable-<seconds>`) before starting from nothing; `save(config:)` refuses a stale config.json; `syncNow` returns with a flash while `configIsStandIn`; `AppModel.takeInSmallFilesThatArrived()` (every 10 s in `checkForExternalChanges`: `fetchStateFiles()`, and when a name left the "coming" set → `reloadConfigIfChanged` (+ `reload`), `refreshSavedSearches`, `refreshSnippets`, first picks); `AppModel.CaptureResult` (`filed`, `kept`, `lost`) from both `capture` functions — QuickCaptureView keeps lost lines in the field, MailBridge403 counts them, ShortcutBridge throws `notSaved`, VoiceRecorder's card says "NOT saved"; `renamesUnderWay` (one rename per path), the rename waits up to a minute while `isSyncing`, `renameNote(_:to:then:)` hands the renamed note on (voice history, late summary); a failed daily copy starts a 15-minute Task that calls `backUpDaily()` again; `saveText` for a note that left the list returns `.replaced` once the typing is in a conflict copy (also when the file is gone), `.failed` only when no copy could be written; `WidgetTickQueue.take(now:)` sorts ticks by `at` and removes a leftover file older than a day. (11) *Second review round*: `templateText(named:)` waits again (editor, new note) — only `templates()` and `snippets()` use `textIfHere`; `moveToDeleted` throws `noteNotFound` when the note's file is gone; `reloadConfigIfChanged()` ends the stand-in when config.json is here but unreadable; a taken tick file is dated at the take; `takeInSmallFilesThatArrived()` starts one background `CloudFiles.fetch` for the small files still coming and the sync gate sets `syncWaitsForCloud`; `typingCopies` (more typing into a note that left the list goes into the same copy); `VoiceRecorder.Outcome.lost`; a second rename press flashes "Still renaming …"; `forgetDeletedListsKeptApart` saves through `vault.save(config:)` and stays quiet when refused. **Left open on purpose:** everyday saves are not coordinated with iCloud (`NSFileCoordinator` only in `VaultMove`); the first `reload()` still reads every note on the main thread; a second failed save when leaving a note still loses the typing after its message.
- **Build 413 — looked at every 5 s while Safety warns.** `AppModel.watchSafetyWhileItWarns()` (called when a Safety look lands): while the Devices line warns (`devicesLineWarns`; `Vault.devices()` also asks iCloud for a line it holds only an older version of; log lines "safety: …" in Help › Copy Diagnostics), `safetyPollTask` compares `Vault.devicesSignature()` with `devicesSeen` every 5 s and calls `refreshSafety()` on a difference; ends itself when nothing warns or no folder is open; cancelled in `closeVault`. Reason: a `DispatchSource` on a folder (412) reports a new or atomically replaced file but NOT a file written in place (tried: in place MISSED, atomic SEEN, new SEEN), and iCloud brings a known device's new line that way. The 412 watch stays for the case that nothing warns yet (a device falling behind).
- **Build 412 — the Devices line reads again by itself.** `FolderWatcher` (CloudWatcher.swift; a `DispatchSource` on `.ams-para/devices`, events write/rename/delete/extend/attrib/link, 1 s after the last event) calls `AppModel.devicesMayHaveChanged`, which calls `refreshSafety()` only when `Vault.devicesSignature()` (each file's name, size, date; no file opened) differs from `devicesSeen`, the signature at the last Safety look. `reload()` asks the same question (besides the 5-minute rule), in case iCloud changes a file in place and the folder itself reports nothing. Started in `watchDevices()` beside both `cloudWatcher.watch` calls, stopped in `closeVault`; a missing folder is NOT made (conflict copy on a new device) but watched once this device's own line is written (`watchDevicesIfNotYet`); a folder removed or renamed is watched anew (`onChange(true)`). The signature also says here/away per file. While a line is still coming from iCloud (`devicesStillComing`) a device known at the last look stays in the list as it was (`safetyDevices`; every other Safety row is fresh) and `refreshSafety` runs again every 5 s, at most 24 times (only those retries count; reset when nothing is coming or the folder closes); `reload` re-arms a stopped watcher; only the newest look lands (`safetyLookNumber`). Only watches and reads. Test in `Build411Tests`.
- **Build 411 — the device line waits and tries again.** `Vault.noteDevice(_:waitingUpTo:)` reads this device's own `.ams-para/devices/<id>.json` with a wait (app: 20 s; default 0 as before) — with no wait an iPad back after 10 days found its file "still in iCloud", returned false and was never asked again, so Safety check › Devices elsewhere said "iPad mini runs PARAGON 405". `Vault.deviceIsNoted(_:)` = file readable and same build, name, kind. `AppModel.noteThisDevice` (`noteDeviceTask`, cancelled and restarted at each vault open): up to 10 tries, 60 s apart, stops at the first `deviceIsNoted`; started again at every return to the app (`scenePhase` active) and cancelled in `closeVault`. A file known to be in iCloud but not here is not written over. The other devices read the line when iCloud has brought it and their Safety check next refreshes (minutes, not seconds). Test `Build411Tests`.
- **Build 411 — Steward money line.** `StewardLink.moneyLine`: `planned == 0` → "Spent X"; else "Planned X · spent Y" as before.
- **Build 410 — Where my time went, one count + last week.** Core `TimeSpent` keeps per week `weekMinutes(week)` (EVERY `## Worked` stretch > 0 in a daily note, linked or not) and `areaMinutes(week)` (top-area path → minutes; each stretch goes to ONE top area at most: the first area on the BFS way up from its place that has no area above it; cached per name in `Places.counted` → `(paths, topArea)`). `WhereTimeWent(spent:index:week:)` (no `workedMinutes` any more): area rows = top areas with minutes this week OR the week before (`Row.lastWeek`), sorted this week, then last week, then title; `outside` = weekMinutes − areas (never < 0), `outsideLastWeek` the same for the week before; `hasTimeThisWeek`. `Change(now:before:)` .more/.less/.same; `lastWeekWords(_:shownIsThisWeek:)` "last week 2 h" / "none last week" / "the week before 45 min" (older week shown). Box row: hours + `ChangeArrow` (hand-drawn `arrow.down`, turned 180° for up; "=" for same; soft grey — more/less is neither good nor bad) over the words in soft label text; a row with 0 this week has an empty bar; "The clock was not used that week." when nothing this week. An area page's own Time spent still rolls up to EVERY area above (rare case of two top areas: the page and the box can differ).
- **Build 410 — worked out once.** `AppModel.refreshTimeSpentSoon` builds `timeWent: [WeekRef: WhereTimeWent]` in the same detached task as the count, for this week and `WeekLook.weekToShow(today:)`; `whereTimeWent(for:)` returns those, else works out an older week once (plain non-published `TimeWentBox`, emptied at each count). `WeekLookStep` calls it, never `WhereTimeWent(...)` in its body.
- **Build 410 — ask before a new clock.** `beginFocus(asking:_:)`: on screen (`asking` true: task menus, swipe, Mac row button, Plan, Today Now line, One thing, project/area page) a running clock is never replaced at once: the new session waits in `clockWaiting` and `ContentView` shows a question card (ids `clock.switchCard`, `clock.switch`, `clock.keep`): "The clock is running on “X”" / "Start it on “Y” instead? Its 25 min so far are written under Worked first." / **Switch the clock** (plan copper, full colour) → `replaceRunningClock()` (old rule: time written, 12-hour clock dropped, unwritable time keeps the old clock) / **Keep it running** (also a tap outside, Escape) → `keepRunningClock()`. The same thing again (same note, title, whole-note) asks nothing: a paused clock goes on, message "The clock is already running on X." Siri/Shortcuts (`StartFocusIntent`) pass `asking: false`: nobody to ask, the old rule stands.
- **Build 410 — the clock follows a rename.** Core `FocusSession.following(_:)`: a whole-note clock whose note is now elsewhere (`note(nowAt:)`, `former-paths:`) or has another shown title gets the new path and title; nil otherwise, and never for a task's clock. Run in `AppModel.notes` didSet, so a rename here or from another device reaches the bar, the Mac menu bar clock and the Lock Screen.
- **Build 410 — "Start the clock" everywhere.** Task menu first line, Mac row hover button (help + spoken label), iPhone swipe button (was "Focus"), Plan block menu, One thing (was "Start focus"), Today's Now button (spoken "Start the clock on X"), page button. Siri: action title "Start the Clock" (was Start Focus), new phrase "Start the clock in PARAGON" (old phrases kept), answer "The clock started on X…". Identifiers unchanged.
- **Build 410 — More… on a project page.** `NoteHeader`: on a project (not archived) chips not set yet are folded: area (`area` empty), goal, deadline, weekly goal chip (shown only when there is no Time spent line), tags, person, Share… (sync on, not shared). One soft button `page.more` "More…" (mark `more.dots`) shows them; "Fewer" folds them. Per page view, not remembered. Status, Steward, Time spent, clock and Reminders list always show. Areas, goals and other kinds unchanged.
- **Build 410 — the Time spent line sets the goal.** `TimeSpentFact` on an open project/area is a Menu (plain style, id `page.timeSpent`) holding `WeeklyGoalChoices` (same list as the chip; the chip uses it too); a word in the note's ink at the end of line 1 says what a tap does: "Set a goal…" (no goal) or "Change…". On an archived/ended note or a goal the line is words only. `WeeklyGoalChip` is drawn only while the page has no line (`TimeSpentFact.shows`), and on a project it sits behind More….
- **Build 410 — review fixes.** The switched-to clock starts at the answer (`runs` emptied, `runningSince` = now), so the minutes the card was open are not counted twice; a task ticked/removed or a note that can no longer be timed meanwhile is not started (message says so). `clockWaiting` is cleared when the running clock stops. Card title says "is paused" for a paused clock. Step 8's timer line uses `WhereTimeWent.total` once the first count landed (the same total the rows add up to), before that `WeekLook.workedText`. A top area's goal row uses its box figure. Areas in a loop give the time to the nearest area. An area renamed since the count keeps its row (found via `nowAt`, else its file name). The weekly goal chip and its More… count wait for the first count (`timeSpentRead`) and skip ended projects. **Mac:** the Time spent line stays plain words and only its last word ("Set a goal…"/"Change…", id `page.timeSpent.goal`) is the menu — a Mac menu flattens a custom label.
- **Recording page cards.** Skip = pink capsule outline (#EE6BC9), id `voiceLive.item.<id>.skip`. "Skipped" pink, semibold. Create = `VoiceItems.createWords(kind)` ("Create action/meeting/note") with the kind's mark (`square` = PARAGON's open task circle, `calendar`, `doc.text`), full kind colour, padding 14×7, corner 8. A made card shows only the kind mark at 18 pt in the kind colour (VoiceOver "Created action"), id `voiceLive.item.<id>.createdMark`.
- **Training line.** `KeychainTraining.read()` returns every copy (device-only and `kSecAttrSynchronizableAny`); `TrainingToday.line(fromCopies:)` keeps the newest `written` copy that makes a line. Triathlon Training must write a synchronizable copy for the iPad to get one.

## The guide in long form (until build 405)

Build 406 made How it works a picture guide: one picture and a few short lines per part. This chapter keeps the longer text it had until build 405, unchanged, so no detail is lost.

PARAGON keeps your notes and tasks in one place on iPhone, iPad and Mac, and keeps your tasks in step with Apple Reminders. This guide follows a normal day. Each part says what it is for, then how to use it. "Right-click" on the Mac is "hold" (a long press) on the iPhone and iPad.

### 1. The idea in five lines

- **Aspirations** are what you steer your life by and never finish, like "Healthy body". They have no date.
- **Goals** are things you want to reach by a date, like "Walk the Kungsleden by August 2027". A goal can serve an aspiration.
- **Projects** are work with an end. **Areas** are parts of life you keep looking after, like Health. **Resources** are reference material. The **Archive** holds what is over. Projects and areas can serve a goal.
- Tasks are not kept in a list of their own. A task is one line with a tick box inside a note, and every list in the app is a view of those lines.
- Every note answers one question: what does this serve?

You do not have to fill in all of it. Start with a few projects and the Inbox, and add the upper levels when you want them.

When PARAGON opens, a calm start screen shows the day and what is waiting. Tap it (on the Mac, click it) to go in.

- The line with what is due goes to **Today**; the **Inbox** line goes to the **Inbox**. Each ends with a small chevron (since build 393).
- A tap anywhere else (any key on the Mac) still just goes in.
- After an update, one coral line says **New in build 394 — tap to read**. It opens **What's new**. It stays until you tap it, then it is gone. It never shows on a first install.

### 2. Catch a thought

Capture is for getting something down in seconds without deciding where it belongs. It lands in the **Inbox**, to be sorted later.

- **iPhone:** the round **+** button at the bottom right of Today, Actions and Inbox. It opens the **New** page already set to **Inbox**. Since build 385 the Inbox on the iPhone has no capture field of its own; this button is how a new line gets in. The iPad and the Mac keep the field.
- **Mac:** Shift-Command-N, or **Inbox** in **New** (Command-N). A capture panel also sits in the menu bar, behind a small coral tray icon with no words (since build 387; before, it had the words "PARAGON quick capture" beside it). Under **Settings › Quick capture** you can choose a key that opens a small capture panel over any app. It is off until you choose one. The key also starts dictating at once (since build 390).
- **Siri** ("Add to PARAGON") and **Share** are in section 12.
- **Show on messages (since build 393):** a message such as **Put aside for someday.** now has a second button, **Show**, after **Undo**. It stays 6 seconds.
- **Show** takes you to where the thing went: **Actions**, the note, **Deleted**, **Plan**, **Archive**, **Inbox**, **Resources** or **Voice notes**.
- **X is back**, a saved template, tags and sync messages have no **Show**.

Under the capture field, small dashed chips show what PARAGON understood: a date, a priority, a tag. No chip means that part was not understood. You also choose where it goes (Inbox, today's note or a project) and whether it is a task or a note.

Under the field you also find **Dictate** (speak instead of type), **Scan a list** (photograph a paper list; iPhone and iPad) and, if you paste two lines or more, the question **Make 5 tasks?**. "Already in the Inbox" warns you about the same line twice. In **Settings › Place name** you can switch on a place name at the end of each capture (off at start).

**Sorting the Inbox**

The newest line is on top (since build 367). Pick a line and four buttons appear: **Today**, **Tomorrow**, **Pick a date** and **File it** (into a project or area). The line you pick shows all its words; on the iPhone and the iPad a long press on any line shows its whole text above its menu (since build 367). Captured notes sit under **Notes** (since build 383, on the iPhone: press the green **Notes** band to fold it; open, it shows the 3 newest, with **Show all 12** and **Show fewer**), where **Make task** turns one into a task; the bin only removes the note. The **Inbox** heading, its count and the sync mark share the top line (since build 385 **Today** has the same top line, with no count). When nothing is left, the screen says **Inbox zero**.

To change a line's words: pick it and press **R** or **Return** (Mac, iPad keyboard), or right-click it, or the big title in **File it**, and choose **Rename…**. Return saves, Escape keeps the old words (since build 398).

In the Inbox, **Snooze until…** on a line's menu puts it away until a day (on the iPhone it is also at the end of **File it**), and **Select** lets you pick several lines and file them at once. When every line is snoozed, the Inbox says **All lines are snoozed** and when the first comes back; **Bring back** brings them all back.

On the iPhone, **File it** lists the likely places first (since build 331). **Suggested** has up to 2 places whose name shares a telling word with the line. **Recent** has up to 3 places you last moved a task to on this phone. Under them, **All projects and areas** is the whole list, so nothing is hidden. With 6 places or fewer there are no groups. **Move to** on a line's menu has the same groups.

**Search in File it (since build 332).** Before, with many places, **File it** was a long scroll, and a menu cannot hold a field to type in. Now, with more than 6 places, the menu has one new row on top, **Search…**. It opens a small page, **File it**. It shows the words of the line in one small grey line, a search field with the cursor in it, and under it the same three groups. Type a word or two and the places are cut down: every word you type must be somewhere in the name, capitals and accents do not matter ("norrkop" finds "Norrköping"), and names where a word begins with what you typed come first. Tap a row to file the line and close the page. **Return** files it to the first row shown. **Cancel** (Escape on the Mac) closes the page and files nothing. If nothing fits it says "No project or area with these words." With 6 places or fewer there is no **Search…** row.

### 3. Today

**Today** is the screen you live in. It shows the day's calendar events, then what needs you now: overdue tasks, tasks due today, the one next action of each active project, and undated tasks marked important.

Under the date, a line says "3 due today · 2 overdue" (since build 393). Each part is a button with a faint underline. Press one and its section opens and scrolls into view. A part with 0 is left out. It is not shown while you pick.

Four round buttons sit at the top (since build 332; before, three): **One** opens the page One thing, **Note** opens today's note, **Start** turns Today into a picking list (since build 335; before, it opened a second page), **Close** opens Close the day.

On **Today**, a small card **From your Resources** brings back one Resource note at least 30 days old, with **Open** and **Not today** (Settings › Tasks can turn it off). On the iPhone and iPad, **Settings › Health** can write one line a day into your daily note, like "Steps 8,412 · Walk 35 min" (off at start; PARAGON only reads, it never writes to Health).

**One thing**

A list asks you to choose. **One** shows only one task and nothing else. It is the small button with the figure 1 alone (since build 393; before, a ring with a 1), left of **Note**. It opens the page **One thing**: one task in large type, a small line that says why it is the one and which note it is in (for example "Overdue since Friday · Car"), and three buttons.

Since build 334, when the task leads to an aspiration and you wrote a **Reason…** on it, your reason stands under the task as one quiet line in the aspiration's gold. It reminds you why the task matters. With no reason written there is no line.

- **Done** ticks the task, and the next one comes.
- **Not now** sets the task aside for today, and the next one comes. It is only on this device and nothing is written into the note. The next day the task is offered again.
- **Start focus** starts the focus timer on the task and closes the page. It is not there where a task cannot be focused on.

A tiny line at the foot says "3 more after this", "1 more after this" or "The last one for now". **Close** (top left, Escape on the Mac) leaves everything as it is.

Which task: first the one overdue longest. Then what is due today, with a time first. Then the next action of each project, as **Today** lists them. A task that is done, someday, waiting for someone or dated in the future is never shown. When nothing is left the page says "Nothing for now." If you set tasks aside it says how many and has **Show them again**.

On the iPhone and iPad, under the first task on **Today**, one faint line says "Swipe right: done · swipe left: tomorrow" (since build 393). It goes away once you have used each swipe 3 times on this device. It is not shown while you pick.

### 4. Picking for the day, Plan, Focus, Close the day

**Picking for the day**

This is for deciding each morning what matters most. There is no second page. Press **Start** on Today's band and Today's own list becomes the picking list (since build 335; before, **Start** opened a page called Start the day). A dark strip under the band says **Picking for today** and has a **Done** button.

At the top, a card, **This morning**, shows what you wrote last evening and the goal for the week. Under it is **Add an action for today**, which puts a new thought into the Inbox, dated today, already picked. Anything you marked **First** the evening before comes first, under **Marked first last evening**. Below are the tasks Today already shows: from today's note, next actions, overdue, due today and important with no date. Every one has **Pick** in front of it.

Press **Pick** beside the two or three that matter most. When one is picked, a button appears at the foot, such as **Plan 2 actions**. Each pick becomes a block in today's plan, as long as the task's own time. A task with no time shows nothing at the right; pressing **Pick** on it asks **How long?** first and then picks it. A task you typed into the field is picked at once, with no time; it shows a dashed **How long?** so you can give it one. A task that has a time keeps its time pill. A task already in the plan says **In plan** and its time.

To leave without planning, press **Done** on the strip, press **Start** again, or press Escape on the Mac. The plan button plans and leaves. While you pick, the round + button on the iPhone steps aside and swipes on a task are off.

**Plan**

Plan shows your day on an hour ruler. The left lane is your Apple Calendar, read only. The right lane, **Time blocks**, is yours: copper brown blocks (since build 365; before, orange) such as "09:30–11:00 Deep work". A block stays inside PARAGON. A task with a time of day appears as a small grey card at its hour, which you cannot move.

- **Mac and iPad:** drag a task from **Actions** onto an hour. It becomes a one-hour block; drag its edge to change the length, right-click to remove it.
- **iPhone:** actions sit as dashed tiles above the hours. Hold one and drag it onto an hour, or tap it and choose **Next free time** or **Pick a time…**. The **Week** button opens **Plan the week**.
- On the iPhone (since build 384) the top line has **Plan** on the left in the part's colour with a small count (the blocks in today's plan) and the sync mark on the right; there is no band under it.
- On the iPhone (since build 385) the floating tab bar shrinks while a list scrolls down and comes back when it scrolls up (iOS 26 and newer).
- A thin blue line shows the time now. On the Mac, Shift-Command-P opens Plan in a window of its own.

A block says when you mean to do the work. It does not tick the task.

**Focus**

The focus timer is a clock on one task while you work. When you stop it, the time is written into today's note, so you can later see how long things really took.

Start it with **Start the clock**, the first line of a task's menu, or swipe a task from the right and press **Start the clock** (iPhone and iPad). Siri can start it too.

A bar at the foot of the screen shows the time, with pause and stop buttons. The pause button is full copper brown (since build 334; orange until build 364), the stop button stays quiet. Paused time does not count. One notification tells you when the task's time is used up. On the Mac the time also shows in the menu bar.

**Close the day**

One page you work down at the end of the day:

- **Did not happen:** tasks still open that were due today or earlier. Each has **Tomorrow** and **Day…** buttons, and one button moves them all to tomorrow.
- **To do tomorrow.** Press **First** on the ones that should come first; tomorrow's picking list on Today shows them at the top.
- **How was today?** One line, if you feel like it, kept in today's note. It never becomes a task.
- **What you did today:** how many tasks you finished and what they went towards.
- **Planned and worked:** time planned next to time the focus timer measured.

**Done** saves your line. Settings can remind you each morning and evening: **Remind me to start the day** and **Remind me to close the day**.

### 5. Tasks

Tick a task by its circle, or swipe it from the left edge. On the iPhone and iPad, swipe from the right to move it to tomorrow. Right-click a task (hold on the iPhone) for its menu.

Since build 393 the menu has **Start the clock** first, then four groups with a heading each. It still has 24 entries; nothing is lost.

- **When:** **Reschedule**, **Someday** (or **Not someday any more**, with the pause mark; since build 394 here, before at the foot of **What kind**), **Deadline**, **Repeat**, **Block time for this…**.
- **Who and where:** **Waiting for…** or **Not waiting any more**, **Who does it**, **Person…**, **Remind me at a place…**.
- **What kind:** **Energy**, **How long**, **Make this the next action** or **Clear next action**.
- **Move and change:** **Rename…**, **Add subtask…**, **Move to**, the **Do it now**, **Split it**, **Drop it** choices, and **Open** the note.

**Dates and times**

**Reschedule** offers Today, Tomorrow, Next Monday, In a week, **Pick a date** and Remove date. **Pick a date** opens the date window, with a line called **At** for a time of day. A task with a time is a fixed point in your day: Plan draws it at its hour and Apple Reminders rings then. **At** is when; **How long** is for how many minutes.

**Plain-word dates**

Where you capture or add a task, you can write the date in English words: "Call the bank tomorrow 14:00", "Send the report next Friday", "Water the plants in 3 days". A dashed chip shows what was read, such as **Due tomorrow 14:00**; its small x takes the date away. PARAGON never guesses: a weekday in the middle of a sentence is left alone. "Friday" means the next Friday. Weeks start on Monday.

**Deadlines**

A task's date is when you plan to do it. Its **Deadline** is when it must be finished. Set it in the task menu (**Deadline**) or on the **Deadline** page of the date window. The row shows a small red flag and words like "7 days left", "Due today" or "3 days late". Moving the task never moves its deadline. A task is overdue when its date or its deadline has passed. Apple Reminders does not get the deadline.

**Repeats**

**Repeat** offers every day, week, 2 weeks, month, 3 months or year, plus **On weekdays…**, **Last day of the month** and **Other…**. **Count from the day I finish it** counts the next one from the day you tick it. Ticking a repeating task makes the next one appear below it.

**Waiting for**

A task you have handed to somebody else: choose **Waiting for…** on the task menu and say **Who?**. The line reads "Waiting for Anna: the quote", gets a follow-up date a week away and remembers the day the waiting began.

On the iPhone (since build 385) a tap on a project's heading in **Actions** folds its group (chevron up = open, down = folded); PARAGON remembers it. In **Actions**, the switch at the top has two halves, **Actions** and **Waiting for**. The second lists lines by person and says how long you have waited. **Follow up next week** moves a line's date a week on. **Not waiting any more** turns it back into an ordinary task. A waiting line is never your next action.

**Small steps, energy, moves, places and people**

- **Small steps:** a task with subtasks shows a pie in its circle and "2/4". The pie is not a tick. When you tick the last open step, the task is ticked too, and PARAGON says so. Unticking a step does not untick the task.
- **Energy** on the task menu: **Easy**, **Medium**, **Hard**. **Actions** has boxes for them. The screen is called **Actions** everywhere since build 393 (on the Mac and iPad it was **All actions**).
- **Moved 5 times:** a task you keep moving to a later day gets this line and a menu: **Do it now**, **Split it**, **Drop it**.
- **Remind me at a place…:** Apple Reminders rings when you arrive or leave. The task must be in a note that syncs. **Your places**, above the search field, offers **Home**, **Work** and the places you used before, with one press. Set Home and Work once in Settings › **Home and Work**.
- **Person…** links a task or a note to someone in your Contacts. **Tags › People** lists everything about one person.

**Important, how long, next**

- **Important:** one, two or three exclamation marks.
- **How long** says how many minutes a task takes; Plan uses it for block lengths.
- **Make this the next action** marks the one task you would do next in a project.

Also on the menu: **Rename…**, **Move to** (Inbox, a project or an area), **Block time for this…**. A task indented under another is a subtask.

**Someday**

A task you want to keep but not do now: choose **Someday** on the task menu (in the **When** group, with the pause mark). It loses its date and steps out of **Actions**, until you tick the **Someday** box there. **Not someday any more** on the same menu brings it back. It is the word #someday on the task's line, so you can also type it.

### 6. Notes

A note opens ready to write in. On the iPhone, a pencil button turns writing on and off. While you write, headings grow, bold and italic show as they will look, and finished tasks are struck through.

- **Making a note:** **New** (Command-N) has six buttons: Aspiration, Goal, Project, Area, Resource and Inbox. Choose a kind, name it, and set what applies, such as the goal it serves, its area or its tags. On the Mac, Escape is Cancel and Return saves.
- **The top of a note** has buttons: **Serves…** (which goal or aspiration it is for), **In area…**, **Tags…** and **Icon…** (a small picture of its own). The settings behind them are folded away; The fold above the text, **Details** (since build 393; before, **Settings block hidden**), opens them: chevron right = folded, down = open.
- **Path line (since build 393):** under the title, one line such as "Healthy body › Kungsleden 2027 › Buy boots". Each name above the note is a button in its colour that opens that note. The note's own name is plain. It goes up through the goal, a project's area and an area's parent, at most 4 names. A note that serves nothing has no line. It scrolls sideways when long.
- **Pin and Unpin (since build 393):** **Pin** in the note's menu keeps it under **Pinned** (section 9). At most 5. Notes in Work cannot be pinned.
- **Adding tasks:** the field at the foot says **Add a task…**.
- **Renaming:** press the note's name; links to it follow.
- **Archive** puts a note away. **Delete** moves it to **Deleted**; if it has open reminders, PARAGON asks once whether to remove them too.
- **Share…** hands out a copy as a PDF, plain text or the note's own file. Your note is never touched. A Resource also has a **Notebook** menu (a notebook mark): link a Google NotebookLM notebook to the note, open it, or send a copy of the note to it. On the Mac, PARAGON copies the note and opens the notebook, and you paste it as a source.

**Pictures and sketches**

A picture in a note shows in the text. On the iPhone and iPad, bar buttons open a drawing page and add a photo. On the Mac, drag in picture files or paste a screenshot. Hold a picture (right-click on the Mac) for **Copy words**, **Show words** and **Make tasks**: PARAGON reads the words in the picture and can write them out or turn each line into a task.

**Links, tags, templates**

- **Links:** type two square brackets and choose a note. **Linked notes** shows what a note points to and what points to it. A link to a note you have not written yet appears under **Not made yet**. On the Mac, Command-click follows a link.
- **Tags:** a tag is one word with a hash in front, like #travel, on a note or task. **Tags…** lists the tags you already have, with counts, so you do not invent a second spelling.
- **Templates** (under **Tools**) are what a new note starts from: Project, Area, Resource, Goal, Daily, Weekly. **Snippets** are ready blocks of tasks (Delegate, Waiting for, Meeting and more) added with the **Snippet** button.

### 7. Goals and aspirations

**Aspirations** and **Goals** each have a row of their own. The difference is the date.

- On an **aspiration**, write **Reason…**, why it matters to you. **Add a goal…** makes a goal that serves it.
- On a **goal**, press **Set a target date…** and **Set a measure…**, one line saying how you will know it is reached, like "All 440 km in 30 days". It also says whether it reaches **This year** or is **Long term**. **Add a project…** makes a project that already serves it.

A project or goal can be **Active**, **On hold**, **Done**, **Missed** (the date passed) or **Dropped** (you chose not to).

**Goals with a number**

For goals about a number, like weight or distance: **Set a number…** asks for **Start**, **Target**, **Now** and a **Unit**. A bar shows how far you have come, and **Update…** records today's value.

### 8. Weekly review

A walk down one screen, once a week. Since build 393 a strip at the top says **Step 3 of 10**, since build 394 with the step's name on a second line (for example **Empty the inbox**), and shows ten small numbered chips under it. Press a chip to jump to that step. A chip filled with colour and a white figure means nothing is left to do there (steps 3, 8, 9 and 10 never fill). The bold figure is where you are. The top says how many tasks you finished in the last seven days, with one capsule for each thing that wants a look, or one green capsule, **Nothing needs attention**, when nothing does. **Due for a look** lists notes whose review rhythm has come round: aspirations every 6 months, goals with a date every 3 months, projects every week, areas every month (changeable in **Settings › Review rhythm**). Right-click a row for **I looked at it today**, **Put on hold**, **Mark done**, **Mark missed**, **Mark dropped** or **Archive**.

Since build 395 **Weekly review** and **Done** are indigo (before, teal), and the top bar there has no **+**. Since build 396 the same goes for **Where did it go?**, **Done**, **Deleted** and **Recent**: five screens in all (use **Command-N** or the round **+** on the iPhone to make a note).

The steps:

1. **Empty the inbox.**
2. **Reschedule or drop overdue tasks.**
3. **Thin out the loose tasks.** The open tasks nothing else looks at: no date, not waiting, not put aside, not a project's next action. Ten are shown at a time, from the notes you left alone longest. Under each are three answers: **Today**, **Someday** or **Drop**. A few each week is enough.
4. **Read the aspirations again.** Is each still true?
5. **Check the goals with a date are on course.**
6. **Give every project a next action.**
7. **Look over the areas.** An area's **Standard** shows here: your words for what good looks like.
8. **Look back at last week.** Your days, the lines from Close the day, time worked, what ended, and a box, **How was the week?**
9. **Write the goal for the week.** One line; it shows under the date on Today.
10. **Events ahead** (since build 368). Every event in Finance Steward that is running or starts in the next 8 weeks and is not finished: name, days, "Planned … · spent …", its project (press it to open it) and **Open in Steward**. A line under the list says on which day Steward last wrote its list. See **PARAGON and Finance Steward** below.

The review remembers which parts you left open, and the next visit starts with those. On the Mac, the headings scroll with the list and none sticks to the top (since build 333). Press **Review done** at the end; on the Mac it has room under it. That is enough for the week. Settings can remind you: **Remind me to do the weekly review**.

**PARAGON and Finance Steward**

Since build 368, a project can be linked to an event in **Finance Steward** (needs Steward 0.16 or newer on the same device).

- On a project, its menu has **Open in Steward** when it is linked, and **Make a Steward event** when it is not. A linked project also shows a small fact **Steward event** on its page; press it to open the event.
- An event made in Steward can make its project here (Steward's switch **Also make a project in PARAGON**), or link to one you have. The project's deadline is the event's first day.
- Change the deadline of a linked project and PARAGON asks "Move the event in Steward to start on <day> too?": **Move the event** or **Only here**.
- When the event is finished in Steward, PARAGON asks once: "Mark the project done?": **Mark done** or **Not now**.
- In Steward, flagging a purchase of a linked event puts a task in the project: "Talk about it: <shop>, <day>".
- The money stays in Steward: no money is shown on a project. Only step 10 of the weekly review, **Events ahead**, shows what an event plans and has spent.
- A message waits until the other app is opened on the same device. The money in **Events ahead** is as fresh as Steward's last opening on that device; the line under the list gives the day.

### 9. Finding things

- **Pinned (since build 393):** up to 5 notes you keep close. On the Mac and iPad: a group **Pinned** above **Do** in the sidebar, only when a note is pinned. On the iPhone: under the search field in **Browse**. **Pin** and **Unpin** are in the note's menu and its row menu. Work notes cannot be pinned.
- **Find (since build 393):** a group with **Tags**, **Map** and **Recent** in the sidebar (and a **Search** row on the iPad). In **Browse** on the iPhone it holds **Tags** and **Map**. The old **Plan** group of **Browse** is now **Look back**.
- **Jump (Mac and iPad, since build 393):** press **Command-J** (or **Go › Jump to…**; before build 394 the key was Command-K). A small panel asks **Jump to a screen or a note**. Type a few letters, press the arrow keys, then Return. With nothing typed it shows the 5 notes opened last. The last row always searches all notes. It also finds the parts of Settings (grey word **Setting**): type "sync" and **Reminders sync** is a row; choose it and Settings opens with only that part. Escape closes it.
- **Round Browse button (iPhone, since build 393):** beside the four tabs, on every tab. Since build 400 its sign is a folder with a magnifier: your places and search. It opens **Browse** (before: a fifth tab with a folder). The field **Search or jump to…** at the top of Browse opens the same jump page. Since build 394 its field is a grey rounded box like a search field, with one line under it: "Type a name: a screen (Today), a note, or a part of Settings (sync). Or tap a row below." Its last row searches all notes.

- **Show on the Map (since build 393):** in a note's **…** menu on the iPhone, in the menu of a row (right-click, or hold), and under **Go › Show on the Map** on the Mac and iPad. The Map opens at full size at least, with that box in the middle, lit softly for about 2 seconds. Since build 394 the box then stays chosen (its links lit, the rest pale, its name in the line at the foot), so you still see which one it is after you zoom or scroll.

- **Where did it go?** (under **Look back**; since build 393): the last 20 things you put away on this device, newest first: ticked, put aside for someday, dropped, archived or deleted. Each row has **Put back**. Press the row to see where it is now. Since build 394 **Put back** on a ticked, dropped or someday task says which note it is open again in, with a **Show** button. Empty, it says "Nothing put away on this device yet." Things ticked in a widget or on another device are not listed.

- **Ask your notes (since build 405):** type a question and get an answer written from your notes.
- Open it with Jump ("Ask your notes: " and your question), the tile under the search field in **Browse** (iPhone), or **Go › Ask Your Notes…** (Shift-Command-A, Mac).
- Press **Ask**. The page says "Reading N notes…" and then shows the answer above **From these notes**.
- It reads at most 8 notes. Notes in Work are left out.
- The answer is written on this device. Nothing leaves it.
- "No notes mention this." means no note fits. If Apple's model is not there, you still get the notes that fit.

- **Search:** on the iPhone, **Search or jump to…** at the top of **Browse**, then the row **Search all notes**; on the Mac, the toolbar field (Shift-Command-F). Type a word, then narrow it with tick boxes for tasks, kinds of note and tags. Writing "done" looks for the word; ticking **Done** asks for finished tasks.
- **Map:** what serves what, goals at the top, then areas, projects and open tasks. A star is an aspiration, a target a goal with a date, a flag a project, four squares an area, books a resource. Click a box to open its note. On the Mac it has its own window (Shift-Command-M).
- **Calendar:** **Day**, **Week**, **Month** and **Notes** (every daily and weekly note you have written). **Week** shows what is due each day; tasks without a date wait in **Not planned yet**, and you drag one onto a day.
- **Recent:** the notes you opened last. On the Mac it is in the sidebar. On the iPhone the newest 5 are at the top of **Browse**, and **All recent notes** under them opens the whole list, with **Clear**.
- **Done:** a diary of the last 12 weeks.
- **Your year:** in **Done**, one page with what you finished in a year. **Share as PDF** is on it.
- **Look back (since build 393):** Calendar, Weekly review, Voice notes, Done, **Where did it go?** and Deleted.
- **Deleted:** deleted notes, kept for 30 days. **Put back** restores one.
- **Outside PARAGON:** your notes also appear in your device's own search, while **System search** is on in Settings.

### 10. Reminders sync

Apple Reminders puts your tasks in other apps and on your watch. PARAGON and Reminders stay in step in both directions.

What goes across:

- Inbox tasks go to a Reminders list called Inbox.
- Each project and area gets a list with the note's name.
- Tasks in daily and weekly notes go to a list called Daily Notes.
- Ticking, renaming, dating and deleting on either side carries over. A task with a time gets an alarm.
- Goals stay out, because they are direction, not to-dos.
- In **Actions**, the **Mine** box in the row **WHO** (since build 362) shows how many actions are yours, for example **Mine 12** (since build 365). Colours (since build 365): orange means only "needs a look"; plan blocks and the focus timer are copper brown; the morning (**Start** on **Today**) is coral.
- A project can be shared with another person (since build 361): press **Reminders list:** on its page and choose **Share this list…**. Each task then has **Who does it**, and the name shows in small grey words at the right end of its row. See **Sharing a project** in How it works. Since build 362, the box **Mine** under **WHO** in **Actions** shows only your own tasks (yours by name, or with no name). Since build 402 there is also a box for each person you share with, for example **Anna's 4**: only the actions named for that person. Only one box of the row can be ticked at a time.

Sync runs by itself every few minutes. On the Mac, click the **sync ring** at the foot of the sidebar for **Sync now**, **Show me what would change…** and the last report. On the iPhone, a tap on the sync button at the top right syncs at once; press and hold it for the same choices. The ring is a small clock: green when the last sync is within the hour, yellow after that or while it waits for iCloud, red after conflicts, and, since build 383 on the iPhone, orange before any sync (on the Mac and iPad, grey). The iPhone ring has no word under it. On the Mac, Shift-Command-R also syncs.

If a task changed on both sides, **Settings › Reminders sync** decides who wins: the note or the reminder.

A task's hidden code (the small mark that links it to its reminder) is worked out from the note and the task's own words, so your Mac and your iPhone always give the same task the same code (since build 342). Before, they could pick different ones in the same minute, and you got a false "changed on two devices" alarm with "(conflict …)" copies. A version that says exactly the same as the note raises no alarm. Different words typed on two devices still do.

When you delete a task on this device, PARAGON starts one quiet sync by itself and the reminder goes within seconds (since build 334): 12 seconds after a delete by a button, a menu or a swipe, and 60 seconds after a line taken out by typing in a note. Several deletes in a row make one sync. There is no message. It does not start when the timed sync is set to never, or when PARAGON may not use Reminders. **Undo** brings the task back and its reminder stays. A line you cut and paste into another note more than a minute later gets a new reminder. Before build 334 (builds 332 and 333) the reminder went at the next sync: the timed sync, **Sync now**, or coming back to the app. Before that, in build 331, it went about 2 minutes later. This covers **Delete** in the Inbox, **Turn into a note**, and a line you take out by typing in a note. If a task disappears any other way, for example through a change that came from another device, its reminder still goes about 2 minutes later (since build 331): the first sync only notes that the task is gone, and a later sync, at least 2 minutes on, deletes the reminder if the task is still in no note. This is why a task you move from one note to another keeps its reminder, even when iCloud brings the two notes in a different order. A line you cut from one note and paste into another can lose its reminder if a sync runs in between; **Move to** does not.

**The questions PARAGON asks**

- **A big change:** if one sync would remove many tasks, it shows what it would do. **Do it** goes ahead; **Cancel** changes nothing.
- **Sync stopped to ask you:** a new note has the same name as a Reminders list you already had. **Do it** joins the two, **Cancel** changes nothing, **Keep them apart** leaves both as they are and stops asking.

### 11. Your notes are safe

**Settings has a search field (since build 393).** It reads **Search settings**. While empty, 14 equal coloured tiles show: Safety, Notes folder, Tasks, Reminders sync, Backups, Calendar, Reminders, Quick capture, Voice, Siri, Places, Review rhythm, Help and About (and Health on the iPhone and iPad). Press a tile and the screen scrolls to that block. Type, and only blocks with every word you typed stay. With none it says "No setting with these words."

**Show Work (since build 393).** In **Settings › Notes folder** a switch **Show Work** shows or hides the Work row in the sidebar. Off hides only the row; no note is touched. Work stays apart: its notes stay out of Today, the Map, search and Reminders.

**Where they live.** Your notes are ordinary files in one folder you choose once in Settings, which says in plain words where it is (iCloud Drive, Dropbox or on the device). On the iPhone and iPad, **Show in Files** opens it; on the Mac, **Show in Finder**.

**Copies.** PARAGON saves a copy of your notes before every sync and once a day, and keeps the recent ones. **Back up now** (Settings › Backups) saves one at once. It also keeps a second copy outside the notes folder, so losing the folder does not lose the copy.

**Restore.** **Restore a copy** and **Restore from the outside copy…** put a copy back, saving what you have first. Notes you made after the copy stay. On the Mac, Time Machine is a good third net.

**The Safety lines.** The top of **Settings** is **Safety**. It only looks. It says **Everything is safe**, or "2 things to look at" in amber. **Details** shows:

- **Devices:** each device and its PARAGON version; it says which to update in TestFlight.
- **Copies inside the notes folder** and **the second copy outside:** amber if the newest is over 2 days old.
- **Conflict copies:** two devices changed a note at once and iCloud kept both.
- **Reminders sync:** when it last ran.

**If a line is amber (since build 378).** Under it, **How to fix it** lists the steps:

- **Conflict copies:** the copies are named. Press **Show the notes folder in Finder** (Files on the iPhone), open the real note and its copy, move over what you want to keep, then remove the copy.
- **Devices:** open TestFlight on the device that is behind and tap Update; open PARAGON once.
- **Copies:** leave PARAGON open for a minute; it makes them by itself.
- **Reminders sync:** check the task in PARAGON and in Reminders, fix it, sync again.

A small amber badge with **!** on the Settings gear (on the Mac, an amber line at the foot of the sidebar) says when something needs a look. The same badge stands in front of each Safety line that needs a look.

### 12. Widgets, Siri and Shortcuts, sharing

**Widgets**

- **Today's actions:** what is due today or earlier, then next actions. In medium and large sizes, press the circle to tick a task.
- **What is waiting:** four numbers: due today, overdue, in the Inbox, due for a look.
- **Today's plan:** the block you are in, or the next, with a small ruler of the coming hours.
- A wide **Today** widget on the Mac and iPad, and a Lock Screen widget on the iPhone.

On the iPhone, hold the Home Screen and press **+**. On the Mac, choose **Edit Widgets** from the date in the menu bar.

**Siri and Shortcuts**

PARAGON has eight actions on the iPhone and the iPad (six on the Mac) in the **Shortcuts** app, which Siri understands with no setup. Each phrase must contain the name PARAGON.

- **Add to Inbox:** "Add to PARAGON". Adds one task without opening the app. In Shortcuts it also has a **Day** field; plain-word dates are not read here.
- **What Is Due Today?:** "What is due today in PARAGON". Answers aloud.
- **Open Today**, **Start the Day**, **Close the Day:** each opens that screen. **Start the Day** opens Today with picking switched on.
- **Start Focus:** "Start focus in PARAGON". With no task named, it starts on what is next today.
- **Record a Thought:** "Record a thought in PARAGON". See **Record a thought** below.
- **Record into Today's Note** (iPhone and iPad, since build 349): "Record into today's note in PARAGON" or "Today's note recording in PARAGON". The same, but the thought goes into today's note. See **Record a thought** below.
- **Record a Thought on Screen** (iPhone and iPad, since build 366): "Record on screen in PARAGON". It opens PARAGON on the large live page and records. See **Record a thought** below.

**Record a thought**

Since build 348. iPhone and iPad with iOS 26 or newer (the Mac records too since build 365, see below; Siri, Shortcuts and the Action Button are not on the Mac) (on an older phone Siri says "Record a thought needs iOS 26 or newer."). The action **Record a Thought** is in Shortcuts under PARAGON, with Siri ("Record a thought in PARAGON", "Record in PARAGON", "Voice note in PARAGON") and on the Action Button (iPhone 15 Pro or newer: Settings app › Action Button › Shortcut › PARAGON › Record a Thought). Before the first press, open PARAGON › Settings › **Voice** and press **Get ready** once (since build 353): it asks for the microphone and gets the speech model, which a press from the Action Button cannot do. Live Activities must be on for PARAGON too (since build 354 Settings › **Voice** shows it): iOS stops a recording in the background that does not show on the Lock Screen. If a press does nothing, look at **What the last presses did** at the foot of Settings › **Voice**. A press does not open PARAGON (since build 358): the recording starts and shows on the Lock Screen and in the Dynamic Island. A second press stops it, and the Lock Screen card says what was saved. A task the AI finds is kept when at least one of its real words is a word you said (since build 359; build 357 asked for half of them).

- **Press once:** recording starts at once, also with the phone locked, with a short tap. **Press again**, or the red **Stop** button on the Lock Screen: it stops. The longest recording is 2 hours (since build 402; before, 30 minutes); then it stops and saves by itself. The first time, iOS asks to use the microphone and speech recognition.
- **Into today's note (since build 349):** the action **Record into Today's Note** works the same but files into today's note; it can be on the Action Button instead of Record a Thought (Settings app › Action Button › Shortcut › PARAGON › Record into Today's Note); press again to stop. A long press cannot choose (Apple's Action Button sends one kind of press), so the Lock Screen card has the choice.
- **While recording:** the Lock Screen card shows a red dot, "Listening · Inbox" or "Listening · Today's note", the running time (0:42) and the last words you said, live. The Dynamic Island shows a red dot and the time; expanded, the live words and **Stop**. Since build 349 there are two buttons: the red **Stop** files where the heading says; the second stops and files to the other place: **Today** (purple, sun mark) when it says Inbox, **Inbox** (green, tray mark) when it says today's note. Once a task is caught the card shows "1 task heard" / "N tasks heard" before the live words. Since build 363 the card also lists up to 3 key points of what you have said so far (a small bullet in front of each line; the first after about 30 words, from Apple Intelligence on the phone), then one line of last words and one row of four buttons; they stay while paused. Until the first key points arrive, or with the switch **Key points while you speak** off, it looks as before. The first recording in a language may show "Getting the speech model ready…" while Apple's speech model is fetched once.
- **After stopping:** "Writing it up…", then "Saved to Inbox" with the tray mark (or "Saved to today's note" with the sun mark) and the title and "N tasks found". Since build 363 the summary is under them (up to 4 lines) and the card stays on the Lock Screen for up to 4 hours, until you swipe it away or start the next recording (before: a few minutes).
- **Meeting notes (since build 402):** a recording of 30 minutes or longer becomes a meeting note: **Summary**, **Decisions**, **Actions**, **Ideas** (if any) and **Full text**; top line "Meeting note · Thursday 14:00 · 45:12"; tags voice and meeting. The whole meeting is read, so the summary, decisions and actions come a little later: the note first shows the key points and "The summary is still being written. PARAGON adds it the next time it opens." Keep PARAGON open for a few minutes and it fills them in. The actions go to the Inbox (at most 10) with the line "[[Title]] — meeting, 45:12". A shorter recording is as before.
- **Saved as a note:** a new note in **Resources**, titled by the phone, tagged #voice, with "## Summary" (two or three sentences), "## Tasks" (the tasks found, as plain list lines) and "## Full text" (everything you said), plus the day, time and length.
- **Saved in the Inbox:** each task found as its own open task line, and one line under Notes that links to the new note, for example "[[Drawer screws and Saturday]] — voice note, 0:42". Sort them like any Inbox line.
- **Saved in today's note (since build 349):** the note still goes to Resources; the tasks become open tasks in today's daily note under Tasks (so they count on Today); the line "[[Title]] — voice note, 0:42" goes under Notes of today's daily note; nothing goes into the Inbox. A summary that comes late puts its new tasks into that same day's note.
- **Say "task" (since build 349):** a sentence that starts with "task" (also "new task"; German "Aufgabe", "neue Aufgabe"; Swedish "uppgift", "ny uppgift") becomes a task without that word: "Task: call Anna about Saturday." gives "Call Anna about Saturday". The word alone ("Task. Order screws.") makes the next sentence the task. Only at the start of a sentence ("This task is hard" is not one). At most 25 words. Always filed, even without Apple Intelligence or when the summary is late; they come first and the AI's tasks that say the same or less are left out.
- **Who does the work:** title, summary and tasks come from Apple Intelligence on the phone; speech to text is Apple's too. It is free, private and works without internet.
- **Without Apple Intelligence** (turned off, or an older iPhone): the text is still saved, the title is the first words, no summary and no tasks are made, and the note says so in one line.
- **When the phone is locked.** The iPhone slows Apple's AI down while it is locked. If the summary is not ready after 20 seconds, the words are saved at once anyway, with the first words as the title, and the note says "The summary is still being written. PARAGON adds it the next time it opens." The next time you open PARAGON, the summary goes into the note and the tasks into the Inbox. Nothing you said waits or gets lost.
  Since build 364, when the card had key points at Stop, the note's Summary first lists them under "Key points while you spoke:" (a dash line each) above the waiting line, so the note is useful at once; the written summary then takes their place. If no summary comes, the key points stay.
- **Nothing heard:** nothing is saved; the card says "Nothing heard — nothing saved".
- **Swedish and lost recordings (since build 386):** where Apple's speech model lacks Swedish, Swedish is recorded with Apple's dictation model (**Get ready** fetches it). A recording left behind by a crash is found at the next start and filed into the Inbox ("A recording from earlier is now in the Inbox"). The recording page now eases in and out. Not yet tried on a real iPhone.
- **Settings › Voice › Voice language:** "Phone's language" (default), English, Deutsch or Svenska. Under it: "The language you speak when you record a thought." Since build 363 there is also the switch **Key points while you speak** (on at start); since build 364 its words say that the points stand in the note when the summary comes late.
- **Signs:** a small bullet in front of a line on the card (since build 363) is one key point (since build 364 a dash line under "Key points while you spoke:" in a note is one too); a red dot on the Lock Screen or in the Dynamic Island means PARAGON is recording your voice right now. The second button: sun = into today's note, tray = into the Inbox. "N tasks heard" = spoken tasks caught so far. The microphone mark on a Shortcut tile is **Record a Thought**.

**More for voice notes (since build 350).**
- **Words you say:** dates ("tomorrow", "on Friday", "the 25th") and times ("at 3:30", "um 15 Uhr") become the task's date. "Remind me" makes a task. "Tag garden" adds a tag, "Idea …" lists an idea, "Title …" at the start names the note, and "stop recording" at the end stops and files.
- **Pause and Mark** are buttons on the Lock Screen card. **Mark** marks the moment; that sentence is shown in bold under **Marked**.
- **Check after filing** (Settings › Voice, on): the thought is filed at once, and then a card lets you change the title and switch tasks off. **Throw it away** moves the note to **Deleted** for 30 days.
- **The live page (since build 366; iPhone and iPad).** When a recording runs and PARAGON is in front, a large dark page shows the time, up to 3 key points, your words in large letters and the buttons **Mark**, **Pause**, **Stop to Today** and **Stop**. The screen stays on while it records. After **Stop** the page stays: the title (you can change it), the summary, the key points and the tasks found, each with a switch, and **Open the note**, **Throw it away** and **Done**. It stays until you press one of them. You reach it by pressing the Lock Screen card or the red dot at the top of the screen, by opening PARAGON, or with the action **Record a Thought on Screen**. **Hide** takes it away while the recording goes on. The Lock Screen card itself cannot be larger and a locked screen cannot be kept lit: both are iOS's own rules.
- **Voice notes** (under **Look back** on the Mac, in **Browse › Look back** on the iPhone) lists every recording. Each row can **Read aloud**, **Write it up again** (on the Mac too since build 365) or be thrown away.
- **Record a thought on the Mac (since build 365; macOS 26 or newer).** **File** menu › **Record a Thought** (Option-Command-R; it reads **Stop Recording** while it records), **File** menu › **Record into Today's Note**, or the button **Record a thought** in PARAGON's menu bar window. A small dark card floats at the top right of the screen with a red dot (recording now), "Listening · Inbox", the time, the last words, up to 3 key points and the buttons **Mark**, **Pause**, **Stop to Today** (or **Stop to Inbox**) and **Stop**. You can drag it. After **Stop** it says "Saved to Inbox" (or "Saved to today's note") with the title, the tasks found and the summary, and **Open** and **Close**; it stays 5 minutes. What is made is the same as on the iPhone. **Settings › Voice** is on the Mac now (language, key points, check after filing, read aloud, **Get ready**). Not on the Mac: **Words it mishears**, **Summary in English**, Siri, Shortcuts, the Control Center buttons and the Lock Screen card. The words are written on the Mac; the title, summary and tasks need Apple Intelligence.
- **Words it mishears** (Settings › Voice) teaches PARAGON your names. **Read the summary aloud** and **Summary in English** are in Settings › Voice too.
- **Control Center:** you can add **Capture** and **Record a Thought** as buttons. They open PARAGON, so the phone must be unlocked.

**Record a meeting (since build 405)**

- Hold (iPhone) or right-click (Mac) a meeting in Today, Plan or a daily note.
- Choose **Record notes**. It is above **Open in Calendar**.
- While the meeting is on, a blue **Record** button shows on its row. That is from 15 minutes before the start until the end.
- A blue box shows the meeting name, who is invited, up to 3 earlier notes and where the notes go.
- "Goes to: <project>" is found by the meeting name. Without a project it says "Goes to: Inbox" or "Goes to: Today".
- The meeting note stays in Resources. Its actions go into the project note.
- Time blocks and all-day events have no **Record**. It needs calendar access.

**Sharing into PARAGON**

In Safari, Photos, Files, Mail and others, press **Share** and choose PARAGON. It takes text, links, and up to 20 pictures and PDFs at once. Choose **Inbox** or **Today's note**, switch on **As note, not task** if you want a note, and press **Save**. PARAGON files the share the next time it comes to the front, so nothing is lost if iCloud is slow.

**Mail on the Mac (since build 403).**

- In Mail, click one or more mails.
- Choose **Mail › Services › Send Mail to PARAGON**.
- Each mail becomes one open task in the Inbox: subject, sender and **Open the mail**.
- **Open the mail** shows as an underlined link, without the long address (since build 404). A click opens that mail.
- **Open the mail** opens that very mail in Mail.
- Other ways: **File › Send Mail to PARAGON**, the button **Send chosen mail to Inbox** in PARAGON's menu bar window, or the link `amspara://mail`.
- A coral note at the top right says how many mails went to the Inbox. Up to 20 at a time.
- A dark red note says why nothing was sent.
- The first time, macOS asks "PARAGON wants to control Mail". Press **OK**.
- On the iPhone and the iPad, Share from Mail works as before.

**Question boxes (since build 405)**

- A question is now a PARAGON card on a dimmed page.
- **Return** presses the main answer, a full-colour button. A button that deletes is full red.
- On the Mac, **Escape** is **Cancel**. A tap on the dimmed page is Cancel too.

### 13. Keys on the Mac

- **Shift-Command-?** opens **All keys**, a window with every key. Type to search. **Tab** goes to **Help**. **Return** or **Escape** closes it. Since build 394 **Command-K** opens it too, as in the other apps. It fits an upright iPad and an iPhone (one column that scrolls).
- **Command-N** new note; **Shift-Command-N** quick capture.
- **Shift-Command-F** search everywhere.
- **Shift-Command-R** sync with Reminders.
- **Command-1** to **Command-7** go to Inbox, Today, Plan, Actions, Aspirations, Projects and Weekly review. Since build 393 each key shows faint grey in front of its count in the sidebar.
- **Help menu › About This Screen** (iPad: **About this screen**) opens this guide at the part for the screen you are on. On the iPhone and iPad the contents list starts with **About** and the screen's name.
- **Shift-Command-P** Plan in its own window; **Shift-Command-M** the Map.
- **Command-J** jumps to a screen, a note or a part of Settings (since build 393; Command-J since build 394). **Command-K** opens **All keys**.
- **Control-Command-Left Arrow** and **Right Arrow** go back and forward between notes, and since build 393 between screens too (Today, Map, Search and so on; not Work). Since build 394 it also works while a note is open beside the list.
- **Escape** is Cancel in any window where you change something; **Command-S** saves.

### Signs in this app

- **Folder with a magnifier** (round button beside the iPhone tabs): Browse, your places and search.
- **A white sign on a coloured square** (Browse list on the iPhone): the part of the app that row opens, in that part's colour.
- **A push pin** (note's … menu): pin this note to the top of the sidebar and Browse.
- **Three big dots** (top right of a note on the iPhone): the note's menu — Find, Share, Pin, Map, Rename, Archive, Delete.
- **Green** is Projects and Actions, **pink** is Areas and Tags, and **blue** is Resources, Recent, Templates and Search.
- **Grey** is Archive, Deleted and Work, and **gold** is Goals and the Map.
- **Leaf green** is the Inbox, and **purple** is Today, Calendar and Plan.
- **Indigo** is Weekly review and Done, and the **Look back** group in the sidebar (since build 395; before, teal).
- **Orange** only ever means "needs a look".
- **Blue Record button on a meeting row** (since build 405) means the meeting is on now: 15 minutes before the start until the end. Press it to record notes.
- **Blue box on the recording page** (since build 405) is the meeting: name, people, earlier notes and where the notes go.
- **Wine-red speech bubble with a question mark** (since build 405) is Ask your notes.
- **Underlined words in the link colour** (since build 404) are a link: a click opens another app, or the mail.
- **A coral note at the top right of the Mac screen** (since build 403) means the mails went to the Inbox. A **dark red** one means nothing was sent, and says why.

